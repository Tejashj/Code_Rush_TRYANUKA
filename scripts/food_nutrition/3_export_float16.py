import os
import tensorflow as tf

def main():
    saved_model_dir = os.path.join("runs", "detect", "runs", "train", "weights", "best_saved_model")
    if not os.path.exists(saved_model_dir):
        print(f"SavedModel directory {saved_model_dir} not found.")
        return

    print("Converting SavedModel to standard Float16 TFLite...")
    converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_dir)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    
    # Do not set inference_input_type or inference_output_type to keep them as Float32
    try:
        tflite_model = converter.convert()
        output_path = "best_float16.tflite"
        with open(output_path, "wb") as f:
            f.write(tflite_model)
        size_mb = os.path.getsize(output_path) / (1024 * 1024)
        print(f"Float16 TFLite model generated successfully! Size: {size_mb:.2f} MB")
    except Exception as e:
        print(f"Conversion error: {e}")

if __name__ == "__main__":
    main()
