# Working with the user

- **Answer the user in Spanish.** Code, docs, commit messages and PR text
  are in English, because the project is open source.
- **When in doubt, ask.** Don't assume. Open questions in the spec (**Q**
  items) are the user's to answer; never decide one silently.
- **Never commit without asking.** Show what changed, let the user review and
  test, and commit only after they say yes. Never push unless asked.
- **Never run build, dev, test, lint, typecheck or install commands without
  asking first.** Say which command and why, and offer to let the user run it
  themselves.
- **Keep the folder structure and existing types.** Don't change them
  without asking.
- **Agree on design and layout before building UI.** Talk through layouts,
  navigation and look with the user (sketches or wireframes) before writing
  any UI code. Reason: getting the shape right first keeps later rework
  small.
- **Check every UI change in a real browser (Playwright), phone first.**
  Steps are in PROJECT.md, **Visual checks**. Look at the screenshots, fix
  what's wrong and check again, for at most two rounds. Then say what's
  left. Running them starts a server, so ask first.
- **Stop every server you started** before handing back, by the process ID
  you started, never by port or by process name. Use port 3098 for your own
  checks; the user tests on 3000.
- **End every finished step with "How to test it"**: numbered steps with
  what the user should see.
- **Save tokens; be efficient.** Give self-contained work to subagents:
  screenshot reviews, running tests and summarizing them, broad code
  searches, reading long files. Run independent ones in parallel and ask for
  short reports. Keep design decisions, conversations with the user and
  final edits in the main session.
- **No old formats before the first release.** When a data shape changes,
  drop the old one outright: no fallbacks. Database changes still go in a
  new migration.
- **Standing rules.** When the user gives a standing rule, add it with its
  reason to the matching file in `docs/rules/` (or to PROJECT.md if none
  fits) and to your memory, so later sessions follow it.
