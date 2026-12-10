#!/usr/bin/env bash
set -euo pipefail
CHILL_DIR="$HOME/.var/app/net.sourceforge.projectM/config/projectM/chill_presets"
mkdir -p "$CHILL_DIR"
rm -f "$CHILL_DIR"/*.milk

# 1. Copy 12 curated calm, non-flashing MilkDrop classics from inside the Flatpak
flatpak run --command=sh net.sourceforge.projectM --filesystem="$CHILL_DIR" -c '
DEST="'"$CHILL_DIR"'"
for f in \
  "presets_milkdrop_200/Geiss - Sunsets.milk" \
  "presets_milkdrop_104/Geiss - Galaxy 2.milk" \
  "presets_milkdrop_200/Aderrasi - Airhandler (Last Breath - Calm).milk" \
  "presets_milkdrop_104/Rovastar - Forgotten Moon.milk" \
  "presets_milkdrop_200/Rovastar - Halcyon Dreams 3.milk" \
  "presets_milkdrop_104/Rovastar - Dreamcatcher.milk" \
  "presets_milkdrop/Rovastar - Multiverse Starfield 1.milk" \
  "presets_milkdrop_104/Mstress & Darius - Pursuing The Sunset.milk" \
  "presets_yin/yin - 030 - Dance with the ocean.milk" \
  "presets_yin/yin - 080 - Dream Universe.milk" \
  "presets_milkdrop_200/yin - 300 - Daydreamer.milk" \
  "presets_mischa_collection/martin - starfield sectors.milk"
do
  [ -f "/app/share/projectM/presets/$f" ] && cp "/app/share/projectM/presets/$f" "$DEST/"
done
'

# 2. Add 4 bespoke OLED late-night vinyl presets (warm, smooth, tempo-reactive, zero flashing)
cat > "$CHILL_DIR/01 - Vinyl Lounge - Amber Horizon.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.975000
fVideoEchoZoom=1.002000
fVideoEchoAlpha=0.180000
nVideoEchoOrientation=0
nWaveMode=0
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=1
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.850000
fWaveScale=1.600000
fWaveSmoothing=0.820000
fWaveParam=0.000000
fModWaveAlphaStart=0.350000
fModWaveAlphaEnd=1.200000
fWarpAnimSpeed=0.350000
fWarpScale=0.500000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.004000
rot=0.000000
cx=0.500000
cy=0.500000
dx=0.000000
dy=-0.001500
warp=0.040000
sx=1.000000
sy=1.000000
wave_r=0.950000
wave_g=0.520000
wave_b=0.180000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.002 + 0.012*min(bass_att, 2.0);
per_frame_2=wave_r = 0.85 + 0.12*sin(time*0.25);
per_frame_3=wave_g = 0.42 + 0.15*sin(time*0.18 + 1.0) + 0.08*min(mid_att, 1.5);
per_frame_4=wave_b = 0.16 + 0.12*sin(time*0.13 + 2.5);
per_frame_5=rot = 0.002*sin(time*0.2);
per_frame_6=wave_y = 0.50 + 0.02*sin(time*0.4);
EOF

cat > "$CHILL_DIR/02 - Vinyl Lounge - Midnight Grooves.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.980000
fVideoEchoZoom=1.000000
fVideoEchoAlpha=0.120000
nVideoEchoOrientation=0
nWaveMode=7
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=1
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=1
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.800000
fWaveScale=1.350000
fWaveSmoothing=0.850000
fWaveParam=0.150000
fModWaveAlphaStart=0.300000
fModWaveAlphaEnd=1.150000
fWarpAnimSpeed=0.250000
fWarpScale=0.350000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.003000
rot=0.006000
cx=0.500000
cy=0.500000
dx=0.000000
dy=0.000000
warp=0.020000
sx=1.000000
sy=1.000000
wave_r=0.450000
wave_g=0.350000
wave_b=0.850000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=rot = 0.005 + 0.004*min(mid_att, 2.0);
per_frame_2=zoom = 1.001 + 0.015*min(bass_att, 2.0);
per_frame_3=wave_r = 0.45 + 0.25*sin(time*0.15);
per_frame_4=wave_g = 0.30 + 0.18*sin(time*0.19 + 1.5);
per_frame_5=wave_b = 0.72 + 0.18*sin(time*0.11 + 3.0);
EOF

cat > "$CHILL_DIR/03 - Vinyl Lounge - Warm Aurora Drift.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.982000
fVideoEchoZoom=1.005000
fVideoEchoAlpha=0.150000
nVideoEchoOrientation=0
nWaveMode=6
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=1
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.780000
fWaveScale=1.700000
fWaveSmoothing=0.880000
fWaveParam=0.000000
fModWaveAlphaStart=0.300000
fModWaveAlphaEnd=1.100000
fWarpAnimSpeed=0.300000
fWarpScale=0.600000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.001000
rot=0.000000
cx=0.500000
cy=0.500000
dx=0.001000
dy=-0.002000
warp=0.050000
sx=1.000000
sy=1.000000
wave_r=0.200000
wave_g=0.680000
wave_b=0.720000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=dx = 0.002*sin(time*0.22);
per_frame_2=dy = -0.002 - 0.003*min(bass_att, 1.8);
per_frame_3=zoom = 1.000 + 0.008*min(bass_att, 2.0);
per_frame_4=wave_r = 0.22 + 0.20*sin(time*0.14);
per_frame_5=wave_g = 0.58 + 0.18*sin(time*0.17 + 1.2);
per_frame_6=wave_b = 0.68 + 0.18*sin(time*0.12 + 2.4);
EOF

cat > "$CHILL_DIR/04 - Vinyl Lounge - Candlelight Silk.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.978000
fVideoEchoZoom=1.003000
fVideoEchoAlpha=0.140000
nVideoEchoOrientation=0
nWaveMode=2
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=1
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.820000
fWaveScale=1.500000
fWaveSmoothing=0.860000
fWaveParam=0.200000
fModWaveAlphaStart=0.350000
fModWaveAlphaEnd=1.200000
fWarpAnimSpeed=0.250000
fWarpScale=0.450000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.002000
rot=-0.002000
cx=0.500000
cy=0.500000
dx=0.000000
dy=0.000000
warp=0.030000
sx=1.000000
sy=1.000000
wave_r=0.920000
wave_g=0.380000
wave_b=0.240000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.001 + 0.014*min(bass_att, 2.0);
per_frame_2=rot = -0.002 + 0.003*sin(time*0.16);
per_frame_3=wave_r = 0.88 + 0.10*sin(time*0.2);
per_frame_4=wave_g = 0.36 + 0.14*min(mid_att, 1.5);
per_frame_5=wave_b = 0.22 + 0.10*sin(time*0.15 + 2.0);
EOF

# 3. Point projectM config.inp to the chill folder with slow transitions & no harsh cuts
CFG="$HOME/.var/app/net.sourceforge.projectM/config/projectM/config.inp"
sed -i -E \
  "s|^Preset Path.*|Preset Path = $CHILL_DIR|;
   s|^Smooth Transition Duration.*|Smooth Transition Duration = 10|;
   s|^Preset Duration.*|Preset Duration = 50|;
   s|^Hard Cut Sensitivity.*|Hard Cut Sensitivity = 100|" "$CFG"

# Verify Flatpak can read the chill folder
flatpak override --user --filesystem="$CHILL_DIR:ro" net.sourceforge.projectM
ls -1 "$CHILL_DIR" | wc -l
grep -E "Preset Path|Smooth Transition|Preset Duration|Hard Cut" "$CFG"
