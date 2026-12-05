# Privacy

Compass is open source. Nothing personal about the people who build or play
it may reach the repo.

## What must never be committed

- **Personal data**: real names, emails, addresses, hostnames, home folder
  paths with a username, account or ID numbers, or anything copied from a
  real document.
- **Real places tied to real people**: a home address, or a challenge note
  about someone's life. Fixtures and examples use famous public places with
  made-up notes.
- **Secrets**: API keys, tokens, passwords, Supabase service keys.
- **Names or assets of other map games.**

This covers code, tests, fixtures, docs, screenshots, commit messages and PR
text.

## Where real data goes

- Personal notes and samples go in `private/` (git-ignored) or outside the
  repo.
- Secrets go in `.env.local` (git-ignored). Commit only `.env.example`, with
  empty values. Agents never read `.env` files (`.claude/settings.json`
  denies it).

## Checks

The git hooks in `.githooks/` run on every commit. Turn them on once per
clone:

```sh
git config core.hooksPath .githooks
```

They need gitleaks (`brew install gitleaks`).

- **pre-commit**: runs gitleaks on staged changes; refuses anything under
  `private/` or a real `.env`; checks added lines, and text pulled from staged
  binaries, against `private/blocklist.txt`.
- **commit-msg**: checks the commit message the same way.

`private/blocklist.txt` is git-ignored: one string per line, matched without
case, `#` for comments. Add personal strings to it.

Before posting a PR description or a GitHub comment, check it:

```sh
scripts/privacy-scan.sh pr-body.md
```

Never bypass hooks (`--no-verify`). If a hook blocks a commit, remove the
data, not the check.
