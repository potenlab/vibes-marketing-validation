# Logo Prompts — Templates for Higgsfield

The flow is token-efficient: **3 color drafts first, user picks one, THEN mono + favicon crops only for the pick.** No batch-of-12 anymore.

Always interpolate values from `brand.json`. Always pass the prompt to `mcp__higgsfield__generate_image` with:

```jsonc
{
  "params": {
    "model": "gpt_image_2",           // LOCKED — see ../higgsfield-recipes/prompts.md
    "aspect_ratio": "1:1",
    "resolution": "2k",               // "1k" for favicon crop
    "quality": "high",                // "medium" for favicon crop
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
**v2 — structured/expressive**: monospaced/technical feel OR custom letterforms with one personality detail (pick the one that contrasts v1 most).
**v3 — minimal**: tighter, lowercase only, near-flat.

### `lettermark`
> Lettermark logo using the initial "{{firstLetter}}" of {{name}}. The mark should feel like a real product symbol — not generic.

**v1**: bold solid mark.
**v2**: outlined / stencil cut OR layered (two depths) — pick the one that contrasts v1 most.
**v3**: negative-space, minimal.

### `icon-wordmark`
> Logo: a small symbolic icon to the left of the wordmark "{{name}}". The icon should reference the JTBD: *{{saas.jtbd}}* — without being literal or skeuomorphic. Icon roughly square, wordmark in a clean sans.

**v1**: geometric icon (circle/rect-based).
**v2**: line-only icon OR stylized abstract motif (pick whichever contrasts v1 most).
**v3**: minimal dot/glyph + tight wordmark.

### `abstract-mark`
> Standalone abstract symbol for a SaaS brand. No letters. The mark should suggest *{{visual.mood.join(", ")}}* and reference *{{saas.jtbd}}* metaphorically (not literally). Suitable as a favicon and an app icon.

**v1**: solid geometric.
**v2**: linework OR layered with light depth (pick whichever contrasts v1 most).
**v3**: ultra-minimal single shape.

### `emblem`
> Emblem-style logo enclosing the name "{{name}}" or its initial in a contained shape (circle, shield, or rounded badge). Modern, not retro.

**v1**: clean circle emblem.
**v2**: rounded square badge OR ribbon/arc (pick whichever contrasts v1 most).
**v3**: simplified outline.

## Crop generation (ONLY for the user-picked variant)

After the user picks via `AskUserQuestion`, generate exactly 2 crops for the picked variant:

1. **Mono crop** — same prompt as the picked variant + *"Single-color version, pure black on white, no gradients, suitable for embossing or single-color print."* Save to `brands/<slug>/assets/logo/<primary>/mono.png` at `resolution: "2k"`, `quality: "high"`.
2. **Favicon crop** — *"Tight square crop, just the central mark or first letter, optimized for 32×32px legibility. No background."* Save to `brands/<slug>/assets/logo/<primary>/favicon.png` at `resolution: "1k"`, `quality: "medium"`.

The 2 un-picked variants stay as single `color.png` drafts. Don't burn credits on their crops.

## Negative prompts (universal)

Include in every call:
- "no photographic textures, no stock-photo style"
- "no 3D rendering unless the mood explicitly calls for it"
- "no AI-art clichés (no glowing orbs, no neural-network motifs unless the product is AI)"
- "no Comic Sans, no script fonts unless brief specifies"
- "no clip-art"

## After generation

For each of the 3 color drafts, write a one-line **design intent note** (your own words, no need to call the model for this) summarizing the variant's character — e.g. *"v2: structured monospaced wordmark with a single-color elastic tail on the second letter."* Use these notes as the option labels when calling `AskUserQuestion` for the user pick. The notes also flow into `brand-guidelines.md` once a primary is chosen.
