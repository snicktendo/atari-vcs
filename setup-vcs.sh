#!/usr/bin/env bash
set -euo pipefail

# Optional: override your LAN subnet before running (e.g., LAN_SUBNET=10.0.0.0/24 bash setup-vcs.sh)
LAN_SUBNET="${LAN_SUBNET:-192.168.1.0/24}"
INSTALL_DIR="/opt/merlin-vcs"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 1. Disabling Sleep/Suspend (24/7 Server Mode) ==="
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target >/dev/null 2>&1 || true

echo "=== 2. Installing Core Tools, Docker & Flatpak ==="
sudo apt-get update -qq
sudo apt-get install -y -qq ca-certificates curl flatpak

if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sh
fi
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER" || true

echo "=== 3. Starting 24/7 Local Voice Stack (Whisper + Piper + OpenWakeWord) ==="
sudo mkdir -p "${INSTALL_DIR}"
sudo cp "${SCRIPT_DIR}/docker-compose.yml" "${INSTALL_DIR}/docker-compose.yml"
cd "${INSTALL_DIR}"
sudo docker compose up -d
sudo docker compose ps

echo "=== 4. Opening LAN-Only Firewall Ports (if UFW is active) ==="
if command -v ufw >/dev/null 2>&1 && sudo ufw status | grep -q "Status: active"; then
  sudo ufw allow from "${LAN_SUBNET}" to any port 22,10200,10300,10400 proto tcp
fi

echo "=== 5. Installing Living-Room Apps (Jellyfin, Moonlight & projectM) ==="
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub \
  com.github.iwalton3.jellyfin-media-player \
  com.moonlight_stream.Moonlight \
  net.sourceforge.projectM

IP=$(hostname -I | awk '{print $1}')
echo ""
echo "DONE! Atari VCS Voice + Living-Room Media Hub is live on ${IP}:"
echo "  Whisper STT:   ${IP}:10300 (base-int8)"
echo "  Piper TTS:     ${IP}:10200 (en_GB-alan-medium)"
echo "  OpenWakeWord:  ${IP}:10400 (hey_jarvis)"
echo "  Desktop Apps:  Jellyfin Desktop, Moonlight, projectM Visualizer"
