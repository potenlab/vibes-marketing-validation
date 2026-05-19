#!/usr/bin/env bash
# Convert an HTML file to PDF via Chrome / Chromium headless.
# Used by saas-visual-generator phase 2g to render brand-guidelines.pdf.
#
# Usage:
#   tools/html-to-pdf.sh <input.html> <output.pdf>
#
# Chrome / Chromium detection order:
#   1. $CHROME or $CHROMIUM env var (explicit override)
#   2. macOS: /Applications/Google Chrome.app/Contents/MacOS/Google Chrome
#   3. macOS: /Applications/Chromium.app/Contents/MacOS/Chromium
#   4. Linux: google-chrome / chromium / chromium-browser
#   5. WSL/Windows: chrome.exe via PATH
#
# Exit codes:
#   0  success
#   1  bad arguments
#   2  no Chrome/Chromium found (with install hint)
#   3  Chrome ran but the PDF wasn't produced

set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "usage: $0 <input.html> <output.pdf>" >&2
  exit 1
fi

INPUT="$1"
OUTPUT="$2"

if [[ ! -f "$INPUT" ]]; then
  echo "html-to-pdf: input not found: $INPUT" >&2
  exit 1
fi

# Resolve to absolute paths (Chrome needs them, especially the file:// URL).
ABS_INPUT="$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")"
mkdir -p "$(dirname "$OUTPUT")"
ABS_OUTPUT="$(cd "$(dirname "$OUTPUT")" && pwd)/$(basename "$OUTPUT")"

find_chrome() {
  if [[ -n "${CHROME:-}" && -x "$CHROME" ]]; then echo "$CHROME"; return; fi
  if [[ -n "${CHROMIUM:-}" && -x "$CHROMIUM" ]]; then echo "$CHROMIUM"; return; fi

  local candidates=(
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary"
    "/Applications/Chromium.app/Contents/MacOS/Chromium"
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
  )
  for c in "${candidates[@]}"; do
    if [[ -x "$c" ]]; then echo "$c"; return; fi
  done

  for bin in google-chrome chromium chromium-browser microsoft-edge chrome.exe; do
    if command -v "$bin" >/dev/null 2>&1; then
      command -v "$bin"
      return
    fi
  done

  return 1
}

CHROME_BIN="$(find_chrome || true)"
if [[ -z "$CHROME_BIN" ]]; then
  cat <<MSG >&2
html-to-pdf: no Chrome / Chromium / Edge found.

Install one of:
  - Google Chrome     https://www.google.com/chrome/
  - Chromium          brew install --cask chromium   # macOS
                     apt install chromium             # Linux

Or set \$CHROME to an explicit binary path and re-run.
MSG
  exit 2
fi

echo "html-to-pdf: using $CHROME_BIN"
echo "html-to-pdf: rendering $ABS_INPUT -> $ABS_OUTPUT"

# Headless print-to-pdf. --no-pdf-header-footer suppresses the default
# URL/date chrome adds to every page.
"$CHROME_BIN" \
  --headless=new \
  --disable-gpu \
  --no-sandbox \
  --no-pdf-header-footer \
  --hide-scrollbars \
  --print-to-pdf="$ABS_OUTPUT" \
  --print-to-pdf-no-header \
  --virtual-time-budget=10000 \
  "file://$ABS_INPUT" \
  >/dev/null 2>&1 || true

if [[ ! -s "$ABS_OUTPUT" ]]; then
  echo "html-to-pdf: PDF was not produced (or is empty). Check the HTML, then retry." >&2
  exit 3
fi

SIZE=$(/usr/bin/stat -f%z "$ABS_OUTPUT" 2>/dev/null || /usr/bin/stat -c%s "$ABS_OUTPUT" 2>/dev/null || echo "?")
echo "html-to-pdf: ok ($SIZE bytes)"
