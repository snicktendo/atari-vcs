#!/usr/bin/env bash
# Toggle: first launch starts recording the turntable, next launch stops and saves the MP3
curl -fsS -X POST -H "Authorization: Bearer $(cat ~/.config/vcs-agent/token)" http://127.0.0.1:8765/record/toggle
