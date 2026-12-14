# SHARED BACKLOG

This is the one place for **pending** work, rough ideas, and things we may want
to do in the future. The owner can append ideas without worrying about format.

## Instructions for Agents

### How finished work leaves this file

This file follows the same discipline as [known_quirks.md](known_quirks.md), where a fixed
finding is no longer an open item. When work is finished it does not stay here as a
"completed" paragraph. In the same change that delivers it:

1. add or update the dated entry in [`../CHANGELOG.md`](../CHANGELOG.md), then
2. delete the item from this file.

The changelog is the durable record of delivered work, so nothing else has to track it
here. Do not archive finished items under a separate heading, and do not leave a
completion summary behind.

### How AI assistants should use this file

When you notice another worthwhile improvement while working on a task, ask
the owner whether to do it NOW, LATER, or NEVER.

- NOW: do the extra work as part of the current task, then update the changelog and
  remove the item.
- LATER: add it under FUTURE WORK below.
- NEVER: do not implement it and do not add it to this file.

Do not silently expand the current task. Keep this file focused on work that is
still pending.

## PENDING WORK

Items are numbered and the numbers are stable: a finished item is deleted without
renumbering, so the remaining numbers are left as they are and a number is never reused or
made to mean a different idea.

Because a number disappears from this file when its item is completed, **do not cite a backlog
number from another document**. Reference a pending idea by its heading text, and cite delivered
work through the matching document in `docs/` or its dated `CHANGELOG.md` entry.

These items are deliberately **LATER** by default. Use the owner's **NOW / LATER / NEVER** decision
before expanding a feature task; the DataFactor report is directional evidence, not an automatic
work order.

The highest number this file has used is 131. The list below keeps the numbers it already had and never
reuses one. It was triaged on 2026-10-25: two Scene ideas had already been delivered and left the
list, the rest became numbered items, and each item records what exists today and what its next step
depends on. The competitor survey on 2026-10-27 turned the four `check <site>` notes into items
49–60; that day's second triage turned the five loose notes into items 61–67 and folded prose
highlighting into the mention index. Loose notes still belong under FUTURE WORK until they are
triaged into this list. The three loose notes left there were triaged on 2026-12-08 into items
114–116; the matching Location chronology joined them as item 117. The visual design critique on 2026-12-08 added items 118–130, and the owner's request to re-examine the trope model added item 131 on 2026-12-13.

### Wait for Deployment

38. **Universe URLs as subdomains instead of `/u/<universe_slug>`.**

   Serve a universe at `<universe_slug>.<host>` rather than under a path. **Needs an ADR before any
   code**, because the blast radius is the whole request boundary: `config.hosts` and `APP_HOST`
   name one host today, mailer `default_url_options` is static, the session cookie and the
   remembered destination are host-sensitive, CSRF and cross-subdomain navigation must keep working,
   and every route helper, test, and demo URL changes. Deployment also needs wildcard DNS and a
   wildcard TLS certificate. Keep `/u/...` redirecting to the new host so existing links and the
   smoke test survive, and keep the browser-owned start page working before a universe is chosen.

48. **The deployment-secret permissions test can pass with no assertions.**

   The 2026-10-25 suite reports "Test is missing assertions" for
   `test/deployment/deployment_secrets_test.rb:52`: it skips each key file that is absent, so a
   checkout with neither file runs no assertion at all. **Can be done now:** `skip` with a named
   reason when there is nothing to inspect, or assert the expected presence/absence explicitly. This
   was noticed during the triage, not carried from the old notes.


### Wait until the tcs story is more mature

42. **Scene character-knowledge analyzer.**

   A Character's knowledge is prose in the description's `## Knowledge` section and is entered by
   hand; a Scene is not attributed as the place or occasion where something was learned. **Needs
   explicit attribution rules** — witnessed, told, or inferred — before storing anything. Presence
   must not imply knowledge, so this is a design decision before it is a query.

43. **Scene causality and temporal analyzer.**

   **Needs a design and a definition of evidence.** Compare Scene order, linked Events, independent
   Scene datetimes, and Element chronology to explain likely contradictions rather than resolve
   them. Related to the delivered
   [narrative/chronology comparison](features/scenes.md#narrative-order-beside-the-timeline), but it
   reports causes and uncertainty and is a separate analysis; nothing should be rewritten silently.

44. **Scene prose-contradiction analyzer.**

   Analyze Element prose for claims that conflict with recorded Universe facts. **Largest and least
   defined:** it needs a text-analysis layer (likely an external model), an evidence/citation
   surface, and a privacy decision about sending story prose out. Keep it separate from the
   structured checks above and do not start it before them.

49. **Continuity findings inbox with cited evidence.**

   The analyzers in items 42–44 are specified as analyses but not as a place their results live: the
   only continuity report today is the read-only narrative comparison, whose one conflict type is
   drawn inline on its own tab. `PlotLens` and `Novilot` both show a finding as a questionable passage
   beside the exact line it conflicts with, with a status the author chooses — open, held for review,
   not an issue — and that shape is what makes a report trustworthy rather than a verdict. **Needs a
   design before any analyzer:** a Story- and Universe-scoped finding record carrying the quoted
   evidence and its source, a status lifecycle, and an inbox page, with a dismissal recorded rather
   than the finding deleted. It is the surface items 42–44 write into, so it should land before them,
   and it must never rewrite prose.

56. **Scene tension and pacing curve.**

   The narrative-order tab compares a Scene's own time with its Event and reports conflicts; nothing
   measures how a Story reads. `Novilot` visualizes tension and pacing with genre-aware feedback, and
   `Sudowrite` sells pacing through expansion. **Needs a rating before a chart:** a Scene-level tension
   value on a small worded scale rather than a free number, entered in the Scene form, then a curve on
   the Story page or the narrative tab whose points are Scenes in narrative order. Feedback text is a
   separate and much later decision, and the chart needs a table equivalent for keyboard and screen
   readers.

### Next Items

45. **Timeline pan/zoom.**

   `timeline_controller.js` only draws edges between nodes; the pan/zoom the early docs described
   was never built, and the docs were corrected on 2026-09-29 to say so. **Needs UI design, not a
   defect fix:** a draggable/zoomable viewport changes how layer markers and node circles read,
   needs a keyboard and touch path, and the SVG edges must stay aligned under the transform. Worth
   doing only when a universe's event count makes the wrapped layout genuinely hard to read.

54. **Scene archive and custom status labels.**

   Scenes now carry a fixed draft/revised/final status, shown on the list and details page, filterable,
   and available to the export's final-only choice. The competitor **Scene archive** pulls scenes from
   the manuscript without deleting them, and custom per-Story labels are still undecided. **Needs a
   model decision:** whether the archive is a separate flag from the writing status or a fourth
   status, and whether a custom label replaces the fixed vocabulary or sits beside it. Keep the
   archive distinct from soft delete, which already owns removal and restoration.

57. **Manuscript import into Scene Elements.**

   Export exists in one direction only: printable HTML assembled from stored Elements. `Novelcrafter`
   imports Word, Markdown, and HTML, and `Novilot` imports a whole manuscript; this app cannot take
   one. **Needs mapping rules and a preview:** which headings become Sections and Scenes, how
   paragraphs split into narration, and what happens to dialogue the importer cannot attribute. It
   also has to run as draft changes rather than direct writes, following the remember-then-apply path,
   and must never merge a second import into existing Scenes without an explicit author choice.

58. **Per-record change timeline.**

   Closed drafts already record every change and the universe history page groups them by day, but the
   only way to ask what happened to one Character or Scene is to read the whole history.
   `Novelcrafter` offers per-document revision history and restore. **Can be derived, not stored
   again:** the changes and their outcomes are in the draft tables, so a details-page tab can list the
   closed drafts naming this record. It needs an access decision first, because the universe history
   is admin-only while a record page is readable by guests and read-only members, and it names the
   authors of changes.

59. **Authored progressions beyond ownership and knowledge.**

   Time-varying facts exist in two places — item `Ownership` rows with dates, and Event-linked Scene
   presence — and the rest of a record's profile, including a Character's description, is one
   present-tense answer. `Novelcrafter` generalizes this as Codex progressions, so a title,
   allegiance, or appearance can differ by chapter. **Needs a model decision:** whether a progression
   is a new Event-linked fact row or a dated profile answer, and whether it is Universe- or
   Story-scoped; it must not duplicate ownership. Start only after something can read the existing
   two, or the new rows become another source nobody checks.

60. **Universe backup archive: identity, access, and restore.**

   The core archive exists: an admin downloads a `.tar.gz` of the Universe's content, photos, and a
   readable projection, and [the backup document](features/universe_backup.md) owns what it carries.
   Users, memberships, drafts and their change history, review requests, notifications, and API
   tokens are deliberately deferred. **Needs a privacy decision** on whether those rows join the same
   archive, get a separate owner-only archive, or stay out: they carry identity, access, or somebody
   else's unfinished work. Restore is the other half, and it is still separate, destructive, and
   approval-required: it must remap ids, decide how an older archive's missing tables are treated,
   and must not reuse the development-data reset path.

96. **Complete participant and accessibility validation.**

   Follow up the initial browser walkthrough with real participants and record where they hesitate.
   Cover a writer-only account, actual screen-reader use, browser zoom, and the remaining role, theme,
   language, viewport, focus, contrast, and reduced-motion combinations. Prioritize desktop while
   retaining tablet and phone; use the findings to revisit the existing UI/UX and visual-design
   hypotheses. An automated walkthrough or accessibility-tree inspection is not user testing.

131. **Review the trope model before extending it.**

   The owner does not think the present shape is the right one, but nothing is broken in a way that
   makes it a defect: the question is whether the design is worth keeping. Today a trope is a row in
   a code-owned `TropeCatalog` of ten entries with an original name, short description, craft note,
   and source link, and a writer may attach one to a Story or a Scene with an optional plain-text
   note ([ADR 0032](adr/0032-curated-tropes-are-contextual-annotations.md),
   [Tropes](features/tropes.md)). The Story editor prints all ten references with their descriptions
   and craft notes inside the form; the Scene tab shows only the references that Scene carries; tags
   already give writers an author-defined label; the Universe backup carries the assignments, the
   Story interchange cannot describe them, and the catalogue text lives in code rather than with the
   data. **Needs a product decision before any code:** who owns the vocabulary (a larger curated
   list, a writer-defined Universe or Story vocabulary like tags, or both), whether a trope is
   app-wide or Universe-scoped, what a trope is for (an annotation, a planning count, a
   browse-and-read catalogue, or craft guidance attached to a passage), whether a quality judgement
   belongs on an assignment beside the context note, and how attribution, licensing, and translation
   cost scale with a larger list.

   **Slice 1 — review and decision, no code.** Write the comparison of these options against the
   alternatives ADR 0032 rejected and against the tag model it rejected them for, then record the
   answer in a new ADR that supersedes 0032 (leave the accepted ADR unedited) and update
   [tropes.md](features/tropes.md). Answer where the writing surface belongs too: item 118 already
   proposes tropes as a plain overview list, so this review should own that decision rather than
   leaving two.

   **Slice 2 — design, no view code.** If the chosen shape changes how a writer finds, reads, or
   annotates a trope, show it in a static
   [comparison prototype](visual_design.md#comparison-prototypes) with an empty Story, a Scene with
   no assignments, guest and read-only views, both themes, and both widths.

   **Slice 3 — implementation, as its own backlog item.** Written after slice 1, because the model,
   data, import/backup boundary, and interface all depend on that answer; do not start it from this
   item's wording alone.

### UI and UX review — 2026-11-12

This is a **source-based design review**, not a browser, accessibility, or user-testing audit.
It examined the shell, navigation, Story overview, lists, Scene editor and board, analytics,
drafts, and export views, alongside the design and navigation documents. The recommendations below
are hypotheses to validate, except where the [browser baseline](delivery_history.md#2026-11-12)
records a specific observation; they are not claims about user struggles. A later
[rendered audit](delivery_history.md#2026-11-13) supplies measured evidence where it covers them.
No UI changes are approved by recording them here. Each item is a separate decision for later.

The existing direction is worth keeping: a calm, scope-aware Bootstrap workspace, theme tokens,
visible keyboard/touch controls, meaningful empty states, and accessible alternatives for diagrams.
The main opportunity is to make the next task easier to find and reduce competing controls without
losing the information writers need. Priorities are suggested, not commitments; evaluate each item on
its own alongside the browser baseline follow-ups.

100. **Review the linked row names and row menus with a screen reader.**

   The owner's reader check confirmed that writers click the record name, and accepted the dark-theme
   link paint by eye. The surface has not been heard: confirm that a name link, the menu toggle, the
   **Details** item, and the read-only name-only route are announced with distinct, useful names, and
   that the taxonomy create/edit modal's focus, errors, and save order read correctly. This is the
   focused follow-up to the broader accessibility validation in item 96; schedule it much later, after
   the other UI/UX findings are triaged.

### Documentation and code review — 2026-12-03

Recommendations from a review that read the living documentation against the source. Verified
defects from the same review are in [known_quirks.md](known_quirks.md); the items below are
improvements, missing concepts, and decisions, each **LATER** until the owner says otherwise.

101. **A trash view and a real restore.**

   Soft delete is the only delete the interface offers, yet nothing in the application can undo one
   (see the known quirk about restoring soft-deleted records). **Needs a design:** a per-universe
   trash listing recently deleted records with who and when, a restore that walks the same
   `soft_deletes` list the delete walked, an answer for the references an Event or Section delete
   nulled (store them, or warn that restore cannot bring them back), the slug-collision rule for a
   universe whose address was taken meanwhile, and who may restore (admin, or the deleting author).
   A retention policy that hard-purges old trash is the other half, and it settles the import
   accumulation quirk too.

102. **Issue, scope, and expire API tokens.**

   The bearer-token API exists but no token can be minted outside a console. **Needs a design:** a
   create action on the existing token page that shows the secret once, a per-token universe list
   chosen from universes the owner can write, an optional expiry, and a read/write scope. Because a
   token is high-entropy random data, an HMAC-SHA256 digest is enough and avoids bcrypt's per-request
   cost; `last_used_at` can be written at most once a minute, the way `Session#last_used_at` already is.

103. **Account provisioning, invitations, and account self-service.**

   There is no sign-up, no invitation, no account page, and `db/seeds/` is empty, so a fresh
   production deployment has no user and no interface to create one; `platform_admin` can only be set
   in a console. Memberships can only name users who already exist. **Needs a product decision**
   (open sign-up, invite-only, or operator-created accounts) plus the minimum self-service: change
   name, e-mail, and password, and delete or export one's own account. A guarded, idempotent
   bootstrap task for the first platform admin would unblock a deployment on its own.

104. **One access level for whole-universe exports.**

   The admin-only Universe backup is gated because it "carries the whole core dataset", while the
   story-interchange download — every Story, Character, Faction, Location, Item, canon rule, Scene,
   and Plot of the universe — is readable by any guest of a public universe and any read member of a
   private one. Each reader can already see those records page by page, so this may be correct, but
   the two answers should be one documented decision, together with whether a per-IP rate limit is
   enough for an archive assembled in memory.

105. **Change history in `direct` universes.**

   Every history surface — the universe history, Collaborators, and the per-record timeline idea in
   item 58 — reads closed drafts, so the default `direct` mode records no history at all and cannot
   answer "who changed this, and when". **Needs a model decision:** a lightweight append-only audit row
   per direct mutation (actor, record, action, changed column names), or a rule that history is a
   draft-based-mode feature and the UI says so.

106. **Live refresh for `direct` writes.**

   `LiveUpdates` publishes a universe refresh only when a draft is applied, so two people editing a
   `direct` universe see each other's changes only on their next navigation. The existing refresh
   signal and its unsent-work guard would carry a direct write unchanged; the decision is the
   broadcast rate (debounce per universe) rather than the mechanism.

107. **Structured distances and durations on Routes.**

   The vision's core promise includes "how far apart two places are" and how long a journey takes,
   but `routes.distance` and `routes.duration` are free text, so nothing can compare a journey with
   the time between two Scenes. **Needs a model decision:** an optional numeric value plus a unit
   (keeping the free text as the author's display), and what a unit means in an invented world.

108. **A geography and travel-time continuity check.**

   The analyzers in items 42–44 cover knowledge, causality, and prose, but not the first
   contradiction the vision names: characters who teleport. With Scene datetimes, Scene Locations,
   presence, and structured Routes (item 107), a read-only check can report a Character present in two
   places at overlapping in-world times, or arriving faster than any recorded Route allows. It writes
   into the continuity inbox of item 49 and never edits a Scene.

109. **Invented calendars and imprecise in-world dates.**

   Every in-world time — Scene `datetime`, Event start and end, Relation and Ownership dates — is a
   Gregorian `datetime`, so Shire Reckoning, a twelve-moon year, "spring of the third year", or
   "before the war" cannot be stored except as a fake modern date. **Needs an ADR:** a per-universe
   calendar definition and a stored precision (year, season, day, minute) that the Timeline,
   narrative-order comparison, and filters read, with Gregorian as the default calendar.

110. **Pagination or windowing for large universes.**

   [list_filters.md](features/list_filters.md#what-this-contract-does-not-decide) leaves pagination open, and
   today every list, tree, details-page section, the Appearance grid, the Scene matrix, and the
   Timeline load every row; the Network already caps itself. **Needs measurements first:** seed a
   universe at the size a long series reaches, record page times and query counts, and page only the
   surfaces that measurably need it, keeping the filter's canonical-query rule.

111. **Replace the unscoped class-level slug finder.**

   The `HasSlug` `method_missing` finder (see its known quirk) serves `db/data` references and tests.
   An explicit `Model.by_slug!(slug, within: universe_or_story)` used by the loader and fixtures would
   remove the cross-universe lookup and the silent typo path; `method_missing` can then raise.

112. **Make `bin/dev` tolerate a missing search engine.**

   Wrap the `meilisearch` Procfile line in a small script that prints how to install it and then
   sleeps instead of exiting, or move the engine to an opt-in `Procfile.search`, so the documented
   "search is optional" stays true for a new contributor (see its known quirk).

113. **Let the documentation tests catch index drift too.**

   `test/docs_test.rb` checks links, anchors, heading ownership, and changelog length, but not the
   indexes this review found stale. Assert that `docs/adr/README.md` lists every ADR file, that the
   backlog's "highest number" sentence matches its largest item number, and that `data_model.md`'s
   stated schema version equals `db/schema.rb`'s. Each is a one-line read and turns a silent drift
   into a failing test.

### Backlog triage — 2026-12-08

The three loose notes that were still under FUTURE WORK became numbered items in this triage. The
Character journey is the only one of those three large enough to need phases; the other two are
small. Item 117 was added the same day: the Location half of the same chronology idea, with the same
three slices as item 114.

114. **Character journey timeline.**

   A per-Character read that answers the first question in [vision.md](vision.md): where a Character
   has been, who they met, and when. It would order the Story's Scenes by in-world `datetime` rather
   than narrative position and, for each Scene the Character is present in, name the Location, the
   other Characters present or speaking, and the linked Event. Nothing new needs storing: Scene dates
   and positions, Scene Locations, the `SceneParticipants` union the
   [Appearance grid](features/appearances.md) already reads, Dialogue speakers, and Event links carry
   it. It is not the per-record change timeline (item 58), which is edit history rather than the
   Character's own story.

   **Slice 1 — research and questions, no code.** Settle what "met" means (present in the same
   Scene, a Dialogue exchange, or a stated Relation), whether the journey covers the selected Story
   or the Character's whole Universe (the Character is Universe-owned), how a Scene with no
   `datetime` is placed, how a Scene with several Locations reads, and whether Event dates order or
   override a Scene's own date. Also decide its access: a read on Character details follows the
   universe rule, while the Narrative order entry sends a guest to sign in. Write the answers into a
   new `docs/features/` document or an ADR before any view work.

   **Slice 2 — design, no view code.** Choose the shape (vertical timeline, table, or map overlay) in
   a static [comparison prototype](visual_design.md#comparison-prototypes) that covers the empty
   states, a Scene with no date, guest and read-only views, both themes, and both widths. The table is
   the accessible equivalent, not a fallback.

   **Slice 3 — implementation.** Build the chosen read on the home slice 1 picked, with its table
   equivalent and a deterministic order. Add model, request, and system coverage, and update the
   owning feature document and the changelog. Structured [Routes](features/routes.md) distances and
   invented calendars make it richer but are not needed for the first delivery.

115. **Read-only Story overview empty copy.**

   An empty Story's cast card still says "Add the first scene to begin" and its Section-tree card
   says "Add the first one to begin" to a guest or read-only member, who can add neither. Give those
   cards a read-only description, the way the Sections workspace already has
   `read_only_empty_description`, and add the Spanish copy. **Single slice:** copy, locale, and a view
   or request test; no design decision.

116. **Photo file-button hover.**

   Bootstrap fills the photo field's `::file-selector-button` on hover from `--bs-secondary-bg`,
   which carries the same value as `--bs-tertiary-bg` in both themes (`#28241e` Dark, `#ece8dd`
   Light), so hovering the picker changes nothing. A visible hover needs a fill that differs from the
   tertiary surface. **Slice 1:** choose that fill against the other form controls in both themes and
   in the empty and chosen states. **Slice 2:** apply it and extend the existing browser case that
   reads the field's fill and label contrast in both themes.

117. **Location chronology timeline.**

   The Location half of item 114: a read that puts the Story's Scenes linked to one place in in-world
   chronological order and, for each, names who was there and why, the author's
   `SceneLocation.role`, and the Events the Scene depicts. The raw answer already exists in
   [Who is here](features/locations.md#who-is-here), but that section reads in narrative order, has no
   dates or Events, and answers from `LocationPresence` scoped to the current Story. The place is a
   Universe record, so the same Story-versus-Universe question applies.

   **Slice 1 — research and questions, no code.** Reuse item 114's decisions on the chronology axis,
   undated Scenes, multi-Location Scenes, and access. Location-specific questions: whether a Scene
   linked to a child Location counts toward its ancestors, whether an Event's dates can place a Scene
   that has no `datetime`, and whether Factions are shown as they are now or left out because a
   present membership is not a historical fact. Decide whether this and item 114 should be one shared
   "record chronology" read rather than two parallel ones.

   **Slice 2 — design, no view code.** Share item 114's comparison prototype and chosen shape where
   possible, adding the Location states: a place with no Scenes, a Scene with no date, a Scene linked
   to several places, and an Event whose dates fall outside its Scene's date.

   **Slice 3 — implementation.** Build the read with a table equivalent, deterministic ordering,
   model/request/system coverage, and the owning document and changelog. Derive both surfaces from
   one query object if slice 1 chooses that, so the Character and Location chronologies cannot
   disagree.

### Visual design critique — 2026-12-08

A UI and graphic-design critique of the **built** Index direction, made by rendering the `dark`
universe at 1440 CSS pixels in Light and Dark and at 390 on three pages, on the owner's Linux
machine. It compares the screens with the [brief](visual_design_brief.md),
[ADR 0047](adr/0047-adopt-index-as-the-visual-direction.md), and
[visual_design.md](visual_design.md). It is one reviewer's judgement, not user testing. Nothing here
is approved. An item with more than one reasonable shape starts as a
[comparison prototype](visual_design.md#comparison-prototypes).

The direction is right and largely delivered: warm paper and ink, serif titles, one solid primary
per header, hairline list rows, scope-coloured rail headings, and honest empty states. The gap is
that several screens still read as **boxes plus instructions** rather than the reference atlas the
brief describes. The first four items close most of that gap.

118. **Story overview: from card dashboard to reference page.**

   The overview is five bordered cards in a two-column grid. One card is nested inside another (Trope
   references). Every card has a kicker that repeats its title (**SECTION TREE / Section tree
   preview**, **RECENTLY EDITED / Recently edited sections**). The grid leaves the right column half
   empty beside the long Section tree. The Sections, Plots, and Scenes counts appear three times: the
   left rail, the structure card, and the Inspector. **Recently edited** lists **Episode 3** twice
   without the parent path that tells them apart. The brief says headings are not boxes and that the
   page should not be a dashboard. **Slice 1:** a comparison prototype of a single-column page with
   hairline-ruled sections, serif `h2` headings and no repeated kickers, the counts once, full Section
   paths, and the tropes as a plain list. **Slice 2:** build it and update `visual_design.md`.

119. **A copy budget: move teaching text out of the reading surface.**

   Density is undone by explanatory prose more than by spacing. Each filter block opens with a
   three-line paragraph. Scene Details puts a help sentence under almost every fact. The Tags tree
   opens with a boxed paragraph that explains the row menu. The Scene board opens with a four-line
   paragraph. The Edit Scene form has a help paragraph under every field, and the tools rail opens
   with a five-line **Universe tools** paragraph. Proposal: at most one sentence of orientation per
   page. Rules that matter only once (filtering does not change records; narrative order is not
   chronology) move behind the info popover the tag details card already uses, or into the empty
   state. `form-text` stays only where it prevents a mistake. Both locales change together.
   **Needs the owner's decision** on which sentences are load-bearing; then one slice per page
   family.

120. **Scenes list: from pill soup to aligned columns.**

   A Scene row carries six pill-shaped objects with the same weight: position, status, Section path,
   Element count, Character count, and tags. **Draft**, **Final**, and **Revised** look exactly like
   a count, so status cannot be scanned. Count pills elsewhere wrap their text in parentheses inside
   the pill (`(2 relations)`), which brackets the text twice. Proposal for `lg` and above: a quiet
   grid with the position, the title and summary, the Section path as plain secondary text, the
   status as a word with a small shape glyph (not hue alone), and the counts as tabular numerals with
   their icons and no pill. Tags stay last. Below `lg` the row stacks as today. This is the Ledger
   borrowing that ADR 0047 left open. **Slice 1:** prototype the current and proposed row with
   filtered and empty states. **Slice 2:** build it, and drop the parentheses from every
   `.record-count`.

121. **Scene Details identity facts match the other details pages.**

   Character Details shows facts as a label at the left and a value at the right. Scene Details
   renders its own `scenes/_show_identity` list: labels sit above values at desktop width, the card
   starts with an empty band, the text runs flush to the card edge, and each fact carries a help
   sentence. The doc says Scene Details uses the same hairline list. Proposal: render the Scene facts
   through `shared/_detail_facts` with the shared spacing, and move the help copy under item 119.
   A small change; no prototype needed unless the photo layout changes.

122. **Stacked navigation strips and the phone header.**

   Edit Scene shows two tab strips one above the other (**Scenes / Scene board**, then **Scene Details
   / Events / …**). The Tags page stacks a segmented control on seven tabs, beside a rail that already
   names the scope. On a phone the Characters tabs wrap and leave **Family Nielsen** alone on a second
   line. The phone header has four navigation triggers (the navbar toggler, **Menu**, **Switch**, and
   **Tools**), and the scope sits on its own right-aligned line. Proposal: one strip per page (the
   record's own tabs win on a record page). On phones, tab strips scroll horizontally with an edge
   cue instead of wrapping, and the workspace bar becomes one row that shows the scope as text and
   holds the three triggers as icon-plus-label buttons. Prototype at 390 and 768 in both languages.

123. **Separate the universe scope hue from the primary.**

   The universe scope `#244a7c` and the primary `#1d4f7a` are nearly the same ink blue. The **Universe
   Bible** heading, the active rail row, every link, and the primary button therefore read as one
   colour, and the scope hue loses the job `visual_design.md` gives it. Story crimson and tools green
   do not have this problem. Proposal: move the universe scope to a hue clearly apart from the
   primary, such as a muted violet-indigo or slate-teal. Measure it at 4.5:1 text on the rail in both
   themes. Small token change; show it in the existing workspace-widths prototype or a palette
   swatch page before changing the token.

124. **Navbar: warm it and quiet its controls.**

   The navbar's `#20242a` is the only cool blue-grey in a warm palette, so it reads as borrowed from
   another product. In Dark its `#101216` is almost the canvas `#171613`, so the bar loses its edge.
   The bell and **Account** are outlined boxes with carets, which gives them more weight than the
   search box. Proposal: a warm ink bar (around `#23201b` Light and `#0f0e0c` Dark) with a hairline
   bottom rule in Dark, and the bell and account as borderless icon buttons that show a fill only on
   hover or focus. Keep the white serif wordmark. Check the search field's composited colours,
   which are derived from the bar colour in Sass.

125. **Typography: a monotonic scale, tabular figures, and the serif fallback.**

   `_theme.scss` sets `$h3-font-size` to `.9375rem`, the body size, while `$h4-font-size` is
   `1.1875rem`. An `h3` is therefore smaller than an `h4`, and `h2` equals `h4`. Counts in pills,
   tables, and the chart are proportional figures, so columns do not align. On this Linux machine
   `fc-match` resolves the serif stack to P052 (a Palatino clone) or Georgia, so the owner never sees
   the Iowan design the direction was judged in. Proposal: a monotonic scale (for example 30 / 22 /
   18 / 15 px for `h1`–`h4`), `font-variant-numeric: tabular-nums` on every count and numeric
   column, and a separate decision on whether to self-host one open-licence variable serif (Source
   Serif 4 or Literata, one woff2 file with `font-display: swap`). The serif decision reverses the
   brief's no-web-font constraint, so it **needs an ADR and the owner's decision**. The scale and
   figures do not.

126. **Tag chips as the Index direction specified.**

   Index specified tag chips as hairline rectangles. The build paints them as filled, fully rounded
   pills in the author's colour. Saturated author colours (**Nuclear Plant** orange, **Turning point**
   red, which sits close to danger) are the loudest objects on the Scenes and Characters lists, and
   they glare in Dark. Proposal: a hairline chip with a square swatch of the author's colour and text
   in the body colour. The colour stays data, legibility no longer depends on the author's pair, and
   the tag editor's contrast warning becomes unnecessary for the chip. Prototype it with pale, dark,
   and saturated tags in both themes.

127. **Scene board cards lead with the scene, not the controls.**

   On a board card, the **Narrative order** label, two arrow buttons, and **Change section only**
   take three times the height of the Scene's title. The title is sans at body size while the column
   heading is a larger serif. A parent Section with no direct Scenes (**Season 1 (0 scenes)**) takes a
   full-width column. At 1440 the two rails leave room for about two and a half columns. Proposal:
   the title first and largest. The writer controls go on one compact row of labelled icon buttons
   whose accessible names keep today's wording; the native `<details>` stays. Empty parent columns
   become narrow. The board page opens with the tools rail collapsed. Prototype it.

128. **Buttons and form controls: small paint fixes.**

   The row menu toggle shows both an ellipsis and a caret, which is two signs for one menu. On
   Character Details the pencil icon touches the **Edit character** label because a gap is missing.
   Form fields on Edit Scene are filled darker than the card they sit in, which on paper reads as
   disabled. Fields are conventionally one step lighter than their surface. The photo field leaves
   about 60px of empty space beneath it when no photo is chosen. In Dark, the active rail row is a
   heavier slab than the same row in Light. Each is a token or class fix, checked in both themes.
   This could be one slice beside item 116.

129. **Tools rail: earn its width.**

   The right rail holds four links, a counter, and the Inspector. Its first block is a paragraph that
   explains the Inspector, and the Inspector repeats counts the page or the left rail already shows.
   It takes 204px on every page, including the board and the analytics grids, which need the width.
   Proposal: remove the intro paragraph (item 119), show the Inspector only when it adds a fact the
   page does not show, and remember the rail's collapsed state per browser so a writer can keep it
   closed. Read the [workspace-width comparison](prototypes/workspace_widths_prototype.html) before
   prototyping, because it covers the rail breakpoints.

130. **Demo photos that look like data, not decoration.**

   The `dark` universe's demo photos are flat violet-to-blue gradients. On Character and Story pages
   they are the most saturated object on screen and read as the decorative gradient the brief
   excludes, so the identity card is judged against a misleading image. Proposal: replace
   `db/photos/dark/*` with representative, licence-clean images (a portrait, a landscape, an
   object), or neutral illustrated placeholders. Then reset the local database as `AGENTS.md`
   describes. Development data only.

## FUTURE WORK

Loose ideas that have not been triaged live here, in any format. When one is taken up, it is
analyzed like the list above, given the next number, and moved under PENDING WORK.
