# Brand Identity Board — Prompts

The "moodboard" in this plugin is a **brand identity board** — the kind of deliverable a brand studio ships. It uses `gpt_image_2` for every tile, because that model is best-in-class at rendering legible text (hex codes, type specimens, brand names) inside images.

Saved to: `brands/<slug>/assets/moodboard/NN-<name>.png`

## Common preamble

Every tile starts with this block, so the whole board feels like one identity:

> Brand identity tile for SaaS brand **{{name}}** — *{{pitch}}*.
> Tone: *{{tone.adjectives | join(", ")}}*. NOT: *{{tone.antiAdjective}}*.
> Mood: *{{visual.mood | join(", ")}}*.
> Color palette: *{{visual.colors.anchors | join(", ") | default("the brand palette")}}* — preference *{{visual.colors.preference}}*.
> Style: editorial, modern brand-studio aesthetic. Studio-clean lighting, generous negative space. NO stock-photo cliché, NO AI-art clichés.
> Render any text **exactly as written in quotes** — no gibberish, no garbled letters.

Then append the tile-specific clause below.

## Tile recipes

> **All tiles**: `model: "gpt_image_2"`, `resolution: "2k"`, `quality: "high"`. Aspect ratio is listed per tile.

### 01 — Primary logo lockup (`aspect_ratio: "4:3"`)
File: `01-logo-primary.png`

> {{preamble}} Show the primary brand logo for "{{name}}" centered on a neutral light-gray surface (#F5F5F5). Render the wordmark "{{name}}" in crisp, clean typography matching the brand tone. Generous padding. Studio-clean. This is the canonical lockup.

### 02 — Logo on dark surface (`aspect_ratio: "4:3"`)
File: `02-logo-dark.png`

> {{preamble}} Show the brand logo for "{{name}}" on a dark surface (near-black, with subtle texture). Logo treated in light/inverse color, preserving legibility. Demonstrates how the mark holds up in dark UI contexts.

### 03 — App icon mockup (`aspect_ratio: "1:1"`)
File: `03-app-icon.png`

> {{preamble}} A rounded-square app icon for "{{name}}" displayed on a smartphone home screen alongside a few generic neighboring app icons (no real brand logos). The "{{name}}" icon should feel like a real product app icon — bold, recognizable at small size, brand-color forward. Show it at ~120px equivalent size in the composition.

### 04 — Color palette swatches with hex labels (`aspect_ratio: "1:1"`)
File: `04-color-palette.png`

> {{preamble}} A grid of 5 large color swatches arranged in a clean 2x3 or single-row layout, each labeled with its **exact hex code** in a small monospaced font beneath it. Render these labels precisely — for example "#0B1220", "#2DD4BF", "#F5F5F5". Use the brand's anchor colors {{visual.colors.anchors}} plus a neutral background, a neutral foreground, and one accent. Editorial swatch-card layout. The hex codes MUST be legible and accurate.

### 05 — Typography specimen (`aspect_ratio: "4:3"`)
File: `05-typography.png`

> {{preamble}} A typography specimen page showing the display + body pairing for "{{name}}". At the top: the brand name "{{name}}" rendered LARGE in the display typeface. Below: a sample tagline rendered in the display weight. Below that: a paragraph of body text — exactly this sentence: "{{pitch}}". Below the paragraph: the type family names labeled in small caps. Editorial layout, generous leading. Render all text exactly as written.

### 06 — Social avatar / favicon at multiple sizes (`aspect_ratio: "1:1"`)
File: `06-avatar-favicon.png`

> {{preamble}} A grid showing the same brand mark at four sizes: large (avatar 256px), medium (chat avatar 64px), small (favicon 32px), and tiny (favicon 16px). Each rendered as a separate rounded-square tile. Demonstrates how the mark holds up across scales. Studio-clean layout.

### 07 — UI button + form system (`aspect_ratio: "4:3"`)
File: `07-ui-system.png`

> {{preamble}} A snippet of a SaaS product UI showing the brand's button and form styles in use: a primary button labeled "Join the waitlist", a secondary button labeled "See how it works", and an email input field. Render the button text EXACTLY as written. Use the brand palette. Demonstrate how the brand's color system feels in product UI. On a clean, light app surface.

### 08 — Photography / illustration direction (`aspect_ratio: "16:9"`)
File: `08-direction.png`

> {{preamble}} A directional image that shows the brand's visual world — could be a photograph, an illustration, or a stylized still. The vibe must match the mood {{visual.mood | join(", ")}}. No people doing generic SaaS things. Editorial, intentional composition. This sets the tone for hero imagery and content marketing.

### 09 — Stationery / brand-in-context (`aspect_ratio: "4:3"`)
File: `09-stationery.png`

> {{preamble}} The brand applied in a real-world context: a business card or a launch email signature for "{{name}}" sitting on a clean surface. Include the wordmark "{{name}}" and one line of text reading "Join the waitlist". Render all text exactly as written. Shows that the identity works beyond the screen.

## Cohesion rules

- The preamble is **identical** across every tile — variety lives only in the suffix.
- Use the same lighting language ("studio-clean", "editorial", "soft daylight") across all tiles.
- Pick one neutral background tone (light gray, off-white, or warm beige) and reuse on every non-product tile.
- After generating all tiles, scan for outliers. If one tile breaks the system, regenerate just that one via `/regen-moodboard NN`.

## Why this set (and not just "vibes")

A pre-launch SaaS doesn't need atmospheric Pinterest tiles — it needs proof the identity holds up across:
- Light + dark surfaces (01–02)
- Mobile + favicon scales (03, 06)
- Product UI (07)
- Type system (05)
- Color discipline with exact hex (04)
- Marketing artifacts (08–09)

That's a brand identity board. Hand this to a designer or developer and they can ship without guessing.

## File outputs

Saved under `brands/<slug>/assets/moodboard/`:

```
01-logo-primary.png
02-logo-dark.png
03-app-icon.png
04-color-palette.png
05-typography.png
06-avatar-favicon.png
07-ui-system.png
08-direction.png
09-stationery.png
```

The agent also writes a short one-line note next to each tile in `brand-guidelines.md` describing what the tile demonstrates.
