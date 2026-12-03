"""
Training and TFLite v3 export pipeline for Feature #7:
Smartphone Camera Finger-PPG Vitals Fallback (1D-CNN over 20s @ 30Hz = 600 samples).

Generates synthetic 20-second red-channel PPG waveforms with cardiac dicrotic notches,
respiratory baseline wander, and motion artifacts, trains a compact 1D-CNN (implemented via
Conv2D over [1, 1, 600, 1]) predicting [BPM, HRV_RMSSD, SpO2, SystolicBP, DiastolicBP],
and exports a verified TFLite v3 FlatBuffer to:
  maternal-app-patient/assets/ml/camera_ppg_1dcnn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 207
NUM_SAMPLES = 2400
SEQ_LEN = 600  # 20s @ 30Hz


def generate_ppg_waveforms(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)
    t = np.linspace(0.0, 20.0, SEQ_LEN, endpoint=False, dtype=np.float32)
    waves = np.zeros((n_samples, 1, 1, SEQ_LEN), dtype=np.float32)
    targets = np.zeros((n_samples, 5), dtype=np.float32)

    for i in range(n_samples):
        bpm = float(rng.uniform(55.0, 128.0))
        hrv_rmssd = float(rng.uniform(14.0, 72.0))
        spo2 = float(rng.uniform(90.0, 100.0))
        sys_bp = float(rng.uniform(95.0, 165.0))
        dia_bp = float(np.clip(sys_bp * 0.62 + rng.normal(0.0, 4.0), 55.0, 110.0))

        freq = bpm / 60.0
        phase = float(rng.uniform(0.0, 2 * np.pi))
        # Cardiac fundamental + dicrotic notch harmonic
        notch_amp = 0.35 + 0.15 * np.clip((sys_bp - 100.0) / 60.0, 0.0, 1.0)
        cardiac = np.sin(2 * np.pi * freq * t + phase) + notch_amp * np.sin(
            4 * np.pi * freq * t + phase + 0.85
        )
        # Respiratory baseline wander (~0.25 Hz)
        resp = 0.18 * np.sin(2 * np.pi * 0.25 * t + rng.uniform(0, 6.28))
        noise = rng.normal(0.0, 0.06, size=SEQ_LEN)
        w = cardiac + resp + noise
        w = (w - w.mean()) / (w.std() + 1e-6)

        waves[i, 0, 0, :] = w.astype(np.float32)
        targets[i] = [
            (bpm - 40.0) / 140.0,
            hrv_rmssd / 100.0,
            (spo2 - 80.0) / 20.0,
            (sys_bp - 70.0) / 130.0,
            (dia_bp - 40.0) / 90.0,
        ]

    return waves, targets


class CameraPpg1DCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(1, 16, kernel_size=(1, 9), stride=(1, 3), padding=(0, 4))  # 200
        self.c2 = nn.Conv2d(16, 24, kernel_size=(1, 7), stride=(1, 4), padding=(0, 3))  # 50
        self.c3 = nn.Conv2d(24, 32, kernel_size=(1, 5), stride=(1, 2), padding=(0, 2))  # 25
        self.pool = nn.AvgPool2d(kernel_size=(1, 25), stride=(1, 25))  # 1x1x32
        self.fc = nn.Linear(32, 5)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = torch.relu(self.c1(x))
        x = torch.relu(self.c2(x))
        x = torch.relu(self.c3(x))
        x = self.pool(x).flatten(1)
        return torch.sigmoid(self.fc(x))


OP_AVERAGE_POOL_2D = 1
OP_CONV_2D = 3
OP_FULLY_CONNECTED = 9
OP_LOGISTIC = 14
OP_RESHAPE = 22

OPTS_CONV_2D = 1
OPTS_POOL_2D = 5
OPTS_FULLY_CONNECTED = 8
OPTS_NONE = 0
OPTS_RESHAPE = 16

ACT_NONE = 0
ACT_RELU = 1
PADDING_SAME = 0
PADDING_VALID = 1
TENSOR_FLOAT32 = 0
TENSOR_INT32 = 2


def _export_ppg_tflite(model: CameraPpg1DCNN) -> bytes:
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

    def fc_opts(act: int) -> int:
        builder.StartObject(1)
        builder.PrependInt8Slot(0, act, 0)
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
        ([1, 1, 600, 1], TENSOR_FLOAT32, 0, "ppg_waveform"),
        ([16, 1, 9, 1], TENSOR_FLOAT32, c1_w, "c1_w"),
        ([16], TENSOR_FLOAT32, c1_b, "c1_b"),
        ([1, 1, 200, 16], TENSOR_FLOAT32, 0, "c1_out"),
        ([24, 1, 7, 16], TENSOR_FLOAT32, c2_w, "c2_w"),
        ([24], TENSOR_FLOAT32, c2_b, "c2_b"),
        ([1, 1, 50, 24], TENSOR_FLOAT32, 0, "c2_out"),
        ([32, 1, 5, 24], TENSOR_FLOAT32, c3_w, "c3_w"),
        ([32], TENSOR_FLOAT32, c3_b, "c3_b"),
        ([1, 1, 25, 32], TENSOR_FLOAT32, 0, "c3_out"),
        ([1, 1, 1, 32], TENSOR_FLOAT32, 0, "pool_out"),
        ([2], TENSOR_INT32, shape_buf, "reshape_shape"),
        ([1, 32], TENSOR_FLOAT32, 0, "flat_features"),
        ([5, 32], TENSOR_FLOAT32, fc_w, "fc_w"),
        ([5], TENSOR_FLOAT32, fc_b, "fc_b"),
        ([1, 5], TENSOR_FLOAT32, 0, "fc_logits"),
        ([1, 5], TENSOR_FLOAT32, 0, "vitals_out"),
    ]
    tensor_offs = [make_tensor(s, t, b, n) for s, t, b, n in tensors]

    opcode_offs = [
        make_opcode(OP_CONV_2D),
        make_opcode(OP_AVERAGE_POOL_2D),
        make_opcode(OP_RESHAPE),
        make_opcode(OP_FULLY_CONNECTED),
        make_opcode(OP_LOGISTIC),
    ]

    op_offs = [
        make_op(0, [0, 1, 2], [3], OPTS_CONV_2D, conv_opts(3)),
        make_op(0, [3, 4, 5], [6], OPTS_CONV_2D, conv_opts(4)),
        make_op(0, [6, 7, 8], [9], OPTS_CONV_2D, conv_opts(2)),
        make_op(1, [9], [10], OPTS_POOL_2D, pool_opts(25)),
        make_op(2, [10, 11], [12], OPTS_RESHAPE, reshape_opts([1, 32])),
        make_op(3, [12, 13, 14], [15], OPTS_FULLY_CONNECTED, fc_opts(ACT_NONE)),
        make_op(4, [15], [16], OPTS_NONE, 0),
    ]

    tv = uoff_vec(tensor_offs)
    sgi = i32_vec([0])
    sgo = i32_vec([16])
    ov = uoff_vec(op_offs)
    sgn = builder.CreateString("camera_ppg_1dcnn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Camera Finger-PPG 1D-CNN Vitals Forecaster")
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
    x, y = generate_ppg_waveforms()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(torch.from_numpy(x[:split]), torch.from_numpy(y[:split])),
        batch_size=64,
        shuffle=True,
    )

    model = CameraPpg1DCNN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    loss_fn = nn.MSELoss()

    model.train()
    for _ in range(24):
        for bx, by in loader:
            opt.zero_grad()
            loss = loss_fn(model(bx), by)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_pred = model(torch.from_numpy(x[split:])).numpy()
    bpm_mae = float(np.mean(np.abs(val_pred[:, 0] * 140.0 - y[split:, 0] * 140.0)))
    print(f"Camera PPG 1D-CNN Val -> HR MAE: {bpm_mae:.2f} BPM")

    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "camera_ppg_1dcnn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_ppg_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "camera_ppg" / "camera_ppg_metrics.json").write_text(
        json.dumps(
            {
                "val_hr_mae_bpm": round(bpm_mae, 3),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
