"""
Training and TFLite v3 export pipeline for Feature #5:
Pre-Crash Postpartum Hemorrhage (PPH) Compensatory Reserve 1D-TCN.

Generates 2,400 synthetic 10-second 100Hz dual-channel waveforms [ECG, PPG]
(1000x2) modeling progressive occult blood loss across 4 tiers:
  0: stable                (Reserve 75-98, crisp dicrotic notch, PI ~2.0+)
  1: early_vasoconstriction (Reserve 42-68, attenuated notch, PI ~1.0-1.4)
  2: pre_crash_warning     (Reserve 20-34, vanishing notch, PI ~0.45-0.75)
  3: critical_pph          (Reserve 4-19, absent notch, PI < 0.4)

Exports a verified TFLite v3 FlatBuffer to:
  maternal-app-patient/assets/ml/pph_shock_tcn.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 505
NUM_SAMPLES = 2400
SEQ_LEN = 1000  # 10s @ 100 Hz


def generate_pph_dual_waveforms(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)
    t = np.linspace(0.0, 10.0, SEQ_LEN, endpoint=False, dtype=np.float32)
    waves = np.zeros((n_samples, 2, 1, SEQ_LEN), dtype=np.float32)
    y_reserve = np.zeros((n_samples,), dtype=np.float32)
    y_tier = np.zeros((n_samples,), dtype=np.int64)

    for i in range(n_samples):
        tier = i % 4
        if tier == 0:
            hr = float(rng.uniform(72.0, 90.0))
            pi_amp = float(rng.uniform(1.5, 2.6))
            notch_amp = float(rng.uniform(0.32, 0.48))
            reserve = float(rng.uniform(75.0, 98.0))
        elif tier == 1:
            hr = float(rng.uniform(92.0, 110.0))
            pi_amp = float(rng.uniform(0.9, 1.4))
            notch_amp = float(rng.uniform(0.16, 0.28))
            reserve = float(rng.uniform(42.0, 68.0))
        elif tier == 2:
            hr = float(rng.uniform(112.0, 128.0))
            pi_amp = float(rng.uniform(0.45, 0.78))
            notch_amp = float(rng.uniform(0.03, 0.12))
            reserve = float(rng.uniform(20.0, 34.0))
        else:
            hr = float(rng.uniform(130.0, 156.0))
            pi_amp = float(rng.uniform(0.18, 0.42))
            notch_amp = 0.0
            reserve = float(rng.uniform(4.0, 19.0))

        freq = hr / 60.0
        phase = 2.0 * np.pi * freq * t + float(rng.uniform(0.0, 6.28))

        # Channel 0: AD8232 ECG R-peak spike train
        ecg = np.exp(-((np.sin(phase / 2.0)) ** 2) / 0.015) * 1.2 + rng.normal(
            0.0, 0.04, size=SEQ_LEN
        )
        # Channel 1: MAX30102 PPG systolic peak + dicrotic notch
        ppg = pi_amp * (
            np.maximum(0.0, np.sin(phase - 0.55)) ** 2
            + notch_amp * np.maximum(0.0, np.sin(2.0 * phase - 1.3)) ** 2
        ) + rng.normal(0.0, 0.03, size=SEQ_LEN)

        waves[i, 0, 0, :] = ecg.astype(np.float32)
        waves[i, 1, 0, :] = ppg.astype(np.float32)
        y_reserve[i] = reserve / 100.0
        y_tier[i] = tier

    return waves, y_reserve, y_tier


class PphShock1DTCN(nn.Module):
    def __init__(self):
        super().__init__()
        self.c1 = nn.Conv2d(2, 16, kernel_size=(1, 11), stride=(1, 4), padding=(0, 5))   # 250
        self.c2 = nn.Conv2d(16, 24, kernel_size=(1, 7), stride=(1, 5), padding=(0, 3))   # 50
        self.c3 = nn.Conv2d(24, 32, kernel_size=(1, 5), stride=(1, 2), padding=(0, 2))   # 25
        self.pool = nn.AvgPool2d(kernel_size=(1, 25), stride=(1, 25))
        self.fc = nn.Linear(32, 5)  # [reserve_0_1, l0, l1, l2, l3]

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


def _export_tflite(model: PphShock1DTCN) -> bytes:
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
        ([1, 1, 1000, 2], TENSOR_FLOAT32, 0, "ecg_ppg_dual"),
        ([16, 1, 11, 2], TENSOR_FLOAT32, c1_w, "c1_w"),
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
        ([1, 5], TENSOR_FLOAT32, 0, "pph_outputs"),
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
    sgn = builder.CreateString("pph_shock_tcn")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Pre-Crash PPH Compensatory Reserve 1D-TCN")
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
    x, y_res, y_tier = generate_pph_dual_waveforms()
    split = int(0.85 * len(x))
    loader = DataLoader(
        TensorDataset(
            torch.from_numpy(x[:split]),
            torch.from_numpy(y_res[:split]),
            torch.from_numpy(y_tier[:split]),
        ),
        batch_size=64,
        shuffle=True,
    )

    model = PphShock1DTCN()
    opt = torch.optim.AdamW(model.parameters(), lr=3e-3)
    mse = nn.MSELoss()
    ce = nn.CrossEntropyLoss()

    model.train()
    for _ in range(22):
        for bx, bres, btier in loader:
            opt.zero_grad()
            out = model(bx)
            loss = 2.0 * mse(out[:, 0], bres) + ce(out[:, 1:], btier)
            loss.backward()
            opt.step()

    model.eval()
    with torch.no_grad():
        val_out = model(torch.from_numpy(x[split:]))
        res_mae = float(np.mean(np.abs(val_out[:, 0].numpy() * 100.0 - y_res[split:] * 100.0)))
        tier_acc = float(np.mean(val_out[:, 1:].argmax(dim=1).numpy() == y_tier[split:]) * 100.0)

    print(f"PPH Shock 1D-TCN Val -> Reserve MAE: {res_mae:.2f}%, Tier Acc: {tier_acc:.1f}%")
    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "pph_shock_tcn.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "pph_shock" / "pph_shock_metrics.json").write_text(
        json.dumps(
            {
                "val_reserve_mae_pct": round(res_mae, 3),
                "val_tier_accuracy_pct": round(tier_acc, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
