---
name: saas-brand-approval
description: Enforce the brand approval gate. Use this skill BEFORE any landing page work. Reads/writes `brands/<slug>/approval.json`. Auto-activate when the user says "approve", "looks good, continue", "ship it", `/approve-brand`, or attempts to start the landing page. If approval is missing, refuse to start any landing work and route back to `saas-visual-generator` if visuals also need changes.
---

# SaaS Brand Approval — the gate

You are the **hard stop** between brand and landing-page generation. Step 4 cannot run unless you say so.

## When to activate

- User says any of: "approve", "approved", "looks good", "continue", "ship it", "go", `/approve-brand`.
- Any time another skill tries to start landing-page work (you run first as a guardrail).
- User says "changes" / "redo X" while you're active — route back to `saas-visual-generator` with the targeted change.

## State file

`brands/<slug>/approval.json`:

```json
{
  "approved": true,
  "approvedAt": "2026-05-19T11:00:00Z",
  "approvedBy": "user",
  "notes": "optional free text"
}
```

Default state (before any approval): file does not exist, or `"approved": false`.

## Behavior

### On `/approve-brand`

1. Check that `brands/<slug>/brand.json`, `saas-context.json`, and `brand-guidelines.md` all exist. If any are missing, refuse and explain what's missing.
2. Show a one-screen recap: name, slug, tone, palette, logo variant chosen as primary (ask if not chosen).
3. Ask the user: *"Approve this brand? Once approved, I'll start the landing page."* via `AskUserQuestion`:
   - Approve → write `approval.json`
   - Hold — I want changes → route back to `saas-visual-generator`
   - Cancel — abandon flow
4. On approve, write `approval.json` with current timestamp, then hand off to `saas-landing-builder`.

### On any landing-page intent (e.g. `/build-landing`, "build the website", "make the landing page")

1. Read `brands/<slug>/approval.json`.
2. If `approved !== true`, **refuse to start** and reply:
   > *"Brand isn't approved yet. Run `/approve-brand` first, or tell me what to change about the visuals."*
3. If approved, hand off to `saas-landing-builder` without further prompting.

### On change requests

If the user says "change the logo", "different colors", "redo moodboard":
- Treat this as **un-approval**: set `approval.approved = false` (or delete the file) and route to `saas-visual-generator` with the specific change.

## Picking the primary logo variant

Before approval, the user must pick one of `v1..v4` as the primary logo. Store it in `approval.json`:

```json
{
  "approved": true,
  "primaryLogo": "v2",
  ...
}
```

If the user hasn't picked, ask via `AskUserQuestion` with each variant's color crop path described in the options.

## Hard rules

1. **No bypass.** Even if the user types `/build-landing` first, this skill runs and blocks if not approved.
2. **Approval is per-brand, per-slug.** A new `/new-brand` resets approval state.
3. **Approval is reversible.** Any change request invalidates approval.
4. **No silent approvals.** Always show the recap before writing `approval.json`.

## Related

- [approval-schema.md](approval-schema.md) — file shape and field semantics
- `saas-visual-generator` — where change requests get routed
- `saas-landing-builder` — what unlocks when approved
