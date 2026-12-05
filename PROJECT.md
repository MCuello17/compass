# Compass — Project guide

Read this before doing anything.

## What is being built

An open-source map game for friends. You get dropped somewhere in the world
through street-level imagery, look around, and pin where you think you are.
Players join each other, form groups, send personal challenges and play a
shared daily challenge. It must run for free for small groups. The spec is
the source of truth:
[docs/specs/2026-12-04-compass-design.md](docs/specs/2026-12-04-compass-design.md).

## Status

One bullet per finished step or PR, saying what was built in plain words and
linking the PR number and the step's plan. Add a "Known limitation, accepted
for now" bullet when there is one. End with a **Next:** line. Update this
section in every PR.

- **Design** (2026-12-04): the spec, the rules in `docs/rules/` and the
  privacy hooks. No code yet.

**Next:** step 01 — Foundation
([plan](docs/plans/2026-12-04-step-01-foundation.md)).

## Visual checks

Once there is UI: start the dev server on port 3098 (the user tests on
3000), open each changed screen with Playwright at 390×844 (touch) and
1440×900, take screenshots and look at them. Stop the server by the process
ID you started.
