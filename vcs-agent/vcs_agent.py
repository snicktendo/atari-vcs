#!/usr/bin/env python3
"""vcs-agent: tiny LAN API so Merlin / Home Assistant can drive the Atari VCS.

Endpoints (all need header  Authorization: Bearer <token>):
  GET  /status                         -> running apps, default audio source
  POST /launch/<app>                   -> moonlight | retroarch | spotify | jellyfin | launcher
  POST /visualizer?mode=phono|spotify|auto
  POST /stop                           -> close all managed apps, return to Pegasus launcher
  POST /record/start|stop|toggle      -> JSON {"artist","album","side","max_minutes"} -> 320k MP3
  POST /spotify/playlist               -> JSON {"name": str, "tracks": ["artist - title", ...],
                                            "description": str, "play": bool}
  POST /spotify/play                   -> JSON {"uri": "spotify:playlist:..."}  (on this VCS)

One-time Spotify auth:  python3 vcs_agent.py spotify-auth
"""
import glob, json, os, socket, subprocess, sys, time, base64, urllib.parse, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

CFG_DIR = os.path.expanduser("~/.config/vcs-agent")
TOKEN = open(os.path.join(CFG_DIR, "token")).read().strip() if os.path.exists(os.path.join(CFG_DIR, "token")) else ""
ENV = {}
if os.path.exists(os.path.join(CFG_DIR, "agent.env")):
    for line in open(os.path.join(CFG_DIR, "agent.env")):
        if "=" in line and not line.lstrip().startswith("#"):
            k, v = line.strip().split("=", 1)
            ENV[k] = v.strip('"')
cfg = lambda k, d="": ENV.get(k, os.environ.get(k, d))

APPS = {
    "moonlight": "com.moonlight_stream.Moonlight",
    "retroarch": "org.libretro.RetroArch",
    "spotify": "com.spotify.Client",
    "jellyfin": "org.jellyfin.JellyfinDesktop",
    "steam": "com.valvesoftware.Steam",
    "visualizer": "net.sourceforge.projectM",
}
LAUNCHER = "org.pegasus_frontend.Pegasus"
PHONO_SOURCE = cfg("PHONO_SOURCE")          # e.g. alsa_input.usb-BEHRINGER_UCA202...analog-stereo
SPOTIFY_DEVICE = cfg("SPOTIFY_DEVICE", socket.gethostname())
PORT = int(cfg("PORT", "8765"))
RECORD_DIR = cfg("RECORD_DIR", "/mnt/nas-media/Music/Vinyl" if os.path.ismount("/mnt/nas-media")
                 else os.path.expanduser("~/Music/Vinyl"))
REC = {"proc": None, "file": None, "started": 0}


def sh(*args, check=False):
    return subprocess.run(args, capture_output=True, text=True, check=check).stdout.strip()


def spawn(*args):
    subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)


def audio_setup():
    """Turntable USB = input only; everything the VCS plays goes out HDMI to the Denon."""
    cards = sh("pactl", "list", "short", "cards").splitlines()
    for line in cards:
        name = line.split("\t")[1] if "\t" in line else ""
        if PHONO_SOURCE and name.startswith("alsa_card.usb") and name.split("alsa_card.")[1] in PHONO_SOURCE:
            sh("pactl", "set-card-profile", name, "input:analog-stereo")
        elif name.startswith("alsa_card.pci"):
            sh("pactl", "set-card-profile", name, cfg("HDMI_PROFILE", "output:hdmi-stereo"))
    for s in sh("pactl", "list", "short", "sinks").splitlines():
        if "hdmi" in s:
            sh("pactl", "set-default-sink", s.split("\t")[1])
            break
    if PHONO_SOURCE:  # turntable USB is always the default capture device
        sh("pactl", "set-default-source", PHONO_SOURCE)
        sh("pactl", "set-source-volume", PHONO_SOURCE, cfg("PHONO_GAIN", "130%"))


def running():
    out = sh("flatpak", "ps", "--columns=application")
    return [k for k, v in APPS.items() if v in out.split()]


def stop_all(except_app=None):
    for k, v in APPS.items():
        if k != except_app:
            sh("flatpak", "kill", v)


def xenv():
    env = os.environ.copy()
    env.setdefault("DISPLAY", ":0")
    if not env.get("XAUTHORITY"):
        m = sorted(glob.glob(f"/run/user/{os.getuid()}/.mutter-Xwaylandauth.*"))
        if m:
            env["XAUTHORITY"] = m[-1]
    return env


def fullscreen_window(title_match, timeout=8):
    """Focus and fullscreen an X11/XWayland window by title using wmctrl."""
    env = xenv()
    deadline = time.time() + timeout
    while time.time() < deadline:
        out = subprocess.run(["wmctrl", "-l"], capture_output=True, text=True, env=env).stdout
        for line in out.splitlines():
            if title_match.lower() in line.lower():
                wid = line.split()[0]
                subprocess.run(["wmctrl", "-i", "-a", wid], env=env)
                subprocess.run(["wmctrl", "-i", "-r", wid, "-b", "add,fullscreen"], env=env)
                return True
        time.sleep(0.4)
    return False


def exit_overview():
    """Close GNOME Activities Overview so the launched app is focused fullscreen."""
    sh("gdbus", "call", "--session", "--dest", "org.gnome.Shell", "--object-path", "/org/gnome/Shell",
       "--method", "org.freedesktop.DBus.Properties.Set", "org.gnome.Shell", "OverviewActive", "<false>")


def launch(app):
    exit_overview()
    if app == "launcher":
        stop_all()
        if LAUNCHER not in sh("flatpak", "ps", "--columns=application").split():
            spawn("flatpak", "run", LAUNCHER)
        return {"ok": True, "app": "launcher"}
    if app not in APPS:
        return {"ok": False, "error": f"unknown app {app}"}
    audio_setup()
    # Close Pegasus so its fullscreen Wayland window never sits on top of the launched app
    sh("flatpak", "kill", LAUNCHER)
    stop_all(except_app="spotify" if app == "visualizer" else None)  # keep music playing under visualizer
    if app not in running():
        if app == "steam":
            spawn("flatpak", "run", APPS[app], "-bigpicture")
        else:
            spawn("flatpak", "run", APPS[app])
    return {"ok": True, "app": app}


def moonlight_stream(host="Starship", app="Steam Big Picture"):
    """Launch Moonlight directly into a host app (e.g. Steam Big Picture on Starship)."""
    exit_overview()
    audio_setup()
    sh("flatpak", "kill", LAUNCHER)
    stop_all()
    time.sleep(0.5)
    spawn("flatpak", "run", APPS["moonlight"], "stream", host, app)
    return {"ok": True, "host": host, "app": app}


def bind_projectm_source(target_source, timeout=8):
    """Wire projectM's PipeWire input directly to target_source (bypasses projectM's monitor-only default)."""
    is_monitor = target_source.endswith(".monitor")
    node = target_source[:-8] if is_monitor else target_source
    port_prefix = "monitor" if is_monitor else "capture"
    deadline = time.time() + timeout
    while time.time() < deadline:
        links = sh("pw-link", "-l")
        if "projectM:input_FL" in sh("pw-link", "-i"):
            # Disconnect any existing inputs feeding projectM
            cur_port = None
            for line in links.splitlines():
                if not line.startswith(" "):
                    cur_port = line.strip()
                elif "|<-" in line and cur_port in ("projectM:input_FL", "projectM:input_FR"):
                    src = line.split("|<-", 1)[1].strip()
                    sh("pw-link", "-d", src, cur_port)
            sh("pw-link", f"{node}:{port_prefix}_FL", "projectM:input_FL")
            sh("pw-link", f"{node}:{port_prefix}_FR", "projectM:input_FR")
            return True
        time.sleep(0.4)
    return False


def visualizer(mode="phono"):
    """Start projectM fullscreen, always listening to the PLX-500 USB input (mode kept for API compatibility)."""
    if not PHONO_SOURCE:
        return {"ok": False, "error": "PHONO_SOURCE not set in agent.env"}
    mode = "phono"
    audio_setup()
    target_source = PHONO_SOURCE
    # Ensure projectM's own config launches fullscreen natively (works on both Wayland and Xorg)
    cfg_inp = os.path.expanduser("~/.var/app/net.sourceforge.projectM/config/projectM/config.inp")
    if os.path.exists(cfg_inp):
        txt = open(cfg_inp).read().replace("Fullscreen  = false", "Fullscreen  = true").replace("Fullscreen = false", "Fullscreen = true")
        open(cfg_inp, "w").write(txt)
    sh("flatpak", "kill", APPS["visualizer"])
    time.sleep(0.5)
    launch("visualizer")
    exit_overview()
    fullscreen_window("projectM")
    bind_projectm_source(target_source)
    return {"ok": True, "app": "visualizer", "mode": mode, "source": target_source}


# ---------------- Vinyl recording ----------------
def projectm_watchdog():
    """Whenever projectM is running (Merlin, Pegasus or manual launch), keep it wired to the USB phono input."""
    while True:
        try:
            if PHONO_SOURCE:
                srcs, cur = set(), None
                for line in sh("pw-link", "-l").splitlines():
                    if not line.startswith(" "):
                        cur = line.strip()
                    elif cur == "projectM:input_FL" and "|<-" in line:
                        srcs.add(line.split("|<-", 1)[1].strip())
                if cur is not None and "projectM:input_FL" in sh("pw-link", "-i") and srcs != {f"{PHONO_SOURCE}:capture_FL"}:
                    bind_projectm_source(PHONO_SOURCE, timeout=1)
        except Exception:
            pass
        time.sleep(3)


def safe(s):
    return "".join(c for c in s if c not in '/\\:*?"<>|').strip() or "Untitled"


def record_start(body):
    """Record the turntable to MP3 (320k).  body: artist, album, side/title, max_minutes."""
    if REC["proc"] and REC["proc"].poll() is None:
        return {"ok": False, "error": f"already recording {REC['file']}"}
    if not PHONO_SOURCE:
        return {"ok": False, "error": "PHONO_SOURCE not set"}
    artist, album = safe(body.get("artist", "Unknown Artist")), safe(body.get("album", time.strftime("Vinyl %Y-%m-%d")))
    title = safe(body.get("side") or body.get("title") or time.strftime("Side %H%M"))
    folder = os.path.join(RECORD_DIR, artist, album)
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, f"{title}.mp3")
    n = 2
    while os.path.exists(path):
        path = os.path.join(folder, f"{title} ({n}).mp3"); n += 1
    mins = int(body.get("max_minutes", 45))  # safety stop if nobody says stop
    REC["proc"] = subprocess.Popen(
        ["ffmpeg", "-hide_banner", "-loglevel", "error", "-f", "pulse", "-i", PHONO_SOURCE, "-t", str(mins * 60),
         "-ac", "2", "-ar", "44100", "-c:a", "libmp3lame", "-b:a", "320k",
         "-metadata", f"artist={artist}", "-metadata", f"album={album}", "-metadata", f"title={title}", path],
        stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    REC.update(file=path, started=time.time())
    return {"ok": True, "recording": path, "max_minutes": mins}


def record_stop():
    p = REC["proc"]
    if not p or p.poll() is not None:
        return {"ok": False, "error": "not recording"}
    p.stdin.write(b"q"); p.stdin.flush()  # graceful stop so the MP3 is finalized
    try:
        p.wait(10)
    except subprocess.TimeoutExpired:
        p.terminate()
    secs = int(time.time() - REC["started"])
    return {"ok": True, "saved": REC["file"], "duration": f"{secs // 60}:{secs % 60:02d}"}


def record_status():
    p = REC["proc"]
    on = bool(p and p.poll() is None)
    return {"recording": on, "file": REC["file"], "seconds": int(time.time() - REC["started"]) if on else 0}


# ---------------- Spotify Web API ----------------
SP_TOKEN = {"access": None, "exp": 0}


def sp_token():
    if SP_TOKEN["access"] and time.time() < SP_TOKEN["exp"] - 60:
        return SP_TOKEN["access"]
    auth = base64.b64encode(f"{cfg('SPOTIFY_CLIENT_ID')}:{cfg('SPOTIFY_CLIENT_SECRET')}".encode()).decode()
    data = urllib.parse.urlencode({"grant_type": "refresh_token", "refresh_token": cfg("SPOTIFY_REFRESH_TOKEN")}).encode()
    req = urllib.request.Request("https://accounts.spotify.com/api/token", data, {"Authorization": f"Basic {auth}"})
    r = json.load(urllib.request.urlopen(req, timeout=10))
    SP_TOKEN.update(access=r["access_token"], exp=time.time() + r["expires_in"])
    return SP_TOKEN["access"]


def sp(method, path, body=None, params=None):
    url = "https://api.spotify.com/v1" + path + ("?" + urllib.parse.urlencode(params) if params else "")
    req = urllib.request.Request(url, json.dumps(body).encode() if body is not None else None, method=method,
                                 headers={"Authorization": f"Bearer {sp_token()}", "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=15) as r:
        raw = r.read()
        return json.loads(raw) if raw else {}


def sp_device_id():
    for d in sp("GET", "/me/player/devices").get("devices", []):
        if d["name"].lower() == SPOTIFY_DEVICE.lower():
            return d["id"]
    return None


def sp_play(uri):
    if "spotify" not in running():
        launch("spotify")
    dev = None
    for _ in range(20):  # wait for the desktop client to register as a Connect device
        dev = sp_device_id()
        if dev:
            break
        time.sleep(1)
    if not dev:
        return {"ok": False, "error": f"Spotify device '{SPOTIFY_DEVICE}' not found (signed in?)"}
    sp("PUT", "/me/player/play", {"context_uri": uri}, {"device_id": dev})
    return {"ok": True, "playing": uri, "device": SPOTIFY_DEVICE}


def sp_playlist(body):
    uris, missing = [], []
    for q in body.get("tracks", [])[:100]:
        items = sp("GET", "/search", params={"q": q, "type": "track", "limit": 1})["tracks"]["items"]
        (uris.append(items[0]["uri"]) if items else missing.append(q))
    pl = sp("POST", "/me/playlists", {"name": body.get("name", "Merlin Mix"),
                                     "description": body.get("description", "Made by Merlin"), "public": False})
    if uris:
        sp("POST", f"/playlists/{pl['id']}/tracks", {"uris": uris})
    res = {"ok": True, "playlist": pl["uri"], "added": len(uris), "not_found": missing}
    if body.get("play"):
        res["play"] = sp_play(pl["uri"])
    return res


# ---------------- HTTP ----------------
class H(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        b = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def _auth(self):
        if not TOKEN or self.headers.get("Authorization") != f"Bearer {TOKEN}":
            self._send(401, {"ok": False, "error": "unauthorized"})
            return False
        return True

    def do_GET(self):
        if not self._auth():
            return
        if self.path.startswith("/status"):
            self._send(200, {"ok": True, "running": running(), "source": sh("pactl", "get-default-source"),
                             "record": record_status()})
        else:
            self._send(404, {"ok": False})

    def do_POST(self):
        if not self._auth():
            return
        u = urllib.parse.urlparse(self.path)
        q = dict(urllib.parse.parse_qsl(u.query))
        n = int(self.headers.get("Content-Length") or 0)
        body = json.loads(self.rfile.read(n) or b"{}") if n else {}
        try:
            parts = u.path.strip("/").split("/")
            if parts[0] == "launch" and len(parts) == 2:
                r = launch(parts[1])
            elif parts[0] == "visualizer":
                r = visualizer(q.get("mode", body.get("mode", "auto")))
            elif parts[0] == "stop":
                r = launch("launcher")
            elif u.path == "/record/start":
                r = record_start({**q, **body})
            elif u.path == "/record/stop":
                r = record_stop()
            elif u.path == "/record/toggle":
                r = record_stop() if record_status()["recording"] else record_start({**q, **body})
            elif u.path == "/spotify/playlist":
                r = sp_playlist(body)
            elif u.path == "/spotify/play":
                r = sp_play(body["uri"])
            elif u.path == "/moonlight/stream":
                host = body.get("host") or q.get("host") or "Starship"
                app = body.get("app") or q.get("app") or "Steam Big Picture"
                r = moonlight_stream(host, app)
            else:
                return self._send(404, {"ok": False})
            self._send(200 if r.get("ok") else 400, r)
        except Exception as e:  # surface errors to HA logs
            self._send(500, {"ok": False, "error": str(e)})

    def log_message(self, *a):
        pass


def spotify_auth():
    """Run once (from a browser-capable session) to obtain SPOTIFY_REFRESH_TOKEN."""
    cid, sec = cfg("SPOTIFY_CLIENT_ID"), cfg("SPOTIFY_CLIENT_SECRET")
    redirect = "http://127.0.0.1:8888/callback"
    scope = "playlist-modify-private playlist-modify-public user-read-playback-state user-modify-playback-state"
    print("Open this URL, approve, then paste the FULL redirected URL here:\n")
    print("https://accounts.spotify.com/authorize?" + urllib.parse.urlencode(
        {"client_id": cid, "response_type": "code", "redirect_uri": redirect, "scope": scope}))
    code = urllib.parse.parse_qs(urllib.parse.urlparse(input("\nURL: ").strip()).query)["code"][0]
    auth = base64.b64encode(f"{cid}:{sec}".encode()).decode()
    data = urllib.parse.urlencode({"grant_type": "authorization_code", "code": code, "redirect_uri": redirect}).encode()
    r = json.load(urllib.request.urlopen(urllib.request.Request(
        "https://accounts.spotify.com/api/token", data, {"Authorization": f"Basic {auth}"})))
    print(f"\nAdd to {CFG_DIR}/agent.env:\nSPOTIFY_REFRESH_TOKEN={r['refresh_token']}")


if __name__ == "__main__":
    if sys.argv[1:] == ["spotify-auth"]:
        spotify_auth()
    else:
        audio_setup()
        import threading
        threading.Thread(target=projectm_watchdog, daemon=True).start()
        ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()
