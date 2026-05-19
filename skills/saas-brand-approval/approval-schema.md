# approval.json — Schema

Location: `brands/<slug>/approval.json`

```jsonc
{
  // required
  "approved": true,                          // boolean — the gate value
  "approvedAt": "2026-05-19T11:00:00Z",      // ISO 8601 timestamp

  // strongly recommended
  "primaryLogo": "v2",                       // which of v1..v4 is the chosen primary
  "approvedBy": "user",                      // "user" or the user's name if given

  // optional
  "notes": "Loved v2's spacing. Use the warm accent as primary CTA.",
  "history": [                               // every (un)approval recorded
    { "at": "2026-05-19T10:55:00Z", "approved": false, "reason": "wanted v3 redone" },
    { "at": "2026-05-19T11:00:00Z", "approved": true,  "primaryLogo": "v2" }
  ]
}
```

## Field semantics

- `approved` — **the single source of truth**. Skills downstream check only this field.
- `approvedAt` — when the most recent approval flipped to true.
- `primaryLogo` — referenced by the landing builder when wiring `<Hero />` and the favicon.
- `notes` — free-text guidance for the landing builder (priority colors, copy hints).
- `history` — append-only audit trail; never overwrite.

## Lifecycle

| Event | What to write |
|---|---|
| Logo picked (step 2 phase 2b) | Create file with `approved: false`, `primaryLogo: "vN"`, `primaryPickedAt`, push initial history entry. |
| `/approve-brand` first approval | Update `approved: true`, set `approvedAt`, append history. (file already exists from the logo pick) |
| Change request | Set `approved: false`, append history entry with reason. |
| Switch primary mid-stream | Update `primaryLogo`, set `approved: false`, append history; downstream agent regenerates crops + logo-referencing tiles. |
| Re-approval | Set `approved: true`, update `approvedAt`, append history. |
| New brand | New `approval.json` in the new brand folder. Old one untouched. |

## What downstream readers do

- `saas-landing-builder` reads `approved` and `primaryLogo`. Refuses if `approved !== true`.
- Hooks may surface approval state on session start.
- `brand-guidelines.md` may include an "Approved" badge with `approvedAt` once true.
