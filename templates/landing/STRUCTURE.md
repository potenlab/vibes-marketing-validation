# Landing Page — Structure Spec

This is the **file tree the agent generates** for `sites/<slug>/`. Not a copy-paste template — every file is written fresh per brand using `brand.json` + `saas-context.json` + `brand-guidelines.md` + the recipes in `skills/saas-landing-builder/`.

## Tree

```
sites/<slug>/
├── package.json                       # name = "<slug>-landing"; deps below
├── tsconfig.json                      # Next.js + paths { "@/*": ["./*"] }
├── next.config.mjs                    # reactStrictMode, optimizePackageImports: ["framer-motion"]
├── postcss.config.mjs                 # tailwindcss + autoprefixer
├── tailwind.config.ts                 # theme.extend.colors = brand palette
├── .env.local.example                 # adapter-specific env stubs
├── .gitignore                         # node_modules, .next, .data, .env*.local
├── README.md                          # how to run + waitlist backend notes
│
├── app/
│   ├── layout.tsx                     # next/font display + body, metadata (title, description, OpenGraph image = /motion/hero-poster.jpg, favicon)
│   ├── page.tsx                       # composes sections in FIXED order (below)
│   ├── globals.css                    # @tailwind + reduced-motion guard + .section / .cta-* utilities
│   └── api/
│       └── waitlist/
│           └── route.ts               # POST: validate email, rate-limit, call submit()
│
├── components/
│   ├── Nav.tsx                        # sticky, blurs after 80px scroll, plays logo-reveal.mp4 once
│   ├── Hero.tsx                       # fullscreen 100vh cinematic video (hero-loop.mp4 + hero-poster.jpg fallback); headline + sub + CTAs overlay
│   ├── ProblemPromise.tsx             # 2-col problem/promise
│   ├── HowItWorks.tsx                 # 3 numbered steps (id="how-it-works")
│   ├── Features.tsx                   # 3–6 cards, hover plays feature-N.mp4
│   ├── SocialProof.tsx                # logo grid or "coming soon" depending on stage
│   ├── PricingTeaser.tsx              # one card, copy per saas.pricingModel
│   ├── FAQ.tsx                        # 4–6 questions, Framer accordion
│   ├── Waitlist.tsx                   # MANDATORY (id="waitlist") — POST /api/waitlist
│   ├── Footer.tsx                     # minimal, links to #waitlist
│   └── motion/
│       └── Reveal.tsx                 # shared entrance helper, honors useReducedMotion()
│
├── lib/
│   └── waitlist.ts                    # adapter — local-JSON | supabase | resend | loops
│
└── public/
    ├── brand/
    │   ├── logo.png                   # = brands/<slug>/assets/logo/<primary>/color.png
    │   ├── favicon.png                # = brands/<slug>/assets/logo/<primary>/favicon.png
    │   └── moodboard/                 # optional, copied from brands/<slug>/assets/moodboard/
    └── motion/
        ├── hero-loop.mp4              # Higgsfield generate_video
        ├── hero-poster.jpg            # Higgsfield generate_image — fallback for reduced motion
        ├── logo-reveal.mp4            # Higgsfield generate_video (logo input via media_upload)
        ├── feature-1.mp4              # Higgsfield generate_video
        ├── feature-2.mp4              # Higgsfield generate_video
        └── feature-3.mp4              # Higgsfield generate_video
```

## Page composition (FIXED order)

`app/page.tsx` must render exactly:

```
<Nav />
<main>
  <Hero />
  <ProblemPromise />
  <HowItWorks />
  <Features />
  <SocialProof />
  <PricingTeaser />
  <FAQ />
  <Waitlist />     ← MANDATORY, second-to-last
</main>
<Footer />
```

Do not reorder. Do not omit. Do not insert anything between `<FAQ />` and `<Waitlist />`.

## Dependencies (package.json)

**Production**
- `next` ^15
- `react` ^18.3
- `react-dom` ^18.3
- `framer-motion` ^11.5
- (conditional, adapter-dependent) `@supabase/supabase-js` when Supabase adapter is chosen

**Dev**
- `typescript` ^5.5
- `@types/node`, `@types/react`, `@types/react-dom`
- `tailwindcss` ^3.4
- `postcss`, `autoprefixer`

## Scripts (package.json)

- `dev` → `next dev`
- `build` → `next build`
- `start` → `next start`
- `typecheck` → `tsc --noEmit`

## Tailwind theme injection

`tailwind.config.ts` `theme.extend.colors.brand` is filled from `brand-guidelines.md` palette:

- `brand.primary` — the dominant brand color
- `brand.accent` — the CTA / highlight color
- `brand.bg` — page background
- `brand.fg` — body text
- `brand.muted` — secondary text

`fontFamily.display` and `fontFamily.body` map to `--font-display` and `--font-body` CSS variables, loaded via `next/font` in `app/layout.tsx` per the brand-guidelines typography pairing.

## Reduced-motion contract

Every animated component must:
1. Call `useReducedMotion()` from `framer-motion`.
2. When true, skip entrance transforms (start at final state).
3. Replace `<video autoplay loop>` with the still poster image.

`globals.css` also has a `prefers-reduced-motion` media-query guard that zeroes animation/transition durations as a belt-and-suspenders fallback.

## Waitlist adapter

`lib/waitlist.ts` exports `submit(email: string, meta?: Record<string, unknown>): Promise<void>`. Implementation chosen per `skills/saas-waitlist-backend/adapters.md`:
- **local-json** (default) — writes `.data/waitlist.json`
- **supabase** — inserts into `waitlist_signups` table (also generates `supabase/migrations/0001_waitlist.sql`)
- **resend** — adds contact to `<slug>-waitlist` audience
- **loops** — creates contact with `source: "<slug>-landing"`

`app/api/waitlist/route.ts` is identical across adapters (rate-limit + validate + call `submit()`).

## What the agent does NOT do

- Does not copy any file from this directory verbatim. There are no source files here — only this spec.
- Does not skip the structure (e.g. inlining `<Waitlist />` into `<Hero />`). The file split exists so future edits are surgical.
- Does not add files outside this tree without an explicit user ask.
- Does not change the composition order in `app/page.tsx`.

## What the agent DOES do per build

1. Read this STRUCTURE.md.
2. Read `skills/saas-landing-builder/section-recipes.md` for what each component contains.
3. Read `skills/saas-landing-builder/animation-rules.md` for motion patterns.
4. Read `skills/saas-landing-builder/copy-rules.md` + use `copy-writer` subagent for all strings.
5. Read `skills/saas-waitlist-backend/adapters.md` for the chosen adapter code.
6. Read `skills/higgsfield-recipes/prompts.md` for motion/poster prompts.
7. Generate every file fresh, with content tailored to the brand.
8. Run `bun install && bun run build` to verify it compiles.
