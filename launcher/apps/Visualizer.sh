#!/usr/bin/env bash
curl -fsS -X POST -H "Authorization: Bearer $(cat ~/.config/vcs-agent/token)" "http://127.0.0.1:8765/visualizer?mode=auto" >/dev/null
# Stay alive while projectM runs so Pegasus doesn't immediately pop back on top
while flatpak ps --columns=application | grep -qx net.sourceforge.projectM; do
  sleep 1
done

