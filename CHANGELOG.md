# Changelog

All notable changes to `saas-marketing-validation` are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning follows [SemVer](https://semver.org/).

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

[0.1.0]: https://github.com/potenlab/vibes-marketing-validation/releases/tag/v0.1.0
