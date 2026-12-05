# Commits and PRs

## Repo

- Remote: `origin` (GitHub, public).
- Default branch: `main`. Work happens on the branches named in the step's
  plan, never on `main` directly.
- CI: GitHub Actions runs typecheck, lint and test on every push (from
  step 01).
- Commit messages follow Conventional Commits: `feat:`, `fix:`, `docs:`,
  `chore:`, `test:`.

## PR descriptions

- **Always filled in**, never the empty template: what changed and why,
  related issues, what was tested and how.
- Leave unchecked any checkbox a human must vouch for.
- Run `scripts/privacy-scan.sh` on the description before posting it.

## Screenshots

Every PR that changes UI shows each changed screen in a **Screenshots**
section: phone (390×844) and desktop (1440×900). Made-up data only.

- Push the images to a separate `pr-assets/<branch>` branch, never the
  feature branch.
- Link them as
  `https://github.com/<owner>/compass/blob/pr-assets/<branch>/<file>.png?raw=true`.
- Look at each image for personal data before posting. Street View images
  must not show a place tied to a real person.

## Keeping docs current

- Each PR updates PROJECT.md's **Status**.
- When a decision changes, the PR updates the spec and the step's plan. The
  spec describes the design as it is now. What changed and why goes in the
  commit message and PR description.

## GitHub comments

Comments you post on GitHub start with 🤖.
