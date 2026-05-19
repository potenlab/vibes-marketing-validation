# Brand Intake — Question Payloads

Use `AskUserQuestion` with these clusters. Headers are ≤12 chars.

## Cluster 1 — Brand Basics

```jsonc
{
  "questions": [
    {
      "question": "What's the brand or product name?",
      "header": "Name",
      "options": [
        { "label": "I'll type it", "description": "Free text — I'll generate the slug for you" }
      ],
      "multiSelect": false
    },
    {
      "question": "What's the one-line pitch? Format: 'X for Y that does Z'.",
      "header": "Pitch",
      "options": [
        { "label": "I'll type it", "description": "Be specific — replace X, Y, Z with real words" }
      ],
      "multiSelect": false
    },
    {
      "question": "Who is the primary user? (role + company size + industry)",
      "header": "ICP",
      "options": [
        { "label": "Founder / solo", "description": "Solo or 1–10 person teams" },
        { "label": "Engineering lead at 11–200", "description": "Mid-size, technical buyer" },
        { "label": "Ops / RevOps at 51–1000", "description": "Mid-market ops persona" },
        { "label": "Enterprise (1000+)", "description": "Large org buyer" }
      ],
      "multiSelect": false
    },
    {
      "question": "Tone — 3 adjectives + 1 anti-adjective (what we are NOT).",
      "header": "Tone",
      "options": [
        { "label": "Calm / technical / optimistic — not 'corporate'", "description": "Linear, Vercel-ish" },
        { "label": "Bold / direct / playful — not 'sterile'", "description": "Stripe-with-edge" },
        { "label": "Warm / human / grounded — not 'hypey'", "description": "Notion-like" },
        { "label": "I'll write my own", "description": "Free text" }
      ],
      "multiSelect": false
    }
  ]
}
```

## Cluster 2 — SaaS Context

```jsonc
{
  "questions": [
    {
      "question": "SaaS category?",
      "header": "Category",
      "options": [
        { "label": "Dev tools", "description": "IDE, infra, dx" },
        { "label": "Vertical SaaS", "description": "Industry-specific" },
        { "label": "AI app / agent", "description": "LLM-powered product" },
        { "label": "Analytics / data", "description": "Dashboards, observability, BI" }
      ],
      "multiSelect": false
    },
    {
      "question": "Primary job-to-be-done?",
      "header": "JTBD",
      "options": [
        { "label": "I'll type it", "description": "One sentence; what the user hires this product to do" }
      ],
      "multiSelect": false
    },
    {
      "question": "Pricing model intent?",
      "header": "Pricing",
      "options": [
        { "label": "Freemium", "description": "Free tier + paid plans" },
        { "label": "Free trial", "description": "Time-limited trial → paid" },
        { "label": "Usage-based", "description": "Pay per unit/credits" },
        { "label": "Seat-based", "description": "Per-user pricing" }
      ],
      "multiSelect": false
    },
    {
      "question": "Stage + distribution wedge?",
      "header": "Go-to-mkt",
      "options": [
        { "label": "Pre-launch waitlist · PLG", "description": "Self-serve, building demand" },
        { "label": "Private beta · Community", "description": "Invite-only, niche-led" },
        { "label": "Public beta · Content", "description": "SEO/content-led acquisition" },
        { "label": "Pre-launch · Sales-led", "description": "Enterprise pipeline first" }
      ],
      "multiSelect": false
    }
  ]
}
```

## Cluster 3 — Visual Direction

```jsonc
{
  "questions": [
    {
      "question": "Mood keywords (2–5 words)?",
      "header": "Mood",
      "options": [
        { "label": "Calm / technical / optimistic", "description": "Linear, Vercel" },
        { "label": "Bold / vivid / energetic", "description": "Stripe, Framer" },
        { "label": "Warm / human / soft", "description": "Notion, Loom" },
        { "label": "Dark / cinematic / premium", "description": "Arc, Rewind" }
      ],
      "multiSelect": false
    },
    {
      "question": "Color preference?",
      "header": "Colors",
      "options": [
        { "label": "Cool (blues, greens, grays)", "description": "Calm, technical" },
        { "label": "Warm (oranges, reds, yellows)", "description": "Energetic, human" },
        { "label": "Mono + one accent", "description": "Minimal, focused" },
        { "label": "Vivid / multi-color", "description": "Playful, distinctive" }
      ],
      "multiSelect": false
    },
    {
      "question": "Logo type?",
      "header": "Logo type",
      "options": [
        { "label": "Wordmark", "description": "Just the name, typographic — e.g. Stripe, Vercel" },
        { "label": "Lettermark", "description": "Single letter / monogram — e.g. Pinterest 'P'" },
        { "label": "Icon + wordmark", "description": "Mark next to the name — e.g. Linear" },
        { "label": "Abstract mark", "description": "Standalone symbol — e.g. Airbnb" }
      ],
      "multiSelect": false
    },
    {
      "question": "Any brands you admire visually? (free text, URLs ok)",
      "header": "Inspos",
      "options": [
        { "label": "I'll list a few", "description": "Free text" },
        { "label": "Pick for me", "description": "I'll choose 2–3 based on your tone + mood" }
      ],
      "multiSelect": false
    }
  ]
}
```

## Notes for the agent

- Headers must stay under 12 characters.
- Options should be 2–4 per question; the "Other" choice is auto-added by the runtime.
- If the user has already volunteered an answer in chat (e.g. they said the brand name in their first message), skip that question.
- Don't paste these payloads back into chat — they're for your `AskUserQuestion` call, not user-visible text.
