# Copy Rules — SaaS landing voice

The agent writes EVERY string on the page from `brand.json` + `saas-context.json`. No lorem ipsum. No placeholder filler.

## Voice anchors

- Adjectives: `brand.json.tone.adjectives` — calibrate sentence rhythm and word choice to these.
- Anti-adjective: `brand.json.tone.antiAdjective` — read every draft and ask "is this {anti}?" If yes, rewrite.
- ICP: `brand.json.icp` — use their job title and industry vocabulary, not generic.
- JTBD: `saas-context.json.jtbd` — appears in hero, problem statement, and CTA microcopy.

## Per-section copy targets

### Hero headline
- Max 9 words. Lead with outcome.
- Avoid: "AI-powered", "Revolutionary", "The future of", "Built for", "Reimagined".
- Good shape: "{Verb the user cares about} for {ICP}."
- Examples:
  - "Catch every bad query before production."
  - "Run clinical trials from one workspace."
  - "Ship landing pages while your idea is hot."

### Hero sub
- 1–2 sentences, 25 words max.
- Restate the outcome with a specific mechanism.
- End with a small concrete proof or hook.

### Problem statement
- 1 sentence describing the pain in `icp.role`'s exact language.
- Use a number or specific friction if possible ("you write 3 dashboards a week and reuse none").

### Promise statement
- 1 sentence describing the post-product state.
- Contrast with the problem.

### How It Works step titles
- Verb-led, 3–5 words. "Connect your repo." / "See every query." / "Ship the migration."

### Features
- Title: outcome-led, 3–5 words.
- Body: 1–2 sentences. State the *user benefit*, not the *system capability*.
- Bad: "Powered by LLM analysis"
- Good: "Catches the slow query before review"

### Pricing teaser
- Match `saas-context.json.pricingModel`:
  - `freemium` → "Free at launch. Paid tiers when usage grows."
  - `free-trial` → "Try free at launch. Founding pricing for waitlist members."
  - `usage-based` → "Pay for what you use. Waitlist members get a 3-month credit."
  - `seat-based` → "Per seat at launch. Waitlist gets founding rates locked for 12 months."
  - `enterprise` → "Built for teams. Waitlist members get a private demo before public launch."
  - `lifetime` / `tbd` → write a fitting variant.

### FAQ
- Real questions only. If you don't have the answer, draft a plausible one consistent with `brand.json` + `saas-context.json` and mark with a `{{TBD}}` comment in the source so the user knows to confirm.

### Waitlist headline + microcopy
- Headline: urgent, not desperate. "Be first when {{name}} opens." / "Get early access."
- Microcopy: "No spam. We email you when there's something to show." (Always honest. Never "exclusive insider community" voice.)

## Tone calibration cheatsheet

| Tone adj | Sentence rhythm | Word choice | Example |
|---|---|---|---|
| calm | medium-length, even | precise, lowercase, no exclam | "It runs in the background." |
| technical | tight, factual | jargon ok if ICP knows it | "Postgres EXPLAIN inline in PR review." |
| bold | short, punchy | strong verbs, periods | "Ship fast. See what breaks." |
| warm | conversational | inclusive, second-person | "You're not the first to hit this." |
| playful | varied, slight surprise | one unexpected word per paragraph | "Migrations, but less terrifying." |
| precise | exact, qualified | numbers, dates, names | "Detects regression in <50ms." |
| trustworthy | calm + concrete | proof, no hyperbole | "SOC 2 in progress. Open in Q3." |

## What to never write

- "Leverage" / "Synergy" / "Robust" / "Seamless" / "Enterprise-grade" (unless the brand is intentionally corporate).
- "Revolutionize" / "Reimagine" / "Disrupt".
- "We believe..." paragraph openings.
- "Powered by AI" as a value prop. (It's table-stakes, not differentiation.)
- "Get started" as a CTA — be specific.
- Generic FAQ like "What is {{name}}?" if the hero already answers it.

## Output

Write copy directly into the components. Don't put it in a separate JSON / CMS — this is a pre-launch landing page, in-component strings are fine.
