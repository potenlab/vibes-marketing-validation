---
description: Approve the brand and unlock landing-page generation
---

Mark the active brand as approved so `saas-landing-builder` can run.

By this point, the primary logo was already picked during step 2 and stored in `approval.json.primaryLogo`. This command flips `approved` from `false` to `true` after a final recap.

Steps:
1. Locate active brand.
2. Verify all of these exist:
   - `brand.json`, `saas-context.json`
   - `brand-guidelines.md` AND `brand-guidelines.pdf` (PDF is the shipping deliverable)
   - `approval.json.primaryLogo` set
   - `brands/<slug>/assets/logo/<primary>/{color,mono,favicon}.png`
   - `brands/<slug>/assets/moodboard/01..09-*.png` (9 tiles)
   If any are missing, refuse and tell the user what's missing.
3. Show a one-screen recap: name, slug, tone trio, palette, picked primary logo path, identity board tile count, PDF path + size.
4. Confirm approval via `AskUserQuestion` with options: **Approve**, **Hold — I want changes**, **Cancel**.
5. On approve:
   - Update `brands/<slug>/approval.json` → `approved: true`, set `approvedAt`, append a history entry.
   - Reply: *"Brand approved. Run `/build-landing` to generate the landing page."*
6. On hold:
   - Keep `approved: false`, append a history entry with the user's reason.
   - Route back to `saas-visual-generator` for the change the user described (targeted regen by default — `/regen-logo <v>`, `/regen-moodboard <NN>`, or "switch primary to v<n>").
7. On cancel:
   - Don't change `approval.json`. Just exit.

Hard rule: this command is the gate. Even if the user later types `/build-landing` without `approved: true`, the landing builder must refuse.
