# Animation Rules

## Two animation layers

1. **Framer Motion** — UI-level: entrance animations, scroll reveals, hover states, accordion expansions, button microinteractions. Lives in components.
2. **Higgsfield-generated video** — Atmosphere: hero loop, animated logo reveal, feature micro-loops. Pre-rendered MP4 in `public/motion/`.

These don't overlap. Framer for code-driven motion. Higgsfield for anything cinematic / non-deterministic / heavy.

## Framer Motion patterns

### `Reveal` (shared)

`components/motion/Reveal.tsx`:
- Wraps children with `whileInView={{ opacity: 1, y: 0 }}` + `initial={{ opacity: 0, y: 24 }}`.
- `viewport={{ once: true, amount: 0.3 }}`.
- Duration ~0.6s, easeOut.
- Honors `useReducedMotion()` — when reduced, `initial={{ opacity: 1, y: 0 }}` (no motion).

### Stagger children

For Features and HowItWorks, wrap a parent with `variants` + `staggerChildren: 0.08`. Each child = `Reveal` with `staggerIndex`.

### Hover

CTA buttons: subtle `scale: 1.02` + accent-color tint on hover. No bounce. ~120ms.

### FAQ accordion

`AnimatePresence` + `motion.div` with `initial={{ height: 0 }}` → `animate={{ height: "auto" }}`. Match easing to brand mood (calm = ~0.3s ease, energetic = ~0.2s spring).

## Higgsfield video patterns

### Hero loop — cinematic fullscreen video

The hero loop and the hero poster are the **same scene** — the poster reads as a paused frame from the loop. Generate the poster first via `mcp__higgsfield__generate_image` (see `../higgsfield-recipes/prompts.md` → "Image — Hero poster (cinematic key-art frame)"), then feed it as input or as a reference to `generate_video` so the motion stays anchored to that exact composition.

Call `mcp__higgsfield__generate_video` with:
- Aspect: 16:9 (page renders 100vh fullscreen, video uses `object-cover`).
- Duration: 6–10s, perfectly loopable.
- Prompt anchored to the same cinematography brief as the poster:
  > Cinematic fullscreen frame matching the hero poster of "{{name}}" — same composition, same focal subject, same color grading.
  > Add only **subtle in-frame motion**: light shift across the subject, slow camera drift (1–2 degrees max), shallow-DOF bokeh breathing, atmospheric particles (dust, mist, soft glow). No new subjects entering frame. No cuts.
  > Tone: {{tone.adjectives | join(", ")}}. Mood: {{visual.mood | join(", ")}}. Palette: {{anchors}}.
  > Loop seam must be invisible — last frame visually matches the first.
  > No people speaking, no on-screen text, no fast action.
- Save as `public/motion/hero-loop.mp4`.

`hero-poster.jpg` is the poster image saved from the gpt_image_2 call above (renamed/transcoded if needed). It's used in three places:
1. The `<video poster="...">` attribute (shown until the MP4 loads).
2. The `prefers-reduced-motion` fallback (replaces the video entirely).
3. The OpenGraph image (`app/layout.tsx` metadata).

This means the poster is **the highest-stakes single asset on the page** — it ships even when motion is off. Treat it as key art, not as background texture.

### Animated logo reveal

- Source: the approved primary logo PNG.
- Use `mcp__higgsfield__generate_video` with the logo as input (call `media_upload` first).
- Prompt: short reveal — fade in + subtle gravitational/elastic settle. 2–3s.
- Plays once on first mount of `<Nav />`.

### Feature micro-loops (3)

- Duration: 3–5s, perfect loop.
- Each prompt tied to the feature's outcome (not the literal mechanism).
- Same mood/palette as hero loop so they don't feel disconnected.

## Reduced motion

Every animated component must:
1. Call `useReducedMotion()` from `framer-motion`.
2. When true, skip entrance transforms (start at final state).
3. Replace `<video autoplay loop>` with the poster image.

## Performance budget

- Total hero loop file size: < 2 MB (Higgsfield can output compressed; if not, transcode with ffmpeg in a build step or accept the cost — the user can swap).
- Lazy-load feature micro-loops via `<video preload="none">` and IntersectionObserver-trigger play.
- No more than 4 active animations on screen at once.

## Determinism

- All Framer Motion transitions use fixed `duration`/`ease`, never random values per render.
- Higgsfield outputs are committed as files — once generated, the page is deterministic.
