import os
import cv2
import numpy as np
import random

# Set up paths
base_dir = "datasets/food"
train_img_dir = os.path.join(base_dir, "images/train")
val_img_dir = os.path.join(base_dir, "images/val")
train_lbl_dir = os.path.join(base_dir, "labels/train")
val_lbl_dir = os.path.join(base_dir, "labels/val")

for d in [train_img_dir, val_img_dir, train_lbl_dir, val_lbl_dir]:
    os.makedirs(d, exist_ok=True)

# Write data.yaml
yaml_content = f"""path: {os.path.abspath(base_dir)}
train: images/train
val: images/val
names:
  0: Chapati
  1: Lemon_Rice
  2: Dal
  3: Dosa
  4: Idli
  5: Generic_Food
"""

with open("data.yaml", "w") as f:
    f.write(yaml_content)

print("Generated data.yaml")

# -------------------------------------------------------------------
# Visual drawing helpers for each food class
# -------------------------------------------------------------------

def draw_chapati(img, cx, cy, w, h):
    """Round light-brown circle with darker ring for the cooked edge."""
    radius = min(w, h) // 2
    cv2.circle(img, (cx, cy), radius, (155, 195, 225), -1)  # BGR wheat colour
    cv2.circle(img, (cx, cy), radius, (120, 160, 190), 2)   # edge ring
    # Random brown spots (cook marks)
    for _ in range(random.randint(3, 8)):
        rx = cx + random.randint(-radius + 5, radius - 5)
        ry = cy + random.randint(-radius + 5, radius - 5)
        if (rx - cx) ** 2 + (ry - cy) ** 2 < radius ** 2:
            cv2.circle(img, (rx, ry), random.randint(2, 4), (80, 120, 150), -1)


def draw_lemon_rice(img, cx, cy, w, h):
    """Yellow rectangle with small dot texture (mustard seeds / peanuts)."""
    cv2.rectangle(img, (cx - w // 2, cy - h // 2), (cx + w // 2, cy + h // 2), (100, 230, 240), -1)
    for _ in range(30):
        rx = random.randint(cx - w // 2 + 5, cx + w // 2 - 5)
        ry = random.randint(cy - h // 2 + 5, cy + h // 2 - 5)
        cv2.circle(img, (rx, ry), 2, (30, 80, 100), -1)


def draw_dal(img, cx, cy, w, h):
    """Dark yellow / brownish square with some lighter streaks."""
    cv2.rectangle(img, (cx - w // 2, cy - h // 2), (cx + w // 2, cy + h // 2), (80, 150, 190), -1)
    # Lighter swirl marks
    for _ in range(6):
        sx = random.randint(cx - w // 2 + 8, cx + w // 2 - 8)
        sy = random.randint(cy - h // 2 + 8, cy + h // 2 - 8)
        cv2.line(img, (sx, sy), (sx + random.randint(-15, 15), sy + random.randint(-15, 15)),
                 (110, 180, 210), 2)


def draw_dosa(img, cx, cy, w, h):
    """Large golden-brown oval (crispy dosa shape) with darker speckles."""
    axes = (w // 2, h // 2)
    angle = random.randint(-20, 20)
    cv2.ellipse(img, (cx, cy), axes, angle, 0, 360, (120, 180, 220), -1)  # golden brown
    cv2.ellipse(img, (cx, cy), axes, angle, 0, 360, (90, 140, 180), 2)    # border
    # Crispy speckles
    for _ in range(random.randint(15, 40)):
        rx = cx + random.randint(-axes[0] + 5, axes[0] - 5)
        ry = cy + random.randint(-axes[1] + 5, axes[1] - 5)
        # Approximate ellipse check
        if ((rx - cx) / max(axes[0], 1)) ** 2 + ((ry - cy) / max(axes[1], 1)) ** 2 < 0.85:
            cv2.circle(img, (rx, ry), random.randint(1, 3), (60, 100, 140), -1)


def draw_idli(img, cx, cy, w, h):
    """White circle with subtle grey shading to look like a steamed idli."""
    radius = min(w, h) // 2
    cv2.circle(img, (cx, cy), radius, (245, 245, 245), -1)
    # Inner shading ring
    cv2.circle(img, (cx, cy), int(radius * 0.65), (235, 235, 240), -1)
    cv2.circle(img, (cx, cy), radius, (200, 200, 200), 1)


def draw_generic(img, cx, cy, w, h):
    """Grey block for unrecognised / generic food."""
    cv2.rectangle(img, (cx - w // 2, cy - h // 2), (cx + w // 2, cy + h // 2), (120, 120, 120), -1)


DRAW_FUNCTIONS = {
    0: draw_chapati,
    1: draw_lemon_rice,
    2: draw_dal,
    3: draw_dosa,
    4: draw_idli,
    5: draw_generic,
}

NUM_CLASSES = len(DRAW_FUNCTIONS)

# -------------------------------------------------------------------
# Synthetic data generation
# -------------------------------------------------------------------

def generate_synthetic_data(img_dir, lbl_dir, count=500):
    for i in range(count):
        # 320x320 canvas with slight colour jitter for background
        bg_val = random.randint(200, 240)
        img = np.ones((320, 320, 3), dtype=np.uint8) * bg_val

        # Draw a white plate
        plate_radius = random.randint(120, 150)
        cv2.circle(img, (160, 160), plate_radius, (255, 255, 255), -1)

        labels = []

        # ~40% of images: single large dish (especially important for Dosa)
        single_large = random.random() < 0.40
        if single_large:
            # Favour Dosa (class 3) for single-large but allow others
            weights = [0.15, 0.15, 0.10, 0.35, 0.10, 0.15]
            class_id = random.choices(range(NUM_CLASSES), weights=weights, k=1)[0]

            # Large bounding box: 160-260 px
            w = random.randint(160, 260)
            h = random.randint(160, 260)
            cx = 160 + random.randint(-20, 20)
            cy = 160 + random.randint(-20, 20)

            DRAW_FUNCTIONS[class_id](img, cx, cy, w, h)

            x_center = cx / 320.0
            y_center = cy / 320.0
            width = w / 320.0
            height = h / 320.0
            labels.append(f"{class_id} {x_center:.6f} {y_center:.6f} {width:.6f} {height:.6f}")
        else:
            # Multiple items on plate (1-4)
            num_items = random.randint(1, 4)
            placed_rects = []

            for _ in range(num_items):
                class_id = random.randint(0, NUM_CLASSES - 1)

                # For Idli, sometimes draw a cluster of 2-3 small idlis as ONE bbox
                if class_id == 4:
                    # cluster idlis inside one bbox
                    cluster_w = random.randint(70, 120)
                    cluster_h = random.randint(70, 120)
                    cx, cy = _find_placement(placed_rects, cluster_w, cluster_h)
                    placed_rects.append((cx, cy, cluster_w, cluster_h))

                    idli_r = min(cluster_w, cluster_h) // 4
                    offsets = [(cx - idli_r, cy - idli_r), (cx + idli_r, cy - idli_r), (cx, cy + idli_r)]
                    for ox, oy in offsets[:random.randint(2, 3)]:
                        draw_idli(img, ox, oy, idli_r * 2, idli_r * 2)

                    x_center = cx / 320.0
                    y_center = cy / 320.0
                    width = cluster_w / 320.0
                    height = cluster_h / 320.0
                    labels.append(f"{class_id} {x_center:.6f} {y_center:.6f} {width:.6f} {height:.6f}")
                else:
                    w = random.randint(50, 100)
                    h = random.randint(50, 100)
                    cx, cy = _find_placement(placed_rects, w, h)
                    placed_rects.append((cx, cy, w, h))

                    DRAW_FUNCTIONS[class_id](img, cx, cy, w, h)

                    x_center = cx / 320.0
                    y_center = cy / 320.0
                    width = w / 320.0
                    height = h / 320.0
                    labels.append(f"{class_id} {x_center:.6f} {y_center:.6f} {width:.6f} {height:.6f}")

        # Save image and label
        img_name = f"food_{i:04d}.jpg"
        lbl_name = f"food_{i:04d}.txt"
        cv2.imwrite(os.path.join(img_dir, img_name), img)
        with open(os.path.join(lbl_dir, lbl_name), "w") as f:
            f.write("\n".join(labels))


def _find_placement(placed_rects, w, h):
    """Try to find a non-overlapping position on the plate."""
    for _attempt in range(20):
        cx = random.randint(80, 240)
        cy = random.randint(80, 240)
        overlap = False
        for px, py, pw, ph in placed_rects:
            if abs(cx - px) < (w + pw) / 2 and abs(cy - py) < (h + ph) / 2:
                overlap = True
                break
        if not overlap:
            return cx, cy
    # Fallback: return whatever we found last
    return cx, cy


print("Generating train data (500 images)...")
generate_synthetic_data(train_img_dir, train_lbl_dir, 500)
print("Generating val data (100 images)...")
generate_synthetic_data(val_img_dir, val_lbl_dir, 100)
print("Dataset generation complete.")
