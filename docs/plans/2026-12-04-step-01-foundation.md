# Step 01 — Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Lay the groundwork for Compass: a running Next.js app, tested scoring and seeding logic, a location-provider interface, and the initial database schema.

**Architecture:** A Next.js App Router project in TypeScript. Pure game logic lives in `src/lib/game/` with no framework imports so it is easy to test and reuse on server and client. Street-level providers sit behind a `LocationProvider` interface in `src/lib/locations/`. The database schema is a single Supabase SQL migration.

**Tech Stack:** Next.js (latest stable), TypeScript, Vitest, Supabase (Postgres), Google Maps JavaScript API (wired in the next plan).

**Spec:** `docs/specs/2026-12-04-compass-design.md`, delivery step 1. Covers R2, D3, D4, D5, D6, D7, D9.

**Before Task 5:** the user answers spec Q4 (storing coordinates under the Google Maps Platform terms). The schema may drop `lat`/`lng` from `locations`.

## Split into PRs

| PR | Branch | Contains |
|---|---|---|
| 1 | `step-01/tooling` | Task 1 |
| 2 | `step-01/game-logic` | Tasks 2, 3, 4 |
| 3 | `step-01/schema` | Task 5 |

## Global Constraints

- Node version from `.nvmrc` (26).
- Ask the user before running any install, build, dev, test or lint command (`docs/rules/working-with-me.md`). Never commit without asking.

- Round score is an integer in `[0, 5000]`; `score = round(5000 × e^(−distance_km / scale_km))`.
- A guess within 25 m scores 5 000; no guess scores 0.
- Earth radius 6 371 km; world `scale_km` is 2 000.
- The daily seed is the UTC date as `YYYY-MM-DD`; the same date always yields the same game.
- Code under `src/lib/game/` must not import React, Next.js or any network client.
- No secret other than the domain-restricted Maps key may reach the client.

## Review Focus

1. Guesses across the antimeridian (lng 179 vs −179) must give a short distance, not ~40 000 km. → test in Task 2.
2. Identical points must give distance 0 and score 5 000, never `NaN`. → test in Task 2.
3. Daily seed must not shift with the server's local timezone. → test in Task 3.
4. A provider that finds no panorama after all retries must fail clearly, not loop forever. → test in Task 4.
5. A player must not be able to create a second attempt for the same game. → unique constraint in Task 5.

---

### Task 1: Project scaffold

**Files:**
- Create: Next.js app at repository root (`package.json`, `src/app/`, …)
- Create: `vitest.config.ts`

- [ ] **Step 1: Scaffold the app**

`create-next-app` refuses a folder that already has files like `README.md`,
so scaffold into a temporary folder and copy it in without overwriting the
existing docs, README, license and `.gitignore`:

```bash
npx create-next-app@latest /tmp/compass-scaffold --ts --app --src-dir --eslint --tailwind --import-alias "@/*" --use-npm --yes --skip-install
rsync -a --ignore-existing --exclude .git /tmp/compass-scaffold/ ./
rm -rf /tmp/compass-scaffold
npm install
```

- [ ] **Step 2: Add Vitest**

```bash
npm install -D vitest
```

`vitest.config.ts`:

```ts
import { defineConfig } from "vitest/config";
import path from "node:path";

export default defineConfig({
  resolve: { alias: { "@": path.resolve(__dirname, "src") } },
  test: { environment: "node", include: ["src/**/*.test.ts"] },
});
```

Add to `package.json`:

```json
"engines": { "node": ">=26" },
"scripts": {
  "test": "vitest run",
  "typecheck": "tsc --noEmit",
  "check": "npm run typecheck && npm run lint"
}
```

(Keep the `dev`, `build`, `start` and `lint` scripts the scaffold made.)

- [ ] **Step 3: Add CI**

`.github/workflows/ci.yml`:

```yaml
name: CI

on:
  push:
    branches-ignore:
      - "pr-assets/**"

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version-file: .nvmrc
          cache: npm
      - run: npm ci
      - run: npm run check
      - run: npm test -- --passWithNoTests
```

- [ ] **Step 4: Verify**

Run: `npm run check && npm run build && npm test -- --passWithNoTests`
Expected: all three succeed; Vitest reports no tests and exits 0.

- [ ] **Step 5: Commit** (after the user says yes)

```bash
git add -A
git commit -m "chore: scaffold Next.js app with Vitest and CI"
```

---

### Task 2: Distance and scoring

**Files:**
- Create: `src/lib/game/geo.ts`
- Create: `src/lib/game/scoring.ts`
- Test: `src/lib/game/geo.test.ts`, `src/lib/game/scoring.test.ts`

**Interfaces:**
- Produces: `type LatLng = { lat: number; lng: number }`
- Produces: `distanceKm(a: LatLng, b: LatLng): number`
- Produces: `roundScore(distanceKm: number | null, scaleKm?: number): number`
- Produces: `MAX_ROUND_SCORE = 5000`, `WORLD_SCALE_KM = 2000`

- [ ] **Step 1: Write the failing tests**

`src/lib/game/geo.test.ts`:

```ts
import { describe, expect, it } from "vitest";
import { distanceKm } from "./geo";

describe("distanceKm", () => {
  it("is 0 for identical points", () => {
    expect(distanceKm({ lat: 10, lng: 20 }, { lat: 10, lng: 20 })).toBe(0);
  });

  it("matches a known distance (Paris → London ≈ 344 km)", () => {
    const d = distanceKm({ lat: 48.8566, lng: 2.3522 }, { lat: 51.5074, lng: -0.1278 });
    expect(d).toBeGreaterThan(340);
    expect(d).toBeLessThan(348);
  });

  it("takes the short way across the antimeridian", () => {
    const d = distanceKm({ lat: 0, lng: 179.5 }, { lat: 0, lng: -179.5 });
    expect(d).toBeLessThan(120);
  });
});
```

`src/lib/game/scoring.test.ts`:

```ts
import { describe, expect, it } from "vitest";
import { MAX_ROUND_SCORE, roundScore } from "./scoring";

describe("roundScore", () => {
  it("gives full score within 25 m", () => {
    expect(roundScore(0)).toBe(MAX_ROUND_SCORE);
    expect(roundScore(0.025)).toBe(MAX_ROUND_SCORE);
  });

  it("gives 0 when there was no guess", () => {
    expect(roundScore(null)).toBe(0);
  });

  it("decays with distance on the world scale", () => {
    expect(roundScore(2000)).toBe(Math.round(5000 * Math.exp(-1)));
    expect(roundScore(20000)).toBe(0);
  });

  it("is always an integer in range", () => {
    for (const d of [0.03, 1, 50, 500, 5000, 15000]) {
      const s = roundScore(d);
      expect(Number.isInteger(s)).toBe(true);
      expect(s).toBeGreaterThanOrEqual(0);
      expect(s).toBeLessThanOrEqual(MAX_ROUND_SCORE);
    }
  });
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test`
Expected: FAIL with "Failed to resolve import ./geo" and "./scoring".

- [ ] **Step 3: Implement**

`src/lib/game/geo.ts`:

```ts
export type LatLng = { lat: number; lng: number };

const EARTH_RADIUS_KM = 6371;
const toRad = (deg: number) => (deg * Math.PI) / 180;

export function distanceKm(a: LatLng, b: LatLng): number {
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_RADIUS_KM * Math.asin(Math.min(1, Math.sqrt(h)));
}
```

`src/lib/game/scoring.ts`:

```ts
export const MAX_ROUND_SCORE = 5000;
export const WORLD_SCALE_KM = 2000;
const PERFECT_RADIUS_KM = 0.025;

export function roundScore(distanceKm: number | null, scaleKm = WORLD_SCALE_KM): number {
  if (distanceKm === null || !Number.isFinite(distanceKm)) return 0;
  if (distanceKm <= PERFECT_RADIUS_KM) return MAX_ROUND_SCORE;
  return Math.round(MAX_ROUND_SCORE * Math.exp(-distanceKm / scaleKm));
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `npm test`
Expected: PASS (7 tests).

- [ ] **Step 5: Commit** (after the user says yes)

```bash
git add src/lib/game
git commit -m "feat: add distance and round scoring"
```

---

### Task 3: Deterministic seeds and daily key

**Files:**
- Create: `src/lib/game/seed.ts`
- Test: `src/lib/game/seed.test.ts`

**Interfaces:**
- Produces: `dailyKey(date: Date): string` — UTC `YYYY-MM-DD`
- Produces: `createRng(seed: string): () => number` — returns floats in `[0, 1)`

- [ ] **Step 1: Write the failing tests**

```ts
import { describe, expect, it } from "vitest";
import { createRng, dailyKey } from "./seed";

describe("dailyKey", () => {
  it("uses the UTC date regardless of local offset", () => {
    expect(dailyKey(new Date("2026-12-04T23:30:00-03:00"))).toBe("2026-12-05");
    expect(dailyKey(new Date("2026-12-04T00:00:00Z"))).toBe("2026-12-04");
  });
});

describe("createRng", () => {
  it("is deterministic for the same seed", () => {
    const a = createRng("2026-12-04");
    const b = createRng("2026-12-04");
    expect([a(), a(), a()]).toEqual([b(), b(), b()]);
  });

  it("differs for different seeds", () => {
    expect(createRng("2026-12-04")()).not.toBe(createRng("2026-12-05")());
  });

  it("stays in [0, 1)", () => {
    const r = createRng("range");
    for (let i = 0; i < 1000; i++) {
      const v = r();
      expect(v).toBeGreaterThanOrEqual(0);
      expect(v).toBeLessThan(1);
    }
  });
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test -- seed`
Expected: FAIL with "Failed to resolve import ./seed".

- [ ] **Step 3: Implement** (string hash → mulberry32)

```ts
export function dailyKey(date: Date): string {
  return date.toISOString().slice(0, 10);
}

function hashString(input: string): number {
  let h = 2166136261;
  for (let i = 0; i < input.length; i++) {
    h ^= input.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

export function createRng(seed: string): () => number {
  let state = hashString(seed);
  return () => {
    state = (state + 0x6d2b79f5) >>> 0;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `npm test -- seed`
Expected: PASS (4 tests).

- [ ] **Step 5: Commit** (after the user says yes)

```bash
git add src/lib/game/seed.ts src/lib/game/seed.test.ts
git commit -m "feat: add deterministic rng and daily key"
```

---

### Task 4: Location provider interface and random picker

**Files:**
- Create: `src/lib/locations/types.ts`
- Create: `src/lib/locations/pick-random.ts`
- Test: `src/lib/locations/pick-random.test.ts`

**Interfaces:**
- Consumes: `LatLng` from `@/lib/game/geo`, `createRng` from `@/lib/game/seed`
- Produces:
  ```ts
  type Panorama = { provider: "google" | "mapillary"; panoId: string; lat: number; lng: number; heading: number };
  interface LocationProvider { nearestPanorama(point: LatLng, radiusM: number): Promise<Panorama | null> }
  type Bounds = { south: number; west: number; north: number; east: number };
  pickRandomLocation(provider: LocationProvider, rng: () => number, opts?: { bounds?: Bounds; radiusM?: number; maxTries?: number }): Promise<Panorama>
  class NoCoverageError extends Error
  ```

- [ ] **Step 1: Write the failing tests**

```ts
import { describe, expect, it, vi } from "vitest";
import { createRng } from "@/lib/game/seed";
import { NoCoverageError, pickRandomLocation } from "./pick-random";
import type { LocationProvider } from "./types";

const pano = { provider: "google" as const, panoId: "abc", lat: 1, lng: 2, heading: 90 };

describe("pickRandomLocation", () => {
  it("returns the first panorama found", async () => {
    const provider: LocationProvider = {
      nearestPanorama: vi.fn().mockResolvedValueOnce(null).mockResolvedValueOnce(pano),
    };
    await expect(pickRandomLocation(provider, createRng("x"))).resolves.toEqual(pano);
    expect(provider.nearestPanorama).toHaveBeenCalledTimes(2);
  });

  it("throws NoCoverageError after maxTries", async () => {
    const provider: LocationProvider = { nearestPanorama: vi.fn().mockResolvedValue(null) };
    await expect(
      pickRandomLocation(provider, createRng("x"), { maxTries: 3 }),
    ).rejects.toBeInstanceOf(NoCoverageError);
    expect(provider.nearestPanorama).toHaveBeenCalledTimes(3);
  });

  it("samples points inside the given bounds", async () => {
    const seen: { lat: number; lng: number }[] = [];
    const provider: LocationProvider = {
      nearestPanorama: vi.fn(async (p) => { seen.push(p); return null; }),
    };
    const bounds = { south: -35, west: -59, north: -34, east: -58 };
    await pickRandomLocation(provider, createRng("b"), { bounds, maxTries: 20 }).catch(() => {});
    for (const p of seen) {
      expect(p.lat).toBeGreaterThanOrEqual(-35);
      expect(p.lat).toBeLessThanOrEqual(-34);
      expect(p.lng).toBeGreaterThanOrEqual(-59);
      expect(p.lng).toBeLessThanOrEqual(-58);
    }
  });
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test -- pick-random`
Expected: FAIL with "Failed to resolve import ./pick-random".

- [ ] **Step 3: Implement**

`src/lib/locations/types.ts`:

```ts
import type { LatLng } from "@/lib/game/geo";

export type Panorama = {
  provider: "google" | "mapillary";
  panoId: string;
  lat: number;
  lng: number;
  heading: number;
};

export type Bounds = { south: number; west: number; north: number; east: number };

export interface LocationProvider {
  nearestPanorama(point: LatLng, radiusM: number): Promise<Panorama | null>;
}
```

`src/lib/locations/pick-random.ts`:

```ts
import type { Bounds, LocationProvider, Panorama } from "./types";

export class NoCoverageError extends Error {
  constructor(tries: number) {
    super(`No street-level coverage found after ${tries} tries`);
    this.name = "NoCoverageError";
  }
}

const WORLD: Bounds = { south: -60, west: -180, north: 75, east: 180 };

export async function pickRandomLocation(
  provider: LocationProvider,
  rng: () => number,
  opts: { bounds?: Bounds; radiusM?: number; maxTries?: number } = {},
): Promise<Panorama> {
  const { bounds = WORLD, radiusM = 50_000, maxTries = 25 } = opts;
  for (let i = 0; i < maxTries; i++) {
    const point = {
      lat: bounds.south + rng() * (bounds.north - bounds.south),
      lng: bounds.west + rng() * (bounds.east - bounds.west),
    };
    const found = await provider.nearestPanorama(point, radiusM);
    if (found) return found;
  }
  throw new NoCoverageError(maxTries);
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `npm test -- pick-random`
Expected: PASS (3 tests).

- [ ] **Step 5: Commit** (after the user says yes)

```bash
git add src/lib/locations
git commit -m "feat: add location provider interface and random picker"
```

---

### Task 5: Initial database schema

**Files:**
- Create: `supabase/migrations/0001_initial_schema.sql`

- [ ] **Step 1: Write the migration**

```sql
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 40),
  avatar_url text,
  created_at timestamptz not null default now()
);

create table friendships (
  player_a uuid not null references profiles on delete cascade,
  player_b uuid not null references profiles on delete cascade,
  status text not null check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  primary key (player_a, player_b),
  check (player_a <> player_b)
);

create table groups (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 60),
  owner_id uuid not null references profiles on delete cascade,
  invite_code text not null unique,
  created_at timestamptz not null default now()
);

create table group_members (
  group_id uuid not null references groups on delete cascade,
  player_id uuid not null references profiles on delete cascade,
  role text not null default 'member' check (role in ('owner', 'member')),
  joined_at timestamptz not null default now(),
  primary key (group_id, player_id)
);

create table locations (
  id uuid primary key default gen_random_uuid(),
  provider text not null check (provider in ('google', 'mapillary')),
  pano_id text not null,
  lat double precision not null,
  lng double precision not null,
  heading double precision not null default 0,
  region text,
  unique (provider, pano_id)
);

create table games (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('solo', 'group', 'challenge', 'daily')),
  created_by uuid references profiles on delete set null,
  rules jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table game_locations (
  game_id uuid not null references games on delete cascade,
  position smallint not null check (position >= 0),
  location_id uuid not null references locations,
  note text check (char_length(note) <= 280),
  primary key (game_id, position)
);

create table challenges (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references games on delete cascade,
  from_player uuid not null references profiles on delete cascade,
  to_player uuid references profiles on delete cascade,
  to_group uuid references groups on delete cascade,
  created_at timestamptz not null default now(),
  check ((to_player is null) <> (to_group is null))
);

create table dailies (
  date date primary key,
  game_id uuid not null references games on delete cascade
);

create table attempts (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references games on delete cascade,
  player_id uuid not null references profiles on delete cascade,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  total_score integer not null default 0,
  unique (game_id, player_id)
);

create table guesses (
  attempt_id uuid not null references attempts on delete cascade,
  position smallint not null,
  lat double precision,
  lng double precision,
  distance_m double precision,
  score integer not null check (score between 0 and 5000),
  time_ms integer,
  primary key (attempt_id, position)
);

alter table profiles       enable row level security;
alter table friendships    enable row level security;
alter table groups         enable row level security;
alter table group_members  enable row level security;
alter table locations      enable row level security;
alter table games          enable row level security;
alter table game_locations enable row level security;
alter table challenges     enable row level security;
alter table dailies        enable row level security;
alter table attempts       enable row level security;
alter table guesses        enable row level security;

-- Policies are added per feature in later plans. With RLS on and no
-- policies, tables are reachable only through the service role, which keeps
-- answers (locations, game_locations) server-side by default.
```

- [ ] **Step 2: Verify against a local database**

Run: `npx supabase start && npx supabase db reset`
Expected: migration `0001_initial_schema.sql` applies with no errors.

- [ ] **Step 3: Verify the one-attempt rule**

Run in `npx supabase db` SQL shell (or Studio), after inserting one profile and one game:

```sql
insert into attempts (game_id, player_id) values ('<game>', '<player>');
insert into attempts (game_id, player_id) values ('<game>', '<player>');
```

Expected: second insert fails with `duplicate key value violates unique constraint "attempts_game_id_player_id_key"`.

- [ ] **Step 4: Commit** (after the user says yes)

```bash
git add supabase
git commit -m "feat: add initial database schema"
```

---

## Next plans

Each follows the spec roadmap and gets its own plan file:

1. `core-play` — Google provider implementation, street view + guess map, solo game.
2. `accounts-social` — sign-in, profiles, friends, groups, invites, RLS policies.
3. `challenges` — builder, inbox, results.
4. `daily` — generation, schedule, leaderboards, streaks.
