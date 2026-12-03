# Known Quirks & Tech Debt

Verified **open** oddities in this codebase — things that look like bugs, are bugs, or will
surprise you. This file holds only open findings: when one is fixed, the whole entry moves to
[delivery_history.md](delivery_history.md) with the history of the fix, and no "this used to be
broken" note is left behind here. Index of all docs: [README.md](README.md).

**This file is not a log.** Findings are added and removed here; they are not annotated as they
leave. Which findings have left, when, and why is recorded in
[`delivery_history.md`](delivery_history.md) and [`../CHANGELOG.md`](../CHANGELOG.md), which own that
history — this file must never restate it, because a departure noted here is a second source of truth
that goes stale the moment the fix is reverted or re-landed. The same rule governs a finding that is
*corrected* rather than closed: the reasoning moves, the entry is simply rewritten.

## How the open list works

Every open finding is its own numbered entry with a name, so findings can be taken one at a time:
read one, decide **NOW / LATER / NEVER**, and close it without touching the others. Two labels
separate the kinds, and the label says how far the finding is from being a reachable defect.

- **Medium** — a reachable problem. Something is unproven, missing, or unverified where it matters
  today.
- **Footgun** — code-proven, but dependent on a product or deployment decision that has not been
  made, or not reachable through the current normal UI. Recorded so it is not mistaken for settled
  behavior, and so the change that trips it is made on purpose rather than by surprise.

**A number is a position in this list, not an identity.** Findings leave when they are fixed and the
list is renumbered from 1, so a number is reused: `3` today is not the finding `3` was yesterday, and
the list was last renumbered on 2026-11-17. **Never cite one from another document** — reference a finding
by its name, and cite the change that closed one through [`../CHANGELOG.md`](../CHANGELOG.md) or
[delivery_history.md](delivery_history.md). Entries in those two historical files keep the number a
finding had at the time and are not rewritten.

The findings were first gathered by an audit on 2026-09-24 against commit `8fcf4d4`, with the
DataFactor follow-ups checked against the tree on 2026-09-25; the list has been renumbered since
without being re-gathered, most recently on 2026-11-17. Entries are not re-verified by being written
down, so **re-read a finding against the code before acting on it** — see
[Audit baseline and evidence](#audit-baseline-and-evidence) for what that pass actually ran. The entries added on 2026-11-12 state their own evidence; that
review sampled important paths and did not prove the absence of other issues. The entries added on
2026-12-03 came from a documentation-against-code review that read the source and ran no test suite;
each names the file and line it was verified against.

## Open findings for later

1. **Medium — CI proves a production image boots, but not a deployment, and the job setup is not
   exercised at all.** Three things a deployment depends on are unproven by any job or test:
   - **Solid Cache, Solid Queue, and Solid Cable are set up and never touched.** The boot check proves
     the container answers `/up`, not that a queued job runs, a cache entry lands, or a broadcast
     reaches a subscriber. These are database-backed in production, so a wiring mistake would only
     surface as a silently dead cache or a job that never executes.
   - **No deploy has ever been performed**, and neither the boot check nor the `config/deploy.yml`
     validation in `test/deployment/kamal_configuration_test.rb` exercises production mailer
     URL/SMTP behavior.
   - **`config/deploy.yml` is validated, not deployed.** Kamal's own loader runs on every test run
     because `bin/kamal config` cannot be used in CI — it prints resolved secrets — but loading a
     configuration is not the same as deploying it.

2. **Footgun — the Action Mailbox ingress routes are one configuration line from being live, and
   nothing asserts they stay closed.** `config.action_mailbox.ingress` is `nil`, which is the only
   reason the nine `POST`/`GET` endpoints under `/rails/action_mailbox` answer **404**:
   `ActionMailbox::BaseController#ensure_configured` refuses unless the setting names an ingress.
   Set it, and nine write endpoints are mounted. A test that fails when that setting becomes truthy
   would close this. The rest of the framework route surface — which families are inert and which are
   load-bearing — is in [architecture.md](architecture.md#routing--url-generation-the-sharp-edges).

3. **Medium — a backup can combine rows from different moments.** `UniverseBackup::Archive` and
   `DataDump` read the tables, joins, projection, and photo bytes separately without a snapshot around
   the archive. A deterministic 2026-11-12 test inserted a tagged Character after the Character rows
   were read and before the join rows were read: the archive contained its tag join but not the
   Character. Concurrent edits can thus produce an internally inconsistent backup even though each
   individual query succeeds; database snapshotting and the independent photo-file lifecycle both
   need consideration.

4. **Medium — editing an Event from a filtered Events list silently clears its temporal
   references.** `EventsController#index` feeds the modal's three temporal selects from the
   *narrowed* list (`@events_for_select = @events`, `app/controllers/events_controller.rb:38`). When
   a row's stored `before_event`/`after_event`/`simultaneous_event` is outside the filter, the select
   has no `<option>` for it, so `modal_form_controller.js#loadRowState` (`field.value = value`,
   line 213) leaves the select blank and the save submits `""`, nulling the reference. Nothing warns
   the author. The comment's rationale ("cannot be offered an event their filter excluded") is right
   for *new* choices and wrong for the stored one.

5. **Medium — saving any modal editor drops a grouping tag the record already carries.** The
   Character, Faction, Item, Event, Location, Section, and Scene editors offer only `taggable` tags
   (`@assignable_*_tags = … .select(&:taggable)`, `where(taggable: true)`), while
   [data_model.md](data_model.md#tag-tables-_tags--all-identical-shape) promises a non-taggable tag
   "stays … on records that already carry it". The multi-select cannot hold the carried grouping tag,
   the form submits the remaining ids, and the `*_tag_ids=` writer replaces the association. Turning
   a tag's `taggable` off and then editing any record that carries it therefore removes the tag. No
   server-side merge preserves non-assignable tags.

6. **Medium — seven tag controllers commit a non-JSON mutation before refusing it.**
   `CharacterTagsController`, `EventTagsController`, `ItemTagsController`, `LocationTagsController`,
   `OwnershipTagsController`, `RelationTagsController`, and `SectionTagsController` do not include
   `RequiresJsonMutationFormat`; their `create`/`update` save inside `respond_to` with only
   `format.json`, so a request that does not ask for JSON writes first and then raises
   `ActionController::UnknownFormat` (406) — the duplicate-on-retry hazard
   [conventions.md](conventions.md#controllers) describes. `FactionTagsController` and
   `SceneTagsController` have the guard. [architecture.md](architecture.md#response-formats-per-controller)
   states that *all* `*_tags` controllers refuse before writing, so the documented contract is wider
   than the code.

7. **Medium — delete confirmations describe a hard delete that does not happen.** The Character,
   Location, Item, and Scene Element confirmations (`config/locales/en.yml`, e.g. lines 2065, 2365,
   2523, 2903, and their Spanish twins) say content and "tag assignments … will be permanently
   removed". The action is `soft_delete`, which keeps the row and deliberately retains every HABTM
   join for restore ([scenes.md](features/scenes.md#the-deletion-contract)). The Location sentence also
   omits that Routes using the place as either endpoint are soft-deleted with it
   (`Location soft_deletes :routes_from, :routes_to`). ADR 0007 owns the wording, so a correction is
   an ADR-level copy decision rather than a silent edit.

8. **Medium — a soft-deleted record cannot be restored by anyone but a console user, and a restore
   is incomplete.** There is no restore route, controller, task, or trash view anywhere in `app/`,
   `config/routes.rb`, or `lib/tasks/`; `restore` is called only by `OrderedSequence`. Even from a
   console, `SoftDeletable#restore` restores the one row while `#soft_delete` cascades through
   `soft_deletes` — restoring a Story leaves its Sections, Plots, Scenes, and canon rules deleted.
   Two soft deletes are not reversible at all: an Event's `soft_delete_dependencies`
   (`app/models/event.rb:129`) nulls every incoming temporal reference, and a Section's nulls its
   Scenes' `section_id`. Deleting a parent Character, Location, Item, or Section also hides its whole
   descendant subtree. The docs' "the data survives and can be restored" is true of the rows only.

9. **Footgun — a universe admin who is not the owner can make the owner's universe disappear, with
   no way back in the interface.** `DELETE /u/:universe_slug` (`UniversesController#destroy`) is
   still routed and asks for `admin`, not `owner`. It soft-deletes the universe and its whole
   content; no menu offers it any more, but a hand-built request works. The owner then has no UI to
   see or restore it (see the finding above), and because `universes.slug` is a partial unique index
   the address is immediately free for somebody else, so a console restore can collide.
   [universe_deletion.md](features/universe_deletion.md#who-may-do-it) says an administrator "cannot
   erase the creator's work", which is true of the purge only.

10. **Medium — `bin/dev` cannot start without a Meilisearch binary, although search is documented as
    optional.** `Procfile.dev` runs the bare `meilisearch` command and `bin/dev` is
    `foreman start`; foreman stops every process when one exits, so a workstation without the binary
    loses `web` and `css` too. [development.md](development.md#prerequisites--running) says
    "Meilisearch, only if you want search to return anything. Everything else works without it."
    `bin/rails server` plus `bun run watch:css` is the current workaround.

11. **Footgun — the bearer-token API has no way to issue a token, and every request it serves costs
    a bcrypt comparison and a database write.** `resources :api_tokens, only: %i[ index destroy ]`,
    no rake task, and no seed create an `ApiToken`; the model's `token` accessor is never generated in
    `app/`, so the whole `/api/u/:universe_slug/...` surface is reachable only after a console insert.
    `ApiToken.authenticate` runs `BCrypt::Password#==` (production cost) and
    `update_column(:last_used_at, …)` (`app/models/api_token.rb:77`) on every call, including every
    `GET`, which is CPU-heavy and serializes on SQLite's single writer. Tokens never expire.
    `Api::BaseController` also disables `allow_browser` by overriding the framework's private
    instance method of the same name, which depends on Rails' internal implementation of the macro.

12. **Footgun — `HasSlug`'s class-level `method_missing` turns any unknown class method into an
    unscoped database lookup.** `app/models/concerns/has_slug.rb:7` answers every missing class method
    with `find_by(slug: slugify(method)) || super`, ignoring its arguments, before Active Record's own
    dynamic finders. A typo such as `Character.find_by_nmae("x")` issues a slug query and can return a
    record instead of raising `NoMethodError`, and `Character.martha` returns whichever universe's
    Martha the database finds first, because slugs are unique per universe at most. There is no
    `respond_to_missing?`. It exists for `db/data` symbolic references and tests; any application call
    site would cross the universe boundary.

13. **Footgun — every story-interchange re-import leaves a full hidden copy of the replaced
    universe.** `StoryInterchange::Import` soft-deletes the live universe and creates a fresh one with
    the same slug ([story_interchange.md](features/story_interchange.md#one-universe-replaced)). The old
    universe and all its content stay in every table, and nothing purges them; a source imported
    repeatedly grows the database by one universe per run, and the hidden rows still count against
    `with_deleted` reads such as the backup dump.

14. **Medium — living documents contradict the code in several verified places.** Each one is a
    confident wrong fact of the kind the documentation rules call worse than a missing one:
    - `data_model.md` names schema version `2026_11_02_120000`; `db/schema.rb` is `2026_11_10_120000`.
    - `data_model.md` and `development.md` (new-model checklist) say Drafts and DraftChanges have no
      manifest and "are not expressible"; `Development::UniverseDataRegistry` registers both and
      `db/data/lotr/drafts.yml` exists, as `development.md` itself says elsewhere.
    - `data_model.md` says two concurrent `Draft.open_for!` calls produce two drafts; the partial
      unique index plus `Draft.open_or_start_for!`'s `RecordNotUnique` rescue make it one.
    - `data_model.md`'s validations table says a `SceneDialogueTurn` speaker is required (it is
      nullable for a non-character speaker) and a `CanonRule` has "no slug" (it has a name and slug).
    - `data_model.md`'s slug section says uniqueness is DB-enforced only for universes, users, and
      stories; `plots` and `canon_rules` have partial unique slug indexes too. Its soft-delete cascade
      list omits that a Story cascades to canon rules and a Universe to locations, items, and events.
    - `development.md` says `db:migrate:status` reports "all 36" migrations; there are 89. It lists a
      `db/data/star_wars/` directory that does not exist, says `.env.example` is "not yet added" (it is
      tracked), and numbers two steps `7.` in the full-stack contract.
    - `events.md` says nothing validates an interval ending before it starts; `TemporalInterval` does.
    - `tags.md` says the tree controller builds an inline rename button; renaming is modal-only.
      `tags.md` and `conventions.md` list `show_in_menu` for four content tags; `faction_tags` has it too.
    - `conventions.md` says a details page "renders no mutation control at all" two sections after
      saying a writer gets the header **Edit** control; it also cites a quirk by number ("finding 66").
    - `architecture.md`'s response-format table is split by a paragraph, so its last two rows render
      as stray text, and it omits Plots, Routes, Canon Rules, and Faction Relationships.
    - `docs/adr/README.md` omits ADRs 0029 and 0030 from its index.
    - `exports.md` and `list_filters.md` point at a known-quirks entry and a backlog decision that are
      not in either file.

## Audit baseline and evidence

The findings here were gathered by a non-destructive audit on 2026-09-24 against commit `8fcf4d4`. The
checks below are the evidence behind them. **The numbers are that pass's, not today's** — the suite has
grown by an order of magnitude since — and they are recorded so a reader can judge how a finding was
established, not as a capability list. The verification run for each later change is recorded in
[`delivery_history.md`](delivery_history.md).

- `bin/rails test` — 226 tests, 1,495 assertions, 0 failures/errors/skips.
- `bin/rails test:system` — 4 tests, 55 assertions, 0 failures/errors/skips, with the 406 caveat
  recorded in [`delivery_history.md`](delivery_history.md).
- `bin/rubocop` — 158 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings; it does not cover the client-side DOM XSS path.
- `bin/bundler-audit` — no known vulnerabilities.
- `bin/importmap audit` — no reported vulnerabilities; at this checkpoint it explicitly ignored
  vendored Tom Select.
- `bun audit` — no current vulnerabilities across 97 packages; not part of CI.
- `bin/rails db:migrate:status` — all application migrations up.
- `git diff --check` and final `git status` — clean before this documentation-only edit.

That pass was an **observation record**: no application, test, configuration, dependency, or
generated-asset fix came out of it. Not run, and therefore not claimed: destructive development tasks
(`db:restart`, `db:reset`, `db:drop`, `db:seed`, `db:seed:replant`), demo-data loaders, Docker/Kamal
deployment, production SMTP delivery, and a live hostile-browser exploit. No production data or secret
value was modified; disposable test probes were rolled back or cleaned.
