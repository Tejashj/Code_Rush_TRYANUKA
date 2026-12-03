"""
Rigorous Model Accuracy Evaluation Suite — v2.0
================================================
Tests the 12-feature autoencoder across:
  1. Per-scenario breakdown (4 clinical emergency types)
  2. Boundary / edge-case stress tests
  3. Sensitivity analysis (threshold sweep)
  4. Feature ablation (which vitals drive detection)
  5. Noise robustness (simulated sensor error)
  6. Summary grade report
"""

import numpy as np
import json
import tensorflow as tf
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, confusion_matrix, roc_auc_score,
    average_precision_score
)
import warnings
warnings.filterwarnings("ignore")

# ─── Load artefacts ──────────────────────────────────────────────────────────
print("Loading model and scaling params ...")
with open("scaling_params.json") as f:
    params = json.load(f)

MINS       = np.array(params["min"])
MAXS       = np.array(params["max"])
RANGES     = np.where((MAXS - MINS) == 0, 1.0, MAXS - MINS)
THRESHOLD  = params["anomaly_threshold"]
FEAT_NAMES = params["feature_names"]
NUM_FEAT   = params["num_features"]

interp = tf.lite.Interpreter(model_path="maternal_autoencoder.tflite")
interp.allocate_tensors()
INP_IDX = interp.get_input_details()[0]["index"]
OUT_IDX = interp.get_output_details()[0]["index"]

print(f"  Model features  : {NUM_FEAT}")
print(f"  Auto-threshold  : {THRESHOLD:.6f}")
print()

# ─── Helpers ─────────────────────────────────────────────────────────────────

def scale(X: np.ndarray) -> np.ndarray:
    return np.clip((X - MINS) / RANGES, 0.0, 1.0).astype(np.float32)

def get_mse(X_scaled: np.ndarray) -> np.ndarray:
    scores = []
    for row in X_scaled:
        interp.set_tensor(INP_IDX, row[np.newaxis])
        interp.invoke()
        out = interp.get_tensor(OUT_IDX)[0]
        scores.append(float(np.mean(np.square(row - out))))
    return np.array(scores)

def metrics(y_true, mse_scores, thresh):
    y_pred = (mse_scores > thresh).astype(int)
    tn, fp, fn, tp = confusion_matrix(y_true, y_pred).ravel()
    return {
        "acc"    : accuracy_score(y_true, y_pred),
        "prec"   : precision_score(y_true, y_pred, zero_division=0),
        "rec"    : recall_score(y_true, y_pred, zero_division=0),
        "f1"     : f1_score(y_true, y_pred, zero_division=0),
        "auc"    : roc_auc_score(y_true, mse_scores),
        "ap"     : average_precision_score(y_true, mse_scores),
        "tn":tn, "fp":fp, "fn":fn, "tp":tp,
    }

def separator(title=""):
    width = 60
    if title:
        pad  = (width - len(title) - 2) // 2
        print("=" * pad + f" {title} " + "=" * (width - pad - len(title) - 2))
    else:
        print("=" * width)

# ─── Data generators ─────────────────────────────────────────────────────────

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

# ─── Borderline data (slightly outside normal but not severely abnormal) ─────
def borderline(n, seed=None):
    """Values just outside the normal range — hardest for the model."""
    if seed: np.random.seed(seed)
    w = np.random.uniform(4,40,n)
    return np.column_stack([
        w,
        np.random.uniform(121,135,n),   # Slightly high systolic (stage-1 HTN)
        np.random.uniform(81, 89, n),   # Slightly high diastolic
        np.random.uniform(96, 105,n),   # Mild tachycardia
        np.random.uniform(93, 95, n),   # Borderline hypoxia
        np.random.uniform(37.5,38.0,n), # Low-grade fever
        np.random.uniform(20, 24, n),   # Slightly elevated RR
        np.random.uniform(101,130,n),   # Mild hyperglycemia
        np.random.uniform(9.0,10.5,n),  # Mild anaemia
        np.clip(np.random.normal(65,10,n), 45,95),
        np.random.uniform(105,112,n),   # Borderline FHR
        np.random.choice([0,1],n),
    ]).astype(np.float32)

# ═════════════════════════════════════════════════════════════════════════════
# TEST 1: Overall accuracy (large balanced dataset)
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 1: Overall Accuracy (5000 x 2)")
N = 5000
X_n = normal(N, seed=10)
X_a = np.vstack([
    preeclampsia(N//4, seed=11),
    gest_diabetes(N//4, seed=12),
    anemia(N//4, seed=13),
    sepsis(N//4, seed=14),
])
X_all   = np.vstack([X_n, X_a])
y_all   = np.array([0]*N + [1]*N)
mse_all = get_mse(scale(X_all))
m = metrics(y_all, mse_all, THRESHOLD)
print(f"  Accuracy  : {m['acc']*100:.2f}%")
print(f"  Precision : {m['prec']*100:.2f}%")
print(f"  Recall    : {m['rec']*100:.2f}%   (anomaly catch rate)")
print(f"  F1-Score  : {m['f1']:.4f}")
print(f"  ROC-AUC   : {m['auc']:.4f}")
print(f"  Avg Prec  : {m['ap']:.4f}")
print(f"  TN={m['tn']}  FP={m['fp']}  FN={m['fn']}  TP={m['tp']}")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 2: Per-scenario breakdown
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 2: Per-Scenario Breakdown")
SCENARIOS = {
    "Pre-eclampsia"       : preeclampsia(500, seed=20),
    "Gestational Diabetes": gest_diabetes(500, seed=21),
    "Severe Anemia"       : anemia(500, seed=22),
    "Sepsis / Infection"  : sepsis(500, seed=23),
}
X_ref_n = normal(500, seed=24)
mse_n   = get_mse(scale(X_ref_n))
y_ref   = np.array([0]*500 + [1]*500)
print(f"  {'Scenario':<25} {'Recall':>8} {'Prec':>8} {'F1':>8} {'Caught/500':>12}")
print(f"  {'-'*25} {'-'*8} {'-'*8} {'-'*8} {'-'*12}")
for name, X_s in SCENARIOS.items():
    mse_s = get_mse(scale(X_s))
    mse_c = np.concatenate([mse_n, mse_s])
    m = metrics(y_ref, mse_c, THRESHOLD)
    print(f"  {name:<25} {m['rec']*100:>7.1f}% {m['prec']*100:>7.1f}% {m['f1']:>8.4f} {m['tp']:>8}/500")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 3: Borderline stress test (hardest cases)
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 3: Borderline / Edge-Case Stress")
X_border = borderline(1000, seed=30)
mse_b    = get_mse(scale(X_border))
y_b      = np.ones(len(X_border), dtype=int)   # These ARE anomalous (slightly)
thresh_border = THRESHOLD
y_b_pred = (mse_b > thresh_border).astype(int)
caught   = y_b_pred.sum()
total    = len(y_b)
print(f"  Borderline samples : {total}")
print(f"  Flagged as anomaly : {caught} ({caught/total*100:.1f}%)")
print(f"  Missed (passed as normal): {total-caught} ({(total-caught)/total*100:.1f}%)")
print(f"  (Expected: borderline cases should partially trigger model)")
print(f"  Mean MSE borderline: {mse_b.mean():.5f}  vs threshold: {THRESHOLD:.5f}")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 4: Threshold sensitivity sweep
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 4: Threshold Sensitivity Sweep")
print(f"  {'Threshold':>12} {'Accuracy':>10} {'Precision':>10} {'Recall':>10} {'F1':>8} {'FP':>6} {'FN':>6}")
print(f"  {'-'*12} {'-'*10} {'-'*10} {'-'*10} {'-'*8} {'-'*6} {'-'*6}")
for mult in [0.5, 0.7, 0.85, 1.0, 1.15, 1.3, 1.5, 2.0]:
    t = THRESHOLD * mult
    m = metrics(y_all, mse_all, t)
    marker = " <-- current" if mult == 1.0 else ""
    print(f"  {t:>12.5f} {m['acc']*100:>9.1f}% {m['prec']*100:>9.1f}% {m['rec']*100:>9.1f}% {m['f1']:>8.4f} {m['fp']:>6} {m['fn']:>6}{marker}")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 5: Feature ablation — which vitals matter most?
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 5: Feature Ablation (MSE contribution)")
X_test_n = normal(500, seed=40)
X_test_a = np.vstack([
    preeclampsia(125,50), gest_diabetes(125,51), anemia(125,52), sepsis(125,53)
])
X_full  = np.vstack([X_test_n, X_test_a])
X_s_ref = scale(X_full)
y_abl   = np.array([0]*500 + [1]*500)
mse_ref = get_mse(X_s_ref)
base_auc = roc_auc_score(y_abl, mse_ref)

print(f"  {'Feature':<25} {'Baseline AUC':>12} {'Ablated AUC':>12} {'AUC Drop':>10}")
print(f"  {'-'*25} {'-'*12} {'-'*12} {'-'*10}")
for i, fname in enumerate(FEAT_NAMES):
    X_ablated = X_s_ref.copy()
    X_ablated[:, i] = X_s_ref[:, i].mean()   # Replace with mean (mask feature)
    mse_abl = get_mse(X_ablated)
    abl_auc = roc_auc_score(y_abl, mse_abl)
    drop = base_auc - abl_auc
    importance = "***" if drop > 0.05 else ("**" if drop > 0.02 else ("*" if drop > 0 else "  "))
    print(f"  {fname:<25} {base_auc:>12.4f} {abl_auc:>12.4f} {drop:>+10.4f}  {importance}")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 6: Noise robustness (sensor jitter simulation)
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 6: Noise Robustness")
X_n2  = normal(1000, seed=60)
X_a2  = np.vstack([preeclampsia(250,61), gest_diabetes(250,62), anemia(250,63), sepsis(250,64)])
X_all2 = np.vstack([X_n2, X_a2])
y2     = np.array([0]*1000 + [1]*1000)

print(f"  {'Noise Level':>14} {'Accuracy':>10} {'Recall':>10} {'Precision':>10} {'F1':>8}")
print(f"  {'-'*14} {'-'*10} {'-'*10} {'-'*10} {'-'*8}")
for noise_pct in [0, 1, 2, 5, 10, 20]:
    noise_std = noise_pct / 100.0
    X_noisy   = X_all2 + np.random.normal(0, noise_std * RANGES, X_all2.shape)
    mse_noisy = get_mse(scale(X_noisy))
    m = metrics(y2, mse_noisy, THRESHOLD)
    print(f"  {noise_pct:>13}% {m['acc']*100:>9.1f}% {m['rec']*100:>9.1f}% {m['prec']*100:>9.1f}% {m['f1']:>8.4f}")

# ═════════════════════════════════════════════════════════════════════════════
# TEST 7: Cross-validation style (5 independent random seeds)
# ═════════════════════════════════════════════════════════════════════════════
separator("TEST 7: Cross-Seed Stability (5 runs)")
accs, recs, precs, f1s, aucs = [], [], [], [], []
print(f"  {'Run':>5} {'Accuracy':>10} {'Recall':>10} {'Precision':>10} {'F1':>8} {'AUC':>8}")
print(f"  {'-'*5} {'-'*10} {'-'*10} {'-'*10} {'-'*8} {'-'*8}")
for seed in [101, 202, 303, 404, 505]:
    Xn = normal(1000, seed=seed)
    Xa = np.vstack([preeclampsia(250,seed+1), gest_diabetes(250,seed+2),
                    anemia(250,seed+3), sepsis(250,seed+4)])
    Xc = np.vstack([Xn, Xa])
    yc = np.array([0]*1000+[1]*1000)
    mc = get_mse(scale(Xc))
    m  = metrics(yc, mc, THRESHOLD)
    accs.append(m['acc']); recs.append(m['rec']); precs.append(m['prec'])
    f1s.append(m['f1']); aucs.append(m['auc'])
    print(f"  {seed:>5} {m['acc']*100:>9.1f}% {m['rec']*100:>9.1f}% {m['prec']*100:>9.1f}% {m['f1']:>8.4f} {m['auc']:>8.4f}")

print(f"  {'MEAN':>5} {np.mean(accs)*100:>9.1f}% {np.mean(recs)*100:>9.1f}% {np.mean(precs)*100:>9.1f}% {np.mean(f1s):>8.4f} {np.mean(aucs):>8.4f}")
print(f"  {'STD':>5} {np.std(accs)*100:>9.2f}% {np.std(recs)*100:>9.2f}% {np.std(precs)*100:>9.2f}% {np.std(f1s):>8.4f} {np.std(aucs):>8.4f}")

# ═════════════════════════════════════════════════════════════════════════════
# FINAL GRADE
# ═════════════════════════════════════════════════════════════════════════════
separator("FINAL PRODUCTION GRADE")
mean_auc  = np.mean(aucs)
mean_rec  = np.mean(recs)
mean_f1   = np.mean(f1s)

if mean_auc >= 0.97 and mean_rec >= 0.90 and mean_f1 >= 0.90:
    grade = "A+ (Production Ready)"
elif mean_auc >= 0.93 and mean_rec >= 0.85 and mean_f1 >= 0.85:
    grade = "A  (Production Ready with monitoring)"
elif mean_auc >= 0.88 and mean_rec >= 0.80:
    grade = "B  (Acceptable, continue tuning)"
else:
    grade = "C  (Needs improvement)"

print(f"  Mean ROC-AUC : {mean_auc:.4f}")
print(f"  Mean Recall  : {mean_rec*100:.1f}%")
print(f"  Mean F1      : {mean_f1:.4f}")
print(f"  Stability    : +/-{np.std(aucs):.4f} AUC across 5 random seeds")
print()
print(f"  GRADE: {grade}")
separator()
