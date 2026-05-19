# Logo Prompts — Templates for Higgsfield

Use these as starting points. Always interpolate values from `brand.json`. Always pass the prompt to `mcp__higgsfield__generate_image` with:

```jsonc
{
  "params": {
    "model": "gpt_image_2",           // LOCKED — see ../higgsfield-recipes/prompts.md
    "aspect_ratio": "1:1",
    "resolution": "2k",               // "1k" for favicon crops
    "quality": "high",                // "medium" for favicon crops
    "prompt": "..."
  }
}
```

`gpt_image_2` is chosen because it's the strongest model on Higgsfield for typography and text rendering — the brand name MUST come back legible, not garbled.

## Universal preamble

> Logo design for a SaaS company named **{{name}}**. The product is: *{{pitch}}*. The tone is **{{tone.adjectives.join(", ")}}** — not *{{tone.antiAdjective}}*. The brand mood is *{{visual.mood.join(", ")}}*. Color preference: *{{visual.colors.preference}}*{{#if anchors}}, anchored around {{anchors}}{{/if}}. The logo should look modern, ownable, and at home next to brands like *{{visual.inspirations.join(", ")}}*. Vector-clean lines. On a neutral light-gray background (#F5F5F5). Centered, with generous padding.

## Per logo-type adjustments

### `wordmark`
> Wordmark logo. Just the brand name "{{name}}" set in a custom-feeling sans-serif. No icon. Slight optical kerning. Subtle character: {{adjective}}. Single color on light background.

**v1 — literal**: clean geometric sans like Inter / Sohne.
**v2 — structured**: monospaced or technical feel.
**v3 — expressive**: custom letterforms with one personality detail (a tail, ligature, dot).
**v4 — minimal**: tighter, lowercase only, near-flat.

### `lettermark`
> Lettermark logo using the initial "{{firstLetter}}" of {{name}}. The mark should feel like a real product symbol — not generic.

**v1**: bold solid mark.
**v2**: outlined / stencil cut.
**v3**: layered (two depths) hinting at *{{visual.mood.[0]}}*.
**v4**: negative-space, minimal.

### `icon-wordmark`
> Logo: a small symbolic icon to the left of the wordmark "{{name}}". The icon should reference the JTBD: *{{saas.jtbd}}* — without being literal or skeuomorphic. Icon roughly square, wordmark in a clean sans.

**v1**: geometric icon (circle/rect-based).
**v2**: line-only icon.
**v3**: stylized abstract motif.
**v4**: minimal dot/glyph + tight wordmark.

### `abstract-mark`
> Standalone abstract symbol for a SaaS brand. No letters. The mark should suggest *{{visual.mood.join(", ")}}* and reference *{{saas.jtbd}}* metaphorically (not literally). Suitable as a favicon and an app icon.

**v1**: solid geometric.
**v2**: linework.
**v3**: layered / gradient with light depth.
**v4**: ultra-minimal single shape.

### `emblem`
> Emblem-style logo enclosing the name "{{name}}" or its initial in a contained shape (circle, shield, or rounded badge). Modern, not retro.

**v1**: clean circle emblem.
**v2**: rounded square badge.
**v3**: ribbon / arc.
**v4**: simplified outline.

## Crop generation

After each variant generates, request 2 derivative crops:

1. **Mono crop** — same prompt with: *"Single-color version, pure black on white, no gradients, suitable for embossing or single-color print."*
2. **Favicon crop** — *"Tight square crop, just the central mark or first letter, optimized for 32×32px legibility. No background."*

## Negative prompts (universal)

Include in every call:
- "no photographic textures, no stock-photo style"
- "no 3D rendering unless the mood explicitly calls for it"
- "no AI-art clichés (no glowing orbs, no neural-network motifs unless the product is AI)"
- "no Comic Sans, no script fonts unless brief specifies"
- "no clip-art"

## After generation

For each variant, ask Higgsfield to also produce a brief description (1–2 sentences) of the design intent. Save it as a sibling `.md` so the brand guidelines can reference design decisions per variant.
