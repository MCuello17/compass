# Contributing to Compass

Thanks for your interest in Compass!

## How work is organized

1. **Spec first.** Larger features start as a design spec in
   `docs/specs/YYYY-MM-DD-<topic>-design.md`. Open a PR or issue
   with the spec so it can be discussed before code is written.
2. **Plan second.** An approved spec gets an implementation plan in
   `docs/plans/YYYY-MM-DD-step-NN-<slug>.md`, split into small tasks
   with tests.
3. **Code third.** Implement the plan task by task, test-first.

Small fixes (typos, bugs with an obvious fix) can skip straight to a PR.

## Set up a clone

```bash
brew install gitleaks
git config core.hooksPath .githooks
```

The hooks block secrets and personal data from commits. See
[docs/rules/privacy.md](docs/rules/privacy.md). AI agents working on the
repo follow [AGENTS.md](AGENTS.md) and [docs/rules/](docs/rules/).

## Ground rules

- Write tests for game logic (`src/lib/game/`); keep that code free of
  framework and network imports.
- Never commit secrets. Use `.env.local` (git-ignored); add new variables to
  `.env.example` with an empty value.
- Keep PRs focused: one feature or fix per PR.
- Never bypass the hooks with `--no-verify`.
- Use [Conventional Commits](https://www.conventionalcommits.org):
  `feat:`, `fix:`, `docs:`, `chore:`, `test:`.

## Running tests

```bash
npm test
```
