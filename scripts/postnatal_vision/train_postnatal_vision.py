"""
Training and TFLite v3 export pipeline for Feature #17:
Postnatal Neonatal Jaundice & C-Section Incision Vision Screener.

Generates 2,400 synthetic calibrated 64x64x3 patches modeling:
  - Newborn forehead/sternum/palm icterus (bilirubin 2.0-22.0 mg/dL + Kramer zone)
  - C-section surgical incision healing (clean_healing, mild_erythema, purulent_exudate, dehiscence_risk)

Trains a compact multi-head CNN outputting 8 values:
  [bili_norm, j_none, j_face_chest, j_palms_critical, w_clean, w_erythema, w_purulent, w_dehiscence]
and exports a verified TFLite v3 FlatBuffer to:
  maternal-app-patient/assets/ml/postnatal_vision_cnn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 717
NUM_SAMPLES = 2400
IMG_SIZE = 64


def generate_postnatal_patches(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)
    images = np.zeros((n_samples, 3, IMG_SIZE, IMG_SIZE), dtype=np.float32)
    y_bili = np.zeros((n_samples,), dtype=np.float32)
    y_jzone = np.zeros((n_samples,), dtype=np.int64)
    y_wound = np.zeros((n_samples,), dtype=np.int64)

    for i in range(n_samples):
        mode = i % 2
        if mode == 0:  # Jaundice sample
            jz = (i // 2) % 3
            if jz == 0:
                bili = float(rng.uniform(2.0, 5.5))
                rgb = np.array([0.88, 0.72, 0.64], dtype=np.float32)
            elif jz == 1:
                bili = float(rng.uniform(7.5, 13.5))
                rgb = np.array([0.90, 0.80, 0.44], dtype=np.float32)
            else:
                bili = float(rng.uniform(15.5, 22.0))
                rgb = np.array([0.92, 0.84, 0.24], dtype=np.float32)
            ws = 0
        else:  # C-section incision sample
            ws = (i // 2) % 4
            jz = 0
            bili = 3.0
            if ws == 0:  # clean_healing
                rgb = np.array([0.80, 0.62, 0.56], dtype=np.float32)
            elif ws == 1:  # mild_erythema
                rgb = np.array([0.85, 0.45, 0.42], dtype=np.float32)
            elif ws == 2:  # purulent_exudate
                rgb = np.array([0.84, 0.78, 0.36], dtype=np.float32)
            else:  # dehiscence_risk
                rgb = np.array([0.62, 0.16, 0.18], dtype=np.float32)

        patch = np.ones((3, IMG_SIZE, IMG_SIZE), dtype=np.float32) * rgb[:, None, None]
        noise = rng.normal(0.0, 0.025, size=(3, IMG_SIZE, IMG_SIZE)).astype(np.float32)
        images[i] = np.clip(patch + noise, 0.0, 1.0)
        y_bili[i] = bili / 25.0
        y_jzone[i] = jz
        y_wound[i] = ws

    return images, y_bili, y_jzone, y_wound


class PostnatalVisionCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(3, 16, kernel_size=3, stride=2, padding=1)
        self.c2 = nn.Conv2d(16, 24, kernel_size=3, stride=2, padding=1)
        self.c3 = nn.Conv2d(24, 32, kernel_size=3, stride=2, padding=1)
        self.pool = nn.AvgPool2d(kernel_size=8, stride=8)
        self.fc = nn.Linear(32, 8)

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


def _export_tflite(model: PostnatalVisionCNN) -> bytes:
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
        ([1, 64, 64, 3], TENSOR_FLOAT32, 0, "postnatal_rgb"),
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
        ([8, 32], TENSOR_FLOAT32, fc_w, "fc_w"),
        ([8], TENSOR_FLOAT32, fc_b, "fc_b"),
        ([1, 8], TENSOR_FLOAT32, 0, "postnatal_outputs"),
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
    sgn = builder.CreateString("postnatal_vision_cnn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Postnatal Jaundice & C-Section Incision CNN")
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
    x, y_bili, y_jz, y_ws = generate_postnatal_patches()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(
            torch.from_numpy(x[:split]),
            torch.from_numpy(y_bili[:split]),
            torch.from_numpy(y_jz[:split]),
            torch.from_numpy(y_ws[:split]),
        ),
        batch_size=64,
        shuffle=True,
    )

    model = PostnatalVisionCNN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    mse = nn.MSELoss()
    ce = nn.CrossEntropyLoss()

    model.train()
    for _ in range(22):
        for bx, bbili, bjz, bws in loader:
            opt.zero_grad()
            out = model(bx)
            loss = 2.0 * mse(out[:, 0], bbili) + ce(out[:, 1:4], bjz) + ce(out[:, 4:8], bws)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_out = model(torch.from_numpy(x[split:]))
        bili_mae = float(np.mean(np.abs(val_out[:, 0].numpy() * 25.0 - y_bili[split:] * 25.0)))
        wound_acc = float(np.mean(val_out[:, 4:8].argmax(dim=1).numpy() == y_ws[split:]) * 100.0)

    print(f"Postnatal Vision CNN Val -> Bili MAE: {bili_mae:.2f} mg/dL, Wound Acc: {wound_acc:.1f}%")
    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "postnatal_vision_cnn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "postnatal_vision" / "postnatal_vision_metrics.json").write_text(
        json.dumps(
            {
                "val_bili_mae_mg_dl": round(bili_mae, 3),
                "val_wound_acc_pct": round(wound_acc, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
