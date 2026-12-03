import numpy as np
import tensorflow as tf
import cv2
import os

def main():
    model_path = "best_int8.tflite"
    if not os.path.exists(model_path):
        print(f"Model {model_path} not found.")
        return

    # Load TFLite model
    interpreter = tf.lite.Interpreter(model_path=model_path)
    interpreter.allocate_tensors()

    # Get input and output tensors
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print("Input Details:")
    print(input_details)
    print("\nOutput Details:")
    print(output_details)

    # Load validation image
    img_path = os.path.join("datasets", "food", "images", "val", "food_0000.jpg")
    if not os.path.exists(img_path):
        print(f"Validation image {img_path} not found.")
        return

    # Preprocess image
    img = cv2.imread(img_path)
    img = cv2.resize(img, (320, 320))
    # Normalize to 0.0 - 1.0
    img = img.astype(np.float32) / 255.0

    # Match input shape and type
    input_shape = input_details[0]['shape']
    input_dtype = input_details[0]['dtype']
    
    print(f"\nExpected Input Shape: {input_shape}")
    print(f"Expected Input Dtype: {input_dtype}")

    # Quantize input if necessary
    if input_dtype == np.int8 or input_dtype == np.uint8:
        scale, zero_point = input_details[0]['quantization']
        # Quantization formula: q = f / scale + zero_point
        input_data = (img / scale + zero_point).astype(input_dtype)
        # Add batch dimension: shape [1, 320, 320, 3] or [1, 3, 320, 320]
        if input_shape[1] == 3: # NCHW
            input_data = np.transpose(input_data, (2, 0, 1))
        input_data = np.expand_dims(input_data, axis=0)
    else: # Float32
        input_data = np.expand_dims(img, axis=0).astype(np.float32)

    print(f"Feeding input tensor of shape {input_data.shape} and dtype {input_data.dtype}")

    # Set input tensor
    interpreter.set_tensor(input_details[0]['index'], input_data)

    # Run inference
    interpreter.invoke()

    # Get raw output
    output_data = interpreter.get_tensor(output_details[0]['index'])
    print(f"\nRaw Output Shape: {output_data.shape}")
    print(f"Raw Output Dtype: {output_data.dtype}")

    # Dequantize output if necessary
    if output_data.dtype == np.int8 or output_data.dtype == np.uint8:
        scale, zero_point = output_details[0]['quantization']
        output_data = (output_data.astype(np.float32) - zero_point) * scale

    # Output shape is typically [1, 8, 2100] (4 box coords + 4 class scores)
    # Parse bounding boxes
    boxes = []
    num_classes = output_data.shape[1] - 4
    num_anchors = output_data.shape[2]

    print(f"Num Classes: {num_classes}, Num Anchors: {num_anchors}")

    for i in range(num_anchors):
        # Extract class scores
        scores = output_data[0, 4:, i]
        max_score = np.max(scores)
        class_id = np.argmax(scores)

        # Threshold check (use a lower threshold since INT8 has lower activations)
        if max_score > 0.15:
            cx, cy, w, h = output_data[0, :4, i]
            # Mapped to coordinates
            left = cx - w / 2
            top = cy - h / 2
            boxes.append({
                "class_id": class_id,
                "label": ["Chapati", "Lemon_Rice", "Dal", "Generic_Food"][class_id],
                "score": max_score,
                "box": [left, top, w, h]
            })

    print(f"\nParsed {len(boxes)} candidates with score > 0.15:")
    # Apply standard NMS
    boxes = sorted(boxes, key=lambda x: x['score'], reverse=True)
    selected_boxes = []
    
    # Simple NMS
    def calculate_iou(box1, box2):
        l1, t1, w1, h1 = box1
        r1, b1 = l1 + w1, t1 + h1
        l2, t2, w2, h2 = box2
        r2, b2 = l2 + w2, t2 + h2
        
        inter_l = max(l1, l2)
        inter_t = max(t1, t2)
        inter_r = min(r1, r2)
        inter_b = min(b1, b2)
        
        if inter_r < inter_l or inter_b < inter_t:
            return 0.0
            
        inter_area = (inter_r - inter_l) * (inter_b - inter_t)
        union_area = (w1 * h1) + (w2 * h2) - inter_area
        return inter_area / union_area

    for box in boxes:
        overlap = False
        for sel in selected_boxes:
            if calculate_iou(box['box'], sel['box']) > 0.45:
                overlap = True
                break
        if not overlap:
            selected_boxes.append(box)

    print(f"Final NMS Detections ({len(selected_boxes)}):")
    for b in selected_boxes:
        print(f"  - Food: {b['label']} | Score: {b['score']:.2f} | BBox (cx, cy, w, h): {b['box']}")

if __name__ == "__main__":
    main()
