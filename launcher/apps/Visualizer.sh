#!/usr/bin/env bash
curl -fsS -X POST -H "Authorization: Bearer $(cat ~/.config/vcs-agent/token)" http://127.0.0.1:8765/visualizer?mode=auto
