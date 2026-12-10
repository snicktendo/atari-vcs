#!/usr/bin/env bash
# Console-style, controller-driven launcher for the Atari VCS.
# Installs ES-DE (EmulationStation Desktop Edition) + RetroArch + Spotify, adds an
# "Apps" system (Moonlight, RetroArch, Spotify, Jellyfin, Visualizer, Desktop) and
# autostarts ES-DE fullscreen at login.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 1. Flatpak apps (RetroArch, Spotify, Moonlight, Jellyfin, projectM) ==="
sudo apt-get install -y -qq curl python3 pulseaudio-utils xdotool libfuse2t64 2>/dev/null \
  || sudo apt-get install -y -qq curl python3 pulseaudio-utils xdotool libfuse2
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub \
  org.libretro.RetroArch \
  com.spotify.Client \
  com.moonlight_stream.Moonlight \
  com.github.iwalton3.jellyfin-media-player \
  net.sourceforge.projectM

echo "=== 2. ES-DE AppImage (latest release) ==="
mkdir -p "$HOME/Applications"
URL=$(curl -fsSL "https://gitlab.com/api/v4/projects/es-de%2Femulationstation-de/releases" \
  | python3 -c 'import sys,json
for r in json.load(sys.stdin):
    for l in r["assets"]["links"]:
        n=l["name"]
        if n.endswith("x64.AppImage") and "SteamDeck" not in n:
            print(l["url"]); sys.exit()')
curl -fL "$URL" -o "$HOME/Applications/ES-DE.AppImage"
chmod +x "$HOME/Applications/ES-DE.AppImage"

echo "=== 3. 'Apps' system + launch scripts ==="
mkdir -p "$HOME/ES-DE/custom_systems" "$HOME/ROMs/apps"
cp "$SCRIPT_DIR/es_systems.xml" "$HOME/ES-DE/custom_systems/es_systems.xml"
cp "$SCRIPT_DIR"/apps/*.sh "$HOME/ROMs/apps/"
chmod +x "$HOME/ROMs/apps/"*.sh
# Standard ROM folders so RetroArch-backed systems show up in ES-DE automatically
mkdir -p "$HOME/ROMs"/{nes,snes,genesis,n64,gba,psx,atari2600,arcade}

echo "=== 4. Autostart ES-DE at login ==="
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/es-de.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=ES-DE Console Launcher
Exec=$HOME/Applications/ES-DE.AppImage
X-GNOME-Autostart-Delay=3
EOF

echo "DONE. Reboot (or run ~/Applications/ES-DE.AppImage). Drop ROMs into ~/ROMs/<system>/."
