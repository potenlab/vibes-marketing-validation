#!/usr/bin/env bash
# SessionStart hook for saas-marketing-validation
# Surfaces brand + approval state so the agent knows where the user left off.
set -euo pipefail

CWD="${CLAUDE_PROJECT_DIR:-$PWD}"
BRANDS_DIR="${CWD}/brands"

if [[ ! -d "$BRANDS_DIR" ]]; then
  cat <<MSG
[saas-marketing-validation] No brands directory yet. Tell the user you can start a fresh brand intake whenever they're ready (skill: saas-brand-intake, command: /new-brand).
MSG
  exit 0
fi

# List brand slugs
shopt -s nullglob
slugs=()
for d in "$BRANDS_DIR"/*/; do
  s=$(basename "$d")
  [[ "$s" == ".gitkeep" || "$s" == ".*" ]] && continue
  slugs+=("$s")
done

if [[ ${#slugs[@]} -eq 0 ]]; then
  cat <<MSG
[saas-marketing-validation] No brands yet under brands/. Offer to start brand intake (saas-brand-intake / /new-brand).
MSG
  exit 0
fi

echo "[saas-marketing-validation] Existing brands:"
for s in "${slugs[@]}"; do
  brand_json="$BRANDS_DIR/$s/brand.json"
  approval_json="$BRANDS_DIR/$s/approval.json"
  guidelines="$BRANDS_DIR/$s/brand-guidelines.md"
  site_dir="$CWD/sites/$s"

  approved="false"
  if [[ -f "$approval_json" ]]; then
    if grep -q '"approved"[[:space:]]*:[[:space:]]*true' "$approval_json" 2>/dev/null; then
      approved="true"
    fi
  fi

  step="1-intake"
  if [[ -f "$guidelines" ]]; then step="2-visuals-done"; fi
  if [[ "$approved" == "true" ]]; then step="3-approved"; fi
  if [[ -d "$site_dir" ]]; then step="4-landing-built"; fi

  echo "  - $s — step=$step approved=$approved"
done

echo "[saas-marketing-validation] Resume the flow from each brand's current step. Use /new-brand for a fresh idea."
