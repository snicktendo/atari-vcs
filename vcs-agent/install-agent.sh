#!/usr/bin/env bash
# Installs vcs-agent as a systemd *user* service (runs inside the desktop session so it can open windows).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAN_SUBNET="${LAN_SUBNET:-192.168.1.0/24}"
CFG="$HOME/.config/vcs-agent"
mkdir -p "$CFG" "$HOME/.local/bin" "$HOME/.config/systemd/user"
install -m 755 "$SCRIPT_DIR/vcs_agent.py" "$HOME/.local/bin/vcs_agent.py"

[ -f "$CFG/token" ] || { python3 -c 'import secrets;print(secrets.token_urlsafe(32))' > "$CFG/token"; chmod 600 "$CFG/token"; }
[ -f "$CFG/agent.env" ] || { cp "$SCRIPT_DIR/agent.env.example" "$CFG/agent.env"; chmod 600 "$CFG/agent.env"; }

cat > "$HOME/.config/systemd/user/vcs-agent.service" <<EOF
[Unit]
Description=VCS agent (Merlin / Home Assistant control API)
PartOf=graphical-session.target
After=graphical-session.target

[Service]
ExecStart=/usr/bin/python3 %h/.local/bin/vcs_agent.py
Restart=always
RestartSec=3

[Install]
WantedBy=graphical-session.target
EOF
systemctl --user daemon-reload
systemctl --user enable --now vcs-agent.service

if command -v ufw >/dev/null && sudo ufw status | grep -q "Status: active"; then
  sudo ufw allow from "$LAN_SUBNET" to any port 8765 proto tcp
fi

echo "vcs-agent running on port 8765."
echo "Home Assistant secrets.yaml ->  vcs_agent_auth: \"Bearer $(cat "$CFG/token")\""
echo "Audio inputs available for PHONO_SOURCE:"; pactl list short sources | awk '{print "  "$2}'
