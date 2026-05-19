---
description: Start a fresh SaaS brand intake interview
argument-hint: <brand-name>
---

Start the **brand intake flow** for a new SaaS brand.

The brand name (if given) is: `$ARGUMENTS`

Steps:
1. Derive a kebab-case slug from `$ARGUMENTS` (or ask if no name was given).
2. If `brands/<slug>/` already exists, ask whether to overwrite, create `<slug>-2`, or open the existing brand.
3. Activate the `saas-brand-intake` skill. Run the three question clusters (basics, SaaS context, visual direction) using `AskUserQuestion`.
4. Validate against `templates/brand.schema.json` and `templates/saas-context.schema.json`.
5. Write `brands/<slug>/brand.json` and `brands/<slug>/saas-context.json`.
6. Confirm in chat and immediately hand off to `saas-visual-generator` for Step 2.

Skip questions the user already answered in `$ARGUMENTS` or recent chat. Use 3–4 questions per `AskUserQuestion` call.
