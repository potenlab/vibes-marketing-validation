# saas-marketing-validation

<p>
  <a href="https://github.com/potenlab/vibes-marketing-validation/blob/main/LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
  <img alt="Claude Code plugin" src="https://img.shields.io/badge/Claude%20Code-plugin-7C3AED">
  <img alt="MCP: Higgsfield" src="https://img.shields.io/badge/MCP-Higgsfield-F59E0B">
  <img alt="Stack: Next.js + Framer Motion" src="https://img.shields.io/badge/stack-Next.js%20%2B%20Framer%20Motion-000">
</p>

> Agentic SaaS marketing validation as a **Claude Code plugin**.
> Brand intake → Higgsfield logo + brand identity board → **brand-guidelines.pdf** → approval gate → fullscreen-cinematic animated landing page with a waitlist.

Install once. In any repo, just say *"I have a SaaS idea"* — the agent runs the whole flow, opinionated for SaaS.

---

## What it does

```
[1] Brand Intake     →  brands/<slug>/brand.json + saas-context.json
[2] Higgsfield Gen   →  3 logo drafts → user picks primary → mono+favicon → 9-tile identity board
                        → brand-guidelines.pdf  (the shipping deliverable)
[3] Approval Gate    →  /approve-brand  →  approval.json
[4] Landing Page     →  sites/<slug>/  (Next.js + Tailwind + Framer Motion + Higgsfield motion)
                        └─ Waitlist at the bottom, always
```

SaaS-opinionated: copy, sections, pricing-teaser, FAQ, and the waitlist CTA are all tuned for software products.

---

## Requirements

- **Claude Code** (latest)
- **Higgsfield MCP** — used for all visual generation (no fallbacks). Register once:
  ```bash
  claude mcp add --transport http higgsfield https://mcp.higgsfield.ai/mcp
  ```
  Then in Claude Code run `/mcp` and authenticate the Higgsfield server (browser OAuth).
- **Chrome / Chromium / Edge** — for rendering `brand-guidelines.pdf`. Detected automatically at common install paths; if missing, the plugin tells you exactly how to install. `brew install --cask chromium` works on macOS.

Optional: `npm i -g @higgsfield/cli` if you also want the Higgsfield CLI (`higgsfield auth login`) — not required for the plugin flow.

---

## Install (plugin)

### From GitHub (recommended)

```bash
# inside Claude Code
/plugin marketplace add potenlab/vibes-marketing-validation
/plugin install saas-marketing-validation@potenlab-marketplace
```

### From a local clone

```bash
git clone https://github.com/potenlab/vibes-marketing-validation.git
cd vibes-marketing-validation

# inside Claude Code (paths are relative to the project you're running in)
/plugin marketplace add /absolute/path/to/vibes-marketing-validation
/plugin install saas-marketing-validation@potenlab-marketplace
```

### Verify

```bash
/plugin list      # should show saas-marketing-validation
claude mcp list   # should show higgsfield ✓ Connected
```

---

## Usage

After install, open any project and start chatting:

> *"I want to validate a SaaS idea: a Notion-for-clinical-trials thing."*

The `saas-brand-intake` skill auto-activates and walks you through:

1. **Brand basics** — name, slug, one-liner, ICP, tone
2. **SaaS context** — category, JTBD, pricing model, competitors, stage, wedge
3. **Visual direction** — mood, colors, logo type, brands admired

Then automatic Higgsfield generation, an approval prompt, and finally the landing page.

### Slash commands

| Command | Purpose |
|---|---|
| `/new-brand <name>` | Force-start brand intake |
| `/generate-visuals` | Re-run logo + moodboard generation |
| `/regen-logo <variant>` | Regenerate one logo variant |
| `/regen-moodboard <slot>` | Regenerate one moodboard tile |
| `/approve-brand` | Unlock landing page generation |
| `/build-landing` | Build the Next.js landing page |

---

## Layout

```
.
├── .claude-plugin/      # plugin manifest + marketplace
├── CLAUDE.md            # operating manual loaded when plugin active
├── skills/              # 6 auto-activating skills
├── agents/              # subagents that do the heavy work
├── commands/            # slash commands (explicit escape hatches)
├── hooks/               # session-start hook
├── templates/           # JSON schemas + landing structure + guidelines (md.hbs + html.hbs)
├── tools/               # html-to-pdf.sh (Chrome/Chromium headless)
├── brands/              # runtime brand data (gitignored)
└── sites/               # generated landing pages (gitignored)
```

See [docs/plan.md](docs/plan.md) for the full design, [docs/flow.md](docs/flow.md) for the step-by-step prompts the agent uses, and [docs/higgsfield-usage.md](docs/higgsfield-usage.md) for the Higgsfield MCP integration reference.

---

## How the agent works (under the hood)

- **6 custom skills** (auto-activate by intent) — `saas-brand-intake`, `saas-visual-generator`, `saas-brand-approval`, `saas-landing-builder`, plus shared libraries `higgsfield-recipes` and `saas-waitlist-backend`.
- **4 subagents** for heavy work — `brand-intake`, `visual-generator`, `landing-builder`, `copy-writer`.
- **6 slash commands** for explicit triggers (see table above).
- **Session-start hook** that surfaces existing brands and their flow step (`1-intake` / `2-visuals-done` / `3-approved` / `4-landing-built`) so resumed sessions pick up cleanly.
- **All image generation uses [GPT Image 2](https://higgsfield.ai) via Higgsfield MCP** — locked for typography quality on logos, hex labels on palette swatches, and legible button copy on UI-system tiles.
- **All motion via Higgsfield `generate_video`** — hero loop, animated logo reveal, feature micro-loops. No SVG hand-animation, no third-party motion sources.
- **Hero ships as fullscreen cinematic video** with a cinematic key-art poster as the `<video poster>`, the reduced-motion fallback, AND the OpenGraph image — one asset, three jobs.
- **Waitlist component is mandatory** at the bottom of every generated landing page. Backend adapters: local JSON (default), Supabase, Resend Audiences, or Loops.

---

## License

[MIT](LICENSE) © potenlab
