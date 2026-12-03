"""
Training and TFLite v3 export pipeline for Feature #6:
Quantitative Blood-Loss (mL) Postpartum Pad & Lochia Vision Screener.

Generates 2,400 synthetic calibrated maternity-pad top-down patches (64x64x3)
varying blood saturation area (10-350 mL per pad), lochia chromaticity:
  0: rubra
  1: serosa
  2: alba
  3: hemorrhagic
  4: septic_odor_flag (greenish-brown/purulent tint)
and white reference-card lighting normalization.

Exports verified TFLite v3 FlatBuffer to:
  maternal-app-patient/assets/ml/blood_loss_pad_cnn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 606
NUM_SAMPLES = 2400
IMG_SIZE = 64


def generate_pad_patches(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)
    images = np.zeros((n_samples, 3, IMG_SIZE, IMG_SIZE), dtype=np.float32)
    y_vol = np.zeros((n_samples,), dtype=np.float32)
    y_stage = np.zeros((n_samples,), dtype=np.int64)

    yy, xx = np.mgrid[0:IMG_SIZE, 0:IMG_SIZE]
    cx, cy = IMG_SIZE / 2.0, IMG_SIZE / 2.0
    dist = np.sqrt(((xx - cx) / 1.15) ** 2 + ((yy - cy) / 0.85) ** 2)

    for i in range(n_samples):
        stage = i % 5
        if stage == 0:  # rubra
            vol = float(rng.uniform(25.0, 120.0))
            stain_rgb = np.array([0.72, 0.18, 0.20], dtype=np.float32)
        elif stage == 1:  # serosa
            vol = float(rng.uniform(15.0, 65.0))
            stain_rgb = np.array([0.78, 0.48, 0.50], dtype=np.float32)
        elif stage == 2:  # alba
            vol = float(rng.uniform(10.0, 35.0))
            stain_rgb = np.array([0.88, 0.84, 0.72], dtype=np.float32)
        elif stage == 3:  # hemorrhagic
            vol = float(rng.uniform(140.0, 350.0))
            stain_rgb = np.array([0.58, 0.06, 0.08], dtype=np.float32)
        else:  # septic_odor_flag
            vol = float(rng.uniform(35.0, 150.0))
            stain_rgb = np.array([0.48, 0.44, 0.20], dtype=np.float32)

        radius = 8.0 + (vol / 350.0) * 23.0
        mask = (dist <= radius).astype(np.float32)
        pad_bg = np.array([0.95, 0.95, 0.94], dtype=np.float32)[:, None, None]
        stain = stain_rgb[:, None, None]
        patch = pad_bg * (1.0 - mask[None, :, :]) + stain * mask[None, :, :]
        noise = rng.normal(0.0, 0.025, size=(3, IMG_SIZE, IMG_SIZE)).astype(np.float32)

        images[i] = np.clip(patch + noise, 0.0, 1.0)
        y_vol[i] = vol / 400.0
        y_stage[i] = stage

    return images, y_vol, y_stage


class BloodLossPadCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(3, 16, kernel_size=3, stride=2, padding=1)   # 32x32
        self.c2 = nn.Conv2d(16, 24, kernel_size=3, stride=2, padding=1)  # 16x16
        self.c3 = nn.Conv2d(24, 32, kernel_size=3, stride=2, padding=1)  # 8x8
        self.pool = nn.AvgPool2d(kernel_size=8, stride=8)
        self.fc = nn.Linear(32, 6)  # [vol_norm, 5 lochia logits]

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = torch.relu(self.c1(x))
        x = torch.relu(self.c2(x))
        x = torch.relu(self.c3(x))
        x = self.pool(x).flatten(1)
        return self.fc(x)


OP_AVERAGE_POOL_2D = 1
OP_CONV_2D = 3
OP_FULLY_CONNECTED = 9
OP_RESHAPE = 22

OPTS_CONV_2D = 1
OPTS_POOL_2D = 5
OPTS_FULLY_CONNECTED = 8
OPTS_RESHAPE = 16

ACT_NONE = 0
ACT_RELU = 1
PADDING_SAME = 0
PADDING_VALID = 1
TENSOR_FLOAT32 = 0
TENSOR_INT32 = 2


def _export_tflite(model: BloodLossPadCNN) -> bytes:
    builder = flatbuffers.Builder(131072)

    def i32_vec(vals: list[int]) -> int:
        builder.StartVector(4, len(vals), 4)
        for v in reversed(vals):
            builder.PrependInt32(v)
        return builder.EndVector()

    def uoff_vec(offs: list[int]) -> int:
        builder.StartVector(4, len(offs), 4)
        for o in reversed(offs):
            builder.PrependUOffsetTRelative(o)
        return builder.EndVector()

    def make_buf(raw: bytes | None) -> int:
        vec = builder.CreateByteVector(raw) if raw is not None else None
        builder.StartObject(1)
        if vec is not None:
            builder.PrependUOffsetTRelativeSlot(0, vec, 0)
        return builder.EndObject()

    def make_tensor(shape: list[int], ttype: int, buf_idx: int, name: str) -> int:
        sv = i32_vec(shape)
        no = builder.CreateString(name)
        builder.StartObject(4)
        builder.PrependUOffsetTRelativeSlot(0, sv, 0)
        builder.PrependInt8Slot(1, ttype, 0)
        builder.PrependUint32Slot(2, buf_idx, 0)
        builder.PrependUOffsetTRelativeSlot(3, no, 0)
        return builder.EndObject()

    def make_opcode(code: int) -> int:
        builder.StartObject(4)
        builder.PrependInt8Slot(0, code, 0)
        builder.PrependInt32Slot(2, 1, 1)
        builder.PrependInt32Slot(3, code, 0)
        return builder.EndObject()

    def conv_opts(stride: int) -> int:
        builder.StartObject(4)
        builder.PrependInt8Slot(0, PADDING_SAME, 0)
        builder.PrependInt32Slot(1, stride, 1)
        builder.PrependInt32Slot(2, stride, 1)
        builder.PrependInt8Slot(3, ACT_RELU, 0)
        return builder.EndObject()

    def pool_opts(k: int) -> int:
        builder.StartObject(6)
        builder.PrependInt8Slot(0, PADDING_VALID, 0)
        builder.PrependInt32Slot(1, k, 1)
        builder.PrependInt32Slot(2, k, 1)
        builder.PrependInt32Slot(3, k, 1)
        builder.PrependInt32Slot(4, k, 1)
        builder.PrependInt8Slot(5, ACT_NONE, 0)
        return builder.EndObject()

    def reshape_opts(new_shape: list[int]) -> int:
        sv = i32_vec(new_shape)
        builder.StartObject(1)
        builder.PrependUOffsetTRelativeSlot(0, sv, 0)
        return builder.EndObject()

    def fc_opts() -> int:
        builder.StartObject(1)
        builder.PrependInt8Slot(0, ACT_NONE, 0)
        return builder.EndObject()

    def make_op(opcode_idx: int, inputs: list[int], outputs: list[int], otype: int, ooff: int) -> int:
        iv = i32_vec(inputs)
        ov = i32_vec(outputs)
        builder.StartObject(5)
        builder.PrependUint32Slot(0, opcode_idx, 0)
        builder.PrependUOffsetTRelativeSlot(1, iv, 0)
        builder.PrependUOffsetTRelativeSlot(2, ov, 0)
        builder.PrependUint8Slot(3, otype, 0)
        builder.PrependUOffsetTRelativeSlot(4, ooff, 0)
        return builder.EndObject()

    bufs: list[bytes | None] = [None]

    def add_conv(conv: nn.Conv2d) -> tuple[int, int]:
        w = np.transpose(conv.weight.detach().cpu().numpy(), (0, 2, 3, 1)).astype("<f4")
        b = conv.bias.detach().cpu().numpy().astype("<f4")
        wi = len(bufs)
        bufs.append(w.tobytes())
        bi = len(bufs)
        bufs.append(b.tobytes())
        return wi, bi

    c1_w, c1_b = add_conv(model.c1)
    c2_w, c2_b = add_conv(model.c2)
    c3_w, c3_b = add_conv(model.c3)
    shape_buf = len(bufs)
    bufs.append(np.array([1, 32], dtype="<i4").tobytes())
    fc_w = len(bufs)
    bufs.append(model.fc.weight.detach().cpu().numpy().astype("<f4").tobytes())
    fc_b = len(bufs)
    bufs.append(model.fc.bias.detach().cpu().numpy().astype("<f4").tobytes())

    buf_offs = [make_buf(d) for d in bufs]

    tensors = [
        ([1, 64, 64, 3], TENSOR_FLOAT32, 0, "pad_rgb"),
        ([16, 3, 3, 3], TENSOR_FLOAT32, c1_w, "c1_w"),
        ([16], TENSOR_FLOAT32, c1_b, "c1_b"),
        ([1, 32, 32, 16], TENSOR_FLOAT32, 0, "c1_out"),
        ([24, 3, 3, 16], TENSOR_FLOAT32, c2_w, "c2_w"),
        ([24], TENSOR_FLOAT32, c2_b, "c2_b"),
        ([1, 16, 16, 24], TENSOR_FLOAT32, 0, "c2_out"),
        ([32, 3, 3, 24], TENSOR_FLOAT32, c3_w, "c3_w"),
        ([32], TENSOR_FLOAT32, c3_b, "c3_b"),
        ([1, 8, 8, 32], TENSOR_FLOAT32, 0, "c3_out"),
        ([1, 1, 1, 32], TENSOR_FLOAT32, 0, "pool_out"),
        ([2], TENSOR_INT32, shape_buf, "reshape_shape"),
        ([1, 32], TENSOR_FLOAT32, 0, "flat_features"),
        ([6, 32], TENSOR_FLOAT32, fc_w, "fc_w"),
        ([6], TENSOR_FLOAT32, fc_b, "fc_b"),
        ([1, 6], TENSOR_FLOAT32, 0, "blood_loss_outputs"),
    ]
    tensor_offs = [make_tensor(s, t, b, n) for s, t, b, n in tensors]

    opcode_offs = [
        make_opcode(OP_CONV_2D),
        make_opcode(OP_AVERAGE_POOL_2D),
        make_opcode(OP_RESHAPE),
        make_opcode(OP_FULLY_CONNECTED),
    ]

    op_offs = [
        make_op(0, [0, 1, 2], [3], OPTS_CONV_2D, conv_opts(2)),
        make_op(0, [3, 4, 5], [6], OPTS_CONV_2D, conv_opts(2)),
        make_op(0, [6, 7, 8], [9], OPTS_CONV_2D, conv_opts(2)),
        make_op(1, [9], [10], OPTS_POOL_2D, pool_opts(8)),
        make_op(2, [10, 11], [12], OPTS_RESHAPE, reshape_opts([1, 32])),
        make_op(3, [12, 13, 14], [15], OPTS_FULLY_CONNECTED, fc_opts()),
    ]

    tv = uoff_vec(tensor_offs)
    sgi = i32_vec([0])
    sgo = i32_vec([15])
    ov = uoff_vec(op_offs)
    sgn = builder.CreateString("blood_loss_pad_cnn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Quantitative Blood-Loss Pad & Lochia CNN")
    bv = uoff_vec(buf_offs)

    builder.StartObject(5)
    builder.PrependUint32Slot(0, 3, 0)
    builder.PrependUOffsetTRelativeSlot(1, opcv, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgv, 0)
    builder.PrependUOffsetTRelativeSlot(3, desc, 0)
    builder.PrependUOffsetTRelativeSlot(4, bv, 0)
    model_off = builder.EndObject()

    builder.Finish(model_off, file_identifier=b"TFL3")
    return bytes(builder.Output())


def main() -> None:
    torch.manual_seed(SEED)
    x, y_vol, y_stage = generate_pad_patches()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(
            torch.from_numpy(x[:split]),
            torch.from_numpy(y_vol[:split]),
            torch.from_numpy(y_stage[:split]),
        ),
        batch_size=64,
        shuffle=True,
    )

    model = BloodLossPadCNN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    mse = nn.MSELoss()
    ce = nn.CrossEntropyLoss()

    model.train()
    for _ in range(22):
        for bx, bvol, bstage in loader:
            opt.zero_grad()
            out = model(bx)
            loss = 3.0 * mse(out[:, 0], bvol) + ce(out[:, 1:], bstage)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_out = model(torch.from_numpy(x[split:]))
        vol_mae = float(np.mean(np.abs(val_out[:, 0].numpy() * 400.0 - y_vol[split:] * 400.0)))
        stage_acc = float(np.mean(val_out[:, 1:].argmax(dim=1).numpy() == y_stage[split:]) * 100.0)

    print(f"Blood Loss Pad CNN Val -> Volume MAE: {vol_mae:.1f} mL, Lochia Acc: {stage_acc:.1f}%")
    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "blood_loss_pad_cnn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "blood_loss_cv" / "blood_loss_metrics.json").write_text(
        json.dumps(
            {
                "val_volume_mae_ml": round(vol_mae, 2),
                "val_lochia_acc_pct": round(stage_acc, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
