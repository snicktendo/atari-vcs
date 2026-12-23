#!/usr/bin/env bash
# Console-style, controller-driven launcher for the Atari VCS.
# Installs Pegasus Frontend + RetroArch + Spotify, adds an
# "Apps" system (Moonlight, RetroArch, Spotify, Jellyfin, Visualizer, Desktop) and
# autostarts ES-DE fullscreen at login.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== 1. Flatpak apps (RetroArch, Spotify, Moonlight, Jellyfin, projectM) ==="
sudo apt-get install -y -qq curl python3 pulseaudio-utils xdotool wmctrl steam-devices gamemode libfuse2t64 2>/dev/null \
  || sudo apt-get install -y -qq curl python3 pulseaudio-utils xdotool wmctrl steam-devices gamemode libfuse2
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub \
  org.libretro.RetroArch \
  com.spotify.Client \
  com.moonlight_stream.Moonlight \
  org.jellyfin.JellyfinDesktop \
  com.valvesoftware.Steam \
  net.sourceforge.projectM \
  org.pegasus_frontend.Pegasus

echo "=== 2. Pegasus: allow it to start host apps, add 'Apps' collection ==="
flatpak override --user --filesystem=home --talk-name=org.freedesktop.Flatpak org.pegasus_frontend.Pegasus
mkdir -p "$HOME/ROMs/apps"
cp "$SCRIPT_DIR"/apps/*.sh "$HOME/ROMs/apps/"
chmod +x "$HOME/ROMs/apps/"*.sh
{
  echo "collection: Apps"
  echo "extensions: sh"
  echo "launch: flatpak-spawn --host bash \"{file.path}\""
  for f in "$HOME/ROMs/apps/"*.sh; do n=$(basename "$f" .sh); printf '\ngame: %s\nfile: %s.sh\n' "$n" "$n"; done
} > "$HOME/ROMs/apps/metadata.pegasus.txt"
PCFG="$HOME/.var/app/org.pegasus_frontend.Pegasus/config/pegasus-frontend"
mkdir -p "$PCFG"
grep -qx "$HOME/ROMs/apps" "$PCFG/game_dirs.txt" 2>/dev/null || echo "$HOME/ROMs/apps" >> "$PCFG/game_dirs.txt"

echo "=== 3. Autostart Pegasus & disable screen lock/blanking (console mode) ==="
gsettings set org.gnome.desktop.screensaver lock-enabled false 2>/dev/null || true
gsettings set org.gnome.desktop.screensaver idle-activation-enabled false 2>/dev/null || true
gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null || true
gsettings set org.gnome.settings-daemon.plugins.power idle-dim false 2>/dev/null || true
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing' 2>/dev/null || true
gsettings set org.gnome.desktop.lockdown disable-lock-screen true 2>/dev/null || true
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/pegasus.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Pegasus Console Launcher
Exec=flatpak run org.pegasus_frontend.Pegasus
X-GNOME-Autostart-Delay=3
EOF
rm -f "$HOME/.config/autostart/es-de.desktop"

echo "DONE. Reboot (or: flatpak run org.pegasus_frontend.Pegasus). RetroArch has its own controller UI for ROMs in ~/ROMs."