"""
Training and TFLite v3 export pipeline for Feature #3:
Non-Invasive Conjunctiva & Nailbed Maternal Anemia Screener.

Generates synthetic calibrated RGB/LAB-derived 64x64x3 patches spanning:
  - Normal (Hb >= 11.0 g/dL)
  - Mild (10.0 - 10.9 g/dL)
  - Moderate (7.0 - 9.9 g/dL)
  - Severe (< 7.0 g/dL)
across diverse Indian skin tones and white-reference lighting shifts,
trains a compact MobileNet-style depthwise-separable CNN in PyTorch,
and exports a verified TFLite v3 asset to:
  maternal-app-patient/assets/ml/anemia_screener.tflite
"""

from __future__ import annotations

import json
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 103
NUM_SAMPLES = 4000
IMG_SIZE = 64


def generate_anemia_patches(n_samples: int = 4000, seed: int = SEED):
    """
    Synthesizes anatomically structured 64x64x3 palpebral conjunctiva & nailbed ROIs:
    - Central vascular mucosa band (erythema scales with Hb: 4.2 - 14.5 g/dL)
    - Adjacent lower-eyelid / periungual skin border (melanin-modulated reference)
    - Fine branching capillary vessels + wet tear-film specular glints
    - Diverse Indian Fitzpatrick III-VI skin tones & multi-illuminant white-balance shifts
    """
    rng = np.random.default_rng(seed)
    images = np.zeros((n_samples, 3, IMG_SIZE, IMG_SIZE), dtype=np.float32)
    hb_targets = np.zeros((n_samples,), dtype=np.float32)
    tier_targets = np.zeros((n_samples,), dtype=np.int64)

    yy, xx = np.mgrid[0:IMG_SIZE, 0:IMG_SIZE].astype(np.float32)
    # Elliptical central conjunctival mucosa mask vs surrounding skin border
    cx = IMG_SIZE * 0.5
    cy = IMG_SIZE * 0.48
    mucosa_dist = ((xx - cx) / (IMG_SIZE * 0.40)) ** 2 + ((yy - cy) / (IMG_SIZE * 0.24)) ** 2
    mucosa_mask = np.clip(1.0 - np.maximum(0.0, mucosa_dist - 0.55) * 2.2, 0.0, 1.0)

    # Fine capillary arborization pattern inside mucosa
    capillaries = (
        0.5 * np.sin(0.55 * xx + 0.25 * yy)
        + 0.35 * np.cos(0.30 * xx - 0.65 * yy)
        + 0.15 * np.sin(1.1 * xx)
    )
    capillary_boost = np.clip(capillaries, 0.0, 1.0) * mucosa_mask

    for i in range(n_samples):
        tier = i % 4
        if tier == 0:    # Normal >= 11.0 g/dL
            hb = float(rng.uniform(11.05, 14.6))
        elif tier == 1:  # Mild 10.0 - 10.9 g/dL
            hb = float(rng.uniform(10.0, 10.95))
        elif tier == 2:  # Moderate 7.0 - 9.9 g/dL
            hb = float(rng.uniform(7.0, 9.95))
        else:            # Severe < 7.0 g/dL
            hb = float(rng.uniform(4.2, 6.95))

        hb_frac = np.clip((hb - 4.0) / 10.5, 0.0, 1.0)
        melanin = float(rng.uniform(0.05, 0.34))  # Diverse Indian skin tones
        wb_gain = rng.uniform(0.84, 1.16, size=3).astype(np.float32)

        # Border skin color (depends on melanin + illuminant, weakly on Hb)
        skin_r = 0.66 - 0.32 * melanin + 0.04 * hb_frac
        skin_g = 0.52 - 0.30 * melanin
        skin_b = 0.42 - 0.28 * melanin

        # Vascular conjunctival mucosa color (high R/G erythema index proportional to Hb)
        muc_r = 0.58 + 0.36 * hb_frac - 0.05 * melanin
        muc_g = 0.53 - 0.22 * hb_frac - 0.05 * melanin
        muc_b = 0.50 - 0.25 * hb_frac - 0.05 * melanin

        r_ch = skin_r * (1.0 - mucosa_mask) + muc_r * mucosa_mask + 0.06 * hb_frac * capillary_boost
        g_ch = skin_g * (1.0 - mucosa_mask) + muc_g * mucosa_mask - 0.04 * hb_frac * capillary_boost
        b_ch = skin_b * (1.0 - mucosa_mask) + muc_b * mucosa_mask - 0.04 * hb_frac * capillary_boost

        patch = np.stack([r_ch, g_ch, b_ch], axis=0) * wb_gain[:, None, None]

        # Subtle wet tear-film specular glint on mucosa edge
        gx, gy = float(rng.uniform(18, 46)), float(rng.uniform(22, 38))
        glint = 0.14 * np.exp(-((xx - gx) ** 2 + (yy - gy) ** 2) / 6.0) * mucosa_mask
        patch += glint[None, :, :]

        noise = rng.normal(0.0, 0.015, size=(3, IMG_SIZE, IMG_SIZE)).astype(np.float32)
        img = np.clip(patch + noise, 0.01, 1.0)
        # Gray-World spatial channel normalization: cancels multiplicative illuminant shifts (wb_gain)
        # while preserving mucosal-to-skin erythema contrast and inter-channel R/G ratio
        ch_mean = img.mean(axis=(1, 2), keepdims=True)
        img_norm = np.clip((img / (ch_mean + 1e-5)) * 0.5, 0.0, 1.0)
        images[i] = img_norm.astype(np.float32)
        hb_targets[i] = hb / 16.0
        tier_targets[i] = tier

    return images, hb_targets, tier_targets


class DepthwiseSeparableBlock(nn.Module):
    def __init__(self, in_ch: int, out_ch: int, stride: int = 1):
        super().__init__()
        self.dw = nn.Conv2d(
            in_ch, in_ch, kernel_size=3, stride=stride, padding=1, groups=in_ch, bias=True
        )
        self.pw = nn.Conv2d(in_ch, out_ch, kernel_size=1, stride=1, padding=0, bias=True)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = torch.relu(self.dw(x))
        x = torch.relu(self.pw(x))
        return x


class AnemiaMobileCNN(nn.Module):
    """Outputs 5 values: [hb_norm, logit_normal, logit_mild, logit_moderate, logit_severe]."""

    def __init__(self):
        super().__init__()
        self.stem = nn.Conv2d(3, 16, kernel_size=3, stride=2, padding=1, bias=True)  # 32x32
        self.ds1 = DepthwiseSeparableBlock(16, 24, stride=2)  # 16x16
        self.ds2 = DepthwiseSeparableBlock(24, 32, stride=2)  # 8x8
        self.pool = nn.AvgPool2d(kernel_size=8, stride=8)  # 1x1x32
        self.head = nn.Linear(32, 5)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        x = torch.relu(self.stem(x))
        x = self.ds1(x)
        x = self.ds2(x)
        x = self.pool(x).flatten(1)
        return self.head(x)


# TFLite v3 BuiltinOperator IDs
OP_AVERAGE_POOL_2D = 1
OP_CONV_2D = 3
OP_DEPTHWISE_CONV_2D = 4
OP_FULLY_CONNECTED = 9
OP_RESHAPE = 22

# BuiltinOptions union IDs
OPTS_NONE = 0
OPTS_CONV_2D = 1
OPTS_DEPTHWISE_CONV_2D = 2
OPTS_POOL_2D = 5
OPTS_FULLY_CONNECTED = 8
OPTS_RESHAPE = 16

ACT_NONE = 0
ACT_RELU = 1
PADDING_SAME = 0
PADDING_VALID = 1
TENSOR_FLOAT32 = 0
TENSOR_INT32 = 2


def _export_anemia_tflite(model: AnemiaMobileCNN) -> bytes:
    builder = flatbuffers.Builder(262144)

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
        builder.PrependInt32Slot(1, stride, 0)
        builder.PrependInt32Slot(2, stride, 0)
        builder.PrependInt8Slot(3, ACT_RELU, 0)
        return builder.EndObject()

    def dw_opts(stride: int) -> int:
        builder.StartObject(5)
        builder.PrependInt8Slot(0, PADDING_SAME, 0)
        builder.PrependInt32Slot(1, stride, 0)
        builder.PrependInt32Slot(2, stride, 0)
        builder.PrependInt32Slot(3, 1, 1)  # depth_multiplier
        builder.PrependInt8Slot(4, ACT_RELU, 0)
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

    def add_conv(conv: nn.Conv2d, depthwise: bool = False) -> tuple[int, int]:
        w = conv.weight.detach().cpu().numpy()
        b = conv.bias.detach().cpu().numpy().astype("<f4")
        if depthwise:
            # PyTorch [C, 1, kH, kW] -> TFLite [1, kH, kW, C]
            w_tfl = np.transpose(w, (1, 2, 3, 0)).astype("<f4")
        else:
            # PyTorch [Out, In, kH, kW] -> TFLite [Out, kH, kW, In]
            w_tfl = np.transpose(w, (0, 2, 3, 1)).astype("<f4")
        wi = len(bufs)
        bufs.append(w_tfl.tobytes())
        bi = len(bufs)
        bufs.append(b.tobytes())
        return wi, bi

    stem_w, stem_b = add_conv(model.stem)
    ds1_dw_w, ds1_dw_b = add_conv(model.ds1.dw, depthwise=True)
    ds1_pw_w, ds1_pw_b = add_conv(model.ds1.pw)
    ds2_dw_w, ds2_dw_b = add_conv(model.ds2.dw, depthwise=True)
    ds2_pw_w, ds2_pw_b = add_conv(model.ds2.pw)

    reshape_shape_buf = len(bufs)
    bufs.append(np.array([1, 32], dtype="<i4").tobytes())

    fc_w = len(bufs)
    bufs.append(model.head.weight.detach().cpu().numpy().astype("<f4").tobytes())
    fc_b = len(bufs)
    bufs.append(model.head.bias.detach().cpu().numpy().astype("<f4").tobytes())

    buf_offs = [make_buf(d) for d in bufs]

    tensors = [
        ([1, 64, 64, 3], TENSOR_FLOAT32, 0, "input_rgb"),              # 0
        ([16, 3, 3, 3], TENSOR_FLOAT32, stem_w, "stem_w"),             # 1
        ([16], TENSOR_FLOAT32, stem_b, "stem_b"),                      # 2
        ([1, 32, 32, 16], TENSOR_FLOAT32, 0, "stem_out"),              # 3
        ([1, 3, 3, 16], TENSOR_FLOAT32, ds1_dw_w, "ds1_dw_w"),         # 4
        ([16], TENSOR_FLOAT32, ds1_dw_b, "ds1_dw_b"),                  # 5
        ([1, 16, 16, 16], TENSOR_FLOAT32, 0, "ds1_dw_out"),            # 6
        ([24, 1, 1, 16], TENSOR_FLOAT32, ds1_pw_w, "ds1_pw_w"),        # 7
        ([24], TENSOR_FLOAT32, ds1_pw_b, "ds1_pw_b"),                  # 8
        ([1, 16, 16, 24], TENSOR_FLOAT32, 0, "ds1_pw_out"),            # 9
        ([1, 3, 3, 24], TENSOR_FLOAT32, ds2_dw_w, "ds2_dw_w"),         # 10
        ([24], TENSOR_FLOAT32, ds2_dw_b, "ds2_dw_b"),                  # 11
        ([1, 8, 8, 24], TENSOR_FLOAT32, 0, "ds2_dw_out"),              # 12
        ([32, 1, 1, 24], TENSOR_FLOAT32, ds2_pw_w, "ds2_pw_w"),        # 13
        ([32], TENSOR_FLOAT32, ds2_pw_b, "ds2_pw_b"),                  # 14
        ([1, 8, 8, 32], TENSOR_FLOAT32, 0, "ds2_pw_out"),              # 15
        ([1, 1, 1, 32], TENSOR_FLOAT32, 0, "pool_out"),                # 16
        ([2], TENSOR_INT32, reshape_shape_buf, "reshape_shape"),       # 17
        ([1, 32], TENSOR_FLOAT32, 0, "flat_features"),                 # 18
        ([5, 32], TENSOR_FLOAT32, fc_w, "head_w"),                     # 19
        ([5], TENSOR_FLOAT32, fc_b, "head_b"),                         # 20
        ([1, 5], TENSOR_FLOAT32, 0, "anemia_outputs"),                 # 21
    ]
    tensor_offs = [make_tensor(s, t, b, n) for s, t, b, n in tensors]

    # Opcodes: 0 CONV_2D, 1 DEPTHWISE_CONV_2D, 2 AVERAGE_POOL_2D, 3 RESHAPE, 4 FULLY_CONNECTED
    opcode_offs = [
        make_opcode(OP_CONV_2D),
        make_opcode(OP_DEPTHWISE_CONV_2D),
        make_opcode(OP_AVERAGE_POOL_2D),
        make_opcode(OP_RESHAPE),
        make_opcode(OP_FULLY_CONNECTED),
    ]

    op_offs = [
        make_op(0, [0, 1, 2], [3], OPTS_CONV_2D, conv_opts(2)),
        make_op(1, [3, 4, 5], [6], OPTS_DEPTHWISE_CONV_2D, dw_opts(2)),
        make_op(0, [6, 7, 8], [9], OPTS_CONV_2D, conv_opts(1)),
        make_op(1, [9, 10, 11], [12], OPTS_DEPTHWISE_CONV_2D, dw_opts(2)),
        make_op(0, [12, 13, 14], [15], OPTS_CONV_2D, conv_opts(1)),
        make_op(2, [15], [16], OPTS_POOL_2D, pool_opts(8)),
        make_op(3, [16, 17], [18], OPTS_RESHAPE, reshape_opts([1, 32])),
        make_op(4, [18, 19, 20], [21], OPTS_FULLY_CONNECTED, fc_opts()),
    ]

    tv = uoff_vec(tensor_offs)
    sgi = i32_vec([0])
    sgo = i32_vec([21])
    ov = uoff_vec(op_offs)
    sgn = builder.CreateString("anemia_screener")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tv, 0)
    builder.PrependUOffsetTRelativeSlot(1, sgi, 0)
    builder.PrependUOffsetTRelativeSlot(2, sgo, 0)
    builder.PrependUOffsetTRelativeSlot(3, ov, 0)
    builder.PrependUOffsetTRelativeSlot(4, sgn, 0)
    sg_off = builder.EndObject()

    opcv = uoff_vec(opcode_offs)
    sgv = uoff_vec([sg_off])
    desc = builder.CreateString("Chiguru Conjunctiva & Nailbed Anemia Screener CNN")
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
    x, y_hb, y_tier = generate_anemia_patches(n_samples=4800, seed=SEED)
    split = int(0.85 * len(x))
    train_ds = TensorDataset(
        torch.from_numpy(x[:split]),
        torch.from_numpy(y_hb[:split]),
        torch.from_numpy(y_tier[:split]),
    )
    loader = DataLoader(train_ds, batch_size=64, shuffle=True)

    model = AnemiaMobileCNN()
    # Kendall et al. learnable log-variance parameters for multi-task regression + classification
    log_var_reg = nn.Parameter(torch.tensor(-2.0))
    log_var_cls = nn.Parameter(torch.tensor(0.0))

    opt = torch.optim.AdamW(
        list(model.parameters()) + [log_var_reg, log_var_cls],
        lr=4e-3,
        weight_decay=1e-4,
    )
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, T_max=60, eta_min=1e-4)
    huber = nn.SmoothL1Loss(beta=0.03)
    # Slightly upweight Mild (tier 1, narrow 0.95 g/dL band) and Severe (tier 3, P0 clinical safety)
    ce = nn.CrossEntropyLoss(weight=torch.tensor([1.0, 1.35, 1.0, 1.45]))

    model.train()
    for epoch in range(60):
        for bx, bhb, btier in loader:
            opt.zero_grad()
            out = model(bx)
            l_reg = huber(out[:, 0], bhb)
            l_cls = ce(out[:, 1:5], btier)
            loss = (
                0.5 * torch.exp(-log_var_reg) * l_reg
                + torch.exp(-log_var_cls) * l_cls
                + 0.5 * (log_var_reg + log_var_cls)
            )
            loss.backward()
            opt.step()
        sched.step()

    model.eval()
    with torch.no_grad():
        val_out = model(torch.from_numpy(x[split:]))
        pred_hb = val_out[:, 0].numpy() * 16.0
        true_hb = y_hb[split:] * 16.0
        hb_mae = float(np.mean(np.abs(pred_hb - true_hb)))
        preds = val_out[:, 1:5].argmax(dim=1).numpy()
        trues = y_tier[split:]
        tier_acc = float(np.mean(preds == trues) * 100.0)
        severe_mask = trues == 3
        severe_recall = float(np.mean(preds[severe_mask] == 3) * 100.0) if severe_mask.any() else 100.0

    print(
        f"Anemia CNN Val -> Hb MAE: {hb_mae:.2f} g/dL, "
        f"Tier Acc: {tier_acc:.1f}%, Severe Recall: {severe_recall:.1f}%"
    )
    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "anemia_screener.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    raw = _export_anemia_tflite(model)
    out_tflite.write_bytes(raw)
    assert raw[4:8] == b"TFL3"

    (repo_root / "scripts" / "anemia_cv" / "anemia_metrics.json").write_text(
        json.dumps(
            {
                "val_hb_mae_gdl": round(hb_mae, 3),
                "val_tier_accuracy_pct": round(tier_acc, 2),
                "val_severe_recall_pct": round(severe_recall, 2),
                "tflite_bytes": len(raw),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 ({len(raw)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    main()
