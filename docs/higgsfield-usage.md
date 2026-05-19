# Higgsfield MCP — Usage Reference

This doc describes how the plugin uses the Higgsfield MCP. The canonical prompt patterns live in [`skills/higgsfield-recipes/prompts.md`](../skills/higgsfield-recipes/prompts.md). This page is the operational reference: setup, tools used, cost notes, troubleshooting.

## Setup

1. Install the CLI (optional, only if you want CLI use too):
   ```bash
   npm install -g @higgsfield/cli
   higgsfield auth login
   ```
2. Register the MCP server with Claude Code:
   ```bash
   claude mcp add --transport http higgsfield https://mcp.higgsfield.ai/mcp
   ```
3. In Claude Code, run `/mcp` and authenticate the `higgsfield` server (browser OAuth).
4. Verify:
   ```bash
   claude mcp list | grep higgsfield
   # should show: higgsfield: https://mcp.higgsfield.ai/mcp (HTTP) - ✓ Connected
   ```

## Tools the plugin uses

| Tool | Where it's called | Purpose |
|---|---|---|
| `mcp__higgsfield__balance` | Pre-flight in `visual-generator`, `landing-builder` | Avoid surprising the user with insufficient credits |
| `mcp__higgsfield__list_workspaces` / `select_workspace` | Pre-flight if multiple workspaces | Pick the right billing workspace |
| `mcp__higgsfield__models_explore` | Optional, before a batch | Discover available image/video models at runtime |
| `mcp__higgsfield__generate_image` | Logo variants + moodboard tiles + hero poster | Static visuals |
| `mcp__higgsfield__generate_video` | Hero loop, animated logo reveal, feature micro-loops | Motion assets |
| `mcp__higgsfield__media_upload` + `media_confirm` | Animated logo reveal (logo → motion) | Feed the approved logo as a video input |
| `mcp__higgsfield__job_status` + `job_display` | After every generation | Poll long jobs, surface user-facing URLs if needed |
| `mcp__higgsfield__show_generations` | Debugging | Inspect what we already generated this session |

## Default parameters per asset

| Asset | Aspect | Duration | Notes |
|---|---|---|---|
| Logo (color) | 1:1 | n/a | Vector-clean prompt language; light gray background |
| Logo (mono) | 1:1 | n/a | Same prompt + "single color, pure black on white" |
| Logo (favicon) | 1:1 | n/a | "Tight crop, 32×32 legible" |
| Moodboard tile | 4:3 or 3:2 | n/a | Cinematic, editorial; shared preamble across tiles |
| Hero loop | 16:9 | 6–10s | Loopable, no on-screen text, dimmable as background |
| Hero poster | 16:9 | n/a | Still frame matching the loop for `<video poster>` |
| Animated logo reveal | 1:1 or 16:9 | 2–3s | Subtle settle, no spin/bounce/particles |
| Feature micro-loop | 1:1 | 3–5s | Perfectly loopable, matches hero atmosphere |

## Saving outputs locally

The plugin always saves Higgsfield results to disk — never leaves them as URLs. The agents use:

```bash
curl -fsSL "<asset-url>" -o "<destination-path>"
```

Destinations:
- Brand assets → `brands/<slug>/assets/...`
- Site motion → `sites/<slug>/public/motion/...`

After saving, the agent verifies the file is non-empty (size check) before continuing.

## Cost discipline

- **Before any batch** of >4 images or >1 video, call `mcp__higgsfield__balance`.
- If credits are tight, surface to the user with a concrete estimate.
- Targeted regeneration (`/regen-logo`, `/regen-moodboard`) is preferred over full re-runs.

## Troubleshooting

### `! Needs authentication` in `claude mcp list`

Run `/mcp` in Claude Code, select `higgsfield`, follow the browser OAuth.

### Generation returns an empty / garbage image

1. Refine the prompt with one concrete reference (e.g. "for backend engineers running Postgres migrations").
2. Retry once.
3. If still bad, ask the user — don't burn credits silently.

### Video job stuck > 10 minutes

1. Call `mcp__higgsfield__job_display` and show the user the result link.
2. Ask whether to wait or move on.
3. If moving on, generate just a still poster as a fallback and surface the issue in the final report.

### Asset URL 404 when fetching with `curl`

The job's signed URL may have expired. Re-call `mcp__higgsfield__job_status` to get a fresh URL, then retry.

### MCP server returns 401 mid-session

Token may have expired. Tell the user to re-authenticate via `/mcp`. The plugin must NOT silently retry with a fallback image generator.

## What we never do with Higgsfield

- Generate copy or text content — Higgsfield is visual only; text comes from `copy-writer` agent.
- Generate UI screenshots — moodboard tiles imply UI vibe, but we don't fake real product screens.
- Auto-pick the user's workspace silently if multiple exist — ask once, remember the answer for the session.

## What we never do as fallback

- DALL·E, Midjourney, Stable Diffusion as substitutes.
- Hand-authored SVG logos.
- Stock images from the web.
- Lorem ipsum visuals (placeholder PNGs).

If Higgsfield is unavailable, the plugin stops and tells the user. That's the contract.
