# CLAUDE.md

Claude Code's entry point for this repository. The project's agent rules live in `AGENTS.md`, which is
imported below and is authoritative; this file adds only how Claude should work here. It restates no
project fact: a fact stated twice is how the docs drift, and `docs/` owns every one.

@AGENTS.md

## Working in this repository as Claude

### Finding the right document

- `docs/` is about 2.5 MB. Never read it end to end. Use the subject table in `AGENTS.md`, open the
  one owning document, and read only the section you need (`grep -n '^#' <file>` first).
- **Do not read `docs/delivery_history.md` (≈850 KB) or `CHANGELOG.md` (≈200 KB) whole.** Search
  them for a date, a heading, or a class name. Both are frozen history and may disagree with the
  code, and so may an ADR.
- `docs/prototypes/*.html` are static review mocks, not application code. Open one only when a task
  is about that comparison.
- Before touching shared code, read `docs/known_quirks.md` in full (it is short) and check whether
  your change touches an open finding. Cite findings by **name**, never by number.
- When the docs and the code disagree, trust the code, then fix the owning doc in the same change.
  Several living docs are known to be stale; that list is an open finding in `docs/known_quirks.md`.

### Before editing

- Apply the task-intake rule in `AGENTS.md` (unrelated items, or one large item that divides) with
  the AskUserQuestion tool: one question, concrete options, your recommendation first.
- Anything noticed outside the request is a **NOW / LATER / NEVER** question for the owner, never a
  silent extra. LATER goes to `docs/backlog.md`; a verified defect goes to `docs/known_quirks.md`.
- A UI change with more than one reasonable shape starts as a comparison prototype under
  `docs/prototypes/`, not as a view change.

### While editing

- Read the code you change; many controllers carry long comments explaining why an odd-looking line
  is load-bearing. Do not "simplify" those without reading the comment and the linked doc.
- Pass route-helper keys by name, resolve records through `Current.universe` / `@story` (never a
  second lookup), and keep every mutation's `DraftMutation` call as the first statement of the action.
- A new user-facing string needs keys in **both** `config/locales/en.yml` and `es.yml`; the test
  environment raises on a missing translation.
- Client-side DOM is built with DOM APIs; a new `innerHTML`-style sink fails the JS gate.
- Do not hand-edit `db/schema.rb`, `app/assets/builds/`, or `public/assets/`. `app/assets/builds/`
  may be unreadable to search tools (permission denied); exclude it from greps.

### Verifying

Use the smallest relevant check while iterating, then the relevant suites (`AGENTS.md` lists the
commands). Notes that save time:

- `bin/rails test test/docs_test.rb` is fast and is the check for any documentation or changelog
  edit: links, anchors, heading ownership, and the 60-word changelog ceiling.
- Coverage gating only runs for a whole-suite `CI=1 bin/rails test`; a partial run prints a warning.
- If SQLite reports `BusyException`, use `PARALLEL_WORKERS=2` (request suite) or `1` (system suite).
- `bin/dev` needs a `meilisearch` binary on `PATH`; without one, run `bin/rails server` and
  `bun run watch:css` separately.
- Report every check you did not run, and why.

### Hand-off

- Never stage, commit, push, stash, or rewrite history. Leave changes in the working tree and list the
  changed files.
- Every change adds a short dated entry to `CHANGELOG.md` (today's date, label heading, newest first,
  one or two sentences). Reasoning worth keeping goes to the owning `docs/` file or to
  `docs/delivery_history.md`, never into the changelog.
- A finished backlog item is deleted from `docs/backlog.md` after its changelog entry; a fixed quirk
  leaves `docs/known_quirks.md` and its fix history goes to `docs/delivery_history.md`.
- Summarize: changed files, behavior, checks run, checks not run, and anything deliberately deferred.
