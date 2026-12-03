import os
import subprocess
import numpy as np
import cv2
from ultralytics import YOLO

def main():
    # Load the trained model weights
    model_path = os.path.join("runs", "detect", "runs", "train", "weights", "best.pt")
    if not os.path.exists(model_path):
        print(f"Model weights not found at {model_path}. Exiting.")
        return

    model = YOLO(model_path)

    # 1. Export to ONNX (Supported on Windows)
    print("Exporting model to ONNX...")
    onnx_path = model.export(
        format="onnx",
        imgsz=320,
        dynamic=False
    )
    print(f"ONNX model generated at: {onnx_path}")

    # 2. Generate representative dataset for INT8 Calibration
    # We will read validation images and save them as a numpy array in NCHW format
    val_images_dir = "datasets/food/images/val"
    calibration_data = []
    
    if os.path.exists(val_images_dir):
        image_files = [os.path.join(val_images_dir, f) for f in os.listdir(val_images_dir) if f.endswith(".jpg")]
        # Take up to 20 images
        for img_path in image_files[:20]:
            img = cv2.imread(img_path)
            img = cv2.resize(img, (320, 320))
            # Normalize to 0.0 - 1.0
            img = img.astype(np.float32) / 255.0
            # Keep NHWC format [320, 320, 3] as SavedModel transposes input
            calibration_data.append(img)
            
    if len(calibration_data) > 0:
        calibration_data = np.array(calibration_data, dtype=np.float32)
        np.save("calibration_data.npy", calibration_data)
        print(f"Saved calibration dataset of shape {calibration_data.shape} to calibration_data.npy")
    else:
        print("No validation images found for calibration!")
        return

    # 3. Use onnx2tf to convert ONNX to TensorFlow SavedModel
    print("Converting ONNX to TensorFlow SavedModel using onnx2tf...")
    saved_model_dir = os.path.join("runs", "detect", "runs", "train", "weights", "best_saved_model")
    os.makedirs(saved_model_dir, exist_ok=True)
    
    import sys
    cmd = [
        sys.executable,
        "-m", "onnx2tf",
        "-i", onnx_path,
        "-o", saved_model_dir,
        "-tb", "tf_converter",    # Use tf_converter backend to output SavedModel
        "-osd",                   # Save TensorFlow SavedModel
        "-n"                      # Disable validation check
    ]
    
    try:
        # Run onnx2tf command to get SavedModel
        result = subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        print("onnx2tf converted ONNX to SavedModel successfully.")
    except subprocess.CalledProcessError as e:
        print("Error during onnx2tf conversion:")
        print(e.stderr)
        print(e.stdout)
        return
        
    # 4. Perform INT8 Quantization in Python using TFLiteConverter
    print("Running INT8 Quantization using TensorFlow Lite Converter...")
    import tensorflow as tf
    
    def representative_dataset_gen():
        # Yield calibration images one by one
        # input shape must be [1, 3, 320, 320]
        for img in calibration_data:
            yield [np.expand_dims(img, axis=0)]

    try:
        # The TFLiteConverter will read the input shapes from the SavedModel.
        converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_dir)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        converter.representative_dataset = representative_dataset_gen
        
        # Ensure full integer quantization
        converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
        converter.inference_input_type = tf.int8
        converter.inference_output_type = tf.int8
        
        tflite_model = converter.convert()
        
        # Save quantized model
        tflite_output_path = "best_int8.tflite"
        with open(tflite_output_path, "wb") as f:
            f.write(tflite_model)
            
        size_mb = os.path.getsize(tflite_output_path) / (1024 * 1024)
        print(f"INT8 TFLite Model generated successfully! Size: {size_mb:.2f} MB")
        
    except Exception as e:
        print(f"Quantization error: {e}")
        # If full integer fails due to input/output type constraints, try standard INT8 with float IO fallbacks
        try:
            print("Attempting INT8 quantization with float fallback...")
            converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_dir)
            converter.optimizations = [tf.lite.Optimize.DEFAULT]
            converter.representative_dataset = representative_dataset_gen
            tflite_model = converter.convert()
            
            tflite_output_path = "best_int8.tflite"
            with open(tflite_output_path, "wb") as f:
                f.write(tflite_model)
                
            size_mb = os.path.getsize(tflite_output_path) / (1024 * 1024)
            print(f"INT8 (Float Fallback) TFLite Model generated successfully! Size: {size_mb:.2f} MB")
        except Exception as ex:
            print(f"Fallback Quantization error: {ex}")

if __name__ == "__main__":
    main()
