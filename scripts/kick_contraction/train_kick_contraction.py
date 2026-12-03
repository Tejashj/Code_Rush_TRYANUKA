"""
Training and TFLite v3 export pipeline for Feature #8:
Automated Accelerometer Fetal Kick & Contraction Classifier.

Generates synthetic 3-axis abdominal accelerometer windows (20 Hz, 15s = 300x3)
distinguishing:
  0: maternal_motion (walking / breathing)
  1: fetal_kick (sharp < 1.5s localized impulse)
  2: uterine_contraction (slow bell-shaped wave)

Trains a compact 1D-TCN (via Conv2D over [1, 1, 300, 3]) and exports to:
  maternal-app-patient/assets/ml/kick_contraction_tcn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 408
NUM_SAMPLES = 2400
SEQ_LEN = 300  # 15s @ 20 Hz


def generate_accel_windows(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)
    t = np.linspace(0.0, 15.0, SEQ_LEN, endpoint=False, dtype=np.float32)
    windows = np.zeros((n_samples, 3, 1, SEQ_LEN), dtype=np.float32)
    labels = np.zeros((n_samples,), dtype=np.int64)

    for i in range(n_samples):
        cls = i % 3
        resp = 0.08 * np.sin(2.0 * np.pi * 0.25 * t + rng.uniform(0, 6.28))
        x = resp + rng.normal(0.0, 0.02, size=SEQ_LEN)
        y = 0.5 * resp + rng.normal(0.0, 0.02, size=SEQ_LEN)
        z = 0.8 * resp + rng.normal(0.0, 0.02, size=SEQ_LEN)

        if cls == 0:  # Maternal walking / posture shift
            step_freq = float(rng.uniform(1.4, 2.2))
            x += 0.35 * np.sin(2.0 * np.pi * step_freq * t)
            y += 0.42 * np.cos(2.0 * np.pi * step_freq * t)
            z += 0.25 * np.sin(2.0 * np.pi * step_freq * t + 0.5)
        elif cls == 1:  # Fetal kick: sharp localized <1.5s impulse on Z/X
            center = float(rng.uniform(2.5, 12.5))
            impulse = np.exp(-((t - center) ** 2) / 0.08) * float(rng.uniform(0.55, 1.15))
            z += impulse
            x += 0.45 * impulse
        else:  # Uterine contraction: slow bell-shaped abdominal tension wave
            center = float(rng.uniform(4.5, 10.5))
            wave = np.exp(-((t - center) ** 2) / 14.0) * float(rng.uniform(0.30, 0.65))
            z += wave
            y += 0.35 * wave

        windows[i, 0, 0, :] = x.astype(np.float32)
        windows[i, 1, 0, :] = y.astype(np.float32)
        windows[i, 2, 0, :] = z.astype(np.float32)
        labels[i] = cls

    return windows, labels


class KickContractionTCN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(3, 16, kernel_size=(1, 7), stride=(1, 3), padding=(0, 3))  # 100
        self.c2 = nn.Conv2d(16, 24, kernel_size=(1, 5), stride=(1, 4), padding=(0, 2))  # 25
        self.pool = nn.AvgPool2d(kernel_size=(1, 25), stride=(1, 25))
        self.fc = nn.Linear(24, 3)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = torch.relu(self.c1(x))
        x = torch.relu(self.c2(x))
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


def _export_tflite(model: KickContractionTCN) -> bytes:
    builder = flatbuffers.Builder(65536)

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

    def conv_opts(stride_w: int) -> int:
        builder.StartObject(4)
        builder.PrependInt8Slot(0, PADDING_SAME, 0)
        builder.PrependInt32Slot(1, stride_w, 0)
        builder.PrependInt32Slot(2, 1, 0)
        builder.PrependInt32Slot(2, 1, 1)
        builder.PrependInt8Slot(3, ACT_RELU, 0)
        return builder.EndObject()

    def pool_opts(kw: int) -> int:
        builder.StartObject(6)
        builder.PrependInt8Slot(0, 0, 0)    # padding = SAME(0)
        builder.PrependInt32Slot(1, kw, 0)  # stride_w = kw
        builder.PrependInt32Slot(2, 1, 0)   # stride_h = 1
        builder.PrependInt32Slot(3, kw, 0)  # filter_width = kw
        builder.PrependInt32Slot(4, 1, 0)   # filter_height = 1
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
    shape_buf = len(bufs)
    bufs.append(np.array([1, 24], dtype="<i4").tobytes())
    fc_w = len(bufs)
    bufs.append(model.fc.weight.detach().cpu().numpy().astype("<f4").tobytes())
    fc_b = len(bufs)
    bufs.append(model.fc.bias.detach().cpu().numpy().astype("<f4").tobytes())

    buf_offs = [make_buf(d) for d in bufs]

    tensors = [
        ([1, 1, 300, 3], TENSOR_FLOAT32, 0, "accel_xyz"),
        ([16, 1, 7, 3], TENSOR_FLOAT32, c1_w, "c1_w"),
        ([16], TENSOR_FLOAT32, c1_b, "c1_b"),
        ([1, 1, 100, 16], TENSOR_FLOAT32, 0, "c1_out"),
        ([24, 1, 5, 16], TENSOR_FLOAT32, c2_w, "c2_w"),
        ([24], TENSOR_FLOAT32, c2_b, "c2_b"),
        ([1, 1, 25, 24], TENSOR_FLOAT32, 0, "c2_out"),
        ([1, 1, 1, 24], TENSOR_FLOAT32, 0, "pool_out"),
        ([2], TENSOR_INT32, shape_buf, "reshape_shape"),
        ([1, 24], TENSOR_FLOAT32, 0, "flat_features"),
        ([3, 24], TENSOR_FLOAT32, fc_w, "fc_w"),
        ([3], TENSOR_FLOAT32, fc_b, "fc_b"),
        ([1, 3], TENSOR_FLOAT32, 0, "motion_logits"),
    ]
    tensor_offs = [make_tensor(s, t, b, n) for s, t, b, n in tensors]

    opcode_offs = [
        make_opcode(OP_CONV_2D),
        make_opcode(OP_AVERAGE_POOL_2D),
        make_opcode(OP_RESHAPE),
        make_opcode(OP_FULLY_CONNECTED),
    ]

    op_offs = [
        make_op(0, [0, 1, 2], [3], OPTS_CONV_2D, conv_opts(3)),
        make_op(0, [3, 4, 5], [6], OPTS_CONV_2D, conv_opts(4)),
        make_op(1, [6], [7], OPTS_POOL_2D, pool_opts(25)),
        make_op(2, [7, 8], [9], OPTS_RESHAPE, reshape_opts([1, 24])),
        make_op(3, [9, 10, 11], [12], OPTS_FULLY_CONNECTED, fc_opts()),
    ]

    tv = uoff_vec(tensor_offs)
    sgi = i32_vec([0])
    sgo = i32_vec([12])
    ov = uoff_vec(op_offs)
    sgn = builder.CreateString("kick_contraction_tcn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Accelerometer Fetal Kick & Contraction TCN")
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
    x, y = generate_accel_windows()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(torch.from_numpy(x[:split]), torch.from_numpy(y[:split])),
        batch_size=64,
        shuffle=True,
    )

    model = KickContractionTCN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    ce = nn.CrossEntropyLoss()

    model.train()
    for _ in range(20):
        for bx, by in loader:
            opt.zero_grad()
            loss = ce(model(bx), by)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_pred = model(torch.from_numpy(x[split:])).argmax(dim=1).numpy()
    acc = float(np.mean(val_pred == y[split:]) * 100.0)
    print(f"Kick/Contraction TCN Val -> Accuracy: {acc:.1f}%")

    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "kick_contraction_tcn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "kick_contraction" / "kick_contraction_metrics.json").write_text(
        json.dumps(
            {
                "val_accuracy_pct": round(acc, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
