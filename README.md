# Atari VCS — 24/7 Local Home Assistant Voice & Living-Room Media Hub

Turn an **Atari VCS (modern Ryzen Embedded R1606G)** running Ubuntu Desktop into a quiet, always-on smart-home voice pipeline and living-room entertainment/visualizer box:

* **24/7 Local Home Assistant Assist Voice Pipeline (Docker / Wyoming Protocol):**
  * **Faster-Whisper (`base-int8`)** Speech-to-Text on port `10300`
  * **Piper (`en_GB-alan-medium`)** Text-to-Speech on port `10200`
  * **OpenWakeWord (`hey_jarvis`)** Wake Word detection on port `10400`
* **Living-Room Media, Game Streaming & Vinyl Visualizer (Flathub):**
  * **Jellyfin Desktop** — stream your local media server over HDMI
  * **Moonlight** — stream 4K60 games over LAN from a gaming PC running Sunshine
  * **projectM (MilkDrop)** — real-time 3D audio-reactive music visualizer

---

## Hardware & Ubuntu Install Notes

This setup was built on an Atari VCS upgraded with an **M.2 SATA SSD** and **32 GB RAM** running **Ubuntu Desktop LTS** (internal 32 GB eMMC disabled).

### Atari VCS BIOS / USB Boot Tips
* Create your Ubuntu USB installer with **Rufus** using **`GPT` / `UEFI (non CSM)`**. *(If the VCS hangs on a blinking `_`, try rewriting the USB in Rufus using **DD Image mode** or disabling **Secure Boot** in BIOS.)*
* Plug the USB stick into a **rear USB port** and tap **`F7`** at power-on to jump straight to the Boot Manager.
* During Ubuntu installation, check **Log in automatically** so the living-room desktop recovers cleanly after any reboot without needing a keyboard.

---

## Quick Start

1. Clone this repository on your Atari VCS:
   ```bash
   git clone https://github.com/snicktendo/atari-vcs.git
   cd atari-vcs
   ```
2. Run the automated setup script (optionally pass your `LAN_SUBNET` if you use something other than `192.168.1.0/24`):
   ```bash
   bash setup-vcs.sh
   ```
3. Give your Atari VCS's Ethernet port a **static DHCP reservation** on your router so its IP address never changes.

---

## Connecting to Home Assistant Assist

In Home Assistant, go to **Settings → Devices & Services → Add Integration → Wyoming Protocol** and add each service using your Atari VCS's IP address:

| Service | Port | Default Config |
| :--- | :---: | :--- |
| **Whisper (STT)** | `10300` | `base-int8` (`en`) |
| **Piper (TTS)** | `10200` | `en_GB-alan-medium` |
| **OpenWakeWord** | `10400` | `hey_jarvis` |

Then go to **Settings → Voice Assistants**, select your assistant pipeline, and assign **faster-whisper**, **piper** (set Language to `en_GB` to select `alan (medium)`), and **openwakeword**.

> **Tip:** Enable **"Prefer handling commands locally"** in your Voice Assistant settings so everyday commands (lights, thermostat, shopping lists) execute in <100ms 24/7 even if your heavier LLM PC is asleep or off!

---

## Bonus: Vinyl Visualizer with a Denon AVR (`Video Select`)

If your turntable is plugged into your Denon AVR's **`PHONO`** input and your Atari VCS is on an HDMI input:
1. Switch your Denon AVR to **`PHONO`**.
2. Press **Option** on the Denon remote → **Video Select** → **On** → select the **Atari VCS HDMI input**.
3. Your Denon will play pure analog `PHONO` audio while simultaneously outputting **projectM** visuals from the Atari VCS to your TV or projector!

---

## Customizing Voices or Whisper Models

Edit `/opt/merlin-vcs/docker-compose.yml` (change `--voice` for Piper or `--model` for Whisper) and re-apply with:

```bash
cd /opt/merlin-vcs && sudo docker compose up -d
```

---

## Console Launcher, Merlin Control & Spotify

```bash
bash launcher/install-launcher.sh   # Pegasus (controller UI) + RetroArch + Spotify, autostarts at login
bash vcs-agent/install-agent.sh     # LAN API for Merlin / Home Assistant on :8765
```

* **Pegasus** boots fullscreen; the **Apps** row has Moonlight, RetroArch, Spotify, Jellyfin, Visualizer, Desktop. Games are browsed in RetroArch's own controller UI.
* **vcs-agent** (`~/.config/vcs-agent/agent.env`): set `PHONO_SOURCE` (USB line-in carrying the turntable) and the Spotify app credentials, then `python3 ~/.local/bin/vcs_agent.py spotify-auth`.
* Home Assistant package: `home-assistant/packages/atari_vcs.yaml` (scripts `vinyl_visualizer`, `vcs_launch_app`, `vcs_spotify_playlist`).
* Use the **Ubuntu on Xorg** session so apps can be fullscreened/focused automatically.

### Vinyl → MP3 backups

The PLX-500's USB output is recorded with ffmpeg to 320 kbps MP3 at `\\192.168.1.51\media\Music\Vinyl\<Artist>\<Album>\<Side>.mp3` (falls back to `~/Music/Vinyl`). Start/stop with the **Record Vinyl** tile in Pegasus, the HA scripts `vinyl_record_start` / `vinyl_record_stop`, or just ask Merlin.
