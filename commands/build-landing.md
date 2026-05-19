---
description: Build the Next.js landing page (requires approved brand)
---

Build the SaaS landing page for the approved brand.

Steps:
1. Locate active brand.
2. Verify `brands/<slug>/approval.json.approved === true`. If false or missing, refuse and route to `/approve-brand`.
3. Verify `brand.json`, `saas-context.json`, `brand-guidelines.md`, and the approved primary logo exist.
4. Activate the `saas-landing-builder` skill and delegate to the `landing-builder` subagent (heavy work).
5. The subagent will:
   - Generate `sites/<slug>/` fresh per `templates/landing/STRUCTURE.md` (file-tree spec, no copying)
   - Generate Higgsfield motion assets (hero loop, logo reveal, feature micro-loops)
   - Use `copy-writer` subagent for all page strings
   - Write components per `skills/saas-landing-builder/section-recipes.md`
   - Wire the waitlist backend via `saas-waitlist-backend`
   - Run `bun install` + `bun run build`
6. Report success: path to site + run command (`cd sites/<slug> && bun dev`).

Hard rules:
- `<Waitlist />` must be present at the bottom of `<main>`. Always.
- Higgsfield MCP is the only motion source.
- Honor `prefers-reduced-motion` in every animated component.
- Don't ship a broken build — fix issues before reporting done.
