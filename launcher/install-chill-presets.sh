#!/usr/bin/env bash
# Pure dark-OLED, warm late-night vinyl preset pack for projectM (zero bright flashes).
set -euo pipefail
CHILL_DIR="$HOME/.var/app/net.sourceforge.projectM/config/projectM/chill_presets"
mkdir -p "$CHILL_DIR"
rm -f "$CHILL_DIR"/*.milk

# 1. Amber Horizon — warm glowing amber/gold wave breathing directly with bass & mids
cat > "$CHILL_DIR/01 - Vinyl Lounge - Amber Horizon.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.960000
fVideoEchoZoom=1.004000
fVideoEchoAlpha=0.200000
nVideoEchoOrientation=0
nWaveMode=0
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.950000
fWaveScale=2.400000
fWaveSmoothing=0.720000
fWaveParam=0.000000
fWarpAnimSpeed=0.350000
fWarpScale=0.500000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.005000
rot=0.000000
cx=0.500000
cy=0.500000
dx=0.000000
dy=-0.002000
warp=0.040000
sx=1.000000
sy=1.000000
wave_r=0.950000
wave_g=0.480000
wave_b=0.140000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.002 + 0.025*min(bass_att, 2.0);
per_frame_2=wave_r = 0.88 + 0.10*sin(time*0.25);
per_frame_3=wave_g = 0.40 + 0.14*sin(time*0.18 + 1.0) + 0.12*min(mid_att, 1.5);
per_frame_4=wave_b = 0.12 + 0.10*sin(time*0.13 + 2.5);
per_frame_5=rot = 0.003*sin(time*0.2);
per_frame_6=wave_y = 0.50 + 0.03*sin(time*0.4);
EOF

# 2. Midnight Grooves — concentric warm indigo/violet vinyl rings pulsing with each beat
cat > "$CHILL_DIR/02 - Vinyl Lounge - Midnight Grooves.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.968000
fVideoEchoZoom=1.000000
fVideoEchoAlpha=0.140000
nVideoEchoOrientation=0
nWaveMode=7
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=1
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.920000
fWaveScale=2.000000
fWaveSmoothing=0.750000
fWaveParam=0.150000
fWarpAnimSpeed=0.250000
fWarpScale=0.350000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.004000
rot=0.006000
cx=0.500000
cy=0.500000
dx=0.000000
dy=0.000000
warp=0.020000
sx=1.000000
sy=1.000000
wave_r=0.480000
wave_g=0.300000
wave_b=0.880000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=rot = 0.004 + 0.008*min(mid_att, 2.0);
per_frame_2=zoom = 1.001 + 0.028*min(bass_att, 2.0);
per_frame_3=wave_r = 0.48 + 0.24*sin(time*0.15);
per_frame_4=wave_g = 0.26 + 0.16*sin(time*0.19 + 1.5);
per_frame_5=wave_b = 0.76 + 0.18*sin(time*0.11 + 3.0);
EOF

# 3. Warm Aurora Drift — silky teal & twilight blue ribbons swaying with the melody
cat > "$CHILL_DIR/03 - Vinyl Lounge - Warm Aurora Drift.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.970000
fVideoEchoZoom=1.005000
fVideoEchoAlpha=0.160000
nVideoEchoOrientation=0
nWaveMode=6
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.900000
fWaveScale=2.500000
fWaveSmoothing=0.780000
fWaveParam=0.000000
fWarpAnimSpeed=0.300000
fWarpScale=0.550000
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
wave_r=0.160000
wave_g=0.650000
wave_b=0.740000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=dx = 0.002*sin(time*0.22);
per_frame_2=dy = -0.002 - 0.006*min(bass_att, 1.8);
per_frame_3=zoom = 1.000 + 0.018*min(bass_att, 2.0);
per_frame_4=wave_r = 0.18 + 0.18*sin(time*0.14);
per_frame_5=wave_g = 0.56 + 0.18*sin(time*0.17 + 1.2);
per_frame_6=wave_b = 0.70 + 0.18*sin(time*0.12 + 2.4);
EOF

# 4. Candlelight Silk — warm fireplace ember & rose silk wave over pure OLED black
cat > "$CHILL_DIR/04 - Vinyl Lounge - Candlelight Silk.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.965000
fVideoEchoZoom=1.003000
fVideoEchoAlpha=0.150000
nVideoEchoOrientation=0
nWaveMode=2
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.920000
fWaveScale=2.200000
fWaveSmoothing=0.760000
fWaveParam=0.200000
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
wave_r=0.940000
wave_g=0.340000
wave_b=0.180000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.001 + 0.026*min(bass_att, 2.0);
per_frame_2=rot = -0.002 + 0.005*sin(time*0.16);
per_frame_3=wave_r = 0.90 + 0.08*sin(time*0.2);
per_frame_4=wave_g = 0.32 + 0.18*min(mid_att, 1.5);
per_frame_5=wave_b = 0.16 + 0.10*sin(time*0.15 + 2.0);
EOF

# 5. Deep Ocean Pulse — slow midnight-blue & seafoam wave blooming outward on bass
cat > "$CHILL_DIR/05 - Vinyl Lounge - Deep Ocean Pulse.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.972000
fVideoEchoZoom=1.006000
fVideoEchoAlpha=0.180000
nVideoEchoOrientation=0
nWaveMode=3
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=0
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.900000
fWaveScale=2.300000
fWaveSmoothing=0.800000
fWaveParam=0.100000
fWarpAnimSpeed=0.220000
fWarpScale=0.400000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.003000
rot=0.002000
cx=0.500000
cy=0.500000
dx=0.000000
dy=0.000000
warp=0.035000
sx=1.000000
sy=1.000000
wave_r=0.140000
wave_g=0.450000
wave_b=0.850000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.002 + 0.024*min(bass_att, 2.0);
per_frame_2=rot = 0.002*cos(time*0.15);
per_frame_3=wave_r = 0.12 + 0.14*min(treb_att, 1.5);
per_frame_4=wave_g = 0.42 + 0.22*sin(time*0.14 + 0.8);
per_frame_5=wave_b = 0.78 + 0.16*sin(time*0.10 + 2.0);
EOF

# 6. Velvet Rose Orbit — warm burgundy/gold orbital waves with gentle beat expansion
cat > "$CHILL_DIR/06 - Vinyl Lounge - Velvet Rose Orbit.milk" <<'EOF'
[preset00]
fRating=5.000000
fGammaAdj=1.000000
fDecay=0.966000
fVideoEchoZoom=1.002000
fVideoEchoAlpha=0.150000
nVideoEchoOrientation=0
nWaveMode=1
bAdditiveWaves=1
bWaveDots=0
bWaveThick=1
bModWaveAlphaByVolume=0
bMaximizeWaveColor=0
bTexWrap=0
bDarkenCenter=1
bRedBlueStereo=0
bBrighten=0
bDarken=1
bSolarize=0
bInvert=0
fWaveAlpha=0.920000
fWaveScale=2.100000
fWaveSmoothing=0.760000
fWaveParam=0.000000
fWarpAnimSpeed=0.280000
fWarpScale=0.420000
fZoomExponent=1.000000
fShader=0.000000
zoom=1.004000
rot=-0.004000
cx=0.500000
cy=0.500000
dx=0.000000
dy=0.000000
warp=0.025000
sx=1.000000
sy=1.000000
wave_r=0.820000
wave_g=0.240000
wave_b=0.480000
wave_x=0.500000
wave_y=0.500000
ob_size=0.000000
ib_size=0.000000
per_frame_1=zoom = 1.002 + 0.025*min(bass_att, 2.0);
per_frame_2=rot = -0.003 - 0.005*min(mid_att, 1.8);
per_frame_3=wave_r = 0.78 + 0.16*sin(time*0.18);
per_frame_4=wave_g = 0.24 + 0.14*sin(time*0.14 + 1.0);
per_frame_5=wave_b = 0.44 + 0.20*sin(time*0.12 + 2.2);
EOF

CFG="$HOME/.var/app/net.sourceforge.projectM/config/projectM/config.inp"
sed -i -E \
  "s|^Preset Path.*|Preset Path = $CHILL_DIR|;
   s|^Smooth Transition Duration.*|Smooth Transition Duration = 10|;
   s|^Preset Duration.*|Preset Duration = 45|;
   s|^Hard Cut Sensitivity.*|Hard Cut Sensitivity = 100|" "$CFG"

flatpak override --user --filesystem="$CHILL_DIR:ro" net.sourceforge.projectM
ls -1 "$CHILL_DIR"
