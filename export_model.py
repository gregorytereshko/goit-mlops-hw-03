import torch
import torchvision.models as models

# Завантажуємо pretrained MobileNetV2
model = models.mobilenet_v2(pretrained=True)
model.eval()

# Експортуємо у TorchScript
example = torch.rand(1, 3, 224, 224)
traced = torch.jit.trace(model, example)
traced.save("model.pt")

print("✅ Модель збережено у model.pt")