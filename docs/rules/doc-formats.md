# Doc formats

## Spec — `docs/specs/YYYY-MM-DD-<topic>-design.md`

The source of truth. Current spec:
[2026-12-04-compass-design.md](../specs/2026-12-04-compass-design.md).

Sections:

- Principles
- Goal
- Requirements, numbered **R1, R2…** and split into *Must have*, *Nice to
  have (later)* and *Non-goals*
- The main flows or screens
- Decisions, numbered **D1, D2…**, each with the reasoning behind it
- Testing
- Delivery order: numbered steps, each small enough for one to three PRs
- Open questions, numbered **Q1…**

The spec describes the design **as it is now**. What changed and why goes in
commit messages and PR descriptions.

## Plan — `docs/plans/YYYY-MM-DD-step-NN-<slug>.md`

One plan per delivery step, written before coding with the superpowers
`writing-plans` skill and run with `executing-plans` or
`subagent-driven-development`. On top of the skill's header, each plan says:

- the spec items it covers (R and D numbers);
- *Split into PRs*: a table of PR, branch and what it contains.

Changes made while building go into the plan and the spec.
