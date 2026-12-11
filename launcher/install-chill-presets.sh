#!/usr/bin/env bash
# Curated late-night vinyl preset pack:
# - Clones projectM Cream of the Crop (9,795 presets) + MilkDrop Texture Pack (97 textures)
# - Installs ORB Lava/Magma/Liquid Fire, Zylot Paint Spill, Flexi/Martin/Geiss smooth fluid/dark presets
# - Plus 6 custom pure-black OLED Vinyl Lounge presets
set -euo pipefail
BASE="$HOME/.var/app/net.sourceforge.projectM/config/projectM"
PACKS="$BASE/packs"
CHILL_DIR="$BASE/chill_presets"
mkdir -p "$PACKS" "$CHILL_DIR"

# 1. Ensure Cream of the Crop + MilkDrop Texture Pack are cloned
if [ ! -d "$PACKS/cream-of-the-crop" ]; then
  git clone --depth 1 https://github.com/projectM-visualizer/presets-cream-of-the-crop.git "$PACKS/cream-of-the-crop"
fi
if [ ! -d "$PACKS/textures" ]; then
  git clone --depth 1 https://github.com/projectM-visualizer/presets-milkdrop-texture-pack.git "$PACKS/textures"
fi

# Link MilkDrop textures where libprojectM looks for them
ln -sfn "$PACKS/textures/textures" "$BASE/textures"
ln -sfn "$PACKS/textures/textures" "$CHILL_DIR/textures"

# Clear old .milk files (keep textures symlink)
find "$CHILL_DIR" -maxdepth 1 -name "*.milk" -delete

# 2. Copy ORB Lava Lamp / Magma Pool / Liquid Fire & friends from built-in projectM presets
flatpak run --filesystem="$CHILL_DIR" --command=sh net.sourceforge.projectM -c '
DEST="'"$CHILL_DIR"'"
for f in \
  "presets_tryptonaut/ORB - Lava Lamp.milk" \
  "presets_tryptonaut/ORB - Magma Pool.milk" \
  "presets_milkdrop_200/ORB - Liquid Fire.milk" \
  "presets_tryptonaut/ORB - Acid Cycle [flexi composite].milk" \
  "presets_tryptonaut/ORB - Blue Emotion.milk" \
  "presets_tryptonaut/ORB - Saturns Rings.milk" \
  "presets_tryptonaut/ORB - Quicksand.milk"
do
  [ -f "/app/share/projectM/presets/$f" ] && cp "/app/share/projectM/presets/$f" "$DEST/"
done
'

# 3. Copy curated Cream of the Crop picks (Lava/Fluid, Zylot Paint Spill, Flexi, Martin, Geiss)
COTC="$PACKS/cream-of-the-crop"
for rel in \
  "Waveform/Spectrum/ORB - Ocean Glow.milk" \
  "Reaction/Liquid Ripples/Halfbreak - Plasmic Lava.milk" \
  "Dancer/Blobby/LuxXx - LavaBlobz.milk" \
  "Hypnotic/Illusion Radiate/Zylot - Paint Spill (Music Reactive Paint Mix) nz+ throtthel.milk" \
  "Drawing/Liquid/Flexi - truly soft piece of software - topology - cohere.milk" \
  "Particles/Points Trails/Flexi - space voyage [organic aftermath 1].milk" \
  "Particles/Points Trails/Flexi - space voyage [organic aftermath 2].milk" \
  "Fractal/Nested Spiral/Flexi - ianus portal.milk" \
  "Fractal/Nested Spiral/Flexi - psychenapping.milk" \
  "Drawing/Liquid/Flexi, fishbrain, Geiss + Martin - tokamak witchery.milk" \
  "Drawing/Liquid/fishbrain and flexi - lovecraft [mr understatement] [organic aftermath].milk" \
  "Reaction/Viscera/martin - deep blue.milk" \
  "Sparkle/Glimmer/martin - dark galaxy.milk" \
  "Reaction/Liquid Simmering/martin - gentle happiness.milk" \
  "Reaction/Liquid Ripples/martin - water test 2.milk" \
  "Reaction/Liquid Blobby/martin - silversmith.milk" \
  "Sparkle/Glimmer Tunnel/martin - starfield sectors.milk" \
  "Hypnotic/Polar Static/martin - massif central [we are the dreamer of the dreams].milk" \
  "Waveform/Wire Tangle/Geiss - Galaxy 1.milk" \
  "Waveform/Wire Tangle/Geiss - Liquid Beats (Jelly).milk" \
  "Waveform/Wire Flat Double/Geiss - Cosmic Dust 2 - Tiny Reaction Diffusion Mix.milk" \
  "Fractal/Lattice/Geiss - Swirlie 5.milk"
do
  [ -f "$COTC/$rel" ] && cp "$COTC/$rel" "$CHILL_DIR/"
done

# 4. Add 6 custom pure-black OLED Vinyl Lounge presets (warm, smooth, tempo-reactive)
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

CFG="$BASE/config.inp"
sed -i -E \
  "s|^Preset Path.*|Preset Path = $CHILL_DIR|;
   s|^Smooth Transition Duration.*|Smooth Transition Duration = 10|;
   s|^Preset Duration.*|Preset Duration = 45|;
   s|^Hard Cut Sensitivity.*|Hard Cut Sensitivity = 100|" "$CFG"

# projectM-pulseaudio asks for a ~2 s capture buffer by default, which makes visuals lag the beat. Force ~25 ms.
flatpak override --user --env=PULSE_LATENCY_MSEC=25 net.sourceforge.projectM
echo "Installed $(find "$CHILL_DIR" -maxdepth 1 -name '*.milk' | wc -l) presets + $(ls "$BASE/textures" | wc -l) MilkDrop textures."
