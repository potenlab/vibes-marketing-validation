---
description: Regenerate a single logo variant via Higgsfield MCP
argument-hint: <variant> (v1|v2|v3)
---

Regenerate exactly one logo variant for the active brand.

Variant requested: `$ARGUMENTS`

Steps:
1. Confirm `$ARGUMENTS` is one of `v1`, `v2`, `v3`. If empty, ask.
2. Locate active brand. Read `brand.json` and `approval.json` (for `primaryLogo`).
3. Activate `saas-visual-generator` skill, but only for the named variant.
4. Build the prompt from `skills/saas-visual-generator/logo-prompts.md` using the variant-specific clause for `v<n>`.
5. Call `mcp__higgsfield__generate_image` with `model: "gpt_image_2"`, `aspect_ratio: "1:1"`, `resolution: "2k"`, `quality: "high"`, and save `color.png` to `brands/<slug>/assets/logo/<variant>/`, overwriting the previous draft.
6. **If `<variant>` is the picked `primaryLogo`**: also regenerate `mono.png` (`resolution: "2k"`, `quality: "high"`) and `favicon.png` (`resolution: "1k"`, `quality: "medium"`) for that variant, AND re-upload the new color via `media_upload` + `media_confirm`, AND regenerate identity tiles 01, 02, 03, 06, 09 with the new media UUID. Tiles 04, 05, 07, 08 stay untouched (they don't reference the logo).
7. **If `<variant>` is NOT the picked primary**: regenerate only `color.png` — no crops, no tiles touched. This is a draft refresh.
8. Confirm in chat with the new paths and offer `/approve-brand` or further iteration.

If the user wants the variant to differ in a specific way (e.g. "make it more geometric"), incorporate that into the prompt for this single call.
