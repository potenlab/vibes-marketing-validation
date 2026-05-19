---
description: Approve the brand and unlock landing-page generation
---

Mark the active brand as approved so `saas-landing-builder` can run.

Steps:
1. Locate active brand.
2. Verify `brand.json`, `saas-context.json`, `brand-guidelines.md`, and at least one logo variant exist. If any are missing, refuse and tell the user what's missing.
3. Ask the user (via `AskUserQuestion`) to pick the primary logo variant (`v1`..`v4`) if not already chosen.
4. Show a one-screen recap: name, slug, tone trio, palette, chosen primary logo path, moodboard tile count.
5. Confirm approval via `AskUserQuestion` with options: **Approve**, **Hold — I want changes**, **Cancel**.
6. On approve:
   - Write `brands/<slug>/approval.json` with `{ approved: true, approvedAt: <iso>, primaryLogo: "<vN>", history: [...] }`.
   - Reply: *"Brand approved. Run `/build-landing` to generate the landing page."*
7. On hold:
   - Set `approved: false` (or update the existing file's `approved` to false) and append a history entry.
   - Route back to `saas-visual-generator` for the change the user described.
8. On cancel:
   - Don't change `approval.json`. Just exit.

Hard rule: this command is the gate. Even if the user later types `/build-landing` without approval, the landing builder must refuse.
