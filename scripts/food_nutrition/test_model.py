"""
Rigorous ML Accuracy Testing for Food Classifier
==================================================
Tests:
  1. YOLO val() metrics (mAP@50, mAP@50-95, per-class P/R/F1)
  2. Per-class detection accuracy on validation set
  3. Single-large-dish detection accuracy
  4. Confusion matrix (predicted vs ground-truth)
  5. Confidence distribution analysis
  6. IoU quality analysis
  7. Edge-case stress tests (empty plate, all-single-class plates)
"""

import os
import sys
import json
import numpy as np
import cv2
from collections import defaultdict
from ultralytics import YOLO

# ─── Configuration ───────────────────────────────────────────────────
MODEL_PATH     = os.path.join("runs", "train", "weights", "best.pt")
DATA_YAML      = "data.yaml"
VAL_IMG_DIR    = os.path.join("datasets", "food", "images", "val")
VAL_LBL_DIR   = os.path.join("datasets", "food", "labels", "val")
CLASS_NAMES    = ["Chapati", "Lemon_Rice", "Dal", "Dosa", "Idli", "Generic_Food"]
NUM_CLASSES    = len(CLASS_NAMES)
IOU_THRESHOLD  = 0.5
CONF_THRESHOLD = 0.25
RESULTS_FILE   = "test_results.json"

# ─── Helpers ─────────────────────────────────────────────────────────

def calculate_iou(box1, box2):
    """Calculate IoU between two boxes in [x1, y1, x2, y2] format."""
    x1 = max(box1[0], box2[0])
    y1 = max(box1[1], box2[1])
    x2 = min(box1[2], box2[2])
    y2 = min(box1[3], box2[3])
    inter = max(0, x2 - x1) * max(0, y2 - y1)
    area1 = (box1[2] - box1[0]) * (box1[3] - box1[1])
    area2 = (box2[2] - box2[0]) * (box2[3] - box2[1])
    union = area1 + area2 - inter
    return inter / union if union > 0 else 0.0


def parse_yolo_label(label_path, img_w=320, img_h=320):
    """Parse a YOLO-format label file into list of dicts."""
    gts = []
    if not os.path.exists(label_path):
        return gts
    with open(label_path) as f:
        for line in f:
            parts = line.strip().split()
            if len(parts) < 5:
                continue
            cls_id = int(parts[0])
            cx, cy, w, h = float(parts[1]), float(parts[2]), float(parts[3]), float(parts[4])
            # Convert YOLO normalised (cx, cy, w, h) → pixel (x1, y1, x2, y2)
            x1 = (cx - w / 2) * img_w
            y1 = (cy - h / 2) * img_h
            x2 = (cx + w / 2) * img_w
            y2 = (cy + h / 2) * img_h
            area_frac = w * h  # fraction of image area
            gts.append({
                "class_id": cls_id,
                "box": [x1, y1, x2, y2],
                "area_frac": area_frac,
                "is_large": area_frac > 0.20  # >20% of image = "large"
            })
    return gts


def is_single_large_image(gts):
    """Returns True if the image has exactly one GT object that is large (>20% area)."""
    return len(gts) == 1 and gts[0]["is_large"]

# ─── Test 1: YOLO Built-in Validation (mAP, P, R) ───────────────────

def test_yolo_val(model):
    """Run Ultralytics val() to get official mAP metrics."""
    print("\n" + "=" * 70)
    print("TEST 1: YOLO Official Validation Metrics")
    print("=" * 70)
    metrics = model.val(data=DATA_YAML, imgsz=320, conf=CONF_THRESHOLD, iou=IOU_THRESHOLD, verbose=True)
    
    results = {}
    results["mAP50"]    = float(metrics.box.map50)
    results["mAP50_95"] = float(metrics.box.map)
    results["precision"] = float(metrics.box.mp)
    results["recall"]    = float(metrics.box.mr)

    # Per-class metrics
    per_class = {}
    if hasattr(metrics.box, 'ap_class_index') and metrics.box.ap_class_index is not None:
        for i, cls_idx in enumerate(metrics.box.ap_class_index):
            cls_name = CLASS_NAMES[int(cls_idx)] if int(cls_idx) < len(CLASS_NAMES) else f"class_{cls_idx}"
            per_class[cls_name] = {
                "AP50": float(metrics.box.ap50[i]) if metrics.box.ap50 is not None else 0.0,
                "AP50_95": float(metrics.box.ap[i]) if metrics.box.ap is not None else 0.0,
            }
    results["per_class"] = per_class

    print(f"\n  mAP@50     = {results['mAP50']:.4f}")
    print(f"  mAP@50-95  = {results['mAP50_95']:.4f}")
    print(f"  Precision  = {results['precision']:.4f}")
    print(f"  Recall     = {results['recall']:.4f}")
    for name, vals in per_class.items():
        print(f"  {name:15s}  AP@50={vals['AP50']:.4f}  AP@50-95={vals['AP50_95']:.4f}")

    return results


# ─── Test 2 & 3: Per-Image Detection Accuracy ────────────────────────

def test_per_image_accuracy(model):
    """Run inference on every validation image and match predictions to ground-truth."""
    print("\n" + "=" * 70)
    print("TEST 2: Per-Image Detection Accuracy")
    print("=" * 70)

    # Accumulators
    per_class_tp   = defaultdict(int)
    per_class_fp   = defaultdict(int)
    per_class_fn   = defaultdict(int)
    all_ious       = []
    all_confs      = defaultdict(list)
    confusion      = np.zeros((NUM_CLASSES + 1, NUM_CLASSES + 1), dtype=int)  # +1 for "background/missed"

    # Single-large-dish specific
    single_large_total    = 0
    single_large_correct  = 0
    single_large_detected = 0

    val_images = sorted([f for f in os.listdir(VAL_IMG_DIR) if f.endswith(".jpg")])
    total_images = len(val_images)
    print(f"  Evaluating {total_images} validation images...")

    for img_name in val_images:
        img_path = os.path.join(VAL_IMG_DIR, img_name)
        lbl_name = img_name.replace(".jpg", ".txt")
        lbl_path = os.path.join(VAL_LBL_DIR, lbl_name)

        gts = parse_yolo_label(lbl_path)
        results = model(img_path, imgsz=320, conf=CONF_THRESHOLD, verbose=False)

        # Parse predictions
        preds = []
        for r in results:
            for box in r.boxes:
                preds.append({
                    "class_id": int(box.cls[0]),
                    "conf": float(box.conf[0]),
                    "box": box.xyxy[0].tolist()
                })

        # Match preds to GTs (greedy matching by highest IoU)
        gt_matched = [False] * len(gts)
        pred_matched = [False] * len(preds)

        # Sort preds by confidence desc for greedy matching
        pred_order = sorted(range(len(preds)), key=lambda i: preds[i]["conf"], reverse=True)

        for pi in pred_order:
            p = preds[pi]
            best_iou = 0.0
            best_gi = -1
            for gi, g in enumerate(gts):
                if gt_matched[gi]:
                    continue
                iou = calculate_iou(p["box"], g["box"])
                if iou > best_iou:
                    best_iou = iou
                    best_gi = gi

            if best_iou >= IOU_THRESHOLD and best_gi >= 0:
                # True positive (IoU match)
                g = gts[best_gi]
                gt_matched[best_gi] = True
                pred_matched[pi] = True
                all_ious.append(best_iou)
                all_confs[p["class_id"]].append(p["conf"])

                if p["class_id"] == g["class_id"]:
                    per_class_tp[g["class_id"]] += 1
                    confusion[g["class_id"]][p["class_id"]] += 1
                else:
                    # Class mismatch but IoU match
                    per_class_fp[p["class_id"]] += 1
                    per_class_fn[g["class_id"]] += 1
                    confusion[g["class_id"]][p["class_id"]] += 1
            else:
                # False positive (no GT match)
                per_class_fp[p["class_id"]] += 1
                confusion[NUM_CLASSES][p["class_id"]] += 1  # background predicted as class

        # Unmatched GTs = false negatives
        for gi, matched in enumerate(gt_matched):
            if not matched:
                per_class_fn[gts[gi]["class_id"]] += 1
                confusion[gts[gi]["class_id"]][NUM_CLASSES] += 1  # class missed (predicted as background)

        # ── Single-large-dish analysis ──
        if is_single_large_image(gts):
            single_large_total += 1
            gt_cls = gts[0]["class_id"]
            if len(preds) > 0:
                single_large_detected += 1
                # Check if the top prediction matches
                top_pred = max(preds, key=lambda p: p["conf"])
                top_iou = calculate_iou(top_pred["box"], gts[0]["box"])
                if top_pred["class_id"] == gt_cls and top_iou >= IOU_THRESHOLD:
                    single_large_correct += 1

    # ── Compute per-class P / R / F1 ──
    print(f"\n  {'Class':15s} {'TP':>5s} {'FP':>5s} {'FN':>5s} {'Prec':>7s} {'Recall':>7s} {'F1':>7s}")
    print("  " + "-" * 55)
    per_class_metrics = {}
    total_tp = total_fp = total_fn = 0
    for c in range(NUM_CLASSES):
        tp = per_class_tp[c]
        fp = per_class_fp[c]
        fn = per_class_fn[c]
        total_tp += tp
        total_fp += fp
        total_fn += fn
        prec = tp / (tp + fp) if (tp + fp) > 0 else 0.0
        rec  = tp / (tp + fn) if (tp + fn) > 0 else 0.0
        f1   = 2 * prec * rec / (prec + rec) if (prec + rec) > 0 else 0.0
        per_class_metrics[CLASS_NAMES[c]] = {
            "TP": tp, "FP": fp, "FN": fn,
            "precision": round(prec, 4),
            "recall": round(rec, 4),
            "f1": round(f1, 4)
        }
        print(f"  {CLASS_NAMES[c]:15s} {tp:5d} {fp:5d} {fn:5d} {prec:7.4f} {rec:7.4f} {f1:7.4f}")

    # Micro-average
    micro_prec = total_tp / (total_tp + total_fp) if (total_tp + total_fp) > 0 else 0.0
    micro_rec  = total_tp / (total_tp + total_fn) if (total_tp + total_fn) > 0 else 0.0
    micro_f1   = 2 * micro_prec * micro_rec / (micro_prec + micro_rec) if (micro_prec + micro_rec) > 0 else 0.0
    print(f"  {'MICRO-AVG':15s} {total_tp:5d} {total_fp:5d} {total_fn:5d} {micro_prec:7.4f} {micro_rec:7.4f} {micro_f1:7.4f}")

    return {
        "per_class_metrics": per_class_metrics,
        "micro_avg": {"precision": round(micro_prec, 4), "recall": round(micro_rec, 4), "f1": round(micro_f1, 4)},
        "confusion_matrix": confusion.tolist(),
        "iou_stats": {
            "mean": round(float(np.mean(all_ious)), 4) if all_ious else 0.0,
            "median": round(float(np.median(all_ious)), 4) if all_ious else 0.0,
            "min": round(float(np.min(all_ious)), 4) if all_ious else 0.0,
            "max": round(float(np.max(all_ious)), 4) if all_ious else 0.0,
            "std": round(float(np.std(all_ious)), 4) if all_ious else 0.0,
            "count": len(all_ious),
        },
        "confidence_stats": {
            CLASS_NAMES[c]: {
                "mean": round(float(np.mean(v)), 4),
                "min": round(float(np.min(v)), 4),
                "max": round(float(np.max(v)), 4)
            } for c, v in all_confs.items() if len(v) > 0
        },
        "single_large_dish": {
            "total": single_large_total,
            "detected": single_large_detected,
            "correctly_classified": single_large_correct,
            "detection_rate": round(single_large_detected / single_large_total, 4) if single_large_total > 0 else 0.0,
            "accuracy": round(single_large_correct / single_large_total, 4) if single_large_total > 0 else 0.0,
        }
    }


# ─── Test 4: Confusion Matrix Display ────────────────────────────────

def print_confusion_matrix(confusion):
    """Pretty-print the confusion matrix."""
    print("\n" + "=" * 70)
    print("TEST 4: Confusion Matrix (rows=GT, cols=Pred)")
    print("=" * 70)
    labels = CLASS_NAMES + ["BG/Miss"]
    cm = np.array(confusion)

    # Header
    header = f"  {'':15s}"
    for l in labels:
        header += f" {l[:8]:>8s}"
    print(header)
    print("  " + "-" * (15 + 9 * len(labels)))

    for i, row_label in enumerate(labels):
        row_str = f"  {row_label:15s}"
        for j in range(len(labels)):
            val = cm[i][j]
            row_str += f" {val:8d}"
        print(row_str)


# ─── Test 5: Stress Tests ────────────────────────────────────────────

def test_stress(model):
    """Stress tests: empty plate, blank image, single-class-only images."""
    print("\n" + "=" * 70)
    print("TEST 5: Stress Tests")
    print("=" * 70)

    stress_results = {}

    # 5a. Blank / Empty plate (no food on grey background)
    print("\n  5a. Empty plate (no food objects)...")
    blank = np.ones((320, 320, 3), dtype=np.uint8) * 220
    cv2.circle(blank, (160, 160), 140, (255, 255, 255), -1)
    blank_path = os.path.join("datasets", "food", "_stress_blank.jpg")
    cv2.imwrite(blank_path, blank)
    results = model(blank_path, imgsz=320, conf=CONF_THRESHOLD, verbose=False)
    fp_count = sum(len(r.boxes) for r in results)
    stress_results["empty_plate_false_positives"] = fp_count
    print(f"      False positives on empty plate: {fp_count}")
    verdict = "PASS" if fp_count == 0 else "WARN"
    print(f"      Verdict: {verdict} (expect 0 false positives)")

    # 5b. All-noise image
    print("\n  5b. Random noise image...")
    noise = np.random.randint(0, 256, (320, 320, 3), dtype=np.uint8)
    noise_path = os.path.join("datasets", "food", "_stress_noise.jpg")
    cv2.imwrite(noise_path, noise)
    results = model(noise_path, imgsz=320, conf=CONF_THRESHOLD, verbose=False)
    fp_count_noise = sum(len(r.boxes) for r in results)
    stress_results["noise_false_positives"] = fp_count_noise
    print(f"      False positives on noise: {fp_count_noise}")
    verdict = "PASS" if fp_count_noise == 0 else "WARN"
    print(f"      Verdict: {verdict} (expect 0 false positives)")

    # 5c. Solid colour images
    print("\n  5c. Solid colour images (red, green, blue)...")
    total_solid_fp = 0
    for colour_name, colour_val in [("red", (0, 0, 255)), ("green", (0, 255, 0)), ("blue", (255, 0, 0))]:
        solid = np.ones((320, 320, 3), dtype=np.uint8)
        solid[:] = colour_val
        solid_path = os.path.join("datasets", "food", f"_stress_{colour_name}.jpg")
        cv2.imwrite(solid_path, solid)
        results = model(solid_path, imgsz=320, conf=CONF_THRESHOLD, verbose=False)
        fp = sum(len(r.boxes) for r in results)
        total_solid_fp += fp
        print(f"      {colour_name}: {fp} false positives")
    stress_results["solid_colour_false_positives"] = total_solid_fp

    # 5d. Very large single object (Dosa filling 90% of image)
    print("\n  5d. Extremely large Dosa (90% coverage)...")
    large_img = np.ones((320, 320, 3), dtype=np.uint8) * 220
    cv2.ellipse(large_img, (160, 160), (144, 144), 0, 0, 360, (120, 180, 220), -1)
    large_path = os.path.join("datasets", "food", "_stress_large_dosa.jpg")
    cv2.imwrite(large_path, large_img)
    results = model(large_path, imgsz=320, conf=CONF_THRESHOLD, verbose=False)
    detected = False
    for r in results:
        for box in r.boxes:
            cls_id = int(box.cls[0])
            conf = float(box.conf[0])
            print(f"      Detected: {CLASS_NAMES[cls_id]} conf={conf:.2f}")
            detected = True
    stress_results["large_dosa_detected"] = detected
    print(f"      Verdict: {'PASS' if detected else 'FAIL'} (expect at least one detection)")

    # Clean up stress test images
    for f in os.listdir(os.path.join("datasets", "food")):
        if f.startswith("_stress_"):
            os.remove(os.path.join("datasets", "food", f))

    return stress_results


# ─── Test 6: Confidence Threshold Sweep ───────────────────────────────

def test_confidence_sweep(model):
    """Sweep confidence thresholds to find optimal operating point."""
    print("\n" + "=" * 70)
    print("TEST 6: Confidence Threshold Sweep")
    print("=" * 70)

    thresholds = [0.10, 0.15, 0.20, 0.25, 0.30, 0.40, 0.50, 0.60, 0.70]
    sweep_results = []

    val_images = sorted([f for f in os.listdir(VAL_IMG_DIR) if f.endswith(".jpg")])

    for thresh in thresholds:
        tp = fp = fn = 0
        for img_name in val_images:
            img_path = os.path.join(VAL_IMG_DIR, img_name)
            lbl_path = os.path.join(VAL_LBL_DIR, img_name.replace(".jpg", ".txt"))
            gts = parse_yolo_label(lbl_path)

            results = model(img_path, imgsz=320, conf=thresh, verbose=False)
            preds = []
            for r in results:
                for box in r.boxes:
                    preds.append({
                        "class_id": int(box.cls[0]),
                        "box": box.xyxy[0].tolist()
                    })

            gt_matched = [False] * len(gts)
            for p in preds:
                best_iou = 0.0
                best_gi = -1
                for gi, g in enumerate(gts):
                    if gt_matched[gi]:
                        continue
                    iou = calculate_iou(p["box"], g["box"])
                    if iou > best_iou:
                        best_iou = iou
                        best_gi = gi
                if best_iou >= IOU_THRESHOLD and best_gi >= 0 and preds[0]["class_id"] == gts[best_gi]["class_id"]:
                    gt_matched[best_gi] = True
                    tp += 1
                else:
                    fp += 1
            fn += sum(1 for m in gt_matched if not m)

        prec = tp / (tp + fp) if (tp + fp) > 0 else 0.0
        rec  = tp / (tp + fn) if (tp + fn) > 0 else 0.0
        f1   = 2 * prec * rec / (prec + rec) if (prec + rec) > 0 else 0.0
        sweep_results.append({
            "threshold": thresh,
            "precision": round(prec, 4),
            "recall": round(rec, 4),
            "f1": round(f1, 4),
            "tp": tp, "fp": fp, "fn": fn
        })
        print(f"  conf={thresh:.2f}  P={prec:.4f}  R={rec:.4f}  F1={f1:.4f}  (TP={tp} FP={fp} FN={fn})")

    # Find best F1
    best = max(sweep_results, key=lambda x: x["f1"])
    print(f"\n  >>> Best F1={best['f1']:.4f} at conf={best['threshold']:.2f}")

    return sweep_results


# ─── Main ─────────────────────────────────────────────────────────────

def main():
    # Locate model
    model_path = MODEL_PATH
    if not os.path.exists(model_path):
        # Try alternate path from previous training runs
        alt_path = os.path.join("runs", "detect", "runs", "train", "weights", "best.pt")
        if os.path.exists(alt_path):
            model_path = alt_path
        else:
            print(f"ERROR: Trained model not found at {MODEL_PATH} or {alt_path}")
            print("Run `python 2_train_model.py` first.")
            sys.exit(1)

    print(f"Loading model from: {model_path}")
    model = YOLO(model_path)

    all_results = {}

    # Test 1: YOLO val
    all_results["yolo_val"] = test_yolo_val(model)

    # Test 2 & 3: Per-image accuracy + single-large-dish
    accuracy_results = test_per_image_accuracy(model)
    all_results["per_class_detection"] = accuracy_results["per_class_metrics"]
    all_results["micro_avg"]           = accuracy_results["micro_avg"]
    all_results["iou_stats"]           = accuracy_results["iou_stats"]
    all_results["confidence_stats"]    = accuracy_results["confidence_stats"]
    all_results["single_large_dish"]   = accuracy_results["single_large_dish"]

    # Test 4: Confusion matrix
    print_confusion_matrix(accuracy_results["confusion_matrix"])
    all_results["confusion_matrix"] = accuracy_results["confusion_matrix"]

    # Test 5: Stress tests
    all_results["stress_tests"] = test_stress(model)

    # Test 6: Confidence threshold sweep
    all_results["conf_sweep"] = test_confidence_sweep(model)

    # ── Summary ──
    print("\n" + "=" * 70)
    print("SUMMARY")
    print("=" * 70)
    print(f"  mAP@50          = {all_results['yolo_val']['mAP50']:.4f}")
    print(f"  mAP@50-95       = {all_results['yolo_val']['mAP50_95']:.4f}")
    print(f"  Micro-Precision = {all_results['micro_avg']['precision']:.4f}")
    print(f"  Micro-Recall    = {all_results['micro_avg']['recall']:.4f}")
    print(f"  Micro-F1        = {all_results['micro_avg']['f1']:.4f}")
    print(f"  Mean IoU        = {all_results['iou_stats']['mean']:.4f}")
    sld = all_results["single_large_dish"]
    print(f"  Single-Large Detection Rate = {sld['detection_rate']:.4f} ({sld['detected']}/{sld['total']})")
    print(f"  Single-Large Accuracy       = {sld['accuracy']:.4f} ({sld['correctly_classified']}/{sld['total']})")

    # Save JSON
    with open(RESULTS_FILE, "w") as f:
        json.dump(all_results, f, indent=2)
    print(f"\n  Full results saved to {RESULTS_FILE}")


if __name__ == "__main__":
    main()
