#!/bin/bash
# first-screen — ten lines of screen, served by the server and drawn by AppPlayer.
set -euo pipefail
cd "$(dirname "$0")"
echo "   [1/3] the screen is short enough to be the claim"
LINES=$(grep -c '' ui/screen.json)
[ "$LINES" -le 10 ] || { echo "   ui/screen.json is $LINES lines, the title says ten"; exit 1; }
echo "   ui/screen.json — $LINES lines, $(wc -c < ui/screen.json | tr -d ' ') bytes"
if grep -RIlP '[\x{AC00}-\x{D7A3}]' ui screen_server/bin >/dev/null 2>&1; then echo "   Korean text found"; exit 1; fi
echo "   [2/3] screen_server (dart analyze)"
( cd screen_server && dart pub get >/dev/null && dart analyze | tail -1 )
echo "   [3/3] open in AppPlayer, press the buttons, reconnect"
rm -f captures/*.png
python3 verify.py
COUNT=$(ls captures/*.png | wc -l | tr -d ' ')
[ "$COUNT" -eq 4 ] || { echo "   expected 4 captures, got $COUNT"; exit 1; }
