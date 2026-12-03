"""
Unified Clinical ML & Edge Runtime Benchmark Suite for Chiguru.
Evaluates all compiled TFLite models via tf.lite.Interpreter on held-out
validation splits and exports clinical_ml_benchmark.json.
"""

from __future__ import annotations

import json
import sys
import time
from pathlib import Path

import numpy as np
import tensorflow as tf
from sklearn.metrics import (
    average_precision_score,
    f1_score,
    roc_auc_score,
)

REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "scripts"))


def softmax(logits: np.ndarray) -> np.ndarray:
    e = np.exp(logits - np.max(logits, axis=-1, keepdims=True))
    return e / np.sum(e, axis=-1, keepdims=True)


def expected_calibration_error(probs: np.ndarray, y_true: np.ndarray, n_bins: int = 10) -> float:
    confidences = np.max(probs, axis=1)
    predictions = np.argmax(probs, axis=1)
    accuracies = (predictions == y_true).astype(np.float32)
    bins = np.linspace(0.0, 1.0, n_bins + 1)
    ece = 0.0
    for b0, b1 in zip(bins[:-1], bins[1:]):
        mask = (confidences > b0) & (confidences <= b1)
        if np.any(mask):
            ece += np.abs(np.mean(accuracies[mask]) - np.mean(confidences[mask])) * np.mean(mask)
    return float(ece)


def run_tflite_batch(model_path: Path, x_batch: np.ndarray) -> tuple[np.ndarray, float]:
    interp = tf.lite.Interpreter(model_path=str(model_path))
    interp.allocate_tensors()
    in_det = interp.get_input_details()[0]
    out_det = interp.get_output_details()[0]

    # Warmup
    interp.set_tensor(in_det["index"], x_batch[:1].astype(in_det["dtype"]))
    interp.invoke()

    outputs = []
    t0 = time.perf_counter()
    for i in range(len(x_batch)):
        interp.set_tensor(in_det["index"], x_batch[i : i + 1].astype(in_det["dtype"]))
        interp.invoke()
        outputs.append(interp.get_tensor(out_det["index"])[0].copy())
    lat_ms = (time.perf_counter() - t0) * 1000.0 / max(1, len(x_batch))
    return np.asarray(outputs, dtype=np.float32), float(lat_ms)


def eval_multiclass(probs: np.ndarray, y_true: np.ndarray, critical_classes: list[int]) -> dict:
    preds = np.argmax(probs, axis=1)
    acc = float(np.mean(preds == y_true) * 100.0)
    macro_f1 = float(f1_score(y_true, preds, average="macro", zero_division=0))
    n_cls = probs.shape[1]
    y_oh = np.eye(n_cls)[y_true]
    auroc = float(roc_auc_score(y_oh, probs, average="macro", multi_class="ovr"))
    prauc = float(average_precision_score(y_oh, probs, average="macro"))
    ece = expected_calibration_error(probs, y_true)

    crit_mask = np.isin(y_true, critical_classes)
    crit_recall = (
        float(np.mean(np.isin(preds[crit_mask], critical_classes)) * 100.0)
        if np.any(crit_mask)
        else 100.0
    )
    return {
        "accuracy_pct": round(acc, 2),
        "macro_f1": round(macro_f1, 4),
        "macro_auroc": round(auroc, 4),
        "macro_prauc": round(prauc, 4),
        "critical_sensitivity_pct": round(crit_recall, 2),
        "ece": round(ece, 4),
    }


def main() -> None:
    assets_dir = REPO_ROOT / "maternal-app-patient" / "assets" / "ml"
    report: dict[str, dict] = {}

    # 1. Anemia Vision Screener (NCHW -> NHWC)
    from anemia_cv.train_anemia_cnn import generate_anemia_patches
    x_an, y_hb, y_tier = generate_anemia_patches(n_samples=1200, seed=901)
    x_an_nhwc = np.transpose(x_an, (0, 2, 3, 1))
    out_an, lat_an = run_tflite_batch(assets_dir / "anemia_screener.tflite", x_an_nhwc)
    hb_mae = float(np.mean(np.abs(out_an[:, 0] * 16.0 - y_hb * 16.0)))
    report["anemia_screener.tflite"] = {
        "size_kb": round((assets_dir / "anemia_screener.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_an, 3),
        "hb_mae_gdl": round(hb_mae, 3),
        **eval_multiclass(softmax(out_an[:, 1:5]), y_tier, critical_classes=[2, 3]),
    }

    # 2. Blood Loss Pad CNN
    from blood_loss_cv.train_blood_loss_cv import generate_pad_patches
    x_bl, y_vol, y_st = generate_pad_patches(n_samples=1000, seed=902)
    x_bl_nhwc = np.transpose(x_bl, (0, 2, 3, 1))
    out_bl, lat_bl = run_tflite_batch(assets_dir / "blood_loss_pad_cnn.tflite", x_bl_nhwc)
    vol_mae = float(np.mean(np.abs(out_bl[:, 0] * 400.0 - y_vol * 400.0)))
    report["blood_loss_pad_cnn.tflite"] = {
        "size_kb": round((assets_dir / "blood_loss_pad_cnn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_bl, 3),
        "qbl_mae_ml": round(vol_mae, 2),
        **eval_multiclass(softmax(out_bl[:, 1:6]), y_st, critical_classes=[3, 4]),
    }

    # 3. Postnatal Vision CNN
    from postnatal_vision.train_postnatal_vision import generate_postnatal_patches
    x_pn, y_bi, y_jz, y_ws = generate_postnatal_patches(n_samples=1000, seed=903)
    x_pn_nhwc = np.transpose(x_pn, (0, 2, 3, 1))
    out_pn, lat_pn = run_tflite_batch(assets_dir / "postnatal_vision_cnn.tflite", x_pn_nhwc)
    bili_mae = float(np.mean(np.abs(out_pn[:, 0] * 25.0 - y_bi * 25.0)))
    report["postnatal_vision_cnn.tflite"] = {
        "size_kb": round((assets_dir / "postnatal_vision_cnn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_pn, 3),
        "bilirubin_mae_mgdl": round(bili_mae, 3),
        "jaundice": eval_multiclass(softmax(out_pn[:, 1:4]), y_jz, critical_classes=[2]),
        "wound": eval_multiclass(softmax(out_pn[:, 4:8]), y_ws, critical_classes=[2, 3]),
    }

    # 4. Doppler NST 1D-CNN (NCHW [N, 1, 1, 1000] -> NHWC [N, 1, 1000, 1])
    from doppler_nst.train_doppler_nst import generate_doppler_envelopes
    x_dp, y_dreg, y_dcls = generate_doppler_envelopes(n_samples=1200, seed=904)
    x_dp_nhwc = np.transpose(x_dp, (0, 2, 3, 1))
    out_dp, lat_dp = run_tflite_batch(assets_dir / "doppler_nst_1dcnn.tflite", x_dp_nhwc)
    fhr_mae = float(np.mean(np.abs(out_dp[:, 0] * 110.0 - y_dreg[:, 0] * 110.0)))
    stv_mae = float(np.mean(np.abs(out_dp[:, 1] * 25.0 - y_dreg[:, 1] * 25.0)))
    report["doppler_nst_1dcnn.tflite"] = {
        "size_kb": round((assets_dir / "doppler_nst_1dcnn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_dp, 3),
        "fhr_mae_bpm": round(fhr_mae, 2),
        "stv_mae_ms": round(stv_mae, 2),
        **eval_multiclass(softmax(out_dp[:, 2:5]), y_dcls, critical_classes=[2]),
    }

    # 5. Camera rPPG 1D-CNN
    from camera_ppg.train_camera_ppg import generate_ppg_waveforms
    x_ppg, y_ppg = generate_ppg_waveforms(n_samples=1000, seed=905)
    x_ppg_nhwc = np.transpose(x_ppg, (0, 2, 3, 1))
    out_ppg, lat_ppg = run_tflite_batch(assets_dir / "camera_ppg_1dcnn.tflite", x_ppg_nhwc)
    report["camera_ppg_1dcnn.tflite"] = {
        "size_kb": round((assets_dir / "camera_ppg_1dcnn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_ppg, 3),
        "hr_mae_bpm": round(float(np.mean(np.abs(out_ppg[:, 0] - y_ppg[:, 0])) * 140.0), 2),
        "spo2_mae_pct": round(float(np.mean(np.abs(out_ppg[:, 2] - y_ppg[:, 2])) * 15.0), 2),
        "sbp_mae_mmhg": round(float(np.mean(np.abs(out_ppg[:, 3] - y_ppg[:, 3])) * 90.0), 2),
    }

    # 6. Kick & Contraction 1D-TCN
    from kick_contraction.train_kick_contraction import generate_accel_windows
    x_kc, y_kc = generate_accel_windows(n_samples=1000, seed=906)
    x_kc_nhwc = np.transpose(x_kc, (0, 2, 3, 1))
    out_kc, lat_kc = run_tflite_batch(assets_dir / "kick_contraction_tcn.tflite", x_kc_nhwc)
    report["kick_contraction_tcn.tflite"] = {
        "size_kb": round((assets_dir / "kick_contraction_tcn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_kc, 3),
        **eval_multiclass(softmax(out_kc), y_kc, critical_classes=[1, 2]),
    }

    # 7. PPH Shock 1D-TCN
    from pph_shock.train_pph_shock import generate_pph_dual_waveforms
    x_pph, y_res, y_ptier = generate_pph_dual_waveforms(n_samples=1000, seed=907)
    x_pph_nhwc = np.transpose(x_pph, (0, 2, 3, 1))
    out_pph, lat_pph = run_tflite_batch(assets_dir / "pph_shock_tcn.tflite", x_pph_nhwc)
    res_mae = float(np.mean(np.abs(out_pph[:, 0] * 100.0 - y_res * 100.0)))
    report["pph_shock_tcn.tflite"] = {
        "size_kb": round((assets_dir / "pph_shock_tcn.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_pph, 3),
        "reserve_mae_pct": round(res_mae, 2),
        **eval_multiclass(softmax(out_pph[:, 1:5]), y_ptier, critical_classes=[2, 3]),
    }

    # 8. Digital Twin Forecaster
    from digital_twin.train_digital_twin import generate_synthetic_cohort
    x_dt, y_dt = generate_synthetic_cohort(n_samples=1500, seed=908)
    out_dt, lat_dt = run_tflite_batch(assets_dir / "digital_twin_forecaster.tflite", x_dt)
    report["digital_twin_forecaster.tflite"] = {
        "size_kb": round((assets_dir / "digital_twin_forecaster.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_dt, 3),
        "preeclampsia_mae_pct": round(float(np.mean(np.abs(out_dt[:, 0] - y_dt[:, 0])) * 100.0), 2),
        "preterm_mae_pct": round(float(np.mean(np.abs(out_dt[:, 1] - y_dt[:, 1])) * 100.0), 2),
    }

    # 9. Maternal Vitals Autoencoder (Normal vs Clinical Anomaly)
    va_dir = REPO_ROOT / "scripts" / "vitals_anomaly"
    sp = json.loads((va_dir / "scaling_params.json").read_text(encoding="utf-8"))
    lo = np.asarray(sp["min"], dtype=np.float32)
    hi = np.asarray(sp["max"], dtype=np.float32)

    ns = {"np": np}
    exec('''
def normal(n, seed=None):
    if seed: np.random.seed(seed)
    w   = np.random.uniform(4, 40, n)
    return np.column_stack([
        w,
        np.clip(np.random.normal(110, 8, n) + 0.15*(w-20), 90, 120),
        np.clip(np.random.normal(70, 5, n),  60, 80),
        np.clip(np.random.normal(72, 8, n)  + 0.3*(w-4),   60, 95),
        np.clip(np.random.uniform(96,100,n), 95,100),
        np.clip(np.random.normal(36.9,.25,n),36.4,37.5),
        np.clip(np.random.normal(16,1.5,n),  12, 20),
        np.clip(np.random.normal(85, 8, n),  70,100),
        np.clip(np.random.normal(11.5,.8,n) - 0.03*w, 10.5, 14.0),
        np.clip(np.random.normal(65,10, n),  45, 95),
        np.clip(np.random.normal(140,8, n), 110,160),
        np.random.choice([0,0,0,0,1], n),
    ]).astype(np.float32)
def preeclampsia(n, seed=None):
    if seed: np.random.seed(seed)
    w = np.random.uniform(24, 40, n)
    return np.column_stack([
        w,
        np.random.uniform(145,185,n),   # High systolic
        np.random.uniform(92, 115,n),   # High diastolic
        np.random.uniform(95, 130,n),   # Tachycardia
        np.random.uniform(94, 98, n),
        np.random.normal(37.2,.3,n),
        np.random.normal(18,2,n),
        np.random.normal(88,10,n),
        np.random.normal(11,1,n),
        np.random.normal(68,12,n),
        np.random.uniform(110,165,n),
        np.random.choice([2,3],n),      # Heavy proteinuria
    ]).astype(np.float32)
def gest_diabetes(n, seed=None):
    if seed: np.random.seed(seed)
    return np.column_stack([
        np.random.uniform(14,38,n),
        np.random.normal(118,8,n),
        np.random.normal(76,5,n),
        np.random.normal(82,10,n),
        np.random.uniform(95,99,n),
        np.random.normal(37.,.3,n),
        np.random.normal(17,2,n),
        np.random.uniform(140,240,n),   # High glucose
        np.random.normal(11,1,n),
        np.random.normal(78,15,n),
        np.random.uniform(130,165,n),
        np.random.choice([0,1,2],n),
    ]).astype(np.float32)
def anemia(n, seed=None):
    if seed: np.random.seed(seed)
    return np.column_stack([
        np.random.uniform(10,40,n),
        np.random.normal(105,8,n),
        np.random.normal(65,5,n),
        np.random.uniform(100,140,n),   # Compensatory tachycardia
        np.random.uniform(90,96,n),     # Low SpO2
        np.random.normal(37.2,.4,n),
        np.random.uniform(20,28,n),     # High RR
        np.random.normal(82,10,n),
        np.random.uniform(5.0,8.5,n),   # Very low Hgb
        np.random.normal(60,12,n),
        np.random.uniform(115,155,n),
        np.random.choice([0,1],n),
    ]).astype(np.float32)
def sepsis(n, seed=None):
    if seed: np.random.seed(seed)
    return np.column_stack([
        np.random.uniform(8,38,n),
        np.random.normal(115,12,n),
        np.random.normal(70,8,n),
        np.random.uniform(100,145,n),   # High HR
        np.random.uniform(88,94,n),     # Low SpO2
        np.random.uniform(38.5,41.,n),  # Fever
        np.random.uniform(22,35,n),     # High RR
        np.random.normal(95,20,n),
        np.random.normal(10,1.5,n),
        np.random.normal(62,12,n),
        np.random.uniform(160,190,n),   # Fetal tachycardia
        np.random.choice([0,1],n),
    ]).astype(np.float32)
''', ns)
    x_norm_raw = ns["normal"](600, seed=909)
    x_anom_raw = np.vstack([
        ns["preeclampsia"](100, seed=910),
        ns["gest_diabetes"](100, seed=911),
        ns["anemia"](100, seed=912),
        ns["sepsis"](100, seed=913),
    ])
    x_norm = np.clip((x_norm_raw - lo) / (hi - lo + 1e-8), 0.0, 1.0)
    x_anom = np.clip((x_anom_raw - lo) / (hi - lo + 1e-8), 0.0, 1.0)
    x_va = np.vstack([x_norm, x_anom]).astype(np.float32)
    y_va = np.concatenate([np.zeros(len(x_norm), dtype=int), np.ones(len(x_anom), dtype=int)])
    recon_va, lat_va = run_tflite_batch(assets_dir / "maternal_autoencoder.tflite", x_va)
    mse_scores = np.mean((x_va - recon_va) ** 2, axis=1)
    thresh = float(sp.get("anomaly_threshold", 0.05029))
    preds_va = (mse_scores > thresh).astype(int)
    report["maternal_autoencoder.tflite"] = {
        "size_kb": round((assets_dir / "maternal_autoencoder.tflite").stat().st_size / 1024, 1),
        "latency_ms": round(lat_va, 3),
        "auroc": round(float(roc_auc_score(y_va, mse_scores)), 4),
        "prauc": round(float(average_precision_score(y_va, mse_scores)), 4),
        "f1": round(float(f1_score(y_va, preds_va)), 4),
        "anomaly_sensitivity_pct": round(float(np.mean(preds_va[y_va == 1] == 1) * 100.0), 2),
    }

    out_path = REPO_ROOT / "scripts" / "clinical_ml_benchmark.json"
    out_path.write_text(json.dumps(report, indent=2))
    print(json.dumps(report, indent=2))
    print(f"\nSaved unified clinical benchmark -> {out_path}")


if __name__ == "__main__":
    main()
