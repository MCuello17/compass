# Compass 🧭

**An open-source map game you play with friends.**

Get dropped somewhere in the world through street-level imagery, look around
for clues, and pin where you think you are. The closer you get, the more
points you score.

Compass is built around playing *together*:

- **Join other players** and add friends.
- **Create groups** and invite people with a link or code.
- **Personal challenges:** pick real places on the map (with an optional
  note revealed after the guess) and send them to a friend or a whole group.
- **Daily challenge:** the same locations for everyone, one attempt a day,
  with global and group leaderboards and streaks.
- **Custom rules:** time limits, no-move mode, and region pools.

> **Status:** early design. Nothing is playable yet. See the
> [design spec](docs/specs/2026-12-04-compass-design.md) and the
> [foundation plan](docs/plans/2026-12-04-step-01-foundation.md).

## Tech stack

- [Next.js](https://nextjs.org) (App Router, TypeScript)
- [Supabase](https://supabase.com): Postgres, Auth and Realtime
- [Google Maps JavaScript API](https://developers.google.com/maps/documentation/javascript):
  Street View and the guess map
- Vitest and Playwright for tests

## Running costs

Compass is designed to run for free for small groups:

- Supabase and Vercel free plans cover the app and database.
- Google Maps Platform needs a billing account, but each API has a monthly
  free quota that a small group will not reach.

**Protect yourself before going live:**

1. Restrict the API key to your domains (HTTP referrers) and to the
   *Maps JavaScript API* only.
2. In Google Cloud Console → *APIs & Services* → *Quotas*, set daily request
   caps below the free tier.
3. Create a budget alert in *Billing* → *Budgets & alerts*.

## Getting started

The app is not scaffolded yet. Once the foundation plan is done:

```bash
cp .env.example .env.local   # fill in your keys
npm install
npm run dev
```

## Development workflow

This project uses the [superpowers](https://github.com/obra/superpowers)
workflow for agent-assisted development:

- `docs/specs/`: design specs (what and why)
- `docs/plans/`: one plan per delivery step (how)

New features start as a spec, then a plan, then code.

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
