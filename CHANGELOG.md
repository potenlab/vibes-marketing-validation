# Changelog

All notable changes to `saas-marketing-validation` are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning follows [SemVer](https://semver.org/).

## [0.2.0] — 2026-05-19

### Changed — token-efficient visual flow

Step 2 is now staged with a user-pick gate in the middle, dropping the image-call count from 21 to **14** (~33% credit savings) and making the brand identity board more cohesive.

- **3 logo color drafts only** (`v1`, `v2`, `v3`) — was 4. Generated as color-only PNGs.
- **Hard pause** after drafts — user picks the primary via `AskUserQuestion` BEFORE any crops or identity tiles run. The pick is written to `approval.json.primaryLogo` (with `approved: false`).
- **Mono + favicon crops generated only for the picked variant** — was: all 4 × all 3 crops. The 2 un-picked variants stay as single color drafts.
- **Identity board references the actual picked logo.** The picked color PNG is uploaded via `mcp__higgsfield__media_upload` + `media_confirm`, and the resulting media UUID is passed as `medias[{ value, role: "image" }]` into tiles **01, 02, 03, 06, 09**. Those tiles now show the exact picked artwork instead of a "logo for X" redraw — far better cohesion across the board.
- **`/approve-brand` no longer asks for the primary** — the pick already happened in step 2; approval just flips `approved: false → true` after a final recap.
- **`switch primary to v<n>`** is now a first-class operation. Regenerates crops + the 5 logo-referencing tiles (01, 02, 03, 06, 09) and leaves the other 4 alone.

### Updated

- `skills/saas-visual-generator/SKILL.md` — new phase 2a → 2f flow.
- `skills/saas-visual-generator/logo-prompts.md` — 3-variant set, color-first; crops described separately for the picked variant only.
- `skills/saas-visual-generator/moodboard-prompts.md` — pre-step for `media_upload`, per-tile annotations for which pass the logo as `medias` input.
- `agents/visual-generator.md` — 4-phase execution plan with a hand-back to the main agent after phase 1.
- `skills/saas-brand-approval/{SKILL,approval-schema}.md` — primary-pick lifecycle moved to step 2; approval flips the flag only.
- `commands/{regen-logo,generate-visuals,approve-brand}.md` — wired to the new flow.
- `docs/flow.md` — narration for the new sub-steps and resume rules.

### Why

- ~33% fewer image calls per fresh brand (21 → 14).
- Far less wasted credit on mono/favicon crops for logos the user discards.
- Identity board tiles featuring the logo now reference the exact picked artwork via `media_upload`, eliminating "the board's logo doesn't match the picked one" drift.
- User feedback loop happens earlier (after 3 drafts, ~90s) rather than after the full batch (~10min).

## [0.1.0] — 2026-05-19

Initial public release.

### Added

- **Plugin manifest** — `.claude-plugin/plugin.json` + `.claude-plugin/marketplace.json` for distribution.
- **Operating manual** — `CLAUDE.md` with 10 non-negotiable rules (waitlist mandatory, Higgsfield-only visuals, approval gate hard-stop, no lorem ipsum, etc.).
- **6 custom skills** that auto-activate by intent:
  - `saas-brand-intake` — 3-cluster intake interview, writes `brand.json` + `saas-context.json`.
  - `saas-visual-generator` — 4 logo variants + 9-tile brand identity board via Higgsfield (gpt-image-2).
  - `saas-brand-approval` — hard gate refusing landing work until approved.
  - `saas-landing-builder` — generates Next.js 15 + Tailwind + Framer Motion landing page.
  - `higgsfield-recipes` — shared prompt patterns + model selection (locked to `gpt_image_2`).
  - `saas-waitlist-backend` — local-JSON / Supabase / Resend / Loops adapter picker.
- **4 subagents** for heavy delegated work: `brand-intake`, `visual-generator`, `landing-builder`, `copy-writer`.
- **6 slash commands**: `/new-brand`, `/generate-visuals`, `/regen-logo`, `/regen-moodboard`, `/approve-brand`, `/build-landing`.
- **Session-start hook** that surfaces existing brands and their current step.
- **Landing structure spec** — `templates/landing/STRUCTURE.md` (no source code; agent generates every file fresh per brand).
- **JSON schemas** for `brand.json` + `saas-context.json` and a Handlebars template for `brand-guidelines.md`.
- **Docs** — `docs/plan.md` (design), `docs/flow.md` (agent script outline), `docs/higgsfield-usage.md` (MCP integration reference).

### Locked decisions

- Image generation: `gpt_image_2` (OpenAI via Higgsfield) for all calls — best text rendering on the platform; rendered legibly on hex labels, type specimens, and button copy.
- Hero is a **fullscreen cinematic video concept**: poster + loop share the same composition; poster doubles as reduced-motion fallback AND OpenGraph image.
- Waitlist component is **mandatory** at the bottom of every generated landing page.
- Brand identity board is **9 tiles** (logo lockups, app icon mockup, palette with hex labels, typography specimen, avatar grid, UI button system, photography direction, stationery) — a real brand-studio deliverable, not a vibes-only board.

[0.2.0]: https://github.com/potenlab/vibes-marketing-validation/releases/tag/v0.2.0
[0.1.0]: https://github.com/potenlab/vibes-marketing-validation/releases/tag/v0.1.0
