#!/bin/zsh
# Render DiskDeck App Store posters (3 languages × 1 platform).
# Poster sources live in ../src; outputs are written next to this script.
#   mac-<lang>/  2880 × 1800  (Mac, rendered at 3× from a 960 × 600 canvas)
# <lang> is one of hans hant en.
set -euo pipefail

cd "$(dirname "$0")"

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
# Isolated profile so renders don't collide with a running Chrome instance.
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT

render() {
  local name="$1" lang="$2"
  mkdir -p "mac-$lang"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir="$PROFILE" --no-first-run --no-default-browser-check \
    --force-device-scale-factor=3 --window-size=960,600 \
    --virtual-time-budget=4000 \
    --screenshot="mac-$lang/${name}.png" \
    "file://$PWD/../src/$lang/mac/${name}.html" 2>/dev/null
  echo "rendered mac-$lang/${name}.png"
}

posters=(01-overview 02-live-io 03-speed-test 04-volumes)
langs=(hans hant en)

for lang in $langs; do
  for name in $posters; do
    render "$name" "$lang"
  done
done
