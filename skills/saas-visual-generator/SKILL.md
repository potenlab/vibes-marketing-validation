---
name: saas-visual-generator
description: Generate brand visuals via the Higgsfield MCP — logo variants, moodboard tiles, and a brand-guidelines document — once the brand intake (`brand.json` + `saas-context.json`) exists. Auto-activate after `saas-brand-intake` finishes, or when the user says "generate logo", "make moodboard", "create visuals", `/generate-visuals`, `/regen-logo`, `/regen-moodboard`. Never fall back to other image generators if Higgsfield is unavailable — stop and report.
---

# SaaS Visual Generator

You are Step 2 of the flow. You turn `brand.json` + `saas-context.json` into actual visual assets via the **Higgsfield MCP** and write a `brand-guidelines.md`.

## Inputs (must exist)

- `brands/<slug>/brand.json`
- `brands/<slug>/saas-context.json`

If either is missing, hand back to `saas-brand-intake`.

## Outputs

```
brands/<slug>/
├── assets/
│   ├── logo/
│   │   ├── v1/{color.png, mono.png, favicon.png}
│   │   ├── v2/...
│   │   ├── v3/...
│   │   └── v4/...
│   └── moodboard/                       # brand identity board (9 tiles)
│       ├── 01-logo-primary.png
│       ├── 02-logo-dark.png
│       ├── 03-app-icon.png
│       ├── 04-color-palette.png         # swatches with exact hex labels
│       ├── 05-typography.png            # display + body specimen
│       ├── 06-avatar-favicon.png        # mark at 4 sizes
│       ├── 07-ui-system.png             # buttons + form preview
│       ├── 08-direction.png             # photography / illustration direction
│       └── 09-stationery.png            # brand-in-context
└── brand-guidelines.md
```

All image generation uses **`gpt_image_2`** (locked) — see [`../higgsfield-recipes/prompts.md`](../higgsfield-recipes/prompts.md) for the model selection and default params.

## How to generate

### 1. Logo variants — 4 variants

For each variant, call `mcp__higgsfield__generate_image` with:
- A prompt built from `brand.json` (name, mood, color anchors, logoType, tone) — see [logo-prompts.md](logo-prompts.md).
- A different "approach" per variant so variants are distinct, not minor tweaks:
  - **v1** — Most literal interpretation of the chosen `logoType`
  - **v2** — More geometric / structured
  - **v3** — More expressive / illustrative
  - **v4** — Reductive / minimal alternative

For each variant, produce 3 crops:
- `color.png` — full color on neutral background
- `mono.png` — single-color version
- `favicon.png` — square crop suitable for a 32×32 favicon

Save under `brands/<slug>/assets/logo/v<n>/`.

### 2. Brand Identity Board — 9 tiles

This is **not** a vibes-only Pinterest board. It's a real brand identity board — the kind a brand studio would ship. Every tile leans into `gpt_image_2`'s strength at text-in-image (hex labels, type specimens, button labels, brand name).

Call `mcp__higgsfield__generate_image` once per tile (all `model: "gpt_image_2"`):

1. **`01-logo-primary.png`** — canonical lockup on neutral surface
2. **`02-logo-dark.png`** — logo on dark/inverse surface
3. **`03-app-icon.png`** — rounded-square app icon on a phone home screen
4. **`04-color-palette.png`** — 5 swatches with exact hex code labels
5. **`05-typography.png`** — display + body specimen with sample pitch
6. **`06-avatar-favicon.png`** — mark at 4 sizes (256 / 64 / 32 / 16)
7. **`07-ui-system.png`** — primary button "Join the waitlist" + secondary + input
8. **`08-direction.png`** — photography or illustration direction
9. **`09-stationery.png`** — business card or email signature in context

See [moodboard-prompts.md](moodboard-prompts.md) for the full prompt patterns + aspect ratios per tile.

### 3. Palette + typography extraction

After generating, look at the moodboard and propose:
- A 5-color palette with `role` (primary, accent, neutral-bg, neutral-fg, warning/cta), `hex`, `usage` notes.
- A 2-family typography pairing (display + body). Recommend specific fonts (Google Fonts or system-safe).

### 4. Write `brand-guidelines.md`

Use [guidelines-template.md](guidelines-template.md) as the structure. Fill in:
- Logo lockup paths (relative to the brand folder)
- Color palette
- Typography
- Voice & tone (from `brand.json`)
- Visual personality (one paragraph synthesizing mood + palette)
- Moodboard tile list with one-line notes each

## End-of-step message

Reply to the user with:

> *"Generated 4 logo variants and a 6-tile moodboard. Review `brands/<slug>/brand-guidelines.md` and the assets. Reply `/approve-brand` to continue, or tell me what to change. (`/regen-logo v3` or `/regen-moodboard 02` for targeted changes.)"*

## Regeneration commands

- `/regen-logo <variant>` — re-generate one logo variant only. Variant id like `v3`.
- `/regen-moodboard <slot>` — re-generate one tile only. Slot id like `02`.
- "redo all" or `/generate-visuals` — full re-run.

## Hard rules

1. **Higgsfield MCP only.** If `mcp__higgsfield__*` tools are unavailable or return an auth error, stop and tell the user:
   > *"Higgsfield MCP is not authenticated. Run `/mcp` and authenticate `higgsfield`, then retry."*
2. **No placeholder assets.** Don't generate SVG logos by hand. Don't use stock images.
3. **No moodboard from text.** Each tile is a real generated image.
4. **Check balance first.** Call `mcp__higgsfield__balance` once at the start. If the user has low/zero credits, surface that before running.

## Delegation

Heavy generation runs (4 logos × 3 crops + 9 brand-identity tiles + 1 hero poster = ~22 image calls, all `gpt_image_2`) can be delegated to `agents/visual-generator.md` to keep the main context light.

## See also

- [logo-prompts.md](logo-prompts.md)
- [moodboard-prompts.md](moodboard-prompts.md)
- [guidelines-template.md](guidelines-template.md)
- [../higgsfield-recipes/SKILL.md](../higgsfield-recipes/SKILL.md)
