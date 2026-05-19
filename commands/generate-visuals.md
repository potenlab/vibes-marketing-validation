---
description: Generate (or regenerate) logo variants + moodboard + brand-guidelines via Higgsfield MCP
---

Run the **visual generation pipeline** for the active brand.

Steps:
1. Locate the active brand (single folder under `brands/`, or ask which slug if multiple).
2. Verify `brand.json` + `saas-context.json` exist. If not, route to `/new-brand` instead.
3. Activate the `saas-visual-generator` skill and delegate the heavy run to the `visual-generator` subagent.
4. Generate 4 logo variants (color + mono + favicon crops) and the 9-tile brand identity board (logo lockups, app icon, palette, typography, avatar grid, UI system, direction, stationery) using `gpt_image_2`. Extract palette + type pairings.
5. Write `brands/<slug>/brand-guidelines.md`.
6. Reply with the asset paths and prompt the user to `/approve-brand` or request targeted changes via `/regen-logo <variant>` / `/regen-moodboard <slot>`.

Hard rules:
- Higgsfield MCP only. If it's not authenticated, stop and tell the user to run `/mcp` → authenticate `higgsfield`.
- Check `mcp__higgsfield__balance` before the batch.
- Never overwrite an existing `brand-guidelines.md` without confirming — unless the user said "redo all" or used `/regen-*`.
