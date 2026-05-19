---
description: Regenerate a single logo variant via Higgsfield MCP
argument-hint: <variant> (v1|v2|v3|v4)
---

Regenerate exactly one logo variant for the active brand.

Variant requested: `$ARGUMENTS`

Steps:
1. Confirm `$ARGUMENTS` is one of `v1`, `v2`, `v3`, `v4`. If empty, ask.
2. Locate active brand. Read `brand.json`.
3. Activate `saas-visual-generator` skill, but only for the named variant.
4. Build the prompt from `skills/saas-visual-generator/logo-prompts.md` using the variant-specific clause for `v<n>`.
5. Call `mcp__higgsfield__generate_image` for color (`model: "gpt_image_2"`, `aspect_ratio: "1:1"`, `resolution: "2k"`, `quality: "high"`), then derive mono + favicon crops (favicon uses `resolution: "1k"`, `quality: "medium"`).
6. Save to `brands/<slug>/assets/logo/<variant>/{color.png, mono.png, favicon.png}`, overwriting any existing files.
7. Confirm in chat with the new path and offer either `/approve-brand` or further iteration.

Do NOT regenerate other variants, the moodboard, or `brand-guidelines.md` unless the user asks.

If the user wants the variant to differ in a specific way (e.g. "make it more geometric"), incorporate that into the prompt for this single call.
