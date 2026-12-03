from ultralytics import YOLO

def main():
    # Load a model
    model = YOLO("yolov8n.pt")  # load a pretrained model

    # Train the model
    # short run of 10 epochs, imgsz=320, device='cpu' to validate pipeline
    results = model.train(
        data="data.yaml",
        epochs=30,
        imgsz=320,
        workers=2,
        project="runs",
        name="train"
    )
    print("Training finished successfully.")

if __name__ == "__main__":
    main()
