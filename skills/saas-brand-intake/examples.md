# Brand Intake — Examples

## Example 1 — Dev tool, PLG, pre-launch

**`brand.json`**
```json
{
  "name": "Tideline",
  "slug": "tideline",
  "pitch": "Realtime database observability for Postgres teams shipping fast",
  "tagline": "See every query before it sees production",
  "icp": {
    "role": "Backend engineering lead",
    "companySize": "11-50",
    "industry": "B2B SaaS"
  },
  "tone": {
    "adjectives": ["calm", "technical", "precise"],
    "antiAdjective": "salesy"
  },
  "visual": {
    "mood": ["technical", "calm", "spatial"],
    "colors": {
      "preference": "cool",
      "anchors": ["#0B1220", "#2DD4BF"]
    },
    "logoType": "icon-wordmark",
    "inspirations": ["linear.app", "planetscale.com", "vercel.com"]
  },
  "createdAt": "2026-05-19T10:38:00Z"
}
```

**`saas-context.json`**
```json
{
  "category": "dev-tools",
  "jtbd": "Catch slow or unsafe Postgres queries before they reach production traffic",
  "pricingModel": "usage-based",
  "competitors": [
    { "name": "PgAnalyze", "url": "https://pganalyze.com" },
    { "name": "Datadog DB", "url": "https://datadoghq.com" }
  ],
  "stage": "pre-launch-waitlist",
  "wedge": "plg-self-serve",
  "differentiator": "Inline preview of every migration's query-plan delta in the PR",
  "createdAt": "2026-05-19T10:38:00Z"
}
```

## Example 2 — Vertical SaaS, sales-led, private beta

**`brand.json`** (excerpt)
```json
{
  "name": "Pulseboard Clinical",
  "slug": "pulseboard-clinical",
  "pitch": "Notion for clinical trial coordination — every protocol, site, and CRF in one workspace",
  "icp": {
    "role": "Clinical Operations Lead",
    "companySize": "201-1000",
    "industry": "Biotech / CRO"
  },
  "tone": {
    "adjectives": ["trustworthy", "precise", "human"],
    "antiAdjective": "cold"
  },
  "visual": {
    "mood": ["clinical", "warm", "spacious"],
    "colors": { "preference": "muted", "anchors": ["#1B3A4B", "#E8E4D9"] },
    "logoType": "wordmark",
    "inspirations": ["notion.so", "epic.com"]
  }
}
```

**`saas-context.json`** (excerpt)
```json
{
  "category": "vertical-saas",
  "jtbd": "Reduce protocol-deviation rate by giving site coordinators one source of truth",
  "pricingModel": "enterprise",
  "stage": "private-beta",
  "wedge": "sales-led",
  "differentiator": "First clinical-trial tool with native LLM-checked CRF intake"
}
```

## Slug derivation rules

- Lowercase, ASCII only.
- Replace spaces and underscores with `-`.
- Strip everything that isn't `[a-z0-9-]`.
- Collapse repeat dashes; trim leading/trailing dashes.
- If collision, suggest `<slug>-2`, `<slug>-3`, etc.
