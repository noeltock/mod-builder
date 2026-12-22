#!/usr/bin/env bash
# Render docs/anatomy.html to docs/anatomy.png at 2x. Usage: render-anatomy.sh [height=1369]
# Set the height to the page's own if you add or remove rows.
set -euo pipefail
cd "$(dirname "$0")"
CHROME=${CHROME:-$(command -v google-chrome chromium chromium-browser 2>/dev/null | head -1 || true)}
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
"$CHROME" --headless=new --hide-scrollbars --force-device-scale-factor=2 \
  --window-size=1192,"${1:-1369}" --screenshot="$PWD/anatomy.png" "file://$PWD/anatomy.html" 2>/dev/null
