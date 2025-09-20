#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="install.log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== $(date) Початок встановлення інструментів ==="

check_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Docker
if check_cmd docker; then
  echo "✔ Docker: $(docker --version)"
else
  echo "➜ Встановлюємо Docker..."
  sudo apt-get update
  sudo apt-get install -y \
    ca-certificates curl gnupg lsb-release
  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/$(. /etc/os-release; echo "$ID")/gpg | \
    sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/$(. /etc/os-release; echo "$ID") \
    $(lsb_release -cs) stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

# Docker Compose (legacy CLI)
if check_cmd docker-compose; then
  echo "✔ Docker Compose: $(docker-compose --version)"
else
  echo "➜ Встановлюємо Docker Compose..."
  sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" \
    -o /usr/local/bin/docker-compose
  sudo chmod +x /usr/local/bin/docker-compose
fi

# Python
if check_cmd python3; then
  PY_VER=$(python3 -V | awk '{print $2}')
  echo "✔ Python знайдений: $PY_VER"
else
  echo "➜ Встановлюємо Python 3.9+..."
  sudo apt-get update
  sudo apt-get install -y python3 python3-pip python3-venv
fi

# pip
if check_cmd pip3; then
  echo "✔ pip: $(pip3 --version)"
else
  sudo apt-get install -y python3-pip
fi

# Python-бібліотеки
for pkg in torch torchvision pillow django; do
  python3 -c "import $pkg" 2>/dev/null && \
    echo "✔ $pkg вже є" || \
    pip3 install "$pkg"
done

echo "=== $(date) Встановлення завершено ==="