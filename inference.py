import sys
import torch
from torchvision import transforms
from PIL import Image
import json
import urllib.request

# Завантаження моделі
model = torch.jit.load("model.pt")
model.eval()

# Завантажуємо словник класів (ImageNet)
url = "https://raw.githubusercontent.com/pytorch/hub/master/imagenet_classes.txt"
imagenet_classes = []
with urllib.request.urlopen(url) as f:
    imagenet_classes = [line.strip() for line in f.readlines()]

def predict(image_path):
    input_image = Image.open(image_path).convert("RGB")
    preprocess = transforms.Compose([
        transforms.Resize(256),
        transforms.CenterCrop(224),
        transforms.ToTensor(),
        transforms.Normalize(mean=[0.485, 0.456, 0.406],
                             std=[0.229, 0.224, 0.225]),
    ])
    input_tensor = preprocess(input_image).unsqueeze(0)

    with torch.no_grad():
        output = model(input_tensor)
        probs = torch.nn.functional.softmax(output[0], dim=0)
        top3 = torch.topk(probs, 3)

    results = [(imagenet_classes[idx], float(probs[idx])) for idx in top3.indices]
    return results

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Використання: python inference.py <image_path>")
        sys.exit(1)

    image_path = sys.argv[1]
    preds = predict(image_path)
    print("Top-3 класи:")
    for cls, prob in preds:
        print(f"{cls}: {prob:.4f}")