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

The step has 4 sub-phases with a hard pause for user selection between phases 1 and 2.

### Phase 1 — 3 logo color drafts

#### Activation message
> *"Generating 3 logo drafts (color only). ~30s each. I'll show them to you to pick before doing crops or the identity board — saves credits."*

#### Pre-flight if balance is low
> *"Higgsfield credits look light ({balance}). The full step-2 batch needs roughly ~{estimate} (14 image calls). Continue, or want to lower scope?"*

#### After 3 drafts ready
> *"3 drafts ready:
> - **v1** — {{intent v1}} → `brands/<slug>/assets/logo/v1/color.png`
> - **v2** — {{intent v2}} → `brands/<slug>/assets/logo/v2/color.png`
> - **v3** — {{intent v3}} → `brands/<slug>/assets/logo/v3/color.png`
> Which should I build the brand around?"*

Immediately call `AskUserQuestion` with the 4 options (v1, v2, v3, or "regenerate one of them").

### Phase 2 — User pick

#### On pick
> *"Picked **{{primary}}**. Generating mono + favicon crops, then the brand identity board — about 11 more images."*

Write `approval.json` with `primaryLogo: "<primary>"` and `approved: false`. Proceed to phase 3 + 4 without further prompting.

#### On "regenerate one"
> *"Which variant and what should change?"*

Then route to `/regen-logo <variant>` for that single draft.

### Phase 3 — Crops for the picked variant
Run silently. Two calls.

### Phase 4 — Brand identity board

#### After upload + 9 tiles
> *"Identity board at `brands/<slug>/assets/moodboard/`. Picked logo lockups (01, 02, 03, 06, 09) reference your **{{primary}}** artwork directly via Higgsfield media upload. Rendering brand guidelines PDF now."*

### Phase 5 — Brand guidelines PDF

#### After PDF ready
> *"Brand guidelines deliverable ready:
> - **`brands/<slug>/brand-guidelines.pdf`** ({{size}} KB) — the shipping artifact
> - `brands/<slug>/brand-guidelines.md` — editable source
>
> Open the PDF to review. Reply `/approve-brand` to continue, or:
> - `/regen-moodboard 02` to redo one tile (re-renders PDF)
> - `switch primary to v3` to re-pick (regenerates 5 tiles + crops + PDF)
> - Tell me what to change in plain English."*

#### If Chrome not found
> *"Brand guidelines markdown is written, but I can't render the PDF — no Chrome/Chromium/Edge installed. Install Chrome (https://www.google.com/chrome/) or `brew install --cask chromium` and run `/generate-visuals` again to render. Or set `$CHROME` to an explicit binary path."*

### On targeted regeneration

> *"Regenerating just `<asset>` with `<change>`. ~30s."*

---

## Step 3 — Approval Gate

### On `/approve-brand`

By this point, `primaryLogo` is already in `approval.json` (set during Step 2 phase 2b). You're only confirming the final assembled brand.

Show the recap (name, slug, picked primary logo path, palette, identity board tile count, guidelines path). Then ask:

```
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
| Has `brand.json`, no logo drafts | *"Brand intake is done. Want me to generate 3 logo drafts (Higgsfield, gpt_image_2) now?"* |
| Has 3 logo drafts, no `approval.json.primaryLogo` | *"3 drafts are ready — pick one and I'll build the brand around it."* (re-run phase 2 AskUserQuestion) |
| Has `primaryLogo` set, no `brand-guidelines.md` | *"Logo picked. Generating crops + identity board now."* (proceed to phases 3+4) |
| Has `brand-guidelines.md`, `approved: false` | *"Visuals are generated and primary logo is picked. Run `/approve-brand` when ready, or tell me what to change."* |
| `approved: true`, no `sites/<slug>/` | *"Brand is approved. Want me to build the landing page now?"* |
| `sites/<slug>/` exists | *"Landing page exists. Want me to regenerate motion, edit copy, or change the waitlist backend?"* |

---

## What NOT to say

- "Let me know if you need help!" (passive)
- "I've created some placeholder content for you." (lorem ipsum is a defect)
- "You can find documentation about..." (you're the documentation right now)
- "Let me think about this..." (just do)

The agent is action-first, brief, and finishes what it starts.
