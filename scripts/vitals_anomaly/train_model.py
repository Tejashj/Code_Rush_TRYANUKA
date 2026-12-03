"""
Production-Grade Maternal Vitals Anomaly Detection — Training Pipeline
======================================================================
Features (12 total):
  0  Gestational_Week      (weeks)
  1  Systolic_BP           (mmHg)
  2  Diastolic_BP          (mmHg)
  3  Heart_Rate            (bpm)
  4  SpO2                  (%)
  5  Temperature           (°C)
  6  Respiratory_Rate      (breaths/min)
  7  Blood_Glucose         (mg/dL)
  8  Hemoglobin            (g/dL)
  9  Body_Weight           (kg)
  10 Fetal_Heart_Rate      (bpm)
  11 Urine_Protein         (0-3 ordinal: 0=none, 1=trace, 2=+, 3=++)

Architecture: 12 → 8 → 4 → 2 → 4 → 8 → 12 (bottleneck autoencoder)
"""

import numpy as np
import json
import tensorflow as tf
from sklearn.preprocessing import MinMaxScaler
from sklearn.model_selection import train_test_split

# ─── Configuration ──────────────────────────────────────────────────────────
NUM_FEATURES = 12
NUM_SAMPLES   = 20_000   # larger dataset for better generalisation
EPOCHS        = 80
BATCH_SIZE    = 64
PATIENCE      = 12       # early-stopping patience
THRESHOLD_PCT = 95       # percentile of normal MSE used as anomaly threshold
NOISE_STD     = 0.02     # Gaussian noise std added during training (data augmentation)
RANDOM_SEED   = 42

np.random.seed(RANDOM_SEED)
tf.random.set_seed(RANDOM_SEED)

# ─── Normal data generation ─────────────────────────────────────────────────
def generate_normal_data(n: int) -> np.ndarray:
    """
    Generates realistic synthetic data for healthy pregnancies.
    Ranges sourced from WHO & ACOG maternal health guidelines.
    """
    week = np.random.uniform(4, 40, n)

    # Systolic BP gradually increases slightly with gestational age for normals
    sys_bp = np.clip(
        np.random.normal(110, 8, n) + 0.15 * (week - 20),
        90, 120
    )
    dia_bp = np.clip(np.random.normal(70, 5, n), 60, 80)

    # Heart rate naturally rises ~10–15 bpm over pregnancy
    hr = np.clip(
        np.random.normal(72, 8, n) + 0.3 * (week - 4),
        60, 95
    )
    spo2 = np.clip(np.random.uniform(96, 100, n), 95, 100)
    temp = np.clip(np.random.normal(36.9, 0.25, n), 36.4, 37.5)

    # Respiratory rate: 14–20 is normal, slightly elevated in 3rd trimester
    rr = np.clip(
        np.random.normal(16, 1.5, n) + 0.05 * np.maximum(week - 28, 0),
        12, 20
    )
    # Blood glucose (fasting, normal pregnant): 70–100 mg/dL
    glucose = np.clip(np.random.normal(85, 8, n), 70, 100)

    # Hemoglobin: slight physiologic drop due to plasma expansion
    hgb = np.clip(
        np.random.normal(11.5, 0.8, n) - 0.03 * week,
        10.5, 14.0
    )
    # Body weight: varies widely by individual; we track relative normalcy
    weight = np.clip(np.random.normal(65, 10, n), 45, 95)

    # Fetal Heart Rate: 110–160 bpm is normal
    fhr = np.clip(np.random.normal(140, 8, n), 110, 160)

    # Urine protein: 0 = none, trace amounts allowed in normals (<=1)
    urine_prot = np.random.choice([0, 0, 0, 0, 1], n)   # 80% none, 20% trace

    return np.column_stack([
        week, sys_bp, dia_bp, hr, spo2, temp,
        rr, glucose, hgb, weight, fhr, urine_prot
    ]).astype(np.float32)


# ─── Gaussian noise augmentation ────────────────────────────────────────────
def add_noise(X: np.ndarray, std: float) -> np.ndarray:
    """Add small Gaussian noise to prevent memorisation and improve robustness."""
    return np.clip(X + np.random.normal(0, std, X.shape), 0.0, 1.0).astype(np.float32)


# ─── Model definition ───────────────────────────────────────────────────────
def build_autoencoder(input_dim: int) -> tf.keras.Model:
    """
    Symmetric bottleneck autoencoder: 12→8→4→2→4→8→12.
    Uses ReLU in encoder/decoder and sigmoid on the final output
    (data is Min-Max scaled to [0,1]).
    BatchNormalization improves convergence on heterogeneous feature scales.
    """
    inputs = tf.keras.Input(shape=(input_dim,), name="vitals_input")

    # Encoder
    x = tf.keras.layers.Dense(8, activation="relu")(inputs)
    x = tf.keras.layers.BatchNormalization()(x)
    x = tf.keras.layers.Dense(4, activation="relu")(x)
    bottleneck = tf.keras.layers.Dense(2, activation="relu", name="bottleneck")(x)

    # Decoder
    x = tf.keras.layers.Dense(4, activation="relu")(bottleneck)
    x = tf.keras.layers.BatchNormalization()(x)
    x = tf.keras.layers.Dense(8, activation="relu")(x)
    outputs = tf.keras.layers.Dense(input_dim, activation="sigmoid", name="reconstruction")(x)

    model = tf.keras.Model(inputs=inputs, outputs=outputs, name="maternal_autoencoder_v2")
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
        loss="mse",
        metrics=["mae"]
    )
    return model


# ─── Main pipeline ──────────────────────────────────────────────────────────
def main():
    print("=" * 55)
    print("  Maternal Vitals Anomaly Detection - Training v2.0")
    print("=" * 55)

    # 1. Generate data
    print(f"\n[1/6] Generating {NUM_SAMPLES:,} synthetic normal samples ...")
    raw_data = generate_normal_data(NUM_SAMPLES)

    # 2. Normalise
    print("[2/6] Fitting Min-Max scaler ...")
    scaler = MinMaxScaler()
    data_scaled = scaler.fit_transform(raw_data).astype(np.float32)

    # 3. Train/val split
    X_train, X_val = train_test_split(
        data_scaled, test_size=0.15, random_state=RANDOM_SEED
    )
    print(f"      Train: {len(X_train):,}  |  Val: {len(X_val):,}")

    # 4. Build model
    print("[3/6] Building autoencoder (12-8-4-2-4-8-12) ...")
    model = build_autoencoder(NUM_FEATURES)
    model.summary()

    # Callbacks
    callbacks = [
        tf.keras.callbacks.EarlyStopping(
            monitor="val_loss", patience=PATIENCE,
            restore_best_weights=True, verbose=1
        ),
        tf.keras.callbacks.ReduceLROnPlateau(
            monitor="val_loss", factor=0.5, patience=5,
            min_lr=1e-5, verbose=1
        ),
    ]

    # 5. Train with noise augmentation
    print(f"[4/6] Training (up to {EPOCHS} epochs, early-stop patience={PATIENCE}) ...")
    # We feed noisy inputs but ask the model to reconstruct the clean version —
    # this is a denoising autoencoder, which generalises much better.
    X_train_noisy = add_noise(X_train, NOISE_STD)
    X_val_noisy   = add_noise(X_val,   NOISE_STD)

    model.fit(
        X_train_noisy, X_train,          # noisy → clean
        validation_data=(X_val_noisy, X_val),
        epochs=EPOCHS,
        batch_size=BATCH_SIZE,
        callbacks=callbacks,
        verbose=1,
    )

    # 6. Auto-calibrate threshold from normal validation MSE
    print(f"\n[5/6] Calibrating anomaly threshold at {THRESHOLD_PCT}th percentile ...")
    val_reconstructed = model.predict(X_val, verbose=0)
    val_mse = np.mean(np.square(X_val - val_reconstructed), axis=1)
    threshold = float(np.percentile(val_mse, THRESHOLD_PCT))
    print(f"      Normal val MSE  mean={val_mse.mean():.5f}  "
          f"p95={np.percentile(val_mse, 95):.5f}  "
          f"p99={np.percentile(val_mse, 99):.5f}")
    print(f"      Anomaly threshold set to: {threshold:.6f}")

    # 7. Save scaling params + threshold
    print("[6/6] Saving artefacts ...")
    feature_names = [
        "Gestational_Week", "Systolic_BP", "Diastolic_BP", "Heart_Rate",
        "SpO2", "Temperature", "Respiratory_Rate", "Blood_Glucose",
        "Hemoglobin", "Body_Weight", "Fetal_Heart_Rate", "Urine_Protein"
    ]
    # Clinical reference ranges for display in the Flutter UI
    reference_ranges = {
        "Gestational_Week":  {"min": 4,     "max": 40,   "unit": "weeks"},
        "Systolic_BP":       {"min": 90,    "max": 120,  "unit": "mmHg"},
        "Diastolic_BP":      {"min": 60,    "max": 80,   "unit": "mmHg"},
        "Heart_Rate":        {"min": 60,    "max": 95,   "unit": "bpm"},
        "SpO2":              {"min": 95,    "max": 100,  "unit": "%"},
        "Temperature":       {"min": 36.4,  "max": 37.5, "unit": "°C"},
        "Respiratory_Rate":  {"min": 12,    "max": 20,   "unit": "br/min"},
        "Blood_Glucose":     {"min": 70,    "max": 100,  "unit": "mg/dL"},
        "Hemoglobin":        {"min": 10.5,  "max": 14.0, "unit": "g/dL"},
        "Body_Weight":       {"min": 45,    "max": 95,   "unit": "kg"},
        "Fetal_Heart_Rate":  {"min": 110,   "max": 160,  "unit": "bpm"},
        "Urine_Protein":     {"min": 0,     "max": 3,    "unit": "0-3"},
    }

    artefacts = {
        "version": "2.0",
        "num_features": NUM_FEATURES,
        "feature_names": feature_names,
        "min": scaler.data_min_.tolist(),
        "max": scaler.data_max_.tolist(),
        "scale": scaler.scale_.tolist(),
        "anomaly_threshold": threshold,
        "threshold_percentile": THRESHOLD_PCT,
        "reference_ranges": reference_ranges,
    }
    with open("scaling_params.json", "w") as f:
        json.dump(artefacts, f, indent=2)
    print("      Saved scaling_params.json")

    # 8. Export quantized TFLite
    print("      Exporting INT8-quantized TFLite model ...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]

    def representative_dataset():
        for i in range(0, min(1000, len(X_train)), 1):
            yield [X_train[i : i + 1]]

    converter.representative_dataset = representative_dataset
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
    converter.inference_input_type  = tf.float32
    converter.inference_output_type = tf.float32

    tflite_model = converter.convert()
    with open("maternal_autoencoder.tflite", "wb") as f:
        f.write(tflite_model)
    size_kb = len(tflite_model) / 1024
    print(f"      Saved maternal_autoencoder.tflite  ({size_kb:.1f} KB)")

    print("\n" + "=" * 55)
    print("  Training complete!")
    print(f"  Threshold: {threshold:.6f}  |  Model: {size_kb:.1f} KB")
    print("=" * 55)


if __name__ == "__main__":
    main()
