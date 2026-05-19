# Waitlist Adapters — code stubs

These are reference implementations. Paste into `sites/<slug>/lib/waitlist.ts` and adapt to the chosen backend. The Route Handler in `app/api/waitlist/route.ts` is the same regardless of adapter.

## Route Handler (shared, all adapters)

```ts
// sites/<slug>/app/api/waitlist/route.ts
import { NextRequest, NextResponse } from "next/server";
import { submit } from "@/lib/waitlist";

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const BLOCKED = new Set(["example.com", "test.com", "invalid.com"]);

const bucket = new Map<string, { count: number; resetAt: number }>();
function rateLimit(ip: string) {
  const now = Date.now();
  const entry = bucket.get(ip) ?? { count: 0, resetAt: now + 60_000 };
  if (now > entry.resetAt) { entry.count = 0; entry.resetAt = now + 60_000; }
  entry.count++;
  bucket.set(ip, entry);
  return entry.count <= 5;
}

export async function POST(req: NextRequest) {
  const ip = req.headers.get("x-forwarded-for") ?? "local";
  if (!rateLimit(ip)) {
    return NextResponse.json({ ok: false, error: "rate_limited" }, { status: 429 });
  }

  const { email } = await req.json().catch(() => ({ email: "" }));
  if (typeof email !== "string" || !EMAIL_RE.test(email)) {
    return NextResponse.json({ ok: false, error: "invalid_email" }, { status: 400 });
  }
  const domain = email.split("@")[1]?.toLowerCase();
  if (!domain || BLOCKED.has(domain)) {
    return NextResponse.json({ ok: false, error: "blocked_domain" }, { status: 400 });
  }

  try {
    await submit(email);
    return NextResponse.json({ ok: true });
  } catch (err) {
    console.error("[waitlist] submit failed", { hash: hashEmail(email) });
    return NextResponse.json({ ok: false, error: "server_error" }, { status: 500 });
  }
}

function hashEmail(email: string) {
  let h = 0;
  for (let i = 0; i < email.length; i++) h = (h * 31 + email.charCodeAt(i)) | 0;
  return h.toString(16);
}
```

## Adapter 1 — Local JSON (default)

```ts
// sites/<slug>/lib/waitlist.ts
import fs from "node:fs/promises";
import path from "node:path";

const FILE = path.join(process.cwd(), ".data", "waitlist.json");

export async function submit(email: string, meta: Record<string, unknown> = {}) {
  await fs.mkdir(path.dirname(FILE), { recursive: true });
  const data = await readFile();
  if (data.signups.some(s => s.email === email)) return;
  data.signups.push({ email, createdAt: new Date().toISOString(), meta });
  await atomicWrite(data);
}

async function readFile() {
  try {
    const raw = await fs.readFile(FILE, "utf8");
    return JSON.parse(raw) as { signups: Array<{ email: string; createdAt: string; meta: Record<string, unknown> }> };
  } catch {
    return { signups: [] as Array<{ email: string; createdAt: string; meta: Record<string, unknown> }> };
  }
}

async function atomicWrite(data: unknown) {
  const tmp = FILE + ".tmp";
  await fs.writeFile(tmp, JSON.stringify(data, null, 2), "utf8");
  await fs.rename(tmp, FILE);
}
```

`.env.local.example`:
```
# Local JSON adapter — no env vars needed.
# Data is written to .data/waitlist.json (gitignored).
```

## Adapter 2 — Supabase

```ts
// sites/<slug>/lib/waitlist.ts
import { createClient } from "@supabase/supabase-js";

const url = process.env.SUPABASE_URL!;
const key = process.env.SUPABASE_ANON_KEY!;
const supabase = createClient(url, key);

const BRAND_SLUG = process.env.NEXT_PUBLIC_BRAND_SLUG ?? "default";

export async function submit(email: string, meta: Record<string, unknown> = {}) {
  const { error } = await supabase.from("waitlist_signups").insert({
    email,
    brand_slug: BRAND_SLUG,
    meta,
  });
  // 23505 = unique violation (duplicate email) — treat as success
  if (error && (error as { code?: string }).code !== "23505") throw error;
}
```

Migration SQL (`sites/<slug>/supabase/migrations/0001_waitlist.sql`):
```sql
create extension if not exists "uuid-ossp";

create table if not exists public.waitlist_signups (
  id uuid primary key default uuid_generate_v4(),
  email text not null unique,
  brand_slug text not null,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.waitlist_signups enable row level security;

create policy "anyone can insert"
  on public.waitlist_signups
  for insert
  with check (true);
```

`.env.local.example`:
```
SUPABASE_URL=
SUPABASE_ANON_KEY=
NEXT_PUBLIC_BRAND_SLUG=
```

## Adapter 3 — Resend Audiences

```ts
// sites/<slug>/lib/waitlist.ts
const API = "https://api.resend.com";
const KEY = process.env.RESEND_API_KEY!;
const AUDIENCE_NAME = `${process.env.NEXT_PUBLIC_BRAND_SLUG ?? "default"}-waitlist`;

let audienceId: string | null = null;

async function ensureAudience() {
  if (audienceId) return audienceId;
  const list = await fetch(`${API}/audiences`, { headers: { Authorization: `Bearer ${KEY}` } }).then(r => r.json());
  const existing = list?.data?.find((a: { name: string; id: string }) => a.name === AUDIENCE_NAME);
  if (existing) return (audienceId = existing.id);
  const created = await fetch(`${API}/audiences`, {
    method: "POST",
    headers: { Authorization: `Bearer ${KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({ name: AUDIENCE_NAME }),
  }).then(r => r.json());
  return (audienceId = created.id);
}

export async function submit(email: string) {
  const id = await ensureAudience();
  const res = await fetch(`${API}/audiences/${id}/contacts`, {
    method: "POST",
    headers: { Authorization: `Bearer ${KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({ email, unsubscribed: false }),
  });
  if (!res.ok && res.status !== 409) throw new Error(`resend_${res.status}`);
}
```

`.env.local.example`:
```
RESEND_API_KEY=
NEXT_PUBLIC_BRAND_SLUG=
```

## Adapter 4 — Loops

```ts
// sites/<slug>/lib/waitlist.ts
const KEY = process.env.LOOPS_API_KEY!;
const SOURCE = `${process.env.NEXT_PUBLIC_BRAND_SLUG ?? "default"}-landing`;

export async function submit(email: string) {
  const res = await fetch("https://app.loops.so/api/v1/contacts/create", {
    method: "POST",
    headers: { Authorization: `Bearer ${KEY}`, "Content-Type": "application/json" },
    body: JSON.stringify({ email, source: SOURCE, subscribed: true }),
  });
  if (!res.ok && res.status !== 409) throw new Error(`loops_${res.status}`);
}
```

`.env.local.example`:
```
LOOPS_API_KEY=
NEXT_PUBLIC_BRAND_SLUG=
```
