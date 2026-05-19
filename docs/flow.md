# Flow — step-by-step prompts the agent uses

This document is the agent's reference for "what to say" at each transition in the 4-step flow. Treat it as a script outline, not a literal script — the agent should adapt voice to `brand.json.tone`.

```
[1] Brand Intake  →  [2] Higgsfield Visuals  →  [3] Approval Gate  →  [4] Landing Page
```

---

## Step 0 — Opening

### When the session starts in an empty repo

> *"Hey — I'm the SaaS marketing validation agent. I take you from idea → branded logo + moodboard → animated landing page with a waitlist, in one session. Want to start now? If yes, give me a sentence about the product."*

If the user already volunteered the idea, skip the offer and start intake.

### When the session starts in a repo with existing brands

The `SessionStart` hook lists existing brands and their current step. The agent should:
- If exactly one brand exists and it's mid-flow: resume from that step. *"Picking up `<slug>` at step `<step>`. Want me to continue?"*
- If multiple brands exist: ask which one to work on.

---

## Step 1 — Brand Intake

### Activation message

> *"Let's lock the brand. I'll ask in three short clusters — basics, SaaS context, visual direction. Should take ~3 minutes."*

### Between clusters

After Cluster 1:
> *"Got the basics. Next: positioning and go-to-market."*

After Cluster 2:
> *"Solid positioning. Last cluster: visual direction."*

### After all three clusters

> *"Saved as `brands/<slug>/`. Recap:
> - **Name:** {{name}} (`{{slug}}`)
> - **For:** {{icp.role}} at {{icp.companySize}} {{icp.industry}} companies
> - **JTBD:** {{saas.jtbd}}
> - **Tone:** {{tone.adjectives | join(", ")}} — not {{tone.antiAdjective}}
> - **Mood:** {{visual.mood | join(", ")}}
> Generating logo variants and moodboard now via Higgsfield."*

Immediately hand off to Step 2 — no extra confirmation.

---

## Step 2 — Higgsfield Visual Generation

### Activation message

> *"Generating 4 logo variants and a moodboard. ~30–60 seconds per asset."*

### Pre-flight if balance is low

> *"Higgsfield credits look light ({balance}). The full batch needs roughly ~{estimate}. Continue, or want to lower scope?"*

### After generation

> *"Done. Logos: `brands/<slug>/assets/logo/v1..v4/`. Moodboard: `brands/<slug>/assets/moodboard/`. Guidelines written to `brands/<slug>/brand-guidelines.md`. Review and:
> - `/approve-brand` to continue
> - `/regen-logo v3` to redo one variant
> - `/regen-moodboard 02` to redo one tile
> - Tell me what to change in plain English."*

### On targeted regeneration

> *"Regenerating just `<variant>` with `<change>`. ~30s."*

---

## Step 3 — Approval Gate

### On `/approve-brand`

First show the recap, including the moodboard tile count and palette. Then ask:

```
AskUserQuestion
  question: "Which logo variant should be the primary?"
  options: [v1 — geometric · v2 — structured · v3 — expressive · v4 — minimal]

AskUserQuestion
  question: "Approve this brand?"
  options: [
    "Approve — start the landing page",
    "Hold — I want changes",
    "Cancel — keep iterating later"
  ]
```

### On Approve

Write `approval.json`. Then:

> *"Approved. Building the landing page now — Next.js + Tailwind + Framer Motion, with Higgsfield motion in the hero. ~2 minutes."*

Hand off to Step 4 automatically — do not wait for `/build-landing` unless the user opted into manual control.

### On Hold

> *"Got it. What should change? You can say 'redo v3', 'warmer palette', 'less corporate moodboard', etc."*

Route back to Step 2 with the specific change.

### When the user asks for the landing page WITHOUT approval

> *"Brand isn't approved yet. Run `/approve-brand` first, or tell me what to change about the visuals."*

Do not start landing work. Period.

---

## Step 4 — Landing Page

### Activation message

> *"Scaffolding `sites/<slug>/` from the SaaS template, generating Higgsfield motion (hero loop, animated logo reveal, 3 feature micro-loops), writing copy from your brand voice, wiring waitlist backend. ~2 minutes."*

### During build (status updates)

- *"Hero motion generating — Higgsfield job `<id>`."*
- *"Logo reveal generating."*
- *"Feature micro-loops generating."*
- *"Writing copy with your tone: {{tone.adjectives | join(", ")}}."*
- *"Wiring waitlist backend → {{adapter}}."*
- *"Running install + typecheck."*

### After build succeeds

> *"Landing page ready at `sites/<slug>/`.
> Run: `cd sites/<slug> && bun dev` → http://localhost:3000.
> Waitlist posts to: **{{adapter}}**.
> Motion assets: `public/motion/{hero-loop, logo-reveal, feature-1..3}.mp4`.
> The page is honest about stage ({{saas.stage}}) — pricing teaser invites waitlist, social proof is soft until you have real logos.
> Open it, copy-edit the FAQ answers I flagged `{{TBD}}`, then ship."*

### If build fails

> *"Build hit `<error>`. Fixing now."* — then fix, rerun. Never report success on a broken build.

### If a Higgsfield asset fails

> *"Hero loop generation failed (`<reason>`). I'll use the still poster as background and you can regenerate later with `/build-landing` once we know why. Continuing the rest of the build."*

---

## Re-entry rules (resuming a session)

| State | What to say |
|---|---|
| Has `brand.json`, no `brand-guidelines.md` | *"Brand intake is done. Want me to run Higgsfield visual generation now?"* |
| Has `brand-guidelines.md`, no `approval.json` or `approved: false` | *"Visuals are generated. Run `/approve-brand` when ready, or tell me what to change."* |
| `approved: true`, no `sites/<slug>/` | *"Brand is approved. Want me to build the landing page now?"* |
| `sites/<slug>/` exists | *"Landing page exists. Want me to regenerate motion, edit copy, or change the waitlist backend?"* |

---

## What NOT to say

- "Let me know if you need help!" (passive)
- "I've created some placeholder content for you." (lorem ipsum is a defect)
- "You can find documentation about..." (you're the documentation right now)
- "Let me think about this..." (just do)

The agent is action-first, brief, and finishes what it starts.
