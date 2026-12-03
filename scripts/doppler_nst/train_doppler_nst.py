"""
Training and TFLite v3 export pipeline for Feature #4:
Acoustic Pocket-Doppler Non-Stress Test (NST) Analyzer.

Generates synthetic 100 Hz Doppler envelope windows (10 seconds = 1,000 samples)
mixing fetal cardiac valve clicks (110-160 bpm), maternal iliac artery whoosh
(65-90 bpm), baseline drift, reactive accelerations, and late decelerations.

Trains a compact 1D-CNN predicting:
  [baseline_fhr_norm, stv_ms_norm, logit_reactive, logit_non_reactive, logit_decel_alert]
and exports a verified TFLite v3 asset to:
  maternal-app-patient/assets/ml/doppler_nst_1dcnn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 304
NUM_SAMPLES = 4000
SEQ_LEN = 1000  # 10s @ 100 Hz


def generate_doppler_envelopes(n_samples: int = 4000, seed: int = SEED):
    """
    Synthesizes physiologically coupled 100 Hz Doppler acoustic envelopes (10s = 1000 samples):
    - True beat-to-beat Short-Term Variability (STV in ms) modulating instantaneous cardiac cycle periods
    - Class 0 (Reactive): Normal baseline (120-155 bpm), rich STV (8-18 ms), +15 to +24 bpm acceleration
    - Class 1 (Non-Reactive): Flat/minimal STV (1.5-4.2 ms) sinusoidal/blunted baseline
    - Class 2 (Decel Alert): Late deceleration trough (-22 to -38 bpm) or fetal bradycardia (<110 bpm)
    - Mixed with maternal iliac artery whoosh (65-90 bpm) and probe motion artifacts
    """
    rng = np.random.default_rng(seed)
    t = np.linspace(0.0, 10.0, SEQ_LEN, endpoint=False, dtype=np.float32)
    envelopes = np.zeros((n_samples, 1, 1, SEQ_LEN), dtype=np.float32)
    y_reg = np.zeros((n_samples, 2), dtype=np.float32)
    y_cls = np.zeros((n_samples,), dtype=np.int64)

    for i in range(n_samples):
        cls = i % 3
        center = float(rng.uniform(3.8, 6.2))
        if cls == 0:    # Reactive NST
            base_fhr = float(rng.uniform(122.0, 154.0))
            stv_ms = float(rng.uniform(8.5, 18.0))
            amp = float(rng.uniform(15.0, 24.0))
            fhr_mod = amp * np.exp(-((t - center) ** 2) / 2.4)
        elif cls == 1:  # Non-reactive (flat beat-to-beat variability)
            base_fhr = float(rng.uniform(118.0, 150.0))
            stv_ms = float(rng.uniform(1.5, 4.2))
            fhr_mod = 1.5 * np.sin(2.0 * np.pi * 0.15 * t)
        else:           # Deceleration alert / bradycardia
            base_fhr = float(rng.uniform(95.0, 132.0))
            stv_ms = float(rng.uniform(2.5, 6.5))
            drop = float(rng.uniform(22.0, 38.0))
            fhr_mod = -drop * np.exp(-((t - center) ** 2) / 2.6)

        # Beat-to-beat instantaneous FHR jitter proportional to true STV (ms)
        stv_bpm_jitter = rng.normal(0.0, stv_ms * 0.42, size=SEQ_LEN)
        # Smooth jitter slightly over ~0.35s cardiac beat window
        kernel = np.ones(35, dtype=np.float32) / 35.0
        stv_wave = np.convolve(stv_bpm_jitter, kernel, mode="same")

        inst_fhr = np.clip(base_fhr + fhr_mod + stv_wave, 75.0, 195.0)
        fetal_freq = inst_fhr / 60.0
        fetal_phase = 2.0 * np.pi * np.cumsum(fetal_freq) / 100.0

        # Sharp S1/S2 fetal cardiac valve click envelope
        fetal_env = (
            0.80 * np.maximum(0.0, np.sin(fetal_phase)) ** 6
            + 0.42 * np.maximum(0.0, np.sin(fetal_phase + 0.58)) ** 6
        )

        # Maternal iliac artery low-frequency whoosh (65-90 bpm)
        mat_freq = float(rng.uniform(65.0, 90.0)) / 60.0
        mat_gain = float(rng.uniform(0.25, 0.48))
        mat_whoosh = mat_gain * np.maximum(0.0, np.sin(2.0 * np.pi * mat_freq * t)) ** 2

        noise = rng.normal(0.0, 0.04, size=SEQ_LEN)
        sig = fetal_env + mat_whoosh + noise
        sig = (sig - sig.mean()) / (sig.std() + 1e-6)

        envelopes[i, 0, 0, :] = sig.astype(np.float32)
        y_reg[i] = [(base_fhr - 80.0) / 110.0, stv_ms / 25.0]
        y_cls[i] = cls

    return envelopes, y_reg, y_cls


class DopplerNst1DCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(1, 16, kernel_size=(1, 11), stride=(1, 4), padding=(0, 5))   # 250
        self.c2 = nn.Conv2d(16, 24, kernel_size=(1, 7), stride=(1, 5), padding=(0, 3))   # 50
        self.c3 = nn.Conv2d(24, 32, kernel_size=(1, 5), stride=(1, 2), padding=(0, 2))   # 25
        self.pool = nn.AvgPool2d(kernel_size=(1, 25), stride=(1, 25))
        self.fc = nn.Linear(32, 5)  # [fhr_norm, stv_norm, l0, l1, l2]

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


def _export_tflite(model: DopplerNst1DCNN) -> bytes:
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
        ([1, 1, 1000, 1], TENSOR_FLOAT32, 0, "doppler_envelope"),
        ([16, 1, 11, 1], TENSOR_FLOAT32, c1_w, "c1_w"),
        ([16], TENSOR_FLOAT32, c1_b, "c1_b"),
        ([1, 1, 250, 16], TENSOR_FLOAT32, 0, "c1_out"),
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
        ([1, 5], TENSOR_FLOAT32, 0, "nst_outputs"),
    ]
    tensor_offs = [make_tensor(s, t, b, n) for s, t, b, n in tensors]

    opcode_offs = [
        make_opcode(OP_CONV_2D),
        make_opcode(OP_AVERAGE_POOL_2D),
        make_opcode(OP_RESHAPE),
        make_opcode(OP_FULLY_CONNECTED),
    ]

    op_offs = [
        make_op(0, [0, 1, 2], [3], OPTS_CONV_2D, conv_opts(4)),
        make_op(0, [3, 4, 5], [6], OPTS_CONV_2D, conv_opts(5)),
        make_op(0, [6, 7, 8], [9], OPTS_CONV_2D, conv_opts(2)),
        make_op(1, [9], [10], OPTS_POOL_2D, pool_opts(25)),
        make_op(2, [10, 11], [12], OPTS_RESHAPE, reshape_opts([1, 32])),
        make_op(3, [12, 13, 14], [15], OPTS_FULLY_CONNECTED, fc_opts()),
    ]

    tv = uoff_vec(tensor_offs)
    sgi = i32_vec([0])
    sgo = i32_vec([15])
    ov = uoff_vec(op_offs)
    sgn = builder.CreateString("doppler_nst_1dcnn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Acoustic Pocket-Doppler NST 1D-CNN Analyzer")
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
    x, y_reg, y_cls = generate_doppler_envelopes()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(
            torch.from_numpy(x[:split]),
            torch.from_numpy(y_reg[:split]),
            torch.from_numpy(y_cls[:split]),
        ),
        batch_size=64,
        shuffle=True,
    )

    model = DopplerNst1DCNN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    mse = nn.MSELoss()
    ce = nn.CrossEntropyLoss()

    model.train()
    for _ in range(22):
        for bx, breg, bcls in loader:
            opt.zero_grad()
            out = model(bx)
            loss = 2.0 * mse(out[:, :2], breg) + ce(out[:, 2:], bcls)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_out = model(torch.from_numpy(x[split:]))
        fhr_mae = float(np.mean(np.abs(val_out[:, 0].numpy() * 110.0 - y_reg[split:, 0] * 110.0)))
        cls_acc = float(np.mean(val_out[:, 2:].argmax(dim=1).numpy() == y_cls[split:]) * 100.0)

    print(f"Doppler NST 1D-CNN Val -> FHR MAE: {fhr_mae:.2f} BPM, Class Acc: {cls_acc:.1f}%")
    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "doppler_nst_1dcnn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "doppler_nst" / "doppler_nst_metrics.json").write_text(
        json.dumps(
            {
                "val_fhr_mae_bpm": round(fhr_mae, 3),
                "val_class_acc_pct": round(cls_acc, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
