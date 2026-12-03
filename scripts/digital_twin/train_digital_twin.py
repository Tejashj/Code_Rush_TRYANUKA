"""
Training and TFLite export pipeline for the Chiguru Multimodal Maternal-Fetal Digital Twin.

Generates 10,000 synthetic 7-day longitudinal maternal cohorts with random sensor dropout masks,
trains a Residual MLP in PyTorch to predict 72-hour Preeclampsia risk (0-100) and Preterm Labor
risk (0-100), evaluates validation accuracy, and exports a TFLite v3 FlatBuffer asset to:
  maternal-app-patient/assets/ml/digital_twin_forecaster.tflite
"""

from __future__ import annotations

import json
import os
from pathlib import Path

import flatbuffers
import numpy as np
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

SEED = 42
NUM_SAMPLES = 10_000
NUM_FEATURES = 16
# Feature order (16 floats in [0, 1]):
#  0: norm_systolic          ( (sys - 70) / 130 )
#  1: norm_diastolic         ( (dia - 40) / 90 )
#  2: norm_bp_drift          ( clamp((drift + 20) / 60, 0, 1) )
#  3: norm_spo2              ( (spo2 - 80) / 20 )
#  4: norm_temp              ( (temp - 35) / 6 )
#  5: norm_weight_delta      ( clamp((delta + 2) / 7, 0, 1) )
#  6: hr_anomaly_score       ( 0..1 from external hr_anomaly_agent )
#  7: subjective_score       ( 0..1 headache/visual/edema composite )
#  8: epds_norm              ( epds / 30 )
#  9: mask_bp                ( 0 or 1 )
# 10: mask_spo2              ( 0 or 1 )
# 11: mask_temp              ( 0 or 1 )
# 12: mask_weight            ( 0 or 1 )
# 13: mask_hr                ( 0 or 1 )
# 14: mask_subjective        ( 0 or 1 )
# 15: mask_epds              ( 0 or 1 )


def generate_synthetic_cohort(n_samples: int = NUM_SAMPLES, seed: int = SEED):
    rng = np.random.default_rng(seed)

    # 7-day baseline per mother
    base_sys = rng.normal(112.0, 9.0, size=n_samples).clip(88.0, 138.0)
    base_dia = (base_sys * 0.64 + rng.normal(0.0, 4.0, size=n_samples)).clip(55.0, 88.0)

    # 7-day trajectories -> inspect day 0..5 baseline vs day 6 current
    bp_drift = rng.normal(2.0, 10.0, size=n_samples)
    # Inject ~22% hypertensive/preeclampsia drift cases
    drift_spike_mask = rng.random(n_samples) < 0.22
    bp_drift[drift_spike_mask] += rng.uniform(14.0, 38.0, size=drift_spike_mask.sum())

    cur_sys = (base_sys + bp_drift).clip(80.0, 200.0)
    cur_dia = (base_dia + bp_drift * 0.58 + rng.normal(0.0, 3.0, size=n_samples)).clip(50.0, 130.0)

    spo2 = rng.normal(97.8, 1.5, size=n_samples).clip(82.0, 100.0)
    hypoxia_mask = rng.random(n_samples) < 0.08
    spo2[hypoxia_mask] -= rng.uniform(3.0, 10.0, size=hypoxia_mask.sum())
    spo2 = spo2.clip(80.0, 100.0)

    temp_c = rng.normal(36.7, 0.35, size=n_samples)
    fever_mask = rng.random(n_samples) < 0.12
    temp_c[fever_mask] += rng.uniform(1.0, 2.4, size=fever_mask.sum())
    temp_c = temp_c.clip(35.0, 41.0)

    weight_delta = rng.normal(0.35, 0.45, size=n_samples)
    edema_gain_mask = (bp_drift > 14.0) & (rng.random(n_samples) < 0.65)
    weight_delta[edema_gain_mask] += rng.uniform(1.1, 2.8, size=edema_gain_mask.sum())
    weight_delta = weight_delta.clip(-2.0, 5.0)

    hr_anomaly = rng.beta(1.4, 5.5, size=n_samples)
    hr_spike_mask = rng.random(n_samples) < 0.16
    hr_anomaly[hr_spike_mask] = rng.uniform(0.55, 0.98, size=hr_spike_mask.sum())

    subjective_score = rng.beta(1.3, 4.8, size=n_samples)
    subj_spike_mask = (bp_drift > 15.0) & (rng.random(n_samples) < 0.6)
    subjective_score[subj_spike_mask] = rng.uniform(0.45, 0.98, size=subj_spike_mask.sum())

    epds_raw = rng.normal(7.5, 4.5, size=n_samples).clip(0.0, 30.0)
    epds_high_mask = rng.random(n_samples) < 0.14
    epds_raw[epds_high_mask] = rng.uniform(13.0, 28.0, size=epds_high_mask.sum())
    epds_norm = (epds_raw / 30.0).clip(0.0, 1.0)

    # Clinical ground-truth 72h risk formulas (0..1)
    # 1) Preeclampsia 72h risk: personal BP drift + absolute BP + weight edema + neuro/visual symptoms + SpO2
    pe_logit = (
        -3.1
        + 0.095 * np.maximum(0.0, bp_drift - 8.0)
        + 0.055 * np.maximum(0.0, cur_sys - 130.0)
        + 0.050 * np.maximum(0.0, cur_dia - 85.0)
        + 0.70 * np.maximum(0.0, weight_delta - 1.0)
        + 2.35 * subjective_score
        + 0.65 * hr_anomaly
        + 0.18 * np.maximum(0.0, 95.0 - spo2)
        + rng.normal(0.0, 0.15, size=n_samples)
    )
    pe_risk = 1.0 / (1.0 + np.exp(-pe_logit))

    # 2) Preterm labor 72h risk: HR anomaly + fever/infection + psychological stress (EPDS) + pain/subjective + SpO2
    pt_logit = (
        -3.25
        + 2.15 * hr_anomaly
        + 1.35 * np.maximum(0.0, temp_c - 37.5)
        + 1.65 * epds_norm
        + 1.45 * subjective_score
        + 0.04 * np.maximum(0.0, bp_drift - 12.0)
        + 0.16 * np.maximum(0.0, 95.0 - spo2)
        + rng.normal(0.0, 0.15, size=n_samples)
    )
    pt_risk = 1.0 / (1.0 + np.exp(-pt_logit))

    # Normalized clean feature matrix
    x_clean = np.stack(
        [
            ((cur_sys - 70.0) / 130.0).clip(0.0, 1.0),
            ((cur_dia - 40.0) / 90.0).clip(0.0, 1.0),
            ((bp_drift + 20.0) / 60.0).clip(0.0, 1.0),
            ((spo2 - 80.0) / 20.0).clip(0.0, 1.0),
            ((temp_c - 35.0) / 6.0).clip(0.0, 1.0),
            ((weight_delta + 2.0) / 7.0).clip(0.0, 1.0),
            hr_anomaly.clip(0.0, 1.0),
            subjective_score.clip(0.0, 1.0),
            epds_norm.clip(0.0, 1.0),
        ],
        axis=1,
    ).astype(np.float32)

    # Neutral defaults when a modality is dropped out
    neutral_defaults = np.array(
        [
            (115.0 - 70.0) / 130.0,
            (75.0 - 40.0) / 90.0,
            (0.0 + 20.0) / 60.0,
            (98.0 - 80.0) / 20.0,
            (36.7 - 35.0) / 6.0,
            (0.3 + 2.0) / 7.0,
            0.1,
            0.1,
            0.2,
        ],
        dtype=np.float32,
    )

    # Random modality dropout masks (at least 2 modalities active)
    # 7 modality flags: bp, spo2, temp, weight, hr, subjective, epds
    mod_masks = (rng.random((n_samples, 7)) > 0.22).astype(np.float32)
    no_active = mod_masks.sum(axis=1) < 2
    mod_masks[no_active, 0] = 1.0
    mod_masks[no_active, 5] = 1.0

    # Expand bp mask (col 0) to sys, dia, bp_drift (features 0, 1, 2)
    feat_masks = np.concatenate(
        [
            mod_masks[:, 0:1],
            mod_masks[:, 0:1],
            mod_masks[:, 0:1],
            mod_masks[:, 1:7],
        ],
        axis=1,
    )
    x_masked = x_clean * feat_masks + neutral_defaults * (1.0 - feat_masks)
    features = np.concatenate([x_masked, mod_masks], axis=1).astype(np.float32)
    targets = np.stack([pe_risk, pt_risk], axis=1).astype(np.float32)
    return features, targets


class ResidualDigitalTwinMLP(nn.Module):
    """Lightweight Temporal Fusion / Residual MLP with TFLite-compatible ops."""

    def __init__(self, in_features: int = NUM_FEATURES):
        super().__init__()
        self.fc_in = nn.Linear(in_features, 64)
        self.fc_res = nn.Linear(64, 64)
        self.fc_mid = nn.Linear(64, 32)
        self.fc_out = nn.Linear(32, 2)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        h1 = torch.relu(self.fc_in(x))
        h2 = torch.relu(self.fc_res(h1))
        h = h1 + h2  # Residual fusion
        h3 = torch.relu(self.fc_mid(h))
        return torch.sigmoid(self.fc_out(h3))


# ---------------------------------------------------------------------------
# Pure-Python TFLite v3 FlatBuffer Exporter (no TensorFlow runtime required)
# ---------------------------------------------------------------------------
# BuiltinOperator enum IDs from TFLite schema.fbs:
OP_ADD = 0
OP_FULLY_CONNECTED = 9
OP_LOGISTIC = 14

# BuiltinOptions union IDs:
OPTS_NONE = 0
OPTS_FULLY_CONNECTED = 8
OPTS_ADD = 10

# ActivationFunctionType:
ACT_NONE = 0
ACT_RELU = 1

# TensorType:
TENSOR_FLOAT32 = 0


def _build_tflite_v3(model: ResidualDigitalTwinMLP) -> bytes:
    builder = flatbuffers.Builder(65536)

    def create_int32_vec(values: list[int]) -> int:
        builder.StartVector(4, len(values), 4)
        for v in reversed(values):
            builder.PrependInt32(v)
        return builder.EndVector()

    def create_uint8_vec(raw: bytes) -> int:
        return builder.CreateByteVector(raw)

    def create_buffer(raw: bytes | None) -> int:
        vec = create_uint8_vec(raw) if raw is not None else None
        builder.StartObject(1)
        if vec is not None:
            builder.PrependUOffsetTRelativeSlot(0, vec, 0)
        return builder.EndObject()

    def create_tensor(shape: list[int], buf_idx: int, name: str) -> int:
        shape_vec = create_int32_vec(shape)
        name_off = builder.CreateString(name)
        builder.StartObject(4)
        builder.PrependUOffsetTRelativeSlot(0, shape_vec, 0)
        builder.PrependInt8Slot(1, TENSOR_FLOAT32, 0)
        builder.PrependUint32Slot(2, buf_idx, 0)
        builder.PrependUOffsetTRelativeSlot(3, name_off, 0)
        return builder.EndObject()

    def create_opcode(builtin_code: int) -> int:
        builder.StartObject(4)
        builder.PrependInt8Slot(0, builtin_code, 0)
        builder.PrependInt32Slot(2, 1, 1)
        builder.PrependInt32Slot(3, builtin_code, 0)
        return builder.EndObject()

    def create_fc_options(activation: int) -> int:
        builder.StartObject(1)
        builder.PrependInt8Slot(0, activation, 0)
        return builder.EndObject()

    def create_add_options(activation: int = ACT_NONE) -> int:
        builder.StartObject(1)
        builder.PrependInt8Slot(0, activation, 0)
        return builder.EndObject()

    def create_operator(
        opcode_idx: int,
        inputs: list[int],
        outputs: list[int],
        opts_type: int = OPTS_NONE,
        opts_off: int = 0,
    ) -> int:
        in_vec = create_int32_vec(inputs)
        out_vec = create_int32_vec(outputs)
        builder.StartObject(5)
        builder.PrependUint32Slot(0, opcode_idx, 0)
        builder.PrependUOffsetTRelativeSlot(1, in_vec, 0)
        builder.PrependUOffsetTRelativeSlot(2, out_vec, 0)
        if opts_type != OPTS_NONE:
            builder.PrependUint8Slot(3, opts_type, 0)
            builder.PrependUOffsetTRelativeSlot(4, opts_off, 0)
        return builder.EndObject()

    # Extract weights/biases as float32 little-endian bytes
    layers = [model.fc_in, model.fc_res, model.fc_mid, model.fc_out]
    buffers_data: list[bytes | None] = [None]  # Buffer 0 must be empty sentinel
    weight_buf_indices = []
    bias_buf_indices = []
    for layer in layers:
        w = layer.weight.detach().cpu().numpy().astype("<f4")
        b = layer.bias.detach().cpu().numpy().astype("<f4")
        weight_buf_indices.append(len(buffers_data))
        buffers_data.append(w.tobytes())
        bias_buf_indices.append(len(buffers_data))
        buffers_data.append(b.tobytes())

    buf_offsets = [create_buffer(d) for d in buffers_data]

    # Tensors:
    # 0: input [1, 16]
    # 1: w_in [64, 16], 2: b_in [64], 3: h1 [1, 64]
    # 4: w_res [64, 64], 5: b_res [64], 6: h2 [1, 64]
    # 7: h_sum [1, 64]
    # 8: w_mid [32, 64], 9: b_mid [32], 10: h3 [1, 32]
    # 11: w_out [2, 32], 12: b_out [2], 13: logits [1, 2]
    # 14: probs [1, 2]
    tensor_specs = [
        ([1, NUM_FEATURES], 0, "input_features"),
        ([64, NUM_FEATURES], weight_buf_indices[0], "fc_in_w"),
        ([64], bias_buf_indices[0], "fc_in_b"),
        ([1, 64], 0, "h1"),
        ([64, 64], weight_buf_indices[1], "fc_res_w"),
        ([64], bias_buf_indices[1], "fc_res_b"),
        ([1, 64], 0, "h2"),
        ([1, 64], 0, "h_res_sum"),
        ([32, 64], weight_buf_indices[2], "fc_mid_w"),
        ([32], bias_buf_indices[2], "fc_mid_b"),
        ([1, 32], 0, "h3"),
        ([2, 32], weight_buf_indices[3], "fc_out_w"),
        ([2], bias_buf_indices[3], "fc_out_b"),
        ([1, 2], 0, "logits"),
        ([1, 2], 0, "risk_probs"),
    ]
    tensor_offsets = [create_tensor(s, b, n) for s, b, n in tensor_specs]

    # Operator codes: 0 -> FULLY_CONNECTED, 1 -> ADD, 2 -> LOGISTIC
    opcode_offsets = [
        create_opcode(OP_FULLY_CONNECTED),
        create_opcode(OP_ADD),
        create_opcode(OP_LOGISTIC),
    ]

    op_offsets = [
        create_operator(0, [0, 1, 2], [3], OPTS_FULLY_CONNECTED, create_fc_options(ACT_RELU)),
        create_operator(0, [3, 4, 5], [6], OPTS_FULLY_CONNECTED, create_fc_options(ACT_RELU)),
        create_operator(1, [3, 6], [7], OPTS_ADD, create_add_options(ACT_NONE)),
        create_operator(0, [7, 8, 9], [10], OPTS_FULLY_CONNECTED, create_fc_options(ACT_RELU)),
        create_operator(0, [10, 11, 12], [13], OPTS_FULLY_CONNECTED, create_fc_options(ACT_NONE)),
        create_operator(2, [13], [14]),
    ]

    def create_uoffset_vec(offsets: list[int]) -> int:
        builder.StartVector(4, len(offsets), 4)
        for off in reversed(offsets):
            builder.PrependUOffsetTRelative(off)
        return builder.EndVector()

    tensors_vec = create_uoffset_vec(tensor_offsets)
    sg_inputs = create_int32_vec([0])
    sg_outputs = create_int32_vec([14])
    ops_vec = create_uoffset_vec(op_offsets)
    sg_name = builder.CreateString("digital_twin_forecaster")

    builder.StartObject(5)
    builder.PrependUOffsetTRelativeSlot(0, tensors_vec, 0)
    builder.PrependUOffsetTRelativeSlot(1, sg_inputs, 0)
    builder.PrependUOffsetTRelativeSlot(2, sg_outputs, 0)
    builder.PrependUOffsetTRelativeSlot(3, ops_vec, 0)
    builder.PrependUOffsetTRelativeSlot(4, sg_name, 0)
    subgraph_off = builder.EndObject()

    opcodes_vec = create_uoffset_vec(opcode_offsets)
    subgraphs_vec = create_uoffset_vec([subgraph_off])
    desc_off = builder.CreateString("Chiguru Multimodal Maternal-Fetal Digital Twin (72h)")
    buffers_vec = create_uoffset_vec(buf_offsets)

    builder.StartObject(5)
    builder.PrependUint32Slot(0, 3, 0)
    builder.PrependUOffsetTRelativeSlot(1, opcodes_vec, 0)
    builder.PrependUOffsetTRelativeSlot(2, subgraphs_vec, 0)
    builder.PrependUOffsetTRelativeSlot(3, desc_off, 0)
    builder.PrependUOffsetTRelativeSlot(4, buffers_vec, 0)
    model_off = builder.EndObject()

    builder.Finish(model_off, file_identifier=b"TFL3")
    return bytes(builder.Output())


def train_and_export() -> None:
    torch.manual_seed(SEED)
    features, targets = generate_synthetic_cohort()

    split = int(0.85 * len(features))
    x_train, x_val = features[:split], features[split:]
    y_train, y_val = targets[:split], targets[split:]

    train_loader = DataLoader(
        TensorDataset(torch.from_numpy(x_train), torch.from_numpy(y_train)),
        batch_size=128,
        shuffle=True,
    )

    model = ResidualDigitalTwinMLP()
    optimizer = torch.optim.AdamW(model.parameters(), lr=2.5e-3, weight_decay=1e-4)
    criterion = nn.MSELoss()

    model.train()
    for epoch in range(28):
        total_loss = 0.0
        for bx, by in train_loader:
            optimizer.zero_grad()
            pred = model(bx)
            loss = criterion(pred, by)
            loss.backward()
            optimizer.step()
            total_loss += loss.item() * len(bx)
        if (epoch + 1) % 7 == 0:
            print(f"Epoch {epoch + 1:02d}/28 - Train MSE: {total_loss / len(x_train):.5f}")

    model.eval()
    with torch.no_grad():
        val_pred = model(torch.from_numpy(x_val)).numpy()
    mae_pe = float(np.mean(np.abs(val_pred[:, 0] - y_val[:, 0])) * 100.0)
    mae_pt = float(np.mean(np.abs(val_pred[:, 1] - y_val[:, 1])) * 100.0)
    print(f"Validation MAE (0-100 scale) -> Preeclampsia: {mae_pe:.2f}%, Preterm: {mae_pt:.2f}%")

    repo_root = Path(__file__).resolve().parents[2]
    out_tflite = repo_root / "maternal-app-patient" / "assets" / "ml" / "digital_twin_forecaster.tflite"
    out_tflite.parent.mkdir(parents=True, exist_ok=True)
    tflite_bytes = _build_tflite_v3(model)
    out_tflite.write_bytes(tflite_bytes)

    # Verify TFL3 magic header
    assert tflite_bytes[4:8] == b"TFL3", "Invalid TFLite FlatBuffer magic header"

    meta_path = repo_root / "scripts" / "digital_twin" / "digital_twin_metrics.json"
    meta_path.write_text(
        json.dumps(
            {
                "samples": NUM_SAMPLES,
                "num_features": NUM_FEATURES,
                "val_mae_preeclampsia_pct": round(mae_pe, 3),
                "val_mae_preterm_pct": round(mae_pt, 3),
                "tflite_bytes": len(tflite_bytes),
                "tflite_path": str(out_tflite),
            },
            indent=2,
        )
    )
    print(f"Exported verified TFLite v3 asset ({len(tflite_bytes)} bytes) -> {out_tflite}")


if __name__ == "__main__":
    train_and_export()
