#!/usr/bin/env bash
# Regenerates every raster icon from assets/omchat/*.svg (needs rsvg-convert).
set -euo pipefail
cd "$(dirname "$0")/.."
RSVG=${RSVG:-rsvg-convert}
RES=android/app/src/main/res
icon=assets/omchat/icon.svg
glyph=assets/omchat/icon_foreground.svg
mono=assets/omchat/icon_monochrome.svg

render() { # svg size out
  $RSVG -w "$2" -h "$2" "$1" -o "$3"
}

for d in mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4; do
  name=${d%:*} scale=${d#*:}
  px() { awk -v s="$scale" -v n="$1" 'BEGIN { printf "%d", s * n + 0.5 }'; }
  render "$icon" "$(px 48)" "$RES/mipmap-$name/ic_launcher.png"
  render assets/omchat/icon_adaptive.svg "$(px 108)" "$RES/drawable-$name/ic_launcher_foreground.png"
  render "$mono" "$(px 108)" "$RES/drawable-$name/ic_launcher_monochrome.png"
  render assets/omchat/tile.svg "$(px 108)" "$RES/drawable-$name/ic_launcher_background.png"
  render "$glyph" "$(px 177)" "$RES/drawable-$name/splash.png"
done
for dir in drawable drawable-v21 drawable-night drawable-night-v21; do
  render assets/omchat/tile.svg 1 "$RES/$dir/background.png"
done
render "$icon" 500 assets/logo/mini/logo_mini.png
render "$icon" 256 assets/omchat/icon.png
render "$mono" 500 assets/logo/mini/logo_mono_mini.png
