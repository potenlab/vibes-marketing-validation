# Marketing Validation Agent — Plan

## Goal

Ship this repo as an **installable Claude Code plugin** that turns any chat into a self-driving **SaaS marketing validation flow**: idea → branded logo + moodboard → approved guidelines → animated landing page with waitlist. All visual generation goes through the **Higgsfield MCP**, and the experience is opinionated for **SaaS** (B2B/B2C software).

Two distribution targets:
- **Local repo mode** — clone & use as-is (the project's own `CLAUDE.md` activates the flow).
- **Plugin mode** — installed via `/plugin install` or a marketplace entry. After install, any project that opts in gets the same agentic flow.

---

## High-Level Flow

```
User chat
   │
   ▼  (skill: saas-brand-intake auto-activates)
[1] Brand Intake  ──►  brands/<slug>/brand.json + saas-context.json
   │
   ▼  (skill: saas-visual-generator auto-activates)
[2] Higgsfield Visual Generation
   │     ├─ Logo variants  (brands/<slug>/assets/logo/*)
   │     ├─ Moodboard      (brands/<slug>/assets/moodboard/*)
   │     └─ brand-guidelines.md
   │
   ▼  (skill: saas-brand-approval enforces gate)
[3] Approval Gate  ◄── hard stop; user must `/approve-brand`
   │
   ▼  (skill: saas-landing-builder auto-activates)
[4] Landing Page Generation
         ├─ Animated hero (Higgsfield motion assets)
         ├─ SaaS sections (problem, features, social proof, pricing teaser, FAQ)
         └─ Waitlist form at bottom (always)
                       sites/<slug>/...
```

No landing page work begins until `approval.json.approved === true`.

---

## Plugin-First Layout

Designed so the same tree works locally **and** ships as a plugin. Everything plugin-relevant lives under `.claude-plugin/`, `skills/`, `agents/`, `commands/`, `hooks/`.

```
.
├── .claude-plugin/
│   ├── plugin.json              # plugin manifest (name, version, entrypoints)
│   └── marketplace.json         # marketplace listing for distribution
├── README.md                    # install & usage
├── CLAUDE.md                    # operating manual (loaded when plugin is active)
├── docs/
│   ├── plan.md                  # this file
│   ├── flow.md                  # detailed step-by-step prompts
│   └── higgsfield-usage.md      # Higgsfield MCP recipes
│
├── skills/                      # ◄ custom skills, one per phase + helpers
│   ├── saas-brand-intake/
│   │   ├── SKILL.md             # auto-activates on first chat / brand intent
│   │   ├── questions.md         # the question clusters
│   │   └── examples.md
│   ├── saas-visual-generator/
│   │   ├── SKILL.md             # logo + moodboard via Higgsfield
│   │   ├── logo-prompts.md      # prompt templates per logo type
│   │   ├── moodboard-prompts.md
│   │   └── guidelines-template.md
│   ├── saas-brand-approval/
│   │   ├── SKILL.md             # enforces the approval gate
│   │   └── approval-schema.md
│   ├── saas-landing-builder/
│   │   ├── SKILL.md             # generates Next.js landing page
│   │   ├── section-recipes.md   # hero / features / pricing / faq / waitlist
│   │   ├── animation-rules.md   # framer-motion + Higgsfield motion patterns
│   │   └── copy-rules.md        # SaaS copy tone & structure
│   ├── higgsfield-recipes/
│   │   ├── SKILL.md             # shared Higgsfield MCP usage knowledge
│   │   └── prompts.md
│   └── saas-waitlist-backend/
│       ├── SKILL.md             # wires waitlist to Supabase / Resend / local JSON
│       └── adapters.md
│
├── agents/                      # subagents that skills delegate to
│   ├── brand-intake.md
│   ├── visual-generator.md
│   ├── landing-builder.md
│   └── copy-writer.md
│
├── commands/                    # explicit slash commands
│   ├── new-brand.md             # /new-brand <name>
│   ├── generate-visuals.md      # /generate-visuals
│   ├── approve-brand.md         # /approve-brand
│   ├── build-landing.md         # /build-landing
│   ├── regen-logo.md            # /regen-logo <variant>
│   └── regen-moodboard.md       # /regen-moodboard <slot>
│
├── hooks/                       # plugin hooks
│   └── session-start.json       # surfaces flow status on session start
│
├── templates/                   # ship-as-data, not code
│   ├── brand.schema.json
│   ├── saas-context.schema.json
│   ├── brand-guidelines.md.hbs
│   └── landing/                 # Next.js + Tailwind + Framer Motion starter
│       ├── app/
│       ├── components/
│       │   ├── Hero.tsx
│       │   ├── Features.tsx
│       │   ├── SocialProof.tsx
│       │   ├── Pricing.tsx
│       │   ├── FAQ.tsx
│       │   └── Waitlist.tsx     # bottom-of-page, always present
│       └── ...
│
├── brands/                      # runtime data — gitignored except .gitkeep
│   └── <slug>/
│       ├── brand.json
│       ├── saas-context.json
│       ├── brand-guidelines.md
│       ├── approval.json
│       └── assets/{logo,moodboard}/
└── sites/                       # generated landing pages — gitignored
    └── <slug>/
```

### `.claude-plugin/plugin.json` (sketch)

```json
{
  "name": "saas-marketing-validation",
  "displayName": "SaaS Marketing Validation",
  "version": "0.1.0",
  "description": "Agentic flow to validate a SaaS idea: brand intake → Higgsfield logo + moodboard → approved guidelines → animated landing page with waitlist.",
  "author": "potenlab",
  "skills": "skills/",
  "agents": "agents/",
  "commands": "commands/",
  "hooks": "hooks/",
  "requires": {
    "mcp": ["higgsfield"]
  }
}
```

### `.claude-plugin/marketplace.json` (sketch)

```json
{
  "name": "potenlab-marketplace",
  "owner": { "name": "potenlab" },
  "plugins": [
    {
      "name": "saas-marketing-validation",
      "source": "./",
      "description": "Agentic SaaS validation: brand → logo/moodboard → approval → animated landing page with waitlist. Powered by Higgsfield MCP.",
      "category": "marketing",
      "keywords": ["saas", "marketing", "branding", "landing-page", "higgsfield", "validation", "waitlist"]
    }
  ]
}
```

---

## Custom Skills — one per phase

Skills auto-activate when their `description` matches the user's intent. Each `SKILL.md` is short, declarative, and points to the agent / command / template files that do the heavy lifting.

> **Why skills (not only subagents):** skills give us *auto-activation by intent*. The user doesn't have to remember slash commands — typing "let's validate this SaaS idea" should make `saas-brand-intake` fire on its own.

### `skills/saas-brand-intake/SKILL.md`
- **Triggers on:** new chat with no brand folder; phrases like "validate my idea", "start a new brand", "I have a SaaS idea", `/new-brand`.
- **Does:** runs three question clusters (basics, SaaS context, visual direction) using `AskUserQuestion`, validates against `templates/brand.schema.json`, writes `brands/<slug>/brand.json` and `saas-context.json`, then hands off to `saas-visual-generator`.
- **Delegates to:** `agents/brand-intake.md`.

### `skills/saas-visual-generator/SKILL.md`
- **Triggers on:** brand JSON exists but no approved guidelines; phrases like "generate logo", "create moodboard", `/generate-visuals`, `/regen-logo`, `/regen-moodboard`.
- **Does:** calls Higgsfield MCP to produce 4 logo variants (color + mono + favicon), 6–9 moodboard tiles, extracts palette + type pairings, writes `brand-guidelines.md`.
- **Hard rule:** if Higgsfield MCP isn't available, stop and tell the user — no fallbacks.
- **Delegates to:** `agents/visual-generator.md`, reads `skills/higgsfield-recipes/`.

### `skills/saas-brand-approval/SKILL.md`
- **Triggers on:** any attempt to generate the landing page; phrases like "approve", "looks good", `/approve-brand`; any landing-related intent before approval exists.
- **Does:** reads/writes `brands/<slug>/approval.json`. If not approved, **refuses to start the landing page** and explains why. This is the gate.
- **No agent delegation** — runs inline; it's a guardrail skill.

### `skills/saas-landing-builder/SKILL.md`
- **Triggers on:** approval exists; phrases like "build the landing page", "make the site", `/build-landing`.
- **Does:** scaffolds `sites/<slug>/` from `templates/landing/`, generates copy from `brand.json` + `saas-context.json`, requests Higgsfield motion assets (hero loop, feature micro-loops, animated logo reveal), wires Framer Motion entrance animations, ensures **waitlist is at the bottom and submits to the configured backend**.
- **Hard rule:** the waitlist component cannot be omitted.
- **Delegates to:** `agents/landing-builder.md`, `agents/copy-writer.md`, reads `skills/higgsfield-recipes/` + `skills/saas-waitlist-backend/`.

### `skills/higgsfield-recipes/SKILL.md` (shared library skill)
- **Triggers on:** any Higgsfield MCP call from the other skills.
- **Does:** holds prompt patterns for logo gen, moodboard tiles, motion loops, animated logo reveals. Single source of truth for "how we talk to Higgsfield."

### `skills/saas-waitlist-backend/SKILL.md` (shared library skill)
- **Triggers on:** waitlist wiring during landing build.
- **Does:** picks adapter — local JSON (default), Supabase (if `SUPABASE_URL`/`SUPABASE_ANON_KEY` set), Resend, or Loops — and writes the matching server action / API route into the generated site.

### Skill ↔ Agent ↔ Command relationship

| Skill | Auto-trigger | Explicit command(s) | Subagent it delegates to |
|---|---|---|---|
| `saas-brand-intake` | First-chat / brand intent | `/new-brand` | `brand-intake` |
| `saas-visual-generator` | After intake / regen intent | `/generate-visuals`, `/regen-logo`, `/regen-moodboard` | `visual-generator` |
| `saas-brand-approval` | Any landing intent + on `/approve-brand` | `/approve-brand` | — (inline guardrail) |
| `saas-landing-builder` | After approval / build intent | `/build-landing` | `landing-builder`, `copy-writer` |
| `higgsfield-recipes` | Used by 2 + 4 | — | — |
| `saas-waitlist-backend` | Used by 4 | — | — |

---

## Step 1 — Brand Intake (skill detail)

Question clusters (asked one cluster per turn via `AskUserQuestion`, never all 20 at once):

**1a. Brand Basics** — name + slug, one-line pitch, tagline (optional), ICP (role/size/industry), tone (3 adjectives + 1 anti).
**1b. SaaS Context** — category, JTBD, pricing model, competitors, stage, distribution wedge.
**1c. Visual Direction** — mood keywords, color anchors, logo type, brands admired.

**Outputs:** `brands/<slug>/brand.json`, `saas-context.json`. Both schema-validated.

---

## Step 2 — Higgsfield Visual Generation (skill detail)

1. **Logo variants** — 4 variants, each in full-color, monochrome, and favicon crop. `assets/logo/v1..v4/`.
2. **Moodboard** — 6–9 tiles spanning hero textures, product UI vibe, photography style, type pairing examples.
3. **Palette + type extraction** — 5-color palette + 2 type pairings.
4. **`brand-guidelines.md`** — lockups, palette, typography, voice/tone do/don't, visual personality paragraph.

End of step replies: *"Review `brands/<slug>/brand-guidelines.md`. Reply `/approve-brand` to continue or tell me what to change."*

---

## Step 3 — Approval Gate (skill detail)

- `saas-brand-approval` is consulted **on every entry into any landing work**.
- `/approve-brand` writes `{ approved: true, approvedAt, notes }` to `approval.json`.
- Change requests loop back into Step 2 with **targeted regeneration** (one logo variant, one moodboard tile), not a full redo, unless the user says "redo all".

---

## Step 4 — Landing Page Generation (skill detail)

**Stack:** Next.js (App Router) + TypeScript + Tailwind + Framer Motion. Higgsfield motion assets for things CSS can't do.

**Sections (always, in this order):**
1. Nav — logo + single CTA scrolling to waitlist
2. Hero — headline, sub, primary CTA, Higgsfield-generated background motion / product vignette
3. Problem / Promise — 1 sentence each
4. How it works — 3 steps with small animated illustrations
5. Features — 3–6 cards with scroll-triggered reveals
6. Social proof slot — logos / testimonials (or "coming soon")
7. Pricing teaser — "Pricing at launch — join waitlist for founding pricing"
8. FAQ — 4–6 SaaS-relevant Qs
9. **Waitlist** — bottom of page, always; backend chosen by `saas-waitlist-backend`

**Animation rules:** entrance + stagger; one Higgsfield hero motion piece; respect `prefers-reduced-motion`; deterministic / seek-safe.

**Output:** `sites/<slug>/` runnable with `bun dev`.

---

## Higgsfield MCP — Integration Points

Centralized in `skills/higgsfield-recipes/`. Used by `saas-visual-generator` and `saas-landing-builder`.

| Step | Asset | Higgsfield capability |
|------|-------|-----------------------|
| 2 | Logo variants | image gen (prompt built from `brand.json`) |
| 2 | Moodboard tiles | image gen (mood keywords + style refs) |
| 4 | Hero background motion | video/motion gen |
| 4 | Feature micro-animations | short loop gen |
| 4 | Animated logo reveal | logo → motion |

If Higgsfield MCP is unavailable, **stop and tell the user**. No silent fallback.

---

## `CLAUDE.md` — Operating Manual (loaded by plugin)

Core rules:

1. **Default stance is agentic.** On new chat with no `brands/<slug>/`, let `saas-brand-intake` fire automatically.
2. **One step at a time.** Never skip the approval gate (`saas-brand-approval` enforces).
3. **SaaS specialization is mandatory.** `saas-context.json` must exist before any copy is written.
4. **Higgsfield MCP is the only visual generator.**
5. **Waitlist is non-negotiable.** Every generated landing page MUST end with `<Waitlist />`.
6. **Write to disk, not just chat.** Brand data, guidelines, and approval state live in files.
7. **Ask in clusters via `AskUserQuestion`, not single-question pings.**
8. **Targeted regeneration by default.** Full redo only on explicit user ask.

---

## Slash Commands

| Command | Purpose | Skill it nudges |
|---------|---------|-----------------|
| `/new-brand <name>` | Force-start Step 1 | `saas-brand-intake` |
| `/generate-visuals` | Re-run Step 2 | `saas-visual-generator` |
| `/regen-logo <variant>` | Targeted logo regen | `saas-visual-generator` |
| `/regen-moodboard <slot>` | Targeted moodboard regen | `saas-visual-generator` |
| `/approve-brand` | Unlock Step 4 | `saas-brand-approval` |
| `/build-landing` | Start Step 4 | `saas-landing-builder` |

---

## Hooks

- `hooks/session-start.json` — `SessionStart` hook that:
  - lists existing brands under `brands/` and their approval status, or
  - prompts: *"No brand yet — say the word and I'll start brand intake."*

(Optional later) `UserPromptSubmit` hook that auto-routes "I have a SaaS idea…" style prompts straight into `saas-brand-intake`.

---

## Build Order (milestones)

1. **M1 — Plugin skeleton**
   - `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`
   - `CLAUDE.md`, `docs/flow.md`, `docs/higgsfield-usage.md`
   - `.gitignore` for `brands/` and `sites/`
   - JSON schemas in `templates/`
2. **M2 — Skills scaffolding**
   - Create all 6 `SKILL.md` files with descriptions that auto-activate correctly
   - Validate skill descriptions against intended triggers
3. **M3 — Brand intake**
   - `skills/saas-brand-intake/` + `agents/brand-intake.md` + `/new-brand`
   - Writes `brand.json` + `saas-context.json`
4. **M4 — Higgsfield visual pipeline**
   - `skills/saas-visual-generator/` + `skills/higgsfield-recipes/` + `agents/visual-generator.md`
   - `/generate-visuals`, `/regen-logo`, `/regen-moodboard`
5. **M5 — Approval gate**
   - `skills/saas-brand-approval/` + `/approve-brand` + enforcement in downstream skills
6. **M6 — Landing template & waitlist adapters**
   - `templates/landing/` (Next.js + Tailwind + Framer Motion)
   - `skills/saas-waitlist-backend/` with local-JSON / Supabase / Resend adapters
7. **M7 — Landing builder**
   - `skills/saas-landing-builder/` + `agents/landing-builder.md` + `agents/copy-writer.md` + `/build-landing`
8. **M8 — Hooks & polish**
   - `SessionStart` hook
   - a11y, `prefers-reduced-motion`, Lighthouse pass
9. **M9 — Plugin packaging**
   - Test `claude plugin install ./` flow
   - Publish marketplace entry; write `README.md` with one-liner install
   - Smoke test on a clean target project

---

## Open Questions (answer before M1)

1. **Plugin name** — `saas-marketing-validation` ok, or something punchier (e.g. `vibe-validate`, `saas-launchpad`)?
2. **Waitlist backend default** — recommend Supabase (already in MCP toolbelt), fallback local JSON.
3. **Git policy** — recommend gitignoring `brands/` and `sites/`; commit only `brand-guidelines.md` per brand if user wants traceability.
4. **Multi-brand per project** — recommend yes (`brands/<slug>/` already supports it).
5. **Deploy target for `sites/<slug>/`** — recommend Vercel with auto-generated `vercel.json`.
6. **Marketplace home** — own marketplace (`potenlab-marketplace`) or submit to a community marketplace?
