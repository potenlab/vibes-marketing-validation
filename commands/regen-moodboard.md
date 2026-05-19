---
description: Regenerate a single moodboard tile via Higgsfield MCP
argument-hint: <slot> (01..09)
---

Regenerate exactly one moodboard tile for the active brand.

Slot requested: `$ARGUMENTS`

Steps:
1. Confirm `$ARGUMENTS` is a 2-digit slot id between `01` and `09`. If empty, ask.
2. Locate active brand. Read `brand.json`.
3. Activate `saas-visual-generator` skill, but only for the named tile.
4. Look up the tile recipe in `skills/saas-visual-generator/moodboard-prompts.md` — the 9 slots are:
   - `01` logo-primary · `02` logo-dark · `03` app-icon · `04` color-palette · `05` typography · `06` avatar-favicon · `07` ui-system · `08` direction · `09` stationery
5. Build the prompt using the shared preamble + tile-specific clause + aspect ratio from that file.
6. Call `mcp__higgsfield__generate_image` with `model: "gpt_image_2"`, `resolution: "2k"`, `quality: "high"`, and save to `brands/<slug>/assets/moodboard/<slot>-<name>.png`, overwriting any existing tile in that slot.
7. Confirm in chat.

Do NOT regenerate other tiles, the logo, or `brand-guidelines.md` unless the user asks.

If the user wants the tile to differ in a specific way (e.g. "more saturated", "less crowded"), incorporate it into the prompt for this single call.
