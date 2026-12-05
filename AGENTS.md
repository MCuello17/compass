# Compass

Open-source map game you play with friends. Players get dropped somewhere
in the world through street-level imagery and pin where they think they
are. Players can join each other, form groups, send personal challenges
and compete in a daily challenge. The spec is
`docs/specs/2026-12-04-compass-design.md`.

## Layout

Planned by step 01 (`docs/plans/2026-12-04-step-01-foundation.md`):

- `src/app/` — Next.js App Router pages and route handlers.
- `src/lib/game/` — game logic: distance, scoring, seeds. Pure TypeScript:
  no React, no Next.js, no network clients.
- `src/lib/locations/` — `LocationProvider` interface and street-level
  providers (Google first).
- `supabase/migrations/` — database schema, one SQL file per change.
- `docs/specs/`, `docs/plans/` — design and step plans (see
  `docs/rules/doc-formats.md`).
- `docs/rules/` — how to work on this repo. Read them.

## Commands

Available once step 01 is done:

- `nvm use` — switch to the Node version in `.nvmrc`
- `npm run dev` — dev server
- `npm run build` — production build
- `npm test` — Vitest
- `npm run check` — typecheck + lint

## Hard rules

- **Never read `.env` or `.env.*.local`.** To see which variables exist,
  read `.env.example`.
- **Never commit secrets or personal data.** See `docs/rules/privacy.md`.
- **No names, logos, assets or wording from other map games.** Compass
  describes itself in its own words.
- **Never hide or remove the map provider's logo, attribution or terms
  links.** Hiding address labels and place links in Street View is fine.
- **Answers stay on the server.** A round's coordinates and note reach the
  client only after that round's guess is stored.
- **The Google Maps key is the only key the browser may see.** It is
  restricted by domain and API. Every other key is server-only.
- **Check current official docs before using an external API.** Don't rely
  on memory. Google Maps JavaScript API:
  https://developers.google.com/maps/documentation/javascript — Supabase:
  https://supabase.com/docs — Next.js: the docs bundled in
  `node_modules/next/dist/docs/`.
- **Stay inside free tiers.** Any change that adds API calls per round or per
  player says how it affects the monthly quotas in the spec.

## Conventions

- Game logic changes need tests.
- Scores are integers from 0 to 5000 per round.
- Dates for daily challenges are UTC `YYYY-MM-DD`.
- Database changes are new migration files; never edit an applied one.
