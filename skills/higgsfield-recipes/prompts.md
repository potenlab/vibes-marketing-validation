# Higgsfield — Prompt Patterns

## Model selection (LOCKED)

All `mcp__higgsfield__generate_image` calls in this plugin use **`gpt_image_2`** (GPT Image 2, OpenAI). It's the strongest model on Higgsfield for text rendering, typography, logos, and structured layouts — which is exactly what a SaaS brand identity needs.

**`model: "gpt_image_2"`** is required on every call. Default params:

| Asset | `aspect_ratio` | `resolution` | `quality` |
|---|---|---|---|
| Logo — color | `1:1` | `2k` | `high` |
| Logo — mono | `1:1` | `2k` | `high` |
| Logo — favicon crop | `1:1` | `1k` | `medium` |
| Brand identity tile (most) | `4:3` | `2k` | `high` |
| Brand identity tile (square: app icon, palette grid, social avatar) | `1:1` | `2k` | `high` |
| Hero poster (still) | `16:9` | `2k` | `high` |

Videos use `mcp__higgsfield__generate_video` (separate model selection — see `saas-landing-builder/animation-rules.md`).

## Preflight cost check

Before any batch of 4+ images, call `mcp__higgsfield__generate_image` once with `get_cost: true` on a representative payload, multiply by batch size, compare to `mcp__higgsfield__balance`. Surface the estimate to the user if credits are tight.

## Universal negative prompt fragment

Append to every image prompt:

> Avoid: stock-photo cliché, AI-art clichés (glowing orbs, neural-net visuals unless the product is AI), watermarks, logos of other brands, low resolution, oversaturation, fish-eye distortion, distorted faces, distorted hands, Comic Sans, generic "happy professional at laptop" imagery, gibberish text — only render text exactly as specified in the prompt.

## Image — Logo (vector-clean look)

```jsonc
{
  "params": {
    "model": "gpt_image_2",
    "prompt": "<see below>",
    "aspect_ratio": "1:1",
    "resolution": "2k",
    "quality": "high"
  }
}
```

Prompt body:

```
A logo for a SaaS brand named "{{name}}".
Tone: {{tone.adjectives | join(", ")}}. NOT: {{tone.antiAdjective}}.
Mood: {{visual.mood | join(", ")}}.
Style: vector-clean, flat, geometric, suitable for SVG conversion. No photorealism. No 3D.
Color: {{visual.colors.preference}}, anchored around {{visual.colors.anchors | default("the chosen palette")}}.
Composition: centered, generous padding, on a neutral light-gray background (#F5F5F5).
{{logo_type_specific_clause}}
Render the brand name "{{name}}" with crisp, legible typography — no gibberish text.
{{universal_negative}}
```

Variant differentiation lives in `logo_type_specific_clause` — see `saas-visual-generator/logo-prompts.md`.

## Image — Brand identity tile

Every tile uses **the same call shape** — only the prompt body varies:

```jsonc
{
  "params": {
    "model": "gpt_image_2",
    "prompt": "<tile-specific prompt>",
    "aspect_ratio": "<see tile spec>",
    "resolution": "2k",
    "quality": "high"
  }
}
```

Tile-specific prompts live in `saas-visual-generator/moodboard-prompts.md` (the "moodboard" is now a brand identity board — see that file).

## Image — Hero poster (cinematic key-art frame)

The hero poster is **NOT a background texture**. It's a **cinematic key art** — a single frame that could plausibly be a paused moment from the brand's launch trailer. It must hold up on a fullscreen 100vh display on its own, and read as immersive even before the headline is overlaid.

```jsonc
{
  "params": {
    "model": "gpt_image_2",
    "prompt": "<see below>",
    "aspect_ratio": "16:9",
    "resolution": "2k",
    "quality": "high"
  }
}
```

Prompt body:

```
Cinematic key-art still for the SaaS brand "{{name}}" — {{pitch}}.
This is a single frame from a fullscreen brand trailer.

Cinematography:
- Anamorphic lens character, shallow depth of field, gentle bokeh, filmic color grade.
- Strong focal subject — NOT just atmosphere. Something the eye can land on (an object, a hand, a screen reflection, a horizon, a doorway — whatever fits the brand metaphor for {{saas.jtbd}}).
- Lens flare or volumetric light only if it fits the mood — never decorative.
- Color grading rooted in palette: {{visual.colors.anchors | default("brand palette")}}.

Brand fingerprint:
- Tone: {{tone.adjectives | join(", ")}}. NOT: {{tone.antiAdjective}}.
- Mood: {{visual.mood | join(", ")}}.

Composition (16:9, fullscreen video frame):
- Rule-of-thirds with the subject off-center.
- Left third of the frame stays visually quieter so a headline overlay reads cleanly — but the LEFT THIRD IS NOT EMPTY. It carries soft texture, ambient light, or depth — never a flat gradient.
- Edges have natural vignette toward the corners.
- No on-screen text. No watermarks. No people speaking. No staged "professional at laptop" stock pose.

Output feel: a frame you'd pause on. A poster, not a wallpaper.
{{universal_negative}}
```

Used as the `<video poster>` for the hero loop AND as the reduced-motion fallback. The fact that it stands alone is the entire point — when motion is disabled, the user must still feel the brand.

## Video — Hero loop (`mcp__higgsfield__generate_video`)

Refer to `saas-landing-builder/animation-rules.md` for the video model + duration + aspect choices. The prompt body mirrors the hero poster (same mood / palette / negative space) but adds motion direction (slow camera drift, subtle parallax, light shift).

## Video — Animated logo reveal

Inputs: the approved primary logo PNG, uploaded via `media_upload`.

Motion: subtle settle — fade in + slight elastic ease into final position. **No bouncing, no spinning, no particles.** 2–3 seconds. Solid neutral background.

## Video — Feature micro-loop

3–5 seconds, perfect loop, 1:1, palette matches hero. Represents the feature outcome, never the mechanism.

## Tips

- Always anchor prompts to **outcome**, not feature mechanics.
- Reuse the same color anchors and mood words across all assets in a single brand — that's how the identity board, logo, and motion stay cohesive.
- For logo variants, change one axis at a time (geometry, color, style) — not all at once.
- If a generation comes back generic, add one **concrete reference** to the brand's industry or the founder's domain ("for clinical-trial coordinators", "for backend engineers shipping migrations").
- When you need text rendered exactly (palette hex labels, type specimen, logo wordmark), put the *exact text* in quotes inside the prompt. gpt_image_2 honors it.
