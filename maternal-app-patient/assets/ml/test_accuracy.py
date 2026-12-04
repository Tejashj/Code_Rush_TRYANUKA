import time
from pathlib import Path
import numpy as np
import tensorflow as tf

ML_DIR = Path(__file__).resolve().parent

def softmax(logits: np.ndarray) -> np.ndarray:
    e = np.exp(logits - np.max(logits, axis=-1, keepdims=True))
    return e / np.sum(e, axis=-1, keepdims=True)

def binary_auroc(y_true_bin: np.ndarray, y_score: np.ndarray) -> float:
    pos = y_score[y_true_bin == 1]
    neg = y_score[y_true_bin == 0]
    if len(pos) == 0 or len(neg) == 0:
        return 1.0
    wins = np.sum(pos[:, None] > neg[None, :]) + 0.5 * np.sum(pos[:, None] == neg[None, :])
    return float(wins / (len(pos) * len(neg)))

def expected_calibration_error(probs: np.ndarray, y_true: np.ndarray, n_bins: int = 10) -> float:
    conf = np.max(probs, axis=1)
    preds = np.argmax(probs, axis=1)
    correct = (preds == y_true).astype(np.float32)
    ece = 0.0
    bins = np.linspace(0.0, 1.0, n_bins + 1)
    for b0, b1 in zip(bins[:-1], bins[1:]):
        mask = (conf > b0) & (conf <= b1) if b0 > 0 else (conf >= b0) & (conf <= b1)
        if np.any(mask):
            ece += (np.sum(mask) / len(y_true)) * abs(np.mean(correct[mask]) - np.mean(conf[mask]))
    return float(ece)

def run_telemetry_accuracy_suite():
    model_path = ML_DIR / "chiguru_sensor_telemetry_1d.tflite"
    if not model_path.exists():
        print(f"[ERROR] Missing {model_path}")
        return

    interp = tf.lite.Interpreter(model_path=str(model_path))
    interp.allocate_tensors()
    in_det = interp.get_input_details()[0]
    out_det = interp.get_output_details()[0]

    # Generate unseen held-out test set (n=1,200, independent seed=2026)
    rng = np.random.default_rng(2026)
    t = np.linspace(0, 6.0, 300, dtype=np.float32)
    n_test = 1200
    X = np.zeros((n_test, 1, 300, 3), dtype=np.float32)
    y_sbp = np.zeros(n_test, dtype=np.float32)
    y_dbp = np.zeros(n_test, dtype=np.float32)
    y_cls = np.zeros(n_test, dtype=np.int32)

    for i in range(n_test):
        cls = i % 3
        y_cls[i] = cls
        sbp = rng.uniform(95.0, 165.0)
        dbp = np.clip(sbp * rng.uniform(0.58, 0.68) + rng.normal(0, 3.0), 55.0, 105.0)
        y_sbp[i] = sbp
        y_dbp[i] = dbp

        ptt_sec = np.clip(0.36 - 0.0014 * sbp, 0.10, 0.28)
        hr_hz = rng.uniform(1.0, 2.1)
        X[i, 0, :, 0] = (
            (np.sin(2 * np.pi * hr_hz * t) ** 7)
            - 0.6 * np.sin(2 * np.pi * hr_hz * (t - ptt_sec))
            + rng.normal(0, 0.04, 300)
        )

        fsr = 0.04 * np.sin(2 * np.pi * 0.25 * t) + rng.normal(0, 0.015, 300)
        if cls == 1:
            for _ in range(rng.integers(1, 3)):
                t0, w, a = rng.uniform(0.6, 5.2), rng.uniform(0.08, 0.16), rng.uniform(0.45, 0.95)
                fsr += a * np.exp(-0.5 * ((t - t0) / w) ** 2)
        elif cls == 2:
            t0, w, a = rng.uniform(2.0, 4.0), rng.uniform(1.1, 1.8), rng.uniform(0.40, 0.95)
            fsr += a * np.exp(-0.5 * ((t - t0) / w) ** 2)
        fsr = np.clip(fsr, 0.0, 1.0)
        X[i, 0, :, 1] = np.diff(fsr, prepend=fsr[0]) * 8.0
        X[i, 0, :, 2] = fsr

    preds = np.zeros((n_test, 5), dtype=np.float32)
    latencies = []
    for i in range(n_test):
        t0 = time.perf_counter()
        interp.set_tensor(in_det["index"], X[i:i+1])
        interp.invoke()
        latencies.append((time.perf_counter() - t0) * 1000.0)
        preds[i] = interp.get_tensor(out_det["index"])[0]

    sbp_pred = preds[:, 0] * 90.0 + 80.0
    dbp_pred = preds[:, 1] * 60.0 + 50.0
    probs = softmax(preds[:, 2:5])
    cls_pred = np.argmax(probs, axis=1)

    acc = np.mean(cls_pred == y_cls) * 100.0
    kick_recall = np.mean(cls_pred[y_cls == 1] == 1) * 100.0
    contraction_recall = np.mean(cls_pred[y_cls == 2] == 2) * 100.0
    macro_auroc = np.mean([binary_auroc((y_cls == c).astype(int), probs[:, c]) for c in range(3)])
    ece = expected_calibration_error(probs, y_cls)
    sbp_mae = np.mean(np.abs(sbp_pred - y_sbp))
    dbp_mae = np.mean(np.abs(dbp_pred - y_dbp))

    print("\n[1] chiguru_sensor_telemetry_1d.tflite (ESP32 PTT BP + Kick/Labor TCN)")
    print(f"    • Overall Classification Accuracy : {acc:.2f}% (n = {n_test})")
    print(f"    • Kick Impulse Sensitivity      : {kick_recall:.2f}%")
    print(f"    • Contraction Wave Sensitivity  : {contraction_recall:.2f}%")
    print(f"    • Macro One-vs-Rest AUROC       : {macro_auroc:.4f}")
    print(f"    • Calibration Error (ECE)       : {ece:.4f}")
    print(f"    • Cuffless PTT SBP / DBP MAE    : {sbp_mae:.2f} mmHg / {dbp_mae:.2f} mmHg")
    print(f"    • XNNPACK CPU Latency           : {np.mean(latencies):.3f} ms (p95: {np.percentile(latencies, 95):.3f} ms)")

def run_thali_detector_check():
    model_path = ML_DIR / "best_int8.tflite"
    if not model_path.exists():
        print(f"[ERROR] Missing {model_path}")
        return

    interp = tf.lite.Interpreter(model_path=str(model_path))
    interp.allocate_tensors()
    in_det = interp.get_input_details()[0]
    out_det = interp.get_output_details()[0]
    shape, dtype = in_det["shape"], in_det["dtype"]

    rng = np.random.default_rng(2026)
    x = (
        rng.integers(-128, 128, size=shape, dtype=np.int8)
        if dtype == np.int8
        else rng.integers(0, 256, size=shape, dtype=np.uint8)
    )

    for _ in range(5):
        interp.set_tensor(in_det["index"], x)
        interp.invoke()

    latencies = []
    for _ in range(30):
        t0 = time.perf_counter()
        interp.set_tensor(in_det["index"], x)
        interp.invoke()
        latencies.append((time.perf_counter() - t0) * 1000.0)

    out = interp.get_tensor(out_det["index"])
    assert np.all(np.isfinite(out)), "Non-finite output in best_int8.tflite"
    print("\n[2] best_int8.tflite (YOLOv8n INT8 Indian Thali Nutrition Detector)")
    print(f"    • Quantized Graph & Tensor Check: PASS ({tuple(shape)} {dtype.__name__} -> {tuple(out.shape)})")
    print(f"    • XNNPACK CPU Latency           : {np.mean(latencies):.2f} ms (p95: {np.percentile(latencies, 95):.2f} ms)")

if __name__ == "__main__":
    print("=================================================================")
    print("  CHIGURU EDGE ML ACCURACY & CALIBRATION TEST SUITE (n = 1,200)  ")
    print("=================================================================")
    run_telemetry_accuracy_suite()
    run_thali_detector_check()
