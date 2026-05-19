---
description: Generate (or regenerate) logo variants + moodboard + brand-guidelines via Higgsfield MCP
---

Run the **visual generation pipeline** for the active brand.

Steps:
1. Locate the active brand (single folder under `brands/`, or ask which slug if multiple).
2. Verify `brand.json` + `saas-context.json` exist. If not, route to `/new-brand` instead.
3. Activate the `saas-visual-generator` skill and delegate the heavy run to the `visual-generator` subagent.
4. Run the token-efficient step-2 flow:
   - **Phase 1**: generate 3 color logo drafts (`v1`, `v2`, `v3`) only.
   - **Phase 2**: `AskUserQuestion` for the user to pick the primary. Write `approval.json.primaryLogo`.
   - **Phase 3**: generate mono + favicon for the picked variant only.
   - **Phase 4**: `media_upload` the picked logo, then generate the 9-tile brand identity board (tiles 01/02/03/06/09 pass the logo as `medias` image input).
   - **Phase 5**: extract palette + type pairings; write `brand-guidelines.md` (editable source) and `brand-guidelines.html`; render `brand-guidelines.pdf` via `${CLAUDE_PLUGIN_ROOT}/tools/html-to-pdf.sh`. **The PDF is the shipping deliverable.**
   - 14 image calls total, all `gpt_image_2`. The PDF render adds 0 image calls (Chrome headless).
5. Write `brands/<slug>/brand-guidelines.md`.
6. Reply with the asset paths and prompt the user to `/approve-brand` or request targeted changes via `/regen-logo <variant>` / `/regen-moodboard <slot>`.

Hard rules:
- Higgsfield MCP only. If it's not authenticated, stop and tell the user to run `/mcp` → authenticate `higgsfield`.
- Check `mcp__higgsfield__balance` before the batch.
- Never overwrite an existing `brand-guidelines.md` without confirming — unless the user said "redo all" or used `/regen-*`.
