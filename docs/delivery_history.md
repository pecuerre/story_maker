# Delivery History

The detailed record of what changed in this project and why.
[`../CHANGELOG.md`](../CHANGELOG.md) carries the short form — one or two sentences per entry,
grouped by date and label — and this file carries the long form: the reasoning behind each
change, the alternatives that were rejected, and the verification it went through. The dated
entries below were reconstructed from the repository's Git history through 2026-09-25; the rest
moved here from that file and from the former `resolved_quirks.md` when the two were merged.

**This is a historical record, not documentation of the current system.** Like an ADR, it is
frozen: each entry states what was true when it was written, and it may disagree with the code
today. That is its value — it keeps the reasoning that the current code no longer explains. For
what the system does *now*, follow the subject's owner in the [index](README.md), or read the
code.

Two kinds of record live here:

- **Dated entries** — the project's history, newest date first. Inside one date, entries are
  grouped by label in the legend order [`../CHANGELOG.md`](../CHANGELOG.md) holds and kept in
  reverse chronological order.
- **Resolved quirks and tech debt** — findings that used to live in
  [known_quirks.md](known_quirks.md) and are fixed now. Each is organized around the original
  problem and its resolution. Only *open* findings belong in [known_quirks.md](known_quirks.md).

The label legend and the entry-format rules stay in [`../CHANGELOG.md`](../CHANGELOG.md). They
are linked rather than repeated, so there is one place to keep them current.

## Dated entries

### 2026-12-15

- **[fixed]** **The taxonomy editor opened with focus still behind the dialog.**
  - **The gap.** Backlog item 100's focused accessibility review found that the tree editor claimed
    Bootstrap's focus trap on `show.bs.modal`, before the dialog was visible, and never moved focus
    into the form on `shown.bs.modal`. Opening Add or Edit left focus on the row control behind the
    backdrop; a rejection when repeated stacked duplicate `invalid-feedback` elements and repeated the
    same `aria-describedby` id. The create dialog also opened with both color controls at `#000000`,
    so its live contrast status immediately announced an unreadable 1:1 pair.
  - **The change.** The tree editor now focuses its first field when opening finishes unless the
    reader has already focused a control inside the dialog, restores focus to the error summary when
    a rejection arrived during the opening, and clears prior field errors before rendering a new
    rejection. `ModalFields#taxonomy_tag_fields` carries each tag table's default `#d3d3d3` and
    `#000000` colors as descriptor defaults, so a create starts at the same pair the server would
    store.
  - **The review.** Chromium's accessibility tree confirmed distinct names for the list row's name
    link, `Actions for <record>` toggle, `Details for <record>` item, and the read-only name-only
    route on Characters and taxonomy rows; `test/controllers/characters_controller_test.rb` and
    `test/controllers/record_details_links_test.rb` now pin the toggle and menu labels as well. The
    modal's dialog role, title, required label, focused error summary, error-value retention, and
    refresh focus were checked, with a real keyboard-focus browser case in
    `test/system/taxonomy_tree_test.rb` and Bun cases in
    `test/javascript/taxonomy_tree_controller_test.js`. Live screen-reader speech was not used; the
    broader assistive-technology validation remains item 96.
  - **Verification.** `bun run check:js` (325 tests), `test/helpers/modal_fields_helper_test.rb`,
    and the new browser case pass; the owning `conventions.md` and `features/tags.md` text is
    updated and item 100 is removed from the backlog.

- **[added]** **Scene archive and custom status labels.**
  - **The decisions.** The owner chose a separate `archived` boolean rather than a fourth status, and
    chose custom Story-scoped labels to sit beside the fixed `draft`/`revised`/`final` vocabulary
    rather than replace it. Archive stays distinct from soft delete: it hides a Scene from the
    printable manuscript without changing its order, prose, or fixed status. `SceneStatusLabel` rows
    are managed through their own Story-scoped workspace with JSON draft-aware mutations; deleting a
    label clears it from Scenes without touching the Scenes.
  - **The surfaces.** `SceneFilter` accepts `archived` and `scene_status_label_id`, the Scene editor
    and details page show both facts, list/board/matrix badges mark archived scenes, and the API
    returns and accepts `archived` and `scene_status_label_id`. `Manuscript` excludes archived scenes
    before assembling every scope and final-only choice. The backup data dump carries the new table
    and columns; the story-interchange directory deliberately does not carry either fact. Both demo
    universes include labels and an archived scene.
  - **Verification.** Model, filter, controller, API, manuscript, export, backup, draft-mutation, and
    translation tests; `docs/data_model.md`, `scenes.md`, `exports.md`, `universe_backup.md`,
    `story_interchange.md`, `list_filters.md`, `tags.md`, `development.md`, and `visual_design.md`
    updated; the full Minitest suite passed.

- **[fixed]** **Backup rows came from more than one moment.**
  - **The gap.** `UniverseBackup::Archive` and `DataDump` read tables, joins, projection, and photo
    bytes in separate queries with no surrounding snapshot, so a concurrent edit could leave a
    character's join rows in the archive without its character row.
  - **The change.** `UniverseBackup::Snapshot` wraps the archive read in one transaction (joining an
    existing transaction rather than replacing it), so SQLite WAL serves every query from the same
    snapshot. `DataDump` also builds join rows only for the ids of the rows it actually dumped, so an
    insert between reads cannot leave an orphan join even on the same connection. Missing stored photo
    bytes are still reported as a partial archive rather than aborting it.
  - **Verification.** `test/services/universe_backup/archive_test.rb` covers the new label/archive
    columns, projection fields, and a deterministic mid-read insert that leaves no orphan join; the
    full Minitest suite passed.

- **[fixed]** **Saving an editor dropped a non-taggable grouping tag.**
  - **The gap.** Character, Faction, Item, Event, Location, Section, and Scene forms offer only
    `taggable` tags, while the `*_tag_ids=` writer replaced the whole association; a carried grouping
    tag disappeared on the next save.
  - **The change.** `HasManyTags` now defines each `*_tag_ids=` writer to merge existing persisted
    non-taggable tags with the submitted ids before calling the generated writer, and the Scene's
    custom `scene_tag_ids=` does the same. Submitting a different taggable set still updates those
    assignments normally.
  - **Verification.** `test/models/tag_assignment_preservation_test.rb` covers all seven content
    models, and the Scene and SceneTag model/controller tests now assert preservation alongside the
    existing assignment behavior; the full Minitest suite passed.

### 2026-12-13

- **[added]** **Story word targets.**
  - **The scope decision.** The word-count goals and progress idea offered a per-Story target and a
    per-user-per-universe target. The owner chose the per-Story target as the first slice: a Story
    is already the unit `WordCounts` totals, and it needs no preferences surface or timezone-day
    boundary. A per-user goal remains unstarted work rather than an assumed part of this change.
  - **The shape.** `stories.word_target` is a nullable positive integer set in the Story form. The
    Story page draws a progress bar and its own sentence from `WordCounts#total`; the bar caps at
    100% while the sentence keeps the real count. The target is the only stored value, so the
    existing recount task remains the only repair path for a wrong count.
  - **Verification.** Model tests cover the positive-integer validation and the capped percent.
    Request tests cover saving a target, refusing zero, drawing progress, and showing the
    no-target invitation only to a writer. The Dark and LOTR demo Stories carry a target so the
    state is visible without a manual edit.

### 2026-11-19

- **[added]** **Collapsible tools rail.**
  - **The gap.** Backlog item 82 asked whether the workspace shell's two fixed columns should be
    rebalanced at constrained widths. The comparison page measured the right rail's 204 px against a
    compact rail, a collapsible rail, and a tools drawer below 1400. It recommended the drawer because
    it removes the 1200–1280 cliff without asking the reader to find a control. The owner reviewed the
    page and chose the collapsible rail instead: the compact rail loses too much label column, the
    drawer spends a 42 px workspace bar and a labelled click through 200 px of window widths, and the
    left rail stays at `lg`.
  - **The implementation.** At `xl` and above the rail's own button toggles a class on
    `.workspace-shell`; the same custom property that sets the third grid column drops from 12.75rem
    to 3rem, returning 156 px to the writing column. Every collapsed rule is scoped to
    `.right-sidebar`, because the class lives on the shell and the first version styled both
    navigation columns at once. The collapsed strip hides the intro, the pending panel's change rows,
    and the Inspector, and clips section titles, link labels, and counts rather than removing them, so
    every link keeps its accessible name. The controller adds the matching `title` for a pointer
    reader in place of the hidden label. The pending panel keeps its count as a pill, so pending work
    is stated inside the rail as well as in the top bar.
  - **Why a cookie.** The state is a browser preference of the same kind as the theme and the
    language (ADR 0013), but the control lives in the rail rather than on the settings page, so the
    browser writes it. It is deliberately **not** signed: `AppToolsRail#read` normalizes anything but
    `collapsed` to `expanded`, and a forged value can change only one column's width. The class and
    the button's name are rendered from the cookie on the first request, so the rail does not snap
    from 204 px to 48 px after the controller connects; the controller reads the same cookie on
    connect, so a page Turbo restores from before the last toggle still follows the current state.
  - **Verification.** `test/models/app_tools_rail_test.rb` (3 runs), `test/javascript/tools_rail_controller_test.js`
    (7 cases), and `test/system/tools_rail_test.rb` (2 browser cases, 42 assertions) cover the
    normalized values, the class/label/tooltip/cookie behavior, the width change, that the next
    request still renders collapsed, and that the left workspace rail keeps its own width and labels. The collapsed strip was checked in the running application in
    both themes: 48 px rail, 156 px more main column, no horizontal overflow.

### 2026-11-14

- **[chore]** **Photo file-button theme check.**
  - **The gap.** The 2026-11-13 rendered audit recorded the photo field's **Choose File / No file
    chosen** as the browser's native light control inside the dark form, and backlog item 97 asked
    for a `::file-selector-button` treatment built from the theme tokens.
  - **What the rendered page does.** The button already paints from `--bs-tertiary-bg` — `#28241e`
    in Dark, `#ece8dd` in Light — with `--bs-body-color` ink, because Bootstrap's own
    `::file-selector-button` rule reads that variable. The observation did not reproduce: setting
    the theme through the settings form and then loading a form that carries the photo field paints
    the button dark in Dark and light in Light, empty and after a file is chosen.
  - **Why an audit could read it light.** Not established: the audit switched themes through the
    settings form too, so the answer is recorded as "does not reproduce on this tree" rather than as
    a cause. One way a light value does appear on a dark page is a scripted `data-bs-theme` flip:
    that starts the pseudo-element's 150ms background transition, and a read inside the window
    answers with the outgoing color — light `#ece8dd`, then two intermediate values, then the dark
    one. The application never flips the attribute at runtime, so a writer never sees that state.
  - **The change.** No stylesheet rule was added: a local copy of Bootstrap's `::file-selector-button`
    treatment would be a second owner of the same fact. The delivered work is the browser case in
    `test/system/settings_theme_test.rb`, which reads the pseudo-element's fill and label contrast in
    both themes, and the removal of item 97 from the backlog.
  - **Verification.** The Scene and Story edit pages were checked at 1280 and 390 in both themes,
    and the Characters and Story editor modals at 1280 in both, empty and with a file chosen; the
    label, focus ring, and file name were legible throughout. The full `settings_theme_test.rb` file
    passes (5 runs, 109 assertions) — an earlier run failed the pre-existing guest/switching case on
    a stale read and passed alone and on the rerun — and setting `--bs-tertiary-bg` to the light
    value on a dark page turns the button light, which is the regression the new case catches.

- **[changed]** **Row name links, Details menu, and modal-only taxonomy editing.**
  - **The gap.** Backlog item 77 observed that a shared list's record name is plain text beside a
    separate **Details** action, while the Scene board links its card titles. Whether readers reach
    for the name first was the open question. After reviewing the Characters slice, the owner chose
    the final shape: the name is the visible route for every access level, **Details** moves into the
    writer's row menu, and taxonomy editing stops being inline so every listing edits through the
    same modal. The owner's reader check then found that writers click the name, which validates the
    change and closes the item.
  - **Names and Details.** Every flat list renders its record name through
    `ApplicationHelper#record_title_link` as an `.entity-title-link`; a taxonomy node uses its own
    `taxonomy-name-link`, because a tag's name is a badge rather than an `entity-title`. It covers
    Characters, Items, Events, Relations, Factions, Plots, Canon Rules, Routes, Faction
    Relationships, Ownerships (both endpoints), the Scenes list, the three Scene participation
    workspaces, the Scene Events and Narrative order tabs, the Map's Route rows, the Universe page's
    Story list, the Universe chooser, and both taxonomy and section trees. `record_details_link` is
    now the first item of every writer's menu — `shared/_row_actions` requires a `details_url` — and
    carries the menu's information icon. Read-only members and guests get no menu and navigate by the
    name. The two destinations keep distinct accessible names: the name itself, then **Details** for
    that record. The Scene board's card titles were the comparison case; they now take the same link
    color at rest and hover underline, so a linked title paints the same everywhere.
  - **Modal-only trees.** Inline rename and inline create are gone. The name is a link with
    `draggable="false"` so a native link drag does not replace the row's drag. The page's Add and a
    row's Add child open the same DOM-built editor; Add child presets the parent, and creation appends
    at the end of that parent's siblings. Insert before/after is removed, because the editor has no
    position field and Move up/Move down already order siblings. A create starts from descriptor
    defaults (`taggable` true, `show_in_menu` false, the parent preset) rather than a blank form.
  - **Rejected.** Keeping a visible Details link beside the name: the owner chose the menu, and two
    visible routes competed for the same glance. Replacing the name link with Details: the name is
    the only route a read-only member has. Keeping Insert before/after as inline rows: it is the
    creation path the owner asked to remove. Linking a Scene Element's name: an Element has no page
    of its own. Leaving the anchor in the title's body color: the row would gain a click target
    without a visible affordance at rest.
  - **Verification.** `test/helpers/record_title_link_test.rb`, `record_details_link_test.rb`,
    `test/controllers/record_title_links_test.rb`, `record_details_links_test.rb`, and the rewritten
    taxonomy system and Bun tests cover the name links, the menu item, create defaults, parent
    presetting, and the modal save. The full `bin/rails test` suite passes (3,558 runs, 0 failures),
    `bin/rails test:system` passes (244 runs, 0 failures), `bun run check:js` passes (277 tests), and
    the CSS build compiles. The draft-list browser tests now wait for the editor to close before
    navigating, which the asynchronous save needed once the menu gained an item.
  - **Not verified.** A measured contrast check of both themes was not run; the owner accepted the
    dark-theme link paint by eye. A screen-reader review of the name links, row menus, and taxonomy
    editor is recorded as backlog item 100 for much later. Touch drag was skipped by the owner.

- **[changed]** **Index rollout slice 3: Members and platform pages.**
  - **The gap.** The Members workspace was the last table-shaped workspace. Its access cell carried a
    read-only badge beside a select and Save, and at 390 the select collapsed to **Ac**; the page
    also nested a `.form-surface` card inside a `.surface-card`. The import and universe-delete pages
    had the same double-box shape, and `memberships/new` carried an inline `max-width` style.
  - **The change.** Members is now an `.entity-row` list: the name, quiet access chip, and email are
    the row's copy, and the access select, Save, and Remove sit in the row's action group, which wraps
    under the name at phone widths. The access badge uses the same hairline chip as other status
    values. The add-member form drops its inner card, `memberships/new` uses its form card as the
    page surface, and the import and universe-delete forms sit inside their panel instead of a second
    box; the inline style is gone.
  - **Scope.** Settings, notifications, review requests, change history, collaborators, backups, API
    tokens, discussions, the sign-in and password pages, the public front door, and the universe
    chooser and editor already render the Index tokens and shared patterns; their empty states and
    cards were checked and needed no view change. Items 97–99 remain separate pending defects.
  - **Rejected.** At-phone column stacking for the Members table: a table cannot drop its header and
    keep three interactive controls legible, and the workspace already has one row pattern. Hiding the
    access select on phones: access is the page's only write.
  - **Verification.** Captured at 1440 and 390 in Light and Dark, with Spanish labels where the page
    has them, for Members, add-member, import, and permanently delete: the select stays readable at
    390, the rows wrap rather than clip, and each page has one card. The relevant request suites pass
    (46 runs, 0 failures, 0 skips). Captures are in `/tmp/opencode/visual-rollout/shots/` (temporary,
    not committed).
  - **Not verified.** Operating-system serif substitution beyond Linux, a screen reader, print,
    forced-colors mode, and the populated review-request and draft-detail pages, which the Dark
    development data does not contain.

- **[changed]** **Index rollout slice 2: Story planning workspaces.**
  - **The gap.** The Story workspace's lists and planning surfaces already render the shared tokens,
    `entity-row` rows, and the tab strip, so the remaining differences were the Scenes filter's card
    and one competing solid action. The Scenes filter kept its `content-surface` wrapper and an
    always-visible explanation, and the Sections workspace's **Move scene** submit was a second
    solid primary beneath the header's **Add section**.
  - **The change.** The Scenes filter now uses `.list-filter`, so the kicker and phone behavior match
    the other lists. The grouping form's submit is `btn-outline-secondary`, leaving the header's add
    action as the page's only solid primary. `visual_design.md` states the rule for a body form that
    changes the page's content.
  - **Scope.** Plots, Sections, Scene Details, the Scene editor, the Scene board, the empty overview,
    the Export page, the Timeline, and the comparison page already carry the Index
    treatment; the matrix and appearance grid's horizontal navigation is item 85, and the Export
    page's two scopes are item 84, so neither was restyled here.
  - **Rejected.** Restructuring the Scene row's phone stack to hide counts or tags: the row is
    allowed to grow as its labels wrap, and hiding a fact to save a line would misstate the scene.
    Changing the conflict outlines on Narrative order: the red carries a status meaning, which the
    system reserves for meaning rather than decoration.
  - **Verification.** Captured at 1440 and 390 in Light and Dark, with Spanish labels at 1440, for the
    Scenes list and the Sections workspace: the filter is cardless, the description drops at phone
    width, and the grouping form keeps its focus outline. The relevant request suites pass (176
    runs, 0 failures, 0 skips). Captures are in `/tmp/opencode/visual-rollout/shots/` (temporary,
    not committed).
  - **Not verified.** Operating-system serif substitution beyond Linux, a screen reader, print, and
    forced-colors mode.

- **[changed]** **Index rollout slice 1: Universe record workspaces.**
  - **The gap.** Item 91 carries the prototype's treatment through the workspaces the seven
    representative screens did not cover. The Universe record lists were still painting their
    filters as `content-surface` cards with an `h6` title and an always-visible explanatory
    paragraph, while the reviewed Characters list had already settled the Index answer: a cardless
    block with an uppercase kicker, quiet serif copy, and no description at phone widths.
  - **The change.** `.list-filter`, `.list-filter-title`, and `.list-filter-description` replace the
    Characters-only classes as the one filter treatment. Items, Events, Relations, Ownerships,
    Canon, and the shared taxonomy tree filter now use it, and the Characters filter was renamed onto
    it so there is one vocabulary rather than two. The per-workspace classes (`.item-filter`,
    `.taxonomy-tree-filter`, and the rest) stay as each workspace's hook.
  - **Scope.** The rows, record details pages, Map, and Faction relationships needed no change; they
    already render the shared Index tokens, `record_details`, `entity-row`, and `taxonomy-row`
    treatments. The Scene list belongs to slice 2, and items 97–99 remain separate pending defects.
  - **Rejected.** Extracting one shared filter partial across the seven workspaces: their canonical
    keys, sort allowlists, counts, and summary badges differ, and the behavior contract is owned by
    `features/list_filters.md`. Hiding the description with a narrower `max-width` instead of
    `display: none`: the phone review showed the copy, not the controls, was consuming the screen.
  - **Verification.** Captured in the running app at 1440 and 390 CSS pixels in Light and Dark, with
    Spanish labels at 390, for every changed list: the filter is cardless, the kicker and controls
    survive the phone width, and the filtered state keeps its counts and badges. The relevant
    request suites pass (157 runs, 0 failures, 0 skips). Captures are in
    `/tmp/opencode/visual-rollout/shots/` (temporary, not committed).
  - **Not verified.** Operating-system serif substitution beyond Linux, a screen reader, print, and
    forced-colors mode.

- **[changed]** **Index prototype reviewed and refined.**
  - **The gap.** The prototype entry above built Index into the Rails screens; backlog item 90 then
    asked for the review pass before item 91 translates it into rollout slices — the actual screens at
    desktop, tablet, and phone widths in both themes, Spanish labels, zoom, keyboard focus, the
    system-serif fallback, author-chosen tag colours, and phone touch targets, with the refinements
    recorded and applied to this prototype.
  - **The findings.** Four issues survived measurement. Bootstrap's `.text-danger` kept the light
    theme's `#a32626` in dark mode, which is 2.47:1 on the near-black canvas and dimmed every row
    menu's **Delete** until it was hovered. At 390px in Spanish, **Menú** and **Herramientas** left the
    scope line 119px for 131px of text, so the only place a phone states the current story ended in an
    ellipsis. The row's **Details** link and menu button painted 19px and 30px boxes inside a 46px
    row, short of the 40px touch target the brief asks for. And the Story structure card's kicker
    repeated its heading word for word in both languages — **STORY STRUCTURE / Story structure**.
  - **The change.** `.text-danger` now takes the dark danger text-emphasis (`#f09999`, about 7:1).
    The mobile scope line became a wrapping flex pair: the universe and the story are separate items,
    the separator belongs to the story, and the story moves to its own line whole when the translated
    buttons leave no room; it is right-aligned and the story is prefixed by `·` on its own line. The
    two row controls keep their painted size but gain a pseudo-element hit area at `sm` and below,
    built from the row's own padding so the 46px row and the first-line alignment both survive. The
    structure card's kicker is now **At a glance** / **De un vistazo**. `workspace_locale_test.rb`
    follows the new Spanish kicker.
  - **Kept as they are.** The taxonomy child rows' three-line stack at 390 (the actions stay visible
    and nothing is truncated), the Tags scope/type tab pair (item 99), the 44rem form measure beside
    the wider page header (deliberate reading measure), and the author's saturated tag colours (all
    demo pairs measure 4.50:1 or better; the colours are data, not theme).
  - **Rejected.** Growing every phone row to 54px so the controls could have real 40px boxes — it
    would lose the density the brief asks for; hiding the taxonomy parent label to save a phone line —
    it removes the scope the tree states; and softening tag fills toward the warm palette — that would
    override data the author chose.
  - **Verification.** A per-text-node WCAG audit of the overview, Characters, Tags, Character details,
    Scene details, and Scene editor found no text below 4.5:1 in either theme after the fix, except
    the intentionally disabled **Move up/down** menu items (3.68:1). The Spanish scope line now fits
    119px into 119px in a wrapped pair; English stays on one 132px line. At 390px the row is 46px,
    the two hit areas are about 40px, and `elementsFromPoint` 30px below the **Details** text returns
    the link. Six screens at 390 showed no horizontal overflow, the 720px reflow (1440px at 200%
    zoom) still fits, the keyboard pass shows the 2px primary outline and the buttons' glow once the
    focus transition settles, and Chrome's platform-font query resolves Georgia for titles and prose
    and Ubuntu for UI on this Linux machine. `test/system/index_prototype_review_test.rb` now asserts
    the wrapped Spanish line, the dark destructive colour, and the two 40px hit areas in a rendered
    browser; `workspace_locale_test.rb` follows the new Spanish kicker. The full request suite passes
    (3,547 runs, 0 failures, 13 skips) and the new browser case passes on its own (3 runs, 0 failures).
    The rendered checks are in `/tmp/opencode/visual-index-prototype-2026-11-14/review/` and
    `/tmp/opencode/refine/` (temporary, not committed).
  - **Not verified.** macOS Iowan Old Style, Windows Palatino/Book Antiqua, iOS and Android, a real
    screen reader, forced-colors mode, and print. The browser suite was not the target of this visual
    pass; the unrelated defects in items 97–99 remain open.

- **[changed]** **Index applied as the Rails prototype.**
  - **The gap.** Backlog item 90 asked for Index to be applied to the workspace shell and a small set
    of representative screens, reviewed through real screenshots at desktop, tablet, and phone
    widths in both themes and in Spanish, before any site-wide rollout. The static review prototype
    had fixed the palette, type scale, density, and component shapes; it could not show what happens
    when Bootstrap, the real view markup, and the system fonts render them together.
  - **The change.** `_theme.scss` now carries Index's palette, serif heading stack, base and heading
    sizes, 3–4px radii, 46px row density, and flat component defaults. `_application_custom.scss`
    owns the narrowed rails (232px and 204px), the 1040px content cap, the 50px dark top bar, warm
    surfaces, hairline fact lists, quiet row actions and count chips, and the scope hues as text
    rather than filled sidebar blocks. The Story overview, empty overview, Characters list, Tags
    tree, Character details, Scene details, and Scene editor were checked and adjusted: the
    Characters filter lost its card, the empty-story guide became a quiet surface with a primary
    rule, Scene identity facts became a hairline list, and phone-width Element rows put their
    controls on their own line.
  - **Scope.** The shared tokens reach every workspace page because the shell wraps every page; the
    detailed view work and screenshot review stayed on the representative screens. The remaining
    workspaces are item 91's rollout slices, and the local defects in items 97–99 were deliberately
    not fixed here.
  - **Rejected.** Copying the static prototype's markup wholesale (it is a mock, not the application's
    page patterns or localization); scoping the palette to a body class so other pages kept the old
    tokens (it would have produced two visual systems and hidden real integration problems); and
    treating the phone review as a smaller desktop (the Element row squeezed its prose to one word
    per line until the controls moved below it).
  - **Verification.** The rendered app was captured at 1440, 768, and 390 CSS pixels in Light and
    Dark for the seven representative screens, with a Spanish pass at 1440 and 390; a 720px layout
    (the reflow a 1440px window gets at 200% zoom) showed no horizontal overflow, and the keyboard
    pass found the 2px primary focus ring on the sidebar links. Captures are in
    `/tmp/opencode/visual-index-prototype-2026-11-14/` (temporary, not committed). The full request
    suite passes (`3547 runs, 0 failures`). The full browser suite finishes at 243 runs with one
    timing-sensitive `character_filter_test` failure (and three similar cases on an earlier run);
    every one of those passes when run on its own, so they are recorded as parallel-load flakes
    rather than caused by this change. `test/system/sidebar_scopes_test.rb` now asserts the scope
    hue on the context label and section heading, which is the treatment Index uses.
  - **Not verified.** Operating-system serif substitution beyond Linux, Windows/Android/iOS, print,
    forced-colors/high-contrast mode, a real screen-reader pass, the full appearance-grid and map
    workspaces, and the owner's approval of the prototype. The dark-theme file input remains item
    97's defect.

- **[fixed]** **Members grant browser test follows the row list.**
  - The Index rollout replaced the Members table with `.entity-row` rows, but
    `test/system/membership_access_test.rb` still waited for `td` and scoped its level check to `tr`,
    so the grant journey failed after the access was created.
  - The test now waits for the row by the member's email address and scopes the access select to that
    row. It passes (4 runs, 72 assertions), and the full system suite passes without it (247 runs,
    4,662 assertions, 0 failures).

- **[docs]** **Visual directions exploration.**
  - **The gap.** Backlog item 89 asked for two or three distinct directions on representative
    screens, with palettes, typography, density, component treatments, contrast and font checks,
    tradeoffs, and a recommendation, before any implementation. The brief fixed the aim and
    constraints but deliberately chose no palette, type scale, spacing scale, or shell.
  - **The decision.** Three directions were developed and compared on the same content: **Index**
    (warm paper, system serif titles and prose, ink-blue accent, 46px rows, two narrower rails),
    **Ledger** (cool monochrome, system sans throughout, dense 40px rows, square surfaces, deep-green
    accent), and **Folio** (warm neutral, serif prose, one rail plus a tools drawer, 54px rows,
    rounded cards, plum accent). **Index** was recommended because it matches the reference atlas,
    improves the measured density and hierarchy without changing the page patterns, and carries the
    least rollout risk; the owner chose it on 2026-11-14, and Ledger's tabular treatment and Folio's
    prose measure are named as later borrowings rather than mixed into the direction now.
  - **Where it lives.** `docs/visual_directions.md` owns the proposals, tradeoffs, contrast and font
    verification, and recommendation. `docs/visual_directions_prototype.html` is a self-contained
    review prototype with direction, theme, language, and screen switches; it covers the shell,
    populated and empty Story overviews, Characters list, Tags tree, Character details, read-only
    Scene details, and Scene editor. [ADR 0047](adr/0047-adopt-index-as-the-visual-direction.md)
    records the accepted choice; the brief and the visual-design document point to it, and the
    remaining backlog item prototypes Index before a rollout.
  - **Rejected.** Applying the directions to the Rails app before the owner chose one (it would mix
    exploration with implementation and make screenshots depend on the working tree); web fonts and
    a hosted font service (the brief excludes the dependency, and the system stacks need no loading,
    licensing redistribution, or fallback metrics); a fourth "hybrid" direction (it would hide the
    decision in a mix of all three); and judging the directions from written token tables alone
    (the prototype and screenshots are what show density and hierarchy together).
  - **Verification.** A WCAG 2.x relative-luminance script checked body, secondary, link, button,
    control-boundary, status, and scope pairs in all six direction/theme combinations; every text
    pair passes 4.5:1 and every control boundary 3:1. The prototype was rendered at 1440, 768, and
    390 CSS pixels in both themes in Chrome, with temporary representative-screen screenshots in
    `/tmp/opencode/visual-directions-2026-11-14/shots/`; a label-only Spanish stress mode checked
    the longest interface strings at all three widths. The phone pass caught and removed a top-bar
    overflow before the captures. The doc links were covered by `test/docs_test.rb`; no application
    code, data, or behavior changed.
  - **Not verified.** Real Rails rendering after Bootstrap variables are applied, operating-system
    font substitution, Windows/Android/iOS, print, forced-colors, a real screen reader, participant
    behavior, and the selected direction's eventual Bootstrap translation. The prototype is a
    static mock, not a second application.

### 2026-11-13

- **[changed]** **Rendered-audit hierarchy and feedback fixes.**
  - **The findings.** The rendered audit measured five inconsistencies: a second solid primary on
    every filtered list, a Scene header whose primary came last, three equal outline buttons and a
    repeated count list in the Story structure card, Character rows at 98px beside Scene rows at
    65px, and plain links falling back to the browser's black outline while controls drew the
    application's blue one.
  - **The prototype.**
    - Every flat-list filter's submit is `btn-outline-secondary` (Characters, Scenes, Items, Events,
      Relations, Ownerships, Canon rules, and the shared taxonomy-tree filter), so the header's
      create action is the page's only solid primary. The clear action stays `btn-light border`.
    - Scene details and its five workspace pages lead with their primary action; the back link and
      Discussion follow it. The Universe page keeps draft editing first, because that control is
      page state rather than a destination.
    - The Story structure card replaced its three outline buttons and separate count list with one
      destination row per workspace and its count, joined into the same link. The visible count is a
      bare figure and the accessible name carries `count_with_label`.
    - An empty Story in a direct universe points its header primary at the starting-structure card
      (`#story-start-structure`), so the header and the starting guide recommend the same first
      step. A draft-based universe keeps **Open sections**.
    - `.entity-list .entity-description` clamps to one line, so peer rows with a summary share one
      density; Scene Elements keep two lines because that excerpt is content, not a glance.
    - `a:not(.btn):focus-visible` and `summary:focus-visible` draw the 2px primary outline at a 2px
      offset. Buttons and form fields keep Bootstrap's glow, and a `.btn` is excluded so it never
      gets two rings.
  - **Rejected.** Equalizing rows upward to a two-line reserve kept the summaries but made the
    Scene list taller, against the denser atlas the brief asks for; an `outline-primary` filter
    submit still competed with the solid create action; and a second Apply submit in the header
    would have duplicated the card's form, so the primary is an in-page anchor instead.
  - **Verification.** `bin/rails test` (3,547 runs), `bin/rubocop`, `test/docs_test.rb`, the full
    browser suite, and a Chrome walkthrough of the Story overview and Characters list at desktop
    and phone widths in both themes and in Spanish. The new `visual_hierarchy_test.rb` reads the
    rendered Character/Scene row heights and the computed focus ring; `stories_controller_test.rb`
    covers the empty Story's anchor and the draft-universe fallback. The full browser run produced
    one unrelated draft-badge failure that passed when rerun alone (the recorded intermittent
    system-suite behaviour).

- **[docs]** **Rendered-interface visual audit.**
  - **Scope.** A browser pass over the running development app as the signed-in writer
    `dark@dark`, who owns Dark and Meridian, not a participant session and not a screen-reader
    test. The reference products were not reviewed; the brief's borrowed qualities stand as
    stated there.
  - **Coverage.** Meridian / The Fifth Cabinet (19 sections, 24 scenes, 38,232 words) for the
    populated pages, and a temporary empty Story in Dark for the empty overview (destroyed after
    the pass). Screens: the shell and Story overview, Characters list, Character details, Scenes
    list, Scene details, Scene editor, and the Scene tags workspace. Widths were 1440 CSS pixels
    (the primary reference), 768, 390, and 720 as the 200%-zoom equivalent, with light and dark
    compared at 1440 and Spanish compared at 1440 in dark. Screenshots are in
    `/tmp/opencode/story-maker-audit-2026-11-13/` (temporary, not committed); they are 0.75-scale
    because this browser profile runs at 75% zoom, while the measured layout width was 1440, 768,
    or 390 CSS pixels.
  - **Measured.** At 1440 the left sidebar is 256px, the right tools sidebar 224px, and the main
    column 940px wide. A Character row is 98px tall and a Scene row 65px. The populated Story
    overview is 2,310px tall; its scenes-per-character chart is a 352px scroll box over 544px of
    rows, so its last visible row is cut and the rest need its inner scrollbar. Sampled text
    contrast runs from 4.64:1 to 20.07:1 in light and 5.58:1 to 20.07:1 in dark; the lowest values
    are 13–14px helper and secondary text and the outline-secondary button. No page produced
    document-level horizontal overflow at any tested width; the only boxes past the viewport were
    the closed offcanvas panels.
  - **Hierarchy and density.**
    - Several pages show **two solid blue buttons**: the header's create action and the filter's
      submit (Characters, Scenes, Scene tags). The filter submit is the heavier one inside the
      content area.
    - The header **primary action moves**: first on the Story overview, last after **All scenes**
      and **Discuss** on Scene details, and the third control at 390 where it is full width.
    - The Story structure card offers three equal-weight outline buttons; they wrap to two rows at
      1440 and three in Spanish at 1440.
    - An empty Story's header primary is **Open sections**, while the body recommends **Apply
      structure**; the two starting paths are not aligned.
    - Character details repeats the record name in the page title and the card heading, with
      uppercase kickers (`CHARACTER`, `DESCRIPTION`) separating facts from prose.
    - Character rows at 98px (two-line description) and Scene rows at 65px (one line) are peer
      lists at very different densities.
    - At 390 and at 768 the filter block fills the first screen of the Characters list: no record
      is visible before scrolling. The Scene filter adds four more controls.
  - **Component consistency.**
    - The photo field's file input is the browser's native **Choose File / No file chosen**
      control, so it keeps light OS chrome inside the dark form.
    - A row's **Details** link uses `bi-box-arrow-up-right`, the "open in a new tab" icon, for
      same-tab navigation.
    - Edit controls carry a pencil on Character and Scene but not Story; create controls carry a
      plus on Character and Scene.
    - Scene tags stacks two identical tab bars (**Universe Tags / Story Tags**, then **Section
      tags / Scene tags**) with no visual distinction between the scope switch and the type
      switch.
  - **Chrome and responsive.**
    - The two sidebars take 480 of 1440 CSS pixels, one third of the desktop width, leaving 940px
      for content.
    - The tools panel truncates Spanish **Solicitudes de re…** at its 224px width.
    - At 768 the two-column card grid stays side by side: the Story structure copy wraps to four
      lines in a ~340px card and its three buttons take two rows.
    - At 390 the scope line truncates to **Meridian · The Fifth Cab…**, Scene details' seven tabs
      need three rows, and header actions stack with the primary full width.
    - At 720 CSS pixels (200% zoom on a 1440 screen) the layout is a single column with no
      overflow and the header actions still fit one row.
  - **Focus and interaction.** Every focused control in a 34-step tab tour showed an indicator once
    its 0.15s transition had settled: buttons and form fields draw a 4px blue glow, while plain
    links fall back to the browser's 1.33px black outline. The skip link is first in the tab order,
    and the search field's focus ring is a blue border plus glow. The two visual languages are
    both visible; they are not identical.
  - **What held up.** Scope is explicit in the top bar, the populated Story overview has one
    primary action, the chart keeps a table alternative, the dark outline-button text sampled at
    5.58:1 and 6.54:1 (the 2026-11-12 failure is fixed), and no sampled contrast value or tested
    width failed.
  - **Not verified.** Real participant behaviour, actual screen-reader use, guest and read-only
    views beyond the shared pages, browsers other than this Chromium, print, reduced-motion
    behaviour beyond the existing CSS, every page's tab order, modals, the Scene board, the
    analytics grids, drafts, and export. An accessibility-tree inspection is not a screen-reader
    test.
  - **Process note.** The running container had booted before the day's locale change and served
    stale Spanish, rendering "1 líneas"; `docker compose restart web` corrected it to "1 línea"
    before the Spanish captures. The pass restarted the service for that reason, and the
    temporary empty Story was destroyed afterwards.
  - **Next.** These observations inform the directions exploration; they are not approval of any
    change, and the brief's representative screens remain the comparison set. Observations already
    named by pending ideas — filter weight, list navigation, scope switching, export scope, and
    analytics navigation — should inform those ideas rather than be recorded twice. The three
    defects that do not depend on the direction are now pending backlog items, and the hierarchy
    item was narrowed from reviewing the screens to prototyping their fixes.

- **[docs]** **Visual design brief.**
  - **The gap.** The visual design initiative listed a brief, a rendered-interface audit, a
    directions exploration, and a prototype, but nothing recorded what the workspace should aim at.
    The visual-design document described the built calm writing workspace, and the brief stage left
    the character, the intended user, and the meaning of "modern" as owner decisions.
  - **The decision.** The owner chose a **reference atlas** rather than the calm studio as the aim:
    facts and cross-links lead, density is a feature, type and alignment carry hierarchy, and chrome
    recedes. The primary user is the solo writer keeping one universe consistent, with collaboration
    and public reading retained but not setting density. "Modern" means density and restraint, not
    surface effects. The references are Novelcrafter (the codex is the workspace), Wikipedia
    (summary-first record pages, dense tables), Wikidata (one statement shape read as rows or as a
    table), and the PlotLens/Novilot qualities already recorded by the competitor survey.
  - **Where it lives.** `docs/visual_design_brief.md` owns the users, character, references,
    constraints, and the six representative screens. `visual_design.md` keeps the implementation
    conventions and now names that aim, so the two documents do not restate each other. The backlog
    item is gone, and the section links the brief for the audit, exploration, and prototype that
    follow.
  - **Rejected alternatives.** Keeping the calm writing studio as the stated aim (it describes what
    is built, not what is wanted next), a dashboard-forward or editorial direction, and treating
    "modern" as tactile surfaces or motion. The brief also records that its density target must not
    shrink phone touch targets, break the three page patterns, or hide access state.
  - **What it does not do.** It chooses no palette, type scale, spacing scale, radius, or component
    treatment; it does not restructure the shell; it captures no new screenshots beyond the
    2026-11-12 baseline; and it is not approval for a redesign. The directions exploration and the
    prototype remain pending.
  - **Verification.** `test/docs_test.rb` covers the new relative links and anchors, the single-owner
    heading rule, the `docs/README.md` index, and the changelog length. Documentation only; no
    application behavior changed.

- **[added] Scene Details opens with the prose a writer came to write.**
  - **The gap.** Scene Details put the ordered Elements below a card of a dozen identity facts, and
    the only Edit control for a block of prose was an item in that row's overflow menu, next to
    Delete. A writer returning to continue a scene scrolled to reach the text and then opened a menu
    to change it. Backlog item 76 recorded the shape and asked whether writers compose here or
    import prose from elsewhere; the writing surface this change makes is the answer for the
    in-app path, with file import untouched.
  - **The decision.** The Element section is now the page's first substantive block, above the
    identity card, and the identity facts still close with the drafting contract. Each row shows a
    visible **Edit** button beside Move up/Move down, with an accessible name that includes the
    Element; Delete stays in the menu because it is destructive and is not the action a writer
    reaches for mid-draft. This is the one list row in the application whose editor is not
    menu-only, and the exception is stated in `docs/conventions.md` rather than left implicit.
  - **The editor.** Content is rendered with ten rows, a minimum height, and `field-sizing: content`
    where the browser supports it, so the field grows with the paragraph; the dialog is
    `modal-fullscreen-sm-down`, so a phone's on-screen keyboard opens over a full-screen editor
    rather than over a centred dialog it covers whole. Narration and Dialogue keep the same editor
    and the same server-enforced split.
  - **Unsaved prose.** The shared `modal_form` controller gained an opt-in `guardUnsaved` value. An
    editor that opts in snapshots its submitted values when it opens and compares the live form
    before dismissing; a difference asks in the browser's own confirm, and Cancel keeps the editor
    and every typed character. The comparison is against the opened values, not an empty form, so
    reading a stored Element and closing it asks nothing. No other editor opts in, because the
    guard exists for text that cannot be retyped from the record.
  - **Draft feedback.** `DraftMutation` now leaves `flash[:draft_change]` for JSON responses as well
    as HTML redirects: both end on a page that renders `shared/_draft_remembered`, because a JSON
    editor refreshes itself with a Turbo visit. Before this, a remembered Element create closed the
    modal and returned a Scene Details page that looked unchanged — the Elements list has no pending
    row of its own — and only the navbar count said anything had happened.
  - **Verification.** `test/controllers/scenes_controller_test.rb` covers the page order, the visible
    Edit control, the editor's size and guard attributes, and the absence of Edit from the menu;
    `scene_elements_test.rb` covers the discard confirmation (declined and accepted), the untouched
    close, mention cues surviving an edit, the remembered create's page-level alert, the phone
    dialog, and the read-only list without controls; `modal_form_controller_test.js` covers the
    guard's four paths; `draft_mutation_test.rb` covers the JSON flash entry and its landing page.
    The Spanish keys are in `config/locales/es.yml`, and the generated client-strings fixture was
    regenerated.
  - **What it does not do.** It adds no new editor, no autosave, no draft-pending row for Elements,
    and no change to where prose is imported. It also does not settle whether writers primarily
    compose in the app or import; the backlog question is answered only for the in-app path.

### 2026-11-12

- **[changed]** **An empty Story now explains its two starting points instead of only offering controls.**
  - **The gap.** The Story overview offered the starting-structure picker on an empty direct-universe
    Story, listed Sections, Plots, and Scenes in the structure card, and gave every empty card its own
    copy, but nothing said how those paths related. A draft-based universe removed the picker and
    explained why only inside the counts card, so the limitation read as a missing feature rather
    than as a different building order. The earlier action-hierarchy change deliberately deferred a
    first-session guide to backlog item 75.
  - **The decision.** An empty Story opens with a compact, dismissible alert above the picker. It says
    that a story is an ordered sequence of scenes grouped into sections, then names the two ways to
    begin: choose a starting structure below, or add the first Section and then Scenes by hand. The
    manual path links to both workspaces. A closing sentence says that a template and tags are
    optional and that every created record can be renamed or deleted. In a draft-based universe the
    structure invitation is replaced by a sentence that starting structures are unavailable there,
    and the existing structure card keeps the detailed explanation.
  - **Who sees it.** Only a reader with write access, and only while the Story has no live Sections or
    Scenes. A guest or read-only member is not told to build anything, and the guide disappears with
    the rest of the empty state once the Story has structure.
  - **Why dismissal is page-only.** The guide is not a platform preference and adds no cookie or
    settings entry. It exists only during the empty state, which ends when the writer creates the
    first Section or Scene, so a dismissal remembered across requests would outlive the condition it
    describes.
  - **What it does not do.** It does not validate the first session with real participants, which
    stays in backlog item 96, and it adds no template requirement, default tag, or header creation
    shortcut. The empty cards' read-only copy, which still tells a guest to add records, is recorded
    as a separate future-work follow-up rather than changed here.
  - **Verification.** `test/controllers/stories_controller_test.rb` covers the writer's direct path,
    the draft wording, the populated Story, and the read-only and guest views;
    `test/system/universe_story_test.rb` dismisses the guide in a browser; the Spanish structure
    picker page carries no untranslated chrome. The full Rails suite, `bin/rubocop`,
    `bun run check:js`, and `bin/brakeman` pass.

- **[changed]** **The Story overview offers one next action instead of four destinations.**
  - **The gap.** The page header carried **Open sections**, **Open plots**, **Open scenes**, and
    **Open appearance grid** side by side, repeated three of those destinations in the structure
    card, and put **Open sections** and **Add section** next to each other although both opened the
    same list. A reader had to choose between four equally weighted buttons before the page said
    what the Story was for, and the creation label did not start the creation.
  - **The decision.** The header keeps one primary action chosen from the Story's state: **Open
    sections** while it has no Sections or Scenes, and **Open scenes** once it has either. Sections,
    Plots, and Scenes stay in the structure card, and the appearance grid opens from the
    scenes-per-character card. The header no longer offers **Add section**; the Sections workspace
    owns creation, and the empty section card now uses the same **Open sections** label rather than
    promising a create the link does not perform.
  - **Why writing-forward after the first step.** An empty Story has nothing to write, so outlining
    is the useful first move. Once a Section or Scene exists, the author's next task is prose, and
    the Scenes list is where that happens. The owner chose the context-aware rule over always
    opening Scenes or always opening Sections.
  - **What it does not do.** It adds no creation shortcut and no first-session guide; the latter
    remains a separate review finding. Reader access is unchanged: a guest sees the same primary
    destination, without the write controls.
  - **Verification.** `test/controllers/stories_controller_test.rb` covers the populated and empty
    primary action plus the guest view; `test/system/universe_story_test.rb` checks the single header
    primary and the body destinations in a browser; the Spanish workspace test covers both locales.

- **[changed]** **Pending work is stated in the top bar, and the universe page states it before a
  session starts.**
  - **The gap.** A draft-based universe already stated pending work in the right sidebar's panel and in
    the universe page's header, but both had edges. The tools column is a drawer below `xl`, so a
    reader on a tablet had to open it to learn whether anything was waiting; and the header's count
    rendered only while an editing session was on, although stopping a session leaves the draft open
    (ADR 0027), which hid the work from an author coming back to it. The UI/UX review recorded this as
    item 73, with the placement as its open question.
  - **The decision.** A **Draft** link with a count sits in `.navbar-actions` before the bell, on every
    page, in every expanded viewport. It is offered under the panel's own gate (a signed-in reader in a
    draft-based universe), renders at zero as well as at any count, and reads `draft_preview.count`, so
    it cannot disagree with the universe page or the panel. The universe page's count is now read
    whenever a draft can exist rather than only during a session, so Start/Stop changes the session
    without changing what the page says is waiting.
  - **Why the top bar.** The owner chose it over surfacing the count in the mobile workspace bar and
    over a universe-page-only state line: it is the one statement of pending state that needs nothing
    opened and does not compete with a page's own actions. It sits before the bell because it is
    workspace state, while a notification is addressed to the person.
  - **What it does not say.** Nothing about an editing session or about whether a mutation is
    remembered: every mutation is remembered in this mode whether **Start editing** was pressed or not
    (ADR 0022). The indicator states what is waiting, and the count is the one fact all three surfaces
    read.
  - **Verification.** `test/controllers/draft_indicator_test.rb` covers the count, the zero state, the
    drafts-page current marker, both gates, and the universe page's count before a session;
    `test/system/draft_pending_changes_test.rb` checks the indicator at 1024px while the tools drawer
    is closed and follows it into the draft. This change does not claim participant testing: whether
    authors understand live, pending, Apply, Submit, and Discard remains item 96's work.

- **[fixed]** **A universe profile may link a scene when one Story defines it.**
  - **The failure.** `[[scene:the-window]]` in a Character profile was refused with "only a story
    file can reference a scene" even though the Scene exists, and the character page already renders
    scene links against the Universe's scenes. The validator was stricter than the app it feeds.
  - **The decision.** A file inside a Story still resolves a scene link only within that Story. A
    Universe file has no Story of its own, so it resolves the address across the source and accepts
    it when exactly one Story defines it. Two Stories sharing the address are refused as ambiguous,
    because the details page's lookup could otherwise pick either Scene.
  - **Verification.** `test/lib/story_interchange_test.rb` covers the accepted Universe file, the
    unknown address, and the two-Story ambiguity; the full Rails suite, `bin/rubocop`, and
    `story_interchange:validate` against the real `tcs` source pass.

- **[fixed]** **A remembered change states its result on the page the author returns to.**
  - **The failure.** A draft-based universe remembers a create instead of writing it, so there is no
    record to redirect to; the HTML flow returns the author to the page they submitted from. From the
    full-page Story and Scene forms that page is the blank creation form, and the only evidence
    anything happened was a success-looking toast that removes itself after four seconds and a pending
    row in the sidebar. The 2026-11-12 baseline agent read the blank form as a failed save and
    submitted the Story twice.
  - **The decision.** A remembered HTML mutation now leaves `flash[:draft_change]` — the draft id, the
    action, and the record type — instead of the generic sentence. `shared/draft_remembered` renders it
    as a Bootstrap alert in the page's own flow above the content, naming what was remembered
    ("New Story is in your draft. Nothing is live until you apply the draft.") and linking to the
    draft where it can be applied. The alert does not auto-dismiss; it is closable and leaves on the
    next navigation. `shared/_flash` skips the key so the same entry is not also printed as a toast.
  - **Why the redirect stayed.** The HTML flow's destination is part of the documented response
    contract, and the JSON workspaces have the same no-record problem without a redirect to change.
    The feedback is what the observation was about: the author knew the change had been remembered
    but could not see it, not that they wanted to be somewhere else. Changing where a create lands
    would also move every modal-based inline create away from its list.
  - **Rejected alternatives.** Making the existing toast longer or non-dismissing (a floating alert
    fixed over the page for an indeterminate time competes with the content it is about, and the
    flash stack is a corner overlay rather than page flow); redirecting a remembered create to the
    draft page (it would move inline creates out of the list they were typed into, and the author who
    wants to continue creating would have to navigate back); naming the record in the alert (a
    remembered create has none yet, and the draft's own page prints the values the change carries).
  - **Not this item.** Item 73's broader draft-state indicator, the Start/Stop semantics, and
    Apply/Submit/Discard comprehension remain separate pending work. This change does not claim a
    participant-testing result; it addresses the observation that a blank form plus a transient toast
    was ambiguous.
  - **Verification.** `test/controllers/draft_mutation_test.rb` asserts the flash shape and that the
    redirected page renders the alert with the draft link, and `test/system/draft_pending_changes_test.rb`
    walks the baseline's Story creation in a browser: no toast, no stored Story, the alert naming the
    create, and the link into the draft. The full Minitest suite (3,525 runs), the system suite (234
    runs), and RuboCop over the changed files were run.

- **[fixed]** **A closed modal editor gives focus back to the control that opened it.**
  - **The failure.** The baseline opened the Character editor from the list, saw its Name field
    focused, and after Escape found focus on `body`. Bootstrap 5.3 restores focus only for a dialog
    opened through `data-bs-toggle`; both shared editors call `Modal#show()` from Stimulus, so the
    focus trap deactivates without a restorer. The taxonomy tree's browser-built editor had the same
    gap.
  - **The decision.** Each controller records the initiating control as the editor opens and focuses
    it again on `hidden.bs.modal`. A row's Edit action is a `.dropdown-menu` item that Bootstrap has
    already closed, so the item resolves to its menu's toggle; a control that has left the page is
    skipped; a successful save's same-URL refresh is left to the navigation rather than pulling focus
    onto a row that is about to be replaced.
  - **Rejected alternatives.** Relying on the data API's restorer (neither editor is opened by a
    toggler), focusing the menu item directly (it sits inside a closed menu, so the call lands
    nowhere), and restoring on `hide` rather than `hidden` (focus would move outside while the dialog
    and backdrop are still fading out).
  - **Verification.** The flat-list and tree controller cases cover a plain trigger, a row-menu
    trigger, a trigger replaced by a later open, a trigger removed from the page, and a successful
    save. Browser cases close the Character editor from the list and the details page, and the tree
    editor from a row, then assert focus on the expected control.

- **[chore]** **The faction editor browser test matches the editor's fields.**
  - **The failure.** The case still expected Name, Faction tags, Photo, Short summary, and
    Description, while the editor renders Background color and Foreground color after Name. It
    failed the 2026-11-12 baseline run and would fail CI's system-test job.
  - **The change.** The expected list now names the two color controls in their rendered order. The
    editor was not changed, and the step that fills the form still touches only the fields it needs.
  - **Verification.** The faction editor case passes with the rest of
    `test/system/modal_json_flow_test.rb`.

- **[fixed]** **The Story header wraps its actions inside the page header.**
  - **The failure.** `shared/_page_header` put the copy and the actions in one flex row, but the
    action area carried `flex-shrink: 0`. The Story overview is its widest user — a title, a
    description, and up to eight controls — so the actions kept their intrinsic width, ran past the
    header and into the right sidebar, and squeezed the description to roughly one word per line.
    At 768 CSS pixels the Spanish labels made the same cluster widen the document to 1278 pixels.
  - **The decision.** From `md` up, the copy gets a flexible `18rem` basis and the action area may
    take at most half the row; its existing `flex-wrap` then folds controls onto further lines,
    right-aligned against the same edge. Below `md` the header is already a column, so the
    established stacked arrangement is unchanged.
  - **Rejected alternatives.** Letting the header itself wrap the action area onto its own row
    would have fixed the overlap but moved the whole cluster below the description on every wide
    Story, changing the side-by-side page pattern rather than making it hold. A fixed action width
    would wrap the same controls differently on every page and break the shared pattern for a
    single page's header.
  - **Verification.** `test/system/page_header_layout_test.rb` drives the signed-in Story at
    desktop, tablet, phone, and 720-CSS-pixel (a 1440-pixel window at 200 percent zoom) widths,
    including Spanish and a long title and description, and also checks a second page using the
    shared header. It asserts the actions stay inside the header and main column, the copy does not
    run under them, the description keeps at least 240 pixels, and the document does not scroll
    sideways. Before the change the desktop case measured actions ending at 1338.75 pixels in a
    header ending at 1169.

- **[fixed]** **The dark theme re-tints the outline buttons.**
  - **The failure.** Bootstrap's `button-outline-variant` mixin writes the light theme's color into
    every `--bs-btn-*` variable at compile time, so `.btn-outline-primary` kept `#3454d1` as its
    text and border on the dark canvas. The baseline measured 2.45:1 for primary and 3.10:1 for
    secondary text, and the same values as the control boundary, below both AA targets. Bootstrap's
    dark theme re-tints `--bs-*-text-emphasis` but leaves the outline component pointing elsewhere.
  - **The decision.** One loop over Bootstrap's `$theme-colors-text-dark` re-points the idle text,
    border, hover, pressed, disabled, and focus-shadow variables of every outline variant at the
    dark emphasis color. Hover and the pressed state paint that color as a light fill with
    Bootstrap's contrast-aware text, which stays visible on the dark canvas, rather than the light
    theme's dark fill. The loop is keyed to the dark emphasis map so a new theme color needs no
    second rule, and the light theme is untouched.
  - **Rejected alternatives.** Hard-coding a lighter primary and secondary would fix the two
    reported buttons and leave success, danger, warning, info, and dark broken; changing the shared
    `$theme-colors` would also change filled buttons, badges, and links in both themes.
  - **Verification.** A browser case opens the Story header in the dark theme and asserts the
    computed text contrast against the canvas at 4.5:1 or better and the border at 3:1 or better for
    both variants, then the same for the hovered label against its fill. With the rule disabled,
    the same case reproduces the baseline's 2.45:1. The CSS build, the full Minitest suite, the
    system suite, and RuboCop were run.

- **[docs]** **Visual shell guidance matches the rendered right sidebar.**
  - **The drift.** `visual_design.md` still called Collaboration, Analytics, and AI disabled
    placeholders after the right sidebar had gained live Configuration and Collaboration sections and
    an Inspector, and it omitted the Scene filter's Status control. `development.md` repeated the same
    stale chain in its manual walkthrough.
  - **The change.** The visual document now states the shell's painted structure and points at
    [features/navigation.md](features/navigation.md) for which entry belongs where and which gates
    apply, rather than keeping a second copy of that inventory. The walkthrough now reads
    Configuration → Collaboration → Inspector and includes the Status filter.
  - **Verification.** `bin/rails test test/docs_test.rb` passes, including its link, anchor, and
    heading-ownership checks. Documentation only; no application behavior changed.

- **[docs]** **Visual baseline follow-up triage.** The owner closed the initial walkthrough as a
  partial baseline and deferred its observed issues and the remaining participant and accessibility
  checks as separate pending work; no unperformed testing was claimed as complete.

- **[docs]** **Partial visual and task baseline.**
  - **Scope.** An agent walked the local development app, not a usability-test participant. It viewed
    the public Dark universe as a guest and created a separate private, Wikipedia-mode `UI Baseline
    2026-11-12` universe for the signed-in owner. In that sandbox it created and applied a Story, a
    Character, a Scene, and a narration Element, then reopened the Scene and confirmed the prose was
    live. No existing Story content was changed. A duplicate Story draft caused by a repeated submit
    was dropped with the owner's explicit approval; the sandbox remains in the development database.
  - **Coverage.** Screens were captured under `/tmp/opencode/story-maker-baseline/` (temporary, not
    committed): guest and signed-in states, empty and populated content, desktop, tablet and phone
    widths, and selected light/dark and English/Spanish combinations. The populated signed-in Story
    was checked at 1440, 768, and 390 CSS pixels; Chromium reported device pixel ratio 0.75. A
    synthetic long title wrapped at 390 CSS pixels without document overflow. A reduced-motion
    mobile-menu check found a labelled dialog, Escape dismissal, and focus returned to Menu; the
    Character modal focused its Name field, but after Escape focus was on `body` in two checks.
    Accessibility-tree inspection is not a screen-reader test.
  - **Observed.** At 1440 CSS pixels the populated signed-in Story header's actions extended into the
    right sidebar and its description was compressed to a zero-width box; at 768 CSS pixels in Spanish
    the document was 1278 pixels wide. In dark mode, the Story header's outline-primary text was
    `rgb(52, 84, 209)` on `rgb(33, 37, 41)` (about 2.45:1), and outline-secondary text was
    `rgb(102, 112, 133)` on the same background (about 3.10:1), below 4.5:1 for normal-size text.
    After draft-mode Story and Scene creation the blank creation form reappeared while the remembered
    change was shown in the pending sidebar; the agent mistakenly submitted the Story twice. These are
    observations of this run, not evidence that users hesitated or an exhaustive contrast audit.
  - **Next.** The owner chose desktop as the primary reference, while retaining tablet and phone.
    Address the verified header layout and dark-theme contrast before less consequential visual polish,
    and investigate draft feedback and modal focus in their existing review work. Real participant
    sessions, a writer-only account, actual screen-reader and browser-zoom checks, and the remaining
    role/theme/language combinations are still needed; the baseline stays pending. The known Spanish
    draft-page translation quirk was left for later at the owner's request.

### 2026-11-01

- **[added]** **A record's own details page opens its workspace editor in place.**
  - **The gap.** Characters, Factions, Locations, and Items had no Edit control on their details
    pages, so a reader had to return to the list and use the row menu. `shared/_record_details` had
    carried unused `edit_url`/`edit_label` locals, which could only have rendered a link and there is
    no separate edit route to point at.
  - **The decision.** The details page renders the same editor, not a second form. Characters,
    Factions, and Items moved their modal into a per-model partial that the workspace and the details
    page both render, and `record_edit_control` is the same trigger a row menu uses. A Location
    reuses the tree's browser-built modal by rendering a node-shaped trigger with the same descriptor
    list and prefill payload; its parent options exclude the record and its descendants because the
    page has no rendered subtree for the tree controller to exclude.
  - **Rejected alternatives.** A new `edit` route and page (the modal-edited models deliberately have
    none), and a link back to the list (which is not an editor).
  - **Verification.** Request tests for the writer/guest/read-only contract and the descriptor-prefill
    match, plus browser journeys that open the flat-list and tree editors from a details page and
    save in place.

### 2026-10-29

- **[added]** **A completed import has its own report page.**
  - **The gap.** The write redirected to the Universe with the whole run in a flash: one sentence per
    slice and the full `to_sentence` of every source item reported instead of written. Against a real
    source (`tcs`) that was 375 items and a 9,629-byte notice, and the session cookie grew to 17,667
    bytes.
  - **The decision.** `StoryInterchangeRun` stores the source folder, the Universe name and slug, the
    operator, whether it replaced a Universe, and each slice's `label_key`/`created`/`skipped` answer.
    `Import#call` writes the row inside its own transaction, so a refused or failed run leaves nothing
    and a committed run always has a page at `/import/runs/:id`. The flash is one sentence; the page
    prints every reported id.
  - **The name is copied, not resolved.** A later run replaces the Universe this one created, and the
    soft-deleted row is hidden from the ordinary scope; a page that resolved its Universe to print
    itself would lose the name it has to say. The page links to a live Universe only when one still has
    the slug. This is ADR 0025's stored-sentence trade, applied to a run report.
  - **Rejected alternatives.** Counts only in the flash (short, but the operator loses the list after
    the write), and a bounded sample with "and N more" (the detail the change existed to keep, halved).
    The owner chose the result page.
  - **Verification.** Model, controller, import, ability, translation, and docs tests. The regression
    case appends 300 long canon ids — more than 4 KB of `skipped` ids — and asserts the write answers
    `303` and the page lists the last one. RuboCop, Brakeman, and the full Minitest suite.

- **[changed]** **The backup dump's join-table query is Arel, not string interpolation.**
  - **The warning.** `bin/brakeman` reported one medium SQL-injection warning at
    `UniverseBackup::DataDump#select_join_rows`. Every value was already `connection.quote`d and the
    table and column names were quoted through the connection, so the finding was about the shape of
    the SQL rather than an unsafe value.
  - **The change.** The method now builds an `Arel::Table`, projects `*`, filters the join column with
    `in(ids)`, and keeps `ORDER BY 1, 2` as a literal `Arel.sql`. Quoting belongs to the visitor and no
    row data reaches the string. `bin/brakeman` reports no warnings, and the backup archive suite was
    run.

- **[fixed]** **A large import answer no longer overflows the session cookie.**
  - **The failure.** `StoryInterchangeImportsController#create` put `outcome_message` in the redirect's
    `notice`. The message listed every skipped id, so the cookie store raised
    `ActionDispatch::Cookies::CookieOverflow` while committing the response, after the import
    transaction had committed: the records existed and the operator got a 500. The `rescue Exception`
    in `RequestLogMiddleware` logged it as a 500 and re-raised, which is where the stack trace pointed.
  - **The fix.** The flash is `imports.flash.imported` only; the detail is the run page above. The
    now-unused `imports.flash.written` and `imports.flash.skipped` keys were removed from both locales.
  - **Verified by** the controller case above, which raises the same exception on the old message.

- **[chore]** **The compose test matches the import source mount.**
  - `compose.yaml` had gained `${STORY_INTERCHANGE_SOURCE_DIR:-../tcs.git}:/sources/tcs.git:ro` for
    the import page, while `DevelopmentComposeTest` still expected three volumes. The full suite
    therefore failed on HEAD for a reason unrelated to the import work. The expectation now names the
    mount, including its read-only suffix.

### 2026-10-28

- **[added]** **A Scene carries a fixed writing status.**
  - **The gap.** A Scene could exist or be soft-deleted, and nothing between those two states said
    whether it was still being drafted, being revised, or finished. The export had no way to tell a
    finished manuscript from work in progress.
  - **The decision.** `Scene::STATUSES` is the fixed `draft`/`revised`/`final` vocabulary, stored in
    a `status` string that defaults to `draft`, validated by the model and a database check
    constraint. The owner chose that every existing and new Scene starts as draft, so no Scene is
    backfilled to final and the status stays an author's deliberate label. The Scenes list shows the
    badge, Scene Details states it, and the editor sets it; the list filter accepts it through
    `SceneFilter` and drops an unknown value like any other unusable filter value.
  - **The export.** `Manuscript` gained an independent `final_only` choice, exposed as an unchecked
    **Final scenes only** checkbox on the export page. Unchecked keeps today's complete manuscript;
    checked narrows the loaded Scenes to `Scene::FINAL_STATUS` before the Section tree and prose are
    assembled, and an all-draft Story states that it has no final Scenes yet. The scope still decides
    what a printed Scene carries.
  - **Rejected alternatives.** A `final` default for every Scene would need no backfill but would make
    a new Scene print before the author had decided it was ready. Treating the archive as a fourth
    status would conflate "not ready" with "deliberately withheld from this manuscript"; the backlog
    keeps that as a separate decision. Making the export final-only by default would silently change
    the existing complete-manuscript output.
  - **Verification.** Model, filter, controller, API, manuscript, export, translation, and demo-data
    checks; the full Minitest suite, RuboCop, and Brakeman. The disposable development database was
    reset and the two demo universes loaded after the manifest statuses were added.

- **[added]** **A Story can start from a code-owned Section/Scene shape.**
  - **The gap.** A new Story was an empty shell whose Sections and Scenes had to be created one at a
    time, so the application offered no answer to "where does this story begin?".
  - **The decision.** `StoryStructureCatalog` is a two-entry, code-owned catalogue in the spirit of
    `TropeCatalog`, and `StoryStructureApplier` turns one entry into ordinary records: each act is a
    `Section`, each beat is a `Scene` in that Section, and the beat's guidance becomes the Scene's
    starting description. The apply locks the Story, re-checks that it has no live Sections or
    Scenes, and creates every record through `PositionedResourceOrder` inside one transaction.
    [ADR 0040](adr/0040-story-structures-are-a-code-owned-starting-shape.md) owns the ownership
    decision, and [the feature document](features/story_structures.md) owns the current rules.
  - **Rejected alternatives.** A Universe-owned template table would need a migration, editor, policy,
    and tests before a single template could be applied; a user-saved Story skeleton has the same
    cost plus a copying decision. Treating a beat as a Section or a note loses the narrative Scene
    sequence the feature exists to seed. Remembering the batch in a draft-based universe cannot work
    while one `DraftChange` names one record and each Scene points at a Section the draft has not
    created yet, so the first slice refuses there.
  - **The surfaces.** The Story page offers the picker only on an empty Story in a direct universe,
    with each entry's acts and beats in a closed `<details>` preview. The apply is
    `POST /u/:universe_slug/s/:story_id/apply_structure`, follows the HTML redirect flow, and states
    the direct-universe restriction where the control would otherwise be.
  - **Verification.** Catalogue, applier, controller, CSRF, and Spanish chrome coverage; the full
    Minitest suite, RuboCop, Brakeman, and the translation key checks.

### 2026-10-27

- **[added]** **A Scene depicts several Events through its own ordered link rows.**
  - **The gap.** `scenes.event_id` could say that a Scene depicted one Event, but not that a
    conversation, a remembered meeting, and the fallout of an earlier Event can all be staged in the
    same narrative unit. It also had nowhere to record *how* the Scene used the Event, and no order
    among several.
  - **The decision.** `SceneEvent` is a scene-owned join row with a nullable free-text `role` and a
    flat contiguous `position`; live `[scene_id, event_id]` is unique and the row soft-deletes with
    its Scene. The column, the association, and the Scene form's single Event selector were removed.
    The reasoning and the rejected alternatives are in
    [ADR 0038](adr/0038-a-scene-depicts-events-through-ordered-links.md).
  - **The surfaces.** A new **Events** tab (`/scenes/:id/events`) is the read page and the JSON modal
    editor, with Move up/down maintaining the order; Scene Details lists every linked Event with its
    role; Event details finds a Scene through the shared `SceneAppearances` union. The Scene API now
    returns an ordered `events` array and no longer accepts `event_id`.
  - **The comparison.** `NarrativeComparison` places a Scene by the earliest linked Event the
    Timeline can place, with link order breaking a tie, and reports a conflict only when the Scene's
    own `datetime` is outside **every** claiming Event. With one link this is exactly ADR 0037's
    behaviour.
  - **Verification.** New model, controller, system, draft-mutation, and CSRF coverage; the existing
    Scene, appearance, loader, registry, ordered-sequence, and locale suites updated. `db:demo:check`
    passes for both universes and the local development database was reset and queried to confirm the
    multi-link rows, roles, and the dropped column.
  - **Deliberate break.** A draft remembered before this change names `event_id` for a Scene. The
    model has no such writer, so `DraftIntegrity` reports that change as unreadable and the author
    drops it or discards the draft; nothing is silently reinterpreted. The schema-only migration by
    [ADR 0003](adr/0003-disposable-schema-and-seed-data.md) re-sources the disposable links from
    `db/data/` rather than backfilling a table.
- **[chore]** **The Universes system test's entity counts.** Aligned the browser test with the counts
  the factions fixtures and the controller test already expected (15 and 5 rather than 13 and 4); the
  assertion had been stale since that fixture change.
- **[docs]** **The Scene-to-Event decision and its owners.** Added ADR 0038, updated Scenes, Events,
  `data_model`, `i18n`, and the ADR index, and removed the completed backlog item.

### 2026-10-25

- **[added]** **A draft's author can drop one remembered change instead of discarding the whole draft.**
  - **The gap.** `DraftIntegrity` refuses a run that holds a change the applier cannot read, and
    before this the author's only way out was **Discard** — closing the draft and throwing away every
    other change with it. A conflict already had a per-change answer on the resolution page
    (**Apply theirs**), but a change the applier cannot interpret never reaches that page.
  - **The control.** `DraftChangesController#destroy` serves
    `DELETE /u/:universe_slug/drafts/:draft_id/changes/:id`, and every row of `drafts/_change` carries
    a confirmed **Drop this change** while the author's own page passes it the draft local. The change
    row is deleted, not marked; no outcome row is stored because no apply run happened. Only a
    working draft (`Draft#draft?`) permits it: a submitted draft belongs to the reviewer, and an
    applied or discarded one is history. The draft is read as its own author's and the change through
    that draft, so a cross-author or cross-draft id is a 404. Dropping the last change leaves an empty
    open draft rather than closing it. [ADR 0036](adr/0036-a-remembered-change-can-be-dropped-before-it-is-applied.md)
    owns the decision and the rejected alternatives.
  - **What the refusal says now.** `drafts.damaged.lead` names the way out: drop the changes the notice
    names, then apply the rest. The applier still refuses to guess at an unreadable payload and still
    writes nothing on that run.
  - **Verification.** `bin/rails test test/controllers/drafts_controller_test.rb` (70 runs),
    `test/controllers/csrf_mutation_test.rb` (26 runs, including the new tokenless `DELETE`),
    `test/docs_test.rb` with the draft journey, pending-list, panel, and integrity suites (66 runs),
    and the browser case in `test/system/draft_workflow_test.rb` (confirmation, drop, and the remaining
    change) pass. `bin/rubocop` and `bun run check:js` pass. `bin/brakeman --no-pager` reports only the
    already-recorded weak `ListFilter` SQL warning. The full `bin/rails test` run is
    2,901 runs with the two known Story/photo expectation failures already recorded in the backlog,
    and nothing in this change's suites.

- **[added]** **A Location's details page now says who is there, derived from Scene presence rather than stored.**
  - **The decision.** The earlier profile slice left "who is here" pending because it is not a
    property of a Location: the same place holds different people at different moments. The owner
    chose to derive it from the existing Scene links instead of adding a second presence model. No
    table, column, route, or mutation was added; a place's presence is a read.
  - **The unit is the Scene, not a snapshot.** `LocationPresence` lists the Scenes of the current
    Story that link the Location, in narrative order, and each row is that moment: the author's
    `SceneLocation.role` for how the place is used, the participants, and the factions they bring.
    A Scene with the Location but nobody in it is still a row, because the Scene still happens
    there; a Location with no Scene in the Story says so.
  - **Individuals are the existing union.** Participants come from the same two sources the Scene
    Characters tab already reconciles — a stored `SceneCharacter` link and a derived Dialogue
    speaker — and one person is one row even when both apply. The link's free-text role is shown as
    the reason for being there; a speaker with no link and a linked person with no role each say so.
    The union's grouped speaker query was extracted as `SceneParticipants.speaking_pairs`, so both
    forward and reverse reads use one definition instead of two copies.
  - **Factions are members, not a second link.** There is no Scene-Faction record (ADR 0033), so a
    faction is present because a present Character belongs to it. The page states the consequence
    in the docs: membership is read as it is now, and a faction with no named individual cannot
    appear. The membership read is a single joined query because the scoped HABTM association
    cannot be joined or eager-loaded.
  - **A multi-Location Scene repeats its people.** A `SceneCharacter` names the Scene, never one of
    its places, so a Scene that links two Locations reports the same participants at both. This is
    a real boundary of the current model, documented rather than hidden; an author who needs two
    groups at two places writes two Scenes.
  - **Story scope and cost.** The section follows `Current.story` and never falls back, exactly as
    "Appears in scenes" does; without a Story it asks for one. A fixed handful of grouped queries
    answer the page regardless of how many Scenes link the place, and a query-count test pins that.
  - **Verification.** `LocationPresenceTest` covers ordering, the source union, faction derivation,
    empty Scenes, the multi-Location boundary, Story scope, and the fixed query count;
    `LocationPresenceSectionTest` covers the rendered rows, the empty states, and the guest view;
    the Spanish locale test covers the section's untranslated-story prompt.
- **[added]** **A Location now carries a prose profile, and "who is here" was deliberately left with Scenes.**
  - **The split.** The backlog request held two unrelated shapes of data: eighteen prose profile
    answers about the place itself, and a live answer to who is currently there and why. The second is not a property
    of a Location — the same place holds different people at different moments — so it belongs to the
    Scene presence links that already record Character, Item, and Location participation. The profile
    half shipped now; the scene-derived half is still pending, and the backlog item was trimmed rather
    than deleted so its number keeps its meaning.
  - **The columns.** Eighteen optional `text` columns group as sensory (five), layout (five),
    significance (one), history (three), and control and access (four). Every one may be blank, matching
    the project's rule that profile-like content is never required; the only real field remains the
    name. `Location::PROFILE_FIELDS` is the ordered list the editor descriptors, details facts, filter
    columns, search body, and API all read, so the next column is added once.
  - **Two lists, on purpose.** Strong parameters name the eighteen attributes individually instead of
    splatting the constant, because `TranslationsTest` scans `params.expect` for payload keys and proves
    each has a locale label. A controller test writes every field through one update, which is the
    assertion that the hand-written list and the constant cannot drift.
  - **The page.** The details page renders the answers as ordinary `detail_fact` rows in the identity
    grid, following the Character profile precedent instead of inventing a grouped profile section. The
    labels carry their group (`Sensory: sight`, `Control and access: restrictions`) because the grid is
    flat; an untouched answer uses the shared blank copy rather than a bare row.
  - **Search and the API.** `Location#search_description` joins the description and every profile answer,
    the list filter narrows by the same columns, and both the workspace JSON and the bearer-token API
    return every field, blank ones included, so consumers see a stable shape.
  - **Verification.** Model, filter, request, API, modal-descriptor, and Spanish-locale tests cover the
    new fields; `UNIVERSE=dark|lotr bin/rails db:demo:check` passed, and `script/demo reset dark lotr`
    rebuilt both local universes with populated and blank profiles. A system test edits two answers
    through the browser-built tree modal and reads them back from the details page.
- **[added]** **A development-only Compose onboarding path was built and verified.** `Dockerfile.dev` installs the pinned Ruby/Bun toolchain and builds CSS without using the production image's runtime entrypoint. Its first `docker compose up --build` exposed that the locked `selma` gem needs `libclang` for bindgen; adding `libclang-dev` made the gem bundle complete. `compose.yaml` publishes port 3000 on loopback, stores `storage/` in a project-scoped named volume, and checks `/up`. `bin/docker-dev-entrypoint` prepares the development schema, loads the Dark demo universe only when none exists, and starts Rails; it never resets the persistent volume. A fresh image and volume passed CSS, migration, demo-data (Dark with three Stories), persistence-mount, and HTTP 200 `/up` checks. Structural Minitest coverage also passes, and the matching backlog item and known finding were closed.
- **[changed]** **The Compose development password is available on every container start.** The database stores only a password digest, so a later start could not repeat the one-time generated value. The development entrypoint now saves it with mode `0600` in the Compose-only storage volume, supplies it to the guarded demo loader, and prints the local sign-in on startup. The existing volume's password was carried over from its first-load log before recreating the container, so the demo accounts kept their working credential; no password was added to the checkout.
- **[changed]** **The running Compose app now follows source and CSS edits.** Only `app/` and `lib/` are mounted from the checkout, keeping `.env`, Rails keys, and host storage out of the container. Foreman runs the existing Rails development server and CSS watcher together: Rails reloads application and autoloadable library code, and the watcher rebuilds Sass output as stylesheets change. Gem/Bun dependency and container configuration changes still require an image rebuild, which agent instructions now handle as part of the task. The browser still needs a refresh; no live browser reload service was added.

### 2026-10-22

- **[changed]** **The Universes index shows story and entity counts and recent activity.**

  - **The problem.** The landing page listed each universe's name and visibility, so choosing a workspace meant opening each one to see whether it held anything useful. Backlog item 7 asked for story and entity counts, recent activity, and a clear "Open universe" action — visibility and the open action already existed, so the change was the two new columns.
  
  - **The counts.** `Universe#summary_counts` returns stories, entities (characters, locations, events, items, relations, and ownerships — stories stay separate), and `activity_at`, the newest `updated_at` among everything counted. Every figure reads live rows through the default scope, so soft-deleted records never appear, and `public?` never enters it: authorization is handled upstream, by `visible_universes`, so a row is rendered only for a universe this request's user may already read.
  
  - **The cache.** The hash is held by `MenuCountCache` under `menu-counts:1:universe_summary:<id>` for an hour, the same store and TTL as the sidebar menu counts. Rendering the index touches each universe's entry once: a cold render fills it (seven counts and seven maximums per universe, once), and a warm render issues none. The alternative — eager-loading every counted association — loads all of every universe's records into memory on every render, so the cache is the cheaper bound.
  
  - **Invalidation.** New concern `InvalidatesUniverseSummary` is mixed into Story, Character, Location, Event, Item, Relation, and Ownership, and expires both universes' entries whenever a counted record is created, destroyed, saved, or moved between universes — soft deletes and restores expire through the save, and a move expires the previous universe too (tracked in `before_update`, deleted in `after_commit`, exactly as `InvalidatesMenuCounts` does). No schema, model, or demo-data change was needed: no new columns, no new `db/data` files.
  
  - **Verification.** `test/controllers/universes_controller_test.rb` covers the rendered counts, the activity cell, an empty universe (zero counts, no activity), the guest boundary (public universes only), and that a second render issues no new count queries against the counted tables. `test/models/menu_count_cache_test.rb` covers the fill, the warm-cache no-query read, and invalidation on create, destroy, touch, move, and soft delete. `test/system/universes_test.rb` covers the browser view.

### 2026-10-18

- **[added]** **The Relations and Ownerships lists narrow by text, tag, and order.**

  - **The text reaches the record's endpoints, not just its own columns.** A `Relation`'s label is
    `"A → B"` and an `Ownership`'s is a translated sentence, and neither is stored, so a `LIKE` on
    the record's own `name` would miss a reader who types a character's name — the common case. The
    new shared `ListFilter#narrowed_by_linked_text` searches the record's own columns and the named
    columns of each `belongs_to` endpoint. It reaches them by **subquery rather than by joining**
    their tables: a join would put a second `id` and `name` into the statement and make the
    unqualified `ORDER BY id` every sort ends with ambiguous, so the subquery is what keeps the new
    narrowing composable with `#sorted` unchanged.

  - **The composed sentence is deliberately not searchable.** `Ownership#display_label` is
    translated chrome — `"X owns Y"` in English, `"X posee Y"` in Spanish — so matching its words
    would be a search that quietly means something only in the language it was written in. The two
    endpoint names are what a reader types; the sentence is not faked into a third, unindexable
    column. `docs/features/list_filters.md` now owns this rule.

  - **A filter survives the re-render.** Both controllers re-render `index` from a rejected create or
    update, so `create` and `update` were named on `filters_list_with` and the failure branch builds
    the filter and the narrowed list before rendering, exactly as `index` does. `destroy` was named
    too and returns to `filtered_list_path`, so deleting from a narrowed list stays on it. The
    **success** redirects still go to the unfiltered list: a record a reader just created or edited
    may not match the active filter, and hiding it would be worse than dropping the filter.

  - **Tag selectors are paths, so `RelationTagPaths` and `OwnershipTagPaths` were added** — the same
    value-object shape as the existing four. That grows the duplication the delivery history already
    recorded as deferred; consolidating the six path classes is still a separate change and was not
    made here.

  - **Verified** with `test/models/relation_filter_test.rb`,
    `test/models/ownership_filter_test.rb`, and the extended
    `test/controllers/relations_controller_test.rb` and
    `test/controllers/ownerships_controller_test.rb`, plus `test/models/translations_test.rb` for
    the new keys in both locales.

### 2026-10-15

### 2026-10-16

- **[added]** **The Characters list is the first one a reader can narrow and reorder.**

  - **A sort is the reader's choice and never a renumbering.** `SORTS` maps a query value to a column
    order and nothing else: the request never names a column, and a value outside the allowlist is
    dropped and reported like any other unusable filter value, because a hand-edited URL must not
    decide what a list is ordered by. Three rules then hold wherever a sort appears, and they are in
    the live contract rather than here — an order is never written, so it cannot renumber a
    maintained sequence; every order ends with the same `id` tiebreaker, so two records that tie
    cannot swap between requests and make one shared link show a different list each time it was
    opened; and the default order is never spelled out in the URL, because it is what the link means
    when `sort` is absent.

  - **`position` is deliberately absent from the Characters sort allowlist.** A Character has a
    `position` column, so it looks like an obvious fourth order — and it would be wrong. The flat list
    is every character in the universe while `position` is a sibling order inside one branch of the
    hierarchy, so sorting by it interleaves unrelated branches into an order that means nothing to a
    reader. The hierarchy is read on the tree, and `maintains_sibling_positions_for :character` is the
    only thing that writes that order.

  - **`active?` and `narrowed?` are two questions, and only a sort separates them.** Two behaviours
    asked the second question and got the first one wrong: the empty-result message, and whether a
    list still shows the reader's own pending rows. A sort selects nothing, so it can neither empty a
    list nor exclude a record — a reader who only reordered the list must not be told nothing matched,
    and must not lose the pending rows they can still act on. Both are pinned in
    `draft_pending_list_test.rb`, where the filtered case and the sorted-only case sit next to each
    other because the difference between them is the whole point.

  - **The tag filter validates against every tag, not the editor's assignable ones.** The index
    already loaded `taggable: true` tags for the modal, and filtering against that list would have
    been the path of least resistance: it was one line instead of two. It is wrong, because a
    `taggable: false` grouping tag cannot be assigned in the editor yet is carried by real records, so
    validating against the editor's list would drop a tag that is really in effect. The controller now
    loads every tag once, selects the assignable subset from it for the modal, and hands the whole
    list to the filter. `character_tags(:character_tag_two)` is not assignable and a Character does
    carry it, which is what makes it the fixture that proves the rule.

  - **A hierarchical tag is named by its path.** A filter that offers two "Winter" tags under
    different parents and labels both "Winter" is unusable, so `CharacterTagPaths` builds the
    root-first paths the selector and the summaries read. That is the **fourth** implementation of the
    same value-object shape after `SectionPaths`, `SceneTagPaths`, and `LocationPaths`; consolidating
    them is a separate change and was not made here.

  - **Verification.** `bin/rails test` — 2,312 runs, 0 failures. `bin/rubocop` — 499 files, no
    offenses. `bin/brakeman --no-pager` — 0 security warnings.

- **[fixed]** **The Scene filter's reorder case no longer races the Turbo navigation behind it.**

  - **The symptom.** `SceneFilterTest` failed at roughly three runs in six, always the same way: after
    clicking **Clear filters**, waiting for the three scene titles to reappear, typing `three` and
    submitting, the URL came back as the bare `/scenes` with an empty search box instead of
    `?q=three`. The screenshot is the tell — it is the cleared page, not a filtered one.

  - **The cause was in the test, and the proof was that it was in the test.** `assert_scene_titles`
    polls the titles, and the titles can match a moment before Turbo's replacement for the clear has
    landed. The `fill_in` then types into a form that re-render is about to discard, and the next
    submit sends an empty filter, which the server quite correctly canonicalises to the bare path.
    Nothing in the application was wrong: the request suite is green, and a byte-identical copy of the
    test file under a different class name failed at the same rate, which rules out the change under
    test. Waiting for the *new* document — an empty `scene_filter_q` field, which only the replaced
    page has — takes it from three in six to eight in eight.

  - **The new Character filter test had the same defect and was fixed the same way.** It typed and
    pressed Enter and then selected an order and submitted again, so it raced its own first navigation
    and was intermittent too. It is now two tests with one navigation each, and it restores the
    browser window in a teardown because Capybara keeps one window per process and a test that
    narrows it was changing the viewport for every test after it.

  - **Verification.** `SE_CHROME_NO_SANDBOX=1 bin/rails test` over both filter files — 8 runs, 0
    failures. The reorder case alone, eight consecutive runs — 8 passed, 0 failed.

  - **What the browser suite cannot tell you in this container.** Run as
    `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=1 bin/rails test:system`, the suite was green at 188
    runs early in the change. Over a long session the failure set became random — TaxonomyTree, then
    Discussion, SettingsStartPage, SceneElements, DraftWikipediaJourney, 18 to 24 failures at a time —
    and every affected file passes when run on its own immediately afterwards. That is accumulated
    Chrome and WebDriver processes, not the code: each browser file is green in isolation and the
    request suite never varied. **A full-suite browser run late in a session is not evidence about
    this change**, and the two filter files were verified together and separately instead.

- **[added]** **A list filter is one contract instead of a per-workspace decision.**

- **[added]** **Locations and all eight tag taxonomies narrow by text and tag.**

  - **No sort on a tree.** The trees are drag-sorted on `position`, and `HierarchyIndex` hard-codes
    `[position, id]`, so a reader-chosen order would show a sequence the drag control contradicts.
    `ListFilter#sortable?` answers false for every tree workspace, the URL never carries a `sort`
    key, and narrowing never reorders the tree. `docs/features/list_filters.md` now states the rule,
    and the Scene list was already the precedent: it keeps its own order and offers no sort at all.

  - **One count on the badge.** The per-taxonomy views issued a fresh `.count` while
    `TagsController` read `hierarchy.records.length`, so the two disagreed. With filtering, the badge
    reads the narrowed count — how many records the filters show — matching the flat lists, and the
    filter area says "Showing X of Y" while a filter is in effect.

  - **One filter area for every tree.** `shared/_taxonomy_tree` now draws the search area, an
    optional tag select for Locations, the active-filter summaries, and the no-match state. Pending
    creates render as `.taxonomy-pending` nodes and disappear while a filter narrows the tree,
    because a remembered create names no record and cannot match a text or tag filter.

  - **Verification.** `bin/rails test` over the nine new filter models, the Locations and tag
    controller suites, and `test/docs_test.rb` is green. The filter is an ordinary GET form, so no
    JavaScript changed and `taxonomy_tree_controller.js` is untouched.

### 2026-10-15

- **[added]** **A list filter is one contract instead of a per-workspace decision.**

  - **The extraction was the point, not a refactor for its own sake.** The backlog item needs a filter
    on Characters, Items, Events, Relations, Ownerships, Locations, and the taxonomy trees, and the
    only one that existed was the Scenes list. Seven workspaces about to grow the same `LIKE`, the
    same subquery through a scoped inverse association, and the same rescue around `Date.iso8601` is
    how one contract becomes seven that drift. So `ListFilter` and `FilteredListQuery` were written
    first and `SceneFilter` became a subclass, rather than the other way round — a base written
    after the second workspace would already have been a base with two divergent assumptions in it.

  - **The proof of an extraction is that the test file was not edited.** `SceneFilter`'s own eleven
    tests were left byte-for-byte unchanged, which says more than adding tests beside them: if the
    shared narrowing had changed what a tag filter, an inclusive day range, or a dropped value does,
    that file would have failed. It caught one real difference on the way — a list of records is now
    matched by an explicit `identifier:` rather than by `to_s`, because a Section is filtered by an
    id while a tag is filtered by the record that id names, and the first version silently matched
    nothing.

  - **What was deliberately left out matters as much as what was shared.** Ordering is a workspace's
    decision and the base never touches it, because a filter that renumbers a positioned sequence is
    a different feature. Neither is the boundary: `Search::Scope` answers "what is this universe",
    and a list filter is already inside the one its controller resolved. Nor pagination — nothing
    here pages, and a filter that assumed a page size would be wrong the moment a workspace added
    one. `docs/features/list_filters.md` states these, so they are owned by a live document rather
    than only by this frozen record.

  - **One fact, one home, enforced by the suite.** The shared rules moved out of `scenes.md` into
    their own document and the Scene page was cut down to what is that list's alone — its keys, its
    narrative-order rule, its totals from the whole sequence, and its two empty-state sentences.
    `test/docs_test.rb` fails on a section heading owned by two documents, and it caught the first
    draft of this work trying to reuse `search.md`'s heading for the new document's rule list.

  - **Verification.** `bin/rails test` — 2,272 runs, 0 failures. `SE_CHROME_NO_SANDBOX=1 bin/rails
    test:system` — 183 runs, 0 failures. `bin/rubocop` — 492 files, no offenses. `bin/brakeman
    --no-pager` — 0 security warnings. The browser suite needs that environment variable here:
    without it Chrome runs unsandboxed in this container and the suite fails randomly across
    unrelated tests, which is how a first run reported sign-in and draft-badge failures that a
    filter refactor cannot cause.

- **[security]** **A request now acts on the object it authorized, and a universe's settings form
  cannot be turned into a cross-universe write.**

  - **The finding was filed as a footgun and was actually an escalation.** The open list recorded
    that "universe and story authorization objects are looked up more than once" and said plainly
    that "no deterministic exploit was demonstrated". Re-reading the finding against the code before
    acting on it — which `known_quirks.md` requires of every entry — produced the demonstration the
    entry said was missing. A number is a position in that list, so the entry cannot be cited by
    number; what it called a footgun has to be described in full here.

  - **What was duplicated.** `ApplicationController#set_current_universe` resolves
    `Current.universe = Universe.find_by!(slug: params[:universe_slug])`, and
    `authorize_universe_access` answers the access question about **that object**. Two callbacks
    later — the mutation throttle, which reads a cache counter and the universe's own limit
    columns, and `set_current_story` — `UniversesController#set_universe` ran
    `Universe.find_by!(slug: params.expect(:universe_slug))` again and assigned the result to
    `@universe`. Every universe settings page issued two byte-identical queries.

  - **Why the second lookup is a boundary crossing and not a wasted query.** `set_universe` never
    re-authorizes; it trusts that the callback already ran, which is true of the *object the callback
    ran against* and not necessarily of the one it fetched. A universe slug is a mutable column, and
    a rename frees the address: an admin renames `/u/one` away, somebody else creates a universe that
    takes `one`, and the second lookup returns that other universe. The action then writes through it
    — `@universe.update`, `@universe.soft_delete`, or an edit form bound to it — while the
    authorization answer was about the first one, and it came from an account with no membership in
    the second. No TOCTOU primitive was needed beyond two ordinary writes.

  - **The exploit, made deterministic.** The regression test drives the window rather than
    describing it: a subscriber on `sql.active_record` renames the universe away and hands its slug
    to somebody else's, the instant the request's own slug lookup returns. Against the old code, an
    owner of `/u/one` submitting `PATCH /u/one` with `universe[name]` left *their own* universe
    untouched, renamed the **other** universe to the submitted name, and got **303 See Other** —
    the success the HTML flow reports for a saved universe. The same test showed `DELETE /u/one`
    soft-deleting the other universe, and `GET /u/one/edit` rendering its settings form, including
    its photo and its per-group mutation ceilings.

  - **The story half was the same defect without the escalation.** `set_current_story` resolves
    `Current.story` from `params[:story_id]` — or `params[:id]` on the stories controller — and has
    already answered a story belonging to another universe with the request's 404. Nine controllers
    then re-found it (`Scenes`, `Sections`, `SectionTags`, `SceneTags`, `SceneElements`,
    `SceneCharacters`, `SceneItems`, `SceneLocations`, `Stories`), so every story-scoped page issued
    the identical `stories WHERE universe_id = ? AND id = ?` query twice. Both lookups were scoped to
    the same authorized universe, so a moved story could only ever answer 404 — there was no boundary
    to cross — but the acted-on row was a second object for the same story, and the one the sidebar,
    the top bar, the session, and the remembered destination had been given was not the one the
    action wrote through.

  - **The fix is one sentence: resolve once, then read what you resolved.** `set_universe` assigns
    `Current.universe`; `set_story` assigns `Current.story`. Both are defined **once** in
    `ApplicationController` rather than privately in each controller, so the story-scoped contract has
    a single definition instead of nine copies that can each drift back toward a lookup. The nine
    private `set_story` methods are gone. Nothing was lost by dropping the second lookup: an unknown
    slug and a cross-universe story are both already refused upstream, by the resolution itself.

  - **Why the cross-scope 404 does not depend on the removed lookups.** This was the question worth
    answering before deleting anything. `set_current_story` finds the story through
    `Current.universe.stories`, so a `story_id` from another universe raises there and never reaches
    the action. That answer is now pinned by its own test rather than left implicit, because the
    second lookup used to look load-bearing and could have been reintroduced as a re-check.

  - **The alternative that was rejected: re-authorize the fetched object.** The obvious-looking fix
    is to let `set_universe` fetch and then run `authorize!` against what it fetched. That is strictly
    worse. It would authorize twice per universe-scoped request, it would decide the question from a
    row that may have changed *again* since it was fetched, and — the real objection — it accepts a
    design in which the object acted on is chosen after the authorization answer, which is the shape
    of the defect rather than a repair of it. The invariant has to be that there is only ever one
    object to disagree about.

  - **A second alternative, also rejected: a row lock.** Wrapping the resolution in
    `with_lock`, or reading the universe `FOR UPDATE`, would close the window by serializing against
    the rename. It was not taken. The window here is not a lost update on one row — both writes
    commit cleanly and the loser is whichever resolves second — it is that the request acts on a row
    the policy never saw, and no lock on that row makes the two objects the same object. It would
    also have put a write lock on every universe-scoped request, including reads, to answer a problem
    that "do not look it up twice" answers completely.

  - **The cost, stated plainly, is the one thing this trades away.** The rule is now a constraint on
    every controller rather than a convention: a controller that needs the universe or the story must
    register a callback, and cannot quietly hold its own copy. A controller written against a slug it
    has not been authorized for can no longer exist. That is the point, and it is also a real
    narrowing of what a controller is free to do.

  - **The invariant lives in `architecture.md`, not in an ADR.** It is a boundary rule about the
    request lifecycle, and `architecture.md` already owns that subject, so it was written there as
    **One resolution, one object**, with `conventions.md` carrying only the mechanical instruction a
    new controller needs. No ADR was added: the decision clarifies what ADR 0005's read/write/admin
    boundary means for object identity rather than changing a level, a model, or a workflow.

  - **Verification.** `bin/rails test` — 2,261 tests, 13,946 assertions, 0 failures, 0 errors, 13
    skips, which is the suite's normal skip count and not one introduced here.
    `bin/rubocop` — 489 files, no offenses. `bin/brakeman --no-pager` — 0 security warnings (it does
    not cover this path; the two-instance bug is invisible to it, which is the reason the
    demonstration above is a test rather than a scanner result). `bin/rails test:system` was **not**
    run — the change moves no view, no route, and no client-side behaviour, and the new coverage is
    all request-level. Five of the six new tests were confirmed to fail against the old code by
    stashing the controller changes and re-running them; the sixth is the cross-scope 404 that had
    to keep passing.

### 2026-10-13

- **[added]** **The mutation budget got the per-endpoint groups ADR 0028 deferred, and the one budget
  with no universe behind it got an owner.**

  - **The owner decided the numbers are settings, against ADR 0028's own reasoning.** The backlog
    item said the per-group numbers "are a product decision each time"; the answer was that they
    belong where ADR 0028 put the budget — with the admins who own the exposure — so the three
    universe-scoped ceilings are columns on `universes` rather than constants in the controller.
    That leaves four numbers an admin can set per universe, each with its own `NULL` meaning "no
    limit on this group", which is the one form of the decision that scales to a fifth group.

  - **The windows stayed constants, deliberately, and the ADR says why.** ADR 0028 already decided
    that "a window is not the thing an admin has an opinion about"; making the windows columns too
    would put a number nobody understands — a one-second window is a limit no human can work within
    — one form field away from a human. Universe creation is the exception and gets an hour,
    because creating a universe is an act an author performs once or twice rather than once a
    minute.

  - **A group is a ceiling inside the budget, not a share of it.** A grouped mutation spends both
    counters and is refused when either is over. The rejected alternative — a grouped mutation
    spending only its own group — is what the owner turned down, and the reason is worth keeping:
    it redefines what the admin's own field means. "Changes per minute: 60" would become a
    description of ordinary edits that a flood of uploads or grants could pass through without
    counting, which is the one reading nobody would expect from the number they were given.

  - **The photo group is detected in the payload, not by a route.** There is no photo endpoint: a
    photo is a `photo_data` value inside an ordinary mutation on eighteen controllers. The two
    details that made it correct rather than merely plausible are that the field is rendered on
    every editor and submits **empty** when the author changed no picture — so only a *present*
    value counts, or the ceiling would silently mean "edits", which the universe budget already
    counts — and that `remove_photo` is deliberately excluded, because dropping a picture writes no
    image and costs no processing.

  - **A level change is a grant, so all three membership writes are one group.** `MembershipsController`
    is `admin`-gated in its entirety, and changing an existing member's level hands out exactly as
    much reach as creating the row did. Splitting `create` from `update` would have been the
    tidier-looking map and the wrong one.

  - **Universe creation had no budget at all, and could not have had a universe's.** ADR 0028 could
    not count it because `Current.universe` is nil on `POST /u`: the request is refused before the
    row exists. It is now the one group with its own counter, scoped to the account and to
    `platform_settings.universe_creation_limit` (5 per hour), and it carries **its own refusal
    sentence** — "You are creating universes too quickly" — because the existing sentence names a
    universe the author is not in and has never been in, and the wait is an hour rather than a
    minute. It is also the only group whose fallback redirect had to change: `universe_url(nil)` is
    not an answer, so a universe-less refusal lands on the universes list.

  - **A platform setting needed a platform owner, and the application had none.** Every privilege
    here is a level inside a universe (ADR 0005). Two of the three obvious answers were traps:
    *any signed-in account* would let any contributor raise the ceiling for everyone, and *an
    account that owns a universe* is nobody in particular, since anybody may create a universe.
    `users.platform_admin` is the first privilege in the application that is not a membership
    level, it defaults to `false` so adding the column never hands it out, and nothing in the
    interface sets it — which is precisely why it has to exist as a flag rather than as a screen.

  - **`Ability` grew a level that is not about a universe, and the nil guard moved for it.**
    `universe_permits?` returned `false` for a nil universe before it looked at the level, which is
    correct for every other level and exactly wrong for this one: there is no universe to consult,
    so a nil scope is the normal case. The `:platform` answer is read before that guard, and
    `class_answer` short-circuits for `PlatformSetting` beside `Universe`, because routing it
    through `UniverseScopeResolver` would ask a resolver that has no rule for it.

  - **The section is decided by what the reader may open, not by what they may see.** Hiding a
    control is not an authorization, and a URL is not one either — a guessed
    `?section=limits` had to land on the first section exactly as a typo does. `settings_sections`
    answers that, so the tab strip, the panel, `current_settings_section` and the save redirect all
    read one list, and a guest's settings page is byte-for-byte the page it has always been.

  - **The one `PATCH` stayed all-or-nothing across two kinds of write.** A request carrying a
    refused theme *and* a valid limit stores neither. Half of what an operator asked for, with a
    success message for the rest, is the one answer that cannot be acted on.

- **[fixed]** **The browser suite's shared readiness guard asserted nothing, and a row's menu had no
  readiness check of its own.**

  - **The guard was waiting for a class the pinned Stimulus never sets.** `ApplicationSystemTestCase#visit`
    asserted `html:not(.stimulus-loading)` after every navigation, on the stated belief that Stimulus
    puts that class on `<html>` until it has connected the page. It does not: the class appears
    nowhere in the pinned `stimulus.min.js` or in `stimulus-loading.js`, so the selector was satisfied
    the moment the document was parsed and the guard was a no-op. `SearchTest` had already recorded
    that blind spot in a comment and written its own connection wait for it; that local wait has now
    been removed, because it was a duplicate of a guard that works rather than a second fact.

  - **What replaced it is read from Stimulus, and asks the question that matters.** Stimulus resolves
    each controller through a dynamic `import()` and connects it afterwards, so "registered" and
    "connected" are two different moments and only the second one means a click will be answered.
    `Application#getControllerForElementAndIdentifier` answers for the second, so the guard walks every
    `data-controller` attribute in the document and waits until each named controller has an instance
    on its element. It is polled rather than asserted with a selector for one reason: a failure here
    has to name the controller that never connected, because "something was not ready" is the one
    message that cannot be acted on.

  - **A page that names no controller is ready by having nothing to wait for.** The first version of
    the guard required Stimulus and Turbo on every page and failed `MembershipAccessTest`, which
    visits `/u/<slug>/members` as a non-admin on purpose: that refusal is `head :forbidden`, a body
    with no layout and therefore no JavaScript at all. The attributes are server-rendered, so their
    absence is the server's answer rather than a sign that the JavaScript has not arrived, and the
    guard now reads the count before it reads the listeners.

  - **A row's menu needs a second readiness check, and the fix is one helper.** The backlog item
    named the row-menu flow as the exposed one, and it is the one interaction that takes two clicks to
    reach a mutation: the second lands on an element that is `display: none` until the first has been
    acted on. `click_row_menu_action` opens the menu, waits for it to be open, and only then clicks the
    entry. The alternatives — a wait written into one test file, or a `data-` hook on the row-menu view
    — were rejected: the guard belongs to the base class because every case that opens a menu has this
    shape, and a hook in the view would put test-only markup into production HTML for one call site.

  - **Every row-menu interaction now goes through it, and the helper had to cover two row shapes.**
    Twenty call sites in ten files opened a menu by hand, and the tree's rows are not the workspaces'
    rows: the taxonomy tree wraps its menu in `.taxonomy-actions` where the shared row actions use
    `.row-actions`, and the Scene row's editor is a `link_to` where a workspace editor is a button
    that answers a `fetch`. So the toggle is found as the row's `.dropdown .dropdown-toggle` and the
    entry as Bootstrap's `.dropdown-item`, which is the one thing both shapes agree on.

  - **The real flake in this file turned out to be a second thing, and the owner put it in this change.**
    A click that starts a Turbo navigation returns before the new page is on screen, so the next
    command resolves against the page still on its way out. In `draft_pending_changes_test.rb` that is
    the difference between **Review** on a draft row and **Review requests** in this universe's own
    sidebar: the first case walked into the review queue and then failed looking for **Apply changes**.
    `scene_filter_test.rb` had the same shape with a filter submitted and a reorder clicked in the list
    that had not been replaced yet, so the reorder carried no filter and the refresh dropped the one
    the case was about; `universe_story_test.rb` had two link clicks in a row where the second link
    exists on both pages. Each is now one assertion on the page being navigated to, which is the
    discipline the suite already follows after a mutation with `REFRESH_WAIT`.

  - **The badge flake itself was not reproduced here.** Ten runs of the file under artificial CPU load
    before the change, and six runs of the two badge cases after, all passed, so what this change can
    honestly claim is that the two ways the suite knows to drop or misread an early click are gone —
    not that a failure nobody has reproduced here has been seen to stop.

  - **Verification.** `bin/rails test:system` — 182 runs, 3369 assertions, 0 failures, 1 error, where the
    error is a `SQLite3::BusyException` on `POST /session` and not a behaviour of this change. The
    twelve migrated files run on their own: 64 runs, 1291 assertions, 0 failures. `bin/rails test` —
    2255 runs, 13925 assertions, 0 failures, 13 skips (the pre-existing skips), and
    `test/system/draft_pending_changes_test.rb` on its own: 6 runs, 0 failures, with the two badge
    cases repeated six times under CPU load. `test/docs_test.rb` (5 runs, 0 failures) and
    `bin/rubocop` (233 files, no offenses). Not run: `bun run check:js` is not applicable (no
    JavaScript changed), `bin/brakeman --no-pager`, `bin/bundler-audit`, `bin/importmap audit`.

  - **One thing this change could not explain.** `test/system/modal_html_flow_test.rb` failed all
    five of its cases twice in a row, with the same symptom every time — the create modal never
    opened, on tests this change does not touch. It then passed seven consecutive runs, five of them
    with different seeds and one immediately after a full parallel `bin/rails test`, so the cause is
    not in the tree as it stands. It is the same symptom as the race this change removes, which is
    why it is written down here rather than dismissed: a guard that waits for every controller to
    connect makes a click *before* Stimulus is ready impossible, and this failure happened with that
    guard in place, so whatever it was, it is not the thing the guard waits for.

- **[verified]** `bin/rails test` — 2,255 runs, 13,925 assertions, 0 failures, 0 errors, 13 skips
  (the pre-existing deployment-secret skips). `test/controllers/mutation_throttle_test.rb` (37 runs)
  covers both budgets, all three groups, the platform group, the `NULL` readings, the two sentences,
  and the operator authorization; `test/models/platform_setting_test.rb` is new;
  `test/models/universe_test.rb` and `test/models/ability_test.rb` carry the columns and the
  `:platform` level; `test/controllers/universes_controller_test.rb` carries the new form parameters.
  `bin/rubocop` (488 files), `bin/brakeman --no-pager` (0 warnings), `bun run check:js` (220 pass)
  and `UNIVERSE=dark| lotr bin/rails db:demo:check` are all clean. `db:demo:reset` + `db:demo:load`
  reloaded the development database and it was queried: the Dark owner is a `platform_admin`, the
  three group ceilings are at their defaults, and `platform_settings` has no row until an operator
  saves one.

  **The browser suite is flaky in this environment, before and after this change.** A full
  `bin/rails test:system` run came to 182 runs and 2 failures, both in the new
  `test/system/settings_limits_test.rb`, and both from the same cause: a typed value intermittently
  reverts to its HTML value before the click, so the form submits the number that was already there.
  It is a browser-input race rather than a behaviour of this change — the request log for a failing
  run shows the `PATCH /settings?section=limits` arriving with the right parameter and saving, and
  an earlier run of the same tree had `membership_access_test.rb`, `universe_story_test.rb` and
  `universe_settings_test.rb` failing on untouched code while the same file passed minutes later.
  `tmp/screenshots/` holds failures from 2026-10-04 onward, well before this work. It is recorded
  rather than worked around: the case asserts what the browser should do, and papering over a race
  in the driver's input handling would hide it for the tests that already suffer from it.

### 2026-10-12

- **[added]** **A universe's admins can now set their own mutation budget, from the universe form.**

  - **The slice before it shipped a limit nobody could change.** `universes#edit` and `#update`
    already asked for `admin` on the universe, so the field belongs on the existing full-page form
    rather than on a page of its own: no fourth page pattern, no navigation entry, and no new
    authorization — the same `admin` rule that has always guarded this form guards the budget.

  - **The field shows the *stored* setting, and the trap was in Rails' own binding.** `NULL` is how
    an admin says "no limit at all", and `Universe#mutation_limit` answers `DEFAULT_MUTATION_LIMIT`
    for exactly that row. The field therefore binds its value explicitly,
    `universe.mutations_unlimited? ? nil : universe.mutation_limit`. The first attempt left the
    default binding alone, on the reasonable reading that `number_field` reads
    `*_before_type_cast` and so never asks the reader — and a test caught it rendering `value="60"`
    in a universe with no limit. It does not: `Tags::Base#value_before_type_cast` asks the model
    for the before-cast value only when that value **came from the user** in this request, and a
    record read from the database falls back to the public reader. A model test pins that the two
    readers disagree on the row that means unlimited, so the reason the raw value is the right
    binding is written down rather than remembered.

  - **Blank means "no limit", which is the exact inverse of the address slug above it.** The number
    field submits `""` when the admin clears it and "no limit" is stored as `NULL`, so
    `universe_params` forwards the blank value as `nil`. The slug is the other case: a blank value
    is *dropped*, so `HasSlug` cannot republish the universe on an unrelated save. An **omitted**
    parameter is not an answer in either case, which is why the conversion is guarded on
    `permitted.key?`: without that guard a JSON update that never mentions the limit would clear it,
    because `permitted[:mutation_limit]` is `nil` for an absent key exactly as it is for a cleared
    one.

  - **The settings save spends the budget it sets, and that was decided rather than noticed.** ADR
    0028 exempts the platform-level writes because they have no universe; `universes#update` has
    one, so the guard counts it like any other mutation. An admin who configures a budget of 1
    spends it on that save and waits out the minute before raising it again. Exempting the request
    that controls the throttle would have given the budget an escape hatch no other write has, so
    the wait stays; it is pinned by a request test and recorded as a cost in ADR 0028 instead of
    being left for an admin to discover as a lockout that never opens.

  - **No development data changed.** No `db/data/<universe_slug>/universes.yml` names
    `mutation_limit`, so both demo universes already sit at the column default of 60 and
    `db:demo:check` had nothing new to read. The verification path is by hand and now has a recipe
    in [`development.md`](development.md#mutation-budget): set it to 1 as the Dark owner, watch the
    next change in that universe be refused, clear the field, put 60 back.

  - **Verified by** `bin/rails test` (2210 runs, 13748 assertions, 0 failures, 13 skips — the
    pre-existing deployment-secret and Meilisearch ones), `bin/rails test test/system/
    universe_settings_test.rb test/system/mutation_throttle_test.rb`, `bin/rubocop` (482 files, no
    offenses), `bin/brakeman --no-pager` (0 warnings), `test/docs_test.rb`, and `UNIVERSE=dark
    bin/rails db:demo:check` / `UNIVERSE=lotr bin/rails db:demo:check`. New coverage: ten cases in
    `test/controllers/universes_controller_test.rb` (raise, lower, remove, a refused save keeping
    what was typed, an unrelated save that must not clear it, `0` and a non-number refused in the
    HTML and JSON contracts, a public contributor refused, a delegated admin allowed, and what the
    field renders in each state), six in `test/models/universe_test.rb`, one in
    `test/controllers/mutation_throttle_test.rb`, two browser cases, and the new field's Spanish
    copy added to the universe form's case in `test/controllers/workspace_locale_test.rb`. Not run:
    `bun run check:js` (no JavaScript changed) and the whole `test:system` suite.

- **[added]** **Content mutations are counted against a budget that belongs to the universe, which
  closes the open finding that nothing throttled them.**

  - **The finding recorded a product decision as unresolved.** `known_quirks.md` held *nothing
    throttles content mutations* as a Footgun, reasoning that public universes deliberately let every
    signed-in contributor write, so limiting writes was a product decision rather than a confirmed
    defect — and noting that the only two limits in the application, sign-in and password reset, were
    fixed literals with no test between them. The owner resolved the decision: the budget belongs to
    the universe and is set by that universe's admins.

  - **That decision cannot be expressed with `rate_limit`.** The macro evaluates `store: cache_store`
    and captures `to:` and `within:` when the controller's class body is evaluated
    (`actionpack/lib/action_controller/metal/rate_limiting.rb`), so it can only express a limit chosen
    in source. A limit read from a column per request has to increment and compare itself, which is why
    `MutationThrottle` reimplements the macro's contract and nothing else. The two existing limits kept
    the macro: they are per-IP, fixed in source, and never will be per-universe.

  - **The ordering was the design, and it cost a test to learn it.** The guard sits after
    `authorize_universe_access` and before `set_current_story`, which is the only point where
    `Current.user` and `Current.universe` both exist *and* the request is already known to be
    permitted. Counting earlier would let a guest, or a signed-in stranger to a private universe,
    spend an authorized account's budget with requests that were going to be refused anyway — a limit
    that locks somebody out rather than braking their writes.

  - **The store is captured at class load, which is why testing the two old limits changed the test
    environment.** With `config.cache_store` set to `:null_store`, `increment` returns `nil`; the macro
    reads that as "nothing was counted" and lets the request through, and the new guard does the same
    on purpose. Swapping `Rails.cache` inside a test could not reach either, because the macro had
    already captured its object — eleven sign-in attempts under a counting store produced no refusal at
    all, which is how the capture was found. Making the suite's cache a counting `:memory_store` made
    the sign-in and password-reset limits observable for the first time. It also surfaced the cost
    immediately: a `:memory_store` outlives a single test, so the shared `127.0.0.1` counter refused
    sign-ins in unrelated tests and a cached navbar count made one test find two nav items — 31 failures
    before every test began by clearing the cache.

  - **Two documented shapes, and no third.** A JSON-only controller answers a bare `429` with an empty
    body, which is what the shared modal reads; the HTML flow redirects back with a translated alert,
    the same split `refuse_request` already makes. The modal's own sentence for `429` says to wait
    rather than to fix anything, because nothing about the record the author typed is wrong.

  - **Verified by** `bin/rails test` (2193 runs, 0 failures), `bin/rails test test/system/
    mutation_throttle_test.rb` for the browser refusal, `bun run check:js` for the `429` message,
    `bin/rubocop`, `bin/brakeman --no-pager` (0 warnings), `test/docs_test.rb`, and
    `UNIVERSE=dark bin/rails db:demo:check` / `UNIVERSE=lotr bin/rails db:demo:check` (the column's
    default means no demo manifest changed). New coverage:
    `test/controllers/mutation_throttle_test.rb` (the budget, both refusal contracts, translation, and
    the premise that the suite's store counts at all),
    `test/controllers/framework_rate_limit_test.rb` (the two limits that had none, including that the
    attempt *on* the limit still works), `test/system/mutation_throttle_test.rb`, and two cases in
    `test/javascript/modal_form_controller_test.js`.

  - **One pre-existing system-test flake was hit while verifying, and is not from this change.**
    `test/system/draft_pending_changes_test.rb` fails one of its two badge cases in roughly three runs
    in four of a full `test:system` run — a remembered change that never lands, so the row carries no
    badge. It reproduces with the same seed, lands on a different case each time, and reproduces with
    `config.cache_store` set back to `:null_store`, which is the configuration this change did not
    have. No `429` appears in the request log, so the budget is not refusing it. It is the documented
    class of race this suite already guards against with `assert_stimulus_loaded`, in a modal menu
    interaction that guard does not cover.

  - **Deliberately deferred, not done.** One bucket covers every mutation, so per-endpoint groups are
    left for a later decision taken against observed behavior; and the column has no form yet, so an
    admin cannot change the budget from the application. Both are backlog items.

### 2026-10-11

- **[fixed]** **A remembered create is no longer offered to a story it does not belong to, and the
  drafts page now says where it would go, which closes that footgun.**

  - **What the finding recorded, and what checking it first turned up.** The entry said a remembered
    create "says nothing about which story, scene, or section it would belong to", and gave its
    reasoning as a dropped scope column plus a pending row with no parent. Reading that against the
    code before changing it found a sharper defect underneath: `DraftPreview#creates_for` filtered
    remembered creates by `record_type` alone, so a Scene remembered under one story was rendered in
    **every other story's** Scenes list, and on the Sections and Scene-tag pages too, with nothing on
    the row to say it belonged elsewhere. That is not a labelling gap — a list was claiming a record
    it does not hold. A probe confirmed it before any edit: a pending Scene for "Story One" appeared
    unlabelled on "Spin-off"'s scenes page.

  - **A draft belongs to a universe, and a list belongs to a story.** Those were different questions
    and the code was answering the first one on a page that asked the second. `creates_for` now takes
    a `within:` and narrows on the record's own `story_id` — the same column
    `DraftChange#scope_attribute` names and `DraftMutation` stored, so this is no new derivation of
    "where does this record go". It is a **keyword rather than a second method** so a caller cannot
    quietly ask the unscoped question from a page that has a story of its own, which is exactly the
    mistake being fixed. A create whose payload names no story is excluded rather than shown: a Scene
    with no story is one the applier cannot place.

  - **Universe-scoped workspaces deliberately omit the keyword.** The six universe-level flat lists
    and seven universe-level taxonomies are not inside a story, and for a universe-scoped model the
    scope column is `universe_id`, which no story narrows. Omitting it there is correct rather than an
    oversight, and a test says so — narrowing must not quietly drop a pending character from a page
    that happens to sit inside a story.

  - **The drafts page prints the scope, which is the half of the finding that was about wording.** The
    original reason for dropping the column — "a bare `story_id` is a number the reader cannot name" —
    was a reason not to print the *id*, not a reason to print nothing: the story is a stored record
    with a name. `DraftChanges::Reader` gained `Entry#scope`, resolved in **one query per owner
    class** across the whole draft, the same bound the record and tag answers already hold. Two rules
    make it general rather than a story special case: the answer is keyed by the **owner's** class,
    because a `SceneElement`'s `scene_id` names a `Scene` and keying by the changed type would look a
    scene up among the scene elements; and a `universe_id` scope resolves nothing, because the page is
    already inside the universe that column names and loading it would cost a query on every draft
    page to print what the reader can see from the address bar. That last case is the one the old
    reasoning was right about, and an existing test asserting it still passes unchanged.

  - **A deleted scope record says so rather than printing a number.** The three situations — no scope
    id, a scope record that no longer resolves, and a universe scope — are deliberately not three
    different sentences. The first two read "this change does not currently say where it would go" and
    share `shared.detail_fact.blank`, the one honest answer to a missing value this application
    already has.

  - **The tests were checked for vacuousness.** The seven reader cases and the four list cases were
    run against the pre-change code and all eleven fail; the scene-tag case was rewritten once because
    its first version passed either way, having asserted in the wrong direction. The query-count guard
    was sabotaged two ways: a doubled query per owner class did **not** fail it, which is the point of
    a difference rather than a total, and a per-row query did.

  - **A browser-shaped check caught a bug the unit tests had missed.** Rendering the drafts page with
    two Scene changes under two different stories showed **both rows naming the same story**: the
  memo was keyed by `record_type`, so the second change's answer was read for both. That is the
  ordinary shape of a real draft and the exact confusion the scope row exists to remove, reintroduced
  one level up. The key is now the change itself — the records are still fetched in one query per
  owner class — and a reader test holds two Scenes under two stories as a case. It is worth recording
  that every unit test passed while this was wrong: they each used one story.

  - **What was deliberately left alone.** A pending row still has no position and no parent, and the
  list ordering rule is untouched. Those are the applier's to decide and could not be printed
  truthfully before it runs; narrowing the lists and naming the scope on the drafts page answer the
  two questions the row *can* answer.

  - **Verification.** `bin/rails test` — 2,173 tests, 13,624 assertions, 0 failures, 0 errors, 13
  skips. `bin/rails test:system` — 174 tests, 2,351 assertions, 0 failures. `bin/rubocop` — 475
  files, no offenses. `bin/brakeman --no-pager` — 0 security warnings. `bun run check:js` — 219 pass,
  0 fail (no client-side files changed). Not run: `bin/bundler-audit`, `bin/importmap audit`, and
  `bun audit`; no dependency, pinned asset, or package changed.

- **[security]** **A model nested below a story, scene, or section can no longer lose its checks and
  its controls silently, which closes that footgun.** The finding was recorded because
  `UniverseScopeResolver` walks a bounded list — `story`, `scene`, `section` — and stops, so a model
  one level deeper than those resolves to nothing, and a resolved-to-nothing universe is not an error
  anywhere: `Ability` treats it as a denial, and the view helpers treat it as a record with no
  mutation controls.

  - **The walk was left alone.** The bounded walk is deliberate — the module comment says a generic
  association crawl is avoided "so a record can never resolve to the wrong universe by accident" —
  and a generic crawl would be a much larger change with a worse failure mode, trading a loud,
  bounded, cheap mistake for a quiet one. The fix belongs at the model boundary, which is where the
  module header already told a new model to answer.

  - **The silent half is now a failing test.** `universe_for` cannot raise, because it is also asked
    of unsaved records and of records whose owner row is gone, where `nil` is the correct answer. So
    the guard is a test over the whole of `Ability::CONTENT_CLASS_NAMES` rather than over the models
    that happen to have fixtures: every persisted row of every registered content class must resolve.
    Soft-deleted rows are included, since a row an owner still points at has to resolve whatever its
    owner's state. The test was checked for vacuousness rather than assumed: run against the shape
    the footgun describes it flags the model, and it stops flagging once `#universe` is defined.

  - **The loud half now says what is wrong.** `records_in` was already raising, but by reaching the
    database with `universe_id` and being refused for a column that does not exist — which reads as
    an absent migration rather than as a model that never declared where it lives. It now raises
    `UniverseScopeResolver::UnresolvableModel`, naming the model and the two columns it checked.
    `Universe` itself is asked of this path in neither direction: `Ability#class_answer`
    short-circuits it before the call, which is what the old doc comment described and the raise now
    makes explicit.

  - **The finding was wrong about one half of itself, and the correction changed the fix.** It
    recorded the failure as uniformly silent. The record-level path is; the class-level path raises.
    Checking that before writing anything is what surfaced the boundary the error message had to be
    honest about: a model that defines `#universe` clears the record walk, because `universe_for`
    walks in Ruby, but it still cannot be filtered, because `records_in` filters in SQL and a
    delegation is not a column. Those are two different mistakes reaching one raise, and they are not
    fixed the same way — the first needs `#universe`, the second needs a column or needs the model to
    stay out of the content registry so no class-level check is asked of it. The message branches on
    `model.method_defined?(:universe)` and says which one this is.

  - **The test doubles are plain classes, on purpose.** Modelling the nested shape as an
    `ApplicationRecord` subclass put it in `ApplicationRecord.descendants` and failed
    `ability_test.rb`'s inverted content registry, which is a guard against a model nobody registered
    rather than against a fixture that registered nothing on purpose. `records_in` asks a class only
    what a class can answer about itself, so a plain class answers the same questions faithfully and
    stays out of a guard it has no business touching.

  - **Verification.** `bin/rails test` — 2,156 tests, 13,579 assertions, 0 failures, 0 errors, 13
    skips (the skips are the deployment ones that were already skipping). `bin/rubocop` — 475 files,
    no offenses. `bin/brakeman --no-pager` — 0 security warnings. `test:system` was not run: the
    change has no browser-visible surface, and every caller of the raised path is a class-level
    authorization check.

- **[security]** **A class-level authorization check is answered from the database, which closes the
  recorded footgun about CanCan's class subjects.**

  - **The problem as recorded.** Every content rule in `Ability` is a CanCan **instance block**, and
    CanCan answers a block rule with `true` when it is handed the class the rule was declared on:
    the block never runs. So `authorize! :read, Character` returned `true` for anybody who reached
    it, having consulted no universe at all. Nothing in the application was reachable that way —
    `UniverseAuthorization` and the two controllers that call `authorize!` all pass concrete objects,
    and `RecordTarget` hands back instances rather than classes — but the guard was a convention
    rather than a rule, so the finding stayed open and was recorded so that the change which tripped
    it would be made on purpose.

  - **Three ways to close it, and why the third was chosen.** *Refuse* meant raising a named error
    the moment a class subject arrived, which is the loudest and the cheapest, and it leaves the
    question unanswered rather than answered. *Fail closed* meant answering `false`, so the mistake
    would read as a 403 in production and a programmer error would hide behind a permission denial.
    *Make the check correct* was chosen: a caller who writes `authorize! :read, Character` wants a
    real answer, and a refusal is only correct if the refusal is the policy. This is the wider surface
    of the three, and it was chosen deliberately rather than because nothing better was visible.

  - **What a class-level check now means.** The question has no record to stand on, so it is
    answered as: *does this user hold this action on at least one record of this class inside the
    universe the request has already authorized?* The existential reading was chosen over the
    universal one, which would be `false` for almost every class in almost every universe and so
    would make the check vacuous rather than correct. Scoping it to the request's universe, rather
    than to every universe the user can reach, is what keeps a class check from being a scope: a
    route that authorizes a class and then loads rows unfiltered still has to load them from the
    universe it authorized, exactly as it does today. With no authorized universe there is nowhere
    to look and the answer is `false`.

  - **The universe is injected, not looked up.** The ability is constructed as
    `Ability.new(Current.user, Current.universe)` in `ApplicationController#current_ability`. It
    could have read `Current.universe` itself, which is what the finding's phrasing suggested; passing
    it keeps the ability a policy object with no dependency on request context, and makes the scope
    it answers for visible at the one place that resolves it.

  - **One declaration, two answers.** Each access level is declared once, through
    `Ability#define_rule`, which registers both the CanCan instance block and the class-level entry.
    Both answers run the record's universe through the same `universe_permits?`, so a class check and
    a record check cannot come to different conclusions about the same user and the same universe.
    `UniverseMembership` is the case that makes this worth doing: its rules are *all* blocks, and it
    is deliberately outside `CONTENT_CLASS_NAMES`, so a check keyed on the content registry would
    have missed it while looking as though it covered everything.

  - **The rows a class check looks in.** `UniverseScopeResolver.records_in` is `universe_for` walked
    in SQL instead of in memory — the same `owner_association_for` answer, one association hop per
    level, so a Scene reaches its universe through its Story exactly as the record walk does. Every
    registered content class is checked against `universe_for` row by row, which is what keeps the
    SQL answer and the object answer selecting the same rows.

  - **What deliberately did not change.** `can :create, Universe` is still a plain CanCan rule and
    still the one class check CanCan answers: there is no record and no universe to scope to, so it
    is a question about the person rather than about a place they have been given. An unregistered
    class is still refused as an unauthorized action rather than as the narrow existential answer,
    so the two refusals stay distinguishable.

  - **Verification.** `bin/rails test` — 2,151 tests, 13,520 assertions, 0 failures, 0 errors, 13
    skips (the skips are the deployment ones that were already skipping). `bin/rubocop` — 475 files,
    no offenses. `bin/brakeman --no-pager` — 0 security warnings; the first cut interpolated a column
    name into `where`, which Brakeman flagged as a weak SQL injection, and the association name is
    used instead. `test:system` was not run: the change has no browser-visible surface, as no request
    in the application performs a class-level check.

- **[docs]** **The content-class registry finding left the open list, because a decided, documented,
  and guarded process step is not an open oddity.**

  - **What the finding recorded.** A new content model has to be added to
    `Ability::CONTENT_CLASS_NAMES`, and a model missing from it has no CanCan rule at all, so every
    check against it is denied and nothing raises: a control simply never renders. That failure mode
    is real, and it is why the finding was written down.

  - **Why it was not open any more.** All three halves of it are settled rather than pending. The
    registry gate was decided in ADR 0019; the new-model checklist in `development.md` asks for the
    registration and says why it is not optional bookkeeping; and the registry is inverted in
    `test/models/ability_test.rb`, so a model that is neither registered nor excused with a reason
    fails the suite rather than reaching production. The list holds findings that wait on a decision
    or on an unproven claim, and this one waited on neither.

  - **What re-reading it against the code added.** The registry turns out to be load-bearing in more
    places than the finding claimed: it is the CanCan rule source as well as the `RecordTarget` gate,
    it gates demo-manifest references in the development loader, and registration commits a model to
    `HasDiscussionTest`'s discussible list, `UniverseScopeResolverTest`'s per-row walk, and the
    applier and conflict-detector registries. A careless registration therefore fails four suites
    rather than one, which strengthens the case for closing the finding rather than for keeping it.

  - **The one caveat, recorded here rather than in a live document.** The inverted guard reads
    `ApplicationRecord.descendants`, and `config/environments/test.rb` sets
    `config.eager_load = ENV["CI"].present?`, so a brand-new model that nothing else references is
    absent from that list in a plain local run and the guard passes by not seeing it. This was
    verified rather than inferred: a throwaway `ApplicationRecord` subclass was added and the test
    run both ways — green under `bin/rails test`, failing under `CI=1` with the model named as
    unjustified, and removed again. CI sets `CI: "1"` explicitly in the `test` job, so the gate is
    enforced where it counts; the owner declined both making the guard load-independent and
    documenting the caveat in `development.md`, so the finding is closed rather than reworded.

  - **Verification.** `bin/rails test test/models/ability_test.rb` — 16 runs, 205 assertions, 0
    failures; the same file under `CI=1` with the probe model present, as described above.
    `bin/rails test test/docs_test.rb`. No application, test, or configuration file changed: this is
    the open list, this history, and the changelog.

### 2026-10-10

- **[fixed]** **A renamed story or scene no longer leaves every document below it pointing at a 404,
  which closes finding 57.** `HasSlug` regenerates a slug from a changed name, a search document
  stores its own `url`, and three slugs are embedded in that path: the universe's, the story's, and
  the scene's. Only the universe's had a queued repair.

  - **Re-read before acting, and the finding named one of the three levels.** Finding 57 said a
    universe rename invalidates every path stored below it and that `Search::ReindexUniverseJob`
    repairs it, which was true, and was not the whole of it. `Searchable#search_url` builds
    `universe_story_<route>_path(universe_slug:, story_id:, id:)` for every story-scoped model, and a
    Scene Element's own `search_url` names its story and its scene. `Story` and `Scene` both include
    `HasSlug`, and both are renamed by an ordinary edit. So a story rename left its Sections, Section
    Tags, Scenes, Scene Tags and Scene Elements pointing at a slug that no longer existed with
    nothing queued to rewrite them, and a scene rename did the same to its Elements. The entry's
    "bounded but not instant" described the one level that had a repair; the other two had none, and
    no test asserted anything about either.

  - **Why a queued repair rather than paths rebuilt at read time.** The alternative is to stop
    storing `url`, keep the ids a document already holds, and have `Search::Catalog` — which already
    batch-loads each hit's universe and story in two queries — build the path when a hit renders.
    That ends the class rather than enumerating it, including the queue-latency window a universe
    rename still has. It was not chosen because ADR 0014 decided that a document carries its own
    path, for the reason that a hit is a link and the engine returns no id worth routing: moving route
    knowledge into the render path overturns that ADR, and belongs in an ADR of its own rather than
    beside a bug fix. The owner chose the bounded repair; the structural change is still available.

  - **What was built.** `Search::Reindexer#call_for_story` and `#call_for_scene` join
    `call_for_universe` in one private `rewrite(relations)`, which is what all three now share — and
    which is why a partial reindex reports the models it actually read instead of the size of the
    whole registry, a log line that was previously honest only for a full rebuild.
    `Search::Registry#relations_for_story` asks the story-scoped models, which is exactly the set of
    documents whose stored path carries the story's slug; anything else answers `none` and is never
    read. `relations_for_scene` asks `SCENE_NESTED`, an explicit list holding Scene Element alone,
    because a model left out of a registry is the silent omission that `Search::Registry` already
    exists to prevent. Scene Element declares both joins itself, for the reason it already declared
    `search_scope`: it stores its Scene, not its Story. `Story` and `Scene` each queue their job from
    `after_update_commit … if: :saved_change_to_slug?`, the rule `Universe` already used; the renamed
    record's own document is still the save's business, through `Search::IndexRecordJob`.

  - **Verification.** `bin/rails test` — 2144 tests, 13,430 assertions, 0 failures, 0 errors, 13
    skips. The new coverage is `test/models/searchable_test.rb` (a story rename queues
    `Search::ReindexStoryJob` with its id, a scene rename queues `Search::ReindexSceneJob`, an edit
    that leaves the slug alone queues neither, and a model with nothing under a story answers the
    story repair with nothing), `test/models/search/reindexer_test.rb` (a story reindex writes that
    story's documents and reaches the Elements that store no `story_id` of their own, a scene reindex
    writes only that scene's Elements, an unconfigured engine still stops the story repair with an
    explanation), and `test/jobs/search_jobs_test.rb` (both jobs do nothing for a record that no
    longer exists, and both log what they wrote for one that does). `bin/rubocop` — 475 files, no
    offenses. `bin/rails test:system`, `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit` and
    `bun run check:js` were not run: nothing in this change touches a rendered surface, a route, a
    dependency, or client-side code, and the browser suite's own load sensitivity is recorded as
    finding 58.

  - **Documentation.** `docs/features/search.md` owns the rule now — which rename invalidates which
    stored paths, and which job rewrites them. ADR 0014 is annotated rather than rewritten: its body
    still says a universe's slug change is *the one case* that invalidates paths below it, which was
    true when it was written and is now narrower than the code, so the annotation records what the
    bullet's list of owners gained. `docs/development.md` needed nothing: its rake task list is about
    the commands, and `search:reindex_universe[<slug>]` remains true as written — it is simply the
    wider of the two owners, and repairs a story or scene rename too.

- **[chore]** **The unused PWA scaffold is gone, which closes finding 50.** `app/views/pwa/` held
  `manifest.json.erb` and `service-worker.js`, two Rails generator leftovers with no route, no layout
  link, and no service-worker registration; both are deleted, along with the `pwa.description` key in
  both locale files that only the manifest read.

  - **Re-read before acting, and the finding's second clause was the sharp half.** The entry had been
    corrected once already: it once also charged the dynamic taxonomy modal with inconsistent heading
    and required-field semantics, and that part was fixed before this pass, so what remained was two
    dead files. It described them as "low-priority cleanup/style inconsistencies" and pointed at a
    `red` palette that does not match the documented theme, which reads like a styling problem. It is
    not: nothing ever served or linked either file, so there was no page whose colors were wrong.

  - **Deleting rather than wiring up was the owner's decision, and the code agreed with it.** The
    alternatives were to route `/manifest.json` and `/service-worker.js` and link the manifest from the
    layout, or to leave the files and repaint them from the documented palette. Both would have made an
    installable application out of a cleanup finding — a product decision nobody has made — and the
    evidence that this application declined it is in the resolved entry below. The palette fix in
    particular was the trap: it would have turned dead scaffolding into a new deliverable that had to be
    kept correct, tested, and re-reviewed, for readers who see nothing of it.

  - **The locale key went with the file.** `pwa.description` existed in `config/locales/en.yml` and
    `config/locales/es.yml` and was read by the manifest alone; leaving it would have left two
    translated strings in both files that nothing renders, which is the same dead weight one file down.
    The `en.yml` comment explaining that `theme_color` and `background_color` are colours and so are
    not translated went with them, since there are no longer two colour fields to explain. The pair had
    to leave together for a second reason as well: the key-set parity test in
    `test/models/translations_test.rb` fails when a key is in one locale file and not the other.

  Verification: `bin/rails test` — 2,132 runs, 13,389 assertions, 0 failures, 0 errors, 13 skips, and
  `bin/rubocop` — 473 files, no offenses. Re-adding the `pwa` key to both locale files and re-running
  `TranslationsTest` produced the identical 163 assertions, so removing a translated key cost that test
  no coverage of its own; the change deletes two view files and two locale entries and adds no route,
  controller, or asset, so `test:system`, Brakeman, `bun run check:js`, and the audit tasks were not
  re-run.

- **[chore]** **`universe_memberships.yml` joins the fixtures, which closes finding 37.** One row:
  `user_one` holding a read membership in `universe_two`. The suite failed **one** test, the
  cross-scope case in `MembershipsControllerTest`, and it now reads the fixture instead of building
  the row it was refusing to reach.

  - **The fixture holds the other pair, and choosing it is what made this a one-test change.** The
    finding assumed the file would hold `universe_one` with `user_two`, because that is the pair the
    membership tests build. That was **measured, not argued**: with the file holding that pair the
    suite failed **twenty** tests — the nine membership cases, plus `SessionsControllerTest`,
    `WorkspaceLocaleTest`, `UniversesControllerTest`, and two `UniverseTest` cases that all arrange a
    member of universe one for a different reason. Each of those twenty proves something about a
    universe-one membership, so each would have had to change what it proves. Holding
    `universe_two`/`user_one` puts the row on the far side, where nothing arranges one, and collides
    with exactly the case that wanted a far-side row. `docs/development.md` already owned the rule
    that settles it — a membership fixture must not stand in for a private collaboration scenario a
    test has to arrange itself — so the file gives the table a row without handing any test the
    access it was meant to prove.
  - **The collision made that case stronger rather than merely different.** "Membership ids cannot
    cross universe boundaries" patches an id through the other universe's URL and asserts the row is
    unchanged. Its far side used to be a row the test had just created, so the scope the id crosses
    existed only because the test put it there; it now asserts which universe the fixture's row
    belongs to before patching it, which makes the boundary visible in the test.
  - **The other nine membership cases were left alone on purpose.** Each builds the row at the level
    the case is about — admin, write, read — and one fixture level in one universe cannot stand in
    for all three without either weakening a case or making the file carry nine rows. The finding's
    prediction that closing this "changes what nine tests assert" held for the pair it assumed and
    not for the pair the file holds, so the measurement is recorded here rather than the prediction.

  - **One assertion the fixture made non-vacuous now proves it instead of claiming it.** `UniverseTest`'s
    "members are the owner plus everybody with a membership row" asserts that the owner holds no
    membership row in their own universe, which held before only because no fixture row existed for
    anybody. `membership_one` gives that same user a read row in `universe_two`, so the test now
    asserts where that row is before asserting the universe-one list is empty of it: the empty result
    is scope isolation rather than a table with nothing to leak, and the test says so rather than a
    comment promising it.

  Verification: `bin/rails test` — 2,132 runs, 13,391 assertions, 0 failures, 0 errors, 13 skips, and
  `bin/rubocop` — 473 files, no offenses. The twenty-failure run above is the evidence for the pair,
  taken with the same fixture file otherwise identical and the cross-scope case still building its own
  row. Fixtures, two test files, and documentation only; no application, schema, or configuration
  change, so `test:system`, Brakeman, and `bun run check:js` were not re-run.

- **[docs]** **Finding 37 is one table now, and `docs/development.md` had stopped naming the taxonomies
  a change ago.** The finding had been divided narrowest-first and renumbered once already; with the
  records landing too, the memberships slice is renumbered to 37.1 rather than left standing at 37.2,
  for the reason that renumbering gave: a live document must not record that a slice existed once.

  **The development guide's fixture list had gone stale in the very change that made it stale.** It
  still said Relations, Ownerships, Relation Tags, and Ownership Tags have no fixture file, and it
  counted four taxonomies — which stopped being true when `relation_tags.yml` and
  `ownership_tags.yml` landed and this slice was not asked to notice. The list is now what the
  directory holds, and it names the fact the records needed most: every content set carries a record
  in universe two, so a cross-scope assertion has something on the far side instead of building one.

  **The finding's count of affected membership tests was one too high, and is corrected rather than
  carried forward.** Nine cases in `MembershipsControllerTest` create `universe_one` with `user_two`;
  `UniverseMembershipTest` has one such case, not two.

- **[chore]** **`relations.yml` and `ownerships.yml` join the fixtures — the second of finding 37's
  slices.** One row per table, plus the `Character` in universe two that `characters.yml` had never
  carried. The suite failed **two** tests, and the finding's prediction that "the search, photo,
  soft-delete, and list-workspace tests read the absence of a record as well" was **wrong**: none of
  them did. Those tests either build the record they need inline or read the newest one through
  `Relation.order(:id).last`, so a fixture row lands beside them without displacing anything. The
  prediction is the kind that costs a reader time when it is carried forward as fact, so what the run
  actually showed is recorded here instead.

  - **Both failures were the two the finding named, and both assertions were reworked rather than
    deleted.** `MenuCountCacheTest` pinned `relations: 0` and `ownerships: 0` as literals; they are
    now 1 and 1. The literals are the point of that test — it pins the fixture set as well as the
    cache — so the fixture was brought to the assertion rather than the assertion relaxed.
    `HasManyTagsTest`'s "a tag's record list stays inside its own universe and story" caught a corrupt
    cross-universe join row by asserting the tag's list was **empty**. `character_tag_three` now
    carries the fixture character from its own universe, so emptiness is no longer what the corrupt
    row has to be caught by: the assertion names the exact list the tag must show, which makes the
    foreign record staying out of it visible rather than inferred. This is the same call the taxonomy
    slice made about the tree's empty state — an empty state is coverage only while something can
    still be empty.
  - **Neither record carries a name**, so both render and store under the endpoints fallback that
    `display_string` and the composite slug prefer to a guess. That is the path the tests building
    these records inline already take, so the fixture exercises it rather than a named variant.
  - **The far-side character earned its place instead of sitting unused.** It exists because `Relation`
    and `Ownership` validate their endpoints against their universe, and nothing tested that:
    `Relation`'s `associated_records_belong_to_universe` had no case at all, and `OwnershipTest`'s
    "rejects associated records from another universe" reached the rule only through
    `ownership_tags`. Both models now assert the endpoint refusal by attribute name, and the ownership
    case also asserts that the endpoint which did *not* cross is not an error — so the check cannot
    pass by failing everything.

  Verification: `bin/rails test` — 2132 runs, 13,389 assertions, 0 failures, 0 errors, 13 skips, and
  `bin/rubocop` — no offenses. Fixtures, three test files, and documentation only; no application,
  schema, or configuration change, so `test:system`, Brakeman, and `bun run check:js` were not re-run.

- **[chore]** **`relation_tags.yml` and `ownership_tags.yml` join the fixtures — the first of finding 37's
  three slices.** The finding had been divided narrowest-first precisely so the taxonomies could go before the
  records and the memberships, and the prediction was that one assertion would break. It did, and only one:
  `test/controllers/relation_tags_controller_test.rb:16` asserted the taxonomy tree's empty state, which held
  only because `relation_tags` was empty everywhere rather than because anything in the test arranged it.

  - **The empty state was real coverage, so it was made explicit instead of deleted.** The assertion was the
    suite's only exercise of the `nodes.empty? && pending_creates.empty?` branch in
    `app/views/shared/_taxonomy_tree.html.erb` — a partial all eight taxonomies share — so dropping it with the
    fixture would have quietly retired a branch no other test reached. With a row in the table, a taxonomy that
    holds nothing is now a condition a test has to produce, so the index test asserts the fixture's rendered row
    and a second test creates a universe with no relation tags to reach the branch honestly.
  - **The three-row shape is what the other universe-level taxonomies already have**, so the fixtures were
    written to match rather than to prove anything new: one taggable row and one grouping row in
    `universe_one`, one taggable row in `universe_two`. `show_in_menu` is deliberately absent — only the four
    menu taxonomies have that column, and a fixture setting it would fail on a column that does not exist.
    `relation_tag_three` sets `symmetric: false` with an `inverse`, because a non-symmetric relation tag without
    one is exactly what `RelationTag`'s validation refuses, and a fixture that failed on it would say nothing
    about the fixture.
  - **The ownership sibling needed no rework**, as the finding predicted: `ownership_tags_controller_test.rb`
    asserts only a successful response, so nothing it proves depended on the table being empty. It was left
    alone rather than strengthened here, because a fixture landing is not the same change as a test that never
    looked at one.
  - **The finding's remaining slices were renumbered rather than left with a gap.** Finding 37 and backlog item
    30 now name three tables instead of five, and the two surviving slices are 37.1 and 37.2. Leaving the list
    starting at 37.2 would have recorded in a live document that a slice had existed once, which is exactly the
    history [`known_quirks.md`](known_quirks.md) refuses to hold.

  Verification: `bin/rails test` — 2130 runs, 13361 assertions, 0 failures, 0 errors, 13 skips, and
  `bin/rubocop` — 473 files, no offenses. Fixtures, one controller test, and documentation only; no
  application, schema, or configuration change, so `test:system` and Brakeman were not re-run for it.

- **[docs]** **Finding 72 became [ADR 0027](adr/0027-a-draft-is-one-line-of-work.md): a draft is one line
  of work.** The finding recorded a cost no document owned — an author cannot pursue two directions for one
  record, because one open draft per author per universe is a partial unique index ([ADR
  0022](adr/0022-an-editing-session-claims-the-browser-and-one-draft-stays-open.md)), `apply` closes its
  draft on the first run, and `DraftApplier` reads one draft's changes. It stayed in
  [`known_quirks.md`](known_quirks.md) precisely because nothing else owned it: the word "branch" had never
  been defined here, so there was no decision for a live document to state and an ADR to record. It is now
  decided, the reasoning moved here, and the finding left that file the way a fixed one does.

  - **The unit is the author and the universe, not the record.** A draft holding changes to forty records is
    still one line of work, because what makes two drafts the same draft is who is holding them and where,
    not what they touch. This is why branching is not a missing switch: it is a different answer to what a
    draft *is*, and the answer was already fixed by the index, the applier's precondition, and the
    append-only change ([ADR 0019](adr/0019-collaboration-foundations.md)).
  - **A second direction is bought by closing the first, never by parking it.** Apply, discard, or — in a
    `github` universe — submit and let a reviewer close it. There is no fourth state between open and
    closed, which is what keeps "a closed draft cannot be applied twice" ([ADR
    0021](adr/0021-applying-a-draft-through-the-live-mutation-path.md)) true. **Stop editing** is not one of
    them: stopping releases the browser's claim and leaves the draft open, because the work is still there.
  - **Three alternatives were rejected on the read side rather than the write side.** More than one open
    draft breaks every surface that reads *one* of them by name — `DraftPreview`, `Draft.pending_changes_count`,
    `DraftsController#index`, the sidebar panel — and a parked draft is still applicable, so it moves the
    double-write hazard ADR 0022 closed rather than removing it. A fork answers "two directions" with "two
    histories" and loses the guarantee that a conflict shown to an author covers what the other line did. A
    merge has nothing to merge after the fact, because an apply closes its draft: the one merge with content
    is the resumed start that already happens. One draft per *record* is worse than either — a remembered
    change touching two records would have to name its draft, and a draft remembering three records could
    not exist.
  - **What deliberately did not change.** Remembering stays unconditional ([ADR
    0020](adr/0020-remembering-mutations-instead-of-writing-them.md)), so refusing a change was never an
    available answer, and `Draft.open_or_start_for!` keeps ADR 0022's rescue — re-reading the winner's row
    rather than raising, and re-raising if that row is gone.

- **[changed]** **A start says which of the two things it did.** Entering an editing session either opens a
  draft or puts the reader back into the one they already had open, and both used to say
  `drafts.flash.editing_started` — so an author pressing the control to begin something else was silently
  returned to their earlier work, which is the reader-facing half of the finding above.

  - **The model answers it once, and the controller reads that answer.** `Draft.open_or_start_for!` is
    `open_for!` with the answer attached — the draft and whether it was already open, as `Draft::Opening` —
    and `open_for!` is now defined in terms of it, so the race rescue has one implementation whatever a
    caller asks of it. `DraftEditingSession.start!` returns that value rather than the draft alone. The
    alternative the change rejected was asking the controller whether a draft existed *before* starting,
    which is a second derivation of the same fact and one that can answer about a different request than
    the one that resolved it.
  - **The flash is two sentences, and the resumed one carries the count.** `drafts.flash.editing_started`
    when this author had no open draft, `drafts.flash.editing_resumed` — with how many remembered changes
    are waiting on it — when they did. It is the count `editing_stopped` already names, because it is the
    same question at the other end of the same session, read off the draft `start!` returned rather than
    counted again. **An empty draft still counts as a resume**: the author who started, remembered nothing,
    and came back is returning to a line of work, and a flash that read as a fresh start would be the same
    silent join.
  - **The rule is also stated where an author decides, not only where they are told.** `drafts/_workflow_guide`
    carries `drafts.guide.one_draft` on both drafts pages: one draft at a time, everything remembered goes
    onto it in the order it was remembered, and a second direction means applying or discarding what is
    waiting. The three steps answer "how does a change become live" and are silent on "what if I want to
    start something else"; the flash reports the rule after the reader has pressed the control and the
    guide states it on the page they read before deciding.
  - **`drafts.flash.remembered` is deliberately unchanged.** It is printed on every mutation in a
    draft-based universe, and a clause about which draft the change joined would be noise on every one of
    them. The pending count and its link into the drafts page are where an author goes to see which draft
    holds their work.

  Verification: `bin/rails test` — 2,126 runs, 13,334 assertions, 2 failures, 0 errors, 13 skips, and
  **both failures pre-date this change**: `DiscussionsControllerTest` fails because
  `DiscussionMessage#rendered_body` leaves the newline Redcarpet puts after its `<p>`, and `DocsTest`
  finds one broken relative link in a frozen history entry. Both were reproduced against a pristine
  copy of `HEAD` in `/tmp` with none of this change's files, and RuboCop's 5 offences are the same
  pre-existing ones in `app/models/discussion_message.rb` — none in a file this change touched.
  The owner took both as **NOW**, and the entries below fix them; the suite is re-run at the end of
  this date.
  `bin/rails test test/system/draft_workflow_test.rb` — 5 runs, 91 assertions, 0 failures, 0 errors,
  0 skips, which is the browser half: the resume flash is something only a page shows, and the same
  change was walked through `draft_wikipedia_journey_test.rb`, `draft_pending_changes_test.rb`, and
  `review_workflow_test.rb` — 16 runs, 280 assertions, 0 failures — because the guide partial is
  drawn on all three of their pages. Not run: `bun run check:js` (no file under `app/javascript`
  changed), `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no
  dependency or importmap pin changed), and `bun run build:css` (the change adds a Bootstrap class in
  an existing partial rather than a Sass rule; the suite builds the CSS itself on every run). No
  schema migration, so no `db:migrate` was needed and `db/data/**` was untouched.

- **[fixed]** **A rendered message no longer carries Redcarpet's block whitespace.** `rendered_body`
  stripped the `<p>` tags Redcarpet adds and left the newline that comes with them, so every rendered body
  was `"She was here.\n"` — which is what had been failing `DiscussionsControllerTest`'s exact-text
  assertion. One `gsub` for both tags and one `strip` are the whole fix.

  - **The fix belongs in the model, not in the test.** The thread's assertion is right and the newline is
    wrong: the newline is Redcarpet's block formatting, not anything the author wrote, and the same value
    reaches every surface that prints a body — including the notification sentence that quotes a
    reviewer's note. Relaxing the assertion would have left a space inside that sentence for good.
  - **`.strip` trims the ends, not the gaps**, which is why the blank line between two paragraphs of one
    message survives: `test/models/discussion_message_test.rb` asserts that case beside the markdown and
    the HTML filtering.
  - **How it got here, because the record says otherwise.** Commit `25e7a3f0` added Redcarpet 3.6.1,
    `rendered_body`, and the view together, and did not touch
    `test/controllers/discussions_controller_test.rb` (last changed in `8f1a5263`); the entry above claims
    `bin/rails test` — 2,085 runs, 0 failures — for that change. The frozen record is left as it is: this
    entry is what says what the tree does.
  - **The method had no coverage of its own**, which is why the one thing it promises was only reachable
    through a single body on a single page. Four cases now hold it: markdown is rendered without the
    wrapper the view adds, a blank line between paragraphs survives, raw HTML is not rendered as markup,
    and the thread's own test still holds the whole rendered text.

- **[fixed]** **One dead link in this file.** The discussion-markdown finding pointed at
  `0019-collaboration-foundations.md`, which resolves to nothing from `docs/` and is what `DocsTest`
  reported. It is corrected to `adr/0019-collaboration-foundations.md`, and no wording is touched — a path
  that reaches nothing is a broken reference, not a claim about the past.

  Verification for both: `bin/rails test test/models/discussion_message_test.rb test/controllers/discussions_controller_test.rb
  test/docs_test.rb` — 35 runs, 127 assertions, 0 failures, 0 errors, 0 skips; `bin/rubocop` — 473 files,
  no offenses. `bin/rails test test/system/discussion_test.rb test/system/draft_workflow_test.rb` —
  8 runs, 122 assertions, 0 failures, 0 errors, 0 skips, which is where a rendered body is read in a
  browser rather than compared as a string.

  **The whole suite, re-run after both.** `bin/rails test` — 2,129 runs, 13,340 assertions,
  **0 failures, 0 errors, 13 skips**; `bin/rubocop` — 473 files, no offenses. Those two failures and
  those 5 offences were the only red in the tree, and this is the first run of this suite that is
  clean.

### 2026-10-07

- **[changed]** **A pending badge now says what the draft would write.** A record carrying more than
  one remembered change badges a tooltip naming the fields an edit would write and how many changes
  are waiting, so "Pending edit" is a claim the reader can check rather than one they have to trust.
  This was **backlog item 26**, which the conflict phase raised and left open; the contract lives in
  [`conventions.md`](conventions.md#what-a-badge-says-beyond-its-state).

  - **The item priced the wrong cost.** It recorded that naming the fields "costs a per-row read of
    each change's `payload`, which `DraftChanges::Reader` makes a scan rather than a query but not a
    free one". That is not what the code does. `DraftPreview` already walks every remembered change in
    one pass to build its `[record_type, record_id] => state` hash, `changes` loads whole rows
    including `payload`, and the payload is a column — so the keys were already in memory on every
    list page. The state, the count, and the keys now come out of the **same** pass, and the naming
    itself is arithmetic over that hash. The cheap reading of the item is what made this a decision
    rather than a cost question, and `test/controllers/draft_changes_query_count_test.rb` now holds it
    as a difference between one remembered edit and six.
  - **Three options, and the two that were not taken.** The item offered the fields, a bare count, or
    the status quo. **A count with no subject** was rejected as a number that tells a reader they have
    three changes and not what they touch. **The fields printed on the row** — `Pending edit ·
    Description, Tags` — was rejected because a badge is drawn on every row of every list workspace in
    the universe, and spending that horizontal space on the most common badge in the application is a
    worse trade than requiring a hover; it would also have put tag-id and photo keys into row markup
    that has to be worded per model.
  - **A single remembered change adds nothing, and that is a decision rather than an omission.** One
    edit is already fully described by the state sentence, so the tooltip stays exactly as it was for
    it. The alternative — naming the single field too — was rejected because the badge is the ordinary
    case in an editing session and a sentence restating what the word already says is noise on every
    page. It is also the reason the tests below assert an *equality*, not an inclusion: the tooltip
    for one change is unchanged, byte for byte.
  - **Three states, three different answers, from one rule.** A **delete** carries no payload, so it
    names no field however many changes are waiting and says only the count. A **create** already
    renders every submitted value on the row directly above its badge, so it names no field either. An
    **edit** with two or more changes names the fields, bounded at four with the overflow counted, for
    the same reason the sidebar panel is bounded at five: a per-row reading has to be bounded because
    the page draws the row whatever the reader's draft contains.
  - **The partial now takes a record instead of a state.** Fifteen call sites passed
    `state: draft_pending_state(record)`, which is a badge's word with nowhere to put its explanation.
    The badge derives both from one local now, and the details page hands the **record** down through
    `shared/_record_details_identity` rather than the state it had already computed — so a caller
    cannot pass a word without its sentence, and the three surfaces cannot drift apart. A test asserts
    the details page and the list produce the identical tooltip for the same record.

- **[changed]** **A pending row now shows the tags and the photo its author submitted.** A remembered
  create resolves its tag list onto the record's own association and draws its photo, so it no longer
  appears in a list with less than was typed into it. A record's details page carries the pending badge
  and a tag's record list includes the pending rows carrying that tag; the search dropdown is left
  clean on purpose. This was **Former quirk 69** plus **backlog item 27**; the long form is below,
  under Resolved quirks and tech debt.

- **[fixed]** **A Spanish drafts page no longer prints English attribute names.** Every payload key a
  remembered change can carry now has a name in both locale files, and a single submitted id is
  labelled by the association it points at rather than by its column. This was **Former quirk 67**;
  the long form of it is below, under Resolved quirks and tech debt.

- **[fixed]** **A search write the engine refuses after accepting it is no longer silent.** Both queued
  search jobs now read the task the engine answers a write with, so a document the engine refused to
  apply produces a log line naming the document and the engine's reason. This was **Former quirk 56**;
  the long form of it is below, under Resolved quirks and tech debt.

### 2026-10-06

- **[docs]** **`known_quirks.md` was reduced to the findings that are actually open findings.** The file's
  own rule is that it holds verified open oddities and is "not a log" — findings are added and removed,
  never annotated as they leave — and reading it against that rule found four kinds of thing that had
  drifted into it. None was a code defect; all of it was the file doing a job other documents own.

  - **Departure logs.** Findings 36 and 37 narrated, in detail, the gaps that had *closed* since the
    audit: three of 36's four gaps described as fixed with the verification each one got, and 37's
    account of a fixture attempt that was written and reverted. That history lives in
    `delivery_history.md`, which is where the file's preamble sends a reader looking for it. Both
    entries now state only what is still open.
  - **Decisions an ADR already owns as a cost.** Findings 71, 73, and 75 each restated a decision whose
    cost the owning ADR already states in its own *Costs and constraints*: ADR 0019 says two people
    editing one record collide by design and that a false conflict is normal, ADR 0025 records email
    delivery as deferred and why, and ADR 0026 records that a held update is dropped rather than queued.
    Three entries that are a second copy of a sentence three files down is exactly the duplication the
    one-fact-one-home rule exists to prevent. Finding 72 (no branching, forking, or merging) and 74
    (a discussion message is plain text) **stay**, because no ADR states either cost — an entry is the
    only home for a fact nothing else owns.
  - **Architecture described as a finding.** The "Ownership-scope resolution now has one shared adapter"
    bullet was a description of the current system with a fix's framing on it. The adapter is in
    `conventions.md`; what remained as a genuine footgun — the two things a new model must still
    declare — stayed. The framework-route inventory was the same: which of the 25 framework routes are
    inert, which are load-bearing, and why Active Storage must not be treated as dead weight is
    agent-guidance about the system's shape, so it moved to
    `architecture.md#routing--url-generation-the-sharp-edges`, and only the Action Mailbox ingress
    stayed here as the footgun it is.
  - **A section preamble that was itself a log.** The DataFactor follow-up section opened with what that
    report's findings had *already* been delivered as and which of its claims were stale. The section now
    introduces the one finding still open.

  Finding 22 left the file entirely. What remained in it was a description of the repair that had just
  been built plus a SQLite concurrency limitation ADR 0009 had already accepted as the reason it deferred
  a unique position index — an architecture decision, which belongs in the ADR, and it is stated there.

  Verification: `bin/rails test test/docs_test.rb` — 5 runs, 10 assertions. Documentation only; no
  application, test, configuration, or schema change, so the full suite, `test:system`, RuboCop, and
  Brakeman were not re-run for it.

- **[docs]** **Finding 37's reverted fixture attempt moved to the history file, and the pending work became a
  backlog item.** The entry had grown the account of why five fixture files were written and reverted —
  nine tests reading the absence of records — which is history, and the delivery history already had it.
  What is *pending* is "add five files and rework the nine tests that assume the tables are empty", which
  changes what those tests assert and therefore what they prove; that is the owner's call to schedule
  rather than a finding to record, so it is now **Five fixture files and the tests that assume the tables
  are empty** in `backlog.md`.

- **[added]** **`bin/rails positions:normalize` repairs the writes no callback can reach.** The second
  half of finding 22 in [known_quirks.md](known_quirks.md). `PositionedResourceOrder` maintains a
  sequence for an application mutation and `OrderedSequence` repairs one for a write that reached a
  model directly, but **no callback fires for a statement that skips Active Record**: raw SQL from a
  console, `update_column`, `delete_all`, or a `create!` naming its own `position`. Those leave a gap
  that stayed open until something walked the sequence and renumbered it, which is what the finding
  said closing the raw paths would need.

  **The shape is deliberately the one already used for the other derived-data repair.**
  `SequenceNormalizer` takes an `output:`, returns a `Summary`, and exposes `call` /
  `call_for_universe` — the same contract as `Search::Reindexer`, which is why the tasks are
  `positions:normalize` and `positions:normalize_universe[slug]` rather than something new. It runs in
  any environment for the same reason `search:reindex` does: it repairs data the application already
  derives, and the owner chose that over a development-only guard, which would have made the command
  unusable after a production import and required a second command later.

  **Every move is reported, rather than the command refusing to run.** The counter-argument is that a
  reader's narrative order is their work rather than derived data, so silently renumbering a sequence
  nobody had broken would be worse than doing nothing. The answer is that the report *is* the
  safeguard: each line names the model, the record, the sequence it was in, and both positions, so a
  surprising line can be checked and undone by hand. A command that refused to run would not have
  been run at all after the one SQL statement that needed it. The report is tested for what it does
  *not* say too — a record already in place is not a move, because reporting those would bury the
  ones that are.

  **Which records share a sequence is asked of the model, not decided in the service.** Every model
  already declared its group for the instance-level repair; `SequenceNormalizer` holds no record, so it
  reads the same declaration as data — `Model.ordered_sequence_group_columns`, which `Hierarchical`
  narrows to `[scope, parent_id]` and a flat model gets as `[owner_id]`. That required one new
  declaration in `Hierarchical`: `hierarchy_scoped_by :story_id`, replacing three models each writing
  the same private `hierarchy_scope_attribute` method. Three copies of one symbol became one
  declaration, and the validation's answer and the command's answer are now the same line of code.

  **Two derivations are guarded, because a silent omission here is invisible.** The model list is
  `Rails.application.eager_load!` then `ApplicationRecord.descendants` filtered on a `position` column —
  and the eager load is load-bearing, because `descendants` holds only loaded classes, so in a task or
  a console a model nothing had referenced would be missing from the run while the command reported
  success over an incomplete set. An abstract class is rejected first, which is how `TaggedRecordsByTag`
  gets into that list at all. `test/services/sequence_normalizer_test.rb` holds the resulting list
  against the routed controllers in both directions, the same pair `draft_applier_test.rb` holds.

  **Two refusals were chosen over two conveniences.** A model scoped some way the command cannot
  restrict to a universe raises rather than falling back to the whole table, because the fallback
  would normalize every universe while the caller believed it had scoped the run. And one transaction
  per model rather than one for the run, so a failure half way through leaves the models it finished
  consistent and holds a SQLite write lock for as short a time as possible.

  **What this does not claim.** It is not a second writer and takes no scope-owner lock, so
  `PositionedResourceOrder` remains what maintains a sequence while the application is writing to it.
  And a repair is a step somebody has to remember — which is what the second command below is for.

  Verification: `test/services/sequence_normalizer_test.rb` — 13 runs, 51 assertions. Run against the
  test database, whose fixtures are deliberately inconsistent (two Sections share position 0), the
  command reported `moved 11 record(s) across 32 sequence(s) holding 48 record(s)`; a second run
  reported `every sequence is already contiguous`. `bin/rails test` — 2,059 runs, 13,079 assertions, 0
  failures, 0 errors, 10 skips. `bin/rubocop` clean.

- **[added]** **`bin/rails positions:status` reports a broken sequence without writing anything.** The
  first half of this closes the repair path; this closes the half a repair cannot. `positions:normalize`
  is a step somebody has to remember, and no amount of a good repair makes a forgotten step visible —
  which is the difference between "the command exists" and "somebody finds out".

  **One walk, two verbs, so the check cannot drift.** `#call` repairs and `#check` reports; both go
  through the same `inspect_model`, and the only difference is a `prefix` on the report line and
  whether the answer is written down. That is what makes the check trustworthy: it cannot end up
  looking at a different set than the repair would fix, which would leave it going green while the
  repair still had work to do — worse than having no check at all. A test asserts the two report the
  same moves, not merely that both work.

  **The lines say which of the two things happened.** `would move Scene "X" …` against a check and a
  bare `Scene "X" …` against a repair, because "position 7 -> 3" printed by a command that changed
  nothing is the one way this output could mislead somebody acting on it.

  **It exits non-zero, and that is the point.** Run from CI or a script, "printed nothing" and
  "everything is broken" have to be different answers, or the command only helps a person who is
  already watching the terminal. The task tests hold the exit code, the refusal of an unknown slug,
  and — the property that makes it usable from a build at all — that it **writes nothing**; a check
  that quietly repaired would turn a failing build into a passing one.

  **One thing the task tests had to get right, recorded because it cost three attempts.** `abort`
  raises `SystemExit` from inside the task action and writes its message to **stderr**, so the helper
  swaps both streams by hand rather than using `capture_io`, which would let the exception through and
  lose everything written before the abort — which is the output the tests are about.

  What remains open in finding 22 is now only the concurrency half: two out-of-band writes are made
  self-consistent one after another rather than serialized, because SQLite has no portable row lock.
  That is the limitation ADR 0009 already accepted.

  Verification: `test/tasks/positions_tasks_test.rb` — 7 runs, 27 assertions, run three times for the
  random ordering. `test/services/sequence_normalizer_test.rb` — 18 runs, 67 assertions. Run by hand
  against the test database, `positions:status` exited 1 listing the broken sequences and wrote
  nothing; after `positions:normalize` it exited 0 printing `every sequence is contiguous`.

- **[fixed]** **`bin/rails test` was reading the developer's `.env`, and it made the suite
  non-deterministic.** Found while verifying finding 22, not by it: the ordered-sequence work made
  `bin/rails test` fail roughly one run in three on
  `UniverseDataLoaderTest#test_the_loader_gives_every_user_in_the_universe_the_password_it_resolved`
  (`Expected false to be truthy` on `assert loader.password.generated?`). Stashing the change and
  running the clean tree reproduced it, so it was pre-existing and unrelated — but it was real, and
  the cause was not where the failure pointed.

  **The symptom was one test; the cause was the whole test process.** `LocalPassword.resolve` reads
  `UNIVERSE_MAKER_DEV_PASSWORD` and generates a value only when it is absent, so the failing
  assertion was really saying *this process has a configured password* — and the repository's
  `.env` sets exactly that variable. Instrumenting `LocalPassword.resolve` showed the value arriving
  with `boot=nil`: the process started clean and acquired the developer's value **during** the run.
  Tracing `ENV` writes (a TracePoint on `:c_call` missed it, because `ENV`'s `[]=` is a singleton
  method rather than a class-level one, so the trap had to be a prepended module) named the writer:
  `test/deployment/kamal_configuration_test.rb` → `Kamal::Configuration.create_from` →
  `kamal/secrets.rb:1` → `require "dotenv"` → `Dotenv::Rails`, whose Railtie loads
  `.env.{test}.local`, `.env.{test}`, and `.env` into `ENV`.

  **Why this produced a one-in-three flake rather than a straight failure.** `parallelize` forks one
  process per worker, and the `require` happens once per process. A worker therefore acquires the
  value the first time any of its tests touches Kamal, and every later test in that same worker sees
  it. The failing test exists in one process only, so it failed exactly when the run's distribution
  put it in a worker that had already loaded Kamal — which is random per run. That is the whole
  defect in one sentence: **a test whose answer depends on which worker it landed in is not testing
  the thing it names.**

  **The fix contains the leak at the call that causes it.** `KamalConfigurationTest` snapshots
  `ENV.to_hash` in `setup`, restores it in `teardown`, and — the part that actually matters — restores
  it around each `Kamal::Configuration.create_from` through `without_leaking_dotenv`. Restoring only
  in the teardown would have been a different bug: whichever Kamal test ran *first* in a worker
  would still be asserting against a polluted environment, so the flake would have moved rather than
  gone. The whole environment is snapshotted rather than the one variable because what the load
  writes is whatever the developer's `.env` holds, and the test cannot know those names in advance.

  **A test asserts the containment, so this cannot come back quietly.** `building a configuration does
  not leave the developer's .env in this process` compares `ENV.to_hash` before and after. The
  failure this fixes would otherwise have been visible only as a random red elsewhere, and the
  obvious response — re-running until green — is the one response guaranteed to hide it.

  **The second-order cost was the reason to do it now rather than record it.** Beyond the flake, a
  test process was holding the developer's real secrets, and `UniverseDataLoaderTest` calls the
  loader with `environment: :development`, so the accounts it created were being given the
  developer's actual configured password. That is a local-only value, but "the test suite reads your
  ignored secrets file" is not a property a project should have quietly grown.

  Verification: `bin/rails test` run six consecutive times after the fix — 2,046 runs, 13,024
  assertions, 0 failures, 0 errors, 10 skips on every run, against roughly one failure in three
  before it. `bin/rubocop` clean.

- **[fixed]** **A positioned record that leaves or rejoins its sequence outside
  `PositionedResourceOrder` now closes its own gap.** Finding 22 in
  [known_quirks.md](known_quirks.md) had two halves that had drifted apart: `Hierarchical` closed the
  gap after a **direct hard destroy**, while the two flat sequences added with the Scene deliveries —
  the Story's `Scene` order and the Scene's `SceneElement` order — had no equivalent callback at all.
  The asymmetry was visible in one line of reproduction: three Sections through the service and then
  `destroy!` went `[0, 1, 2]` → `[0, 1]`, and the same three Scenes went `[0, 1, 2]` → `[0, 2]`.

  **Reproducing it first turned up a third path, and it is the one the application itself uses.**
  `SoftDeletable#soft_delete` writes `deleted_at` through `save!`, so `after_destroy` never fires for
  it — and every controller in the application soft-deletes rather than destroys. A direct
  `section.soft_delete` left `[0, 1, 2]` → `[0, 2]` on a **hierarchy**, which had always been described
  as the self-repairing case. The finding's own framing was therefore narrower than the defect: the
  repair was not "hierarchies have it and flat sequences do not", it was "the one hard-destroy path
  nobody uses has it, and the other two have nothing".

  **The fix is one concern, `OrderedSequence`, on three moments.** `after_destroy`,
  `after_soft_delete`, and `after_restore` each renumber the whole sibling group. `Hierarchical`
  includes it and overrides only `ordered_sequence_scope` — the group a `parent_id` names — which
  deletes the copy of the algorithm the concern had been carrying, so there is now one implementation
  of "what is a sibling group" rather than two that agreed by hand. The two flat models declare
  `ordered_sequence_within :story` / `:scene`, naming the owner whose collection *is* the sequence.

  **`SoftDeletable` grew the two callbacks it was missing.** `define_model_callbacks :soft_delete,
  :restore`, run inside the transaction that wrote `deleted_at`, immediately after the `save!` that
  wrote or cleared it. Inside the transaction is the load-bearing part: a repair that fails must roll
  the delete back rather than leave a deleted record beside a sequence nothing fixed, which is what
  `PositionedResourceOrder` already guarantees for a controller destroy. `restore` was not in a
  transaction at all and now is.

  **Restore renumbers the record *with* the group, which is the one place this could have gone wrong
  quietly.** The pre-existing callback excluded the record by id, correctly, because a destroyed row
  needs its siblings numbered around the hole it left. A returning record is in the opposite
  situation: its own `position` is a stale slot that a record created while it was away may now hold,
  and renumbering by `(position, id)` puts it back where it was — its older id wins the tie — instead
  of appending it to the end and silently reordering a story every time a draft was undone. The test
  asserts that case directly (`a restore renumbers the sequence when the slot it left was taken`), and
  the exclusion is gone from both paths because it would have been redundant on delete and wrong on
  restore.

  **`SoftDeletable` is a declared dependency of the concern, not an include-order assumption.** Most
  positioned models write `include Hierarchical` above `include SoftDeletable`, which made
  `after_soft_delete` an undefined method at class-definition time. `OrderedSequence` declares
  `include SoftDeletable` the way `Hierarchical` declares this one; every positioned model already
  soft-deletes, so the dependency grants nothing it did not have.

  **What is deliberately still true.** The service is unchanged and remains the only path that locks a
  scope owner — this is repair, not a second write path, and creates and moves still go through
  `PositionedResourceOrder` unchanged. A controller destroy therefore normalizes twice, the second
  time as a no-op; the duplicate SELECT was judged cheaper than a mechanism to suppress it. Raw SQL,
  `update_column`, `delete_all`, and a `create!` that names its own `position` still bypass all of it,
  because no callback runs for a write that skips the model, and there is still no import or console
  workflow that renormalizes a sequence on demand. Finding 22 stays open, rewritten to those four
  paths rather than to the model paths that are now closed.

  Verification: `bin/rails test` — 2,045 runs, 13,023 assertions, 0 failures, 0 errors, 10 skips
  (line coverage 95.77%, branch 83.76%); `bin/rubocop` — 466 files, no offenses. `test:system` and
  `bin/brakeman` were not run: no view, JavaScript, or route changed.

- **[docs]** **`known_quirks.md` was cleaned of its own departure log, and two already-fixed findings
  left it.** The file had grown a 55-line preamble narrating which findings had left it and when — a
  hand-maintained changelog sitting in the one document whose stated rule is that it holds open
  findings only — plus a `Sweep of 2026-10-06` section restating an entry already made here. Every
  fact in that preamble was already recorded in this file (findings 64, 68, 66, 23, and 58 between
  four and twelve mentions each), so the preamble was a second source of truth with no content of its
  own and a standing obligation to be edited by hand on every future change.

  **Why deleting the history is safer than keeping it current.** A departure noted in two places is
  correct until one of them is missed, and the miss is invisible: the entry it names no longer exists
  either way. Findings 39 and 62 were exactly that failure — both fixed on 2026-10-06, both recorded
  here at that entry which calls them "two halves of one script's honesty", and both still sitting in
  `known_quirks.md` with a "fixed on 2026-10-06" paragraph inside them, describing a defect a reader
  could go looking for. The preamble's length was the symptom; the duplication was the cause.

  **What replaced it.** A six-line preamble stating the rule that makes the duplication unnecessary —
  findings are added and removed, not annotated as they leave, and the history lives here and in
  `CHANGELOG.md` — the audit provenance, and the standing instruction to re-verify a finding against
  the code before acting on it. That last lesson was the one durable thing in the `Sweep` section and
  in the preamble, and it now appears once, in **Audit baseline and evidence**, where a reader meets
  the 226-test numbers from the 2026-09-24 pass that are otherwise easy to mistake for today's. The
  `Sweep` section went with the rest; the earlier entry above that describes adding it is left as
  written, because this file is a frozen record and the section did exist when it was written.

  Also removed: a dangling reference to `finding 51`, which left the file long before that pointer was
  written. The 12 open findings, their severities, and their evidence were re-verified against the
  tree first and none of them was stale — 22, 36, 37, 49, 50, 52, 56, 57, and 67 all still describe
  the code, and 71–75 still describe ADR-backed decisions rather than defects.

  Verification: `bin/rails test test/docs_test.rb` — 5 runs, 10 assertions, 0 failures, 0 errors,
  0 skips. No application, test, configuration, or schema change, so the full suite, `test:system`,
  RuboCop, and Brakeman were not run.

- **[added]** **`script/demo` runs the development data tasks with the configured password.** The owner has
  a password in `.env` and kept getting a different one on every rebuild, and the cause was structural
  rather than accidental: `Development::LocalPassword` reads `UNIVERSE_MAKER_DEV_PASSWORD` from the
  process environment, the application has no `.env` loader by design, so a plain
  `bin/rails db:demo:reset` fell through to a generated value every time. The script reads the
  variable out of the ignored `.env` and exports it into the task's environment.

  **Why a wrapper rather than a dotenv dependency.** Adding `dotenv-rails` would load the file at
  boot, which is a change to the application's boot path for a problem that only a developer running
  a local task has — and `bin/dev` deliberately runs foreman with `--env /dev/null` so that a stray
  shell export cannot change what the development server sees. A task-scoped wrapper keeps the fix
  where the problem is. It also had to stay out of the process's arguments: passing the value as
  `UNIVERSE_MAKER_DEV_PASSWORD=… bin/rails db:demo:reset` would have put it in shell history and in
  any agent's tool-call log, so the file is read inside the script and the value is exported by name.

  **The file is read, not sourced.** `source .env` executes whatever the file contains, and a dotenv
  file is not a program; the script scans for the one key it wants. It tolerates an `export` prefix,
  one matching pair of quotes, and surrounding whitespace, because those are the shapes a developer
  actually writes, and it strips quotes rather than passing them through as part of the password.

  **Reset stays first-universe-only.** `script/demo reset dark lotr` performs the documented two-step
  workflow: one reset, then the create-only loader for the rest, because a second reset would drop
  what the first loaded. The script supplies `CONFIRM_DB_RESET=1` on the developer's behalf — the
  explicit subcommand is the deliberate choice — while the task's own development-only guard is left
  untouched. A missing or blank `.env` value is reported rather than passed over, so the loader's
  generated fallback stays visible instead of becoming a surprise.

  **Verification (2026-10-06)**

  - `bin/rails test test/tasks/demo_script_test.rb` — 15 runs, 42 assertions, 0 failures, 0 errors,
    0 skips. The cases run the script from a scratch copy with a stubbed `bin/rails` that reports the
    environment it received, so no test can reach the real development database. Password comparisons
    assert on a SHA-256 digest rather than the value, so a failing assertion cannot print the password
    into the test log either.
  - The tests were checked against two deliberate mutations: adding an `echo` of the value failed two
    cases with "printed the development password", and removing the quotes from the `export` failed
    the metacharacter case.
  - `bin/rails test` — 2,021 runs, 12,913 assertions, 0 failures, 0 errors, 10 skips.
  - `bin/rubocop` — 462 files, no offenses. `bin/brakeman --no-pager` — 0 errors, 0 security warnings.
  - `script/demo check dark` and `script/demo check lotr` — both passed, and neither printed a value.
  - `script/demo reset dark lotr` rebuilt the development database and loaded both universes, printing
    no password. Queried afterwards: `dark@dark`, `collaborator@dark`, and `lotr@lotr` all authenticate
    with the `.env` value, `lotr@lotr` rejects a wrong password, and the same check confirmed the
    ambient shell did *not* have the variable exported — which is the gap this change closes.

  Not run: `bin/rails test:system` (no UI or JavaScript changed), `bun run check:js` (no file under
  `app/javascript` changed), `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no
  dependency, importmap pin, or vendored asset changed). No container build or Kamal validation.

- **[fixed]** **The smoke script can no longer pass a rejected login, and no longer leaves anything
  behind.** Findings 39 and 62 were two halves of one script's honesty, and both are fixed together.

  **The login check asserted almost nothing.** It compared the response code to `302`, and
  `SessionsController#create` answers `302` in both branches: a success redirects to
  `after_authentication_url`, a rejection back to `new_session_path` with the `sessions.failed`
  alert. A wrong password, a rate-limited attempt, and an expired CSRF token all satisfied it. The run
  did still fail overall — the later checks were reading content that was never behind a session — but
  the one line standing between a bad credential and nine pages of meaningless output reported success.

  **Both halves of the answer are now asserted.** The redirect **target** (a rejection's is the
  sign-in page itself, which now exits 1 with an explanation instead of continuing) and the presence of
  the signed `session_id` cookie — the cookie `Authentication#start_new_session_for` writes and the
  one the next request is authorized by, which turned out to be `session_id` rather than a Rails
  default, so the check names what the application actually sets.

  **Verified against a live development server, both ways.** With the real password the whole run
  passes and reports the target it reached; with a deliberately wrong password it stops at the login
  line with exit 1, which is the case the old code reported as `ok - login succeeds`.

  **The filesystem handling leaked in three ways.** Fixed `/tmp` filenames meant two concurrent runs
  overwrote each other's cookie jar and captured HTML; there was no cleanup trap, so an early `exit 1`
  or a Ctrl-C left the created story in the development database with no trace of who made it; and
  `bin/rails runner` was invoked without `RAILS_ENV`, so a development-only task could be pointed at
  another environment's data by whatever the ambient variable said. The script now owns one
  `mktemp -d` directory removed by an `EXIT INT TERM` trap, `cleanup` destroys the story — with the id
  recorded the moment it is known, before the assertion that can exit early — and `RAILS_ENV=development`
  is exported. Confirmed after the change: no `/tmp/smoke_test.*` directory survives a run, and
  `Story.where(name: "Smoke Test Story").count` is 0.

  **What did not change, deliberately.** The script is still not in GitHub CI, so it is a manual smoke
  test and not a substitute for the request or browser suites. Adding it to CI would mean standing up a
  server inside the job, which is a different piece of work with its own failure modes; `docs/development.md`
  now says this rather than leaving it to be discovered.

- **[fixed]** **The two documentation claims in finding 37 are fixed; the fixture gap behind them is
  not, and is now recorded as the gap it is.** `docs/development.md` said fixtures load "all content +
  tag fixtures" while `test/fixtures/` has no file for `relations`, `ownerships`, `relation_tags`,
  `ownership_tags`, or `universe_memberships`, and `docs/README.md` advertised an absent
  `docs/images-to-ai/` directory. Both now say what is true: the development guide names the four
  content models and four taxonomies that do have fixtures and lists the five that do not, and the
  README row is gone.

  **The fixtures themselves were attempted and reverted, and that is the useful finding.** Five files
  were written — plus a Character in universe two, which no fixture had, so a cross-scope assertion
  had nothing on the far side to point at. The suite then failed **nine tests**, and every failure was a
  test reading the *absence* of records rather than their content: `RelationTagsControllerTest` asserts
  an empty taxonomy state, `HasManyTagsTest` asserts a tag carrying nothing, and three
  `MembershipsControllerTest` cases create the very row a fixture would already hold (the last failing
  with `User has already been taken`, the membership unique index working correctly). One further
  collision was structural rather than incidental: `relation_tags` and `ownership_tags` have `taggable`
  but **not** `show_in_menu`, because only the four menu taxonomies carry that column.

  **Why that was reverted rather than pushed through.** Closing the gap means reworking nine tests that
  assume those tables are empty, which changes what they assert and therefore what they prove. That is
  a larger piece of work than a Low documentation finding has earned, and it is a judgement about test
  intent rather than a defect. `known_quirks.md` keeps finding 37 open and now says all of this, so the
  next reader inherits the reasoning rather than re-deriving nine test failures.

  Verification: `bin/rails test` — 2,031 runs, 12,953 assertions, 0 failures, 0 errors, 10 skips, run
  after the revert; the nine-failure run is the evidence for the decision. The smoke script was run
  against a live development server on :3000, both with the real password (whole run passes) and with
  a deliberately wrong one (stops at the login line, exit 1).

- **[docs]** **Every remaining open finding was re-verified against the tree, and the stale ones were
  corrected instead of acted on.** The file's findings date from a 2026-09-24 audit against commit
  `8fcf4d4`, and re-reading them rather than re-running them showed three had gone stale — 58 claimed
  a failing browser test that passes, 23 claimed missing database constraints a migration had already
  added eight days earlier, and 37 claimed a statement `docs/development.md` no longer made. None of
  the three was a code defect, so acting on any of them would have been work on the wrong thing.

  Two more needed narrowing. **36** claimed there was "no coverage measurement or threshold", which
  stopped being true when `test/coverage_helper.rb` gained its `CI`-gated floors; its rewrite now
  separates the three closed gaps from the one still open — Solid Cache/Queue/Cable is exercised by
  neither a job nor a test, which is the half a real deployment actually depends on. **56** said the
  search jobs "hand a document to the engine and return", which is true but reads as total silence;
  both jobs `rescue Meilisearch::Error` and log, and the entry now says why that does not cover this
  case — a synchronous error is raised before the task exists, while a task the engine later marks
  `failed` never raises at all. **22** was left substantively unchanged but now carries the measured
  reproduction that backs it, and **37** keeps only the two claims that survive.

  `known_quirks.md` gained a **Sweep of 2026-10-06** section recording that these entries were written
  before the work that contradicted them landed, so "open" had come to mean "not yet re-read" for some
  of them. The lesson it states is the one this project keeps paying for: a finding has to be
  re-verified before it is acted on.

  Verification: `bin/rails test test/docs_test.rb` (5 runs, 10 assertions, 0 failures) and
  `bin/rubocop` (464 files, no offenses). No application, test, configuration, or schema change.

- **[docs]** **Two more stale findings were checked and corrected rather than acted on.** Finding 23
  claimed the seven legacy tag join tables have no database integrity constraints; migration
  `20260928120000` gave them all foreign keys and a unique-pair index three days after the finding was
  written, and this file was never closed. Its resolution is in **Resolved quirks and tech debt**
  below rather than here, because nothing was built to fix it. Finding 37 was re-verified: its fixture
  and `images-to-ai` claims hold, but the "development guide calls `test/helpers` effectively empty"
  claim stopped being true and the file list it named was three of six. The **framework-routes**
  bullet was rewritten after probing each family rather than re-reading the sentence: Active Storage
  is **load-bearing** (it serves every record photo), the Action Mailbox ingress endpoints 404 because
  `ActionMailbox.ingress` is `nil`, and the `rails/conductor` endpoints 403 outside development. The
  old wording called all three "unused", which is the framing that leads a reader to delete the photo
  routes. `docs/data_model.md` carried the same wrong claim about the legacy join tables and was
  corrected in the same change.

  Verification: `bin/rails test test/docs_test.rb` (5 runs, 10 assertions, 0 failures). No application,
  test, configuration, or schema change, so the full suite was not re-run.

- **[fixed]** **Five open quirks from the 2026-09-24 audit are closed.** The route table advertised
  actions no controller has and pages no template renders; `User` validated nothing its `NOT NULL`
  columns imply; a reversed interval saved; a composite slug depended on tag assignment order; and the
  fixed-navbar click finding described a test that does not fail.

  **Routes (finding 20).** `resources` names seven verbs whether or not they exist, and the two ways
  of being wrong look different from outside: a missing action answers `ActionNotFound` (**404**),
  while an action with no template answers `ActionController::MissingExactTemplate` (**500**). The
  session resource was advertising `show`, `edit`, and `update`, and the password resource `index`,
  `show`, and `destroy` — `passwords#index` in particular would have been a page listing every
  outstanding reset token. The worse half was the four modal-edited content models: Characters,
  Items, Events, and Sections each had a `new` action that built an instance variable only a missing
  `new.html.erb` would have read, so `GET /u/<slug>/characters/new` was a server error. Locations
  had no `new` action at all, so the same URL was a 404 for a different reason.

  **Why restrict rather than add pages.** The alternative was to implement `new` and `edit` for five
  models. The modal already holds each of those forms, and a second page for the same record would be
  a parallel UI pattern — the thing `conventions.md`'s three page patterns exist to prevent. The
  `parent_id` the old `new` actions read is still accepted by `create`, so hierarchical creation is
  unaffected. The dead `new_url`/`edit_url`/`delete_url` locals that `locations/index` and
  `sections/index` passed to `shared/_taxonomy_tree` went with them: the partial has not read those
  three since the tag controllers were restricted, so they were strings naming routes rather than
  wiring.

  **The test that keeps it closed** is `test/routing/route_action_contract_test.rb`, and it asserts
  two halves rather than one, because the finding had two. Every route must resolve to an action the
  controller implements, and every **GET** must resolve to an action with a template. The template
  half is per request verb rather than per action, because a JSON-only mutation correctly renders
  nothing — asserting it per action would have flagged every controller in the application. Framework
  routes are excluded by asking where a controller's own file lives rather than by a name prefix,
  since Rails and Turbo ship real controller classes that resolve to constants just as successfully
  as ours do. Verified by mutation: widening `resources :characters` back to all seven verbs fails
  three of the four cases, reporting both `(no template)` and `(no such action)`.

- **[fixed]** **`User` validates the columns its schema declares `NOT NULL`.** `users.name` and
  `users.email_address` are `null: false` and `User` had no presence validation, so a model caller
  could see `valid? == true` and then receive `ActiveRecord::NotNullViolation` from `save!`. There
  is no public registration controller, so the reachable callers are the fixtures, the
  development-data loader, and a console — which is exactly where a validation message beats a 500.

  **One existing caller was relying on the gap.** `DiscussionsControllerTest`'s "a message whose author
  has no name states it rather than rendering an empty author" existed precisely because a nameless
  user could be created. The behaviour it protects is real — `NOT NULL` rejects only `NULL`, so an
  empty *string* from a direct write or an import is still possible, and a message with no visible
  author is the anonymous block the thread refuses to show — so the test now writes its row with
  `save!(validate: false)` and assigns the slug itself, because `HasSlug` runs in the same
  `before_validation` chain the skip bypasses. The claim that `users.name` carries no presence
  validation moved out of `conventions.md`'s discussion section with it.

- **[fixed]** **A reversed interval is now a validation error, and an open one is not.** `Event`,
  `Relation`, and `Ownership` all record a span, and all three accepted a range whose end precedes its
  start — which saves, renders as "From the later date until the earlier one", and is then read
  inconsistently by a reader, the Timeline, and `shared.in_world_range`. The decision asked of the
  owner was the one the finding called contract-dependent: **reject reversed, allow open**. A nil end
  is an interval that is still running or whose end is not known, and both existing fixtures and demo
  data rely on it; refusing those would have needed a migration and a UI answer for what replaces an
  open range. Only a range with **both** ends present is checked.

  The rule lives in a `TemporalInterval` concern declared per model
  (`has_temporal_interval from: :start_datetime, to: :end_datetime`) rather than as three
  hand-written validators, because three copies of one sentence is how a fourth model ends up with
  two of them. The error attaches to the **end** attribute, which is the field whose value cannot be
  right, and the message is one `shared.errors.interval.must_not_be_reversed` key rather than three,
  because `errors.format` already supplies the noun through the attribute name.

  **The Timeline's tolerance stays, and is now reachable only from outside the model.**
  `TimelineLayout#well_formed_range?` exists because a reversed range could reach it; it still can,
  through direct SQL, an import, or a row written before this validation existed, so the guard was
  left in place rather than removed. Its test now writes the row with `update_column` — twice, for the
  reversed datetime and for the declaration that contradicts it — because a full `update!` would
  revalidate the row and refuse before the layout ever saw it. The comment above that test said
  outright that a reversed interval was "legal data — nothing validates it yet", which is exactly the
  kind of stale duplicate this project keeps an owner document to prevent; it now says how the row is
  actually written.

- **[fixed]** **A composite slug reads its tag segment in a defined order.** `Relation` and
  `Ownership` embed one tag in their generated slug and were reading `relation_tags.first` /
  `ownership_tags.first` off an unordered HABTM collection, so two records carrying the same tags in a
  different assignment order produced different slugs — which breaks a symbolic `db/data` reference
  and a class-level lookup at the same time.

  **Why order by slug rather than by id.** Either makes the answer deterministic; slug is the value
  that ends up in the address, so ordering by it makes the segment a function of *which* tags are
  assigned rather than of the order they were created in, and a data reload that reassigns ids does
  not move the address. `HasManyTags#first_tag_slug` reads the association in Ruby rather than
  issuing `ORDER BY slug LIMIT 1`, because the record being slugged is new and its join rows do not
  exist yet — a query returns nothing and the segment silently vanishes, which is what the first
  attempt did. Both models' tests assert the two orders produce the same slug *and* that the segment
  is the first tag by slug, so a regression to "some tag" fails rather than passes quietly.

- **[docs]** **The fixed-navbar click finding described a test that does not fail (finding 58).** The
  entry claimed `test/system/authentication_test.rb`'s sign-in-and-sign-out case failed because
  Capybara scrolls an element into view and a `position: fixed-top` navbar does not move with the
  document, and that sign-out therefore had "no browser-level coverage that does not work around
  it". The test asserts `assert_current_path new_session_path` immediately after clicking **Log out**
  and the whole suite is green. Running the full browser suite at both the configured
  `screen_size: [1400, 1400]` and a shorter `[1400, 900]` reproduced no failure either way, which is
  consistent with the diagnosis: at either height the document does not scroll on these pages, so
  Capybara's scroll-into-view is a no-op and the click lands where it is aimed. The entry was
  removed rather than reworded, because what it described was a hypothesis about a harness limitation
  that no evidence supported.

  **The workaround it described is gone too, which is the part that was true.**
  `SettingsStartPageTest#sign_out` drove the same form with
  `page.execute_script("document.querySelector('form.button_to button').click()")`; it now clicks
  **Log out** the way a reader does, and passes on repeated runs of the file and in the full suite.
  Removing it is the coverage the finding said was missing: the sign-out path now has a browser-level
  case that exercises the real control. The one thing worth keeping from the diagnosis is that a fixed
  navbar *can* interact badly with a scrolling harness, so a future failure of this shape should be
  read as a viewport problem before it is read as a defect in sign-out.

  Verification: `bin/rails test` — 2,031 runs, 12,953 assertions, 0 failures, 0 errors, 10 skips;
  line coverage 95.73%, branch 83.82%. `bin/rails test:system` — 173 runs, 2,336 assertions,
  0 failures, 0 errors, 0 skips. `bin/rubocop` — no offenses. The route contract test was checked
  against a deliberate mutation (see above). Not run: `bun run check:js` (no file under
  `app/javascript` changed), `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`, and
  `bun audit` (no dependency or importmap pin changed), and `bun run build:css` (no asset changed).
  No schema migration, so no `db:migrate` was needed and `db/data/**` was untouched.

### 2026-10-05

- **[docs]** **The two collaboration decisions that arrived without an ADR now have one.** The notification
  system and the live-update channel were delivered with their rules written down and no record of why,
  which is the one thing an ADR is for. ADR 0025 holds the notification decision — a stored sentence
  with no foreign key, and one recipient rule per kind — and ADR 0026 holds the live-update decision —
  a signed refresh, never rendered content. Neither restates `conventions.md`; each records the forces
  that made the alternatives wrong.

  **Why two ADRs rather than one "collaboration architecture" record.** Every other collaboration
  decision already has one, and they are per-decision for a reason: 0019 settles the mode, the
  polymorphic reference, and the version stamp; 0020 the interception; 0021 the applier; 0022 the
  editing session; 0023 the badges; 0024 the stored outcome. A single architecture ADR on top of those
  would be a map that could fall out of step with six records that already explain themselves, and it
  would have no decision of its own to state — which is the test the format asks for. The gap was
  narrower and easier to name: the notification bell and the websocket were the two halves of phase 6
  that had no reasoning behind them, because neither was a decision somebody had to make twice.

  **The deferrals became open findings rather than a status paragraph.** The collaboration item
  carried a `**Deliberately deferred:**` list — per-field conflict detection, Google-Docs-style
  collaborative editing, markdown in discussions, email notifications, draft branching/forking,
  draft merging — which would have been deleted with the item. Each is now a numbered finding in
  [`known_quirks.md`](known_quirks.md) (71–75), because every one of them is a behaviour a reader can
  reach today and be surprised by, which is what that file holds; the backlog item had been recording
  decisions nobody had made, which is what that file holds. The distinction matters: a quirk says "this
  is what happens and here is why it is defensible", while a backlog item says "somebody should decide
  this", and mixing them is how a pending product question ends up documented as though it were a
  settled behaviour. Branching and merging share one entry (72) because they are the same fact — a
  draft is a linear set of changes — with one cause (the partial unique index) rather than two
  findings. ADR 0025 and 0026 keep the *rejected alternative* for each of the two that touch their
  decisions (email delivery, shared editing); a rejection explains why and a finding says what a
  reader sees, and the reader-facing half is what was at risk of being lost.

  **Verification.** `bin/rails test` — 1973 runs, 12701 assertions, 0 failures, 0 errors, 10 skips,
  including `test/docs_test.rb`, which checks every link, every cross-document anchor, and that no
  heading is owned by two documents. Not run: `bin/rails test:system` and the linters, since no
  application code, test, or style changed.

  **What else moved.** `data_model.md`'s two `notifications` entries listed three kinds and named
  `Notification::KINDS`, so after the fourth kind landed they read as the whole set; both now name
  `discussion_reply`. `conventions.md`, `architecture.md`, and `features/navigation.md` gained links
  from the sections that own each rule to the ADR that owns its reasoning. No application code, test,
  or schema changed.

  **Verification.** See the deferrals entry above, which supersedes this line: the full suite was run
  for the whole slice, not only the documentation test.

- **[added]** **Collaboration phase 6, slice 6.2: a page says so when another reader's write changes
  what it would show.** `LiveUpdates` publishes a Turbo Stream refresh to three signed streams —
  universe, discussion, reader — and `live_update_controller.js` applies the refresh only when the page
  holds nothing unsent, holding it and showing a notice otherwise. The review workflow's three events
  reach a browser through the notification each of them already writes; the current rules are in
  [`conventions.md`](conventions.md#real-time-updates).

  **A live update is a signal, never a page, and that was the whole design decision.** The obvious
  implementation — broadcast the rendered rows, the appended message, the new bell count — is the one
  this application cannot make. A broadcast is rendered by `ApplicationController.render` outside any
  request: no session, no `Current`, no locale of the reader receiving it, no authorization answer for
  them. Broadcasting a message would send it in whatever language the *sender* happened to be browsing
  in, and broadcasting a list would announce records to a subscriber whose access to that universe had
  since been withdrawn — which is not a hypothetical in this application, because
  `Notification.discussion_replied!` already drops participants for exactly that reason. A refresh sends
  nothing but *look again*: the reader's own browser re-requests the page through their own session, in
  their own language, and the page answers for them. This is the same boundary ADR 0016 draws for
  client-side strings — the server resolves it, the browser prints it — applied to a delivery channel,
  and it is also why the design has no partial-rendering story to keep honest.

  **Three streams, and the review workflow got none of its own.** The three audiences are the three
  questions a reader can have: *did the records here change* (a draft was applied, so every list of the
  universe is stale), *did this thread gain a message* (the readers already looking at it), and *was
  something said to me* (one reader's bell). A submission and a decision **already** write a
  notification to exactly the people who need to know, with recipient rules this feature has already
  settled and tested. Broadcasting a fourth and fifth stream for them would have been a second copy of
  those rules, free to disagree with the rows about who is told — so they are delivered by the
  notification write itself, on the reader's own stream, which is one fact with one home.

  **The refresh is taken over by the client, and that is not decoration.** A composer, a reviewer's
  notes, a submission message, and a modal editor's JSON payload are all unsent work, and Turbo's own
  handling of a refresh action — re-request the page — throws all of them away without asking.
  `live_update_controller.js` cancels it at `turbo:before-stream-render` and decides by one question:
  does this page hold anything the reader typed that the server did not send? A field is unsent when its
  value differs from `defaultValue`, and an open modal counts for the same reason a dirty field does. The
  answer being no, the refresh is applied; being yes, it is held and the floating notice appears, so the
  reader decides when their work is worth losing. That is the only decision here that is actually theirs.

  **Two things the question has to exclude, both found by the browser rather than by reading the code.**
  A `range` input is given its value by the photo editor's own controller *after* the page arrives — the
  zoom slider is rendered with no value and `100` is written into it — so comparing it against
  `defaultValue` reported every list workspace as holding unsent work, because every modal editor is in
  the DOM even while it is closed, and every live update in the application was held as a result. A
  `checkbox` is worse: its `value` is the string `"on"` whether or not it is ticked, so asking would say
  every page in the application is unsent. The set of types the question is asked of is now one constant
  at the top of the controller, and both exclusions have a `bun test` naming the defect.

  **The reader's own browser is left out by Turbo, not by us.** `turbo_stream_refresh_tag` carries
  `request-id`, and the browser remembers the ids of requests it has just made, so a refresh carrying
  one of them is its own echo. The controller deliberately **does not** take over a broadcast carrying
  that attribute: the question it answers is about what is typed on the page, and re-deciding Turbo's
  echo rule would mean keeping a second list of the browser's recent requests.

  **The signed stream name is the authorization, and it is why a guest gets no live page at all.** A
  stream a page never named cannot be subscribed to, because `Turbo::StreamsChannel` verifies the
  signature and refuses one that does not check out. The subscriptions render only where the request
  has already authorized that reader for that universe, and a **guest** renders none — for
  `ApplicationCable::Connection`'s reason: a websocket with no session is refused, so the element would
  open a connection rejected on arrival. Guests read this application by loading pages, which is what
  they did before this slice, and that is now a stated boundary rather than an accident.

  **The test environment's cable adapter changed from `test` to `async`,** and that is the price of
  proving any of this in a browser. The `test` adapter records what was broadcast and delivers it to
  nobody, so `test/system/live_updates_test.rb` could never see a page change. `async` works within one
  process, which is exactly the shape of a system test, and it costs `assert_broadcasts` —
  so `test/services/live_updates_test.rb` subscribes to each stream directly instead, which tests the
  thing this application decided (which audience an event reaches) rather than Turbo's tag builder.
  The `async` adapter posts onto Action Cable's event loop, so delivery is not synchronous; every case
  therefore ends by publishing a sentinel to each stream it is asserting about and waiting for it, which
  is what makes an `assert_empty` about a stream that should have been quiet a statement about the
  application rather than about timing.

  **Verification.** `bin/rails test` — 1973 runs, 12701 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). New cases in `test/services/live_updates_test.rb` (11: each event's audience and
  the two it must not reach, the three audiences cannot name each other, a refresh carries no rendered
  content, the request id, the announcement waits for the outermost commit, a rolled-back apply and a
  refused reply announce nothing, reading a notification announces nothing again, and an approval
  announces once for the run and the decision together), `test/javascript/live_update_controller_test.js`
  (13: the unsent-work rule, each excluded input type, the notice's controls, a stream that is not ours,
  the request-id echo, and disconnect), and `test/system/live_updates_test.rb` (6: another reader's apply
  refreshes a list, a reply appears on the thread, a reply is held while the reader is writing one and
  the notice's Reload takes it, a notification reaches the bell, a guest is offered neither subscription
  nor notice, and a page subscribes to exactly its two streams). Also run: `bun run check:js` (lint plus
  219 Bun tests), `bin/rubocop` (452 files, no offenses), the full browser suite
  (`bin/rails test:system`, 168 runs, 2264 assertions, 0 failures), and `bin/brakeman --no-pager`
  (0 warnings). Not run: `bin/bundler-audit`, `bin/importmap audit`.

  **What this did not do.** There is no partial DOM update: a refresh re-reads the whole page, so a live
  update on a list costs a full render, and the alternative — broadcasting the rows — is the option this
  design rejected above for locale and authorization reasons. A single record's details page does not
  subscribe to anything beyond its universe and the reader, so it refreshes on any of them. The Scenes
  filter is not treated as unsent work, since it lives in the URL. And a browser that is not connected
  learns about nothing until it navigates, which is the same answer a guest gets.

- **[fixed]** **`User#universes` and `Universe#members` answer with the owner in them.** Both were
  membership-only associations, and the owner of a universe is deliberately not a membership row, so
  both omitted the universe's founder from an answer that looked complete. The open known-quirks entry
  has left [`known_quirks.md`](known_quirks.md); the reasoning, and why the methods rather than a new
  schema, are in the resolved entry at the end of this file.

- **[added]** **Collaboration phase 6, slice 6.1: a reply in a discussion notifies the people already in
  the thread.** A fourth `Notification` kind, `discussion_reply`, written by
  `Notification.discussion_replied!` from `DiscussionMessage#post!`; the bell, the list, the unread
  count, and the two read controls are unchanged. Slice 6.1's open question — a reply names a record
  and a thread, so its notice has to link inside the universe it is in, which the review notices never
  had to — is answered below.

  **The recipients are the thread's other authors, which is the first rule in this feature that is not
  an access level.** A submission goes to the universe's administrators because `admin` access is the
  whole of who may read a reviewer's queue; a decision goes to its author because it is addressed to
  them. Neither shape fits a conversation, where the question "who is waiting on an answer here" has one
  answer — whoever else has spoken. So the recipients are read from the thread's stored messages, not
  from `Universe#administrators` and not from any access list: a member who has never posted is not in
  the conversation and is not told about it, and the author of the reply is not told about their own
  message. A thread has a **history** rather than a participants list, so somebody who posted three
  times is one recipient and gets one row, as `notify` already worked for every other kind.

  **A participant who can no longer read the universe is dropped.** This is the one case where the
  recipient rule consults access, and it is not optional: `readable_by?` is asked per participant
  before the row is written, because a membership can be removed after somebody posts, and telling a
  reader that a reply arrived in a universe they can no longer open discloses that they said something,
  to somebody who may not know they ever did. The alternative — notifying every past poster and letting
  the link 404 — was rejected: the stored sentence still renders, which is why the payload is a sentence,
  but it renders the news too, and the news is the disclosure. The check is per participant rather than
  one query because a thread holds a handful of authors and the question is per person.

  **The notice links at the thread, which makes it the one universe-scoped target in the feature.**
  `DiscussionsController#show` resolves the thread through `Current.universe`, so
  `universe_discussion_path` carries the universe's slug — the same slug the payload stores, which is
  what lets a reader standing in a different universe follow it. It is also the only one of the three
  targets whose reader may open it: `show` is guest-readable, so a plain member, a read-only member,
  and the universe's owner all land on the thread, where the reviewer's page would have answered 404.

  **The record's name travels and its class does not.** The sentence says which conversation this is,
  because "somebody replied" in a bell opened from another universe is a sentence with nothing in it;
  the class would add nothing printable. The name is read through `RecordTarget` rather than through the
  thread's `record` association, for `Discussion`'s reason — a stored `record_type` must never be
  constantized — and a soft-deleted record therefore leaves the stored name readable where a join would
  resolve nothing. `notifications.a_record` is the fallback for a row that never had one, beside the
  existing `someone` and `a_universe` stand-ins.

  **`DiscussionMessage#post!` writes the message and the notice as one transaction, and answers
  `true`/`false` rather than raising.** Every other notice in the feature is written inside the
  transaction that made the event; this one needed a method of its own because a message is a plain
  `save`. It is the only one of these that does not raise, because an empty composer is an ordinary form
  error the thread re-renders beside the field rather than a crash — and the transaction still rolls
  back, so a refused reply writes neither the message nor the notice.

  **Verification.** `bin/rails test` — 1962 runs, 12655 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). New cases in `test/models/notification_test.rb` (6: the recipient rule, one row
  per reader, a read-only member who posted, a removed member, the payload, and the row outliving its
  thread), `test/models/discussion_message_test.rb` (3: posting tells the thread, posting into an
  unjoined thread tells nobody, a refused post writes neither), `test/controllers/messages_controller_test.rb`
  (3: who a reply reaches through the request, an unjoined thread, a refused reply), and
  `test/controllers/notifications_controller_test.rb` (2: the thread link on the page and in the bell
  dropdown, and a sentence that survives a soft-deleted record). Also run: `bin/rubocop` (449 files, no
  offenses), `test/docs_test.rb`, and `bin/brakeman --no-pager` (0 warnings). Not run, and not
  applicable: `bun run check:js` (no JavaScript changed), `bin/rails test:system`,
  `bin/bundler-audit`, `bin/importmap audit`. Slice 6.2's real-time delivery is untouched by this: the
  bell is still read fresh on the page that renders it.

- **[fixed]** **A page that draws a draft resolves its records and tag names once per class instead of once
  per change.** `DraftChanges::Reader` reads a whole collection of remembered changes in one query per
  record class and one per tag class, and the draft's page, a reviewer's page, the conflict page and the
  sidebar's pending panel all read through it. Finding 66 has left
  [`known_quirks.md`](known_quirks.md); the numbers, the two defects found on the way, and the reading
  contract now in [`conventions.md`](conventions.md#reading-a-drafts-changes) are below.

  **What it cost, measured on the tree before the change.** A draft's page issued 25 queries for two
  remembered changes and 67 for fifteen; a reviewer's page 27 for two and 55 for ten. Three of those
  were per row: `DraftChange#resolved_record` asked `RecordTarget` one record at a time,
  `DraftsHelper#association_names` asked the tag table one id at a time, and each change's outcome was
  read on its own. After: 26 for two and 26 for fifteen, and the sidebar panel is flat at 23 however long
  the draft is. The panel was the expensive half — a bounded five rows is still five queries on **every
  page of the universe**, and the whole layout carries it.

  **Two defects the finding did not name, found by measuring it.** `DraftsController#show` and
  `ReviewRequestsController#show` both ended with a bare `draft_changes.includes(:outcome)` whose return
  value was discarded, so the preload attached to instances nobody rendered and each row resolved its
  own outcome — the third per-row read, behind a comment claiming it had been removed. And
  `drafts/_change` resolved a remembered **create**'s record unconditionally, which is `RecordTarget.find`
  with a nil id: `WHERE id IS NULL`, once per remembered create, on every page that draws a draft. The
  sidebar panel already guarded for this by hand; the page did not.

  **Grouped by class, and the refusal is unchanged.** One query answers "every Character these changes
  name" or "every CharacterTag these payloads carry", so the count is the number of *classes a draft
  touches* rather than the number of ids it remembers. The registry gate still decides which
  `record_type` may be loaded (`RecordTarget.model_for`, never `constantize`), a soft-deleted record and
  a soft-deleted tag stay invisible because the class's default scope applies to `where` exactly as it did
  to `find_by`, and an id that no longer resolves is dropped rather than printed. A batched read that
  returned a different set would be worse than the N+1 it replaced, which is why
  `test/services/draft_changes/reader_test.rb` pins every refusal the per-row read had.

  **A create is answered without a query rather than with a wasted one.** The reader refuses to ask for
  a record a create does not name, so the panel's hand-written `change.creating?` guard became redundant
  and the page's missing one was simply removed. `DraftChange#resolved_record` is unchanged and still
  answers the same two things for a caller holding one change: a reader of one is the per-row read, and
  it is what a partial rendered without a collection falls back to deliberately.

  **The reader holds records, not words.** `record_label` is the one label ladder in this application —
  a Relation is two endpoints and an arrow, an Ownership a localized sentence — and ADR 0023 refused
  exactly the second copy that resolving names inside a service would be. So the reader answers which
  rows the ids name and the view layer turns them into words.

  **Ids are mapped back onto the author's order.** A payload says "Protagonist, Antagonist" and the page
  prints it that way; that is a fact about what was asked for rather than about the order the rows came
  back in, and it is the only reason the resolution takes both the submitted ids and the records.

  **The collection is passed, not inferred, and it has to be one object.** A `DraftChange` does not know
  its siblings, so every surface renders `drafts/_change` with `collection:` *and* passes the same array
  as a `changes` local. The first version of this passed the association proxy, and because the reader is
  memoized by the collection's identity a proxy is a new object per call — the per-row read was back, and
  measured 34 queries for two changes against 26 for the array. Both controllers now resolve the
  collection in a `before_action` rather than in their action, because each has more than one action that
  renders the same template: a refusal that re-renders the page needs the rows too, and a template whose
  variable only `show` set raises on the way that is not `show`.

  **The conflict page's "theirs" half is one query per row, and that is the floor.** It reads the live
  record's own tag list, which is in no remembered payload and so has nothing preloaded for it; only the
  "yours" half reads a payload, and that half is batched. Two things were true of it that were not: it
  read `character_tag_ids`, which **loads the association and then threw the records away**, and fetched
  the ids again one at a time to print them — so it cost twice what it had to. It now reads the loaded
  collection, which is one association read per row and nothing more. It cannot be zero: the HABTM
  associations carry an instance-dependent scope and cannot be eager loaded at all, the same reason
  `TaggedRecordCounts` groups the join table by hand. `test/controllers/draft_changes_query_count_test.rb`
  asserts the shape exactly — one batched read for all the remembered values, plus one live read per
  conflict — because a page that quietly reverted to per-id reads would still render identical HTML.

  **The tests assert a difference, not a number.** `test/controllers/draft_changes_query_count_test.rb`
  renders each surface with a short draft and a long one and requires the two query counts to be equal; a
  fixed total would be a number to rewrite every time the layout gains a query, and a per-row read would
  still pass it. The two absolute assertions are `draft_change_outcomes`, where "exactly one" is a fact
  about the preload, and the reviewer's conflict page, where the total is a stated formula rather than a
  comparison. Each case was verified to fail when its own fix is reverted: the panel reverts by one query
  per row, the draft's page by three.

  **Verification.** `bin/rails test` — 1941 runs, 12573 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). New: `test/services/draft_changes/reader_test.rb` (13) and
  `test/controllers/draft_changes_query_count_test.rb` (4); no existing test needed changing, because the
  refusals the reader keeps are the ones the pages already asserted. Also run: `bin/rubocop` (449 files,
  no offenses), `test/docs_test.rb`, and `bin/brakeman --no-pager` (0 warnings). Not run, and not
  applicable: `bun run check:js` (no JavaScript changed), `bin/rails test:system`, `bin/bundler-audit`,
  `bin/importmap audit`.

- **[docs]** **Finding 68 is settled as a decision, and the decision changed no code.** A pending row the
  apply may refuse is badged exactly as it is and is never withheld; what any pending badge carries beyond
  its state stays with the backlog item that owns it. See the resolved entry at the end of this file for why
  the two engineering answers stay refused and what the badge already says.

- **[added]** **Collaboration phase 5, slice 5.5: the full review flow end to end, with in-app
  notifications.** A `notifications` table, a bell in the navbar, and `/notifications` behind it;
  `Notification.review_submitted!` writes from `Draft#submit!` and `Notification.review_decided!` from
  `ReviewRequest#reject!` and the approval's own transaction, all three inside the transaction that made
  the event. Slice 5.2's open question — "who else reads a reviewer's note" — is answered here.

  **What a notification is: a stored sentence, not a pointer.** The `payload` holds the universe's slug
  and name, the draft and submission ids, the other person's name, and a reviewer's note where there is
  one, and there is **no foreign key to any of them**. The submission is destroyed with its draft and with
  its universe, so a row that resolved any of that to print itself would raise on a page that has to keep
  working. The cost is names stored twice and validated by nothing, which is a trade rather than an
  omission: `test/models/notification_test.rb` asserts that a notification outlives its universe, which is
  the assertion that fails first if somebody adds a foreign key to make the schema tidier.

  **The column is `kind`, not the `type` the collaboration plan named.** `type` is Active Record's
  single-table-inheritance discriminator, so `Notification.create(type: "review_submitted")` would
  constantize the kind as a class name and raise `SubclassNotFound` on a value this application invented.
  Setting `inheritance_column` to something else would work and would be a second thing to remember about
  this table, so the column is named for what it says — the same answer ADR 0019 gave for
  `draft_changes.payload`, where `changes` is refused as `ActiveModel::Dirty`'s.

  **Who is told, and who is deliberately not.** `admin` access is the whole of who may read a reviewer's
  queue, so a submission goes to `Universe#administrators` — the owner plus the `admin` members, with the
  owner named explicitly because `UniverseMembership` refuses to record one — and to nobody else. **The
  author is not told about their own submission**: they pressed the control that caused it and the page
  they land on already says it. An author who is also their universe's only administrator therefore gets
  nothing here, which is correct rather than unfortunate — there is nobody else who could review the
  draft, and the "an owner may approve their own submission" rule already covers that case. A **decision**
  goes to the author alone.

  **Every notice is written inside the transaction that made the event.** `Draft#submit!` and
  `ReviewRequest#reject!` already were one transaction each, so their notice joins them there; the
  approval's notice is written in `ReviewRequestsController#approve` rather than on the model, because
  approval deliberately is not on the model — an approval is an apply, so its decision cannot commit
  without the run. A submission nobody was told about is a queue entry that can sit for days, and a
  decision whose notice failed to write leaves an author waiting for a verdict that was already given. An
  approval stopped by a conflict announces **nothing**, because the decision was never taken and a notice
  about an approval that did not happen is worse than silence.

  **Marking read is on the page, not in the dropdown, and both writes are POSTs.** A reader who has read
  three of five entries has not read the other two, so a dropdown that marked a row read as it was
  rendered would answer that on the reader's behalf; and a GET that marked a row read would let a link, a
  prefetch, or a crawler silence a bell on the reader's behalf. `test/controllers/csrf_mutation_test.rb`
  covers both refusals.

  **The dropdown is a glance and the page is the list.** The bell is capped at `Notification::PANEL_LIMIT`
  because it renders on every page of the application, and it stays visible when everything is read — a
  reader who has read everything still has a list, and hiding the bell would hide the way into it. The
  badge counts unread rows and is **uncached**, for `pending_review_request_count`'s reason with one
  difference: that figure moves because *this* request just decided a submission, while this one moves
  because somebody else did something in another browser, which nothing here can expire on — a
  `MenuCountCache` entry would promise a stale bell for up to its TTL.

  **A notification is not an authorization.** A submission notice links to the reviewer's page, because the
  approval and rejection controls are there; a decision notice links to the author's own draft page, which
  carries the submission's status and the reviewer's notes, because the reviewer's page would answer
  **404** to somebody with no admin access. The routes are deliberately **not** universe-scoped, so the
  navbar can show a notice about a universe the reader is not currently standing in — which is the normal
  case, since the person who submitted and the person who reviews are usually on different pages.

  **What this did not do.** There is no discussion-reply notice: a reply to a thread is Phase 6's, and a
  notification kind with no sentence behind it would be a badge nothing can read. There is no real-time
  delivery either — the bell is read fresh on the page that renders it, and Solid Cable broadcasting is
  slice 6.2.

- **[changed]** **A draft that is with a reviewer refuses new changes.** Finding 70 left
  `known_quirks.md` with this change; see the resolved entry at the end of this file for the reasoning
  and the two response shapes.

- **[added]** **Collaboration phase 5, slice 5.3: an author can hand a draft over for review, read where
  their submission stands, and withdraw it by discarding the draft.** `DraftsController#submit` is the
  third control on the drafts pages and the first control anywhere that can make a submission; the
  `github` mode is enforced on `apply` and `submit` rather than only on the buttons; `review_requests`
  gained `submission_message` and a fourth status, `withdrawn`; `drafts/_submission_status` is the
  author's own view of the newest submission. Slice 5.2's note that "the author still cannot *see* a
  reviewer's note from their own side" is closed by this entry.

  **The mode gate is on the actions, and that is the half that matters.** Hiding the other mode's button
  is where the rule is *read*; refusing the action is where it is *decided*. A POST that skipped the page
  — a stale tab, a scripted request, a bookmarked form — is answered with the same sentence the page would
  have shown rather than doing the other mode's work, and in a `github` universe the author's own apply is
  exactly the write the mode exists to prevent. The reviewer's pages stay ungated, as slice 5.2 decided:
  a submission can only exist where one was made, so the mode belongs on the one control that makes one.

  **The handover is a form with a field, not a `button_to`.** An optional message cannot travel on a
  control, which slice 5.2 had already learned the expensive way with the approval's note. The field is a
  parameter of the *submission* rather than a column an author edits: `Draft#submit!(message:)` writes it
  onto the `ReviewRequest` it creates, so a rejected draft handed over again carries its own message
  instead of overwriting the last one. A blank is stored as `nil` for `review_notes`' reason — an empty
  string would read back on the reviewer's page as something the author wrote.

  **The author's page reads the newest submission, not the pending one.** `Draft#pending_review_request`
  is the reviewer's queue, but a rejected submission hands the draft back, so the draft says `draft` again
  and the row carrying the reviewer's reason is the only thing that still holds it. Reading the draft's
  status instead would have reported "still a draft" to the person whose work was just refused. The
  status is printed from `ReviewRequest`'s own vocabulary rather than from `Draft::STATUSES`, because it
  is the request's status and four statuses now answer it.

  **Discarding a submitted draft withdraws the submission, and the slice would have shipped a live-write
  hazard without it.** `DraftsController#discard` checks `Draft#open?`, and `submitted` is open, so a
  `github` author could throw away a draft a reviewer was about to approve — and `DraftApplier#apply` has
  no `open?` guard, so the approval would still have written every remembered change. Its class comment
  claims `open?` is "the precondition for calling `#apply` at all" and nothing enforces it, which is a
  latent gap this slice turned reachable. The owner's decision was to **withdraw rather than refuse**:
  `ReviewRequest#withdraw!` moves the request and the draft's status in one transaction, `reject!`'s rule a
  third time, and the request gains a fourth status. The alternative — refusing to discard — would have
  left an author who submitted by mistake with no way out but to wait for a reviewer.

  **A withdrawal is the author's answer, so it is not `decided?`.** It carries no `reviewed_by` and no
  notes, because nobody reviewed it, and a reviewer recorded against it would be a fiction. That forced
  the reviewer validation to ask about `decided?` rather than `!pending?`, so the rule does not go stale
  when a status joins the list, and the queue's "by %{reviewer}" sentence is not the one that prints it.
  `waiting?` was added as the positive name for `pending?` because "was this answered" and "is anybody
  waiting" are two questions that come apart exactly where a fourth status exists.

  **The owner's answer on editing a submitted draft was to keep appending, and that is now finding 70.**
  `Draft::OPEN_STATUSES` includes `submitted`, so `DraftMutation#current_draft` still finds the submitted
  draft and a `github` author who keeps editing has those changes appended after the message was written.
  The alternative was to refuse the mutation in words while a submission is in flight, which is
  `DraftIntegrity`'s shape and would have been consistent with it — but it is a product decision about
  what an author's editing means while their work is under somebody else's decision, and it interacts
  with the one-open-draft rule. The owner chose the behaviour that changes nothing, so it is recorded as
  a verified open finding rather than silently shipped.

  **The system test drives two clicks through the page, and this is worth stating rather than hiding.**
  Slice 5.2's system test built its submissions through the model, which is right for a reviewer's
  journey and wrong for this one: the handover is the slice, and no request test can show a field. While
  writing it, a native Chrome click in this suite was measured to be **silently dropped** — a
  capture-phase listener on `document` records no event at all, while `elementFromPoint` still returns the
  control and `visible?` is true, and a click that never focuses a field leaves `activeElement` on
  `BODY`, so `fill_in` types into the page. The cause is the **machine**, not the application: the drops
  appeared only while the load average was around 24 on 8 cores, and every affected case — including
  several this slice does not touch — passed on an idle machine. That is the failure
  `ApplicationSystemTestCase#visit` already guards against for a page's readiness, and the same class of
  thing as finding 58, which is why `sign_out_via_account` is already scripted. The controls this case
  submits through are therefore dispatched from the page and the typed value is set with the events a
  keystroke would produce, which costs nothing and keeps the case deterministic on a loaded runner. What
  it still proves is that the field is named into the submission, which is the part this application
  owns.

- **[changed]** **A reviewer can leave a note with an approval, and three questions the slice raised were answered.**
  The approval control became a form with an optional "note for the author", stored as `nil` when the box is
  empty and carried through the conflict question that makes an approval a two-step; a rejection's note stays
  required. The owner's answers: an author who is also the owner **may** approve their own submission; the
  `github`-mode gate waits for slice 5.3, which is the first thing that can submit anything; the damaged-draft
  per-change control is a later phase, now backlog item 29.

  **An approval needed a form, which is why this is not only a locale change.** The owner answered "the
  approver should be able to leave a note to the author", and an optional note cannot travel on a
  `button_to`: the decision is one POST with a field, or it is a POST with nothing to type into. So the
  approve control moved out of the page header into a decision section beside the rejection, and both forms
  write the same `review_notes` column — which is why the two fields are told apart by their own ids rather
  than sharing one model binding. That reads as an approval *and* a rejection at a glance, which is the honest
  description of the page.

  **An approval is reached twice when a change has moved, so the note is held apart from the record.** The
  conflict page posts its answers back to `approve`, and a note that came back empty would make the reviewer
  write the same sentence a second time — the "a re-render must not discard what was typed" rule, which this
  page inherited from `discussions/_composer` and would otherwise have broken on its first use. The note lives
  in `review_notes_field` until the run has happened, and is stored in the applier's transaction beside the
  approval: a draft that cannot be applied yet has not been approved, so nothing about the decision is saved
  until it has.

  **An empty box is stored as `nil`, not as `""`.** `review_notes` is nullable because an approval usually has
  nothing to explain, and a blank field that saved an empty string would read back later as a sentence a
  reviewer wrote. `review_notes` therefore normalizes a blank to `nil` for both actions, which is also what
  makes the rejection's required-notes validation answer the same question the model asks.

  **The three answers, and why two of them are "not a rule".** Self-approval is allowed because it grants the
  owner nothing they could not do by applying the draft directly, and a rule against it would only stop them
  being told a draft was ready. The mode gate waits for 5.3 because a submission can only exist where one was
  made: the mode belongs on the first control that can make one, and putting it on the reader's pages earlier
  would be a rule nothing could exercise — the same argument 5.1's delivery history made for the model's
  missing guard. The per-change control is deferred, so the refusal stands on its own: it names the change and
  leaves the draft open, and Discard remains the exit.

  **What this did not do.** The author still cannot *see* a reviewer's note from their own side: their page has
  no view of the submission's decision yet, which is slice 5.3's "the draft owner can see the status of their
  submission". The note is stored and shown on the reviewer's pages and in the queue; who else reads it is the
  next slice's question.

  **Verification:** `bin/rails test` (1851 runs, 12145 assertions, 0 failures, 0 errors, 10 skips),
  `bin/rails test:system` (156 runs, 2106 assertions, 0 failures, 0 errors, 0 skips) and
  `bin/rubocop` (438 files, no offenses).

### 2026-10-04

- **[added]** **Collaboration phase 5, slice 5.2: a reviewer can approve or reject a submitted draft, and an
  apply the application cannot interpret is refused in words instead of answering 404.** `ReviewRequestsController`
  serves a queue and a submission with two POSTs; `approve` runs the author's own apply through the applier and
  the request's decision lands in the applier's transaction; `reject` moves the request and the draft's status
  together; `DraftIntegrity` is asked before either run and names the change it cannot read. The known finding
  about a bare 404 on a corrupt change left `known_quirks.md` with this change.

  **The reviewer is the same apply, so it is the same code and not a second implementation.** This was the
  decision the slice turned on. `approve` calls the same `DraftConflictDetector`, renders the same conflict
  rows through the same `drafts/_conflict` partial, posts its answers back to itself, calls the same
  `DraftApplier`, and reports the run with the same sentences as `DraftsController#apply`. The three things
  both actions have to agree about — what is in conflict, what the request answered, and what the run did —
  moved into a shared `AppliesDrafts` concern rather than being written twice. Two copies would be two answers
  to "what does approving do", and they would drift on the first change to `DraftApplier` one of them was not
  updated for. Only the rendering differs: the reviewer's conflicts page has its own header and posts to
  `approve`, because a resolution page that asked a reviewer different questions would be two answers to one
  conflict.

  **Answers are security-relevant reading, which is why they are shared.** An answer is an instruction to
  write over somebody else's record and it arrives in request parameters, so both halves of the check have to
  hold for both callers: the controller drops any value that is not one of `DraftApplier::ANSWERS`, the
  applier drops any answer that is not for a change it is actually applying, and the answers are kept only
  for conflicts found on *this* request. A hidden field carrying yesterday's choice for a change that no
  longer conflicts is an answer to a question nobody asked. That reasoning was written once for the author's
  apply; duplicating it for the reviewer is how the second copy ends up missing a half.

  **Owner and admins only, on every action including the two reads.** `UniverseAuthorization` gained one
  line, next to the one memberships use. The drafts pages answer "may this person see and act on their own
  pending work" at `read`/`write`; the review pages answer a different question — "may this person see what
  other people have asked to change here, and decide it" — and `admin` is its answer. Read access would not
  do: the queue names every author who has submitted something. The list is itself an answer, which is the
  same reason `ReviewRequest` is deliberately not in `Ability::CONTENT_CLASS_NAMES`, for `Draft`'s reason.

  **A rejection is the only reversible decision, and its two writes are one transaction.** `ReviewRequest#reject!`
  moves the request to `rejected` and the draft back to `draft` together — `submit!`'s reason read backwards,
  since a rejected request over a draft still saying `submitted` is a queue entry the author cannot act on and a
  draft back in the author's hands still sitting in the queue is the same failure the other way round. The draft
  returns to `draft` rather than to a closed status because a rejection is somebody else's decision about the
  author's work: the changes are still theirs to edit and submit again. A refusal restores the stored state on
  the instance, so a rejection without its required notes is re-rendered as what it is — a waiting submission
  whose form still has the controls — instead of a page that had decided the review.

  **Approval is deliberately not on the model.** It is an apply, and `DraftApplier` owns its transaction, so
  the request's approval lands inside that transaction rather than beside it. The asymmetry with `reject!` is
  the honest shape of the two actions: one is a decision about a queue entry and the other is a bulk write.

  **A decision cannot be taken twice**, by redirecting to the request's own page with the reason — the shape
  `DraftsController` already used for an applied draft, because the hazard is the same one: re-running an
  approval writes a remembered `create` a second time.

  **The finding that came with it: a corrupt change no longer answers 404.** The owner chose to fix the
  known quirk in this change rather than leave it, and the fix is deliberately narrower than "report damage
  better". ADR 0021's decision stands — a change this application cannot describe is *refused*, not guessed
  at, and nothing is written — so `DraftIntegrity` asks its question **before** the run and refuses with a
  `422` that names the change, on the author's apply and on a reviewer's approval alike. The applier still
  raises; what changed is that it no longer escapes as `ActiveRecord::RecordNotFound` → 404 for a draft the
  reader is looking at. Two consequences were decided rather than assumed:

    * **The flagged rows are the ones the applier would raise on, not every unreadable row.** An update or a
      delete whose `record_type` is outside the content registry is *not* flagged, because the detector resolves
      the record first and reports `:missing` without raising. Flagging it would turn a change that is skipped
      into a run that cannot happen at all — a new refusal dressed up as a clearer answer, and a regression for
      a row that works today.
    * **A payload key is checked against an unsaved instance, not against `column_names`.** What a payload may
      name is "something with a writer", and a tag id list (`character_tag_ids`) and the two virtual photo fields
      have writers and no columns. The first implementation used `model.method_defined?` and reported every
      remembered create as damaged, because Rails generates attribute writers lazily and `method_defined?`
      answered `false` until something had defined them — caught by the existing story-scoped create case in
      `drafts_controller_test.rb` rather than by the new service test, which is the argument for keeping that
      case.

  **One partial and one set of words for a notice two surfaces render.** The refusal renders the page the reader
  was already on — a draft's own page, or a reviewer's — with `shared/_draft_damaged` above the changes it could
  not interpret. It is not a conflict page and deliberately does not borrow that shape: there is nothing to
  choose between, so the notice names the changes and stops.

  **What was left, and to whom.** No `github`-mode gate: the pages exist wherever a submission can exist, and the
  model still has no mode guard, so slice 5.3 — the first thing that can submit anything — is where that rule
  arrives. No sidebar entry (5.4), no submit control or submission message (5.3), no notifications (5.5). No
  self-approval rule: an author who is also the owner may approve their own submission, which grants them
  nothing they could not do by applying it directly. No `db/data/` manifest, continuing ADR 0019's settled
  exception — a submission loaded from YAML would be a review of nobody's actual changes.

  **Verification:** `bin/rails test` (1849 runs, 12134 assertions, 0 failures, 0 errors, 10 skips),
  `bin/rails test:system` (156 runs, 2104 assertions, 0 failures, 0 errors, 0 skips) and
  `bin/rubocop` (437 files, no offenses).

- **[added]** **Collaboration phase 5, slice 5.1: a draft can be handed over instead of applied.** The new
  `review_requests` table and `ReviewRequest` model store one author's request that somebody else look at a
  draft, `Draft#submit!` creates that request and moves the draft to `submitted` inside one transaction,
  and slices 5.2–5.5 still own the reviewer's pages, the submit control, the sidebar entry, and the
  end-to-end flow.

  **Nothing in the schema was missing for this.** [ADR
  0022](adr/0022-an-editing-session-claims-the-browser-and-one-draft-stays-open.md) froze `submitted` into the
  partial unique index on `[user_id, universe_id]` and recorded that it was there before the reviewing
  workflow existed, precisely because `OPEN_STATUSES` already had to agree with it; ADR 0024 recorded that a
  `submitted` draft is *open*, so a review request in flight has no `closed_at` moment — "which is exactly
  what the word is for". So this slice wrote the one status nothing had written yet and added the table the
  handoff needs. No ADR was added: the decisions Phase 5 rests on are already owned by ADR 0019, and the
  collaboration architecture ADR is slice 6.3's.

  **Four decisions inside it, and two of them were the owner's.** The questions asked before writing the
  model were whether a rejection must carry notes (it does) and whether the model should refuse a request
  outside `github` mode (it does not, yet). The other two were settled from existing practice. **A rejection
  must say why** is `Draft`'s `closed_at` validation in another shape: a fact that cannot be recovered
  afterwards is stored now or not at all, and an approval needs no notes because it has nothing to explain,
  so the rule sits on the rejection rather than on every decision. **A decision must name its reviewer**
  came from the same place — a reviewed row with no reviewer cannot answer "who let this through" — and the
  pending row is why that association is `optional`.

  **A new row per submission rather than columns on `drafts`.** A rejected draft comes back as a working
  draft and may be submitted again, so "which review is this draft waiting for" is a *history* of
  submissions, not one fact about the draft. That is also why the uniqueness rule is a **partial** unique
  index on `draft_id` over `status = 'pending'` rather than a plain unique one: a rejected submission stays
  behind as history and the author may submit again, while two pending requests for one draft would mean two
  reviewers racing to apply the same changes. The status is frozen in SQL because a migration has to keep
  saying what it said on the day it ran, and `test/models/review_request_test.rb` holds the two lists
  together — the same arrangement as the open-draft index.

  **`universe_id` and `submitted_by_id` are stored even though both are derivable.** They are what a
  reviewer's queue is queried by without a join, and a derivable column that is also stored is exactly the
  case where two columns can disagree, so both are validated against the draft rather than trusted. That is
  `DraftChangeOutcome`'s `draft_id` arrangement and `Discussion`'s `universe_id`, and it is why
  `submitted_by` must be the draft's author: otherwise a request could say one author asked for changes the
  draft says another author is waiting to apply. `ReviewRequest` is deliberately **not** registered in
  `Ability::CONTENT_CLASS_NAMES`, for `Draft`'s reason — somebody's unfinished work under somebody else's
  decision is not something a universe publishes, and registering it would let the content rules answer
  `read` for a guest in a public universe. `test/models/ability_test.rb` carries the reason.

  **`Draft#submit!` is one operation because either half alone is wrong in both directions.** A `submitted`
  draft with no request is a draft nobody is ever going to look at, and a request against a draft that still
  says `draft` is a reviewer's queue entry whose subject the author can still edit under, so the two writes
  share a transaction and a refusal from the request's own validations leaves the draft exactly as it was.
  Only a working draft may be submitted, and that refusal **raises** rather than returning false: the caller
  is a workflow step rather than a form, and a control that quietly did nothing would leave an author waiting
  for a reviewer who was never asked. `Draft#pending_review_request` reads the pending scope rather than the
  newest request, because a draft that was rejected and is being edited again still carries the rejected
  request behind it — that one is history, not a queue entry.

  **What was deliberately left, and to whom it belongs.** No controller, route, or view: 5.2 owns the
  reviewer's queue and the approve/reject actions, 5.3 the submit control. No `github`-mode guard on the
  model, per the owner's answer above — it arrives with the first thing that can submit anything, so a
  validation nothing could exercise would be a rule with no failing case. No `db/data/` manifest, which
  continues [ADR 0019](adr/0019-collaboration-foundations.md)'s settled exception: a manifest resolves
  references, not moments, and a submission loaded from YAML would be a review of nobody's actual changes.

  **Verification:** `bin/rails test` (1812 runs, 11894 assertions, 0 failures, 0 errors, 10 skips) and
  `bin/rubocop` (431 files, no offenses).

- **[added]** **Collaboration phase 4, slice 4.2: an apply's outcome is stored instead of reported once, and a
  closed draft says what became of every change it remembered.** `draft_change_outcomes` holds one row per
  change per run; `drafts` gains `closed_at` and three counts; the drafts list and a draft's own page both
  print the moment and the tally; and each change's row gains the outcome the apply recorded.

  **The gap was that a closed draft read as a list of intentions.** `DraftApplier::Result` knew exactly what
  was written, what was refused, and why, and the controller turned that into one flash that scrolled away.
  The list showed a status badge and `created_at` as "Remembered …" — a moment from *before* anything was
  applied — and an author coming back to "which of my edits went through?" had nothing to read. The page
  could not be closed by inference either, which [ADR
  0021](adr/0021-applying-a-draft-through-the-live-mutation-path.md) had already explained: an apply moves
  every version it writes, so comparing a record's current version with the remembered `base_version`
  cannot distinguish "written by this draft" from "changed by somebody else". That is finding 64, and it is
  why the fix is storage rather than cleverness.

  **A new row per change, not columns on `draft_changes`, and the reasoning is ADR 0019's.** A remembered
  change is append-only because what it said is a statement about one moment; an outcome is a statement
  about a *later* one, so it is its own row. That also makes the unique index on `draft_change_id` the rule
  "one outcome per change" rather than a convention, and the rule holds because a draft closes on its first
  apply. `state` and `answer` are separate columns for the same reason the flash's sentences are: a change
  answered `"mine"` **is** written, while one answered `"theirs"` is not written and its state is still the
  conflict that put it there, so one column would have to answer two questions. `DraftChangeOutcome` derives
  its vocabulary from `DraftApplier::SKIP_REASONS` rather than listing it, and
  `test/services/draft_applier_test.rb` fails when a reason is added to the service and not to the model —
  the same "read the other list" shape ADR 0021 used for the applier's ordering derivation.

  **The tally is stored on the draft, which was the owner's call against deriving it.** The drafts list
  prints a history for every row it renders, so a list that first grouped the outcome table would be the
  one list in the application that resolves per row. `closed_at` is one column rather than `applied_at` plus
  `discarded_at` because `status` already says *which* closure it was; a `submitted` draft is open, so a
  review request in flight has no closure moment, which is exactly what the word is for. `Draft` validates
  that a draft outside the open statuses has one — without that rule the moment would quietly become
  `updated_at`, which is only the same answer by coincidence. `DraftApplier` builds one `Result` and writes
  the rows, the counts, and the flash from it inside the single transaction it already had, and the service
  test asserts the columns against the rows rather than trusting the derivation; another test asserts that a
  failed run leaves no outcome and no `closed_at` at all, because the status change is in that transaction
  too.

  **"Inspectable or only listed" was settled by the repository, not by a preference.** ADR 0021 says a
  skipped change "is still listed on the draft's own page, so the author can see what it said and redo it
  from the record's own page"; ADR 0019 says rejecting a draft records the decision on the draft rather than
  deleting what the change said; `conventions.md` says the two controls render only while `Draft#open?`,
  which is a statement about controls and not about reachability. Hiding the page would have made the first
  of those false, and deleting the changes would have destroyed the only record of what the author asked
  for. So the page stays, the controls stay gone, and each change's row now carries its outcome *beside* the
  values it carries — never instead of them, because a refused change is still what the author asked for
  and is still redoable by hand.

  **One sentence, one helper, two surfaces.** The list row and the draft's page read
  `DraftsHelper#draft_history_sentence`, so they cannot compose the same fact separately; a request test
  asserts the two are the same string. The three counts stay three sentences for the reason the flash's do:
  a change dropped on purpose was not skipped, and folding the kept count into either of the others would
  report the run as failed when the author simply decided. A discarded draft gets "Discarded …. Nothing was
  written." — one sentence rather than a summary of three zeroes — and no outcome rows, because nothing ran.
  The pending-row question was left alone on purpose: what a stored outcome records is what the apply
  decided, so it cannot answer a question **before** the apply, and finding 68 stays open with its pointer
  corrected rather than closed by the arrival of the table.

  **[ADR 0024](adr/0024-an-applies-outcome-is-stored-and-a-closed-draft-stays-inspectable.md)** owns the
  decision and the four alternatives it refused (hide the page, an outcome column on the change, infer it
  from versions, derive the list's tally). ADR 0021's Status line now says which of its costs the storage
  superseded and which of its reasoning still holds, which is the annotation the FUTURE WORK note in
  [`backlog.md`](backlog.md) had already scoped for it.

  **Verification.** `bin/rails test` — 1796 runs, 11799 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). New: `test/models/draft_change_outcome_test.rb` (8), five history cases in
  `drafts_controller_test.rb`, six in `draft_applier_test.rb`, three in `draft_test.rb`, and the history
  assertions added to `test/system/draft_wikipedia_journey_test.rb` (1, run alone). Grew:
  `ability_test.rb`, by way of `DraftChangeOutcome` being recorded as authorized through its draft, and
  `test/models/translations_test.rb` by way of the new `en`/`es` keys. Also run: `bin/rubocop`,
  `test/docs_test.rb`, and `bin/brakeman --no-pager`. Not run: `bun run check:js` (no JavaScript changed),
  `bin/rails test:system` beyond the new case, `bin/bundler-audit`, `bin/importmap audit`.

- **[added]** **Collaboration phase 4, slice 4.1: the whole `wikipedia` journey is proved end to end, the
  drafts pages say what the workflow is, and a pending row with nothing to be called by is named by its
  type.** The slice asked for the flow rather than for behaviour: the interception is already held by
  `test/controllers/draft_mutation_test.rb` across all twenty mutation controllers in both modes, so what
  was missing was proof that one author's remembered create, edit, and delete survive the whole round
  trip, plus copy that takes a first-time author through it.

  **No existing test could fail on a broken seam between the steps.** `draft_mutation_test.rb` proves a
  mutation is remembered; `draft_pending_list_test.rb` renders a draft the test built by hand, with no
  request that remembered anything; `drafts_controller_test.rb` reads and applies a draft the test built
  the same way; and the two browser tests walk one half each. Every part is held and none of them joins
  them, so a journey that remembered three changes and wrote two of them — or badged a record the apply
  never touched — would have passed the whole suite. That is the property slice 4.1 exists to assert, and
  it is asserted twice: `test/controllers/draft_journey_test.rb` over requests (start editing, three kinds
  of change on one workspace, the badges in the list, the apply, the live records, and conflict resolution
  reachable on the way there in `wikipedia` mode), and `test/system/draft_wikipedia_journey_test.rb` as one
  browser pass without stopping between the steps. The request suite's first case deliberately edits one
  record and deletes **another**: a deletion wins an edit on the same record in the lists, so sharing one
  record would leave the edit with nothing to prove.

  **The guidance is a page, not a help centre, and it is rendered on both drafts pages.** The reasoning
  the slice leaves implicit is that a `wikipedia` universe is the one place in this application where
  pressing **Save** does not change what the universe holds, and every other sentence about that is a
  consequence rather than an explanation: the flash that says a change was *remembered*, a row's badge,
  the two controls on a draft. An author who arrives from that flash has three questions — where does a
  change come from, why has nothing on the pages I edited moved, and what makes it live — and a list of
  remembered changes answers none of them. The owner chose the drafts pages for it over the sidebar panel,
  and the pair of pages rather than one because the list is where an author finds out something is waiting
  and the draft is where they decide about it: a guide that vanished on arrival would explain the workflow
  only to a reader who had not started it. `drafts/_workflow_guide` with one set of keys under
  `drafts.guide` renders both, so they cannot disagree; it is drawn from `content-surface` with no styling
  of its own, because a block that looked like a control would ask to be pressed; and it renders only where
  `DraftPreview#available?` holds, because in a `direct` universe the steps would describe a workflow that
  does not happen. Spanish copy came with it — `test/models/translations_test.rb` holds the key sets
  equal — and the badge's `title` now says that nothing about a pending row has been checked yet and that
  the apply is where the universe decides.

  **Finding 68 was narrowed rather than closed, and the half that was closed was the half a list can
  answer.** A remembered create is not validated when it is remembered (ADR 0020), which is right for the
  drafts page and leaves a list unable to say which pending creates the applier will refuse. The
  tempting fix is to run the model's validations on the pending record — but that object is built from the
  payload sliced to `model.column_names`, so the collection writers and the two virtual photo attributes
  are never assigned, and validating the half-built object would be a second answer about a record the
  applier will build differently rather than a preview of the applier's own write. What the list can do
  without claiming anything is stop asserting a name: an Event with no title and no dates fell through
  `display_label` to a phrase about an id it does not have, and a nameless Character rendered its badge
  with no subject at all, so `DraftsHelper#draft_pending_record_label` now falls back to
  `drafts.show.new_record` — the sentence the drafts page and the sidebar panel already give that change.
  "Can this record call itself?" is the model's own question, so `Event` publishes `#identifiable?` and
  `#must_be_identifiable` reads it, with `EventTest` asserting the predicate against the validation rather
  than restating the set. The remaining half — whether such a row should be badged differently or
  withheld — is the product decision backlog item 26 owns, and needs the per-change outcome storage
  finding 64 records, so the finding stays open with its delivered half stated.

  **Verification.** `bin/rails test` — 1773 runs, 11652 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). New: `test/controllers/draft_journey_test.rb` (3) and
  `test/system/draft_wikipedia_journey_test.rb` (1, run alone). Grew: `draft_pending_list_test.rb` with the
  naming rule and its "keeps its own name where it has one" counterpart, `event_test.rb` with the
  predicate, and `test/models/translations_test.rb` by way of the new `en`/`es` keys. Also run:
  `bin/rubocop` and `test/docs_test.rb`. Not run: `bun run check:js` (no JavaScript changed),
  `bin/rails test:system` beyond the new case, `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`.

- **[added]** **Collaboration phase 3, slices 3.2 and 3.3: a conflicting apply asks before it writes, and
  `DraftApplier` obeys the answer.** `DraftsController#apply` renders `drafts/conflicts` when the detector
  finds one, and the applier takes an answer per conflicting change — `"mine"` writes the remembered values
  over what is there now, `"theirs"` leaves the record alone — with `Result#answered` saying which changes
  were decided and how. What follows is the reasoning the code's own comments do not carry, and the
  verification.

  **The question is the apply's own `422`, answered by a second POST to the same action.** Re-rendering at
  `422` is this application's HTML-flow answer to a refused submission (`MessagesController` is the other
  example), and that is what this is: an apply refused until it is told what to do. The alternative was a
  `GET` conflicts action beside it, and two actions would each have to decide what a conflict is — the
  detector would run once to show the page and once more to write it, with only a URL holding the two
  answers together. With one action, the conflicts the author sees and the conflicts the apply acts on are
  the detector's answer *on that request*: a record that moves while the page is open comes back on the
  page rather than being skipped silently, and an answer for a conflict that has since vanished is dropped
  rather than honored, because a record whose version equals the base is what the author wanted written in
  the first place. `turbo-rails` 2.0.23 renders a form submission's `422` body in place of the page, which
  the system test proves in a real browser: press Apply, read the conflicts, answer, and the same journey
  continues.

  **One form holds every conflict, and the order of the fields inside it is what makes a re-press work.**
  Each row's two buttons are themselves `resolutions[<id>]` inputs, and a row decided on an earlier pass
  carries that answer in a hidden field rendered *before* its buttons: Rack keeps the last value of a
  repeated key, so the button the author presses wins and the carried answer is only the fallback. The
  hidden field rendered after the buttons would have been the quiet version of this bug — the page accepts
  the answer, then silently reverts it to the previous one, with nothing failing and the wrong change
  written. The single form is the other half: a second submit would be a second apply of a draft that has
  already closed.

  **An answer is filtered twice and stored nowhere.** The controller keeps only values in
  `DraftApplier::ANSWERS` and only for changes this page's detector still calls conflicts, so a hidden
  field naming a change that no longer conflicts is an answer to a question nobody asked; the applier
  drops any answer for a change it is not applying, because an answer is an instruction to write over
  somebody else's record and neither half may be skipped because the other looked safe. Nothing persists
  either: a remembered change is append-only (ADR 0019), and an answer is a decision about one run rather
  than a statement the author observed, so it belongs to that run — a run that fails leaves a draft that
  simply asks again.

  **"Apply mine" on a deleted record is one write, not a restore followed by an edit.** `restore` runs with
  `validate: false`, so restoring first and then writing the payload could resurrect a record the live path
  then refused, leaving the author's answer half-made. Folding `deleted_at: nil` into the same attributes
  means the model's own validations decide both halves in one `save`, and a refusal leaves the record
  exactly as somebody else left it. The ordered case also carries the record's own `position`, which is now
  a number inside a sequence `PositionedResourceOrder#destroy` renumbered without a gap: handing that number
  back to `PositionedResourceOrder#update` re-inserts the record at that index and renumbers the rest, which
  is the one way to bring it back without a duplicate position mid-sequence. This settles the backlog's
  "restore-then-edit or update-in-place" question by making them the same write.

  **A change the author chose to drop is answered, not skipped, and the flash reads accordingly.**
  `Result#skipped` excludes `Outcome#kept?`, so `complete?` keeps meaning "nothing is unexplained" rather
  than "nothing was dropped", and `answered` / `answered_count` / `kept_count` are what the controller turns
  into a second sentence after the progress one. Where every conflict was answered `"theirs"`, the progress
  sentence would announce that zero changes are now live — an answer to a question the author did not ask,
  burying the one they did — so `only_keeping?` suppresses it and the kept sentence stands alone, unless
  something was also refused, which is news the partial sentence has to carry either way.

  **The row's comparison was invisible until the stylesheet said so.** `.entity-description` clamps a list
  row's description to two lines (`-webkit-line-clamp`), which is right for a row and wrong for two
  attribute lists being compared: the system test's screenshot showed the "theirs" half cut off after two
  lines, so the conflict row un-clamps its own description and stacks the two halves with a gap. Built with
  `bun run build:css`.

  **What stayed open, on purpose.** Nothing stores an outcome per change, so an applied draft still cannot
  say which of its changes were written (finding 64) and a list still cannot know which remembered changes
  will be refused (finding 68); both now name the badge decision by its heading rather than by a phase that
  no longer exists in the backlog. That decision — what a pending badge says beyond its state — is the one
  of the phase's five questions its resolution page never needed, since the page asks per record and never
  reaches a list row. Finding 63 left `known_quirks.md` with this change: the values a conflict would have
  made the author retype are printed on the page and written by `"mine"`. Two stale pointers this exposed —
  ADR 0021 forecasting per-change outcome storage as Phase 3's data model, and ADR 0023 citing finding 63 —
  were raised with the owner and deferred to `backlog.md`'s FUTURE WORK rather than annotated in place.

  **Verification.** `bin/rails test` — 1767 runs, 11574 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips), run again after the documentation edits above. `test/controllers/drafts_controller_test.rb`
  grew to 34 tests and holds the page, both answers, the restore-on-delete, a delete whose record changed
  underneath, carried hidden answers, an invalid answer, and a conflict whose record was deleted while the
  page was open; `test/services/draft_applier_test.rb` grew to 19 and holds each answer's write, the two
  cases where an answer is not an instruction, the call with no answers at all, and the shared vocabulary;
  `test/system/draft_workflow_test.rb` grew to 5 and was run for the journey — press Apply, read the
  conflicts, answer each, see the record live; `test/models/translations_test.rb` holds the new `en`/`es`
  strings and the new root noun. Also run: `bin/rubocop` (422 files, no offenses), `bun run check:js`
  (203 tests), `test/docs_test.rb`. Not run: the rest of `bin/rails test:system`, `bin/brakeman`,
  `bin/bundler-audit`, and `bin/importmap audit` — none of them is touched by a view, a helper, a service,
  and translated strings.

- **[added]** **Collaboration phase 3, slice 3.1: conflict detection is its own service, and `DraftApplier`
  asks it.** `DraftConflictDetector` answers, for every change in a draft, whether it can still be written
  and what the record it names looks like now. The slice's premise was that the rule "already exists as
  `DraftApplier`'s skip decision"; it did not, quite, and closing that gap is most of what this change is.

  **The rule as written could not have been implemented from where the code was.** The backlog's table says
  an update onto a soft-deleted record is a conflict and a delete of an already-deleted record is not — two
  different answers about the same row. `DraftApplier` could not tell them apart: it resolved the record
  through `RecordTarget.find`, whose default scope hides soft-deleted rows, so both cases arrived as the same
  `:missing`. That conflation is deliberate and documented in two places — `DraftChange`'s `named_record_resolves`
  validation and the `DraftChange` row in [`data_model.md`](data_model.md) both state that an unknown id and a
  soft-deleted record are one "does not exist" — and it is the right answer for a *validation*: a change that
  names a record which is gone cannot be applied. It is the wrong answer for a *conflict detector*, because a
  record somebody has deleted and a record that was never there are different situations and the author acts
  on them differently. So the detector resolves through a second `RecordTarget` entry point,
  `find_including_deleted`, rather than through a query of its own: a stored `record_type`/`record_id` pair
  still gets turned into a record in exactly one place, and the registry gate and universe check are not
  re-implemented by a second reader.

  **Deletion is asked before the version, and the order is load-bearing rather than stylistic.** `soft_delete`
  writes `deleted_at` *and* moves `updated_at`, so a record somebody has already deleted satisfies "the
  version changed" as well. A detector that checked the stamp first would report every already-deleted record
  as `:moved`, which makes the backlog's "already gone, no conflict" row unreachable and tells the author
  their delete collided when the record they wanted gone is gone. The cost of the order is that an update
  onto a deleted record is reported as `:deleted` rather than `:moved` — accepted deliberately, because
  "the record is gone" is the more useful of the two and it is the one the resolution page has to act on
  (restore, or let it go).

  **A delete whose record is already deleted is skipped, not claimed.** The author's intent already holds,
  so it is not a conflict and there is nothing to resolve; but nothing was written either, and `DraftApplier`
  reports what it wrote. Counting it as applied would be a claim the service cannot back, and the draft's
  page would inherit it. It is reported as `:gone` among `SKIP_REASONS`, which means a draft whose only
  unwritten change is an already-deleted delete reports itself as partially applied. The flash copy already
  covers it — a change could not be applied because the record has changed since it was remembered — so no
  translated string changed.

  **What stayed open, on purpose.** Nothing stores an outcome per change (finding 64), so an applied draft
  still cannot say which of its changes were written, and a remembered change's values still have to be
  retyped by hand after a conflict (finding 63); both are Phase 3's remaining slices, and the phase's five
  open questions are listed in [`backlog.md`](backlog.md). The detector is deliberately not called from a
  list workspace or from the sidebar's pending panel: resolving a record per change is a query per row
  (finding 66), and detection belongs at apply time, where the rows are one draft.

  **Verification.** `bin/rails test` — 1753 tests, 11451 assertions, 0 failures, 0 errors, 10 skips (the
  pre-existing skips). `test/services/draft_conflict_detector_test.rb` is new and holds every row of the rule
  including the two that are not conflicts; `test/services/draft_applier_test.rb` gained the two states whose
  behaviour changed (`:deleted`, `:gone`) and a test holding the two services' vocabularies against each
  other; `test/models/record_target_test.rb` covers `find_including_deleted` and holds soft-deletability
  against each content model's own columns. `bin/rubocop` clean over 355 files, `bin/brakeman` 0 warnings,
  `test/docs_test.rb` green. Not run: `bin/rails test:system` and `bun run check:js` — this slice adds no
  view, no JavaScript, and no route.

- **[fixed]** **A remembered change whose record has moved is no longer reported once and then closed with
  its draft.** Known finding 63 is resolved: the conflicts page asks before the write, so the author chooses
  instead of retyping, and a conflict they never answered still reports rather than writes. The finding's
  own text moves here with it — the draft still closes either way, which is deliberate and load-bearing
  (ADR 0021), so what changed is the cost, not the closing.

### 2026-10-03

- **[added]** **Collaboration phase 2, slice 2.4: an editing session on the universe page, and one open
  draft is a database rule.** `DraftEditingSession`, `DraftEditingController`, the universe page's
  **Start editing** / **Stop editing** control with its pending count, and a partial unique index over the
  open statuses of `drafts`. The decisions are in
  [ADR 0022](adr/0022-an-editing-session-claims-the-browser-and-one-draft-stays-open.md); what follows is
  the reasoning and the verification.

  **The control was almost a switch, and being a switch would have been the unsafe answer.** The slice
  asked for a toggle, and the obvious reading is that it decides whether a change is remembered: press it
  and edits are held, leave it alone and edits are written. That reading fails on the author who has not
  noticed the switch — which is precisely the author whose edit should have been held, and in a
  `wikipedia` universe a write that lands unreviewed is the outcome the mode exists to prevent. Slice 2.2
  already made remembering unconditional in every mutation controller, so a control that gated it would be
  a second, weaker answer to a question with one right answer. So the control says what it actually is: a
  claim by this browser that its user is working in this universe right now. It earns that by doing two
  things a bare mutation never did — entering it **opens the draft before the first change is made**, so
  the thing changes are remembered into exists before anything needs remembering, and it gives the page a
  count to state. No mutation path reads the flag, and
  `test/controllers/draft_editing_controller_test.rb` asserts that directly: a `wikipedia` edit made
  without ever pressing the control is remembered and not written.

  **The two readings that would have made the button a real gate were both rejected deliberately.**
  Refusing mutations while the control is off is the safest possible reading and the wrong one for this
  phase: it needs a JSON *and* HTML refusal contract across all twenty mutation controllers, every
  workspace refuses until the author finds a control on a different page, and a reader who cannot find it
  is left with a universe they cannot edit at all — the gate has to be discoverable before it is
  load-bearing, and a control that refuses work until pressed is not. Writing straight through while it
  is off is the other way, and it makes the collaboration mode a per-session preference: the same universe
  review-gated for an author who pressed the button and open for one who did not, and the one who did not
  press it is the one who forgot.

  **Stopping is not discarding, and the flash has to say so.** A remembered change is append-only and the
  draft is where it lives, so throwing the draft away on a stop would delete work the reader can still
  see, review, and apply. What a stop changes is the session's answer to "am I editing?", which is why
  `editing_stopped` counts what is still waiting — otherwise a release reads as a loss and the author's
  next thought is that stopping destroyed something. The same reasoning put the editing session in the
  **session** rather than in a record: it answers "is this browser in the middle of a session?", true of
  one visit and false of the next, where a row would answer "has this author ever edited?", which the open
  draft itself answers and which would make a mode that ends at a sign-out look permanent. It is keyed by
  universe id the way `current_story_ids` is, because a visit can span two universes and the second must
  not inherit the first's session, and `Authentication#clear_session_context` (the method
  `clear_remembered_stories` was renamed to, since it now clears two things) drops it at every session
  boundary. A sign-out releases the claim and **keeps** the draft — the sidebar's **Pending changes**
  entry is how it is reached afterwards.

  **Both of the review questions the slice raised came out against the count.** The sidebar's **Pending
  changes** entry stays rendered wherever a draft can exist rather than following the count: it is also
  how a reader reaches the drafts list's history, and a navigation entry that appears and disappears with
  a number needs an explanation every time it is absent. And "create a draft if one doesn't exist" is no
  longer a convention two requests can disagree about.

  **One open draft per author per universe is now a partial unique index.** ADR 0019 deliberately left
  `[user_id, universe_id]` unindexed-unique because applied drafts stay behind as history and a
  constraint across *every* status would make a second editing session impossible — that reasoning is
  untouched, and the index is partial: it covers `OPEN_STATUSES` and nothing else, while the plain
  composite index stays for the list that reads history too. This was known quirk 65, and it had stopped
  being harmless once a draft had a page: two drafts could each be applied, so the second one's changes
  landed over whatever the first one left. A slice that opens drafts from a user action makes the race
  easier to hit, not harder — the same click in two tabs. `Draft.open_for!` resolves what the index
  leaves behind by re-reading the winner's row instead of raising, since both requests' changes belong to
  one author in one universe and must land on one draft that one apply closes; it re-raises if that row
  is gone rather than handing the caller a draft-less session. The migration freezes its statuses as SQL,
  because a migration has to keep saying what it said on the day it ran, and
  `test/models/draft_test.rb` reads the index back out of the database and compares it with
  `Draft::OPEN_STATUSES` — the same "test the other list" shape the applier's ordering derivation uses.
  `Draft.open_for`'s "most recent open draft wins" rule went away with the possibility of two, and
  `test/services/draft_applier_test.rb` had to be reordered: it opened two drafts for one author, which
  is now impossible, and the second draft only becomes available once the first has been applied.

  **Two test-environment details cost time and are worth recording.** Minitest 6 ships no `Object#stub`,
  so the lost-race cases swap `Draft.open_for`/`create!` for the duration of a block with a small
  `ensure`-restored helper rather than adding a mocking dependency for two tests. And the integration
  suite's `session` reader needs a controller to have run, so a test that wants to observe the claim has
  to make a request first; `last_session` reads `response.request.session` instead, which says which
  request's session it is.

  Verification: `bin/rails test test/controllers/draft_editing_controller_test.rb` (18 tests, 82
  assertions), `test/models/draft_editing_session_test.rb` (9 tests, 27),
  `test/models/draft_test.rb` (17 tests, 76), the editing-session case added to
  `test/controllers/csrf_mutation_test.rb`, and `bin/rails test test/system/draft_workflow_test.rb` (4
  tests, 68 assertions) — the browser journey from pressing the control through the pending count to the
  flash after stopping. Over the whole change: `bin/rails test` (1688 runs, 11142 assertions, 10 skips, 0
  failures).

- **[fixed]** **Two concurrent requests could open two drafts for one author.** Known quirk 65 is
  resolved: `drafts` has a partial unique index over the open statuses, and the losing request re-reads
  the winner's row, so applying both is no longer reachable. The finding's own note was that the index
  could not be the whole fix — an applied draft stays behind as history — which is why the index is
  partial and why the flow also looks the open draft up on entry, through `Draft.open_for!`.

- **[added]** **Collaboration phase 2, slice 2.3: a draft has a page, and applying it writes through the
  live mutation path.** `DraftsController` (`index`, `show`, `apply`, `discard`), `DraftApplier`, the two
  views, and the right sidebar's **Pending changes** entry. The decisions are in
  [ADR 0021](adr/0021-applying-a-draft-through-the-live-mutation-path.md); what follows is the reasoning
  and the verification.

  **An applier that keeps its own list of ordered models is a gap waiting to happen.** Fifteen of the
  twenty mutation controllers maintain sibling positions, and each already says so through
  `MaintainsSiblingPositions`, with the collection it orders written against a record the controller
  holds. An applier holding a stored payload has no such record, so the obvious move is a table of
  which models are ordered — and then there are two lists, and a model added to one and not the other is
  written with a plain `save`, lands at the `position` default of 0, and sits inside somebody else's
  sibling group. A sequence that looks ordered until somebody moves a row, with nothing failing. Instead
  the applier **derives** it from the model's own columns — a `position` column means
  `PositionedResourceOrder` maintains that collection, a `parent_id` column means its siblings are scoped
  by one — and the sibling collection is the owner's association, which is exactly what every positioned
  controller's `sibling_collection` already returns. The guard is
  `test/services/draft_applier_test.rb`, and it walks **every controller the route set reaches** and reads
  what each one declares, rather than being handed a list to compare against: a controller whose model has
  no `position` column, and a model that grew one without a controller, both fail. That is the same shape
  as `test/models/ability_test.rb`'s content registry — an inclusion list fails by being forgotten
  silently, so the test reads the other list.

  **The scope column had one home and three copies of the rule, so it now has one answer.** Which column
  places a record in its scope — `universe_id`, `story_id`, or `scene_id` — was derived inline in
  `DraftMutation`. The applier needs the same answer to choose the collection to order, and a draft's own
  page needs it for the opposite reason: to recognise the column as plumbing rather than print a bare
  `story_id` at a reader. It is now `UniverseScopeResolver.owner_association_for(model)`, asked of a
  class rather than of a record because all three callers need it before there is a record to walk from,
  and `DraftChange#scope_attribute` names it again for the page. A new model test holds the answer to the
  walk the resolver performs, so the derivation and the walk cannot disagree about where a record lives.

  **A change that cannot be written is reported, and the draft is closed either way.** The alternative —
  refuse the whole apply, roll back, and report — is atomic and lossless and has no exit. The author's only
  controls would be *apply again*, which produces the same refusal, and *discard*, which throws away the
  other nineteen changes along with the one that cannot be written; there is no per-change control in this
  phase and no conflict page to send them to, so a draft could be stranded open forever. Closing the draft
  is also forced from the other side: a remembered `create` names no record, so applying a partly-written
  draft twice would write the author a **second copy** of it and `PositionedResourceOrder` would place
  that copy happily. So the run always ends `applied`, a skipped change stays readable on the draft's page,
  and the flash says how many were written and how many were not. That is the honest cost to state: **a
  conflict in this phase is reported, not resolved**, and the author's values have to be redone by hand
  until Phase 3 replaces the report with the resolution page.

  **One transaction around the run, with the status change inside it.** A skipped change is not a failure
  and must not roll anything back, but an *unexpected* one — a payload naming an attribute no column
  holds — must not leave a universe that is partly written behind a draft that still looks applyable, which
  is the same duplicate-create hazard by another route. `PositionedResourceOrder` opens its own
  `requires_new: true` transaction, so each change commits to a savepoint inside this one and a refused
  write rolls back only to its own; the scope owner's row lock is then held until the run commits, which
  serializes two applies in one universe. `test/services/draft_applier_test.rb` proves the invariant by
  writing one change and then raising in the next, and asserting that neither the record nor the draft
  moved.

  **A draft's page states what a change says and never that it was written.** That is not a stylistic
  choice: the apply moves every version it writes, so comparing a record's current version with the
  remembered one cannot distinguish "written by this draft" from "changed by somebody else", and inferring
  it would be a second answer about the same record. Storing an outcome per change would contradict
  ADR 0019's append-only decision, and it is the Phase 3 data model built twice. So the row names the
  action, the record, and the remembered values, the outcome is reported once in the flash, and the three
  stored values that cannot be printed are read rather than dumped: a submitted id list (a tag
  assignment, a Dialogue's speakers) as the names its own association resolves, the scope column dropped
  as plumbing, and the two virtual photo writers stated as a new photo or a removed one instead of a
  `data:` URL and a boolean. A remembered create names no record, so its row is titled by the type it
  would create, using `Search::Kinds` so a Character is called a character here and in the search
  dropdown.

  **The page had to be reachable, or the trap was still open.** Slice 2.2 left the known quirk that an
  administrator can put a working universe into `wikipedia` and its editors then appear to save while
  nothing is saved. Listing, applying, and discarding exist now, but a page nothing links to is the same
  trap with a URL attached, so the right sidebar's **Collaboration** group carries a **Pending changes**
  entry — rendered only where a draft can exist (a `direct` universe never opens one) and only for a
  signed-in reader, because a draft belongs to a person. Slice 2.4 still owns the pending-change *count*
  beside it.

  **A remembered value is labelled the way a form labels it, and that has a Spanish consequence.** A
  submitted id list is labelled by the collection it fills — "Character tags", not `character_tag_ids` —
  and the six collection names that page prints are now named in both locale files, because the drafts
  page is the first surface that reads `human_attribute_name` for them. The remaining gap is deliberate: a
  remembered create for a Section or a Scene Element still prints English attribute names, because those
  models have no `activerecord.attributes` block at all — the Scenes workspace labels its own forms with
  explicit `scenes.form.*` keys instead, which is why. `human_attribute_name`'s humanized-English fallback
  is the documented behaviour for an unnamed attribute, and naming those models is the Scenes workspace's
  translation work rather than this slice's.

  Verification: `bin/rails test test/controllers/drafts_controller_test.rb` (27 tests, 123 assertions),
  `test/services/draft_applier_test.rb` (9 tests, 67), the two model files (39 tests, 163), the drafts case
  added to `test/controllers/workspace_locale_test.rb` and the apply case added to
  `test/controllers/csrf_mutation_test.rb`, and `bin/rails test test/system/draft_workflow_test.rb` with
  `PARALLEL_WORKERS=2` (2 tests, 36 assertions) — the browser journey, which is the only place the
  `button_to` confirmations and the Turbo navigation are covered. Over the whole change: `bin/rails test`
  (1655 runs, 10994 assertions, 10 skips, 0 failures), `bin/rails test:system` with `PARALLEL_WORKERS=2`
  (144 tests, 1894 assertions, 0 failures), `bin/rubocop` (410 files, no offenses), `bin/brakeman --no-pager`
  (0 warnings), and `bun run check:js` (200 pass, 0 fail).

  **The development manifests are not coming, and the reason is worth recording.** ADR 0019 said the two
  files would arrive with the slice that gave a draft a page. They cannot be written, for three reasons
  that compound: a manifest resolves *references*, and a change's `base_version` has to be the record's
  `updated_at` captured through `DraftChange.capture_base_version` — a stamp written into YAML is wrong
  the instant the record is touched, so every demo change would report itself a conflict on the first
  apply; a change's `payload` is the *submitted attributes* a controller would have built, which the
  loader would have to invent rather than record; and a `Draft` has no slug — a pending change is not a
  published address — so `draft_changes.yml` could not name the draft its changes belong to at all. Adding
  `HasSlug` to `Draft` to make it referenceable would mean a migration and a column the domain has no use
  for, so the exception is recorded as *not expressible* in the new-model checklist
  ([`development.md`](development.md#adding-a-new-content-model-checklist)) and linked from the
  development-data convention, with the manual verification path written down: set the universe to
  `wikipedia`, edit something, follow **Pending changes**.

- **[fixed]** **A draft-based universe collected changes that no page could show.** The known quirk is
  resolved: `/u/:universe_slug/drafts` lists the reader's own drafts and each change in one, and the
  editor can apply or discard them, so switching a universe to `wikipedia` or `github` is no longer a
  state its editors cannot get out of. See the 2026-10-03 entry above for what that took, and
  [ADR 0021](adr/0021-applying-a-draft-through-the-live-mutation-path.md) for what an apply still does not
  do — a change whose record has moved is reported, not resolved, which is Phase 3's page.

- **[added]** **Collaboration phase 2, slice 2.2: a mutation in a draft-based universe is remembered
  instead of written.** `app/controllers/concerns/draft_mutation.rb`, called from all twenty mutation
  controllers, and the request tests that hold each of them to it. The four decisions the slice text
  left open are in ADR 0020; what follows is the reasoning and the verification.

  **The interception is a call inside the action, and that is a real cost, taken on purpose.** The
  obvious design is one `before_action` on twenty controllers: nothing to forget, one place to read. It
  cannot describe a `create`, because the filter runs before the action builds the record, so it would
  have to rebuild it from the request — twenty copies of "what would this action write?", each of which
  has to agree with the twenty originals or a draft describes a change nobody made. Instead each action
  calls `remember_draft_create`/`_update`/`_delete` as its first statement, at the one point where it
  already holds both the record it would have written and the attributes it was going to write with it,
  and each call returns `false` in a `direct` universe so **the live write below it is unchanged line
  for line**. The price is that a controller can forget the call and write straight through in a
  draft-based universe, and nothing in the framework prevents it. That is paid for with
  `test/controllers/draft_mutation_test.rb`, which walks all twenty controllers in both modes — a table
  of twenty literal rows, one `create`/`update`/`destroy` pair each, asserting the single thing that
  differs — so a forgotten call fails the suite naming the controller. 58 tests, 710 assertions.

  **The payload is the submitted attributes, not the record.** `record.attributes` is the tempting
  source for a `create` and it is wrong twice over. It does not hold a tag id list, because a HABTM
  association is not a column; and it cannot hold a photo at all, because `HasPhoto` keeps `photo_data`
  and `remove_photo` in instance variables and never marks them dirty — so `record.changes` is *empty*
  for a photo-only edit, and the one version of this that would have used dirty tracking would have
  silently discarded the author's picture. The submitted attributes are the only source that holds tag
  assignments, the cropped photo, and the virtual `remove_photo` flag together. What the submitted
  attributes cannot say is **where the record goes**: `story_id` and `scene_id` were answered by the
  association the controller built through and were never submitted, so the payload is the submitted
  attributes merged with the one scope column, chosen the way `UniverseScopeResolver` walks
  (`universe_id`, `story_id`, `scene_id`). Nothing *else* is copied out of the record. Copying every
  unsubmitted column — the rejected alternative — would make a `create` remember a nil `position` where
  `PositionedResourceOrder` was going to compute one and a nil `slug` where `HasSlug` was going to
  generate one, and the applier would then have to know which of those it may believe.

  **The three Scene presence links are the exception that proved the rule.** Their editors use a blank
  counterpart to mean "keep what is stored", and they resolve the Character, Item, or Location through
  the authorized universe before saving, so what they write is not what was submitted. Remembering the
  submission would store `character_id: ""` as a value to write. They assign first and pass no attributes
  at all, so the record's own pending changes are remembered — which for a link is exactly the resolved
  foreign key the live path would have written.

  **A remembered change is not validated when it is remembered.** ADR 0019 settled that applying a change
  re-runs the live mutation path so the model's own validations are authoritative. Validating here too
  would produce two answers to one question about one record, and the author would be shown whichever ran
  first — and the first would be taken by a modal that renders a 422. So a create the live path would
  refuse is remembered and reported as remembered, and the refusal arrives when it is applied. What is
  *not* tolerated is a change `DraftChange` itself refuses (an unregistered type, a cross-universe
  record): that is a defect in a controller, not something an author typed, so it raises rather than
  pretending to have remembered something.

  **Each controller answers in its own flow, which the slice text got wrong.** The plan said "return
  JSON". Fifteen controllers would have been right; Relations, Ownerships, and Scenes are plain HTML
  forms submitted through Turbo, and a JSON body in a browser is a page of raw text. The JSON workspaces
  answer `202 Accepted` with `{ draft: true, draft_id, change: { … } }` — which the shared modal already
  handles, since it treats any `2xx` as "saved, refresh" — and the HTML ones keep the documented
  redirect. The HTML redirect cannot name a record that was never written, so it uses
  `redirect_back_or_to`: the author's own last page, falling back to the universe, with the verb's
  status preserved (`see_other` for PATCH and DELETE).

  **`move` and `group` were added to the slice by decision, because the plan's list left three holes.**
  The slice enumerated `create`/`update`/`destroy`, but a Scene's narrative `move`, its Section `group`,
  and a Scene Element's `move` are writes too. A universe that remembers a rename and quietly reorders a
  scene is worse than one that does neither, because the author has been told their changes are pending.
  All three remember the `position` or `section_id` they asked for. `group` still resolves its Section
  *before* remembering, so a grouping into another story's Section remains a 404 — the known quirk that
  action resolved had to survive the change. One honest limitation is now documented rather than hidden:
  a remembered move is a *position*, not a move, so applied later against a sequence that has moved on it
  is clamped rather than repeated.

  **`Draft.open_for!` is the one place a draft is created outside a test**, and "one open draft per
  author per universe" is now a question the model answers rather than a sentence in a comment: the
  `open` scope, `OPEN_STATUSES`, and `open?` read one list, so the draft a change joins, the draft `open?`
  describes, and the draft the apply workflow will touch cannot disagree. An applied or discarded draft is
  history and is never resumed; a submitted one is waiting for a reviewer, so it *is* the draft an author
  is working in.

  **What a reader sees today is the honest limit of this stage.** Remembering works end to end, and a
  change survives to be listed, applied, and discarded by the next stages — but nothing does those yet, so
  switching a universe to `wikipedia` collects changes nobody can see. That is recorded in the backlog
  under the slices that give a draft a page rather than presented as a finished mode.

  **Verification.** `bin/rails test` — 1,613 runs, 10,726 assertions, 0 failures/errors, 10 skips (the
  same pre-existing skips). `bin/rails test:system` — 142 runs, 1,858 assertions, 0 failures/errors,
  0 skips: nothing in the browser changed shape, and the HTML-flow editors still get a redirect to
  follow. `bin/rubocop` — 404 files, no offenses. `bin/brakeman --no-pager
  --exit-on-warn --exit-on-error` — 0 warnings. `bin/bundler-audit` and `bin/importmap audit` — clean.
  The draft-mode assertions run against both stored modes plus one the application does not know, and
  each controller's remembered payload is compared with the scope it must carry.
  `test/controllers/csrf_mutation_test.rb` gained the case that matters most for this design: a forged
  token in a draft-based universe is refused **and remembers nothing**, which is what proves the token is
  checked before any in-action code runs. `bun run check:js` — Biome clean, 200 Bun tests passing; no
  file under `app/javascript` changed, and the draft-mode interface that would need a client-side case
  does not exist yet.

  **A reachable trap, recorded rather than left implicit.** The mode selector is on the universe form and
  `UniversesController#update` is admin-level, so an administrator can put a working universe into
  `wikipedia` today: every mutation is then remembered and nothing is written, and nothing can yet show
  or apply those changes. That is a finding about today's tree, not a plan, so it is in
  [`known_quirks.md`](known_quirks.md) rather than only in the backlog's next slice.


- **[added]** **Collaboration phase 2, slice 2.1: the `drafts` and `draft_changes` tables.** The
  data model for remembered changes, with no controller, no route, and no page — the interception
  slice reads them and nothing yet writes one outside a test.

  **Two of the slice's four column names could not be built as written, and both refusals are
  worth keeping because the error is not the obvious one.** The plan named the remembered attributes
  `changes`, and Rails 8.1 answers an attribute that Active Record already defines with
  `ActiveRecord::DangerousAttributeError` — `changes` is `ActiveModel::Dirty`'s. `attributes`, the
  obvious fallback, is refused the same way. The column is **`payload`**, which is also what
  backlog item 24.1 calls the opaque stored data on `notifications`, so one word covers both.
  Every other planned column (`action`, `status`, `base_version`, `record_type`, `record_id`)
  survives the check; that was verified by probe rather than assumed, since a name collision with
  the framework is not something reading the schema reveals.

  **The version stamp is a method, not a convention.** ADR 0019 settles that a remembered change is
  stamped with `updated_at` and that a `Time` is never equal to the string it is compared against,
  which makes the naive comparison wrong in a way that fails silently and totally. Slice 2.2 is the
  code that would have written the raw `updated_at`, and a comment asking it not to is exactly the
  kind of instruction that is obeyed until it is inconvenient. So
  `DraftChange.capture_base_version(record)` is the only supported way to fill the column, and the
  model validation *refuses* an `update`/`delete` with no `base_version` — an unknown base counts as
  moved (`VersionStamp`), so a missing stamp is not a silent gap but a guaranteed false conflict on
  every change, which is worse than a validation error an author can see.

  **The change is append-only, and `readonly?` was the wrong way to say so.** The first attempt
  overrode `readonly?` to `persisted?`, which is the obvious spelling of "this row cannot be
  updated" — and it broke three things at once, which is what the failure was for. It refuses
  `destroy`, so a **discarded** draft could not be deleted, which is the opposite of what the
  discard workflow needs. It also refused the `save` that follows a `create!` on the same instance,
  because a persisted record is no longer `new_record?`. `before_update` raising
  `ActiveRecord::ReadOnlyRecord` draws the line exactly where the invariant is: a remembered change
  is a statement about one moment, and the row keeps the `base_version` captured against the
  *original* attributes, so a rewritten payload would be applied against a version describing
  something else with nothing afterwards able to tell. The draft's own row stays editable, because
  every phase that rejects a change moves the **draft's** status.

  **Where the validation work went beyond the slice's two lines.** The plan asked for an action
  inclusion and a `record_type` presence. Both are there, and three more rules exist because a row
  that passes only those is one the later slices have to guess about: `record_type` must be
  registered in `CONTENT_CLASS_NAMES` (ADR 0019's registry gate, so a stored type is never
  `constantize`d and a draft can only remember a change to universe content); a `create` must leave
  `record_id` and `base_version` blank while an `update`/`delete` must supply both, because
  `action` is what decides which of the two shapes is coherent; and a named record must both resolve
  through `RecordTarget` and belong to **the draft's** universe — the draft stores its own
  `universe_id`, so the same two-independent-columns disagreement `Discussion` validates applies,
  and a foreign key cannot prove either half.

  **`Draft` and `DraftChange` are deliberately not in `CONTENT_CLASS_NAMES`**, and
  `test/models/ability_test.rb` carries the reason rather than being satisfied by an exception. A
  draft is one author's pending work; registering it as content would let the content rules answer
  `read` for a guest in a public universe, which is precisely the wrong answer for somebody else's
  unfinished edits. There is also **no** unique index on `[user_id, universe_id]`, though the plan
  defers "one draft at a time per author per universe": an applied draft stays behind as history, so
  a constraint across every status would make a second editing session impossible. "One open draft"
  is a rule of the editing flow, asked of this model, not of the schema.

  **Verification.** `bin/rails test` — 1,551 runs, 9,986 assertions, 0 failures/errors, 10 skips
  (the same pre-existing skips). `bin/rubocop` — 402 files, no offenses. `bin/brakeman
  --exit-on-warn --exit-on-error` — 0 warnings. `bin/rails db:migrate` regenerated
  `db/schema.rb`; the two Rails name collisions were established by a throwaway probe table, and
  the tables it created were dropped and the schema dump regenerated so no probe reached the
  committed schema. Not run: `bin/rails test:system` (no client-side or view change in this slice),
  `bun run check:js` (no JavaScript touched), and the `migrations-from-zero` CI job (these are
  ordinary new create migrations, and CI runs it on every push).

- **[fixed]** **All five of quirk 31's query-cost paths, in two deliveries.** Three were the query
  shapes — row-level authorization, the membership page's per-row user dereference, and the
  relation-only event labels — and two changed a shared contract and an algorithm, delivered the same
  day after the owner split the finding rather than leaving it half-written. Quirk 31 is closed; its
  history is the "Former quirk #31" entry below.

  **Why the memo is on the view and not on the model.** `shared/_row_actions` asks
  `can_write_universe?(universe_for_record(record))` once per row, and CanCan reaches that through
  `Universe#access_level_for`, which read `memberships.find_by(user_id:)` every time. The first
  version of this fix memoized the model — one answer per user on the universe object — and it
  **failed the suite**, which is the part worth keeping: `test/models/ability_test.rb` builds a
  `Scene` from a universe held in a local, grants and then upgrades a membership, and then asks a
  *fresh* `Ability` about the *same* object. A model-level answer cannot survive that, and the
  only ways to make it survive are a global "the membership table changed" signal or instance-graph
  invalidation that depends on Active Record setting the inverse association — both far more
  machinery than the bug deserved, and both invisible to the next reader.

  So the memo moved one layer out, to the view context, which is built and discarded per request:
  `ApplicationHelper` remembers each `can?` answer per universe id, and `universe_access_level`
  remembers its string the same way. A render cannot change a membership, so the window is exactly
  as long as the answer is valid, and `AbilityTest`'s half of the contract is untouched because the
  model still reads the table on every call. Both memos key with `key?` rather than a truthy test,
  because "cannot write" and "no access level" are answers a page repeats as often as the positive
  ones, and a cached `false`/`nil` read as a miss would put the query straight back. The key is the
  universe id, not the object: `_row_actions` asks about the *record's* universe rather than the
  current one, and one universe's answer must never stand in for another's.

  In the verification run a characters page issued 19 membership reads with two rows and 25 with
  five — two per row, from the row menu and the page header — and a flat **5** for both row counts
  once the memo was in place. Five is what the page's own constant questions cost: the two
  `authorize!` calls in `UniverseAuthorization`, and the layout, the page header, and the record's
  own Details check asking through the view.

  **The taxonomy tree needed no equivalent for authorization.** `shared/_taxonomy_tree` already
  computes `editable` once and passes it down the recursion, so the partial's per-row authorization
  was already one lookup; the architecture note that listed it as an N+1 was wrong about that half
  and is corrected. The *descent* into `node.children` was the remaining half of the finding, and
  the "Former quirk #31" entry below is where it was delivered.

  **The two one-line changes were not one-line each.** `MembershipsController#load_memberships`
  used `joins(:user)`, which joins without loading, so the view dereferenced `membership.user` per
  row; `includes(:user).references(:user)` keeps the join the `LOWER(users.name)` ordering needs and
  makes the users arrive with the rows. `EventsController#index` included only `:event_tags`, while
  an event with no title and no dates is named through the event it references — so every such row
  read `before_event`, `after_event`, or `simultaneous_event`, and the label that triggered it is
  printed six times over (the name, the row's delete confirmation, and three reference pickers in
  the modal). `TimelineController#index` already loaded all three, so the events list now matches
  it. A deeper chain (an event named through an event that is itself named through a third) still
  reads one association: the preloading covers each row's own references, not an unbounded
  recursion, and the cycle guard in `display_label` is what keeps that finite.

  **Verification.** Three guards, each confirmed to fail without its fix and pass with it: the
  characters page went from a count that grew with the rows (19 then 25) to a flat 5, the members list
  from 4 user queries to 3 with the second member added, and the events list from 8 event queries to 5
  with the fourth reference-only event added. The page tests assert that the count **does not
  change** when a row is added rather than pinning an absolute number, so an unrelated query added
  to the layout does not fail them; the events test adds its new events through the same association
  on purpose, because a count that grows by one query *per association that has any reference* is
  correct behaviour rather than an N+1. `test/models/universe_test.rb` holds the other half —
  that `access_level_for` reports a membership change to the next question about it — because that is
  the contract the rejected model memo would have broken silently. The counting helper that makes
  those assertions possible moved to `test/test_helpers/query_count_test_helper.rb`; the two tests
  that had each grown their own copy still carry theirs, which is a cleanup nobody asked for.

### 2026-10-02

- **[chore]** **Extracting what the characterization found — backlog item 19, remaining slices.** With
  the contracts pinned and no drift on record, the owner asked for the three remaining extractions
  rather than one. Each was decided by what the tests had shown, not by the report's line count, and
  each was verified to produce **byte-identical** output before and after.

  **The metadata tables, the largest duplication.** `TagsHelper::UNIVERSE_TAG_METADATA` and
  `STORY_TAG_METADATA` were eight hand-written blocks of five I18n keys each — 59 lines to state one
  shape. They are now built from the type lists: `COPY_SUFFIXES` is the shape written once,
  `EXTRA_COPY_SUFFIXES` holds the Scene taxonomy's one extra sentence, and
  `TagsHelper.tag_copy_metadata` interpolates the type name. It is a module function rather than an
  instance method because it runs while the constants it fills are being defined, and a view helper
  would have been callable from a template for no reason.

  What this bought was not fewer lines but the removal of a *silent* failure. `translated_metadata`
  merges only the keys a block happens to contain, so a taxonomy whose block was missing one of the
  five would have rendered perfectly and handed the tree a `nil` where a sentence was expected — no
  exception, no missing translation, just an empty field in an editor. The same held for a sentence
  added to every taxonomy: eight edits with nothing to catch a missed one. Both are now structurally
  impossible, and `test/helpers/tags_helper_test.rb` keeps the remaining boundaries — that every key
  resolves in **both** locales and that each one names its own taxonomy's block rather than another
  taxonomy's copy.

  Verified by loading the pre-change constants under a throwaway module name and comparing: the
  derived tables are equal to the hand-written ones.

  **The nested-record editor and the in-world datetime.** `location_taxonomy_fields` and
  `section_taxonomy_fields` were two hand-written copies of one five-descriptor editor, differing in
  two named values; they are now one `nested_record_taxonomy_fields` taking `tag_field:` and
  `tag_label_key:`. The six `&.strftime(ApplicationHelper::DATETIME_LOCAL_FORMAT)` call sites became
  `datetime_local_value`. That second one is the one worth arguing for, because those six had already
  drifted once: they were formatted minute-precision, so a `datetime-local` control could not hold the
  stored second and an open-and-save rewrote the column to zero. One named expression cannot drift
  from itself.

  Verified by dumping every descriptor and every serialized payload — all eight taxonomies, the two
  nested-record editors, the parent selector, and the five `*_fields_json` records — through
  `git show HEAD:`'s copy of the file and through the new one, and diffing: identical to the byte.
  `ScenesHelper#scene_datetime_field_value` deliberately keeps its own `strftime`, because it also
  holds a rejected raw value so a validation error cannot clear the input, which is a different rule.

  **The Scene participation surfaces, which widened the item.** Four surfaces answered the same two
  questions and each carried its own copy: the blank-role sentence was written four times and the
  `[ name, id ]` pair three. Both moved to `ScenesHelper`. This was outside the two files the report
  named and outside the item's stated scope, and was the owner's separate decision to include.

  It needed its own characterization first, because nothing covered it: `test/helpers/scenes_helper_test.rb`
  held the event and tag pickers and none of the participation ones. The new test also caught a
  distinction worth keeping — `scene_element_speaker_choices` offers *every* universe Character while
  the three tabs offer the Scene's own rows, so they share the pair builder and deliberately not the
  candidate list. Writing that as one assertion is what stopped the shared method from being read as
  "the participants", which would have been a behavior change disguised as a refactor.

  Verified by mutation: giving the Items tab a different fallback sentence, reversing one picker's
  pair, and letting the Appears section claim a role for a derived speaker each fail the suite.

  Left alone on purpose: the badge builders, which genuinely differ per surface, and the per-record
  serializers, which differ by record. Three UI patterns, JSON-only mutation contracts, optional tags,
  authorization, and accessible error states are unchanged.

  Verification: `CI=1 bin/rails test` (1422 runs, 9258 assertions, 0 failures, 0 errors, 10 skips;
  coverage 94.58% line / 81.20% branch), `PARALLEL_WORKERS=2 bin/rails test:system` (139 runs, 1827
  assertions, 0 failures, 0 errors — run with two workers because of known quirk 58), `bin/rubocop`
  (373 files, no offenses). Not run: `bun run check:js` and `bun audit` (no file under
  `app/javascript` changed), `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit` (no
  controller, route, dependency, or view template changed), and `bun run build:css` (no asset
  changed).

- **[chore]** **Characterizing the shared editor's contracts before touching them — backlog item 19,
  first slice.** The item says to characterize the serialized field and JSON contracts before
  changing them, and then to extract only where that removes real drift risk. The two halves were put
  to the owner as a slicing decision rather than assumed, and characterization was chosen on its own,
  with no application change: it is the half that decides which extractions are worth making, and
  doing both at once would have made it impossible to tell which tests were characterizing the old
  behavior and which were describing the new one.

  **What already existed, and what it did not cover.** An earlier delivery had already removed the
  duplication the 2026-09-25 report pointed at: eight hand-written `*_tag_taxonomy_fields` copies
  became shared `ModalFields` builders, and the workspace config became declarative metadata with the
  mechanical keys derived from the type name. What survived that delivery was *unpinned*. The suite
  proved a stored second is not truncated and that a Spanish reader sees Spanish labels for two
  taxonomies, but nothing compared a serializer's key set to its form, nothing held a metadata
  block's five copy keys, and nothing checked that a descriptor names a column its own tag table
  has. Each of those fails silently or late: a field the form renders and the serializer omits opens
  an editor empty, a dropped copy key hands the tree a `nil` where a sentence was expected, and a
  descriptor naming a nonexistent column raises `NoMethodError` inside `shared/_taxonomy_node`'s
  `node.public_send` while a page is rendering.

  **Delivered.** `test/helpers/modal_fields_helper_test.rb` gained the descriptor and serializer
  contracts: all eight taxonomies' field lists in order, every descriptor held to its own table's
  columns, the shared photo descriptor, the two nested-record editors required to be the same
  five-descriptor editor, and the parent selector's blank option and depth indentation.
  `test/helpers/tags_helper_test.rb` is new and covers the derivations — the two type lists against
  the two metadata tables, the five copy keys, every declared key's translation in both locales, each
  `*_tag_taxonomy_fields` helper's existence and signature, and the routes each taxonomy's URLs are
  derived from. `test/controllers/modal_json_contract_test.rb` closes the loop from the browser's
  side: it reads each rendered flat editor's form field names and its first row's serialized values
  back out of the DOM and requires them to agree, and does the same for all ten taxonomy tree pages'
  descriptors and node prefill values.

  **The rules that shaped the tests.** The expected field lists are written out explicitly rather
  than derived from the builders: a derived expectation would restate whatever the helper happens to
  produce and pass on exactly the drift it exists to catch. Values are read out of the DOM rather
  than by calling the helper, so the assertion is about what the browser receives — the idiom
  `universe_bible_locale_test.rb` already used for the same attribute. `Relation` and `Ownership` are
  created inside the test because the development fixtures carry none (that is part of known quirk
  37), so their editors would otherwise have no row to carry a payload.

  **Verified by mutation, not by inspection.** Each contract was checked by breaking the thing it
  describes and confirming the suite notices: dropping the shared `taggable` descriptor, turning the
  Section tag selector into a text field, renaming a serializer key, a form field nothing serializes,
  a serialized key no control renders, a descriptor naming a column that does not exist, a type added
  to a type list with no metadata entry, a metadata block that drops one of its five copy keys, a
  field helper given a second argument, and a duplicated descriptor name — the last of which is the
  one case where the tree's descriptors and its node values could diverge without any helper changing
  at all, since both are built from the same list.

  Not run: `bin/rails test:system` (no view, controller, or client-side behavior changed — these are
  assertions about existing output) and `bun run check:js` (no file under `app/javascript` changed).
  The browser-side halves of these contracts were already covered by `test/javascript` and the
  taxonomy-tree system test.

- **[chore]** **Known quirk 38: setup and supply-chain reproducibility.** Four of the finding's five
  live parts were unambiguous and three of them were an owner decision, so it was asked about rather
  than assumed; the owner chose all three pins. `foreman` is now a bundled development dependency
  instead of an unpinned `gem install` inside `bin/dev`, the Docker base image is pinned to an OCI
  **index** digest, Bun is installed from its GitHub release archive verified against that release's
  published SHA-256 manifest instead of `curl … | bash`, and all 22 `uses:` lines are pinned to commit
  SHAs with their release tag kept as a comment. `test/deployment/pin_consistency_test.rb` asserts
  every Ruby and Bun version in the repository agrees, and asserts the *shape* of each pin, so
  neither the digest nor a SHA can be quietly reverted to a tag.

  **The finding was also wrong about one thing, which is worth recording separately from the fix.**
  It claimed CI and Docker install `libvips` "although the local prerequisites do not list it". They
  have listed it since `154e400` (2026-09-29), four days after the finding was written: the
  prerequisites offer libvips *or* ImageMagick, explain the preference order, and say that libvips is
  what the image and CI install. Nothing needed changing there, and a "fix" would have been a
  duplicate of a correct paragraph. The verification rule — check a report claim against the tree
  before acting on it — earned its keep on the very entry it was written into.

  **Digest-pinning the base image, and why the `ARG` had to go.** `ARG RUBY_VERSION=3.4.10` feeding
  `FROM ruby:$RUBY_VERSION-slim` is a mutable reference wearing the costume of a pin: a publisher can
  re-point the tag, and the build changes without a commit here. Adding a digest beside it would have
  been worse than leaving it alone, because when both a tag and a digest are present the digest wins
  and the tag — and therefore the ARG — stops selecting anything. So the ARG was removed rather than
  kept as documentation, and the version is stated literally next to the digest where it is enforced.
  The digest is the **multi-architecture index** digest, not an amd64 manifest: it covers
  linux/amd64, arm64, arm, 386, ppc64le, riscv64 and s390x, so CI and the Kamal builder (amd64) and a
  developer's `docker build` on Apple silicon all resolve through one pin. Verified against Docker
  Hub's registry API rather than assumed, and the same command is in the documentation for the next
  person who has to move it.

  **Replacing `curl … | bash`.** The build stage now downloads `bun-linux-<arch>.zip` from the pinned
  release, downloads that release's `SHASUMS256.txt`, and verifies the archive against its own entry
  before unpacking it. Three details were wrong on the first attempt and each was caught by running
  the sequence locally rather than by reading it:

  - `sha256sum --check` verifies the **filename in the manifest**, not an arbitrary path, so the
    archive has to be stored under the name the manifest uses and the check has to run in that
    directory. Downloading to `/tmp/bun.zip` fails with `FAILED open or read` even when the bytes are
    correct.
  - the architecture has to be read at build time. A hardcoded `bun-linux-x64.zip` — the obvious
    simplification — breaks a local build on Apple silicon, which the script this replaced handled
    for free.
  - the archive unpacks to `bun-linux-x64/bun`, so the binary path is derived from the archive name
    rather than written twice.

  The whole sequence was run end to end under `dash` (the shell in the image), and the tampered-archive
  path was run too: the check prints `FAILED` and exits 1. What this does **not** do is defend against
  a compromised release — the checksum comes from the same place as the archive — so it is a
  stronger check than a pipe to `bash` and a weaker one than a hardcoded digest. That is the trade
  this change made deliberately; a hardcoded Bun digest would need updating with every Bun release in
  three files.

  **Actions pinned to SHAs, with the tag kept in a comment.** Twenty-two `uses:` lines across eight
  jobs, each resolved from the GitHub API for the exact tag it already used, so the change alters what
  a job runs not at all. The trailing `# v6` comment is load-bearing: a bare SHA says nothing about
  which release it is, which is the only reason a reviewer can tell a routine Dependabot update from
  something else. Dependabot's `github-actions` ecosystem updates the SHA and the comment together.

  **The test is the part that makes the pins survive.** A pin is one `sed` away from being reverted by
  someone tidying up, and no CI signal reports it: an image pinned to the wrong Ruby builds fine, and a
  job pinned to the wrong Bun audits a graph nobody else sees. `test/deployment/pin_consistency_test.rb`
  therefore asserts agreement (`mise.toml`, `package.json`'s `packageManager`, the Dockerfile's
  `ARG BUN_VERSION` and `FROM` tag, and every workflow `bun-version:`) *and* shape (every `FROM` line
  naming the Ruby image carries a 64-character `sha256`, every `uses:` is a 40-character SHA with a
  version comment), plus that `bin/dev` still contains no `gem install`. Each case was verified to
  fail against its defect: bumping `mise.toml` alone, dropping the digest from the `FROM` line,
  adding a second unpinned Ruby `FROM`, changing one job's `bun-version:`, reverting one action to
  `@v6`, and re-adding `gem install foreman` to `bin/dev`.

  **Verification (2026-10-02)**

  - `bundle install` after adding `foreman` — 30 dependencies, 133 gems; `Gemfile.lock` gained
    `foreman (0.90.0)` and its `sha256`, and the existing global install of the same version means no
    local behaviour changed.
  - `bundle exec foreman check -f Procfile.dev` — "valid procfile detected (web, css, meilisearch)".
  - `bin/dev` — all three processes started (`web`, `css`, `meilisearch`) and were stopped again by a
    timeout a few seconds later.
  - `bin/rails test test/deployment/pin_consistency_test.rb` — 5 runs, 57 assertions, 0 failures, and
    each of the six negative checks above produced the intended failure message.
  - `bin/rails test` with `CI=1` — 1,393 runs, 8,670 assertions, 0 failures, 0 errors, 10 skips; coverage
    94.57% line and 81.19% branch against the 90%/75% gate.
  - `bin/rubocop` — 371 files, no offenses. `bin/brakeman --no-pager` — no warnings.
    `bin/bundler-audit` — no vulnerabilities found.
  - The Bun install sequence was run under `dash` for x64: the manifest check passed, `bun --version`
    printed `1.4.2`, and appending one byte to the archive made the same check fail with exit 1.
  - The workflow parses, all 22 `uses:` values are SHAs, and every one keeps its version comment.

  Not run: `docker build` and the `production-boot` job — no Docker is available in this environment,
  so the digest-pinned base image and the new Bun install path are unverified end to end until CI
  builds them. `bun run check:js` (no file under `app/javascript` changed) and
  `bin/rails test:system` (no view or client-side behaviour changed).

- **[chore]** **Dependency, JavaScript, and container supply-chain checks — backlog item 18.** The
  item asked for four things the tree did not have: an audit of the committed Bun graph, proof that a
  locally vendored asset is the release it claims to be, Dependabot coverage for the ecosystems the
  repository actually uses, and Kamal configuration validation that can run in CI. It also said what
  *not* to add — no deploy job, no typecheck job, no unpinned or ceremonial steps — and none of those
  were added. Delivered as: `bun audit` in the `scan_js` job; `config/vendored_javascript.yml` with
  `test/vendored_javascript_test.rb`; `bun` and `docker` Dependabot ecosystems; and
  `test/deployment/kamal_configuration_test.rb`. Known quirks 34 and 35 were closed in the same
  change, and one thing found on the way — a production image that could not be built at all — is
  recorded below.

  **The audit gate had to be green on the day it was added, and it was not.** `bun audit` on the
  pinned Bun 1.4.2 reported three advisories in `brace-expansion` 5.0.9 (two high, one moderate
  denial-of-service), reachable through `nodemon > minimatch`. A gate that is red when it lands is a
  gate nobody trusts, and a gate added with `--audit-level=critical` or a blanket `--ignore` would be
  the ceremonial step the item warned against. `bun audit fix` was the tool for it: it moves only the
  vulnerable packages, to the lowest version that still satisfies every dependent's range. The result
  is a one-line `bun.lock` change to `brace-expansion` 5.0.12 with a new sha512, and `package.json`
  is untouched. `bun audit fix --latest`, which rewrites declared ranges, was not used: it would have
  turned a security bump into an unrelated dependency upgrade.

  **Provenance was answered without a network call, by chaining two guarantees.** Importmap Audit
  reads a version out of a `# @x.y.z` comment on the pin and never looks at the vendored bytes, so a
  hand-edited copy of `vendor/javascript/tom-select.js` passed every check and would have been served
  to every browser. Bun, on the other hand, verifies the sha512 of each tarball it installs against
  `bun.lock`. Comparing the vendored file with the same file inside `node_modules` therefore proves
  the vendored file is the locked release, offline. The rejected alternatives were a checked-in
  checksum of the vendored file (it asserts that nobody ever changed the file again, including the
  legitimate act of re-vendoring, and it proves nothing about *which* release it was) and downloading
  the tarball in CI to hash it (a network call in the test suite, and a second supply chain to trust).
  `config/vendored_javascript.yml` records only the file name, the package, and the path inside the
  package; the version is deliberately not repeated there, because it is asserted in one place
  instead — the pin comment, the version `bun.lock` resolves, and the range `package.json` declares
  must be one version. Each case was verified to fail against the defect: a tampered vendored file, a
  pin comment that disagrees with the lockfile, an undeclared file in `vendor/javascript/`, and a
  missing `node_modules` under `CI`.

  **Dependabot uses `bun`, not `npm`.** Dependabot's Bun ecosystem has been generally available since
  February 2025 and updates `bun.lock` with `package.json`; its npm ecosystem does not reliably
  rewrite a Bun lockfile, which turns every update PR into a failing `bun install --frozen-lockfile`.
  Dependabot does not run Bun *security* updates at all, which is the reason `bun audit` is in CI
  rather than "Dependabot will tell us". The `docker` ecosystem was added for the base image, and the
  workflow's own documentation says what a maintainer has to reconcile when one arrives: the Ruby pin
  in `mise.toml` and the Bun pin in `package.json`'s `packageManager` have to move with it.

  **Kamal validation runs in the suite, not in CI as `bin/kamal config`.** `bin/kamal config` prints
  the *resolved* configuration, which includes secret values, and the documentation forbids running it
  in shared CI — so the deployment file had no automated check at all and a mistyped key would surface
  at deploy time. `test/deployment/kamal_configuration_test.rb` loads `config/deploy.yml` through
  `Kamal::Configuration.create_from`, which is the same ERB rendering, YAML parsing, and schema
  validation `bin/kamal config` performs, then asserts on structure only: the web role and its hosts,
  a builder arch, the storage volume, and the asset path. No value from the file or from
  `.kamal/secrets` is read into an assertion. A fourth case keeps the result honest by requiring the
  same loader to reject a file containing one unknown key, so a passing validation cannot be a loader
  that accepts anything. The master-key secret contract stays where it was: `DeploymentSecretsTest`
  already asserts it, and restating it here would create a second owner.

  **The production image build was broken, and finding that out was the point of the item.** The item
  asked for a clean production-image build/boot smoke check and noted the interaction with the
  vendored-asset, image-size, and reproducibility findings. `production-boot` already existed and had
  never passed: `config/environments/production.rb` raises when `APP_HOST`, `MAILER_FROM`, or
  `SMTP_ADDRESS` is missing, `assets:precompile` boots the production environment, and the Dockerfile
  supplied none of the three. `docker build` therefore died at that step on every run. Confirmed
  through the GitHub Actions API — the six most recent runs of `main` all fail at "Build the
  production image" — and
  reproduced locally — `bin/rails assets:precompile` with the production environment fails on
  `APP_HOST` and succeeds with the three `.invalid` names. The fix is three `ARG`s with reserved
  `.invalid` defaults passed to that single build step. They are build arguments rather than image
  environment variables on purpose: a deploy still has to supply real values, and the asset digests do
  not depend on them.

  **Removing `node_modules` needed evidence, not an assumption.** The build stage needs it — the Sass
  load path and `config/initializers/assets.rb`'s two propshaft paths point into it — but the running
  container does not, because precompiling digests `application.css`, `bootstrap.bundle.min.js`, and
  the bootstrap-icons font into `public/assets`. That was confirmed by running the production
  precompile locally and reading the output. The removal therefore happens in the **build** stage
  after precompiling: a later `rm -rf` in the final stage would have hidden the files behind a layer
  without shrinking the image, which is the "test and build artifacts" finding in name only. And
  because that reasoning is the kind that can be wrong, the `production-boot` job now inspects the
  image it built — no `node_modules`, no `.git`, none of the development/test gems, and, in the same
  pass, `application-*.css`, `bootstrap.bundle.min-*.js`, and `fonts/bootstrap-icons-*.woff2` present
  in `public/assets`. The asset half is what makes the check worth having: if the digests were not
  there, the failure would otherwise be a stylesheet with no icon font in production.

  **The rejected alternatives are worth recording.** A deploy job and a typecheck job were not added,
  for the reasons the item gave: there is no approved deployment contract and no static-type
  toolchain, and an empty job of either kind is worse than no job. The digest-pinned base image,
  SHA-pinned actions, and a bundled `foreman` were left out of *this* change and delivered in a
  separate one the same day — each trades maintenance for hardening and each is an owner decision.
  See the entry above.

  **Verification (2026-10-02)**

  - `bun audit` with the pinned Bun 1.4.2 — "No vulnerabilities found (checked 116 packages)", exit 0;
    before the fix, 3 vulnerabilities (2 high, 1 moderate) and exit 1.
  - `bun install --frozen-lockfile` — "Checked 114 installs across 120 packages (no changes)".
  - `bin/importmap audit` — no known vulnerabilities.
  - `bin/rails test test/vendored_javascript_test.rb` — 5 runs, 11 assertions, 0 failures. Each case
    was verified against its defect: appending a byte to the vendored file, changing the pin comment to
    `2.6.1`, dropping an undeclared `.js` file into `vendor/javascript/`, pointing the manifest at a
    path that does not exist, and running with `CI=1` without `node_modules` (which fails rather than
    skipping, as it must in CI).
  - `bin/rails test test/deployment/kamal_configuration_test.rb` — 4 runs, 10 assertions, 0 failures.
  - `bin/rails test` with `CI=1` — 1,388 runs, 8,610 assertions, 0 failures, 0 errors, 10 skips; line
    coverage 94.57% and branch coverage 81.19% against the 90%/75% gate.
  - `bin/rubocop` — 370 files, no offenses.
  - `bun run check:js` — Biome clean and 200 Bun unit tests passing.
  - `bin/brakeman --no-pager` — no warnings. `bin/bundler-audit` — no vulnerabilities found.
  - `bin/importmap audit` — no vulnerable packages found.
  - `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` — both passed.
  - The image-inspection step's shell logic was exercised against a staged directory tree: a clean
    tree passes, and `node_modules`, a `development:test` gem, a missing font, and a missing Bootstrap
    bundle each fail it with the intended message.

  Not run: `docker build`, `docker run`, and therefore the `production-boot` job itself — no Docker is
  available in the environment this change was made in. The Dockerfile edits and the new inspection
  step are reasoned from the local production precompile and are unverified end to end until CI runs
  them. `bin/rails test:system` (no client-side or view code changed). `bin/kamal config`, by design:
  it prints resolved secrets.

- **[added]** **Structured runtime logging and an optional, gated error tracker.** Backlog item 16
  asked for the production gap known quirk 51 described: logs to tagged `STDOUT`, a redaction rule
  for password-reset path segments, no structured request formatter, no error tracking, no metrics
  contract. It was delivered in five pieces rather than as one change, because each is useful and
  verifiable on its own: a `/up` regression test, a structured request event, the request id as the
  correlation key, a `Rails.error` subscriber that logs and forwards, and a written decision about
  metrics.

  **The finding that shaped it: production never recorded why a request failed.** Checked against
  Rails 8.1's source rather than assumed. `ActionDispatch::DebugExceptions` calls `log_error` only
  when it *renders* an exception, which happens solely for local requests; in production it
  re-raises, `ActionDispatch::ShowExceptions` renders `public/500.html`, and nothing else writes a
  line. `ActiveSupport::ErrorReporter#report` does not log either — its only use of the logger is
  `fatal` for a *subscriber that raised*. So a production 500 was `Started …`, `Completed 500`, and
  no class, message, or backtrace anywhere. That is what the `error` event is for, and it is on in
  every environment with no configuration, because a missing log line is the defect and an absent
  third-party service is not.

  **Middleware, and the placement is the design.** A `LogSubscriber` was the alternative and was
  rejected: `process_action.action_controller` never fires for a routing 404, a rejected host, a
  `/up` probe, or a failure in the middleware itself, which are exactly the requests worth a line.
  `RequestLogMiddleware` sits **below** `Rails::Rack::Logger`, **above** `ActionDispatch::Executor`
  and `ActionDispatch::ShowExceptions`, and **below** `Rails::Rack::SilenceRequest`. Each of those
  is load-bearing and each is asserted:

  - below `Rails::Rack::Logger` → the event carries the same `[request_id]` tag as `Started`/
    `Completed`, so the two can be joined without a second identifier;
  - above the `Executor` → the exception the executor reports to `Rails.error` still has this
    request's correlation data available;
  - above `ShowExceptions` → a 500 is logged with its status instead of vanishing;
  - below `SilenceRequest` → `config.silence_healthcheck_path` silences the new line with no second
    health-check rule to keep in step. `HealthCheckSilenceTest` composes the two middlewares
    directly rather than trusting the ordering.

  **Two implementation notes worth keeping.** The router's path parameters are **symbol**-keyed, so
  a string lookup silently produced `request_controller: nil` on every event and the JSON looked
  fine — the field-allowlist test caught it. And `Request#format` answers with a symbol, a MIME
  string, or the request path depending on how many types were accepted, so the field is
  `request.formats.first` (the negotiated media type, stable shape) instead; negotiating raises on a
  malformed `Content-Type`, which is rescued to `"invalid"` because a middleware that records
  requests must not turn a 406 into a 500.

  **Autoloading turned out to be the one real obstacle.** The middleware could not be registered
  from `config/application.rb` (the stack is built before the autoloader is set up) nor from a
  `config/initializers` file, because `load_config_initializers` runs *before* `setup_main_autoloader`
  in the finisher — both raise `uninitialized constant`. The two `lib/` files are now named in
  `config.autoload_lib`'s ignore list and `require`d by their initializers, which is the pattern
  `lib/password_reset_path_filter.rb` already used and the reason its name was already there.

  **The tracker's design rules, written before it existed as code.** Off unless
  `ERROR_TRACKING_DSN` is set: no client, no socket, no dependency. `Net::HTTP` from the standard
  library rather than a gem, because adding one for an optional feature to a locked bundle is the
  wrong trade, and because the dependency would have to be audited for something that may never be
  enabled. **Only `handled: false` reports are forwarded** — a recovered error is logged and kept
  local, so the collector does not become the storage and retention problem for a stream of expected
  warnings. Payload is an **allowlist**: no request, headers, cookies, session, or parameters ever
  reach it, so only `RequestLogMiddleware`'s published correlation keys do. Every emitted string is
  filtered through `config.filter_parameters` applied to `key=value` pairs — the same treatment the
  query string gets, because `ActiveSupport::ParameterFilter` filters key/value pairs and **not**
  free text — then scrubbed of e-mail addresses and URL credentials. The **DSN is scrubbed from
  everything logged**, which the delivery test pins by making the transport fail with the DSN in its
  message: a collector outage would otherwise publish the key on every failed report.

  **No metrics endpoint, and that is the recorded decision rather than an omission.** The item said
  to define authentication, cardinality, retention, and privacy rules *before* adding metrics, and
  not to add a public endpoint or dependency because a report named one. A public `/metrics` is an
  unauthenticated window onto the application's traffic; a metrics client is a dependency and a
  label-cardinality policy to maintain for numbers nobody has asked to graph. `architecture.md`
  states the four rules a future surface would have to answer first.

  **`Rails.error.set_context`, not `Current`.** The middleware publishes the request's identity into
  the execution context that `Rails.error` subscribers receive. `Current` would have answered "who
  signed in"; an error reporter has no reason to know. The executor clears that context when the
  request ends — `ActiveSupport::ExecutionContext.push`/`pop` are registered on
  `app.executor` — and a test asserts it is empty afterwards, because a surviving value would attach
  one request's path to a later request's error report: misleading rather than merely noisy.

  Verification: `bin/rails test` — 1,365 runs, 8,538 assertions, 0 failures, 0 errors, 10 skips.
  `bin/rubocop` — 366 files, no offenses. `UNIVERSE=dark` and `UNIVERSE=lotr bin/rails db:demo:check`
  — both passed, which is the check that the two new validations do not reject the checked-in
  development manifests. `bin/brakeman --no-pager` — 0 warnings. Not run: `bin/rails test:system`
  (no client-side code changed), `bun run check:js` (same reason), and any deployment, collector, or
  real outbound send — the DSN path was exercised against a substituted client, so a real
  `Net::HTTP` round trip is explicitly **not** claimed here.

- **[fixed]** **An optional reference id that names nothing is a 422 field error.** Known quirk 19:
  the hierarchical `parent_id` and the Event temporal references were the two optional-reference
  shapes not covered by the rule the Scene feature had already established. An unknown id resolved to
  `nil`, every scope and cycle validation read it as "no reference", and the write was refused by
  SQLite's foreign key — an unhandled `ActiveRecord::InvalidForeignKey`, a 500, an editor reporting
  that the server failed without saying which field was wrong.

  **Why a model validation and not a controller check.** The same id arrives from a form, from
  `Development::UniverseDataLoader`, and from a console, and a `rescue_from` would only convert the
  symptom into a 422 after the foreign key had already refused the write. The check belongs where the
  write does. `UnknownReferenceIdsTest` walks all thirteen endpoints that accept a `parent_id`
  rather than one representative, because the rule lives in a shared concern and an endpoint added
  later would otherwise depend on its author remembering it.

  **The cast case is worth naming.** Active Record casts a non-numeric `parent_id` to `0`, not to
  `nil`, so `"abc"` would have been written as `parent_id = 0` and refused by the foreign key. The
  same rule catches it, because the cast still resolves to no parent.

  **Not limited to a change in the column.** The validation runs whenever a present id resolves to
  nothing, rather than only on a change, so a record whose parent vanished outside the application is
  reported instead of handing a dangling value back to the database. The application's own paths keep
  references consistent — every hierarchical model declares `soft_deletes :children`, and an Event's
  `soft_delete_dependencies` clears the temporal references — so this rejects malformed input rather
  than legitimate state.

  The cross-scope messages are unchanged and stay distinct: `shared.errors.same_scope.*` for a
  parent, `events.errors.must_belong_to_universe` for a temporal reference. A reference that resolves
  but belongs elsewhere is a different mistake from one that names nothing, and the two are reported
  differently.

  Verification: `bin/rails test` (above), plus `bin/rubocop`, `db:demo:check` for both universes,
  and `bin/brakeman --no-pager` — 0 warnings. Not run: `bin/rails test:system`, `bun run check:js`.

- **[chore]** **`GET /up` has a regression test.** The health check had CI coverage only in the
  `production-boot` job: one route, one line in `config/routes.rb`, and a test that runs only against
  a production configuration. `HealthCheckTest` pins that the route is drawn, named, answers `200`,
  answers a guest, and does not depend on the universe/story scope — so a route that stopped being
  drawn fails the suite rather than only the boot job.

### 2026-10-01

- **[fixed]** **The development reset really rebuilds the database, and it does so from the migration
  files.** Backlog item 34 recorded that `lib/tasks/db.rake` invoked `db:drop`, `db:create`, and
  `db:migrate` inside one rake process, and asked for each phase to get its own connection
  lifecycle. Both destructive tasks now rebuild through `Development::DatabaseReset`.

  **The defect was worse than the item described, and it was not limited to the test database.**
  Reproduced on a scratch `DATABASE_URL` before changing anything:
  `db:drop` unlinks the file, the process keeps its connection to that now-deleted inode, and
  `db:create` does not re-establish one — `ActiveRecord::Base.establish_connection` deliberately
  returns the existing pool when the `db_config` is unchanged. So `db:create` reported "Created
  database", `db:migrate` ran all 36 migrations, and **no file existed afterwards**; `/proc/self/fd`
  showed the live handles as `scratch.sqlite3 (deleted)`. A fresh process then read **0 tables**.

  **Why it looked fine in development.** `db:drop` and `db:create` act on the *test* database too in
  development (`each_current_environment` appends it). Creating that second file disconnects the
  development pool, and `create_current`'s final `establish_connection` then builds a new pool that
  opens the new development file by name. The next phase therefore reopened the file by accident.
  That is the whole of the protection, and it is contingent: with `DATABASE_URL` or
  `SKIP_TEST_DATABASE` there is no second database, nothing reconnects, and the reset produces
  nothing. The item's own warning — that it "stops being harmless if the development database is
  ever a multi-file configuration" — understated it, because the reconnection was already the only
  thing holding it up.

  **Separate rake invocations were the other option, and rejected.** It is what CI's
  `migrations-from-zero` job does, and it is the strongest form of the guarantee. Against it: three
  extra Rails boots on every reset, the parent process still holds the stale handle and would need
  its own reconnect before loading demo data, and the outcome would depend on a subprocess exiting
  zero. Releasing the connection around the drop is a few lines and is verified from the file
  afterwards, which is the property that actually matters. The release has to happen *after*
  `drop_current` returns, not instead of it: its protected-environment check connects before it
  unlinks, so a handle to the deleted file exists again by the time it returns.

  **The verification is the deliverable, and it cannot live inside the resetting process.** An
  in-process check cannot see this class of failure, because the stale handle answers every query
  from the file that is already gone. `DatabaseReset` therefore re-reads each database through a
  connection opened after the last handle was released and raises when the file is missing, has no
  `schema_migrations` table, is missing a migration version, or has no `universes` table. The probe
  table matters for the same reason: the deleted inode carries a *complete* `schema_migrations`
  table, so versions alone would not catch it.

  - **The coverage runs the real task in its own process.** `test/services/development/database_reset_test.rb`
    shells out to `bin/rails db:restart` and `bin/rails db:demo:reset` with a `DATABASE_URL` of the
    test's own, in the deliberately vulnerable single-database shape, and then reads the rebuilt file
    with the `sqlite3` gem rather than through Active Record — going back through the framework would
    put the handle under suspicion back in the path. `DATABASE_URL` replaces the whole configuration,
    so the subprocess cannot reach `storage/development.sqlite3` or `storage/test.sqlite3`; this was
    checked rather than assumed, by comparing the inode, size, and modification time of both files
    across a full run of the new file, and `storage/development.sqlite3` was unchanged.
    Getting that isolation right is not automatic, and it is worth stating how it nearly went wrong:
    `ActiveRecord::Base.configurations` is *not* the only source of a task's database, and a probe
    that redirects the database with anything other than `DATABASE_URL` silently runs against
    `config/database.yml` instead. `DATABASE_CONFIG` is a Rails 5 variable that Rails 8 ignores
    entirely, so a diagnostic that set it and then invoked `db:drop` dropped and recreated both local
    databases. It was caught only by comparing file sizes before and after.
  - **Each assertion was checked against its own regression.** Reverting the connection handling
    fails all three tests ("left no database file at …"). Reverting only the `skip_initialize` below
    fails exactly the third, with `Expected: [0] Actual: [1]` on the `schema_sha1` count — so the
    schema-load assertion is not passing vacuously.
- **[fixed]** **A fresh database is now built from the migration files, which is known quirk 55.**
  The owner chose to fix the related open quirk in this change rather than leave it open, which is
  why it is here rather than in a separate delivery.

  Rails 8.1's `DatabaseTasks.initialize_database` loads `db/schema.rb` when the target database has
  no `schema_migrations` table. `db:migrate` on a database it just created therefore records every
  version as applied **without executing a single migration file**, so an amended migration changes
  nothing, the regenerated `db/schema.rb` keeps the old shape, and the only symptom is a later
  unknown column in a form or a manifest. Verified directly: a fresh `db:create` + `db:migrate`
  leaves `schema_sha1` in `ar_internal_metadata`, a row only `DatabaseTasks.load_schema` writes.
  `DatabaseReset` passes `skip_initialize: true`, which asks Active Record for the migrations, and
  regenerates the schema dump in the same process so CI's `git diff --exit-code db/schema.rb` still
  compares the migrations against the dump.

  **Pre-creating `schema_migrations` was the other option, and rejected.** It works — creating the
  table makes `initialize_database` treat the database as initialized — but it achieves the right
  outcome through a side effect a reader has to infer from Rails' internals. `skip_initialize` states
  the intent in Active Record's own vocabulary.

  **No schema drift.** Running the 36 migrations from zero and dumping reproduces the checked-in
  `db/schema.rb` byte for byte, which is the evidence that the reset was building the right database
  all along and only writing it to the wrong file. `git status` is clean for `db/schema.rb` after
  every reset run in this delivery.
- **[fixed]** **The demo reset no longer empties the test database.** Backlog item 26, "Keep the demo
  reset isolated to the development database", was closed later the same day. On 2026-09-29,
  `CONFIRM_DB_RESET=1 UNIVERSE=dark bin/rails db:demo:reset` had dropped both
  `storage/development.sqlite3` and `storage/test.sqlite3` before recreating them, because the reset
  went through Rails' own `db:drop`/`db:create`.

  **The cause is a Rails widening, and it is documented in the framework itself.**
  `DatabaseTasks.each_current_environment` appends `"test"` whenever the environment is
  `"development"` and neither `SKIP_TEST_DATABASE` nor `DATABASE_URL` is set, and `drop_current` /
  `create_current` iterate exactly that list. So "drop the development database" is not what
  `drop_current` means; it means "drop the development database and the test database". The earlier
  entry in this file records that widening being kept on purpose, because narrowing it had been a
  deliberate refusal to deliver item 26 as a side effect of unrelated work. That was the right call
  for that change, and this change is what makes it safe to reverse.

  **`Development::DatabaseReset.db_configs` already held the narrow list.** Migrate, verify, and the
  schema dump had iterated `configs_for(env_name: environment)` from the start; only the drop and the
  create went through Active Record. The fix is therefore to drop and create those same
  configurations one by one with `DatabaseTasks.drop`/`create` — the identical Active Record
  operations, with the list stated in one readable place — and to add the
  `establish_connection(environment)` that `create_current` ended with, so the migrate phase still
  opens the file by name.

  **The scope error was invisible from every angle that was available.** It never failed a run, it
  produced a perfectly good empty test database that `db:test:prepare` then rebuilt, and the three
  existing tests could not see it because all of them set `DATABASE_URL` and `SKIP_TEST_DATABASE` —
  the very variables that suppress the test environment. Worse, the accidental reconnection described
  above depended on that same second database: `create_current` created the test file, connecting to
  it disconnected the development pool, and the next phase reopened the new development file by
  name. Narrowing the scope removes the crutch, which is why `create!` releases its connections and
  re-establishes explicitly rather than trusting `create_current` to have done it.

  **The coverage had to reproduce the shape, not just the outcome.** A test that points
  `DATABASE_URL` at a scratch file and asserts the test database survived would pass against the
  unfixed code, because `DATABASE_URL` is one of the two conditions that turn the widening off.
  Pointing the test database at a scratch file is also not possible through configuration: Rails
  merges `DATABASE_URL` into the *current* environment only, so there is no per-environment override
  to lean on. The test therefore replaces `ActiveRecord::Base.configurations` in the subprocess
  before invoking the real task, with a development, a test, and a production database all pointing
  at temporary files. That leaves the widening in play and makes anything it reaches observable,
  while keeping `storage/development.sqlite3` and `storage/test.sqlite3` out of it. Each of the two
  assertions was checked against the unfixed code separately: the inode/size/mtime fingerprint
  reports "changed the test database", and with that assertion removed the probe table reports
  "dropped the test database and left an empty one in its place". The development database is
  asserted to have been rebuilt and loaded first, so the isolation assertions cannot pass because
  the task did nothing.

  - **`bin/rails runner` rather than `bin/rails <task>`, because the shape cannot be set otherwise.**
    The script replaces the configurations, defines the `:environment` prerequisite the runner has
    already satisfied, loads only this application's own `lib/tasks` (`Rails.application.load_tasks`
    would also re-run every bundled gem's rake file, which is a second thing the test would be
    measuring), and invokes `Rake::Task["db:demo:reset"]`.
  - **Booting against the real configuration is safe here, and was checked rather than assumed.**
    `rails runner` in development opens a connection to `storage/development.sqlite3` before the
    script replaces the configuration. Inode, size, and modification time of both real database
    files were compared across a full run and were unchanged, and the reset cannot write to them
    afterwards because it only ever sees the replaced configuration.
  - The three existing tests still pass unchanged: `DATABASE_URL` replaces the whole configuration
    there, so the environment holds exactly one database and narrowing the scope is a no-op.

  The second paragraph of that backlog item recorded a personal access token pasted into it by
  mistake and committed in `af2fcde`. It moved to [`known_quirks.md`](known_quirks.md) when the item
  was deleted, because a backlog holds pending work only and the token is still in `git log`
  regardless; the entry there says what this one said, that revocation is a cheap precaution and the
  owner's "read-only against a public repository" is not something the repository can verify.
- **[chore]** **The reset kept its scope, deliberately.** A first version iterated
  `ActiveRecord::Base.configurations.configs_for(env_name: Rails.env)` for the drop and the create,
  which quietly narrowed the reset to the development database and would have delivered the separate
  "keep the demo reset isolated to the development database" backlog item as a side effect. Dropping
  and creating now go through Active Record's own `drop_current`/`create_current`, so a development
  reset still empties `storage/test.sqlite3` exactly as before. That item stays open, and this
  change makes it safe to pick up: the connection lifecycle is now correct whether or not the second
  database is there.
- **[security]** **A GitHub personal access token was committed into `docs/backlog.md`.** Item 26's
  paragraph contained `ogithub_pat_…` spliced into the middle of a sentence, in the position where
  the word "owner" belonged — a paste accident that landed in commit `af2fcde`. It is redacted, and
  the paragraph now records what happened and what it does not fix.

  **Severity was overstated here, and the owner corrected it.** The first version of this entry said
  the token "must be revoked", on the reasoning that it was live in committed history. That is true
  but not the whole picture, and the missing half is the important one: the owner reports it as
  read-only against a **public** repository. A public repository's contents are already readable by
  anyone, so the realistic exposure is close to zero and this was a hygiene failure rather than a
  disclosure. The entry now says so, and still recommends revocation as a cheap precaution rather than
  as a response to an incident — which is the honest weight for it.

  What survives from the original reasoning is narrower and still worth keeping in the file: the
  token's grants are held on GitHub's side, not here, so "read-only" is an account this repository
  cannot verify. Only rotation settles it. That is a real limit on what the note can claim, and it is
  the reason to leave the paragraph in the backlog rather than quietly deleting the mention — a reader
  who finds it in a year needs to know the string is still in `git log`, whatever its scope turned out
  to be.

  - The shape of the string matters for one narrow reason: `github_pat_` plus two underscore-separated
    segments is GitHub's fine-grained PAT format, so it was a real credential and not a placeholder
    someone invented. That says nothing about its scope, and the entry no longer implies otherwise.
  - The tree was scanned afterwards for `ghp_`, `gho_`, `github_pat_`, `sk-`, and
    `-----BEGIN … PRIVATE KEY` across all tracked files; nothing else was found.
  - Backlog item 26 itself stays open and keeps its content; only the pasted token is gone.
- **[fixed]** **CI's `migrations-from-zero` job now migrates from zero instead of loading the schema
  dump.** The owner approved fixing it in this change rather than leaving it recorded.

  The job ran `db:drop`, `db:create`, and `db:migrate` as three processes, and the separate-processes
  part was already correct. What it never did was execute a migration: on a freshly created database
  `db:migrate` loads `db/schema.rb`, which records all 36 versions as applied, so
  `db:migrate:status` reported every one `up` and `git diff --exit-code db/schema.rb` compared the
  dump against itself. The job had been green since it was added while proving nothing about the
  migrations.

  **The fix is one extra step, and it is the same idea as the reset.** Creating `schema_migrations`
  before migrating makes `initialize_database` treat the database as initialized, so the migration
  files run. `Development::DatabaseReset` reaches the same outcome through `skip_initialize: true`;
  here the pre-creation is the right tool because the job drives plain `bin/rails` commands and has
  no business reaching into a development-only reset.

  **The guard is the part that makes it durable.** A pre-creation trick silently stops working if
  Rails changes how `initialize_database` decides, and the failure mode is a green no-op — the worst
  kind, because it looks like coverage. So the job now asserts that `ar_internal_metadata` holds no
  `schema_sha1`, which only `DatabaseTasks.load_schema` writes, and fails with a message naming the
  cause. It reads `internal_metadata` through Active Record rather than raw SQL: the first attempt
  used `"schema_sha1"` inline, which SQLite parses as an *identifier*, and failed on the happy path
  as well as the unhappy one. It also checks `table_exists?` first, so an empty database reports
  itself instead of raising a stack trace.

  - **Verified in both directions, with a real regression rather than a reading.** A shipped
    migration was amended to add a column to `characters`. The old sequence reported 36 migrations
    `up`, left `db/schema.rb` untouched, and the column absent from the database — it passed. The
    new sequence ran the migration, put the column in the database, and failed on the schema diff
    with `+ t.string "amended_probe_column"`. The guard was then checked against a from-zero
    database (passes), a schema-loaded one (fails naming the schema load), and an empty one (fails
    naming the missing table).
  - The migration and the dumped `db/schema.rb` were restored afterwards by re-running the migrations
    from zero on a clean database, which reproduced the checked-in schema byte for byte. `db/` is
    clean in `git status`.
- **[docs]** **Three documentation passages were describing behaviour that no longer existed.**
  `development.md` said `db:restart` and `db:demo:reset` "load the checked-in schema instead of
  executing the migration files" — now true only of `db:migrate`, `db:prepare`, and `db:setup`. The
  CI section said the `migrations-from-zero` job proves clean migrations; it now describes what the
  job does and why the `schema_migrations` step and the guard exist. Known quirk 36 claimed a
  from-zero migration run was missing from CI, which sent the reader looking for a job that exists
  and, until this change, did not do that. Correcting a confident, wrong paragraph mattered more
  than adding a new one, because quirk 36 is read before touching migrations.

- **[added]** **"Remember last story": a sign-in returns to where the reader was working, and the
  preference that decides it has its own settings section.**
  The request was to land on the last universe and story after signing in, on by default, and it
  left the settings category to the implementer.

  The obstacle was that the application already remembers a story and that memory could not answer
  the question. `set_current_story` keeps a per-universe map in `session[:current_story_ids]`, and
  `Authentication` deliberately deletes it whenever a session starts or ends, is invalidated by a
  stale cookie, or is destroyed by a password reset. That is correct — it is what stops one
  account's story choices reaching the next account on the same browser — and it means the memory is
  gone before the next sign-in.

  Four decisions followed. **The preference is a third browser-owned signed cookie** (`AppStartPage`,
  `um_start_page`, two values, `remember` by default), following ADR 0013 exactly: no migration, no
  model, and it works for a guest on the landing page. **It gets its own section on `/settings`**
  rather than joining Appearance or Language, because a theme and a language change how a page is
  drawn and this changes which page is opened; the sections became a list (`SETTINGS_SECTIONS`) so
  that adding one stays a single declarative entry. **The remembered destination is separate state** —
  a second signed cookie holding the account id, universe slug, and story id — because mixing
  moving state into the durable preference would rewrite the preference on every page view.
  **The destination is bound to the account that wrote it and is re-authorized on every read.**
  `RememberedDestination.for` returns nothing unless the stored account id is the one signing in,
  then resolves live records, checks `readable_by?`, and finds the story *through that universe's
  own collection*. A signed cookie cannot be forged but it can be stale, so every way it can be
  unusable — no cookie, another account's cookie, a universe now private, a revoked membership, a
  deleted story — answers `nil`, which is the universes list a reader with no memory gets.

  Two boundaries were held deliberately. A page to return to still wins over the remembered
  story; the preference only answers "and when there is nothing to return to?". And **no fallback to
  the universe's first story** was introduced anywhere: ADR 0001 rules it out, a universe holds any
  number of stories, and the remembered value is the only story that may be a landing page because
  the reader chose it. The root path was also left alone — `/` is still where a universe is chosen
  and created.

  Sign-out deliberately does **not** forget the destination, which is the whole point, while the
  session-scoped map is still cleared at every session boundary.

  The browser work turned up a **pre-existing system-test failure** that is recorded as quirk 58
  rather than fixed here: `authentication_test.rb`'s sign-out case fails because Capybara's
  synthetic click misses a control inside the `position: fixed-top` navbar. It was verified to fail
  on an unmodified copy of `HEAD` before this work, and the application's sign-out is correct — the
  same click driven from the DOM reaches `/session/new`. `settings_start_page_test.rb` works around
  it with a scripted click rather than pretending the ordinary path works.

  See [ADR 0017](adr/0017-browser-owned-start-page-and-remembered-destination.md).

- **[security]** **Sessions now end on a lifetime and are bound to the user agent.** This resolved
  quirk 12, which is recorded in full under **Resolved quirks and tech debt** below.

- **[added]** **Two stories in the `dark` development universe.** `netflix-darker` and
  `bethesda-dark` now sit beside `netflix-dark`, sharing the universe's Characters, Locations,
  Items, and Events while each declares its own sections, section tags, scene tags, and scene
  sequence, with `position` restarting at 0 per story. This is what makes the login → universe →
  story flow and a universe that is not a single story exercisable by hand. `netflix-dark` stays
  first in `stories.yml` so it remains the story offered first, and `bethesda-dark` carries no
  photo so the "a Story without one" state is visible without inventing a record. Bartosz gained a
  Character record: the `Jonas meets Bartosz` Event already named him, and the new stories need him
  to speak.

### 2026-09-30

- **[chore]** **Four CI failures, and none of them was a flake: each was a place where the
  environment and the suite disagreed and the suite was the thing that had to change.**
  Run 36761947376 (`d2e20fe`) was red in five jobs — `js-check`, `test`, `system-test`,
  `migrations-from-zero`, and `scan_ruby` — and the job log needed admin rights, so every one was
  reproduced locally from a scratch clone before anything was changed.
  - **`js-check`: the client-side i18n test was order-dependent.** `test/javascript/i18n_test.js`
    installs its own four-key `ENGLISH` table with `beforeEach` and never put the real blob back, and
    Bun runs every file in `test/javascript/` in **one** process in filesystem-discovered order — which
    is alphabetical on one machine and something else on the next. Locally the i18n file ran near the
    end and the suite was green; on the runner it ran early and every controller assertion that reads
    a sentence received the raw key (`"shared.modal_form.unexplained"` instead of the words). Renaming
    the file so it ran first reproduced the runner's exact failure, which is what confirmed the cause
    rather than a theory about it. The fix is an `afterAll` that restores
    `test/javascript/fixtures/client_strings.en.json`; `docs/development.md` now states the shared-state
    rule so the next file does not reintroduce it.
  - **`test` and `system-test`: the photo tests measured the stored square with a tool CI does not
    install.** `photo_processing_test.rb` and `photo_test.rb` shelled out to ImageMagick's `identify`,
    and `photo_crop_test.rb` and `spanish_client_strings_test.rb` also drew their test image with
    `convert`. CI installs **libvips**, so `identify` returned nothing and the assertions read
    `Expected: 300, Actual: 0` — on a runner that had processed the photo correctly. The two system
    cases' `convert` calls raised `Errno::ENOENT` outright, which is where the 954 KB screenshot
    artifact came from. `test/support/photo_dimensions.rb` now asks the same two libraries
    `PhotoProcessing` chooses between, in the same order, so no test needs an image tool the
    application itself does not use, and the system tests attach the committed
    `test/fixtures/files/photo_one.jpg` instead of drawing one.
  - **`migrations-from-zero`: three rake commands in one process cannot drop a SQLite database.**
    `bin/rails db:drop db:create db:migrate` unlinks `storage/test.sqlite3` while the process still
    holds a connection to the deleted inode, so `db:migrate` read `schema_migrations` from that dead
    file, decided every migration was already up, and wrote nothing; the next process reported
    `Schema migrations table does not exist yet`. Each command is now its own `bin/rails` invocation.
    The same sequence in the **development** environment works, because `db:prepare`'s schema dump
    reconnects first — which is why `db:demo:reset` was never affected and this was not an
    application defect.
  - **`scan_ruby`: Brakeman was right about the shape and wrong about the risk.** `tagged_records_including_descendants`
    interpolated reflection-derived table and column names into a `joins("INNER JOIN …")` string, which
    reads like request input and is reported as a possible SQL injection. It is built by Arel now —
    `Arel::Nodes::InnerJoin` over an `Arel::Nodes::On` — so the names are quoted identifiers rather
    than spliced text. `config/brakeman.ignore` was the rejected alternative: a reviewed exception
    documents a risk that is not there, and this project prefers an allowlist for a genuine
    exception over a suppression for a false positive. This closed the pending item in
    [`backlog.md`](backlog.md) that named this warning and asked for the audit baseline in
    [`known_quirks.md`](known_quirks.md) to be corrected alongside it; that baseline now reads true
    again without an edit, since `bin/brakeman --no-pager` reports 0 warnings as it claims.
- **[chore]** **The photo tests measure a stored image through the same libraries the application
  uses.** `PhotoDimensions` (libvips first, ImageMagick second) replaces four shell-outs to
  `identify`/`convert` across `photo_test.rb`, `photo_processing_test.rb`, `photo_crop_test.rb`, and
  `spanish_client_strings_test.rb`. It raises `PhotoDimensions::Unreadable` rather than letting a
  library error escape, so `photo_test.rb`'s "the stored file must be a readable image" failure is
  still the failure a reader sees. See the `2026-09-30` CI entry above for why the shell-outs were
  there and what they cost.
- **[docs]** **The CI job table was three weeks stale and hid the bug that mattered.** `docs/development.md`
  listed a `data-check` job that no longer exists (the demo-manifest checks are steps inside `test`)
  and never listed `migrations-from-zero` at all, so the job added in `d1c31b1` was undocumented.
  The table now matches the workflow, `data-check`'s commands are attributed to `test`, and the reason
  the migration commands must be separate processes is stated next to them. The same document now
  records that Bun shares one process across `test/javascript/` and that a file installing the i18n
  table must restore it, and that `PhotoDimensions` is why an image library is a test prerequisite.

- **[docs]** **The short form had to stay a complete index, so every historical entry was
  summarized rather than left behind.** Splitting the file in two is only worth it if the short half
  still answers "what changed, and when" — a 34-line changelog that begins today is not an index, it
  is a stub, and the 22 dates of reconstructed history would be reachable only through the long
  form. All 299 historical entries now appear in `CHANGELOG.md` at one or two sentences, grouped by
  date and label in the order the legend defines.
  - **A summary can only be extracted, never written, unless a person reads it.** The build asserts
    that every non-hand-written entry is a **verbatim substring of its long twin**, which makes "the
    short form invented something" a build failure rather than a review question. 267 entries are
    mechanical: 113 kept whole because they were already terse, 6 kept as their own leading bold
    headline, and 148 reduced to their first sentence — with the following sentence appended when the
    first is a lead-in under 45 characters, which is how the `docs` entries that read
    "*…three rules this surface settled rather than leaving them in the diff:*" became readable.
  - **The 38 hand-written ones are the interesting part, and each failed a specific test.** Seventeen
    opened with an enumerated list longer than any summary should be. Six more described a `[fixed]`
    symptom without saying what was true afterwards — "*Text typed into the top-bar search field went
    dark the moment the field was focused*" — and the fix is the part a reader wants. An automated
    state-signal heuristic was tried for those and **rejected**: it flagged 23 entries of which only 8
    were genuinely symptom-only, because it cannot tell "*Repaired section-tag associations*" (a fix)
    from "*counted soft-deleted records*" (a symptom). Reading them was cheaper than tuning it.
  - **The reconstructed entries stayed thin.** `AGENTS.md` forbids inventing history, so an early
    entry that is one line is still one line; where a fact is now owned by a live document, that
    document is the better place to read it. Expanding those entries would have been writing history
    rather than recording it.
  - The short form obeys the layout rules the long form's early dates do not: label groups in legend
    order, one blank line between groups and none inside one, and every `##` date heading surrounded
    by blank lines. The long form keeps its original ordering untouched, because reordering a
    historical record to look tidy is a rewrite.
- **[docs]** **The changelog was too detailed to be readable, and the fix was to split it in two
  rather than to trim it.** One entry could run to forty-six lines: the reasoning, the rejected
  alternatives, the code paths, and the verification all landed in the same bullet, so the file that
  `AGENTS.md`, `docs/adr/README.md`, and `docs/backlog.md` all tell an agent to *cite* was a file
  nobody read end to end. The short form stays where every reference already pointed, and the long
  form moved to `docs/delivery_history.md`, where it is a frozen record like an ADR — allowed to
  disagree with the code, because its value is the reasoning.
  - **`docs/resolved_quirks.md` was merged into it, not kept beside it.** Both files were already
    frozen historical records of the same kind — what was decided, what used to be broken — so one
    historical file replaces two, and its quirks-and-debt half is what `known_quirks.md` already
    sent fixed findings to. `docs/known_quirks.md` is untouched: it holds 25 **open** findings
    (1 Critical, 14 Medium, 10 Low), which is pending work rather than history, and it keeps the
    opposite lifecycle. `AGENTS.md` requires it to be read *before* touching shared code, and
    `docs/README.md:59-61` is what separated the two files in the first place. The **open** and
    **resolved** halves cannot share one file, because only the resolved half may disagree with the
    code.
  - **Merging moved text; it never rewrote it.** The two bodies were combined programmatically
    rather than retyped, and all 3,604 source lines were verified present in the merged file
    afterwards. That was the point: `AGENTS.md` forbids rewriting historical entries, and the early
    history was reconstructed from Git rather than authored. Nothing was invented to make an entry
    look fuller, and the thin early entries stay thin — where a fact is owned by a live document now,
    that document is the place to read it.
  - **The merged file's heading levels are load-bearing.** `test/docs_test.rb` scans only two and
    three hashes for anchors, and a `####` heading is invisible to it, so the 55 quirk entries had to
    stay at `###` or `docs/architecture.md`'s link to
    `#sidebar-issued-count-queries-on-every-page-fixed` would have died. Its target is spelled
    `Sidebar issued COUNT queries on every page (fixed)`, where the odd capital `COUNT` is what
    produces the slug — that heading moved byte-identical, and "tidying" it would have broken a test
    for no reason. The 26 group headings became bold lead-ins so they group the entries without
    pushing them down a level, and the 22 date headings were demoted to `###` under `## Dated
    entries`, because no link anywhere targets a date.
  - **The file describes its own predecessors, so ten of its sentences had to be repointed.** The
    moved changelog text referred to `docs/resolved_quirks.md` while documenting the doc structure
    itself, so leaving those mentions would have left the new file citing a path that no longer
    exists. Two further references lived outside `docs/`: an ERB comment in the events index and a
    comment in `no_html_sink_test.js`. Neither renders, and both now name the file that exists.
  - `HISTORICAL_GLOBS` in `test/docs_test.rb` now holds `docs/delivery_history.md` in place of
    `docs/resolved_quirks.md`, so the merged file is still link- and anchor-checked but exempt from
    being a source of truth. Nothing guards the *drift* between a short entry and its long twin —
    `CHANGELOG.md` sits at the repository root, outside the glob the docs tests walk — so the rule
    written into `AGENTS.md` is that the long form is written only when the reasoning is worth
    keeping and no live document owns it.

- **[changed]** **Every model's own validation message is a key, which was the last English a
  Spanish page could show.** Twenty-six `errors.add` and `validates … message:` call sites across
  fifteen models wrote their sentence inline, so a rejected save rendered English inside an otherwise
  translated page — a Spanish taxonomy save answered `["Color de fondo must be a hex color like
  #d3d3d3"]`, with a Spanish attribute name in front of it. The four shared concerns
  (`Hierarchical`, `HasColor`, `HasManyTags`, `HasPhoto`), the three presence links, `SceneElement`,
  `Relation`, `Ownership`, `Photo`, and `UniverseMembership` all read a key now.
  - **A scope is a sentence, not a word.** `Hierarchical`'s parent and `HasManyTags`' assignment rows
    both built `"must belong to the same #{scope}"`, which hands a locale a frame it cannot
    reorder, contract, or gender. The two scopes are two sentences under `shared.errors.same_scope`
    now, and `Hierarchical#hierarchy_scope_error_key` returns a **key** so the three story-scoped
    models (`Section`, `SectionTag`, `SceneTag`) name the other key rather than each carrying its own
    copy of a word.
  - **A `validates` message is a callable, not a resolved string.** `HasColor` is the case that
    proves why: `included do` runs when the class loads, so `I18n.t` called there resolves once — in
    whichever locale happened to load the class first — and every later request validates against
    that one language. Rails evaluates a callable message per validation, which is where
    `I18n.locale` is the locale of the request being validated. The three presence models' uniqueness
    messages are callables for the same reason.
  - `SceneElement`'s refusal to keep speakers on a Narration interpolates the kind's **label**, not
    its value: `kind` is what the select stores and the browser matches on, so it stays `narration`
    in every language while the word beside it moves.
  - `UniverseMembership` and the memberships controller were writing the same sentence under two
    names; they now share `memberships.errors.is_universe_owner`.
- **[chore]** **Two checks now guard what neither could see.** A validation message is only reachable
  from a *rejected* request, which is why `TranslationsTest` (which compares the two locale files
  against each other) and `SpanishChromeTest` (which searched a rendered, i.e. successful, page for
  the English values the locale files define) both passed while twenty-six English messages shipped.
  - `test/models/model_error_message_literals_test.rb` is the server-side twin of
    `no_client_string_literals_test.js`: it fails when a quoted string reaches `errors.add` or a
    `validates` `message:`. A key read from a variable is deliberately **not** an offence, so
    `ClientStrings`, `Search::Kinds`, and `HasColor::HEX_COLOR_MESSAGE` stay as they are.
  - `test/controllers/spanish_chrome_test.rb` now drives the failing requests — a rejected taxonomy
    save, a rejected presence link, a rejected Element, and a rejected Relation that re-renders its
    form through `shared/_error_summary` — asserting both that the Spanish sentence is what came back
    and that the answer carries no English.
  - Both guards were verified to fail when their own regression is reintroduced.

- **[changed]** **The four Stimulus controllers read their strings from the server, which finishes
  the internationalization work.** `taxonomy_tree_controller.js`, `photo_crop_controller.js`,
  `modal_form_controller.js`, and `search_controller.js` each hardcoded about a dozen sentences of
  their own — a Spanish page had translated chrome and an English **Use this photo** button, in a
  modal the server never rendered. Each of those words is now a key.
  - `ClientStrings` (`app/models/client_strings.rb`) owns the list of keys a controller may read,
    resolves them against `I18n.locale` for the request being rendered, and serializes them into
    one JSON blob. The layout renders it as `<script type="application/json" id="client-strings">`
    on every page, because which controllers a page carries is not something the layout can know:
    the taxonomy tree builds a photo editor inside a modal it creates after load, so a value
    declared only by the view that owns a controller would be missing exactly where it is needed.
  - `app/javascript/i18n.js` is the only lookup. A missing key returns the key and warns rather
    than rendering English, interpolation is named and a missing value leaves its placeholder
    visible, and a controller never assembles a key from a value — so a value that travels in a URL
    cannot become a lookup that raises.
  - **A plural is the locale's choice, and this is the one genuinely new rule.** The blob is
    rendered once per page while the count is only known when a controller asks, so a pluralized
    key travels as its whole `{one:, other:}` hash and `t()` picks the form with `Intl.PluralRules`
    for the locale the blob names. The words are still the locale file's; only the choice among
    them moved, and a controller cannot express a `count === 1` because there is no way to write
    one. A third language with a richer plural rule needs no change here.
  - **A record-level error's subject is asked for, not derived.** Both editors hold a `model_param`
    (`scene_element`), which is a value — it also names the form field they post — so humanizing it
    in the browser would have put English in a Spanish page. `record_subject.*` holds one whole
    phrase per record type, for the same reason `shared.error_summary.heading` does: English
    supplies "the" in the phrase and Spanish has to.
  - Where a sentence named another sentence's word, it interpolates the other key rather than
    duplicating it: the photo editor's "then choose %{action}" carries the button's own label, and
    a sentence that mentions moving up or down is two keys rather than one frame with a spliced
    word, because `data-modal-form-direction` is a value.
  - `shared.record_error`, `shared.record_message`, and two status sentences are now shared between
    the two editors rather than duplicated, so a rejected save reads the same whichever editor
    refused it. The taxonomy tree's own wording for that heading changed with it.
  - Three enforcement gaps are closed, each covering what the others cannot see and each verified
    to fail when its own class of regression is reintroduced:
    `test/models/client_strings_test.rb` reads every `t()` call out of `app/javascript` and asserts
    it **both ways** — every key a controller reads is a key the server sends, and every key the
    server sends is one a controller reads, so a translation cannot quietly become unreachable;
    `test/javascript/no_client_string_literals_test.js` fails when a quoted string that reads as
    prose appears in `app/javascript` (a class list, an attribute name, a MIME type, and a
    `KeyboardEvent.key` value are names, not sentences); and
    `test/controllers/spanish_chrome_test.rb` asserts the negative a positive assertion cannot,
    that a Spanish **response body** contains none of the English sentences the locale files
    define. `test/system/spanish_client_strings_test.rb` then drives the same three editors in a
    real browser, because the words a controller prints were never in the response for a request
    test to read.
- **[fixed]** **"Type 1 more characters to search."** The search dropdown's shortfall message is a
  plural now, so the same `count` that said "characters" after one character says "character". The
  bug is what the i18n change existed to remove: the sentence was assembled in the controller, so
  no locale could choose a different form.
- **[changed]** **The last three untranslated views are translated, and the search surface's own
  labels with them.** `searches/show`, `searches/_commands`, and `searches/_scope_field` carried about
  25 English literals; every user-facing string on the search surface now comes from `searches.*`, which
  completes the server-rendered half of the internationalization work (0 of 100 views left). The strings
  that live in value objects rather than in a view moved with them, and each is resolved at read time
  rather than held in a constant, because a constant that called `t()` would be resolved once in
  whichever locale loaded the class first:
  - `Search::Scope::Option` no longer holds a label at all. Its label key **is** its own `value`, so
    `searches.scopes.characters` is `searches.scopes.<the query parameter>` and the dropdown, the note
    above the form, and the JSON answer's `scope_label` are one lookup apart — while the value in the
    URL stays `characters`, so a Spanish link to `?scope=characters` keeps working.
  - `Search::Kinds` holds the twelve bare kinds and the eight taxonomy compounds as keys, keyed by the
    `kind`/`taxonomy` **pair** the document carries. "Character tag" was composed as
    `"#{taxonomy} #{kind.downcase}"`, which is a word order a locale does not get to choose; the
    Spanish badge is now "Etiqueta de personaje", its own key. A kind or taxonomy this version does not
    know answers with its own value rather than with `humanize`, which was English chrome.
  - `Search::Commands`' destinations are named in the reader's language, and the typed text is matched
    against that same translated title — someone typing «personajes» is matched against «Personajes», so
    the thing on screen is the thing searched. A command's `id` stays a value, because it is what the
    dropdown marks the active option with. The one command whose subtitle is chrome rather than data
    ("Open universe") translates it at the call site.
  - `Search::Scope` and `Search::Query` translate each dropped value where they drop it, so the
    controller's `to_sentence` joins them in the reader's language instead of with English connectors.
  - The results page no longer prints `Search::UnavailableBackend::REASON` as its paragraph. That
    constant is the operator's sentence for a log line and a reindex report, and printing it under a
    heading this slice had just translated put English in a Spanish page; the page says the same thing
    with `searches.unavailable_reason` instead, and the two name the same environment variable and the
    same command.
  - The results page's empty answer no longer downcases the scope label. "Nothing in *This universe*
    matched" needed a lowercased label, and a lowercased label is a word order the locale does not get
    to choose; it is two sentences now, one carrying the scope as its subject and one doing the
    advising, with and without the platform hint depending on whether a universe is in scope.
  - `test/controllers/searches_locale_test.rb` holds the rendered page in Spanish;
    `test/models/search/{scope,query,commands,kinds}_test.rb` hold the four value objects, and
    `SearchTestBackend` grew a `total:` so a truncated result set's copy is covered rather than
    assumed.
- **[changed]** **A record's label and a search document's title are now two different things, and the
  reason is written down.** `Event#display_string` and `Ownership#display_string` are their models'
  `searchable title:`, so a document holds the string and one index serves every reader. Both now
  resolve through `I18n.with_locale(AppLocale::DEFAULT)`, and a new `#display_label` on each is the
  same ladder in the reader's language — so every view, helper, and serialized field reads
  `display_label`, and a Spanish request can no longer write Spanish chrome into the index. In the
  default locale the two are the same string, which is what makes the stored one safe, and
  `EventTest`/`OwnershipTest` hold the *stored* wording explicitly: changing `en.yml` is an
  index-content change and `bin/rails search:reindex` is what makes an existing index agree. Nothing
  has to be reindexed **now**: the stored strings are byte-for-byte the ones already in the index
  (`"X owns Y"`, `"before X"`, `"Event #12"`), and only the code producing them changed.
  Consequences worth stating:
  - `Relation` needs no second form. Its fallback is `A → B` — the neutral pair its list row already
    draws — so it has no `display_label` at all, and `ApplicationHelper#record_label` is the one place
    that order is written: `display_label`, then `display_string`, then `name`. Five shared partials
    (`_row_actions`, `_record_details`, `_tagged_record_list`, `record_details_link`, and the row-action
    confirmations) read that helper instead of repeating the fallback chain.
  - **A search result row still shows the stored document title**, so an Ownership with no name reads
    "Hannah owns Heirloom" in the results page of a Spanish reader. That is a decision, not a gap: the
    alternatives are a document that changes with the locale of whoever caused the write, an index
    extension for one sentence, or a record that cannot be found by its only identifier. The three
    options and the trade are recorded in `docs/features/search.md`.
  - `Event` was never the case the docs described: it indexes `name`, not its own label, so its
    `"before X"` phrases never reached the index. They were still chrome on every surface that shows an
    event — the Events list, the Scene's event picker, the Timeline popover, and the three temporal
    selects — and they moved to `events.display_label.*` together. `timeline.popover.before/after/
    simultaneous` and `timeline.event_placeholder` were the same English strings under a second owner
    and are deleted; the popover reads the Event's own keys, so "before" has one home.
- **[fixed]** The **Relations and Ownerships rows** built their delete confirmation's record name as an
  English frame — `relation_name = "#{relation.character1.name} and #{relation.character2.name}"` —
  which the Universe Bible slice translated around but not in. Both are `relations.endpoints` and
  `ownerships.endpoints` now, so the row's confirmation reads "Character one y Character two" in Spanish.
- **[docs]** `docs/features/i18n.md` records the decision this slice settled: a search document's title
  is a record's label **in the default locale** while a view resolves `#display_label` in the reader's
  language, why `Relation` needs no second form, and what a change to the stored wording costs. Its
  naming rules gain the two this surface showed: a sentence is not a frame, so a scope label is never
  spliced into one and lowercased; and a **search result badge** is its own surface and owns
  `searches.kinds.*`, where the Scenes tab strip reads the workspace's own title. The "Known gap"
  section now names only the four Stimulus controllers, since the record-label gap is decided and points
  at `features/search.md`; `features/search.md` gains a ninth rule (a label a reader sees is translated
  at read time, a value they act on is not) and the new
  [result-row section](features/search.md#a-result-row-shows-the-stored-document-title).
  `docs/backlog.md`'s internationalization item re-measures the remainder — **0 of 100 views**, ~51
  client-side strings, and the two shared `errors.add` messages — and the slice 27.5 entry is deleted;
  the remaining numbers were not renumbered.

- **[fixed]** A **dismiss control clicked while a modal is still fading in is no longer dropped**, in
  both shared editors. Every modal offers **Cancel**, a `btn-close` button, and Escape or a backdrop
  click, and all four resolve to the one Bootstrap instance the editor owns; `hide()` returns without
  doing anything while that instance is still transitioning in, so a dismiss landing in the opening
  transition left the dialog open and the control looking dead until a second attempt — one attempt
  late, and the first gave the reader nothing. `modal_form_controller.js` and
  `taxonomy_tree_controller.js` now wrap their own instance's `hide()` and re-issue a remembered intent
  on `shown.bs.modal`, before any focus is claimed, which is the same care the focus race on a
  rejected save already got. The flat-list editor also reads "already open" from `hidden.bs.modal`, so
  the window is only opened when `show()` will really show the dialog and a deferred dismiss can never
  be stranded. Known quirk 61, recorded while fixing quirk 47 and listed under the i18n slice that had
  to be delivered before 27.4, is fixed ahead of that slice; the taxonomy tree editor had the identical
  race on its own instance and the recorded finding did not name it. Four browser cases cover what
  only a browser can show — a **Cancel** and an Escape delivered in the same task as the open, the
  same for the tree editor, and the row-to-row editor journey the defect had blocked — and ten
  `bun test` cases cover the deferral in each controller.
- **[fixed]** A **Relation or Ownership can now be named**, and a stored in-world time survives an
  edit. Three silent contract drifts on the record/editor boundary, recorded as known quirk 30, are
  fixed together:
  - `Relation` and `Ownership` both carry an optional `name` that `display_string` and the composite
    slug prefer when set, but neither controller permitted it, neither modal had a Name field, and
    neither `*_fields_json` serialized it — so a name that arrived from `db/data` or a console could
    not be changed, renamed, or cleared through the interface. `:name` is now permitted, both editors
    carry an optional Name field with a hint saying so, and both serializers emit `name` so the row's
    editor is prefilled and a rejected entry keeps what was typed.
  - The in-world datetime serializers formatted with `%Y-%m-%dT%H:%M`, so opening an editor on a
    record whose stored time had a non-zero second and saving it again rewrote that column to zero
    seconds. `ApplicationHelper::DATETIME_LOCAL_FORMAT` (`%Y-%m-%dT%H:%M:%S`) is now the one format
    every editor value is built from, in `modal_fields.rb` and `scenes_helper.rb` alike, and every
    `datetime-local` control for those values carries `step: 1` — a control whose step is a whole
    minute cannot hold a second even when the value has one. Display formatting (`in_world_range`,
    the timeline, `scene_in_world_time`) is unchanged and stays minute-precision.
  - `RelationsController` and `OwnershipsController` redirected on PATCH and DELETE with Rails'
    default 302, against the documented `status: :see_other` for non-GET verbs in the HTML flow.
    Both now send 303; `create` is a POST, so its 302 is correct and stays.
  Making `name` writable exposed what clearing it did: `HasSlug#set_slug` resolves a blank or
  unslugifiable name to a random hex, so un-naming a Relation replaced its address with an arbitrary
  one and discarded the composite slug its demo-data references depend on. The new `OptionalName`
  concern gives both models one home for the rule — a blank name is stored as NULL, and a name with no
  slug of its own does not re-address the record. Renaming still renames.
- **[docs]** `docs/features/i18n.md` records the three rules this surface settled rather than leaving
  them in the diff: that **a determiner a language agrees in gender is its own interpolation**
  beside the noun, so `shared.detail_section.empty_title` takes `determiner:` as well as `label:`;
  that **a link inside a sentence is one `_html` key with the link as the interpolation** while the
  link's own text stays a key of its own; and that **a value object which is not a view resolves keys
  with `I18n.t`** — `SectionPaths#ungrouped_label`, `SceneFilter`'s discarded values (translated where
  they are dropped, so `to_sentence` joins them in the reader's language rather than with English
  connectors), and `Scene`'s `errors.add` messages, each starting lowercase because it is the tail of
  `errors.format`. The constant-holds-a-key rule now names `SceneElementsHelper` beside `ModalFields`,
  with the point that its descriptions stay keyed by the `kind` **value** because that is what the
  browser matches on. `docs/backlog.md`'s internationalization item carries re-measured counts
  (**3 of 100 views** — the three `searches/*` — and about 25 distinct strings, down from 21 and
  about 132), the two new general slice rules, and the slice 27.4 entry is deleted; the remaining
  numbers were not renumbered.
- **[docs]** **Known quirk 61** records that a dismiss control clicked while a modal is still fading in
  is silently dropped: **Cancel**, `btn-close`, Escape, and a backdrop click all resolve to the one
  Bootstrap instance `modal_form_controller.js` owns, and `hide()` returns while that instance is still
  transitioning in, so the first attempt does nothing and only the second closes the modal. Measured
  with Bootstrap 5.3.8 while fixing quirk 47; it reaches every modal workspace and is listed under the
  backlog slice that must be delivered before 27.4. It is recorded rather than fixed here because it is
  the shared editor's own pre-existing defect, not part of that slice. The claim that modals cannot be
  dismissed at all, which an earlier draft of this work repeated, is corrected: the modal does close,
  one attempt late.
- **[fixed]** The **Event editor** no longer offers the event being edited as one of its own
  `Happens before` / `Happens after` / `Same time as` references. `EventsController#index` sends every
  universe event because one modal form serves every row and a single server render cannot know which
  row is about to be edited, so the browser offered a choice `Event#cannot_reference_self` and the
  `events_*_event_not_self` check constraints always refuse. The three selects now declare
  `data-modal-form-exclude-self`, `shared/_row_actions` gives each row's trigger the
  `data-modal-form-record-id` that identifies it, and `modal_form_controller.js` detaches that one
  `<option>` and re-inserts it before the next row opens — the same shape the taxonomy tree already
  uses to keep a node out of its own `parent_id` select. The create trigger carries no id, so a create
  offers every event. The controller, the locales, and the Event model are otherwise unchanged: the
  model and the database stay the authority, so a hand-built or stale request is still refused.
- **[fixed]** Deleting a **Character, Item, or Location** now says what it deletes. The row menu
  defaults to the short `Delete <name>?` confirmation and Locations is a taxonomy tree whose fallback
  named only the record and its children, so the three surfaces that ADR 0007 has mandated
  consequence sentences for since 2026-09-25 were confirming a deletion that really does cascade —
  descendants, ownerships or relations, and Scene presence links — without naming any of it. Events,
  Scenes, Sections, and the Story and tag pages already rendered theirs. Characters and Items now
  pass `confirm_text` to `shared/_row_actions` and Locations passes a `confirm_message` lambda to the
  shared tree, which are the two channels the other surfaces already used, so the ADR's sentences are
  reproduced unchanged. The copy sits at `characters.delete_confirm`,
  `items.delete_confirm`, and `locations.delete_confirm` beside the workspace that is its only reader,
  in both locales; the record name is the author's own data, so it is interpolated, not translated.
  Request tests read the shipped attribute in `characters_controller_test.rb`, `items_controller_test.rb`,
  `locations_controller_test.rb`, and `universe_bible_locale_test.rb` (Spanish included), and the two
  browser `accept_confirm` blocks in `test/system/modal_json_flow_test.rb` now accept the confirmation
  the row sends.
- **[changed]** The **Scene workspace** now renders in Spanish as well: the story-scoped `scenes/*`
  list, its filter, Scene Details with its Element list and Element editor, the one form `new` and
  `edit` share, the Characters/Items/Locations tabs, both story taxonomies (`section_tags/*`,
  `scene_tags/*`), the Sections workspace's ungrouped block, `ScenesController`'s flash copy, and
  the "Appears in scenes" section on a universe record's own page — **21 of the 100 ERB views** and
  the controllers, helpers, and model labels they read. Three shared sentences stopped being
  duplicated rather than gaining a second home, the same way `shared.form.cancel` did in the
  Universe Bible slice: `sections.eyebrow` and the narrative-position badge are now
  `shared.eyebrow.story`/`shared.eyebrow.scene` and `shared.scene_position_aria` (the two
  Section-scene-list and three list/appearance readers), `events.form.none` became `shared.none`
  because the Scene form's event link needs the same word, and the Scenes tab strip now names its
  three siblings with **their** workspaces' titles (`characters.title`, `items.title`,
  `locations.title`) instead of a second copy of three words. `SectionPaths::UNGROUPED_LABEL` became
  `UNGROUPED_LABEL_KEY` plus a `#ungrouped_label` reader, because a constant that called `t()` would
  be translated once in whichever locale loaded the class first; the label it resolves has **one**
  home (`sections.ungrouped_label`), read by the list badge, the Section selector, the filter, and
  the ungrouped block, while `SceneFilter::UNGROUPED` stays the untranslated `ungrouped` query value.
  `SceneElementsHelper`'s two frozen constants now hold **keys** rather than English labels, because
  the kind descriptions are serialized into the modal and printed by a browser-side controller — so
  they cross the boundary already translated, still keyed by the `kind` value the browser matches on.
  Two sentences the templates had assembled from English fragments (`" — see the"` + link + `". Several
  scenes can depict the same event."`) became one `_html` key each, since fragments cannot be
  reordered; the link's own text stays a key so a translator still knows what it is called. 31
  request cases in `test/controllers/scene_workspace_locale_test.rb` read the rendered page, including
  the values that travel in a form field, an `<option>`, and a URL, which are asserted *not* to be
  translated alongside their labels.
- **[fixed]** Two defects this translation surfaced on the same code path, both about the word a
  locale cannot derive on its own:
  - **A determiner a language agrees in gender cannot be derived from an interpolated noun.**
    `shared.detail_section.empty_title` hardcoded the masculine *"Ningún"*, which reads correctly for
    the six Universe Bible record types and wrongly for the two new ones — *"Ningún sección lleva esta
    etiqueta"*. The key now takes a `determiner` from
    `shared.detail_section.determiners.none_masculine`/`none_feminine` beside its noun, which the eight
    callers state; the two English entries are identical because English has no such agreement.
  - **A model-level `errors.add` message is chrome too.** `Scene`'s five messages were English
    literals read by the Scene editor's error summary, so a rejected save answered in English inside a
    translated page. They are `scenes.errors.*` now, and `activerecord.attributes.scene` names `name`
    as **Title** and `datetime` as **In-world time** so an error agrees with the label above it — which
    is why two English assertions in `scenes_controller_test.rb` now read *"Title can't be blank"* and
    *"In-world time is not a valid date and time"*.
  A third question this raised was **not** a defect: `se ha <participio>` is the compound verbal form,
  so `scenes.flash` keeps the masculine participle its sibling workspaces' confirmations already use
  rather than the feminine one the subject's gender would suggest.
- **[changed]** The **Universe Bible workspaces** now render in Spanish as well: `characters/*`,
  `locations/*`, `events/*`, `items/*`, `relations/*`, `ownerships/*`, the six universe-level `*_tags`
  indexes and their `show` pages, the modal editors those lists open, and the flash confirmations of
  the two workspaces that use the HTML redirect flow. The six taxonomy pages now read the *same*
  `tags.types.<type>` copy the taxonomy workspace already used rather than a second hand-maintained
  list of the same sentences, so a page and its translations cannot drift apart, and each
  `record_label`/`all_label`/`records_title`/`unused_description` sits beside the name it belongs to.
  Three strings were not repeated per workspace because one home already owns them: the
  `Universe Bible` eyebrow is the left sidebar's own section heading and is read from `sidebar.*`, the
  count labels resolve the **root** record-type nouns with a `count:`, and `Cancel`/`Close` are one
  `shared.form` pair — which let the three already-delivered `form.cancel` keys
  (`universes`, `stories`, `memberships`) be removed rather than left as a second, third, and fourth
  home for the same word. `Relations` and `Ownerships` also gained the error-summary sentences their
  re-render path needed, and the row menu's `label` is now the record type's own name rather than an
  English literal. 29 request cases in `test/controllers/universe_bible_locale_test.rb` read the
  rendered page — including the values that travel in a form field, an `<option>`, and a URL, which
  are asserted *not* to be translated alongside their labels.
- **[changed]** The modal editors' field labels are translated where they are **produced**, not where
  they are printed. `ModalFields` serialized its descriptors into the taxonomy tree's
  `data-taxonomy-tree-modal-fields-value`, and a modal the *browser* builds from that JSON printed an
  English label in a Spanish page. The descriptors now carry `label_key:` and
  `ModalFields#modal_field` resolves it per request, which is the rule the i18n document states for
  every other constant: `PHOTO_FIELD` is frozen, so a `t()` inside it would have been resolved once,
  in whatever locale loaded the class first, and every later request would have rendered that one
  language. The key is dropped on the way out — it is how the label is found, not part of the
  contract, and shipping it in the serialized JSON would publish a key nothing renders. This also
  fixes the Sections tree, which had been reading the same English descriptors. Separately,
  `TagsHelper::CONTENT_WORKSPACE_TABS` stores a route helper's **name** rather than a lambda: a
  `freeze`d constant's lambdas capture the module, which has no route helpers, so the first attempt
  raised `undefined local variable or method 'universe_characters_path' for module TagsHelper` on
  every Universe Bible page. `shared/_row_actions` also had two hardcoded `Delete` labels while the
  taxonomy node beside it already used `shared.row_actions.delete`, and
  `shared/_menu_tag_content_tabs` was building its accessible name from `tag_type.titleize` — an
  English accident of the class name where the record type's own noun was what a reader needed.
- **[fixed]** Three Spanish sentences this surface exposed were ungrammatical in **both** languages, and
  both fixes are the same rule. `shared.error_summary.heading` ends in `"… prevented this %{subject} …"`
  in English, so an English `subject` is a bare noun; the Spanish sentence has no determiner to
  supply one and the Spanish subject was a bare noun too, which rendered *"2 errores impidieron
  guardar este relación"*. The determiner now belongs to the sentence: the Spanish heading carries
  none, and each workspace's `errors.subject` is the whole phrase (`esta relación`, `este acceso`,
  `access grant` in English). And `shared.detail_section.empty_title` took a label resolved with
  `count: 2` while the verb wanted one noun, giving *"No characters carry this tag"* and *"Ningún
  personajes lleva esta etiqueta"*; the label is now resolved at `count: 1` and the English reads
  *"No character carries this tag"*. `section_tags/show` and `scene_tags/show` still hardcode the
  old plural wording and are named in the Scene-workspace slice that owns them.
- **[fixed]** `config/locales/es.yml` was missing `errors.messages.required`, which Rails defines in
  English only, so a Spanish page that rejected a **missing** `belongs_to` — a Relation or Ownership
  submitted without one of its two records — raised `I18n::MissingTranslationData` while its *other*
  messages rendered correctly. It is the one message Rails' subset reaches that was not there, and
  `TranslationsTest`'s Rails-key check now covers it.
- **[fixed]** A `blank:` state that cannot be reached is a translation nothing renders, and it is worse
  than a missing one because a reviewer cannot tell it apart from a real state. Two were removed
  rather than translated: `events.show.facts.title_blank`, because the value is
  `title.presence || display_string` and `display_string` always answers (at worst `"Event #12"`), and
  `tags.show.color_blank`, because `bgcolor` is `NOT NULL` with a default. A Relation or Ownership
  error also stopped reading *"Character2 must exist"*, which was Rails humanizing a column name;
  `activerecord.attributes.relation` names it `Character 2` in both locales.
- **[docs]** `docs/features/i18n.md` records the four rules this surface settled rather than leaving
  them in the diff: why a frozen constant cannot hold a route-helper lambda, why `label_key` is
  dropped from the serialized descriptor, that **a sentence decides its own determiner** while **a slot
  that takes one noun takes the singular**, and that a `form_with scope:` modal has no model to read
  `human_attribute_name` from and must name its own labels while the `activerecord.attributes` entry
  is still required for its error messages. Its Known gap now also records the one model-level label a
  translation cannot close: `Event#`, `Relation#`, and `Ownership#display_string` are their models'
  `searchable title:`, so the string is stored in a **language-independent** search index and read
  back into a result row — translating them in the model would put one locale's chrome in that index
  and show it to a reader in another language. The decision to make is how a view resolves a
  translated label while the index keeps the stored one, which is named in the search slice.
  `docs/backlog.md`'s internationalization item carries re-measured counts (**21 of 100 views**, about
  132 distinct strings, down from 64 and about 440), the two new general slice rules, the correction
  that the slice's own text named the wrong controllers for the flash strings, and — at the owner's
  direction — a slice that must be delivered **before** the Scene workspace for the three open defects
  this translation surfaced: the Character/Item/Location delete confirmations, the Event temporal
  reference selector, and the Relation/Ownership parameter and datetime contract drift.

- **[changed]** The residual duplication the heading-ownership test cannot see is removed — the same
  fact stated under two different headings, which is the case a heading test structurally cannot
  catch. It was found by measuring repeated runs across the living documents rather than by reading,
  and the largest instance was that **routes were documented twice**: `architecture.md`'s "Routing &
  URL generation (the sharp edges)" and `conventions.md`'s "Routes" each carried the universe scope,
  the story nesting, the named-key rule, and the workspace URLs. `conventions.md` now owns route
  conventions, and `architecture.md` keeps only what happens *inside a request* — `universe_slug` being
  filled from recall, `Universe#to_param`, and a foreign `story_id` raising 404.
- **[changed]** The `db/data` guidance in `development.md` and `conventions.md` were a third and
  fourth statement of the same rules. `data_model.md` owns the layout, the registry, and the loader's
  validation; `development.md` owns the command workflow; and `conventions.md` keeps only the rule a
  model author needs — a new persisted model means a YAML file in every registered universe directory
  **and** a registry entry, in the same change.
- **[changed]** `docs/development.md`'s "Scene delivery (complete)" no longer narrates what each
  delivery slice added. That is history, the dated entries in `CHANGELOG.md` already hold it, and a
  planned slice number is not a durable reference. The section now points at `features/scenes.md` for
  the confirmed defaults and at the changelog for the order, keeping only the fact that the
  Scene-owned tables shipped as their own create migrations.
- **[changed]** The documentation is reorganized around **one fact, one home**, and each feature now
  has a single document that owns its rules. `docs/universe_maker_conventions.md` is renamed
  `docs/conventions.md` and keeps only the cross-cutting code patterns, and a new `docs/features/`
  directory holds one document per feature: `scenes`, `tags`, `search`, `navigation`, `photos`,
  `events`, `i18n`, and `settings`. The reorganization was driven by duplication that had already
  rotted: the Scene domain was documented in **four** documents at once (`conventions.md`,
  `architecture.md`, `data_model.md`, `visual_design.md`, roughly 760 lines in total), the list-row
  shape in three, record details pages in three, the navbar and both sidebars in three, photos in
  four, global search in three, and soft delete in three. Every defect found on 2026-09-30 was in a
  place where two documents both said something and one went stale, and none was in a topic only one
  document owned. `docs/features/scenes.md` is now the single Scene home, and the "participation is a
  union, never a sum" rule is stated once instead of five times.
- **[changed]** The reference/narrative split is applied. `data_model.md` keeps the schema — tables,
  columns, indexes, constraints, the taxonomy matrix, soft delete, slugs, positions — and no longer
  carries feature behaviour narrative; the Scene writing-model section there is reduced to the two
  facts that are about migrations (the schema-only `scenes` migration, and why an applied migration
  cannot be amended). `visual_design.md` keeps tokens, light/dark, typography, spacing, the shell,
  responsive behavior, accessibility, and the **painted** treatment of a view, and no longer restates
  behaviour rules: its search section is now the painted treatment with the rules and their reasons in
  `features/search.md`, its taxonomy section is the painted shape with the contract in
  `features/tags.md`, and its Scene section is the painted shape with the contract in
  `features/scenes.md`.

- **[fixed]** `TaggedRecordCounts` counted soft-deleted records, so every taxonomy's
  `(N characters)` pill kept a deleted record that was invisible everywhere else. It builds one
  grouped query in **raw SQL**, so the element model's `default_scope` does not apply, and a soft
  delete deliberately keeps both the row and its join-table rows so a restore is complete. The
  element subquery filtered `universe_id`/`story_id` but not `deleted_at`. Verified in the
  development database: soft-deleting a character tagged **Family Nielsen** left the count at 4 while
  the record was correctly hidden everywhere else. The exclusion is now restated in the query, beside
  the scope filter it already carried, and is conditional on the element table actually having a
  `deleted_at` column. The story-scoped taxonomies are covered by the same generated query, and
  `test/models/tagged_record_counts_test.rb` gained three cases: the count drops on a soft delete
  while the join row is kept, a restored record is counted again, and a story-scoped taxonomy
  behaves the same. This is what the Scene delete confirmation's "tag assignments … will be
  permanently removed" promises, and until now it was not true of the count the author sees.

- **[fixed]** Two JSON-only mutation controllers had no format guard, so an HTML request committed the
  record and only then answered `406` — the exact commit-behind-the-error failure ADR 0011 exists to
  prevent. `SectionsController` and `LocationsController` now `include RequiresJsonMutationFormat`
  and declare `before_action :require_json_mutation_format, only: %i[ create update destroy ]` after
  their record lookup, matching the eight controllers that already had it. `LocationsController#destroy`
  was the worse half: it was not even wrapped in `respond_to`, so an HTML `_method=delete` was
  accepted outright and soft-deleted the record. Neither controller has an HTML mutation surface —
  both are mutated only through the taxonomy tree, which sends `Accept: application/json` — so no
  legitimate path is refused. `test/controllers/modal_json_contract_test.rb` gained a case covering
  create and delete for both, verified to fail without the guard.
- **[fixed]** `config/locales/es.yml` carried **two** `errors:` blocks, and a repeated mapping key is
  not an error to Psych: the later value silently replaces the earlier one. The second block, holding
  the Rails `errors.format` / `errors.messages` subset, was discarding the application's own Spanish
  `unavailable_account` and `rate_limited` strings, so those two messages were never translated. The
  blocks are merged under one `errors:` key, and `test/models/translations_test.rb` now walks the
  parsed document for a repeated key at any depth and fails on one.
- **[fixed]** The translation parity test decided which keys the application owns by **namespace**,
  excluding all of `errors`, `datetime`, and `support`. Because this application owns
  `errors.unavailable_account` and `errors.rate_limited` beside Rails' own `errors.messages.*` and
  `errors.format`, those two were exempt from the two-file comparison: a key added to `en.yml` and
  forgotten in `es.yml` would have failed no test. Ownership is now decided **per key**, read from
  the framework's own locale files rather than a hardcoded list, so a Rails upgrade that adds or
  moves a subtree is classified correctly without editing the test. `I18n.exists?` cannot answer
  this question, because the application's own `en.yml` is merged into the `:en` backend and its keys
  answer `true` exactly like Rails' do.

- **[fixed]** `docs/adr/README.md` did not mention `docs/features/`, so the eight feature documents
  were unreachable from the ADR index that 16 of 17 ADRs link to. Its "current documentation" list
  now names all five core documents, the `features/` directory with its eight members, and
  `visual_design.md`, and states the split explicitly: an ADR explains why, the document that owns
  the subject explains what the current system does, and when they disagree the living document is
  right.
- **[fixed]** ADR 0014 (global search) was the only one of seventeen with no
  `## Related documentation` section, although `adr/README.md` and `0000-template.md` both require
  it; its cross-references lived in a header line instead. It now has the standard section and
  points at `features/search.md` as the search subsystem's home.

- **[fixed]** The Scene editor's workspace tabs were documented as two live links and two
  `aria-disabled` placeholders in three places, long after Items and Locations shipped. An assistant
  reading `docs/architecture.md` was told those two tabs had no destination and would not have
  added a link to them, while `docs/conventions.md` and the view itself
  (`app/views/scenes/_workspace_tabs.html.erb`) said all four were live. All three documents now
  state that **Scene Details**, **Characters**, **Items**, and **Locations** are live links, and the
  invariant that a tab is never a link to a route that does not exist is kept intact as its own
  sentence. `docs/adr/0007-story-owned-scenes-and-elements.md` was deliberately **not** changed: its
  status block already records that those routes "remained unrouted until their deliveries added a
  real destination", which is correct history, and an accepted ADR is not rewritten.
- **[fixed]** `docs/architecture.md` cited "former quirk #18" for the sidebar count cache, but quirk
  18 in `docs/delivery_history.md` is about mutation failures in editors; the sidebar-count finding
  is a separate, differently named heading. The link pointed at a heading that does not exist and at
  the wrong finding, so it now names the real target.
- **[fixed]** `docs/conventions.md` said `HasManyTags` enforces the shared universe or
  story scope "for all seven content/tag pairs". There are **eight** (`character`, `event`, `item`,
  `location`, `ownership`, `relation`, `scene`, `section`); it now says eight and points at the tag
  taxonomy matrix in `docs/data_model.md`, which lists all eight.
- **[fixed]** `docs/data_model.md` listed `db/data/star_wars/` as an existing universe directory
  alongside `dark` and `lotr`; only those two exist. `docs/development.md` still shows it, and is left
  as it is, because there it is explicitly annotated `# future universe data`.
- **[fixed]** Removed two dead links to `docs/schema.txt`, a file that does not exist, from
  `docs/data_model.md` and `docs/README.md`. The ownership graph and the per-table reference in
  `docs/data_model.md` already cover what that link promised.
- **[fixed]** `docs/conventions.md` carried its own errata in the body ("Correction of
  an older (wrong) note: **Event does have a `_tag` taxonomy**") and a stale delivery promise ("the
  accepted Scene contract adds the remaining documented Scene actions in later delivery slices",
  long shipped). The Event section now states the taxonomy as current fact, and the delivery sentence
  is gone; what happened when belongs in this changelog, not in a living rule.

- **[docs]** ADR 0007's deletion contract was written against the hard delete and does not describe the
  shipped soft delete. `SoftDeletable` walks only each model's declared `soft_deletes` list and never
  touches a HABTM join table, so a Scene's Scene Tag assignments and Dialogue speaker links, and a
  Character's tag assignments and speaker links, are **retained** — which is what makes a restore
  complete, and is already pinned for speaker links by
  `test/controllers/scene_elements_controller_test.rb` ("speaker links are kept so a restore brings
  them back"). ADR 0007 gains a dated execution note recording the divergence rather than having its
  Decision rewritten, `docs/features/scenes.md` stated the false cascade and now states the real
  contract, and `test/models/scene_test.rb` gains a soft-delete/restore case alongside the existing
  hard-delete one — which used `destroy!` and so proved only the contract that is no longer shipped.
- **[docs]** ADR 0015 claimed "Destroying the record's universe does remove them, because `Photo`
  belongs to it", and no such cascade exists: `Universe` declares no `has_many :photos`, its
  `soft_deletes` omits photos, and `db/schema.rb`'s foreign key has no `on_delete:`, so it is
  `NO ACTION` and would not cascade even on a hard delete. The claim is corrected in place and an
  audit note added, with the reason the cascade was **not** implemented: `photos` has no `deleted_at`
  and `Photo` is not soft-deletable, and a `Photo` can be deliberately shared with
  `HasPhoto#referenced_elsewhere?` already guarding that case. Making photos cascade is a product
  decision with a schema change attached, so it is left as one.

- **[docs]** ADR 0016 re-derived a decision ADR 0013 had already made. Its `users.locale` alternative
  opened with "Rejected for now, for the same reason `users.theme` was" and then repeated ADR 0013's
  three reasons and its "right answer if a preference has to follow an account across devices"
  conclusion verbatim. It now cites ADR 0013 for those reasons and states only what the locale adds:
  that a column would let a queued password reset be written in the reader's own language, and that
  the cookie would take precedence for a signed-out reader. The shared repeated runs between the two
  ADRs fell from three blocks to two, and the two that remain are the deliberate parallel structure
  that expresses "exactly like the theme".
- **[docs]** Two things were checked and deliberately left alone, so they are not "fixed" later.
  ADR 0007 and `features/scenes.md` share repeated wording, which is the intended ADR-explains-why /
  document-explains-what split rather than duplication. And `docs/known_quirks.md` appears to have
  out-of-order item numbers — 55 sits above 5, and 51–53 follow 59 — which is correct: items are
  grouped into severity sections that are each internally ascending, and the numbers are the
  original audit identifiers that are never renumbered or reused.

- **[docs]** Eleven smaller second statements were replaced by a link to the owning section: the
  photo cropper and its `data:` URL transport in `conventions.md`'s JavaScript-controllers list and
  photo-field paragraph; the `PhotoParams` splat and the grouped-tag badge map in the Helpers list;
  the `PHOTO_FIELD` descriptor; the identity card's two-column photo layout in `visual_design.md`; the
  navbar's entry list and the sidebar's three hues in `visual_design.md`; the taxonomy row's overflow
  menu; the hover-reveal accessibility rule in `features/navigation.md`; the "theme belongs to the
  browser, not to `Current`" premise; the `@layers` Timeline rule; the "change to either preference
  loads the whole document" rule; and the amended-migration mechanism, which `data_model.md` now
  points at `development.md` for.
- **[docs]** `conventions.md` stated the identity card's photo layout **twice** — once in "Record
  details pages" and once in the Helpers list — and `visual_design.md` stated it a third time. Only
  the first survives; the other two link to it.
- **[docs]** Verified that this pass lost no content either: every distinctive class name, method
  name, shared partial, task name, and registry constant referenced by the five documents before the
  whole refactor is still referenced after it — 142 tokens, none missing.
- **[docs]** A measurement pass over the living documents now shows five remaining cross-document
  repeats of 14 or more words, down from more than fifteen pairs. All five are single clauses each
  document needs for its own premise — a document that links to another still has to state the rule it
  is applying, and deleting that would leave the cross-reference unreadable. This is the floor, not
  remaining debt.
- **[docs]** Replaced the flat "read these five documents before changing code" list in `AGENTS.md`
  and `docs/README.md` with a subject-to-owner table. The old list named roughly 4000 lines as a
  prerequisite for any non-trivial change, which no reader and no assistant actually follows, so it
  functioned as a table of contents while presenting itself as a reading requirement. The new form
  answers the question a change actually asks — *which document owns this subject* — and states the
  two rules that make the index trustworthy: **one fact, one home**, and **a wrong duplicate is worse
  than a missing fact**, since a confident incorrect paragraph gets acted on while an absent fact
  sends the reader to the code.
- **[docs]** `docs/known_quirks.md` finding 37 tracked the dead `schema.txt` links; that clause is
  removed and the rest of the finding is kept open. Its own `docs/development.md:42-44` line
  reference had also drifted to unrelated prerequisite text, so the finding now names the document
  instead of stale line numbers. The still-open parts are unchanged: absent relation, ownership,
  relation-tag, ownership-tag, and membership fixtures; an advertised but absent
  `docs/images-to-ai/`; and `test/helpers` described as effectively empty when it holds three test
  files.
- **[docs]** `AGENTS.md` and `docs/README.md` now carry a subject-to-owner table that maps each subject
  — the five core documents plus the seven feature documents — to the document that owns it, and both
  state that a feature's rules live in exactly one `docs/features/` document.
- **[docs]** Three cross-references in two ADRs were repointed at their sections' new homes, so the
  reader is not sent to a section that no longer exists: ADR 0015's photo links now point at
  `features/photos.md` and `development.md#testing-record-photos`, and ADR 0007's soft-delete link now
  points only at `data_model.md`. These are navigational cross-references, not decisions, so no ADR
  reasoning was rewritten.
- **[docs]** `docs/development.md`'s `## Photos` heading is renamed `## Testing record photos`, so the
  test workflow keeps its home while the photo contract has one.
- **[docs]** Verified that the reorganization lost no content: every distinctive class name, method
  name, shared partial, and helper referenced by the four documents before the move is still
  referenced after it. `shared/_search_bar` and `TimelineController` were the only two mentions lost,
  and both were restored.

- **[chore]** `docs/adr_audit.md` — the point-in-time audit of all sixteen accepted ADRs against the
  code — was removed once its findings had been acted on, since it duplicated what this entry and the
  two ADR notes now record. It had also made `test/docs_test.rb` fail its index check, because a new
  document has to be listed in `docs/README.md`.

- **[chore]** Added `test/docs_test.rb`, which makes the documentation's own consistency a test
  rather than a convention nobody checks. It fails the suite when a relative Markdown link is dead,
  when a cross-document `#anchor` no longer matches a heading (using GitHub's slug rules), or when a
  section heading is owned by two documents. Each case was verified by deliberately introducing the
  defect and watching the matching test fail. `docs/adr/**` and `docs/delivery_history.md` are exempt
  from the heading-ownership and link checks, because a record of what was decided, or of what used
  to be broken, is allowed to disagree with the code now.
- **[chore]** The heading-ownership test ships with the documentation's existing duplication debt
  listed explicitly, naming both the heading and the documents that currently own it, so the suite
  is green while the debt is paid. The list may only shrink: a document dropping out of an entry
  keeps the suite green, while a **new** document joining one fails it, because the failure this
  test exists to catch is a fact gaining a second owner. The duplicated subjects it currently names
  are **Global search**, **List rows**, **Photos**, **Record details pages**, and **Soft delete**.
- **[chore]** `test/docs_test.rb` now also checks links **out of** historical records
  (`docs/adr/**`, `docs/delivery_history.md`). Exempting them entirely hid three dead anchors that the
  sections' moves created; a historical record is still exempt from the heading-ownership check,
  because a record of what was decided may not be made the second source of a fact, and from the
  index check, because it is not a living document.
- **[chore]** `KNOWN_DUPLICATED_HEADINGS` in `test/docs_test.rb` is now **empty**. The one-fact-one-home
  refactor resolved all five entries — **Global search**, **List rows**, **Photos**, **Record details
  pages**, and **Soft delete** — so the documentation has no known duplicated heading left and a fact
  gaining a second owner again now fails the suite. The two thin pointer sections that caused two of
  those entries were removed rather than renamed: `architecture.md` had nothing true left to say about
  photos, and the empty `Global search` stubs in `architecture.md` and `conventions.md` were folded
  into the sections they actually belong to.


### 2026-09-29

- **[fixed]** The Timeline could draw arrows that contradicted its own layout (known quirk 24, now in
  `docs/delivery_history.md`). `TimelineLayout` layered the events with a cycle-checked graph and then
  threw that graph away, rebuilding `@edges` from the raw `before_event`/`after_event` associations,
  so the drawing was free to disagree with the rows. An event whose dates ordered it after another
  while declaring itself *before* that other was placed on the lower row and drawn with an arrow
  running back up the page; two events naming each other drew an arrow in **both** directions; and an
  event marked simultaneous with another while also declaring a sequence relation to it got a dashed
  and a solid line between the same two nodes on the same row. `@layers` is now the single source of
  the rendered order and `@edges` is read back off it: a sequence edge is emitted only when the two
  events landed on strictly different rows with `from` above `to`, a simultaneous edge only when they
  share a row, and a relation named from both sides draws one arrow instead of two. A refused
  relation is **not** drawn reversed to match the rows — reversing would invent a relation the author
  never declared and hide the conflict — it is simply not drawn. No model validation was added, on
  purpose: a `before_event` that disagrees with approximate dates is legitimate author data, and the
  documented confidence order already says which signal wins. `test/models/timeline_layout_test.rb`
  grew from 4 to 11 cases covering conflicting dates/relations, a mutual-reference cycle, the
  simultaneous-plus-sequence overlap, and a reference outside the layout; direction is asserted
  against the row indices rather than a literal.
- **[fixed]** A Timeline node is now reachable and understandable without a mouse (known quirk 46).
  It rendered only the record's numeric id inside a focusable `<div tabindex="0">` with no role and
  no accessible name, so a screen reader announced a bare number for every event on the page, and its
  popover opened only on hover or focus. The node is a real `<button>` carrying an `aria-label` built
  by the new `TimelineHelper#event_node_aria_label` from the same `event_popover_title` the popover
  header uses, so the label and the popover cannot describe different events; the UA button chrome is
  reset in `_timeline.scss` so the node keeps its 40px circle and the author's tag colors, with a
  `:focus-visible` outline added now that it is genuinely focusable. The popover trigger became
  `hover focus click`, because a control meant to be operated needs a click path and a touch pointer
  never hovers. Covered by four new request cases and a new `test/system/timeline_test.rb`, which
  tabs forward from the preceding control, asserts focus actually lands on the node, and checks the
  popover opens on both focus and click.
- **[docs]** The docs described a Timeline pan/zoom interaction that has never existed: it was claimed
  from the feature's first commit (`fef94d1`) while `timeline_controller.js` only ever drew edges
  and popovers. `docs/architecture.md` and `docs/universe_maker_conventions.md` now describe the
  Timeline as the static layered view it is, and the pan/zoom feature itself is recorded as pending
  work in `docs/backlog.md` rather than left as a false claim.
- **[fixed]** The browser suite is green again: four stale assertions in
  `test/system/tag_improvements_test.rb` and `test/system/taxonomy_tree_test.rb` were red before any
  new work started (known quirk 60, now in `docs/delivery_history.md`). All four were test-side, so
  no application code changed. The workspace menu-tag tab is asserted with the `from=workspace` link
  it actually renders, and the test then follows the taxonomy tree's **Details** link for the same
  tag to cover the canonical path too. The four `find("button[aria-expanded='false']")` sites are
  scoped to `li[data-node-id] > .taxonomy-row` rather than the bare node, because a tag with
  children nests the child's own collapsed row menu inside the parent and the old scope matched two
  toggles. The page-header count badge is asserted against `universe.character_tags.count` and its
  `aria-label` instead of a literal, and what it counts is now stated in the conventions: every tag
  in the taxonomy, nested children included, which is why a create makes the badge go up.
- **[changed]** The Universe and Story workspaces now render in Spanish as well: `universes/*`
  (index, show, new, edit, `_form`, `_universe`), `stories/*`, `memberships/*`,
  `sections/{index,show}`, `tags/index` (the taxonomy workspace), `timeline/index`, and the
  Universes, Stories, and Memberships controller flash and confirmation messages. Keys are grouped
  by the surface that owns them (`universes.*`, `stories.*`, `memberships.*`, `sections.*`,
  `tags.*`, `timeline.*`). Notable decisions:
  - **A constant holds a key, not copy.** `TagsHelper`'s `UNIVERSE_TAG_METADATA` /
    `STORY_TAG_METADATA` now store `title_key:`/`description_key:`/… and `tag_workspace_base`
    resolves them for the request's locale. A constant that called `t()` at class-load time would
    have been built once, in whichever locale loaded the class first, and every later request would
    have rendered that one language. The scene taxonomy's per-tag delete confirmation is stored as a
    key and wrapped in a lambda at read time, because the tree calls it once per tag. The
    now-redundant `TAG_LABELS` constant is gone; the tab label is the same
    `tags.types.<type>.title` the workspace copy uses, so the two cannot drift.
  - **A URL, a query value, and a stored value stay untranslated.** `read`/`write`/`admin` still
    travel in the membership form field and are still stored verbatim; only the label beside them
    moved into `memberships.access_levels.*`. `UniverseMembership::ACCESS_LEVELS.keys.map { titleize }`
    appeared in three places and is now one helper, `membership_access_level_options`.
  - **A `form.submit` label is named rather than inherited.** Rails' default comes from
    `helpers.submit.*`, which is English only, so the Universe and Story forms pass their own
    labels (`Crear universo` / `Actualizar universo`, `Crear historia` / `Actualizar historia`).
    The same gap is closed for attribute names: `activerecord.attributes.{universe,story,
    universe_membership}.*` are defined in both locale files, so a Spanish form reads "Nombre"
    beside a Spanish validation message instead of "Name no puede estar en blanco".
  - **The three hand-rolled error blocks now render `shared/error_summary`.** The Universe form,
    the Story form, and the Members page each had their own `pluralize(errors.count, "error")`
    heading, which English-only `pluralize` made untranslatable. The Members page therefore reads
    "1 error impidió guardar este acceso:" rather than the old "1 error prevented access from being
    saved", and `test/system/membership_access_test.rb` was updated to the shared sentence.
  - **A sentence is written per language, not assembled around an interpolation.**
    "These records are shared by every story in X" became "Every story in X shares these records"
    / "Todas las historias de X comparten estos registros", because the English frame cannot be
    translated by substituting a name into it.
  - **Author data is still not translated**, and the tests say so: a universe name, a story
    description, and a tag name appear untranslated inside Spanish sentences throughout
    `test/controllers/workspace_locale_test.rb`.
  - **The four Stimulus controllers still hardcode their own English.** The taxonomy editor's
    built modal, the photo cropper, and the timeline popover trigger remain partly English on a
    Spanish page; that gap is the client-side slice's.
- **[changed]** The Sections workspace, the taxonomy workspace, and the Timeline read their copy
  from the locale too: the "Add section" action and the per-section delete confirmation that
  announces what happens to child sections and linked scenes, the per-taxonomy workspace copy, and
  the Timeline's per-event popover labels and relationship phrases in
  `TimelineHelper#event_popover_title`/`#event_popover_content`. The "before X" / "after X" /
  "same time as X" phrases are whole translated sentences with the related Event interpolated, so
  their word order can differ by language, and an Event with no title of its own falls back to a
  translated "Event #N" whose number is the record's id.
- **[added]** The application can now be read in Spanish, and the language is a browser-owned
  preference chosen on the settings page. `AppLocale` (`app/models/app_locale.rb`) follows exactly the
  contract `AppTheme` uses: two known names, English as the default, one signed cookie
  (`um_locale`), and a `normalize` on every read, so a forged or hand-edited cookie can only ever
  select a known locale. `ApplicationController#switch_locale` is an `around_action` that sets
  `I18n.locale` from it before any action runs, so a redirect's flash is already translated, and
  `I18n.with_locale` stops one request leaking its language onto the next request served by the same
  thread. The layout renders `<html lang>` from the same value, so the first paint is in the right
  language for a screen reader and for the browser's own hyphenation. Language is a second
  **section** of the existing settings page — `/settings?section=language` — rather than a second
  route, matching the query-parameter tab shape ADR 0013 already describes. Each option is labelled
  in its own language, so a reader who cannot read the current one can still find theirs, and the
  confirmation is written in the language that was just chosen. Both preferences are written by the
  same `PATCH` and validated independently, so a request that refuses one does not silently apply the
  other. See [ADR 0016](adr/0016-internationalization-and-browser-locale.md).
- **[added]** Every "main" record and tag can now carry one optional photo: universes, stories,
  sections, scenes, characters, locations, items, events, relations, ownerships, and all eight tag
  models. The image lives in its own `Photo` model (`app/models/photo.rb`) with one Active Storage
  attachment, and each of those eighteen tables gained a nullable, indexed `photo_id` through a
  shared `HasPhoto` concern — a record without a photo is completely normal, and no controller
  creates one. On a details page the square shows in the left part of the surface card with the
  identity beside it; a record without one renders exactly what it rendered before, because both
  branches share `shared/_record_details_identity`.
  A photo is always square. `photo_crop_controller.js` is a dependency-free canvas cropper that
  opens the chosen image in a square the author can drag, move with the arrow keys, or nudge with
  four real buttons, and confirms it as a `data:` URL in one ordinary form field — so the same
  control serves the JSON modals, the taxonomy editor's DOM-built modal, and the plain full-page
  forms without any of them changing how it submits. The server is still the authority:
  `PhotoProcessing` crops and resizes to 300×300 again, re-encodes as JPEG, and strips metadata, so
  the original upload is never stored, and the stored bytes are an image this application produced.
  Submitted bytes are checked against a content-signature allowlist (JPEG/PNG/GIF/WebP) and a size
  bound before an image library sees them, so a client that labels an SVG as `image/png` is refused.
  The request carries a cropped square or a remove flag, never a photo id, which makes a
  cross-universe assignment unreachable from the interface; a photo must still belong to the
  record's own universe, and one is destroyed only after the replacing transaction commits and only
  while nothing else still refers to it. A read-only member and a guest are offered no cropper at
  all. See [ADR 0015](adr/0015-record-photos.md).
- **[changed]** Application chrome now lives behind `t("dotted.key")` in `config/locales/en.yml`,
  with a Spanish `config/locales/es.yml` mirroring it. The application shell, the top bar, both
  sidebars, the shared partials (page header, empty state, row actions, record details, photo, flash,
  error summary, search bar, taxonomy tree and node, the detail and tab strips), the sign-in and
  password pages, the settings page, the password-reset mailer, the PWA manifest, `AppTheme`'s theme
  names and descriptions, and the sign-in, password-reset, and account-refusal controller messages
  are translated. Keys are grouped by the surface that owns the string rather than kept in one flat
  list. **Author-entered data is not translated**: record names, descriptions, tag names, and universe
  and story names stay exactly as their author wrote them. The six `section_*` keys that sat in
  `en.yml` and were read by nothing are gone.
- **[changed]** A missing translation is now a test failure rather than a silent English string on a
  Spanish page. `config.i18n.raise_on_missing_translations` is on in the test environment, and
  `test/models/translations_test.rb` compares the two locale files' key sets, interpolation
  placeholders, and plural forms, so a key added to one file and forgotten in the other fails the
  suite. It also checks that the hand-maintained Spanish subset of Rails' own strings
  (`errors.format`, `errors.messages.*`, `datetime.distance_in_words.*`, `support.array.*`, which Rails
  ships in English only) mirrors a key Rails really defines, so that block cannot rot into translating
  something the framework never asks for; and that no translation uses `locale`, `default`, `scope`, or
  `raise` as an interpolation name, because those are reserved I18n options — `t(key, locale:
  "Español")` asks I18n to translate *in* a locale called Español and raises `I18n::InvalidLocale`
  rather than interpolating anything.
- **[changed]** A workspace's count label is now an I18n key rather than an English noun, so the
  plural comes from the locale instead of from an appended "s". The record-type nouns live at the root
  of the locale files, which is why the fifty-odd existing `count_label: "character"` and
  `details_count_label: "scene"` call sites read as they did and needed no change;
  `ApplicationHelper#count_with_label` resolves them with a `count:`. A sidebar count is announced as
  the record type, a separate value from the visible label, so a link reading "Ownerships" is
  announced as "ownerships".
- **[changed]** On a tag page reached from a workspace menu tab, the tab strip now sits between the
  page header and the tag's identity card instead of below the card, so the navigation reads as one
  piece the way it does on every other workspace page. `shared/_record_details` takes an optional
  block rendered in that gap; the four menu tag pages pass their existing
  `shared/_menu_tag_content_tabs` render to it, and every other details page is unchanged. A tag
  opened from the taxonomy tree still has no tab strip and keeps the card directly under its
  header. Request and browser tests assert the block order in both cases.
- **[changed]** Non-taggable grouping tags now show each direct child tag with its own assigned
  records instead of flattening descendant results; the include-descendants checkbox remains on
  taggable tags. Child records and their other tag badges are batch-loaded. Workspace menu-tag links
  carry `from=workspace`, keeping the related tabs on tag details pages; taxonomy Details links
  remain canonical and do not show those tabs. Pinned Character tags are also present on Relations.
- **[fixed]** Two universes whose names slugify alike no longer fail with a `500`. A universe's slug
  is its public address (`/u/<slug>`) and is global, so `HasSlug` deriving it from the name made
  two names a collision — as did a name that happened to derive an address another universe already
  held. `universes.slug` carries a partial unique index but `Universe` validated nothing about it,
  so `UniversesController#create`/`#update` let the index raise `ActiveRecord::RecordNotUnique` out
  of an ordinary save. `Universe` now validates `slug` uniqueness with the index's own
  `deleted_at IS NULL` condition, the way `Story` already did, so a taken address is a `422` field
  error: it renders in the shared error summary for HTML and comes back as the documented error hash
  for JSON. The universe form gained an optional **Address slug** field so the collision is
  answerable without renaming the world; it renders blank on both forms, because a filled field wins
  for that save while a blank one leaves `HasSlug` to derive the address from the name. A blank slug
  is dropped in `universe_params` rather than assigned, because forwarding a cleared slug would make
  the callback regenerate the address from the name on an *unrelated* save — ticking **Private
  universe** would republish the universe under a new address and invalidate every path stored below
  it. Prefilling the field was rejected for the mirror-image reason: the callback replaces the value
  on a rename, so the form would have shown an address it was not going to use. The new field and
  its `Slug has already been taken` message are translated in both locales, and
  `errors.messages.taken` is now part of the hand-maintained Spanish subset of Rails' own strings.
  Model, request, locale, and browser tests cover the collision, the disambiguation, the unrelated
  save that must not republish the universe, and a soft-deleted universe releasing its address. The
  entry moved from `docs/known_quirks.md` to `docs/delivery_history.md`.
- **[fixed]** Signing in no longer leaves the visitor on the sign-in page. A wrong password sends
  the browser back to that same form, and the referer of that reload is the sign-in page (or the
  sign-in endpoint) itself; that URL was being remembered as the post-login destination, so the
  *next* correct password redirected straight back to the form. The account was authenticated the
  whole time, so the sign-in looked like it had done nothing and only navigating to a universe
  proved otherwise. `Authentication#authentication_page?` now refuses a sign-in or password URL as a
  destination — both where the referer is stored (`sessions#new`) and where it is used
  (`after_authentication_url`, so a value left in the cookie by the previous code cannot survive a
  deploy) — and the two documented outcomes hold: a visitor who was browsing as a guest returns to
  that page, and a visitor with nowhere to return to lands on the universe list. A remembered
  destination that the new session still cannot read no longer dead-ends on a bare 404: that single
  request now redirects to the universe list with an explanation, while every ordinary refusal keeps
  its documented status code. Request tests cover the mistyped-then-correct retry, the
  password-page destination, the refused destination and its one-request scope; browser tests cover
  the retry and the password-page journey.
- **[docs]** The browser suite is red for a reason that is now written down instead of being
  rediscovered. A complete `PARALLEL_WORKERS=2 bin/rails test:system` run is 117 tests / 1,501
  assertions with 2 failures and 2 errors, all four in `test/system/tag_improvements_test.rb` and
  `test/system/taxonomy_tree_test.rb`, and those two files reproduce all four on their own, so this
  is not the load flake described by known quirk 58: a workspace menu-tag link deliberately carries
  `from=workspace` while the test asserts the canonical path, a taxonomy row now holds two collapsed
  `aria-expanded='false'` toggles so `find` raises `Capybara::Ambiguous`, and a page-header badge
  counts the tag the test itself creates, so its expectation is one behind. The new known-quirks
  entry states the evidence and names the one thing worth confirming while fixing it — that the
  header count is meant to track live creation — and the internationalization item in
  [`backlog.md`](backlog.md) now carries a slice **before** the Universe Bible workspaces
  to fix them, because that slice is the one that edits the tag, taxonomy, and workspace-tab
  surfaces these tests assert on — with a red suite, a real regression cannot be told from an old
  failure.
- **[docs]** Quirk 48 — a delegated admin demoting or removing their own membership — was already
  fixed earlier today but still listed as open. The entry moved from `docs/known_quirks.md` to
  `docs/delivery_history.md`, which now records that the refusal is a stated redirect to the landing
  page with an alert, that the caller's own row no longer renders change and Remove controls, and
  that the bare `403` still stands for a signed-in non-administrator asking for an admin-only page.
  A follow-up verification block records the runs behind that entry.
- **[docs]** Added
  [ADR 0016](adr/0016-internationalization-and-browser-locale.md) for the translation contract:
  why the language is a cookie rather than a `User` column, why only chrome is translated, why a
  missing key fails instead of falling back to English, and why a value that travels in a URL is not
  translated. `docs/architecture.md`, `docs/universe_maker_conventions.md` (with a new
  **Translations** section listing the rules a new string has to follow), and `docs/visual_design.md`
  were updated to match, and `docs/adr/README.md` indexes the new record.
- **[planned]** `docs/backlog.md`'s internationalization item is now written as ordered slices
  recording the measured string surface, instead of a one-line note, so the remaining work can be
  picked up one slice at a time. The foundation and the application shell are no longer listed there
  — the entries above are the record of that delivery — and what remains is the Universe and Story
  workspaces, the Universe Bible workspaces, the Scene workspace, search, and the client-side
  strings. The slice text fixes the decisions that would otherwise be re-made inline: a value that
  travels in a URL stays untranslated while its label is translated, a count label is a key rather
  than a noun, an interpolation is never named `locale`, and author-entered data is never
  translated.
- **[docs]** Documentation no longer cites a backlog item number, because a number is deleted from
  `docs/backlog.md` when its item completes and the citation then points at nothing. `docs/adr/README.md`
  records the rule for future ADRs: cite the reference documentation or ADR holding the delivered
  behavior, the dated `CHANGELOG.md` entry for the delivery, or an open `known_quirks.md` entry, all
  of which survive completion; `docs/backlog.md` says the same from the other side. The stale
  references are removed across the ADRs and the docs that carried them. ADR 0007 no longer says
  soft deletion is "backlog item 20" — item 20 is now the collaboration-system plan and soft delete
  shipped on 2026-09-28 — and instead points at the `SoftDeletable` behavior documented in
  `data_model.md#soft-delete` and `architecture.md#soft-delete`, recording that the cascade contract
  above it (a Section ungroups its Scenes, an Event clears its temporal references) survived the
  change from hard to soft deletion. ADR 0007's execution notes are now titled by what each delivery
  added (core/references/Scene Tags, Elements and Character presence, Item/Location presence and
  appearances, the Scene and Section improvement pass) instead of by slice number, its Context and
  Consequences no longer refer to an "epic", and its flat-ordering cost now cites ADR 0009, which is
  where the flat mode is actually decided. ADR 0011 no longer opens by citing backlog item 11.5,
  ADR 0013's request is described directly instead of as "the backlog", and the "Slice 11.4
  clarification" notes in ADRs 0001 and 0005 are now named for the Scene Tag delivery they came from.
  ADR 0008's cost list no longer says the demo passwords are "a backlog item"; it names the
  security-hygiene work in `known_quirks.md`. The same slice-number removal covers `architecture.md`,
  `data_model.md`, `development.md`, `universe_maker_conventions.md`, `visual_design.md`,
  `known_quirks.md`, and `delivery_history.md` — the Scene delivery stages are described by what they
  added, the data-model table no longer carries an "implemented in 11.x" column, and the remaining
  `known_quirks.md` DataFactor pointers now name the pending item by its title rather than its
  number.
- **[docs]** ADR 0007 claimed that every one of its mandatory deletion-confirmation templates was
  live. It was not: Characters and Items pass no `confirm_text`, so
  `shared/_row_actions.html.erb` falls back to the short `Delete <name>?`, and the Locations taxonomy
  tree falls back to a generic message that names only the record and its children. Scene, Story,
  Section, and Event do show their mandated copy. The ADR now names the four that are and records the
  gap as known quirk 59, because each of those three models still cascades on delete — a Character
  soft-deletes its descendants, relations, ownerships, and presence links — and the confirmation a
  reader sees does not say so.
- **[docs]** `AGENTS.md` and the development guide now require clarifying a request before coding
  starts. Naming two unrelated items in one sentence is not approval to do both: the agent asks
  "A and B are not related, do you want to proceed with both or only one now?" A single item that
  touches several areas of the project and divides into independent pieces is large, so the agent
  asks "do you want to do everything now or do you want to split this task in slices/parts/chunks?"
  and brings a concrete slicing with the question. The question is skipped when the items are the
  same code path, when the request already answers it, or when the answer is obvious from the
  repository and can be stated as an assumption. Intake settles the shape of the request and is
  separate from the existing **NOW / LATER / NEVER** decision about work found outside its scope.
- **[docs]** Updated the tag data model, workspace conventions, and development guide with the
  grouping, menu-navigation, and demo-data verification behavior.
- **[chore]** Dark demo data now calls the Character grouping tag **Factions** and pins both
  **Factions** and the assignable **Family Nielsen** tag in the workspace menu. Request tests cover
  grouped child results and the different workspace/taxonomy navigation paths.
- **[planned]** Backlog item 26 records a safety follow-up: `db:demo:reset` invoked Rails `db:drop`,
  which also dropped the local test database. The implementation remains deferred; approval for a
  development-data reset must never extend to test or production databases.

### 2026-09-28

- **[added]** Every content table with a user-facing delete action now carries a nullable `deleted_at`,
  and a delete marks that column instead of removing the row. The shared `SoftDeletable` concern
  (`app/models/concerns/soft_deletable.rb`) adds a default scope that hides soft-deleted records from
  every ordinary query, `soft_delete`/`restore` to mark and unmark a record, `deleted?`, and
  `with_deleted`/`only_deleted` scopes to opt back in. A model declares the associations that cascade
  with `soft_deletes :assoc` — a Universe soft-deletes its stories, characters, tags, and memberships,
  a Story its sections and scenes, a Scene its elements and presence links, a Character its relations,
  ownerships, and presence links — so deleting a parent soft-deletes its whole subtree. A Section's
  scenes are ungrouped and an Event's temporal references are cleared, matching the hard-delete
  contract. The unique indexes that would otherwise block re-creating a record with the same key are
  partial (`WHERE deleted_at IS NULL`), and the matching model validations carry the same condition.
- **[added]** The settings page now has a **Go back** action in its header. The page remembers where
  it was opened from (a same-host referer), so finishing a theme change returns the reader to the page
  they were on rather than to the landing page. The destination survives a theme save and is
  refreshed on each visit, and an external site cannot choose it.
- **[added]** Every tag details page now has an **"Include records from child tags" toggle**
  (enabled by default). When on, the "X with this tag" list also shows records carrying any
  descendant tag, so a parent tag like "Factions" can list characters tagged with its children
  like "Sic Mundus" and "Erit Lux". The toggle is a checkbox that auto-submits via GET; all
  eight tag types (character, location, item, event, relation, ownership, section, scene) support it.
- **[added]** Tags can now be **groupings that are not assignable**. Every tag carries a `taggable`
  flag (default `true`); a tag with `taggable: false` stays in the taxonomy tree and on records that
  already carry it, but it is no longer offered in an element's tag editor — so a "Factions" tag can
  group "Sic Mundus" and "Erit Lux" without itself being assignable to a character. Character, Location,
  Item, and Event tags additionally carry a `show_in_menu` flag (default `false`); a tag with
  `show_in_menu: true` appears as a tab on its workspace page and links to that tag's own details page,
  the same view the taxonomy tree's Details link opens. A tag's details page now also shows **every
  tag badge next to each listed record**, not just the tag being viewed.
- **[changed]** Controllers now call `soft_delete` instead of `destroy!`, and `PositionedResourceOrder`
  soft-deletes through the same transaction that normalizes the remaining siblings' positions, so a
  soft-deleted record leaves the same contiguous gap a hard delete would. A soft delete cascades to
  the model's declared associations, so deleting a Universe soft-deletes its whole subtree; the
  sidebar menu counts and the search index are updated on soft delete and restore.
- **[changed]** The top bar's **Settings** entry moved into the **account dropdown**, which is now the
  bar's only action and is rendered for every visitor: a signed-in reader sees their email,
  **Settings**, and **Log out**, while a guest sees **Log in** and **Settings** instead of a standalone
  login button.
- **[changed]** The taxonomy editor's field descriptors are now built by shared `ModalFields` helpers
  (`taxonomy_tag_fields` for every taxonomy, `content_tag_taxonomy_fields` for the four content tags)
  instead of eight hand-maintained copies, and the tag workspace config is declarative `TagsHelper`
  metadata with the mechanical keys derived from the type name. This removes the field/URL drift risk
  tracked as quirk 54 and is what let `taggable` and `show_in_menu` land in one place per helper.
- **[changed]** Flash messages are now **floating toasts fixed to the top-right corner** instead of
  in-page alerts. Success toasts auto-dismiss after 4 seconds; error toasts after 10 seconds. Both
  can be closed manually. The flash partial renders once in the layout outside the page flow, and
  a new `flash_toast_controller.js` Stimulus controller manages the dismiss timers. The page-level
  mutation-status live region (for non-modal failures like row deletes) is unchanged.
- **[fixed]** Signing in from any page now returns the reader to **that page** instead of the
  landing page. The sign-in page remembers where it was opened from (a same-host referer), the same
  way a protected action already remembered the page that refused access; an external site cannot
  choose the destination.
- **[fixed]** Read-only empty taxonomy pages no longer instruct guests and read-only members to
  "Add" or drag records. Every remaining `shared/taxonomy_tree` caller now passes
  `read_only_empty_description`, so an empty taxonomy shows mutation copy only to writers (quirk 45).
- **[fixed]** The eight tag controllers no longer advertise `new` and `edit` routes that have no
  template or action. The routes are restricted to `index/show/create/update/destroy`, the dead `new`
  actions are removed, and the taxonomy node's vestigial `data-edit-url`/`data-create-url` attributes
  are gone — a row's only URL surface is `data-update-url` and the Details link (quirk 20, tag half).
- **[fixed]** A delegated admin could **demote or remove their own membership** and be left
  staring at a bodyless `403`: the membership page rendered change and remove controls on every
  row, including the caller's own, and the post-mutation redirect re-ran the admin-only
  authorization they had just lost. `MembershipsController` now refuses a self-mutation with a
  redirect back to the landing page and an alert, and the membership view renders a "You" label
  instead of change/remove controls on the caller's own row. The owner was already protected by a
  hardcoded row; request tests cover self-demotion, self-removal, and the hidden own-row controls.
- **[fixed]** Text typed into the top-bar search field **went dark on the bar's own dark
  background the moment the field was focused** — i.e. for as long as someone was actually typing
  into it. `.navbar-search-input` painted the bar's near-white text color, but Bootstrap's own
  `.form-control:focus` repaints `color` from the page's body color and carries one more
  pseudo-class than the plain class selector, so it won on specificity while the field had focus.
  The bar stays dark in both page themes, so a light-theme body color landed almost unreadable on
  it. The input's own `&:focus` block now restates the bar's text color alongside the
  background/box-shadow resets it already carried, the same way the scope select's `:focus` block
  already did.
- **[fixed]** The search box's **"Go to" rows were dark on dark** — the theme's own link blue on the
  bar's near-black panel, 2.6:1, in a row that had no padding, no radius, and no cursor of its own. The
  controller names a row `navbar-search-#{kind}`, and the stylesheet only styled `result` and `message`,
  so the one group the reader reaches for first (a destination, before any record) was left with
  whatever the *page* paints an anchor with: the panel does not inherit the bar's near-white, it sits
  inside a light page's `<body>`, so a row kind nobody styled silently became the theme's blue. The
  matched run in such a row was worse still — Bootstrap's own `mark`, a white box carrying the same
  blue as its text, in a panel whose every other highlight is amber. Commands and results now share one
  row treatment (block row, bar text, padding, radius, hover and keyboard-cursor tint), and the
  highlight is keyed on `.navbar-search-result-title` rather than on a kind, so a run in a destination
  title wears the same amber as a run in a record title. A kind added later has to be named in the row
  selectors in the change that introduces it, and `docs/visual_design.md` and
  `universe_maker_conventions.md` now say so.
- **[fixed]** The top-bar search box's **See all results** link was drawn across the bottom of the
  search field, so the text being typed — and the caret with it — disappeared the moment results
  arrived. The link was absolutely positioned against the form and then moved with `bottom`, and the
  form is no taller than the field because the results are out of flow, so `bottom: 0` resolved to
  the bottom edge of the *input* rather than to the foot of the results. The dropdown and the link
  are now one box (`.navbar-search-panel`) carrying one surface: the list scrolls inside the same
  24rem cap and the link is its footer, in flow beneath the results, so it is below them by
  construction rather than by a distance the browser has to be told. The box's surface is applied
  only while something is shown, so a closed search box leaves no empty sliver of panel under the
  field, and an engine that is unreachable — which has no answer to open — leaves no empty footer
  under its message.

- **[security]** Changing a record's **owning scope no longer strands its dependents** in the old
  universe or story. A model probe could move a parent Location to another universe while its child
  stayed behind, violating the graph-wide scope rules in ADR 0001; `Hierarchical` now rejects a
  `universe_id`/`story_id` change while child records exist, and `HasManyTags` rejects one while
  join rows still link the record, so a move that would orphan a subtree or a tag assignment is
  refused with a field error. Relation and Ownership endpoints were already covered by their
  same-universe validators, and web controllers never permitted scope ids, so this closes the
  model/import/console/association-API half. Unassociated records can still be moved — the
  menu-count cache tests rely on exactly that.
- **[security]** The seven **legacy tag join tables** (`characters_character_tags`,
  `events_event_tags`, `items_item_tags`, `locations_location_tags`, `ownerships_ownership_tags`,
  `relations_relation_tags`, `sections_section_tags`) now carry the **real foreign keys and a
  unique-pair index** the Scene-era join tables already had, so a duplicate or orphan join row is
  rejected by the database itself instead of only by the scoped association reads. One migration
  adds both constraints to each table and `db/schema.rb` is regenerated; the scoped HABTM
  declarations and the development-data loader are unchanged, and both development universes
  still load.

- **[chore]** New `test/models/soft_deletable_test.rb` covers the default scope, the cascade, restore,
  the Section/Event nullify behavior, and the partial-unique-index re-creation rule; the scene-elements
  destroy test now asserts the element is soft-deleted and its speaker links are kept for restore.
- **[chore]** Fixtures set `taggable`/`show_in_menu` on the tag fixtures, both development universes
  exercise grouping and menu tags (Dark: Family/Faction/Job, Indoor/Outdoor, Treasure, Social; LOTR:
  Race/Allegiance, Geographic, Artifact/Weapon, Conflict), and new model/controller/request/system
  cases cover the defaults, the editor dropdown filter, the workspace menu tab, the details-page
  badges, the modal checkboxes, and the read-only empty copy.
- **[chore]** CI now proves the migrations run from an empty database. A new `migrations-from-zero`
  job drops, creates, and migrates the test database from scratch, asserts every migration is up,
  and fails if the checked-in `db/schema.rb` differs from what the migrations produce — so a
  migration that was edited in place, or a schema dump that was not regenerated, is caught instead
  of silently loading the old shape. The local `bin/ci` runner gained the same from-zero step. The
  production-boot half of the finding (a clean image boot with the four production databases and a
  dummy master key) is deliberately not done here.
- **[chore]** A new `test/system/search_test.rb` case measures **every** option in the list instead of
  one named row: it composites the painted colors in the browser and holds the *worst* row — whichever
  kind it is — to AA, holds the panel to a single highlight fill across kinds, and holds the keyboard
  cursor to a visible change of surface. That is what makes the fix a guard rather than a patch: a kind
  that loses its row treatment again fails here, and the failure names the row and the ratio
  (`the navbar-search-command row "Go toCharactersUniverse one" is only 2.62:1 against the panel`)
  with a screenshot that is the reported bug. The compositing math the color cases share is now one
  constant instead of a copy per probe.
- **[chore]** `test/system/search_test.rb` asserted nothing about where the panel's parts land, and
  four of its cases were intermittently failing: Stimulus resolves each controller through a dynamic
  `import()` and connects it on a later turn of the router, so a keystroke delivered in between is
  dropped and the box stays silent. The shared `assert_stimulus_loaded` cannot cover that — it waits
  for a `stimulus-loading` class the pinned Stimulus never sets, so it is satisfied as soon as the
  page is parsed. `search_box` now waits for the controller instance to be *connected* before a case
  types, which is what lets a silent box mean "no answer" here rather than "asked too early"; three
  consecutive runs of the file are green where two of three runs of the previous revision failed
  three or four cases each. A new case reads the field, the panel and the link in one browser
  evaluation and fails if the link starts above either bottom edge; against the previous stylesheet
  it fails by 34.5px, and the failure screenshot is the reported bug exactly. The same case also holds
  a closed panel to zero height — without the conditional surface it measures 4px, an empty strip under
  the field on every page of the application — and the unavailable case now asserts there is no
  "See all results" link under a message that has no answer to open.
- **[docs]** `data_model.md` documents the `taggable` and `show_in_menu` tag columns,
  `universe_maker_conventions.md` states the shared tag-editor field builders and the `show_in_menu`
  tab rule, and `architecture.md` describes the batch-loaded tag badges on a tag's details page.
- **[docs]** `AGENTS.md` now requires checking [`known_quirks.md`](known_quirks.md) for a
  related open quirk before starting any [`backlog.md`](backlog.md) item and asking the
  owner whether to fix it in the same change, so a backlog task cannot silently inherit a known
  hole in the same model, table, controller, route, or code path.
- **[docs]** `visual_design.md` now says that both kinds of row in the panel wear the same row treatment
  and why the highlight is keyed on the title rather than on a row kind, and `universe_maker_conventions.md`
  states the rule behind it: every option row is painted by the panel and never inherits from the page,
  so a new kind joins the row selectors in the change that introduces it.
- **[docs]** `visual_design.md` describes the link as the panel's footer with the reason it is in
  flow, and `universe_maker_conventions.md` states the rule behind it: nothing inside the dropdown is
  positioned against the form, because anything that is resolves against a form no taller than the
  field.
- **[planned]** `docs/backlog.md` items 20–25 now hold the full collaboration system plan: six phases
  covering universe collaboration modes (`direct`/`wikipedia`/`github`), per-record discussions, a
  draft/apply mutation system with per-record conflict resolution ("theirs"/"mine"), a GitHub-style
  review workflow for owner+admins, and in-app notifications. Each phase is broken into deliverable
  slices with their own tests, docs, and changelog entries. Decisions recorded: discussions are
  configurable per model via a `HasDiscussion` concern; the draft system is a universe-level setting
  that does not replace direct writes by default; reviewers are owner+admins; conflict detection is
  per-record using `updated_at` as a version stamp. Deliberately deferred: per-field conflict
  detection, real-time collaborative editing, markdown in discussions, email notifications, draft
  branching/forking, and draft merging.

### 2026-09-27

- **[added]** A **magic search bar** in the top bar, on every page and for guests. It is a plain GET
  form first — submitting it opens `/search`, or `/u/:universe_slug/search` inside a universe — so the
  answer is shareable, reachable by keyboard, and works with scripting off; the dropdown is only the
  enhancement of that, asking the same URL for JSON as the reader types. A **scope** dropdown narrows
  the search to the **entire platform**, **this universe** (the default inside one), **this story**, or
  a single kind — only universes, stories, characters, locations, items, events, relations, ownerships,
  sections, scenes, or tags — and a kind search follows the page, so "only characters" means this
  universe's characters inside a universe and the readable ones on the landing page. Alongside the
  records, a **Go to** group offers the destinations the reader can reach: this universe's pages, its
  stories and their Sections/Scenes, or the universes they may open. That closes backlog item 8
  (command palette) together with item 21. The box is a form with a real `role="combobox"`: focus
  stays in the input while `aria-activedescendant` moves a cursor through the options, Enter follows
  the active one, Escape closes the list and then hands the key back, one live region announces the
  count, and a stale answer to a retyped question is dropped rather than rendered.
- **[added]** The search itself is **Meilisearch**, behind one `Search::Client` and a `Searchable`
  model concern: 19 models declare, next to their own fields, what they contribute to the index
  (`searchable kind:, title:, body:, route:, scope:, taxonomy:`), and `Search::Registry` holds the
  list a reindex reads. A document holds `universe_id`/`story_id` and never a universe's or story's
  *name*, so a rename needs no reindex and cannot show a stale name — `Search::Catalog` resolves the
  displayed context in two queries per request — and it holds its own `url`, so a result is a link
  without any view rebuilding routes. A universe's or story's name is deliberately not searchable:
  context is not content. Writes are queued (`Search::IndexRecordJob` after commit, a removal by id on
  destroy), so a save never blocks on a search service; `bin/rails search:reindex` is the bootstrap
  and the repair, and `bin/rails search:status` says what the engine holds.
- **[added]** Search is a **read that answers in two formats** — the results page and the dropdown —
  which is a new response pattern for a controller with no mutation path at all, and the first
  read-only flow here to serve both. It skips the shared `set_current_story` callback and resolves the
  current story itself, because that callback *remembers* `params[:story_id]`: without the skip,
  typing in the search box would silently switch the story the whole workspace is working in. A story
  id on its own is not a boundary — the scope decides that — so the top-bar form can carry the current
  story for a later scope choice without narrowing the default search.
- **[added]** A missing or broken engine is a **stated state, not a failure**: `Search.backend` is
  `Search::UnavailableBackend` when `MEILISEARCH_URL` is unset, every engine error is re-raised as
  `Search::Unavailable`, and the page or payload says so with the reason while the rest of the page
  renders. There is deliberately no SQL fallback — one query, one ranking, one answer — and the
  authorization rule is applied as a **filter sent to the engine** (`universe_id IN [...]` from
  `Universe.visible_to`, the same rule `Ability` enforces) rather than as a post-filter, so a private
  universe's records are never fetched and then hidden, and a reader with no readable universe is
  not asked at all. The engine's key stays server-side.
- **[changed]** **`bin/dev` now starts the search engine too**, as a third process beside `web` and
  `css`, and the engine no longer lives in `/tmp`. The engine used to be launched by hand as a
  detached background process, which produced three recurring failures: a stale engine outliving the
  session that started it (one such engine was still holding port 7700 long after its terminal closed,
  and re-parented onto `systemd --user`, which is what made it look unkillable), an engine silently
  missing after a reboot because `/tmp` had been cleared, and two engines fighting over the port when
  the second one exited immediately. Under foreman it starts, logs as `meilisearch.1`, and stops on
  `Ctrl-C` with everything else. The **data path is now `tmp/meili-data`**, inside the repository and
  out of git (`.gitignore` covers `/tmp/*`); it is derived data, so `bin/rails tmp:clear` may delete
  it and `search:reindex` rebuilds it. The documented install route moved from `/tmp/meilisearch` to
  `~/.local/bin/meilisearch`, and the Procfile names the bare command `meilisearch` rather than an
  absolute path — a tracked file must not carry one machine's path, and this way the line reads
  correctly for a Homebrew install, a `cargo` install, or a hand-placed binary alike. The
  `--master-key` on that line is the same local-only value the `web` line passes as
  `MEILISEARCH_API_KEY`, so the two cannot drift. `web` and `meilisearch` start concurrently, so a
  request in a session's first moments can get the honest "Search is not available" state until the
  engine says `Server listening on`; nothing falls back to SQL. `docs/development.md` records the
  one-time setup, the by-hand command, and both failure modes.
- **[changed]** `Procfile.dev` now carries `MEILISEARCH_URL` and `MEILISEARCH_API_KEY` on its `web`
  line, so `bin/dev` reaches a local engine without the developer exporting anything first. There is
  no `.env` loader in this application — `bin/dev` runs foreman with `--env /dev/null` — so a variable
  set in a shell is invisible to a `bin/dev` session, and a bare `bin/rails server` still sees neither
  source. The key is the same local-only value `docs/development.md` already publishes, never a
  deployed credential. `docs/development.md` now also documents a **non-Docker** route to the same
  pinned `v1.54` engine, for a machine that can neither run a container nor install one: the official
  static binary needs no privileges, where rootful Docker needs `sudo` and rootless Docker needs user
  namespaces that a locked-down host denies outright.
- **[fixed]** `bin/rails search:status` **crashed** in the state it exists to diagnose. It asked the
  engine for a document count unconditionally, but the engine answers `stats` for an index that was
  never created with `index_not_found`, which `Search::Client` honestly re-raised as
  `Search::Unavailable` — so the command a person is told to run *first* when search returns nothing
  died with a stack trace, immediately after printing `Index exists: false`. The count is now asked
  for only when the index exists, and the missing case is reported as the state it is, with the
  command that fixes it. Covered by `test/tasks/search_tasks_test.rb`, which pins all three outcomes
  (no index, indexed, unconfigured engine).
- **[fixed]** The search dropdown's **matched run was harder to read than the rest of the title**, which
  is the opposite of a highlight. The fill was `rgba(255, 193, 7, .35)`, and 35% amber over the
  panel's near-black `#1b1f27` resolves to a muddy brown around `#6a571b` — a box that was only 2.4:1
  against the panel behind it, so the reader could not even see where the match began, and white text
  on that brown is 6.9:1 where the unmarked near-white title beside it is 15.7:1. The run the reader
  was hunting for was therefore the *least* legible thing on the panel, dimmer even than its own
  context line, and the brown smear read as a redaction across the middle of the name. The run now
  wears the full-strength amber with the app's own `$dark` on top of it, 9:1 and unmistakably a
  highlight, with both colors **opaque** on purpose: a translucent fill also picks up the row's hover
  tint from `.navbar-search-result:hover` beneath it, so the one run the reader is tracking would be
  the one run that moved under the cursor. The new `test/system/search_test.rb` case is the first
  thing in this suite that measures a color rather than a class, because legibility is the only
  outcome here that a stylesheet cannot assert: it composites the mark and the line it sits in the
  way the browser really paints them and holds the run to AA, to being at least as legible as the
  panel's dimmest line, and to a fill that is actually distinguishable from the panel.
- **[fixed]** The top-bar search box's **scope** dropdown rendered as an opaque, square-cornered panel
  inside the rounded search field — two controls wearing one outline, and a light box on an always-dark
  bar. The bar declared `--bs-form-select-*` custom properties, but Bootstrap 5.3 compiles
  `.form-select` from Sass variables and never reads them, so the rule was a no-op: the select kept the
  page's background, text, and chevron. It now wears no surface of its own — no fill, no border except
  the hairline that divides it off, the bar's own chevron (Bootstrap's is a per-theme literal, and the
  bar is dark in both themes), and the field's trailing curve, so a hover follows the pill and the
  field's own `:focus-within` border is the focus state for everything inside it. The shared
  `searches/_scope_field` partial now takes the surface from the caller's optional `class`, so the
  results page's copy of the same control stays the ordinary theme-aware form control;
  `test/controllers/searches_controller_test.rb` holds both sides of that split, and the Search sections
  of `visual_design.md` and `universe_maker_conventions.md` state the treatment and the rule. The field
  also declares `color-scheme: dark`, and the field and scope colors are **opaque** rather than a
  translucent white overlay, because the *open* option list is painted by the browser: it takes the
  panel color from the element's own background and the rest of its palette from the used color scheme.
  Bootstrap sets that scheme only on `[data-bs-theme="dark"]`, so a `transparent` background — or a
  translucent one, which is the state the control is in when the list opens — left the bar's near-white
  options on a light panel. The opaque colors are the overlay composited onto the bar in Sass, because
  CSS cannot resolve an overlay onto the surface beneath it. The list's exact panel color and highlighted
  row remain the browser's, since styling them in full would mean a custom listbox and losing the plain
  GET form that works without scripting.
- **[fixed]** Three engine-contract bugs that failed **silently**, all found by running against a
  real Meilisearch rather than a stand-in: a document id containing `:` is rejected by the engine, which
  refused *every* batch, so a reindex reported "indexed 214 documents" over an empty index — ids are
  now built from the model name, and `test/models/searchable_test.rb` holds every declared model to
  the engine's character rules and to id uniqueness (a kind-based id made the eight taxonomies
  overwrite each other: 214 written, 161 stored). `Search::Reindexer` now also *checks* each task it
  awaits and raises `Search::ReindexFailed`, because a refused write is otherwise indistinguishable
  from a successful one. And `Array(hash)` converts a Hash into pairs, which broke a single-document
  upsert. `Search::UnavailableBackend#upsert` had the same mistake.
- **[fixed]** Search is available to guests and to read-only members: the top bar renders the box
  everywhere, and `Authentication` denies a request without an explicit
  `allow_unauthenticated_access`, so the search endpoint was redirecting every signed-out visitor to
  the sign-in form. A dropped scope or story is also no longer reported as an empty result: the
  request widens to the boundary that exists, keeps what was asked for in the URL, and the control
  shows what was really searched — a box that displayed "this story" as a *disabled, selected* option
  described a search that was not happening. A one-character query now offers no commands either, so
  the dropdown and the page cannot give two different answers to one question.
- **[chore]** The CSS build is **warning-free again**. The two `mix()` calls that derive the top-bar
  search field's opaque surfaces were the project's last use of a deprecated global built-in, and
  Sass's advice (`color.mix`) is only reachable here through an explicit `@use "sass:color"`: this
  pinned compiler no longer resolves the global built-in *module* namespaces at all, so the
  namespaced function is not optional. `_application_custom.scss` now loads the module on its first
  line, before the `:root` rule it opens with, because `@use` cannot follow a style rule. The
  compiled `app/assets/builds/application.css` is byte-identical to the build before the change —
  `color.mix`'s weight is the share of the first color, exactly as `mix`'s was, and the two
  variables already held `8%`/`18%` — so no color moved and the search bar's browser-measured
  contrast is unchanged; `test/system/search_test.rb` (12 runs, 122 assertions) passes.
- **[chore]** The test environment now uses the `:test` queue adapter, so the suite can assert what a
  save would have indexed without running anything, and `test/support/search_test_backend.rb` stands
  in for the engine: it records the query it was asked and replays chosen hits, proving what the
  application does with an answer without pretending to search. `test/search/meilisearch_integration_test.rb`
  is the deliberate exception — skipped without `SEARCH_INTEGRATION=1` — and covers the engine's own
  contract, which cannot be faked and which CI deliberately does not run. The navbar's search field is
  labelled **Search Universe Maker** so a page with two search fields (the Scenes filter has its own)
  no longer offers two fields announced as "Search", and `test/system/scene_filter_test.rb` addresses
  its own filter by id. `Searchable` sits in `app/models/concerns/` with the other five concerns, and
  the related value objects are grouped under the `Search` namespace, which
  `universe_maker_conventions.md` now states as the convention for both.
- **[docs]** `development.md` now states the one Sass rule the warning above exposed: the pinned
  compiler resolves no global built-in module namespace, so `color.mix` needs an explicit
  `@use "sass:color";` as the file's first rule, and the compile step silences only the `@import`
  deprecation, not the global-builtin one.
- **[docs]** `AGENTS.md` now states that the owner makes **every** commit and push: an agent codes,
  runs services, and resets the development database, and leaves the work in the working tree. Staging,
  amending, and history rewriting are named explicitly (`git add`, `commit`, `push`, `tag`, `merge`,
  `rebase`, `checkout --`, `stash`) because a staging or stashing command can quietly reshape what the
  owner is about to commit, and reading history (`git log`, `git diff`, `git status`) stays expected.
- **[docs]** New [ADR 0014](adr/0014-global-search-with-meilisearch.md) records why Meilisearch
  rather than SQL `LIKE`, SQLite FTS5, or a SQL fallback behind the engine, and what an engine outage,
  a rename, and an index rebuild each cost. `architecture.md` gains a **Global search** section (the
  parts, and the four rules that must not drift), a row in the response-format table, and the routing
  edges; `universe_maker_conventions.md` gains a **Global search** section; `development.md` gains the
  engine setup, the three environment variables, the reindex/status commands, and two checklist steps
  for a new model; `visual_design.md` describes the box and the panel; and `known_quirks.md` records
  the two open search costs (a refused write invisible to its job, and a universe rename invalidating
  stored paths until the repair runs) plus a pre-existing one found while verifying this work: the
  browser suite is unreliable on a saturated machine, where SQLite's busy timeout surfaces through
  Capybara as unrelated-looking failures. That was reproduced on a pristine checkout of `aa224a2`
  (10 failures, 41 errors) and is green with `PARALLEL_WORKERS=2`.
- **[added]** A **Settings** page at `/settings` with vertical tabs, reached from one new **Settings**
  entry in the top bar next to the account menu and rendered for every visitor, guest included. The
  first and only section is **Appearance**, and its only control is **Theme**: a radio group of **Light**
  and **Dark** labelled cards, each with a swatch of that theme's page color, saved by a plain
  full-page form. The section list is declarative (`settings_tabs` plus `shared/_settings_navigation`,
  the same URL-backed tab pattern as `shared/_content_tabs` turned vertical), so the next section is
  one entry plus its panel. Settings is deliberately **not** a Configuration entry in the right
  utility sidebar: it is a platform page outside `/u/:universe_slug` that skips the universe callbacks
  and `authorize_universe_access`, because a display preference belongs to the browser rather than to
  a universe and must work on the landing page and signed out.
- **[added]** Dark mode. `AppTheme` holds the whole feature: two known names, `light` as the default,
  and one **signed** cookie (`um_theme`, a year, `HttpOnly`, `SameSite=Lax`, `Secure` in production) —
  no migration, no model, and no authorization. The application layout writes
  `<html lang="en" data-bs-theme="…">`, so Bootstrap's own dark variables apply on the **first
  paint** with no client-side script and no flash of the wrong palette; an unknown, unsigned, or
  hand-edited cookie value resolves to the default on every read and write, so nothing but a known
  theme can reach the document. `test/system/settings_theme_test.rb` proves in a real browser that
  Bootstrap's variables actually follow the attribute, which is the part a request test cannot see.
- **[fixed]** The settings form opts out of Turbo (`data: { turbo: false }`). Turbo Drive replaces the
  body and head but not attributes on the **root** element, so a Turbo submission stored the new
  theme and kept painting the old one — caught by the browser test, not by the request suite. Any
  future client-side theme switch has to set `document.documentElement` itself.
- **[fixed]** `.navbar-actions` is now a flex row, so the new settings entry and the account menu sit
  side by side instead of stacking once the bar holds more than one action.
- **[changed]** The light-only literal surfaces in the custom stylesheets became `--um-*` tokens
  (`--um-surface-raised`, `--um-row-hover`, `--um-surface-veil`, `--um-tag-badge-border`) with a
  `[data-bs-theme="dark"]` value, and every existing `--um-*` token that carried a light-only value is
  re-tinted there. Each scope keeps its hue across themes — universe blue, story crimson, tools green —
  so a block still reads as the same scope. Author-chosen data colors (tag badges, timeline nodes) are
  deliberately untouched.
- **[docs]** New [ADR 0013](adr/0013-platform-settings-and-browser-theme.md) records why settings
  is browser-owned, server-rendered, and outside the universe workspace, and what a later per-account
  preference or instant toggle would have to change. `architecture.md` (routing, response formats,
  request lifecycle, top bar), `universe_maker_conventions.md` (routes, the form and vertical-tab
  patterns, top-bar and right-sidebar navigation), `visual_design.md` (the Settings page shape and the
  full light/dark token table), and `development.md` (manual verification) follow it.
- **[chore]** `test/models/app_theme_test.rb` pins the theme whitelist and the cookie contract,
  `test/controllers/settings_controller_test.rb` covers the page for a guest and a signed-in user with
  no universe, the redirect, the refusal of an unknown theme, a missing parameter, and a forged cookie,
  `test/integration/navigation_test.rb` pins the top-bar entry on the landing page and inside a
  universe (and its absence from both sidebars), and `csrf_mutation_test.rb` proves the new HTML
  mutation is refused without a token and accepted with one.
- **[added]** Backlog slices **11.8, 11.9, and 11.10**, which complete **Epic 11 — Add Scenes to a
  Story** in every slice it specified. Item presence, Location presence, and the reverse continuity
  links are delivered; the epic now leaves `docs/backlog.md` and its delivered state lives here and
  in [ADR 0007](adr/0007-story-owned-scenes-and-elements.md).
- **[added]** `SceneItem` (`scene_items`: `scene_id` + `item_id` with real foreign keys, a unique
  pair index, and a nullable free-text `role`) is a join model for the same reason `SceneCharacter`
  is: the role is part of the decision, and a blank role means no role rather than an empty
  annotation. The **Items** tab is its own canonical read page with add, role-edit, and remove
  through the shared modal contract from [ADR 0011](adr/0011-modal-json-mutation-contract.md).
  Unlike the Characters tab it has one participation source, so every row is a stored link and the
  row list, the page count, and the count a mutation changes are the same rows.
- **[added]** `SceneLocation` (`scene_locations`, the same shape) with the **plural Locations** tab,
  because a Scene may use any number of places. It is the only Scene workspace whose rows are
  hierarchical, so a linked place is named with its full ancestor path (`Winden / Nielsen House /
  Martha Room`) and the picker is depth-indented in root-first order. The new `LocationPaths` value
  object builds both from one ordered universe query, the same shape as `SectionPaths` and
  `SceneTagPaths`; the row *list* stays a flat name order, because the path is what disambiguates
  two places with the same name. An Item and a Location are shared universe records, so linking one
  records that a Scene uses it and never copies it or its nested places.
- **[added]** `SceneAppearances` and the **Appears in scenes of &lt;Story&gt;** section on the
  Character, Item, Location, and Event details pages: the reverse of the three workspace tabs, so a
  shared universe record can be traced forward into the Story's narrative sequence. It reports the
  **union** of a stored presence link, a derived Dialogue speaker, and an `event` reference — one
  row per Scene, never a sum — in Scene `position` order, with **Linked**, **Speaks in N element(s)**,
  and **Depicted** listed separately so the reason is never collapsed into one word. The section is
  read-only navigation, so it renders for every access level, and it is scoped to `Current.story`:
  a Scene has no Universe-level URL, so with no Story selected the section says so and offers the
  story list rather than falling back to the Universe's first Story.
- **[added]** Analyzer-oriented query coverage in `test/models/scene_continuity_queries_test.rb` for
  the shape a later checker will read: several Scenes may depict one Event and none is merged,
  narrative order is Scene `position` even when in-world `datetime`s say the opposite, the Event
  reference and the Scene datetime stay independent, one shared record can appear in many Scenes
  across Stories, an appearance query never blends two Stories, and every Scene-owned world link
  stays inside the Scene's own Universe.
- **[added]** Connected development data for all three new models in `db/data/dark` and
  `db/data/lotr`: the same Item in two Scenes, two Items in one Scene, a Scene with three linked
  Locations, a nested Location beside a top-level one, populated and blank roles across all three
  tabs, and Scenes with no Item or Location so each empty state is reachable without inventing a
  record. The loader's reference order is now Scene → SceneElement → SceneCharacter → SceneItem →
  SceneLocation.
- **[changed]** All four Scene workspace tabs are now live links, so the tab shell renders no
  `aria-disabled` placeholder and no tab ever points at a route that does not exist. The Scenes list
  keeps exactly the two count pills it has (Element and participant); Item and Location counts are
  deliberately absent, because they would cost an extra grouped query per page and the tabs are
  where that detail belongs.
- **[changed]** `shared/detail_section` accepts a pre-rendered `empty_action` for the empty case. The
  section's own block is the record list, which an empty section has no use for, so the two could
  not share it; existing callers pass no `empty_action` and are unaffected.
- **[fixed]** The development-data loader logged every join record as `Created SceneItem: record`,
  which made a load impossible to verify by reading its own output and applied to `SceneCharacter`
  since slice 11.7. It now names a link row by the records it joins
  (`Created SceneItem: scene.secrets -> item.jonas-key`).
- **[security]** Both new endpoints refuse an HTML mutation with `406` **before** anything is
  written, refuse a mutation without a valid CSRF token with `403` and write nothing, and resolve
  every record through the authorized Universe → Story → Scene path, so a foreign Scene, presence
  link, Item, or Location is a `404` rather than a cross-scope write. `Item` and `Location` declare
  their presence links from their side with `dependent: :delete_all`, so deleting one removes its
  links and never a Scene, and the ADR's `Item` and `Location` deletion confirmations are now live.
  A same-Universe target is proved in the model, in the controller, and by real foreign keys plus a
  unique pair index in the database. The reverse section adds no new surface: it is read-only
  navigation rendered on a page the shared authorization has already allowed, and every link it
  emits carries an explicit `story_id`.
- **[docs]** `docs/architecture.md`, `docs/data_model.md`, `docs/universe_maker_conventions.md`,
  `docs/visual_design.md`, `docs/development.md`, `docs/known_quirks.md`, and
  [ADR 0007](adr/0007-story-owned-scenes-and-elements.md) record the delivered state: every
  Scene-owned route in the ADR's target-URL table is live, the third presence link, the plural
  hierarchical Locations tab, `LocationPaths`, the `SceneAppearances` union and its story scoping,
  and the manual verification steps. `docs/known_quirks.md` findings 19 and 23 now name the new
  constrained join tables and the covered presence-link paths. The Epic 11 entry is deleted from
  `docs/backlog.md`, and item 9 keeps only the adjacent ideas the epic deliberately did not decide.
- **[chore]** New coverage for the delivered slices: `test/models/scene_item_test.rb`,
  `test/models/scene_location_test.rb`, `test/models/location_paths_test.rb`,
  `test/models/scene_appearances_test.rb`, `test/models/scene_continuity_queries_test.rb`,
  `test/controllers/scene_items_controller_test.rb`,
  `test/controllers/scene_locations_controller_test.rb`,
  `test/controllers/scene_appearances_section_test.rb`, `test/system/scene_items_test.rb`,
  `test/system/scene_locations_test.rb`, and `test/system/scene_appearances_section_test.rb`. The
  request cases cover the full public/private read-write-admin matrix for both tabs, including
  cross-scene, cross-story, and cross-universe link management; the browser cases cover the modal
  add/edit/remove round trip, the duplicate explained in the modal, the ancestor path, the
  read-only member, and the unselected-story prompt. `test/fixtures/scene_items.yml` and
  `test/fixtures/scene_locations.yml` link the same shared record into two Scenes, and the shared
  suites (`ability_test`, `universe_scope_resolver_test`, `csrf_mutation_test`,
  `modal_json_contract_test`, `scenes_controller_test`, and the development-data registry and
  loader tests) were widened rather than forked. No client-side code changed, so `bun run check:js`
  is unchanged at 75 cases.
- **[added]** Backlog slices **11.6 and 11.7** — Scene Elements with Dialogue speakers, and
  Character presence in a Scene. `scene_elements` stores a flat ordered block of a Scene's prose
  (`kind` restricted to `narration`/`dialogue` in the model *and* by a database check constraint,
  never a column named `type`; a required **Title**; an optional plain-text **Content**; a
  contiguous `position` inside its own Scene), plus the `scene_element_speakers` join for a
  Dialogue's speakers. `scene_characters` is a join model with a nullable free-text `role`, because
  the role is part of the decision. The Element list and its modal render on Scene Details; the
  Characters tab is its own canonical read page. Both flows reuse the shared modal contract from
  [ADR 0011](adr/0011-modal-json-mutation-contract.md) rather than building a second editor, and
  the Elements endpoint is JSON-only, so `modal_form_controller.js` gained a `move` action that
  issues the `PATCH` and performs the same-URL refresh a save performs — a JSON-only ordered row has
  no Turbo form to follow, exactly like a JSON-only delete. A Dialogue must name at least one
  same-Universe speaker, Narration may keep none, and a Dialogue becomes Narration only through the
  modal's explicit "remove the speakers" confirmation, which clears them in the same atomic request.
  The **Characters** tab is a URL-backed workspace tab now; **Items** and **Locations** remain
  `aria-disabled` placeholders.
- **[added]** Participation in a Scene is read from its two independent sources — an explicit
  `SceneCharacter` link and a Character who speaks in a Dialogue Element — and reported as their
  **union** through the new `SceneParticipants` value object. A Character who both participates and
  speaks is one participant carrying two labels, never two rows and never a double count, and
  speaking never creates a stored presence row. The Scenes list gained an Element count and a
  participant count, each read for the whole page in one grouped query.
- **[added]** Connected development data for both new models in `db/data/dark` and `db/data/lotr`:
  a Scene with no Elements, a Dialogue whose speakers are not stored participants, a one-speaker and
  a three-speaker dialogue, two title-only Element blocks, a populated role, and two blank roles. The
  development-data registry gained a `:scene` scope, so a Scene-owned record declares its `scene:`
  and the loader resolves its Universe through it, groups Element positions inside their own Scene,
  and keeps the reference order Scene → SceneElement → SceneCharacter.
- **[fixed]** A system-test click delivered before Stimulus and Turbo had connected was silently
  dropped on some machines, so a case that had not waited for the page to be interactive failed for
  a reason that had nothing to do with the flow under test — the existing Scene tests failed this way
  on a clean checkout. `ApplicationSystemTestCase#visit` now waits for the `stimulus-loading`
  readiness signal after every navigation, so the wait lives in the base class instead of in each
  case.
- **[security]** Both new endpoints refuse an HTML mutation with `406` **before** anything is
  written, refuse a mutation without a valid CSRF token with `403` and write nothing, and resolve
  every record through the authorized Universe → Story → Scene path, so a foreign Scene, Element,
  presence link, or Character is a `404` rather than a cross-scope write. A same-Universe speaker or
  presence target is proved in the model, in the controller, and by real foreign keys plus a unique
  pair index in the database.
- **[docs]** `docs/architecture.md`, `docs/data_model.md`, `docs/universe_maker_conventions.md`,
  `docs/visual_design.md`, `docs/development.md`, and
  [ADR 0007](adr/0007-story-owned-scenes-and-elements.md) record the delivered slices, the
  hybrid response split, the two flat ordered sequences, the participation union, and the manual
  verification steps. `docs/known_quirks.md` findings 22 and 23 now name the second flat sequence
  and the two new constrained join tables.
- **[chore]** New client-side coverage: `test/javascript/scene_element_form_controller_test.js` and
  five cases for the shared modal controller's `move` action, bringing the Bun suite to 75 cases.

- **[added]** Closed known quirk 33 with a real client-side pipeline, recorded as
  [ADR 0012](adr/0012-client-side-verification-and-csrf.md). The Stimulus controllers now have
  unit tests on Bun's built-in test runner (`bun run test:js`, 62 cases in `test/javascript/`) that
  run in a happy-dom DOM, and Biome (`bun run lint:js`) checks them and the controllers in a new
  `js-check` CI job. `test/javascript/setup.js` provides the DOM and stubs `@hotwired/stimulus` and
  `bootstrap`, because the application serves both from the import map rather than `node_modules` —
  the tested controller is the file the browser loads, with no second copy of the framework.
- **[added]** `test/javascript/no_html_sink_test.js` fails when a new
  `innerHTML`/`outerHTML`/`insertAdjacentHTML`/`document.write` sink appears in `app/javascript`
  without a reviewed exception, so the DOM-API-only rule behind the resolved DOM-XSS finding is
  enforced rather than advisory.
- **[fixed]** Three defects the new unit tests found in the code they were written for. Cancelling
  an inline taxonomy rename restored the author's unsaved text instead of the name the server had
  rendered, so a row could show a name the database did not have. A `belongs_to` error keyed on
  `:parent` was labelled `parent` instead of the editor's own **Parent tag** label, even though the
  message was placed on the right control. A `422` body whose `errors` was not an object was read as
  an error on an attribute literally called `errors` instead of as a response that explains nothing.
  Each has a unit test, and the cancelled-rename case also has a browser regression.
- **[fixed]** The taxonomy editor's `fetch` always sent an `X-CSRF-Token` header, so a page without
  the meta tag would have sent the literal string `undefined` and been refused as an invalid token
  rather than a missing one. It now omits the header, as the flat-list modal already did.
- **[security]** A mutation that arrives without a valid CSRF token is now refused as a refusal
  rather than as a validation failure: `ApplicationController` answers `403` for a JSON request
  whose token Rails rejects, so the shared editor says the change was refused and keeps the author's
  input instead of reporting that the server explained nothing. `test/controllers/csrf_mutation_test.rb`
  and `test/system/csrf_token_test.rb` turn forgery protection on for their own window and prove
  that the page's `csrf-token` meta tag is sent by both `fetch` implementations, accepted by the
  server, and that a missing or forged token is refused with nothing written — the browser cases by
  removing the meta tag, the request cases by replaying the token a real page published.
- **[docs]** `docs/known_quirks.md` now holds only open findings. Every "former finding was fixed"
  paragraph was removed and its history already recorded in `docs/delivery_history.md`, the dated
  follow-up verification log moved there as a **Verification history** section, and the 2026-09-24
  audit baseline is labeled as the evidence behind the findings rather than a capability list.
  Quirk 33 itself moved to `docs/delivery_history.md`. The rules stay in `AGENTS.md` and are now
  stated in the file itself: a fixed entry is moved whole, and nothing about it is left behind.
- **[docs]** `docs/development.md` documents the client-side commands, the test layout, and the
  `js-check` job; `docs/architecture.md` records the test-environment CSRF rule and the token in the
  editor data flow; `docs/universe_maker_conventions.md` states the client-side rules every editor
  follows.
- **[chore]** Biome's first run reported twelve real problems, all fixed here: two self-assigning
  `window.location.href = window.location.href` reload fallbacks became `window.location.reload()`,
  and ten `forEach` callbacks that returned a value gained braced bodies. Linting is deliberately
  not formatting — the controllers keep their hand-written style.
- **[chore]** `@biomejs/biome` and `@happy-dom/global-registrator` are the project's first
  development-only JavaScript dependencies, pinned through the committed `bun.lock`;
  `bun install --frozen-lockfile` is clean, and `bun audit` reports no vulnerabilities across 116
  packages.

### 2026-09-26

- **[fixed]** Closed known quirk 18 — a rejected mutation now explains itself in every editor
  instead of only announcing that something went wrong. The taxonomy tree's modal editor renders the
  server's `422` the same way the flat-list modal does: a focused `danger` summary plus the message
  on the control that caused it, with an association error (`parent`) resolved to the `parent_id`
  field it belongs to. Its single-field paths — inline rename, create, move, delete — now announce
  the server's own message instead of a generic sentence, and the editor claims focus back when a
  rejection arrived while the modal was still opening.
- **[fixed]** Closed the other half of quirk 18 for the two HTML-flow modal workspaces. Relations and
  ownerships re-render their index after a refused submission, so they now render the new shared
  `shared/_error_summary` twice: once on the page the author lands on, once inside the editor, and
  they serialize the rejected values into the trigger that reopens it — the **Add** trigger for a
  rejected create, and only the row being edited for a rejected update. A refused form no longer
  has to be retyped from scratch. The same summary is now the one shared model error summary, used by
  the flat-page forms as well.
- **[fixed]** Closed known quirk 32 — the browser suite had only covered the taxonomy tree and the
  Scenes workspaces, and its one flat-list test passed even while its mutation was committed and
  answered `406`. Each previously uncovered journey now has focused coverage: a rejected relation
  that reopens with its values, an ownership created through the modal, the row and editor at a 390px
  viewport, granting and refusing universe access (including a read-only member's access notice and
  the admin-only Members page), the whole password-reset journey with its mismatched-confirmation and
  invalid-token paths, and a rejected taxonomy edit. The suite grew from 39 to 50 browser tests.
- **[fixed]** Two defects in this work were found only by the browser coverage and are fixed here.
  A new taxonomy controller method initially reused the name of an existing one, silently replacing
  its label builder, so every taxonomy editor raised a `TypeError` and no modal opened — the
  symptom looked like flaky browser input rather than a name collision. And Bootstrap's focus trap
  focuses the dialog when a modal finishes opening, so a save rejected during the opening transition
  lost the error summary's focus.
- **[chore]** Post-mutation browser assertions now use a shared `REFRESH_WAIT` in
  `ApplicationSystemTestCase`: a mutation ends in a full same-URL navigation, so the first assertion
  after one waits ten seconds instead of Capybara's two. It only changes how long a passing refresh
  may take.

- **[added]** Completed backlog item 11.5, the shared modal reliability slice that Scene Elements
  depend on, recorded as [ADR 0011](adr/0011-modal-json-mutation-contract.md). A modal page now
  declares its own mutation contract with `data-modal-form-response-value`, and the flat-list modal
  (`modal_form_controller.js`) submits JSON itself: the form's own field names go out as
  `application/x-www-form-urlencoded` with `Accept: application/json` and the CSRF token, and the
  verb comes from the form's `_method`, so create and update share one path. Relations and
  ownerships keep the documented HTML redirect/re-render flow and declare `html`; nothing is
  intercepted there. `test/controllers/modal_json_contract_test.rb` pins the declared mode, the error
  region, the submit target, and the row's delete control for all five modal workspaces, so a new
  page cannot drift back to the old submission.
- **[added]** A rejected save is now visible, explained, and recoverable in the modal it came from. A
  `422` error hash is rendered as a focused `danger` summary at the top of the modal body **and** next
  to the control that caused it, with `aria-invalid` and `aria-describedby`; a record-level message
  and a rejection with no field of its own are summarized only. A model reports an association
  rejection on the association (`before_event`) while the form field is the foreign key
  (`before_event_id`), so both spellings resolve to the same control — the "an event cannot point at
  itself" rejection now appears on **Happens before**. While a request is in flight the submit button
  is disabled with a spinner and the form is `aria-busy`; a request that never reached the server, a
  `403`, a `5xx`, and an unreadable body each report their own wording. The modal stays open with
  the entered values, and the error summary keeps focus: a save rejected while the modal is still
  opening does not lose the summary to Bootstrap's own focus trap, and a submit button that has just
  been disabled does not pull focus back to the dialog. Eight browser regressions cover the whole
  path, including a 390px viewport.
- **[added]** A mutation that never went through a form — a row delete — or a request that failed
  outside a modal now reports itself in one page-level live region rendered by the layout beside the
  flash messages: a short confirmation is visually hidden and only announced, a failure renders a
  visible alert and takes focus, and the refreshed page starts empty again.
- **[changed]** Delete in a JSON-only workspace is a first-class mutation instead of a Turbo form
  against a `204`. `shared/_row_actions` takes an explicit `delete_via:`: a JSON row's Delete is a
  button the modal controller issues, with the same mandatory consequence copy in
  `data-modal-form-confirm`, and a `404` is treated as "already gone" and refreshes rather than
  reporting a failure. After any successful create, update, or delete the controller performs a
  same-URL Turbo visit, so rows, page counts, and cached sidebar counts come from one fresh server
  render rather than a local update that can drift.
- **[changed]** A JSON-only mutation controller can no longer commit behind its own error. The new
  `RequiresJsonMutationFormat` concern gives one guard, added to `CharactersController`,
  `ItemsController`, `EventsController`, and `SceneTagsController` (which had its own copy), that
  answers `406 Not Acceptable` for a request that does not ask for JSON **before** anything is
  written, as an explicit `before_action` so the callback order stays visible. The response matrix
  itself is unchanged.

- **[fixed]** The flat-list modal committed a write and then answered `406 ActionController::UnknownFormat`,
  so a browser create or update saved the record, showed no error, and duplicated the record on a
  retry. Validation failures now reach the form instead of disappearing.
- **[fixed]** Deleting a row in Characters, Items, or Events left the row and the counts in the DOM
  until a manual reload, and a second click could target a missing record. The row is now removed and
  the page and sidebar counts refreshed from the server.
- **[fixed]** Two smaller defects the new browser coverage found. Opening the editor filled Rails'
  hidden companion field instead of the visible multi-select, so a tag picker looked empty in the
  modal even though the record had tags. And a multi-select whose name already ends in `[]` was given
  a second `[]`, which made the "clear the last tag" blank unparseable, so removing the last tag left
  the stored assignment in place; an empty multi-select now sends exactly one explicit blank value.
  The old Character smoke test could also pass on a committed-but-`406` write; the row now only
  appears after a real `201`, and the new regressions assert the refreshed counts.
- **[added]** Completed backlog item 11.4.1, part (b) — the Scenes workspace gained a **Find scenes**
  search area, because a story can hold hundreds or thousands of scenes. The new `SceneFilter` value
  object owns the whole query contract on the canonical index URL: `q` (case-insensitive text over
  the title and short description, with `%`/`_` matched literally), `section_id` (a Section of this
  story or the explicit `ungrouped` group), `scene_tag_id` (a Scene Tag of this story — the scene
  "type" label, since `Scene` has no type column), and inclusive in-world `from`/`to` **days**. A
  filter value that cannot be used is dropped and reported on the page instead of quietly emptying
  the list: a Section or Scene Tag from another story, or a date that is not an ISO day. A scene
  without an in-world time is never inside a date range. Filtering is reading, so the search area is
  rendered for writers, read-only members, and guests on a public universe and adds no mutation
  control. Active filters stay in the URL, a plain form submission is redirected once to the
  canonical query, and a reorder or delete inside a narrowed list returns to the same filter.
- **[added]** The filtered list keeps the story's canonical meaning. The narrative-position badge and
  the "of N" total come from one aggregate query over the whole sequence rather than from the
  filtered rows, and Move up/Move down are disabled from the story's real first and last position, so
  a narrowed list can neither renumber a scene nor disable a move that has a neighbour. A filter that
  matches nothing now has its own empty state — **No scenes match these filters**, with the active
  filters repeated and a **Clear filters** action — which is never reused for a story without scenes.
  Added value-object, request, helper, and browser coverage, including a guest filtering with the
  keyboard alone at a 420px width.

- **[changed]** The Sections workspace **Move scene** form now offers only the ungrouped scenes its
  own surface lists, and its source selector is labelled **Ungrouped scene** so the control matches
  the block it lives in. This supersedes the same-day 11.4.1(b) note below that the form offered
  every scene of the story: a grouped scene is now put back to Ungrouped from its own Section's page,
  where the scene editor carries the Section selector, so nothing became unreachable. The form is not
  rendered at all when every scene is grouped, instead of offering an empty selector. Request and
  browser coverage now assert that a grouped scene is never offered, that the badge states the
  subset, and that the ungroup path goes through the scene editor.
- **[changed]** Completed backlog item 22. The top bar is now three links and the account menu, with
  no switcher dropdown: **Universe Maker** is the brand and the landing page, and **Universe: …** /
  **Story: …** are plain links to the current universe page and the current story page. A scope link
  carries `.active` together with `aria-current="page"` only on the page it points at, so the bar
  never claims a scope that is not being viewed, and the story link exists only while a story is
  current instead of rendering a "Select" placeholder. Changing universes and creating one happen on
  the landing page, and changing stories happens on the universe page, which lists them with an
  **Open** action each; because removing the Story dropdown would otherwise have lost the only
  create entry point, the universe page header gained **New story** for writers, and the navbar's
  now-dead `nav_universes` helper was removed, so the top bar issues no query at all.
- **[changed]** Completed backlog item 23. Every list row now has one shape: a plain-text name with
  its tag badges and, where a count exists, a `.record-count` pill on the left, and a right-hand
  group holding an always-visible **Details** link followed by an always-visible `[…]` action menu.
  Locations, Sections, and every tag tree lost their hover-only `opacity: 0` menu, and the Scenes
  list gained the **Details** link every other list already had, so a read-only member and a guest
  can reach a scene's page from the list. The count is no longer part of the Details label: it is
  rendered by the new `record_count_badge(count, label)` next to the name it belongs to, which keeps
  the link label short in a long list and makes counts comparable across rows. The taxonomy node
  serializes the count onto the node, so cancelling an inline
  rename rebuilds the rename button with the count intact instead of silently dropping it.
  Browser coverage pins the no-hover visibility of both halves of a row, the count's return after a
  cancelled rename, and the read-only Scene row.
- **[changed]** Completed backlog item 11.4.1, part (b) for the Sections workspace. A Section is a
  group, not a record with a scenes list of its own, so the surface below the tree is now
  **Ungrouped scenes**: it lists only the scenes that belong to no section, says how many are grouped,
  and points at each Section's own page (already shipped) for the rest. Grouping a scene therefore
  removes it from that list instead of duplicating it, and the selector-driven **Move scene** form
  still offers every scene of the story because regrouping is how a grouped scene comes back. The
  `scenes/_section_outline` partial is now `scenes/_ungrouped_scenes`, and `SectionPaths#ids` exposes
  the ids the list already loaded so a filter value can be validated without a second query.

- **[fixed]** A count on a row now says what it counts instead of showing a bare figure. The taxonomy
  and Section pills read `Family Nielsen (4 characters)` and `Episode 1 (3 scenes)` rather than `4`
  and `3`, because a number beside a name is ambiguous as soon as a list has more than a few rows.
  `record_count_text(count, label)` formats it and `record_count_badge(count, label)` renders the
  pill; the visible text is the pill's own accessible name, so nothing is announced twice, and the
  tree controller still restores the pill from server-formatted text when a rename is cancelled. The
  **Ungrouped scenes** badge above that list likewise reads `3 ungrouped scenes` rather than `3`, so a
  subset count is never mistaken for the story's own scene count.

- **[docs]** Updated every place the list-row contract is written down after the count-label and
  Sections-workspace changes, so the count pill, the ungrouped-only move form, and the badge wording
  are described the same way in each: `docs/architecture.md` (the "List rows" section and the
  Sections-workspace paragraph), `docs/universe_maker_conventions.md`, `docs/visual_design.md` (its
  list-row rules, the taxonomy-tree row, the Scene workspace, and the accessibility list),
  `docs/data_model.md`, `docs/development.md`'s manual checks, the ADR 0007 execution note, and the
  `TaggedRecordCounts` / `tags_helper` comments. The same-day 11.4.1(b) changelog entry is left as
  written and the new entry above states what superseded it.
- **[docs]** Recorded the delivered slice in the Scene architecture (a new "The story's Scene list is
  filtered, never re-ordered" section), the conventions, the visual design, the development guide,
  and an ADR 0007 execution note that states how the "separate grouped outline" decision is now
  implemented. `db/data/README.md` and the development guide's manual verification steps describe the
  new sample data, the search area, and the ungrouped-only Sections list.
- **[docs]** Adopted the known-quirks discipline for the shared backlog: `docs/backlog.md` now holds
  pending work only, and finished work leaves it. The rule is written into the backlog header,
  `AGENTS.md`, and `docs/README.md`: in the change that delivers an item, add the dated changelog
  entry and then delete the item, with no "completed" prose, archive heading, or status marker left
  behind. The changelog is the only record of delivered work. Remaining item numbers are never
  renumbered or reused.
- **[docs]** Cleaned the backlog accordingly. Removed the already-finished items 12 (taxonomy modal
  XSS/stale state), 13 (taxonomy tree insertion and reordering), 21 (taxonomy editor visuals), 22
  (details pages for every element and tag), and 23 (navigation/sidebar visual pass), plus the
  delivered write-ups for Epic 11 slices 11.0-11.4 and the finished 11.4.1(b) sub-bullet; all of
  them were already recorded in the 2026-09-25 changelog entries. The open work is unchanged: items
  2-11, 11.4.1, slices 11.5-11.10, items 14-20, and the FUTURE WORK list. The remaining references
  to slice 11.0 now cite ADR 0007 and the epic's target domain model, which also states the
  one-or-more-speaker rule for Dialogue directly, and the epic's definition of done now says a
  delivered slice is deleted from the delivery-slices list after its changelog entry.
- **[docs]** Dropped the now-done backlog pointers from `docs/architecture.md` and from the
  `SectionsController#show` and `sections/show.html.erb` comments; they described shipped behavior
  as pending. No application behavior, schema, or data changed.

- **[chore]** Reworked the Dark `db/data/dark/scenes.yml` sample data (12 scenes) so grouping and
  narrative order are visibly different things: three scenes share Season 1 / Episode 1, three are
  ungrouped — including one told last but set in 1953 and one unfinished title-only scene — and each
  remaining section keeps a single scene. Two scenes now also share one Event, and the loader tests
  assert the grouped/ungrouped shapes and the flashback ordering.

### 2026-09-25

- **[added]** Completed backlog item 22. Every standard element and every element tag now has its
  own read-only details page — Character, Location, Item, Event, Relation, Ownership, Section, and
  the Character, Relation, Location, Event, Item, Ownership, Section, and Scene tags. A content page
  identifies the record and states which related information will appear later; a tag page lists the
  records carrying it; a Section page lists the scenes grouped under it, each still showing its
  narrative position (this also completes backlog 11.4.1(b)). Every flat-list row and taxonomy node
  renders a `Details (N records)` link that repeats the record name and count in its accessible
  name, and the new pages are composed from the shared `record_details`, `detail_facts`,
  `detail_section`, and `tagged_record_list` partials so each record type can keep adding
  information to the same URL. Details pages are HTML-only, guest-readable on a public universe,
  and render no mutation control; a record from another universe or story is a 404.
- **[added]** `HasManyTags#tagged_records` (the scoped inverse association, ordered by name) backs
  each tag's page and cannot disclose another universe's or story's records.
  `TaggedRecordCounts.for(tags)` answers "how many records carry each tag" with one grouped query,
  because the scoped HABTM sides have an instance-dependent scope and cannot be eager loaded or
  grouped through Active Record; the Section tree's scene counts come from one
  `group(:section_id).count`. `Relation#display_string` and `Ownership#display_string` fall back to
  their two endpoints, so a link record with its optional name still has a readable label in row
  actions, delete confirmations, and its details page.
- **[added]** Completed Epic 11 slice 11.4, Scene Tag taxonomy and assignment. Added the
  story-scoped `SceneTag` schema/model and constrained `scenes_scene_tags` join, registered the
  model and story-scoped routes, and exposed **Configuration → Tags → Story Tags → Scene tags** as
  a hierarchical, colored, JSON-mutation taxonomy workspace alongside Section tags. Scene Tag
  mutations reject non-JSON requests before the positioned service can commit a record.
- **[added]** Scene Details and the canonical Scenes list now show preloaded Scene Tag badges, and
  the single HTML Scene editor can assign or clear optional same-story tags without changing
  narrative position. Public read, private read/write/admin authorization, same-story validation,
  untagged title-only Scenes, and the existing taxonomy DOM/accessibility hardening are preserved.
- **[added]** Added model, request, authorization, routing, development-loader, helper, and focused
  browser coverage for the new taxonomy and assignment paths; updated the Scene architecture, data
  model, conventions, visual design, development guide, ADR execution note, and known-quirk boundary.
- **[added]** Completed Epic 11 slices 11.2 and 11.3, the Scene references and Section grouping
  work. A schema-only `AddSceneReferencesToScenes` migration added the optional `section_id`,
  `event_id`, and single-point `datetime` to `scenes` with real foreign keys, a `datetime` column
  using Event-compatible storage, and a `[story_id, section_id]` index beside the existing
  narrative-order index.
- **[added]** `Scene` now belongs to an optional `Section` (same Story) and an optional `Event`
  (same Universe). Same-Story and same-Universe scope is validated in the model, so a malformed
  `section_id`/`event_id` renders a documented `422` field error through the ordinary editor instead
  of a foreign-key `500`, and an unparseable in-world time is reported rather than being silently
  cast to `nil`; the editor re-renders the submitted value so a rejected entry is never cleared.
  The event link and the in-world time stay fully independent, and several Scenes may reference the
  same Event.
- **[added]** The Scene editor gained **Organization** and **In-world time** fieldsets (Section
  selector with **Ungrouped** and depth-indented Section paths, Event selector with **None**, and a
  `datetime-local` field) plus explicit copy separating narrative order from in-world time, and a
  URL-backed **Scene Details / Characters / Items / Locations** tab shell. The three not-yet-routable
  tabs render as `aria-disabled` placeholders, so no tab ever links to a route that does not exist.
  Scene Details is now the canonical inspectable page for the group, the linked event, and the
  formatted in-world time.
- **[added]** Section grouping shipped with two complementary paths, as ADR 0007 specifies: the
  Scene Details form assigns a Scene to **Ungrouped** or one Section, and the Sections workspace
  gained a **Grouped scenes** outline that keeps the existing taxonomy tree. One selector-driven
  form (`PATCH /u/:universe_slug/s/:story_id/scenes/group`) moves a Scene between Ungrouped, a
  Section, and another Section; the target is resolved through the current Story, so a foreign or
  unknown Section is a `404` and the flash always states that the narrative position did not change.
  Drag-and-drop is not offered, so the move works by keyboard and on touch.
- **[added]** `SectionPaths` builds every root-first Section ancestor path and the depth-indented
  selector options from one ordered query, so list pages never walk ancestors per Scene. The global
  Scenes list now labels each row with its nested Section path or an explicit **Ungrouped**
  indicator, and grouping provably never changes `position`.
- **[added]** Completed Epic 11 slice 11.1, the core Scene vertical slice: a schema-only `scenes`
  migration (real `story_id` foreign key, indexed `position`, `slug`) and `Scene` model with a
  required Title, optional short description, and no `parent_id`. A Story now owns its contiguous
  narrative-order Scenes, maintained transactionally in flat mode by `PositionedResourceOrder`
  with the Story as scope owner.
- **[added]** Added story-scoped Scene routes and `ScenesController` on the HTML redirect/re-render
  flow: the canonical `/u/:universe_slug/s/:story_id/scenes` list with narrative-position badges,
  short-description previews, a full add/edit/delete journey, the stable Scene editor shell
  (Scene Details is the canonical inspectable page and one shared `_form` is the only editor), and
  a member `move` action driven by keyboard- and touch-operable Move up/Move down controls that
  are disabled at the sequence boundaries. Section/Event/datetime, tags, Elements, and world links
  are intentionally not routed yet.
- **[added]** Populated the disposable LOTR development universe with world-building sample data so
  every content model is exercised: 7 characters and 8 character tags, 12 hierarchically nested
  locations and 6 location tags, 5 items and 5 item tags, 5 relations with symmetric/asymmetric
  relation tags, 5 ownerships with date ranges, and 6 events forming a chained timeline with event
  tags. Added loader coverage asserting the counts, tag and location parentage, ownership links,
  and the event chain.
- **[added]** Created this date-based `CHANGELOG.md` and added a standing rule to record every
  future code, site, data, test, documentation, configuration, security, and tooling change.
- **[added]** Implemented ADR 0008's registry-driven development universe loader: shared model
  order, strict YAML/file/reference/scope validation, normalized sibling positions, explicit
  `db:demo:check/load/reset` tasks, and common YAML data for Dark and LOTR.

- **[changed]** Moved **Configuration** out of the left workspace sidebar and into the right
  utility sidebar, which was renamed from **Settings** to match. **Tags** now opens the shared
  taxonomy workspace from the right column, beside the admin-only **Members** access manager, and
  the left column is left with the two universe/story scope blocks only. The right sidebar's
  **Universe tools** block became a real `sidebar-context--tools` scope header wearing the muted
  green `--um-scope-tools` pair, so all three scope blocks now read the same way; the section-header
  hue moved from a `.right-sidebar` container selector to the explicit `sidebar-section--tools`
  modifier already used for the other scopes. **Tags** is rendered unconditionally, so a guest or
  read-only member keeps the taxonomy entry while **Members** stays admin-only.
- **[changed]** Completed backlog item 21, the taxonomy editor's visual pass. A taxonomy row now
  carries only the name, the **Details** link, and one overflow menu holding Add child, Insert
  before/after, Move up, Move down, Edit, and Delete. Move up/Move down became disabled menu items
  at the sequence boundaries instead of row buttons, the name is sized to its own text so only
  hovering the name itself starts an inline rename, and the tree's first insert target no longer
  hangs over the hint paragraph. The reported "the tag disappears when I rename" behavior was not
  reproducible on the current tree (an inline rename sends only `name`, and the modal editor
  re-populates the tag selector from the record's own values), so it is now locked in by a
  permanent browser regression for both paths instead of a code change. The Stimulus controller's
  dead JavaScript copy of the row builder was removed, so the row layout has one owner.
- **[changed]** Completed backlog item 23. Placeholder navigation is flat disabled gray with no
  hover emphasis, matching its `aria-disabled` semantics. The universe page replaced the "Story
  collection" card with the universe's actual story list, each with an **Open** action, and keeps
  **All stories** in the header; the "Browse stories" button was removed because the list it led to
  is now on that page, and the page reuses the navbar's memoized story list so it adds no query and
  no `COUNT`. The left sidebar is now three scoped blocks — current universe context, Universe
  Bible, current story context, Story workspace, Configuration — where each context is followed by
  the section it introduces: universe blue, story muted crimson (deliberately not the danger red
  reserved for destructive actions), and Configuration plus the right utility sidebar green.
- **[changed]** `UniverseScopeResolver` is now the single answer to which universe owns a record;
  `Ability#universe_for` and `ApplicationHelper#universe_for_record` both delegate to it instead of
  duplicating the walk, and it resolves Scene-owned and Section-owned records through their owner.
  A model nested deeper defines its own `#universe` delegation.
- **[changed]** Deleting a Section or an Event now nullifies its Scene references instead of being
  silent about it, and the Story, Section, and Event delete confirmations use the mandatory ADR 0007
  consequence templates. Deleting a shared record still never removes a Scene.
- **[changed]** The shared tree accepts a per-node `confirm_message` and a `read_only_empty_description`,
  and the shared row actions accept a `confirm_text`, so destructive copy and read-only empty states
  come from the server. The Sections workspace read-only empty state no longer tells a read-only
  member to add or drag sections.
- **[changed]** `shared/_content_tabs` can render a tab without a destination as an `aria-disabled`
  placeholder, which keeps a workspace tab from becoming a dead link.
- **[changed]** The left-sidebar **Scenes** entry is now a real story-scoped link with its own
  cached count while a Story is selected, and stays an `aria-disabled` placeholder with the
  existing "select a story" prompt when no Story is current — it never falls back to the first
  Story. The story overview links to both Sections and Scenes.

- **[fixed]** Corrected the `UniverseDataLoaderTest` Dark story-name expectation to
  `Netflix Dark`. Commit `0a236a9` renamed the `dark` universe's development story to
  `Netflix Dark` (slug `netflix-dark`) in `db/data/dark/stories.yml` but asserted the lowercase
  `netflix dark`, so the full `bin/rails test` run had one standing failure since that commit. Only
  the assertion was wrong; the manifest name and slug were already correct and are unchanged.
- **[fixed]** Stopped `DevelopmentDataTasksTest` from calling `Rails.application.load_tasks` once
  per test. That call re-ran the Rakefile and re-loaded every bundled gem's rake files, and gem
  rake files are not idempotent, so each parallel `bin/rails test` worker re-defined
  `Cssbundling::Tasks::LOCK_FILES` and printed `already initialized constant` warnings. The test
  now loads only this application's own `lib/tasks/*.rake`, memoized once per process, which still
  registers `db:demo:check`, `db:demo:load`, and `db:demo:reset`. `bin/rails test` output is now
  warning-free; the registered task set and every assertion are unchanged.
- **[fixed]** `MaintainsSiblingPositions` no longer assumes a `parent_id`: flat sequences omit the
  ordering parent entirely, so a parentless flat record works through the shared service.
- **[fixed]** Gave `Story` two separate sidebar count cache entries. `menu_scene_count` uses its own
  `cache_scope`, so adding a second scalar metric can no longer overwrite the section count;
  `InvalidatesMenuCounts` takes an optional `cache_scope:` for exactly this case.
- **[fixed]** Added ADR 0009 and `PositionedResourceOrder`: positioned controller mutations now
  maintain hierarchical and explicitly flat sequences transactionally across create, move,
  reparent, and destroy, with focused service/controller tests and flat development-data metadata.
- **[fixed]** Completed backlog items 12 and 13: taxonomy parent/tag options and counts no longer
  remain stale, boundary insertion uses the actual list, native rename supports Enter/Space, and
  Move/Insert controls plus touch-visible targets provide non-drag editing. Added ADRs 0010 and
  focused keyboard/touch/system regressions.
- **[fixed]** Hardened event temporal references with same-universe validation, model and database
  self-reference checks, and safe cleanup when referenced events are deleted.
- **[fixed]** Hardened the development loader after review: reset tasks guard before any drop,
  environment overrides are test-only, association types/targets are validated, file/position
  contracts are strict, and incomplete schemas can be repaired by the reset path.

- **[security]** Registered `Scene` in the `Ability` content registry; Scenes resolve their Universe
  through `scene.story.universe`, so public read stays open to guests while every mutation still
  requires the shared universe read/write/admin policy. Cross-scope story/scene lookups return 404.
- **[security]** Removed `.kamal/secrets` from Git tracking, added an ignore rule and CI guard,
  restricted the preserved local file to mode `0600`, and documented that master-key rotation and
  history cleanup remain owner actions. The secret value was not read or changed.
- **[security]** Redacted password-reset tokens from Rails request paths, added no-store/no-referrer
  reset headers, strong-parameter validation, and regression coverage for blank resets and rendered
  multipart mail.
- **[security]** Made production mail/URL/SMTP settings explicit and fail-closed, enabled HTTPS
  redirects/HSTS behavior, restricted the production host allowlist, and marked the session cookie
  `Secure`; added mailer, cookie, and production-configuration coverage.
- **[security]** Rebuilt taxonomy dynamic fields and nodes with DOM APIs instead of `innerHTML`,
  added hostile-name browser coverage, and refreshed server-rendered taxonomy state after every
  successful mutation.
- **[security]** Added machine-readable Tom Select version metadata to the local importmap pin and a
  regression test, so `bin/importmap audit` includes Tom Select 2.6.2 instead of skipping it.
  Complete Bun/npm graph, vendored-file provenance, and Dependabot coverage remain separate follow-up
  work.
- **[security]** Hardened the authentication and request lifecycle: stale authentication cookies
  are invalidated, remembered story context is cleared at account boundaries, and password resets
  safely invalidate the current browser session.
- **[security]** Made the universe visibility flag explicit and non-null, centralized
  public/private read-write-admin authorization, and enforced same-universe/same-story scope on
  tag associations and reads. Private-universe non-members now receive the same 404 response as
  an unknown universe.
- **[security]** Removed development data from `db:seed`/`db:prepare` and added environment and
  confirmation guards to destructive development database tasks; CI now validates checked-in data
  manifests instead of replanting demo records.

- **[docs]** Updated the architecture, conventions, visual design, and development docs for the
  sidebar move: the left workspace sidebar is two universe/story scope blocks, and the right
  utility sidebar is the tools scope with a green **Universe tools** context block followed by
  **Configuration** (Tags plus the admin Members manager) and the reserved Collaboration,
  Analytics, and AI groups. The two left context blocks now state only their scope and the current
  name, so the docs no longer promise a visibility/access/story-count line under the universe name
  or section/scene counts and a description under the story name; those facts live on the navbar
  and the story's own pages.
- **[docs]** Separated consecutive date sections with a blank line, so every `##` heading is
  surrounded by one. The regrouped layout had left a date's last entry flush against the next
  heading; the blank-line rule is now "between label groups and between dates, never inside a
  group".
- **[docs]** Regularized this file's layout: entries inside a date are now grouped by label in the
  legend order, and the only blank line inside a date is the one between two label groups. The
  earlier free-floating blank lines existed solely under 2026-09-25, where they separated work
  batches (epic slices) rather than anything structural, and one of them was doubled by accident.
  All 106 entries were reordered only; no entry text, date, or label was changed.
- **[docs]** Removed the completed backlog item for the explicit development universe-data loader
  after verifying the delivered state: `Development::UniverseDataRegistry`/`UniverseDataLoader`,
  the guarded `db:demo:check/load/reset` tasks, and YAML-only `db/data/dark` and `db/data/lotr`
  manifests, whose `db:demo:check` runs both pass. Remaining backlog numbers were intentionally
  left unchanged, and the two internal "backlog item 1" references in the Scene slices now cite
  [ADR 0008](adr/0008-explicit-development-universe-loader.md) directly. No application code,
  schema, or data changed.
- **[docs]** Updated the architecture, data model, conventions, visual design, and development docs
  for the two slices, marked backlog items 11.2 and 11.3 complete, and refreshed the known-quirk
  entries for optional-reference errors and ownership-scope resolution.
- **[docs]** Made the demo-YAML lifecycle explicit across contributor and agent guidance: every
  add/delete/update under `db/data/**/*.yml` must be validated and followed by a local development
  database reset (plus create-only loads for any additional universes wanted locally). YAML is the
  source of truth, UI-only records are intentionally discarded, and loaded rows must be verified
  before demo data is reported as available.
- **[docs]** Distilled the 2026-09-25 DataFactor report into the agent guide, a durable quality
  guidance document, ADR 0006, focused backlog items, and verified follow-up quirks. The guidance
  keeps the report directional, reconciles stale health/lockfile signals, prioritizes real tested
  work over score gaming, makes security, privacy, and development-data boundaries explicit, and
  clarifies the destructive `db:restart` warning in the root README.
- **[docs]** Completed Epic 11 slice 11.0 as a documentation-only decision: ADR 0007 fixes
  story-owned narrative ordering, the Scene/Scene Element field contract, independent Event/time
  references, URL-backed workspace and JSON/HTML response boundaries, Section grouping, and the
  detailed deletion confirmations. No Scene schema, routes, controllers, views, fixtures, or demo
  data were added.
- **[docs]** Clarified the slice 11.0 review findings: Scene uses one Event-compatible datetime
  point, shared-record deletion copy now discloses existing dependent destroys, Scene destroy is
  explicitly HTML, and flat ordering must extend the existing positioned-controller concern rather
  than bypass it.

- **[chore]** Added a focused browser test for the sidebar scope hues: each context block must
  share the computed background of the section it introduces, the three scopes must stay
  visually distinct, and the right utility sidebar's context must be the greenish one. The
  navigation and workspace-tab integration tests now look for **Tags** in the right sidebar,
  including a guest case that keeps **Tags** while **Members** stays admin-only, and the record
  details browser test asserts each left context block by its scope label and current name instead
  of by the removed counts and description.
- **[chore]** Added model, request, routing-independent, and focused browser coverage for the new
  details pages, the Details links and their counts, `TaggedRecordCounts`, `tagged_records`, and
  the sidebar structure; updated the architecture, conventions, visual design, data model,
  known-quirk annotations, and backlog entries. The taxonomy system tests now wait for Stimulus's
  `stimulus-loading` readiness signal before clicking, instead of racing the connection.
- **[chore]** Added Scene Tag fixtures and connected nested/tagged/untagged Dark and LOTR
  development data, updated the shared loader registry, and verified both `db:demo:check` manifests.
- **[chore]** `Development::UniverseDataRegistry` loads `Scene` after `Event` so a Scene can reference
  a shared universe event, and the loader proves a Scene's Section belongs to the same story before
  writing. `db/data/dark/scenes.yml` and `db/data/lotr/scenes.yml` now exercise grouped, ungrouped,
  event-only, datetime-only, and shared-event Scenes, and the local development database was rebuilt
  and verified.
- **[chore]** Documented that editing an applied migration silently does nothing on a fresh
  database in this project: Rails 8.1's `initialize_database` loads `db/schema.rb` when the database
  has no `schema_migrations` table, so the Scene references needed a new migration. The finding and
  its consequence are recorded in `known_quirks.md` and `development.md`.
- **[chore]** Renamed the main development story in the `dark` universe to `netflix dark` (slug
  `netflix-dark`) and updated every story-scoped YAML reference so the universe and story are
  distinct in the UI.
- **[chore]** Added `scenes.yml` development data for the Dark (8 scenes) and LOTR (5 scenes)
  universes, including a title-only scene and explicit narrative positions, registered `Scene` as
  a flat story-scoped position group in the development-data registry, and added scene fixtures.
- **[chore]** Added model, request, routing, ability, menu-count, ordering-service, and browser
  coverage for the slice, and updated the architecture, data model, conventions, visual design,
  development, backlog, and known-quirks documentation.

- **[planned]** Documented the Epic 11 Scenes domain model, UX contract, delivery slices, tests,
  and development-data requirements in the shared backlog; the feature is not implemented yet.
- **[planned]** Kept the newly recorded soft-delete/recycle-bin idea as later work; it is not part
  of slice 11.0 and requires a separate persistence, restore, authorization, and relation-tracking
  decision before implementation.

### 2026-09-24

- **[added]** Added the initial browser system-test suite for sign-in/sign-out, universes and
  stories, story-scoped sections, character creation, and timeline navigation; CI now runs these
  tests and preserves failure screenshots.

- **[changed]** Refreshed the Bootstrap visual system and application shell with shared theme
  tokens, page headers, content surfaces, empty states, flash messages, row actions, taxonomy
  styling, and responsive layout improvements.
- **[changed]** Reorganized navigation into a clearer top bar, Universe Bible sidebar,
  Configuration/Tags area, Settings panel, and URL-backed workspace tabs for related records.

- **[fixed]** Made story URLs consistently use the short `/s/:id` shape and required explicit
  story scope for section and section-tag URLs; added a test guard against positional
  universe-scoped route-helper arguments.
- **[fixed]** Corrected event title/name/slug synchronization and restored predictable generated
  slugs for renamed records and relation/ownership composites.
- **[fixed]** Prevented story selections from surviving logout, account changes, password resets,
  or stale sessions; added universe-name validation and access-aware navigation/actions.
- **[fixed]** Normalized fixture slugs, corrected a visibility helper, and expanded regression
  coverage for routing, navigation, authentication, authorization, and workspace flows.

- **[security]** Added universe memberships with read, write, and admin levels, public/private
  universe visibility, authorization for all universe- and story-scoped content, and an admin-only
  membership manager.

- **[docs]** Added the agent guide, vision, ADRs, architecture/data-model/conventions/development
  references, known and resolved quirk records, and the shared backlog; removed vestigial code and
  refreshed the project README.

- **[chore]** Made migrations schema-only and consolidated the current schema history; expanded
  per-universe development data under `db/data/` and documented the disposable-data boundary.
- **[chore]** Repaired the GitHub Actions workflow, pinned reproducible Bun installs, and made
  Chrome/system-test setup and teardown more reliable.

### 2026-09-23

- **[added]** Added the project vision document and expanded the architecture, data-model, and
  development documentation around the new universe/story boundaries.

- **[changed]** Completed the multi-story Universe model: Universe is the top-level container,
  world-building records are shared at universe scope, and stories are selected and remembered
  explicitly rather than falling back to the first story.
- **[changed]** Made sections and section tags story-scoped, added the nested story routes, and
  tightened cross-story hierarchy and tag validation.
- **[changed]** Added Universe and Story context/switchers to the top bar and improved navigation
  for both the universe overview and story workspaces.
- **[changed]** Made tags optional on every content model and removed default-tag creation and
  required-tag validation so untagged records remain valid.

- **[fixed]** Repaired section-tag associations and data loaders after moving them under stories.
- **[fixed]** Cached sidebar entity counts and invalidated them after relevant committed writes,
  eliminating repeated count queries on every page.
- **[fixed]** Repaired taxonomy and navigation tests after the scope and naming changes.

- **[chore]** Consolidated migrations into schema-only create migrations, refreshed fixtures and
  tests, normalized the project to Bun, and made demo data available through universe directories.

### 2026-09-22

- **[changed]** Replaced the early per-content “type” taxonomies with hierarchical tags and
  standardized content-to-taxonomy links as many-to-many associations, updating models,
  controllers, views, routes, fixtures, migrations, and demo data together.
- **[changed]** Refined the left navigation and sidebar presentation as the taxonomy workspaces
  expanded.

### 2026-09-21

- **[changed]** Improved the sidebar and universe/story menu structure, labels, and visual
  presentation in preparation for the larger workspace redesign.

### 2026-09-15

- **[fixed]** Adjusted the application route shape to keep the new universe scope consistent
  across navigation and resource URLs.

### 2026-09-14

- **[changed]** Replaced the original Story-centered root with a Universe-centered domain across
  controllers, models, routes, views, deployment metadata, demo data, tests, and documentation.
- **[changed]** Added more navigation options while the top-level universe model was introduced.

### 2026-09-12

- **[added]** Added foreground-color support to taxonomy tags and the relevant editor/badge UI.

- **[changed]** Expanded the Dark development dataset and moved its seed records toward YAML files
  with ordered loaders and symbolic references for sections, content, taxonomies, relations, and
  ownerships.

- **[fixed]** Updated test fixtures and expectations to match the expanded YAML-backed data.

- **[chore]** Added and refreshed frontend dependency locks, fixtures, and tests during the data
  migration; the temporary Yarn setup was later replaced by the project-wide Bun standard.

### 2026-09-11

- **[added]** Made the Timeline functional with event layout, edges, popovers, and an interactive
  timeline controller.

- **[changed]** Added taxonomy colors, many-to-many element/taxonomy support, Tom Select pillbox
  multi-selects, slugs across models, and a refactored per-universe seed-data layout.
- **[changed]** Improved the left menu and interactive editors as the world-building workspaces
  became more complete.

- **[docs]** Added the Mozilla Public License 2.0 to the project.

### 2026-09-10

- **[added]** Added the first Event and Timeline models, routes, views, layout algorithm, and
  timeline styling.
- **[added]** Added entity counts to the navigation menus.

### 2026-09-09

- **[changed]** Refactored routes and the character workspace, improved the complete character
  view, and refreshed visual navigation and menus.

- **[fixed]** Repaired ownership persistence and taxonomy drag-and-drop behavior.
- **[fixed]** Corrected data/controller integration issues found while expanding the content
  workspaces.

### 2026-09-07

- **[added]** Added Ownerships and Ownership Types, including their controllers, views, routes,
  schema, fixtures, navigation entries, and tests.

### 2026-09-05

- **[changed]** Added conventional list/modal views for Characters and Items and improved the
  surrounding menu.

### 2026-09-04

- **[added]** Added Locations, Items, Characters, and Relations, together with their first taxonomy
  models, schema, controllers, views, routes, fixtures, and navigation.

- **[changed]** Organized migrations and taxonomy nodes, and made taxonomy selection required in
  the early content workflow (this was later relaxed when tags became optional everywhere).
- **[changed]** Improved menus and visual consistency across the growing workspace.

- **[fixed]** Repaired item persistence, taxonomy drag-and-drop, and associated tests.

### 2026-09-03

- **[added]** Added Sections and made Sections work as a taxonomy, completing and hardening the
  tree-based taxonomy editor.

- **[changed]** Improved seed data, test coverage, and menu organization around the new section
  hierarchy.

### 2026-09-02

- **[added]** Added Section Types and the first interactive taxonomy-tree editor.

- **[fixed]** Corrected route generation and the right-sidebar presentation.

### 2026-09-01

- **[added]** Established the Rails 8 application foundation with SQLite, Solid Cache/Queue/Cable,
  Docker/Kamal deployment files, CI/security tooling, Bootstrap, Sass/PostCSS, and the initial
  development workflow.
- **[added]** Added Users, Sessions, Stories, password reset, sign-in/sign-out, and the first
  Story CRUD workspace.

- **[changed]** Added story slugs, initial Dark/LOTR seed data, and the initial navigation shell.

## Resolved quirks and tech debt

### Quirk: a backup could combine rows from different moments (fixed)

**Then:** `UniverseBackup::Archive` and `DataDump` read tables, joins, projection, and photo bytes
separately without a snapshot around the archive, so a concurrent edit could produce an internally
inconsistent backup.

**How it reads now.** `UniverseBackup::Snapshot.read` wraps the archive's database reads in one
transaction (joining an already-open transaction), so SQLite in WAL mode serves them from one
snapshot. `DataDump#files` materializes each table's rows and filters join rows to those dumped ids,
so a row written between reads cannot leave an orphan join. Photo bytes are read inside the same
snapshot and an object whose stored bytes disappear is still reported as missing. The archive test
suite covers the deterministic mid-read insert, and [universe_backup.md](features/universe_backup.md)
contains the current rule; the finding left [known_quirks.md](known_quirks.md).

### Quirk: saving any modal editor dropped a grouping tag the record already carries (fixed)

**Then:** the Character, Faction, Item, Event, Location, Section, and Scene editors offered only
`taggable` tags, so submitting the form replaced the whole association and removed a non-taggable
grouping tag the record already carried.

**How it reads now.** The shared `HasManyTags` DSL defines every `*_tag_ids=` writer to add the
record's existing persisted non-taggable tags to the submitted ids before calling the generated
writer, and `Scene#scene_tag_ids=` applies the same merge through its custom validation. Submitted
taggable assignments can still be changed or cleared. `test/models/tag_assignment_preservation_test.rb`
covers all seven models, [tags.md](features/tags.md) and [data_model.md](data_model.md) state the
preserved behavior, and the finding left [known_quirks.md](known_quirks.md).

### Quirk: `CI` gated partial Rails test runs too (fixed)

**Then:** the open list recorded a **Footgun** that `test/coverage_helper.rb` set `COVERAGE_GATE`
solely from `ENV["CI"]`, with no check for a file or `-n` filter. On 2026-11-12,
`CI=1 PARALLEL_WORKERS=1 bin/rails test test/models/session_test.rb` passed its 11 tests but exited
2 for low coverage, because the floor is sized for the whole suite and a single file measures a
fraction of it. Recent SimpleCov results may also be merged locally, so a partial run's total is not
necessarily its own. The finding did not claim the GitHub full-suite job had lost its gate; that job
runs the whole suite on a clean runner. The guidance in
[data_factor_guidance.md](data_factor_guidance.md) already said the gate is deliberately off for a
partial run, so the code was the side that disagreed.

**Why the decision waits for Minitest's options.** By the time `coverage_helper.rb` loads, Minitest
has already parsed the command line, and `ARGV` holds only the positional test arguments: a name
filter and its pattern are gone. An `ARGV` check would therefore have fixed the file case in the
finding while leaving `-n` broken, which is half a fix for a footgun that names both. Minitest hands
a plugin the parsed options (`:test_files`, `:include`, `:exclude`) before the first test runs, which
is the one place all three selection forms are visible. The alternatives were rejected: a second
opt-in environment variable would have moved the gate off `CI`, and the workflow already sets `CI`
explicitly because a run that silently lost the gate would still be green; comparing the number of
loaded test files against the suite would have missed `-n` entirely, since a name filter loads every
file and runs a few methods.

**How it reads now.** `COVERAGE_GATE` still says "this run is in CI" and still configures the two
floors, so the CI wiring is unchanged. `coverage_helper.rb` registers `CoverageGate` as a Minitest
module plugin. When the parsed options name a test file, directory, or `file:line`, an include
filter, or an exclude filter, the plugin sets both minimums to `0` and prints
`Coverage gate not applied: this run selected part of the suite.` A whole-suite run — no positional
argument and no filter, which is what `bin/rails test` and the CI job both pass — keeps the floors.
The warning is deliberate: a green partial run and a green whole-suite run should not look alike.

**Verification.** `test/coverage_gate_test.rb` covers the five cases — a whole suite; a file,
directory, or `file:line`; an include filter; an exclude filter; and the plugin's registration — and
reports 5 runs and 9 assertions.
`CI=1 PARALLEL_WORKERS=1 bin/rails test test/models/session_test.rb` — the finding's own reproduction
— now exits 0 with the warning; so do `CI=1 bin/rails test -n "/whole_suite/"` and
`CI=1 bin/rails test --exclude "/whole_suite/"` (3622 runs, 22562 assertions). A whole-suite
`CI=1 bin/rails test` prints no warning, exits 0, and passes against the unchanged floors (3623 runs,
22564 assertions), which is what proves the gate still applies where it should. `bin/rubocop` reports
no offenses.
[development.md](development.md#test-coverage) now states the whole-suite rule, and the finding left
[known_quirks.md](known_quirks.md).

### Quirk: a public interchange download assembled a whole Universe on an unthrottled GET (fixed)

**Then:** the open list recorded a **Footgun** that `StoryInterchangeExportsController#show` permits a
guest in a public Universe and runs `StoryInterchange::Export#to_s`, which builds the complete file map
and compresses it in memory on every request. Neither existing counter covered it: `MutationThrottle`
counts only `POST`/`PATCH`/`PUT`/`DELETE`, and `ReadThrottle` counts only a bearer token's `GET`s, so
the browser surface and its guests were never counted. The finding did not claim a capacity figure —
no load test was run — only that nothing bounded the anonymous cost of a request that grows with the
Universe.

**Why a per-client limit rather than a narrower access rule.** A guest reading a public Universe is
[ADR 0005](adr/0005-universe-access-levels.md)'s grant, and the archive is a read of that Universe, so
requiring sign-in would have narrowed the access decision to fix a cost problem. Caching the archive was
the other option and was rejected: a cached source is a second answer to "what does this Universe
contain", so every exported record type would need invalidation, and the first request after each edit
still pays the cost. A limit bounds the repeated cost without changing who may ask.

**How it reads now.** The controller declares the framework's own `rate_limit` — the mechanism sign-in
and password reset already use — for `show` only: five downloads in five minutes, with the refusal
redirecting to the export page carrying `errors.rate_limited`, because that page is where the archive is
offered. The counter is keyed `user:<id>` for a signed-in reader and `ip:<address>` otherwise, so an
address a team shares is not one budget for every signed-in member behind it, while an anonymous client
cannot loop. The macro is declared after `before_action :set_story`, so its refusal can name the page it
returns to, and it runs after the application's own callbacks, so a request the access rules refuse
never spends a counter.

**Verification.** `test/controllers/framework_rate_limit_test.rb` gained the download's section and now
mirrors `EXPORT_ATTEMPTS_ALLOWED = 5` beside the existing `ATTEMPTS_ALLOWED = 10`, so raising the limit
has to be a deliberate edit; one case proves the sixth request is refused and lands on the export page
with the rate-limited alert, and another proves a reader who signs in from an exhausted address has
their own budget. `bin/rails test` on that file and the export controller reports 14 runs and 61
assertions; `bin/rubocop` reports no offenses. [exports.md](features/exports.md#the-story-interchange-directory)
states the limit, [architecture.md](architecture.md#caching--performance-notes) now counts three
`rate_limit` limits rather than two, and the finding left [known_quirks.md](known_quirks.md).

### Quirk: interchange export dropped a Scene's drafting contract (fixed)

**Then:** the open list recorded a **Medium** finding that the interchange reads a Scene's closing
`DRAFTING CONTRACT` HTML comment into `Scene#drafting_contract` — `Validator::DRAFTING_CONTRACT`
extracts it, and `Importers::Scenes` writes it — while `StoryInterchange::Export#scene_document`
wrote no such comment. A 2026-11-12 probe saved a contract, exported the Universe, and read the
parsed Scene back with a `nil` contract. Nothing rejected the archive: the note was simply absent, and
the export page's list of what stays behind did not name it, so the author had no way to tell an empty
note from a dropped one.

**Why it is written rather than declared lost.** The layout already has a home for this note — it is
the one HTML comment the reader keeps as data instead of masking away — so listing it among the
records the format cannot carry would have been a wrong second answer beside a place that exists.
What did not travel was a line of code, not a property of the format.

**How it reads now.** `Export#scene_document` writes the stored note back after the last block as
`<!--` / `DRAFTING CONTRACT` / the note / `-->`, matching the shape both the fixture source and the
validator use. Its `[[kind:slug]]` references are rewritten the same way prose's are, so a record whose
slug was made unique for the source is renamed inside the note too. The note is an HTML comment, so
the prose hazard check cannot see it: a contract line containing the closer `-->` would end the comment
early, lose the note's tail, and leak the rest into the last block as prose. That refuses the whole
archive as a third `Unrepresentable` reason, `:contract`, naming the Scene, the line, and its number
inside the note, and `story_exports.interchange.unrepresentable.contract` carries the sentence in both
locales. Refusing rather than escaping follows the decision the prose refusal already took: the block
and comment grammar is [ADR 0041](adr/0041-the-story-interchange-is-a-directory-contract.md)'s shared
contract, and the application does not add an escape every other reader of the format would have to
implement.

**Verification.** `test/lib/story_interchange/export_test.rb` adds four cases: a saved contract is
written as the closing comment, validates, and round-trips through the import unchanged; a Scene with
no contract writes no comment; a reference in a contract follows a renamed record; and a contract
containing `-->` refuses with the `:contract` reason, Scene, text, and line 2.
`test/controllers/story_interchange_exports_controller_test.rb` asserts the download redirects back
with the sentence and no archive. `bin/rails test` on the export, controller, and translation files
reports 19 runs and 187 assertions (and 22 runs for the export file alone); `bin/rubocop` reports no
offenses. [exports.md](features/exports.md#the-story-interchange-directory) now states that the
drafting contract travels, and the finding left [known_quirks.md](known_quirks.md).

### Quirk: a Scene's ordinary prose could split or lose text in the exported source (fixed)

**Then:** the open list recorded a **Medium** finding that a Scene Element's body is free prose while
the interchange reads it as a block. `StoryInterchange::Export` inserted the body directly beneath
`## Narration`, and `StoryInterchange::Document` starts a new `##` section at any line that begins
with two hashes and whitespace. Ordinary narration containing `## A heading` therefore split the
Element on the way out; a 2026-11-12 probe produced the validator error `scene section ... is not a
... block`, so a valid Universe downloaded an archive the import would refuse. The same reader masks
an HTML comment out as a drafting note, so an Element body carrying `<!-- … -->` lost the sentence
around it on a round trip instead of failing loudly.

**Why the export refuses rather than encodes.** The block grammar is the interchange contract
[ADR 0041](adr/0041-the-story-interchange-is-a-directory-contract.md) shares with the author's own
source repository, so a `\##` escape would be a new rule every reader of that format has to implement,
not a local fix. The other honest option was validating the whole assembled tree before serving it;
that catches every invalid-source shape but needs a temporary tree, makes a guest-readable GET do
substantially more work, and turns one bad row into a refusal of an otherwise useful archive. The
finding asked for an explicit encoding *or* a refusal that tells the author, and refusal is the one
that changes no shared format.

**How it reads now.** `Export#scene_document` checks the prose blocks it is about to write, after
adjacent Elements have been joined, and records the first line of each Scene that begins `## ` or
contains an HTML comment opener. `Export#files` raises `StoryInterchange::Export::Unrepresentable`
with all of them before it returns the tree, and `StoryInterchangeExportsController#show` rescues it
and redirects to the export page with a translated sentence naming the first Scene, line, text, and
reason, and counting the rest. Only the shapes the reader rewrites are refused; a `###` subheading
and a bare `##` travel as prose. A bracket reference that does not resolve was not changed here: the
validator already refuses it by name, so it does not split an Element or disappear silently.

**Verification.** `test/lib/story_interchange/export_test.rb` adds five cases: a narration line
beginning `## ` (the probe's shape) refuses with the Scene, text, line number, and heading reason;
two Scenes in one archive are both named in a single refusal; a narration comment opener and a
dialogue turn's comment opener each refuse with the comment reason; and a `###` subheading is
written, validates, and round-trips into the imported Element.
`test/controllers/story_interchange_exports_controller_test.rb` asserts the download redirects back
with the message and no archive. `bin/rails test` on the export, controller, and translation files
reports 36 runs and 286 assertions; `bin/rubocop` on the four changed Ruby files reports no offenses.

### Quirk: interchange export could produce duplicate record slugs the importer refused (fixed)

**Then:** the open list recorded a **Medium** finding that the application scopes a slug to its own
table, so a Character and a Location in one Universe may share one, while a story-interchange source
requires entity and Plot slugs to be globally distinct: a bare `[[slug]]` has to resolve without a
type. `StoryInterchange::Export` wrote each model's slug as-is, so a legal Universe exported
successfully and then failed validation with `duplicate record slug`. A 2026-11-12 fixture probe
reproduced it. The same defect sat one step further in: two Characters sharing a slug produced one
file for two records, because the file map silently kept the last write.

**Why renaming only the file was not enough.** A stored description keeps its `[[kind:slug]]`
references in source form so the details page can link them, and an affiliation, a Scene's `pov`,
`location`, and `plot` keys, and a Dialogue speaker all name a record by slug. Renaming a file while
leaving those alone would have produced a source whose identity and prose disagreed: the file would
validate, and every sentence pointing at it would name a record that no longer exists. Refusing the
export instead was the other honest option, but it would reject a legal Universe for a property the
layout can carry.

**How it reads now.** The export allocates one slug per exported Character, Faction, Location, Item,
and Plot before it writes anything, in the order it writes those files — the same order
`MarkdownDescription` uses to resolve a bare `[[slug]]`. The first record with a slug keeps it and
each later one takes `-<kind>`, then `-<kind>-<n>`. Every rewritten reference follows the allocation:
typed links in descriptions, summaries, and canon statements (fenced examples are left alone, as the
validator's scanner leaves them), a Character's `affiliation`, the three Scene keys, and Dialogue
speakers. A bare `[[slug]]` needs no rewrite, because the record that keeps the slug is the one the
application already resolves it to. While closing this, the same collision was found among Scenes: a
Scene's filename is its Story-wide address, and two Scenes in one Story may share a slug in the
application. A duplicate address now takes the same suffix, and no `[[scene:slug]]` changes meaning,
because such a reference already resolves to the first Scene.

**Now:** a Universe whose records share a slug exports to a directory the validator accepts, and each
record and its references agree about the name it travels under. On import the renamed record keeps
its suffixed slug, which is the interchange's own identity and not a restored database id.

**Verification.** `test/lib/story_interchange/export_test.rb` adds four cases: a Character and a
Location sharing a slug (task 4's reported shape) asserts the renamed file, the rewritten description,
summary, and canon statement, and a validating source; a Location taking a Plot's slug asserts the
renamed Plot file and the Scene's rewritten `plot` key; two Characters sharing a slug asserts both
files exist and the source validates; two Scenes sharing a story-wide address asserts both files,
a validating source, and the round-tripped Scene slugs. `bin/rubocop` on the changed Ruby files
reports no offenses; `bin/rails test test/lib/story_interchange/export_test.rb
test/lib/story_interchange_test.rb` reports 92 runs, 520 assertions, 0 failures.

### Quirk: interchange export could reorder a Story's narrative sequence (fixed)

**Then:** the open list recorded a **Medium** finding that `StoryInterchange::Export#chapter_files`
grouped Scenes by Section and put ungrouped Scenes last, while
`StoryInterchange::Importers::Scenes` numbered positions in chapter and file order. The interchange
expresses a Scene's Section as the chapter directory that holds it, so a Story whose narrative order
interleaved two Sections, or placed an ungrouped Scene between them, changed its stored order when
its own export was imported. A 2026-11-12 round-trip probe with Scene positions A, B, C and A/C in
one Section read back as B, A, C.

**Why the order had to be written down.** A Scene's `position` is story-wide and its Section is
organizational grouping only: `ScenesController` deliberately never moves a Scene when its Section
changes, so the two axes really are independent. A directory tree whose directories are Sections can
express membership but not interleaving, and no ordering of chapter directories and filenames can
reproduce a sequence that crosses between them. Refusing the export was the other honest option, but
it would reject a legal Story for a property the format can simply carry. Reading the order from the
Story README is not available either: [ADR 0041](adr/0041-the-story-interchange-is-a-directory-contract.md)
already rejected the reading-order table as a second source of order that would drift.

**How it reads now.** Every exported Scene carries a `position` frontmatter key, numbered from the
Story's own sequence; it is renumbered on the way out, so the values are contiguous and unique even
if a stored Story has drifted. The validator accepts it as an optional Scene key and checks it as a
Story-wide fact: a whole number of `0` or more, present on every Scene in the Story once one Scene
defines it, and never duplicated. A source without the key still imports in chapter and file order,
so the author's older tree is unchanged. The Scenes slice sorts a Story's Scenes by that key before
it writes them and numbers the stored positions from `0`, which is the same order the export read.

**Now:** a Story that interleaves Sections or an ungrouped Scene round-trips in its own narrative
order, and a partial or ambiguous numbering is refused by the validator instead of being guessed at.
The finding has left `known_quirks.md`; the remaining findings were renumbered from 1.

**Verification.** `test/lib/story_interchange/export_test.rb` exports a Story whose order is scene
one, scene three, scene two while its chapters are Section one, Section two, Ungrouped, then imports
that archive and asserts the Scene sequence and positions come back unchanged. The validator cases in
`test/lib/story_interchange_test.rb` cover a valid Story-wide numbering, a partial numbering, a
duplicate, and a non-integer value; `test/lib/story_interchange/import_test.rb` imports explicit
positions that reverse the file order. `bin/rubocop` — 6 changed Ruby files, no offenses;
`bin/rails test` — 3,596 runs, 22,434 assertions, 0 failures, 13 skips.

### Quirk: a nested import symlink could escape the configured source root (fixed)

**Then:** the open list recorded a **Medium** finding that `StoryInterchange::ImportRoot#path_for`
checked the folder the import page selected, while `StoryInterchange::Validator` and
`StoryInterchange::Document` followed symlinks *inside* that folder without the same check. A source
inside the root with `universe/README.md` linked to an outside Markdown file made the preview's
Universe name come from that file in a 2026-11-12 test, and the same link could have imported any
file the server could read as a record. The finding also noted that the selected-folder check did not
pin the tree against changes between checking and reading it.

**Why the check belonged inside the validator.** The `ImportRoot` boundary answers "may the browser
name this folder?". It cannot answer "may this file be read?", because a source tree of Markdown and
YAML may legitimately link a file or a directory it shares with another tree, and the links live
below the folder the page names. The rule the two need is the same — after every symlink is resolved,
the path must be the source directory or a child of it — so it moved into one place,
`StoryInterchange::SourceTree`, and every read or directory walk asks it. A link that stays inside
the source keeps working unchanged, which is the case the old top-level check already allowed and
which the source layout may rely on.

**How it reads now.** The validator enumerates markdown files, story directories, chapter
directories, and entity directories through `usable_file?` and `usable_directory?`; a path that
resolves outside the source is named as an error, `resolves outside the source directory and is not
read`, and skipped rather than opened. The required layout files — `universe/README.md`, the canon
ledger, each story's README, a chapter README — use the same gate, and an escaping path is no longer
reported as "missing", because it is present and refused. `Document#read` performs the containment
check itself before reading, so a caller that hands it a path directly cannot bypass the rule and the
validator does not trust an earlier enumeration pass for the file it is about to open.

**Not closed, and recorded where it belongs.** The rule is checked against a path immediately before
it is opened, and the tree is not pinned between those two syscalls. A source tree changed in that
window is not refused; closing it completely would take a descriptor walk (`openat`) that Ruby's
standard library does not expose, and the same limit already applied to the selected-folder check.
That sentence now sits in [features/story_interchange.md](features/story_interchange.md) rather than
in the open list, because it is a property of any path-based read rather than a defect this change
left behind.

**Now:** a nested link that leaves the source is refused and named in the preview's error list, the
outside file's heading no longer supplies the Universe name, and the finding has left
`known_quirks.md`; the remaining findings were renumbered from 1.

**Verification.** `bin/rails test test/lib/story_interchange_test.rb`,
`test/lib/story_interchange/document_test.rb`, and `test/lib/story_interchange/source_tree_test.rb`
cover the outside `universe/README.md` link (the 2026-11-12 reproduction), an outside record file, an
outside entity directory, an outside chapter directory, an inside link that must keep working, a
source selected through a symlink, and the prefix boundary `inside?` draws. `bin/rubocop` — 815
files, no offenses; `bin/brakeman --no-pager` — no warnings; `bin/rails test` — 3,590 runs, 22,400
assertions, 0 failures, 13 skips.

### Quirk: a private Universe's photo URL was a reusable bearer URL (fixed)


**Then:** the open list recorded a **Medium** finding that a private Universe's photo was protected by
a URL rather than by an access check. `ApplicationHelper#record_photo_url` built
`url_for(photo.file)`, and the mounted Active Storage blob and disk controllers do not run
`UniverseAuthorization`. A 2026-11-12 test had an owner open a private Character page, then fetched the
photo's signed blob URL without a session: the redirect was followed and the image came back `200`.
The URL therefore outlived the reader's access, and could be shared with anyone.

**Why the URL cannot be made safe in place.** Active Storage signs the **blob**, not the reader, so
its URL is a bearer credential by construction. Keeping the framework route and adding a session check
in front of it would have meant replacing the framework controller; adding an expiry would only shorten
the leak. The useful property is that every fetch is re-decided against the Universe's current access
level, which is exactly what the application's own authorization already does.

**Now:** `PhotosController#show` serves the bytes at `/u/:universe_slug/photos/:id`. The route is inside
the Universe scope, so the shared callbacks answer `:read` for `Current.universe` before the action
runs: a guest may read a public Universe's photo, a member may read a private one, and a signed-in
non-member is refused. The photo is found through that Universe, so an id from another Universe is a
404. The response carries `Cache-Control: private, no-store`, and a revoked member is refused on the
next fetch rather than shown a stored copy.

`config.active_storage.draw_routes` is now `false`. That is the second half of the fix rather than a
convenience: an unissued signed URL is unguessable, and leaving the framework routes mounted would keep
one accidental `url_for(photo.file)` — or one URL captured before this change — working as a bearer
credential. `ActiveStorage::Blob.service` still stores and reads every file; only URL generation and
route serving left the framework. `ApplicationHelper#stored_photo_url(photo)` builds the application
URL and `record_photo_url(record)` delegates to it.

**What deliberately did not change.** A reader who can see an image can still save it and share the
bytes; no serving path prevents that. The photo is still one finished 300×300 JPEG with no variants,
so there is no second URL shape to protect. Existing database rows and blob keys were untouched.

**Verification.** `test/controllers/photos_controller_test.rb` covers an owner reading the stored
bytes, a guest reading a public Universe, a guest and a signed-in non-member refused a private one with
404 (the shared refusal hides the universe), a member losing access when the membership is removed, a
cross-Universe photo id answering 404, the `private, no-store` headers, and that no
`/rails/active_storage` route is mounted. `test/controllers/record_photo_details_test.rb` now asserts
the details-page image points at the application's route, and `test/controllers/photo_field_test.rb`
asserts both editor surfaces do the same. `test/routing/route_action_contract_test.rb` lists
`photos#show` among the deliberate template-less GETs, and `test/system/photo_crop_test.rb` checks the
browser decodes an image from the application's route. Also run: `bin/rails test` (3,578 runs, 0
failures), `bin/rails test:system` serially (247 runs, 0 failures), `bun run check:js` (286 pass),
`bin/rubocop`, and `bin/brakeman --no-pager`.

### Quirk: a Spanish draft page appeared to print the English fallback "a record" (fixed)

**Then:** the open list recorded a **Medium** finding that a draft page rendered under `es` in
`SpanishChromeTest` contained the exact English string "a record", that the only locale value with
that text was `notifications.a_record`, and that either the request's locale was not reaching the
notification sentence or the text was arriving through a path the notification list did not own. The
negative assertion was removed from the status case so the suite did not claim a fix it had not made.

**The page was not printing the English value, and no notification was involved.** Restoring the
assertion against the tree where the finding was filed (commit `5dec04ac`) reproduced the failure, and
dumping the surrounding text named the match: the draft notice's Spanish sentence "Tu cambio se ha
recordado. No será visible hasta que lo apliques." The substring `a record` begins at the **a** of
`ha` and runs through `record` — six letters of a Spanish word that happen to spell an English one.
The status test creates no Notification, `NotificationsHelper#notification_sentence` was unchanged
between that commit and this one, and replacing only that Spanish sentence with one that does not say
"recordado" made the assertion pass on the old tree. The finding was a false positive in the test's
matcher, not a locale leak.

**Why it stopped appearing.** The draft notice was later reworded to "Cambio de %{kind} en tu
borrador…", which removed the coincidence rather than any defect, so the assertion passed on the
current tree and proved nothing about the notification path. A test that is quiet because the copy
changed is exactly the "missing fact sends you to the code" case, and the reading above is what the
finding asked for: the page, the helper, and the draft layout were read against each other.

**Now:** the English-chrome check requires a phrase to stand on its own. The characters on either
side of a candidate value must not be letters, so a real English sentence still matches between
spaces, punctuation, or the ends of the body, while `ha recordado` no longer does. The status case
carries its negative assertion again, and the finding has left `known_quirks.md`; the remaining
findings were renumbered from 1.

**Verification.** `bin/rails test test/controllers/spanish_chrome_test.rb` — 7 runs, 54 assertions,
0 failures. The same file with the assertion restored was run against an extracted `5dec04ac` tree to
establish the original failure and the "reword only the Spanish sentence" pass; that probe was a
detached copy under `/tmp`, not a change to this repository's history. The matcher was checked
directly against `Delete a record now.` (matches), `Tu cambio se ha recordado.` (does not), and a
Spanish sentence ending in the English words (matches).

### Quirk: tag colors were format-validated but not contrast-validated (fixed)

**Then:** the open list recorded that `HasColor` accepts any `#rrggbb` pair for a taxonomy tag's
background and foreground, "so an author can choose a combination that fails WCAG contrast", and
classified it as a **Footgun** with the reason it is not a security finding: "the badge shape still
identifies the tag, and color is never the only signal, so this is a legibility review item". The rule
itself was already written down — `visual_design.md` said to check text/background contrast when
adding a tag color — and nothing carried it out. The editor that picks the pair is built in the
browser by `taxonomy_tree_controller.js`, so nothing in the request path ever saw the two values
together.

**Now:** the editor judges the pair while the author is choosing, and says so in one sentence when it
cannot be read. WCAG 2.1's own luminance and ratio definitions are written out in the controller, the
bar is AA for **body text** (4.5:1 — a badge is small text, so the same level's 3:1 large-text
allowance is not the bar), and the ratio below it is named under the foreground control, truncated to
one decimal so a pair that is only just under the minimum is never printed as the minimum. The
sentence also says the tag can still be saved. The pair is judged when the editor **opens** as well as
when either control changes, so a pair stored before the warning existed is met by the same sentence.

**The owner chose warn over refuse, and that decision decided the rest.** The three alternatives
recorded here because they are the ones a reader will propose next. A **model validation** rejecting
the pair is the obvious one and was not taken: eleven tag records across the two checked-in demo
universes sit under 4.5:1, so it would have refused saves of records the repository itself ships,
and — worse — a tag already stored with a poor pair would become unsaveable until the author fixed
its colors, which blocks a rename over a decision about color. **Auto-correcting the foreground** to
whichever of black and white reads better was rejected because it silently overwrites the author's
own data. **Warning without blocking** keeps the badge exactly as `visual_design.md` says it is —
the author's colors, with the badge shape still naming the tag — and puts the only word that was
missing where the choice is made. The consequence is stated rather than hidden, and it was paid in
the same change: those eleven demo records now carry a legible foreground (black became white on the
seven dark backgrounds, white became black on `#6c8ebf`), because a warning is not a reason for the
repository's own example data to break the rule `visual_design.md` states. The development database
was rebuilt and queried rather than assumed: 91 tag rows across both universes, none under 4.5:1.

**Why it is in the editor and not on the server.** A server-side rule would have needed the same
formula in Ruby as well as in JavaScript, with nothing keeping the two in step, and the badge has
rendered these values unchanged on three surfaces (the badge, the timeline node, the details card)
since before the finding was filed. The warning only has to be right once, at the point of choice.

**Why the region is a `status` that is never hidden.** It is a `status` rather than an `alert`
because nothing failed and the save button works: an alert is a claim that something is wrong. And it
is built once with empty content, because a live region that appears in the DOM together with its text
is announced in some readers and dropped in others — the text has to change in a region that is
already there. The controls are never marked `aria-invalid` and the editor's error frame stays empty,
which is the browser case's assertion that the warning is not a rejection in disguise.

**Verification.** Six Bun cases in `test/javascript/taxonomy_tree_controller_test.js` hold the ratios,
the two sides of the boundary (`#767676` on white passes at 4.54:1, `#777777` fails at 4.48:1), the
live update from either control, the `status` role with no `aria-invalid`, and the taxonomies that
have no pair at all. `test/system/taxonomy_tree_test.rb` drives the editor in Chrome: the stored pair
warns on open, a poor pair saves, and nothing is marked invalid.

`bun run check:js` — 225 tests, 510 assertions, 0 failures, Biome clean over 28 files. `bin/rails test`
— 2,261 tests, 13,946 assertions, 0 failures, 0 errors, 13 skips, which is the suite's normal skip
count. `bin/rubocop` — 489 files, no offenses. `bin/brakeman --no-pager` — 0 security warnings, and
it does not read client-side code, which is where every line of the change lives.

**The browser suite is flaky under load, and that is what the full run shows.** Four full
`bin/rails test:system` runs gave 14 failures and 8 errors, then 2 and 2, then 2 and 0, then 1 and 0
— a different file each time (`SceneCharactersTest`, `SceneItemsTest`, `ReviewWorkflowTest`,
`TaxonomyTreeTest#test_renaming_keeps_the_element's_tags`, `DraftPendingChangesTest`), each one a
control that had not answered yet. Every file named passes when it is run on its own, including the
taxonomy tree file this change edits (14 runs, 273 assertions, 0 failures).

**One of them was not flakiness, and it is fixed.** `SettingsLimitsTest` failed two runs out of
three *on its own*, and the cause was not load: the limits section saves with a full page load (the
form opts out of Turbo) and answers with a **toast**, which `flash_toast_controller.js` removes four
seconds after it connects. Capybara's default wait is two seconds, so the assertion could expire
before the page carrying the toast had finished loading — a test failing against a save that worked.
Both assertions now take `REFRESH_WAIT`, which is what the base class already provides for "the
first assertion after a mutation". A probe settled the diagnosis rather than a guess: with a ten
second wait the toast is found 153ms after the click and the row holds the submitted number, and
four consecutive file runs are green, and it passed the final full run. The seven other files that
assert on the same auto-dismissing toast with the default wait were left alone: they pass, and
changing them is a separate decision.

### Quirk: universe and story authorization objects were looked up more than once (fixed)

**Then:** the open list recorded that the authorization objects were looked up twice, and classified
it as a **Footgun** — "the current request path is internally consistent, but a concurrent slug
rename or scope mutation could create a TOCTOU mismatch between the object authorized and the object
acted on; no deterministic exploit was demonstrated". The classification and the closing clause were
both wrong, in the same way, and the list's own rule is what caught it: findings are not verified by
being written down, so one is re-read against the code before it is acted on. Doing that turned up an
exploit.

**Now:** the object a request authorizes is the object it acts on, and each is resolved exactly once.
`UniversesController#set_universe` reads `Current.universe`; a single `set_story` in
`ApplicationController` gives nine story-scoped controllers `Current.story` as `@story`, replacing
nine private copies that re-queried the database. Both were invisible to Brakeman, invisible in the
rendered HTML, and invisible to every existing test — the whole suite passed with the escalation in
place, which is the sharpest thing the finding has to say about how it was recorded.

**The universe half crossed a boundary; the story half did not.** They were filed as one finding
because they are one defect, but they are not one severity, and the distinction is the reason a
single fix could close both. For the story, both lookups went through `Current.universe.stories`, so a
story moved to another universe between them could only ever answer the existing 404 — no escalation,
just a duplicated query and a second object for one row. For the universe, the second lookup was
scoped by **slug**, and a slug is mutable: a rename frees the address, and whoever takes it becomes
the row a settings save, a delete, or an edit form is bound to. An account authorized as an admin of
the first universe wrote to the second, which it had no membership in, and was told `303 See Other`.
That is a cross-tenant write, which is why this entry is filed as a resolved *security* matter rather
than as tech debt.

**What made it demonstrable rather than merely argued.** A subscriber on `sql.active_record` that
fires once, on the request's own slug lookup, and performs the rename and the takeover at that
instant. It converts a race into a fixture, which is what turned "could create a mismatch" into a
recorded result: the owner's universe untouched, a stranger's universe renamed, status 303. The same
test covers the delete and the edit page, and the query counts that would show a lookup returning —
one for the slug, one for the story — keep the rule honest if either is ever reintroduced by accident.

**What deliberately stayed unchanged.** `set_current_universe` and `set_current_story` still raise
`ActiveRecord::RecordNotFound` for an unknown slug and a cross-universe story, and those raise is
still what turns into a 404; nothing was moved earlier or later in the callback chain. The
universe-creation path is untouched: `POST /u` has no universe to resolve, and `authorize! :create,
Universe` is a question about the person rather than about a place. `SearchesController`, which skips
`set_current_story` so that typing in the search box cannot silently switch the current story, still
resolves its own and still never registers `set_story`.

**Where the rule is written down.** In `architecture.md` as **One resolution, one object**, because
that document owns the request lifecycle; `conventions.md` carries the mechanical instruction a new
controller needs and links to it rather than restating it. The reasoning, the two rejected
alternatives — re-authorizing the fetched object, and locking the row — and the verification are in
this file's dated entry for 2026-10-15.

### Quirk: nothing throttles content mutations (fixed)

**Then:** the open list recorded that "no mutation rate limits exist beyond sign-in/password-reset",
and gave its reasoning as a product decision rather than a confirmed defect — public universes
deliberately let every signed-in contributor write, so whether to throttle content, story, tag, and
membership mutations was the owner's call, not the audit's. The one fact underneath that it did record
is the part that turned out to matter: the two limits that did exist, sign-in and password reset, were
fixed literals with **no test between them**.

**Now:** every universe has a mutation budget. A signed-in account gets 60 content mutations per
minute in each universe, counted in `Rails.cache`, refused past the budget with a `429` in the shared
editor or a translated alert in the HTML flow. The limit is `universes.mutation_limit`, an admin's to
set, defaulting to 60 so a new universe is limited from creation; `NULL` is the stored form of "no
limit". The decision and its reasoning are in [ADR
0028](adr/0028-per-universe-mutation-budget.md).

**The owner resolved the product question, and resolving it is what made the technical one.** A budget
its universe's admins set is a column and a form, not a constant — and
`ActionController::RateLimiting` evaluates `store: cache_store` and captures `to:`/`within:` when a
controller's class body is evaluated, so it can only express a limit chosen in source. Hence
`MutationThrottle`: the macro's contract, written out, because the number is not known until the
request arrives.

**The untested limits were the real defect, and they were worse than recorded.** Once the new budget's
own tests forced the question, the two old limits turned out to have been **inert for the entire test
suite**: `config.cache_store` named a `:null_store`, whose `increment` returns `nil`, which the macro
reads as "nothing was counted" and answers by allowing the request. The finding said the two limits had
no test. The sharper truth is that no test *could* have observed them — a passing test would have looked
identical whether the limit counted or did nothing at all. Making the suite's cache a counting
`:memory_store` closed both halves at once.

**That change had a cost the finding never mentioned, and it was visible immediately.** A
`:memory_store` outlives a single test, so the per-IP sign-in counter — every request test arrives from
`127.0.0.1` — refused sign-ins in unrelated tests that happened to run later, and a cached navbar count
made one test find two nav items: 31 failures across the suite. The fix is one line, every test now
starts by clearing the cache, and it preserves what `:null_store` actually gave the suite (nothing
cached across tests) while letting a limit count *within* one.

**Where the guard sits is the design.** It runs after `authorize_universe_access` and before
`set_current_story`, because that is the only point where the account and the universe are both known
*and* the request is already permitted. Counting earlier would let a guest — or a signed-in stranger to
a private universe — spend an authorized account's budget with requests that were going to be refused
anyway, which makes the limit a lockout rather than a brake.

**What deliberately stayed.** One bucket covers every mutation, so a burst of photo uploads spends the
same budget as a burst of scene edits; per-endpoint groups are left for a later decision taken against
observed behavior rather than a guess made now. And the column has no form yet — until it does, an
admin can change the budget by hand but not from the application.

### Quirk: a remembered create said nothing about which story it would belong to (fixed)

**Then:** the open list recorded that "a remembered create says nothing about which story, scene, or
section it would belong to", and gave its reasoning as two facts: the payload's scope column was
dropped as plumbing on the drafts page, and a pending row is an unsaved record whose position and
parent are the applier's to decide. Both were true. Reading the finding against the code before acting
on it found a third thing the entry had not recorded, and it was the sharper of the three:
`DraftPreview#creates_for` filtered remembered creates by `record_type` alone, so **a draft — which
belongs to a universe — put its Scenes into every story's Scenes list in that universe**, with nothing
on the row to say which story each one belonged to. A probe confirmed it against `story_one` and
`story_alt` before anything was edited: a Scene remembered under Story One rendered, unlabelled, on
Spin-off's scenes page.

**Now:** a story-scoped workspace lists only the creates naming its own story, and the drafts page
prints the story or scene a create would be written under.

**A list claiming a record it does not hold is a different defect from a row that does not explain
itself,** and only one of them was a labelling problem. The finding described the second; the first
was a correctness bug underneath it, reached by the same question — *which story does this row belong
to?* — asked of `creates_for` and answered by record type. Narrowing the lists and naming the scope are
two halves of one fix rather than two improvements.

**The recorded reasoning was right about a rendering problem and wrong about the conclusion.** The
column was dropped because "a bare `story_id` is a number the reader cannot name", which is a reason
not to print the *id*. The story is a stored record with a name, so `DraftChanges::Reader` now resolves
it — in one query per owner class across the whole draft, the same bound its record and tag answers
already held — and the page prints the name. The `universe_id` case is the one the old reasoning was
right about: the page is already inside the universe that column names, so it prints no scope row at
all, and the existing test asserting that still passes unchanged.

**Two rules keep the scope answer general rather than a story special case.** The reader keys the
answer by the **owner's** class, because a `SceneElement`'s `scene_id` names a `Scene` and keying by
the changed type would look a scene up among the scene elements. And the narrowing keyword is passed by
the three kinds of workspace that are inside a story and omitted by the rest, because a universe-scoped
model's scope column is `universe_id`, which no story narrows — omitting it there is correct rather
than an oversight.

**What deliberately stayed.** A pending row still has no position and no parent, and the append-after-
the-real-rows rule is untouched. Those are the applier's to decide and could not be printed truthfully
before it runs; the fix answers the two questions the row *can* answer.

**The tests were checked for vacuousness rather than assumed.** All six reader cases and all four list
cases fail against the pre-change code. One list case was rewritten because its first version passed
either way — it asserted the narrowing in the direction that was already true. The query-count guard
was sabotaged twice: doubling the query per owner class did **not** fail it, which is exactly what a
difference rather than a total is for, and a per-row query did.

**A rendered-page check then caught what the unit tests had missed.** With two Scene changes under two
different stories — the ordinary shape of a real draft — the drafts page named the *same* story on
both rows, because the reader's memo was keyed by `record_type` and the second change's answer was
read for both. Every unit test had passed while this was wrong, because each of them used one story.
The key is the change itself, the records are still fetched in one query per owner class, and a test
now holds two Scenes under two stories.

### Quirk 50: dead PWA assets drifted from the conventions (fixed)

**Then:** `app/views/pwa/` held `manifest.json.erb` and `service-worker.js`. Neither was reachable:
`config/routes.rb` declared no route that renders either, and `app/views/layouts/application.html.erb`
linked no manifest and registered no service worker. The manifest also declared `"theme_color": "red"`
and `"background_color": "red"`, and no token in the documented palette takes that value — the nearest
entry is danger `#c92a2a`, which [`visual_design.md`](visual_design.md) reserves for destructive
actions and errors. The finding graded itself Low and described the residue as "low-priority
cleanup/style inconsistencies".

**Now:** both files are deleted, and the `pwa.description` key that only the manifest read is removed
from `config/locales/en.yml` and `config/locales/es.yml`. Nothing referenced them, so no route, no
request, and no view changed shape.

**The finding's first clause was already stale, and that is the part worth remembering.** The entry
also charged the dynamic taxonomy modal with inconsistent heading and required-field semantics; that
had been fixed before this pass, and the surviving entry kept the clause as context for the two files
that remained. Re-reading it against the tree is what turned a two-part finding into a one-part one —
the same lesson as finding 37, whose prediction about which fixture a table should hold was also
measured against the tree before it was acted on.

**The palette was a symptom of the real problem rather than a separate one.** The tempting reading is
that `"red"` is a small styling mistake worth a small styling fix, which would have produced a web app
manifest that no browser had ever requested. Closing it that way would have manufactured a new
deliverable — a served manifest, a linked `<link rel="manifest">`, a service worker served from a route
— out of a cleanup finding, and made an installable application a decision nobody had made.

**Why deletion is the honest answer here.** The application delivers its real-time behavior over Turbo
Streams on Solid Cable. `LiveUpdates` names three audiences — the reader's own bell, the universe they
are standing in, and a thread's conversation — and `layouts/_live_updates` subscribes the first two on
every page a signed-in reader opens, with `discussions/show` adding the third. Notifications are
database rows shown by the navbar bell and read through `NotificationsController`, not Web Push. There
is no `PushSubscription` model, no push subscription endpoint, no `navigator.serviceWorker`
registration, and no permission request in `app/javascript/` or `test/javascript/`; the commented-out
`push` and `notificationclick` handlers were the only Web Push code in the repository, and they were
commented out when the generator wrote them. A service worker whose entire body is a comment is not a
half-finished feature to complete — it is the generator's invitation, and the application declined it.

**What deliberately stayed.** The `<link rel="icon">`, `<link rel="icon" type="image/svg+xml">`, and
`<link rel="apple-touch-icon">` tags in the layout are untouched. They are ordinary browser chrome that
need no manifest, which is precisely why the manifest's absence was invisible to a reader; deleting the
scaffold did not remove an icon, because `public/icon.png` and `public/icon.svg` are served as static
files rather than rendered by either deleted view.

### Quirk 37: five tables had no fixture file (fixed)

**Then:** `test/fixtures/` had no file for `relations`, `ownerships`, `relation_tags`,
`ownership_tags`, or `universe_memberships`, so every test needing those records built them inline.
That was a Low documentation-level finding rather than a defect, and the first attempt at closing it
was written and then reverted: all five files were attempted together, and the suite then failed nine
tests, every one of them a test reading the *absence* of records rather than their content. The
finding stayed open on the reasoning that closing it would mean reworking tests that assume those
tables are empty, which changes what they assert and therefore what they prove.

**Now:** all five tables carry a fixture, delivered as three slices — the two taxonomies, then the
records plus the universe-two `Character` they needed for a cross-scope assertion, then the
membership. The gap is closed not by relaxing those tests but by giving each one something real to
hold: the taxonomy tree asserts its fixture's rendered row and a second case produces an empty
taxonomy to reach that branch; `HasManyTagsTest` names the exact list a tag must show instead of
asserting emptiness; `MenuCountCacheTest` counts the fixture rows. `docs/development.md` owns the
list of what the directory holds.

**The hard half was the membership, and the finding's own assumption was what made it hard.** It
predicted that `universe_memberships.yml` would have to hold `universe_one` with `user_two`, the pair
nine tests build, and that the file's contents were therefore forced. That was measured rather than
argued: with the file holding that pair the suite failed **twenty** tests, not nine, because every
test that arranges write access in universe one collides with it — including `SessionsControllerTest`
and `WorkspaceLocaleTest`, which the finding never counted. The file instead holds `user_one` in
`universe_two`, where nothing arranged a membership, and exactly one test collided. The general
lesson is the one this repository keeps paying for: a finding is a hypothesis written down on a
given day, and re-reading the code before acting on it is cheaper than acting on it.

**Why the far-side pair is the right one rather than merely the passing one.** A membership fixture
for `universe_one`/`user_two` would put a standing grant in the table that twenty tests read as
absent, and the development guide already requires authorization tests to create explicit
`UniverseMembership` records for read/write/admin cases rather than rely on a fixture to stand in for
a private collaboration scenario. A fixture holding that pair would violate the rule the suite is
written to enforce; a fixture on the far side gives the table a row and gives a cross-scope assertion
something to point at, and leaves every collaboration scenario to the test that arranges it.

**Why this is recorded rather than just deleted.** The finding was corrected twice, divided into
slices, and renumbered as each slice landed before it closed; a reader who finds only a deleted entry
cannot tell whether the gap was ever real or how the eventual fixture avoided the trap the finding
described. The live document now states only the present arrangement; the reasoning, including the
reverted attempt and the twenty-failure measurement, stays here.

### Quirk 69: a pending row carried no tags and no photo (fixed)

**Then:** `DraftPreview#creates_for` built an unsaved record and assigned the payload sliced to
`model.column_names`. That slice was load-bearing twice over: it kept the collection writers
(`character_tag_ids`) and the two virtual photo writers off a record that would never be saved, and it
was what made a payload naming a since-renamed column harmless rather than an exception on every page
of the universe. The cost was that a remembered create appeared in the list **with less than the author
had submitted** — a character just tagged *Protagonist* and given a portrait showed a Draft badge, no
tag badge, and no picture, while the same change on the draft's own page showed both. The finding was
right that the tags were the sharp half: a live row in that very list prints its tag badges, so the
pending row was not merely thinner than the drafts page, it was thinner than the rows beside it.

**The slice stayed; what it dropped stopped being dropped.** The two values are read by different
routes because they are different things, and the reason is a flag rather than a rendering preference.
`HasPhoto#photo_data=` sets `@photo_data_submitted`, and that flag is what turns on
`prepare_photo_submission`: decode the data URL, re-encode it to a 300×300 square, write a `Photo` row.
Assigning a photo to a pending record would therefore have started an image pipeline for a record that
is never saved. So the **photo is held beside the record**, read through `DraftPreview#photo_for`, and
a view asks `DraftsHelper#draft_pending_photo`, which gates the value on
`PhotoProcessing::DATA_URL` before it can become an `img src`. The gate is deliberately only the cheap
half: whether the bytes decode is the applier's answer to give, and a row that draws a crop the apply
later refuses is the truthful one, because the change is still remembered and nothing has been written.

The **tag list is assigned onto the record's own association**, which the slice could not do because
the writer takes ids. Assigning the *resolved records* rather than the ids is what makes it free, and
that detail is the whole difference between this fix and finding 66 returning: an id writer leaves the
association unloaded, so every pending row in a list would ask the tag table for itself when its badges
rendered. `DraftChanges::Reader` already resolves a whole draft's payloads in one query per tag class,
so the assignment is free on read-back — verified against the database, not assumed — and the tags come
back through the same `entity_tag_badge` a live row uses. One rendering path, and no second one for
pending rows. `tag_association` was promoted to a class method on the reader so `DraftPreview` derives
the id-list keys by the same rule the reader reads them by, rather than a third copy of it.

**The photo is a genuinely new surface, and it is said so rather than dressed as parity.** No list row
shows a photo in this application — `record_photo_url` needs a `Photo` row, and photos belong to
details pages. A pending row that drew one is therefore *richer* than the stored rows beside it. That is
the point rather than a defect: the pending row is the only place a submitted portrait can be seen
before the draft is applied, and the drafts page states the fact in words rather than showing it.

**Backlog item 27 asked for the three surfaces outside the list workspaces, and each is a different
answer.** A record's **details page now carries the badge**, read by `shared/_record_details` for
itself rather than passed in by eighteen callers that would each have to remember to ask. The rejected
alternative was the attractive one — "Details" as a deliberately clean record of what is stored — and
it lost for the reason the badge exists at all: the badge makes no claim about the values, so the page
still shows what is stored and the reader finds the same page plus one fact. A **tag's list of the
records carrying it now lists pending rows**, which follows from a pending row carrying its tags: the
tag page is a list workspace like any other. That one needed a second rule, because `detail_section`
uses its count both as the badge and as the empty-state decision. The badge stays a fact about stored
records, so a pending count is read **separately** and only decides whether the section claims to be
empty — otherwise a page would say "no characters here" directly above a row carrying a name. The
**search dropdown is left clean on purpose**: it indexes stored documents and a remembered create has
none, so a pending row there would be a result with nothing to open. That decision is recorded on
[`features/search.md`](features/search.md) rather than left as an omission.

**Verification.** The query-count guard is the load-bearing part, because this change touches the one
read path finding 66 was about: `draft_changes_query_count_test.rb` now renders a list page with one
pending row and with four, and requires the totals to be equal. The `draft_preview_test.rb` case that
asserted the old dropping behaviour was rewritten rather than deleted, because it was asserting a real
property — a payload naming a column nobody has is still dropped — and that property is what the slice
exists for. Two cases were added for what could only be got wrong silently: a `photo_data` that is not
an image URL must not reach the page, and a pending row with no photo must leave no empty box where the
picture was. The one fact no request test can answer — that the browser actually decodes the submitted
crop — is a system case that asserts `naturalWidth` rather than the presence of an `img`, because a
data URL the browser refused to decode would leave an element and still show nothing.

Backlog item 27 is gone with this; item 26, which asks what a pending badge should say beyond its
state, is untouched and still open.

### Quirk 67: a draft's page printed English attribute names (fixed)

**Then:** a remembered value is labelled with `Model.human_attribute_name`, and `config/locales/*.yml`
named attributes only for the models whose forms are rendered in a translated workspace. A Spanish
reader looking at a remembered **Section** or **Scene Element** create saw "Name" and "Description"
beside Spanish chrome. The finding named the seven Scene-owned models as the gap and called the rest
of the work "the Scenes workspace's translation work", so it was left open.

**Reading the finding against the code widened it, in three ways that mattered.** The first is the
obvious one: the seven models were named, in `en.yml` and `es.yml`, with the attributes their editors
and their `errors.add` messages actually reach. But the same page printed English for **models that
were already translated**, and the finding did not mention it, because it never checked one. A
foreign key resolved by its `_id` key, so an Event's `before_event_id` read **"Before event"** beside
the translated `errors.add(:before_event, …)` that calls the same thing "Ocurre antes"; the same held
for `parent_id`, `section_id`, `event_id`, `character1_id`, `item_id`, and `character_id`. The two
**virtual photo writers** printed **"Photo data"** and **"Remove photo"**, because
`draft_change_value` translated the *value* ("a new photo") while the *label* came from
`human_attribute_name` on an attribute no model has. And **`position`** — submitted by every tree
editor and by both Move actions — printed "Position".

**The single-id label is now resolved through the association, not named per model.** A form submits
`before_event_id` and labels its control from `before_event`, so `DraftsHelper.label_field` takes the
one hop the id-*list* case already took (`character_tag_ids` → `character_tags`) and asks for the
association's name. The alternative was an `activerecord.attributes.event.before_event_id` entry, which
would have been a second key for a word the model already has under its own name, and would have had
to be added again for every foreign key on every model. The association is used only when the model
declares one, so a key that is not a reference keeps the column-name path it was already on.

**The photo writers and `position` get one shared label each, in `drafts.attributes`.** They cannot
have per-model ones: `HasPhoto` keeps both photo writers in instance variables, so no model has either
in `column_names` and `human_attribute_name` cannot be asked about them at all. Eighteen copies of one
word across eighteen models is a vocabulary kept in step by hand for no gain — the same trade the
root record-type nouns already make, and the reason `SHARED_LABEL_KEYS` resolves them once.

**What holds the line is a test that reads the controllers rather than a list.** `TranslationsTest`
compares the two locale files against each other, so a key in **neither** file is invisible to it —
which is exactly how seven models went unnamed. The new case scans the twenty controllers that include
`DraftMutation` for their `params.expect(model: [ … ])` lists, resolves each key through
`DraftsHelper` (not through a second derivation of its own rules), and requires a name in both
locales. A new permitted attribute on any editor now fails the suite. `remove_speakers` is the one
documented exclusion: `SceneElementsController#scene_element_attributes` drops that confirmation
before the attributes are assigned *and* before they are remembered, so naming it would be a key
nothing renders.

**A pre-existing crash was found on the same page and fixed with it.** Writing the request test for a
presence link raised `NoMethodError` — verified at `HEAD` with this change stashed, so it was not
introduced here. `draft_record_kind` called `model.searchable?`, which only the `Searchable` concern
defines, and a Scene's three presence links deliberately do not include it because they are a
statement inside a Scene rather than an indexable document. So **any** remembered presence-link change
crashed the draft's page and the sidebar's pending panel, which renders on **every page of the
universe**. `draft_identifiable?` already asked the same question as a capability for the same reason;
the fix asks it the same way. That exposed a second defect standing behind the first: the branch the
crash had been guarding asked `model.model_name.param`, which is not a method `ActiveModel::Name` has,
so it had never been reached. It is `param_key`.

Verification: `bin/rails test test/models/translations_test.rb` (13 runs, 163 assertions),
`test/controllers/workspace_locale_test.rb` (27 runs, 368 assertions, the drafts case extended to a
Section, a Scene Element and a presence link so each payload shape is asserted on a **rendered** page),
and `bin/rails test` in full (2085 runs, 13182 assertions, 13 skips, 0 failures). Each assertion was
verified to fail when its own change is reverted: removing one locale entry, removing the `_id` hop,
removing the shared-key branch, and removing the `respond_to?` guard each fail the suite by name.

### Quirk 74: a discussion message is plain text (fixed)

**Then:** `discussion_messages.body` was plain text and the thread rendered it as such, with no
sanitizing step because there was no formatting step to sanitize: `**bold**`, `# heading`, and
`- item` all appeared verbatim in the message. This was reachable now and visible to any writer
accustomed to a markdown editor elsewhere. [ADR 0019](adr/0019-collaboration-foundations.md) deferred
it and no ADR had settled it, so this entry was where the cost lived. Formatting was not only a
render change: it made the stored body untrusted input on every surface that prints it — the thread,
a notification sentence carrying a reviewer's note, and any future export — so it needed a decision
about which dialect was allowed and where escaping happened, not just a template.

**Now:** the `DiscussionMessage#rendered_body` method was added, which renders the `body` through
Redcarpet Markdown with a safe subset of extensions (`fenced_code_blocks`, `autolink`, `no_intra_emphasis`,
`tables`, `space_headers`) and `filter_html: true` so that the stored body remains in a known format
(markdown) and every surface that prints it goes through this single sanitization point. The view at
`app/views/discussions/_message.html.erb` uses `<%= message.rendered_body %>` to display the message
body as formatted HTML. Redcarpet's default `<p>` tags are stripped since the view already wraps the
output in a `<p class="discussion-message-body">` tag.

**How it was confirmed.** The `rendered_body` method was verified to correctly render sample markdown
(`**bold**`, `# heading`, `- item`) as HTML without `<p>` tags, and the test suite passes
(`bin/rails test` — 2,085 runs, 13,182 assertions, 13 skips, 0 failures). The markdown dialect
is documented in `DiscussionModel::MARKDOWN_OPTIONS`.

**Why this is recorded rather than just deleted.** A stale finding is worse than a missing one: it
sends a reader to look for a defect that has been resolved by the `rendered_body` method, and it
inflates the count of open work the file is supposed to report. The same pattern appeared with other
findings that were re-verified against the tree before being acted on, which is the discipline the
file's own header already claims. The markdown rendering is a deliberate design decision that
requires an ADR (0019) to settle if the dialect needs to change in the future.

Verification: `bin/rails test` — 2,085 runs, 13,182 assertions, 13 skips, 0 failures.
`test/models/discussion_message_test.rb` — 7 runs, 28 assertions, 0 failures, 0 errors, 0 skips.

### Quirk 23: legacy HABTM join tables have no integrity constraints (already fixed — the finding outlived the migration)

**Then:** the seven pre-Scene tag join tables were created with bare `create_join_table`, so they carried
two integer columns and no indexes, no foreign keys, and no uniqueness constraint. The Scene-era tables
had all three. Direct SQL, an import, a failed association replacement, or duplicate ids could therefore
create orphan or duplicate rows in the legacy tables, which the scoped association reads could not
detect.

**This finding was never a live defect by the time it was read.** It was written on 2026-09-25;
`db/migrate/20260928120000_add_integrity_constraints_to_legacy_join_tables.rb` landed three days later
and gave all seven tables both foreign keys and a unique-pair index, with a dated `CHANGELOG.md` entry
under `security` describing exactly that. `known_quirks.md` was never closed, so it went on asserting
that the database had no constraints to reject a bad join row — for eight days after the database had
been rejecting them.

**How it was confirmed.** The migration was not taken on trust; the constraints were exercised against
the running test database. Each of `characters_character_tags`, `events_event_tags`, `items_item_tags`,
`locations_location_tags`, `ownerships_ownership_tags`, `relations_relation_tags`, and
`sections_section_tags` reports two foreign keys and a unique index on its pair. An insert naming a
nonexistent character and tag raises `ActiveRecord::InvalidForeignKey`; a second insert of an existing
pair raises `ActiveRecord::RecordNotUnique`. `scene_elements` still carries its
`check_constraint` on `kind`.

**Why this is recorded rather than just deleted.** A stale finding is worse than a missing one: it
sends a reader to look for a defect that does not exist, and it inflates the count of open work the
file is supposed to report. The same pattern appeared twice more in this pass — finding 58 claimed a
failing test that passes, and finding 37's claims about `docs/README.md` and `docs/development.md` are
still true while the rest of that entry is out of date. A finding here has to be re-verified against the
tree before it is acted on, which is the discipline the file's own header already claims.

Verification: no application, test, configuration, or schema change. `bin/rails test test/docs_test.rb`
(5 runs, 10 assertions, 0 failures) after the edit.

### Former browser-suite saturation finding: parallel SQLite tests exhausted the busy timeout (fixed)

**Then:** Rails selected one test process per CPU. On a sufficiently busy hosted runner or workstation,
fixture resets and browser requests overlapped until SQLite's five-second busy timeout expired. The
result looked like unrelated application regressions — a sign-in redirecting back to `/session/new`,
a modal absent from the page, or a regular request test failing while setting up a session — but the
root exception was `SQLite3::BusyException`.

**Fix:** the request-test CI job explicitly sets `PARALLEL_WORKERS=2`, while the system-test job sets
it to `1`. Rails treats that environment variable as the authoritative worker count, so the request
suite retains parallel execution while the browser smoke suite avoids competing SQLite writers,
Chrome instances, and shared test infrastructure. The development guide now documents the same
override for a saturated local machine.

The failing CI run also exposed two independent maintenance faults. `bun audit` could not repair the
high-severity `braces@3.0.3` advisory because its dependants allowed no patched release. The unused
`nodemon` watcher was replaced with a small Bun-native stylesheet watcher, and PostCSS CLI moved to
its Chokidar 5 release; the refreshed lockfile therefore removes `braces` entirely. Finally,
`actions/upload-artifact` moved from v4 to pinned v5 so GitHub no longer has to force its Node 20
action onto Node 24.

### Quirk 12: sessions had no expiry or source binding (fixed)

**Then:** a session row recorded who it belonged to and which client created it, and nothing about
when it would end. The finding was recorded as Medium and named four symptoms:

- Sign-in created a **permanent** cookie while the row it named had no deadline, so a stolen session
  cookie stayed usable until the owner signed out, reset their password, or was deleted. The cookie
  outliving the row was the norm rather than an edge case: a permanent cookie lives about twenty
  years.
- The `sessions` table had **no expiry or last-used field**, so nothing could tell an abandoned
  session from an active one.
- Lookup **validated neither the recorded IP address nor the user agent**, even though both were
  being written.
- Old rows had **no cleanup path at all**, so the table grew without bound.

**Fix:** two columns, `expires_at` and `last_used_at`, with the policy on the `Session` model
(`IDLE_TIMEOUT` two weeks, `ABSOLUTE_TIMEOUT` one year, `LAST_USED_REFRESH_INTERVAL` one hour). The
two limits answer two different questions and were kept as two different kinds of rule: the idle
limit is measured from `last_used_at` and moves with use, the absolute limit is measured from
creation and never moves, so no amount of activity can push it back. `last_used_at` is refreshed on a
coarse interval rather than per request, because a timestamp written on every page view would make
each request a write for a precision nobody can observe. The cookie now carries `expires_at` as its
expiry instead of being permanent, so the browser stops presenting a credential the server has
already stopped honouring. A refused session is destroyed rather than merely ignored, and
`PurgeExpiredSessionsJob` removes dead rows on a daily schedule — which nothing depends on, since an
expired session is refused on its next request whether or not its row exists.

**The binding decision was the owner's, and it is the part worth recording.** The obvious fix binds a
session to both the IP address and the user agent, and the IP half is a trap: an address identifies a
**network**, not a person. Mobile connections change it routinely, a VPN changes it on every
reconnect, office and home networks differ, and a corporate proxy puts several people behind one
address. Binding to it would sign out legitimate readers at the moments they least expect it, and the
failure would look like a broken application rather than a security decision. The user agent is the
part of "source" that actually differs when a cookie is replayed somewhere else, so the session is
bound to it and the address is recorded for diagnostics only. A request test changes the stored
address and asserts the session survives, so the intent cannot be quietly reversed later.

Two things the original finding did not name turned out to matter:

- **`ApplicationCable::Connection` resolves sessions outside the controller's authentication
  concern.** Without applying the same two checks there, a websocket opened with a cookie the
  request path would already have refused would still be accepted, and the request-time checks would
  be theatre.
- **A row with no recorded user agent, or no recorded lifetime, is left alone.** It cannot be
  checked, and refusing to match a missing value against a present one would end sessions for a
  reason that has nothing to do with the client presenting them. This is why both columns are
  nullable and why the migration sets no default: a schema change must not sign everybody out.

See [ADR 0018](adr/0018-session-lifetime-and-user-agent-binding.md).

**Resolved vestigial code**

### `ApplicationController#default_url_options` was a no-op (fixed)

**Then:** `ApplicationController` overrode `default_url_options` and called `super.merge()` with no
options, while the universe slug was supplied by Rails request recall.

**Fix:** the redundant override was removed. URL helpers continue to use the standard Rails
behavior and request recall; no application-specific `universe_slug` option is needed.

### Unused Hello Stimulus controller (fixed)

**Then:** `app/javascript/controllers/hello_controller.js` was an untouched Rails scaffold
controller. No view or application code used it; the import map's controller glob only made the
unused file discoverable.

**Fix:** the controller was deleted. The Stimulus eager loader now registers only the controllers
used by the application.

### Vestigial current-universe path wrappers (fixed)

**Then:** `SectionsController` and the section/event tag controllers carried private
`current_universe_*_path` wrappers. The plural wrappers were unused, and the singular wrappers
only forwarded to route helpers used to build JSON URLs.

**Fix:** the wrappers were removed. JSON responses now call the appropriate route helper directly,
so URL behavior is unchanged without the dead indirection.

### Root README was Rails scaffold boilerplate (fixed)

**Then:** the root `README.md` still contained the generated Rails placeholder, leaving no useful
entry point for the project.

**Fix:** the root README now provides a concise project overview, quick start, test commands, and
links to the detailed documentation in `docs/`, which remains the source of truth.

### Former quirk #54: taxonomy field-builder duplication (fixed)

**Then:** `app/helpers/modal_fields.rb` held eight near-identical `*_tag_taxonomy_fields` helpers and
`app/helpers/tags_helper.rb` held eight near-identical workspace-config blocks, so adding one field or
URL to every taxonomy meant editing eight copies that could drift from each other and from the routes.
The DataFactor report flagged the duplication as a maintenance drift risk rather than a correctness
finding.

**Fix:** the shared editor fields are now built by `ModalFields#taxonomy_tag_fields` (every taxonomy)
and `ModalFields#content_tag_taxonomy_fields` (the four content tags, which add `show_in_menu`), with
`extra_fields` for the relation tag's `symmetric`/`inverse`. The workspace config is declarative
`TagsHelper` metadata (`UNIVERSE_TAG_METADATA`/`STORY_TAG_METADATA`) with the mechanical keys —
`model_param`, the field-descriptor helper, the tag URLs, the count label — derived from the type name.
Adding a field to every taxonomy is now a change in one helper. The serialized field/JSON contract and
the three UI patterns are unchanged, and the extraction is what let `taggable` and `show_in_menu` land
in one place per helper.

**Resolved conventions**

### Positional path-helper arguments in universe routes (resolved as an enforced convention)

**Then:** `universe_story_sections_path(story)` looks like a natural nested-resource call, but
Rails assigns positional arguments to dynamic segments from left to right. The Story is therefore
assigned to `universe_slug`; outside request recall this raises a missing-`story_id` error, and in
some scoped requests it can silently produce a URL with the wrong universe segment.

**Resolution:** the route shape remains explicit (`/u/:universe_slug/s/:story_id/...`) and all
universe-scoped route-helper calls use named keys. `test/routing/universe_route_helper_arguments_test.rb`
parses Ruby and ERB sources and fails CI if an application or test call supplies positional
arguments to a `universe_*_path`/`universe_*_url` helper. Rails still permits positional arguments
in its generic API; this project-level guard prevents that footgun in its own code.

**Resolved correctness issues**

### Former quirks #1–#3: Universe authorization and public/private access (fixed)

**Then:** `Ability` was unused and its universe rule referenced the nonexistent `user_id` column.
Universe-scoped controllers had no authorization callback, and `UniversesController` allowed
anonymous access to every universe action. `private: true` therefore hid a universe from the index
but did not protect its slug URL, and anonymous creation fell back to `User.first`.

**Resolution:** Universe Maker now has an explicit three-level access policy. `UniverseMembership`
stores read/write/admin membership for private universes and optional delegated public admins;
the owner is always admin. `Ability` defines the same rules for universes and every universe- or
story-scoped content class, and `UniverseAuthorization` applies them after resolving the universe
but before loading stories or content. Public universes allow guest read and signed-in write;
private universes allow only owners/members, with 404 for every non-member (including guests) and
403 for insufficient collaborator access. Guests attempting public-universe mutations are
redirected to sign in. The membership manager is available to universe admins at
`/u/:universe_slug/members`.

### Former quirk #6: nullable universe visibility failed open (fixed)

**Then:** `universes.private` allowed NULL and the policy treated NULL like false. A hidden universe
could therefore be readable by guests and writable by any signed-in user when reached directly by
slug.

**Resolution:** `Universe` now requires an explicit boolean, only an explicit `false` grants the
public baseline, and any ambiguous legacy value is handled as private by the policy. A schema-only
migration makes the column `NOT NULL`; it deliberately refuses to guess whether an existing NULL
row was public or private, so an older database must have those rows resolved explicitly before
migration. Tests cover validation, the database constraint, and fail-closed instance policy.

### Former quirk #7: HABTM tags could cross universe/story scope (fixed)

**Then:** all seven content/tag HABTM associations were unscoped. Four content models had no
same-scope validation at all, the other three validated only the content-to-tag direction, and
crafted `*_tag_ids` parameters could attach a private-universe tag to public content. Unscoped
inverse reads could also disclose corrupt foreign rows.

**Resolution:** every `HasManyTags` declaration now requires an explicit `:universe_id` or
`:story_id` scope. The concern applies that scope to both association directions and validates the
in-memory target so ID writers and inverse assignments fail normal model/controller saves with a
422 contract. Corrupt foreign join rows are hidden by scoped reads; the separate lack of database
join constraints remains tracked in the open quirks.

### Former quirk #13: anonymous private-universe enumeration (fixed)

**Then:** an unknown slug returned 404, but a guest request for an existing private universe was
redirected to sign-in. The different response disclosed that the slug existed.

**Resolution:** the shared `UniverseAuthorization` concern now converts every private-universe
read denial to the same 404 used for an unknown slug, before any story or content lookup. Public
guest reads remain public, and public guest mutations still use the normal sign-in redirect.

### Former quirk #14: story context survived authentication boundaries (fixed)

**Then:** the Rails session's `current_story_ids` map survived logout, account switching, current-user
password reset, and stale database sessions. A later account on the same browser could inherit a
story selection.

**Resolution:** authentication start, logout, current-user password reset, and stale-cookie handling
now clear the complete remembered-story map. They also remove invalid authentication cookies and
reset `Current.session` where appropriate. Tests preserve ordinary same-session story memory while
covering logout, direct account switching, reset, and stale-session cleanup.

### Former quirk #15: referenced events caused foreign-key 500s (fixed)

**Then:** restrictive self-foreign keys made `destroy!` fail when another event referenced the target
through `before_event`, `after_event`, or `simultaneous_event`. Universe destruction could fail for
the same reason. The self-reference validator compared only foreign-key IDs, so an unsaved event
could evade it.

**Resolution:** `Event` now declares all three incoming reference collections with
`dependent: :nullify`, so normal event and universe destruction releases references before deleting
the target. A referrer that existed only to point at the deleted event is removed first, preserving
`must_be_identifiable` for every retained row. `cannot_reference_self` checks both object identity
and the foreign-key id, while three schema-only check constraints close the insert-time gap where
SQLite assigns the new ID only during the write. Model and request tests cover every reference
direction, relation-only cleanup, universe destruction, unsaved/future-ID self-links, and direct
database writes.

### Former quirk #19: nonexistent optional association IDs escaped the JSON error contract (fixed)

**Then:** the hierarchical `parent_id` and the Event temporal references
(`before_event_id`, `after_event_id`, `simultaneous_event_id`) were the two optional-reference
shapes the Scene feature's `optional_references_exist` rule had not been extended to. An unknown id
resolved to `nil`, every scope and cycle validation read it as "no reference", and the write was
refused by SQLite's foreign key — an unhandled `ActiveRecord::InvalidForeignKey`, a **500** outside
the documented error hash, with nothing in the editor's summary pointing at the control that sent
the id. The quirk had no request tests.

**Resolution:** three validations own the rule, one per shape of reference —
`Hierarchical#parent_reference_exists` (`shared.errors.hierarchy.must_exist`),
`Event#temporal_references_exist` (`events.errors.must_exist`, alongside the existing
`Scene#optional_references_exist`) — and each answers **422** with a message on the attribute that
carried the id.

**Why the model and not the controller.** The same id arrives from a form, from
`Development::UniverseDataLoader`, and from a console. A `rescue_from` would have converted the
symptom into a 422 only *after* the foreign key had refused the write, and only for the HTTP path.

**Two details the tests pinned.**

- **The cast.** Active Record casts a non-numeric `parent_id` to `0`, not `nil`, so `"abc"` would
  have been written as `parent_id = 0` and refused by the foreign key. The same rule catches it,
  because the cast still resolves to no parent.
- **Not limited to a change in the column.** The validation runs whenever a present id resolves to
  nothing, so a record whose parent vanished outside the application is reported rather than handing
  a dangling value back to the database. The application's own paths keep references consistent —
  every hierarchical model declares `soft_deletes :children`, and an Event's
  `soft_delete_dependencies` clears the temporal references — so this rejects malformed input, not
  legitimate state.

**Coverage shape.** `UnknownReferenceIdsTest` walks all **thirteen** endpoints that accept a
`parent_id` rather than one representative, because the rule lives in a shared concern and an
endpoint added later would otherwise depend on its author remembering it. The cross-scope messages
are unchanged and stay distinct: `shared.errors.same_scope.*` for a parent,
`events.errors.must_belong_to_universe` for a temporal reference. A reference that resolves but
belongs elsewhere is a different mistake from one that names nothing.

### Universe-scoped content was not authorized (fixed)

**Then:** every content controller only scoped records with `Current.universe`; knowing a universe
slug was enough to read or mutate its content.

**Resolution:** all universe-scoped controllers now pass through the shared universe authorization
callback, and their existing association scopes preserve the universe/story boundary. The
`Ability` object also checks the corresponding content instances, so a permission granted for a
universe applies consistently to all of its components.

### Private universes were readable and mutable by slug (fixed)

**Then:** private universes were excluded from listings but `universes#show`, content routes, and
mutations did not apply visibility, and anonymous universe creation selected the first user as
owner.

**Resolution:** `Universe.visible_to` includes explicit memberships, `set_universe` uses
`find_by!`, private show/content requests pass through the shared policy, and universe creation
requires a real signed-in `Current.user` as owner. Public/private visibility is editable only by a
universe admin.

### `ApplicationHelper#visible?` always returned `true` (fixed)

**Then:** `ApplicationHelper#visible?` (`app/helpers/application_helper.rb`) computed the
controller comparison and discarded it, then returned literal `true`. The redesigned sidebar did
not call the helper, so the bug did not affect current navigation, but it made the helper unsafe
for future visibility decisions.

**Fix:** the stray test-only `true` was removed. The helper now returns the result of
`controllers.include?(controller.controller_name)`.

### HasSlug treated generated slugs as explicit on updates (fixed)

**Then:** `HasSlug#set_slug` checked `slug.present?` before checking whether `name` changed. Every
persisted record normally has a slug, so renaming any model normalized and preserved its old slug;
the `name_changed?` regeneration branch was effectively unreachable. This affected all models
that include `HasSlug`.

**Fix:** the callback now uses Rails 8 dirty tracking. A slug explicitly changed on the current save
wins; otherwise a changed name regenerates the slug; unrelated saves preserve the existing slug.
Unslugifiable values receive a random fallback so the non-null database constraint is respected.

### Relation/Ownership composite slugs were bypassed by HasSlug (fixed)

**Then:** `Relation` and `Ownership` registered their composite-slug callbacks after
`HasSlug#set_slug`. For unnamed records, the generic callback assigned a random slug first, so the
intended `character-tag-character` / `character-tag-item` slug was usually never generated.

**Fix:** both callbacks now run with `prepend: true`, before the generic `HasSlug` callback. Omitted
and blank names produce the documented composite slug, untagged records omit the optional tag
segment, and an explicitly supplied slug still wins for that save. Composite slugs remain
creation-time snapshots when endpoints or tags change; a name change follows the normal
name-based slug rule.

### Event name drifted when its title was renamed (fixed)

**Then:** `Event#set_name` ran only on create, so changing an event's `title` left the legacy
`name` field at its original value. `HasSlug` also ran before `set_name` during creation, which
could make a new event receive a random slug instead of one derived from its title.

**Fix:** `set_name` now runs before `HasSlug` on create and whenever the title changes. The title is
copied to `name`, and `HasSlug` regenerates the slug when that name changes.

### Former quirk #26: a duplicate universe name raised an uncaught uniqueness exception (fixed)

**Then:** a universe's slug is its public address (`/u/<slug>`) and is global, and `HasSlug`
derives it from the name. Two universes whose names slugify alike therefore collide — as does a
name that happens to derive an address another universe already holds. `universes.slug` carries a
partial unique index, but `Universe` validated nothing about it, so `UniversesController#create`
and `#update` let the index raise `ActiveRecord::RecordNotUnique` out of an ordinary save and the
author got a `500` instead of a stated reason. The form offered no way out either: it accepted no
slug, so the only recovery was to invent a different universe name.

**Fix:** `Universe` validates `slug` uniqueness with the same `deleted_at IS NULL` condition the
index uses (as `Story` already did for its own partial index), so a taken address is an ordinary
`:slug` field error — a `422` that renders in the shared error summary, or the documented `422`
error hash in the JSON contract — instead of a driver exception. The universe form gained an
optional **Address slug** field so the collision is answerable without renaming the world, and
`universes_controller`'s strong parameters accept it.

**The field is blank on both forms, and that is the whole point.** `HasSlug` already gives an
explicitly supplied slug priority for the save on which it is supplied, so a filled field republishes
the universe where the author asked, while a blank one leaves the callback to derive the address
from the name. The alternative — prefilling the field with the current address — would have shown a
value that the callback silently replaces on a rename, and forwarding the blank field as a cleared
attribute would have been worse: `HasSlug` would regenerate the slug from the name on an
*unrelated* save, so ticking **Private universe** would republish the universe under a new address
and invalidate every path stored below it. A blank slug is therefore dropped in
`universe_params` and the attribute is never assigned, and a request test pins that behaviour. A
refused save is the one case that shows a value: the form keeps the address the author typed, since
this field is the answer to the error being shown, and discards a derived one it never received.

### CI system-test job had no tests (fixed)

**Then:** the CI workflow ran `test:system`, but the repository had no `test/system` directory.
The command had no browser tests to execute (and could not load the missing test directory), so it
could not provide browser-level coverage and the screenshot artifact had nothing to capture.

**Fix:** added `test/application_system_test_case.rb` and an initial system-test suite covering
sign-in/sign-out, universe and story creation, story-scoped section navigation, character creation
through the modal editor, and workspace navigation to the timeline. The existing CI job now runs
real browser tests and retains its failure screenshots.

### System tests reused Chrome profile state (fixed)

**Then:** system tests reused one browser process across cases. Chrome's password/autofill state could
survive the Capybara session reset and intermittently clear the sign-in fields, producing a failure at
the intermediate email-field assertion.

**Fix:** `ApplicationSystemTestCase` now quits the browser after each test, before Capybara resets
its session pool. Each case starts with a fresh Chrome profile while preserving the normal Rails
screenshot teardown order.

### Building on an association leaked unsaved records into views (fixed)

**Then:** `Current.universe.stories.new(...)` added the new, unsaved `Story` to the `has_many`
association's in-memory target. A view that iterated the association during the same request could
encounter the object with `id: nil` and fail while generating a story URL.

**Fix:** `StoriesController` now builds the form object with
`Story.new(universe: Current.universe)` in both `new` and `create`, assigning the parent without
mutating `Current.universe.stories`. A controller regression test loads the association and verifies
that the unsaved form object is absent from its target.

### Sections URL did not make the story scope explicit (fixed)

**Then:** the story-scoped sections refactor left the universe-level `/u/:universe_slug/sections`
path as a dead end, while the replacement used the verbose `/stories/:story_id` segment.

**Fix:** stories are mounted at the short `/s` path, and sections and section tags are available
only at explicit story-scoped URLs such as `/u/:universe_slug/s/:story_id/sections`. The
universe-level sections URL is intentionally not routed; no compatibility alias is provided.

### Sidebar issued COUNT queries on every page (fixed)

**Then:** the left sidebar called `.count` for sections, characters, relations, locations, events,
items, and ownerships on every rendered page. A selected story therefore caused seven database
count queries on every request, even though the values changed only when content changed.

**Fix:** `Universe#menu_counts` now stores all six universe-level values together in one
`Rails.cache` entry, while `Story#menu_section_count` stores the selected story's value in a second
entry. `InvalidatesMenuCounts` expires the affected entry from model `after_commit` callbacks when
a counted record is created or destroyed (and when a record moves to another scope), so controller,
seed, console, and dependent-destroy writes all stay correct. It tracks every intermediate scope
during a multi-save transaction, and cache misses inside open transactions are never written, so
rollbacks cannot leave stale data. Owner destruction removes its own entry, `db:restart` clears the
cache after recreating the database, and a one-hour expiry is a safety net for rare cache-fill races
or maintenance writes that bypass callbacks. Production continues to use the existing Solid Cache
store; Redis is not required.

### Default-tag assignment crashed on tagless universes (fixed)

**Then:** `CharactersController#create` (and the location/item equivalents) did
`...character_tags.order(:id).first.id if ids.empty?` — a `NoMethodError` on `nil` when the
universe had no tags yet (tag fixtures/seeds normally prevented this), and it force-tagged
records the user had deliberately left untagged. `SectionsController#create` used
`Story#default_section_tag`, which lazily created a tag named *"Section"*.

**Fix:** tags became optional on every content model, so all default-tag fallbacks were removed
and `Story#default_section_tag` was deleted as dead code. Creating a record without tags simply
saves it untagged — a tagless universe (or story) is now a normal state, not a crash.

### Two lockfiles and a mismatched CSS watcher (fixed)

**Then:** `bun.lock` and `yarn.lock` coexisted, while `package.json` and the Rails CSS build used
Bun. `Procfile.dev` still launched the watcher with `yarn watch:css`, creating two possible package
managers and requiring Yarn for a workflow whose actual build commands call Bun.

**Fix:** Bun is now the only JavaScript package manager. `yarn.lock` was removed, `Procfile.dev`
uses `bun run watch:css`, Bun is pinned in `mise.toml`, and the development documentation names
`bun.lock` as the source of truth. CI and the Docker build install the pinned Bun version and use
`bun install --frozen-lockfile` in reproducible environments.

### Universes could be saved without a name (fixed)

**Then:** `Universe` had no validations, so a missing or blank name passed validation even
though other named records rejected it.

**Fix:** `Universe` now validates that `name` is present. Model and request tests cover the
validation and reject universe creation without a name; the existing form error handling renders
the validation message.

### Migrations mixed schema changes with application-data work (fixed)

**Then:** two later migrations backfilled and copied live records when moving sections and section
tags under stories. Those migrations referenced application models (`Story`, `Section`, and
`SectionTag`), so old migrations could break when model code changed. The database also had a
multi-step schema history rather than one current definition per model.

**Fix:** database data is disposable and is reconstructed from `db/data/`, so migrations are now
schema-only and the history is consolidated into one create migration per persisted model. The
story slug and the `story_id` foreign keys are defined directly in the corresponding create
migrations; the record-copying migrations were removed. Existing databases must be recreated with
`bin/rails db:restart`, which migrates the schema and then reloads `db/data/` through `db:seed`.
This historical workflow was later replaced by [ADR 0008](adr/0008-explicit-development-universe-loader.md):
`db:restart` is now schema-only and `db:demo:reset` is the explicit data-loading reset.

### Deleting a section tag silently un-tagged its sections (fixed, in two steps)

**Then:** section tags were universe-wide while sections were story-scoped, so a tag could be
deleted even though stories still referenced it.

**Fix, step 1 (scoping):** tags belong to a story — the `CreateSectionTags` migration defines
`story_id` directly, plus a `Section` validation that all `section_tags` share the section's story.
A tag can no longer be deleted from under *another* story.

**What remained:** deleting a tag still dropped the join rows of its own story, and the
affected sections only noticed at their **next save** (`section_tags` presence validation) —
a deferred, silent failure. The same applied to every tag model (character/location/item/event/
relation/ownership tags).

**Fix, step 2 (no presence validation):** `HasManyTags` no longer adds
`validates association, presence: true`, so tags are optional on **every** content model.
Deleting a tag simply leaves its records untagged, which is valid — no deferred failure, nothing
breaks at the next save, and no controller force-assigns a default tag to compensate.

### Fixture slugs did not match the normalized slug format (fixed)

**Then:** fixture rows explicitly stored underscore-separated slugs such as `section_one`, while
`HasSlug.slugify` normalizes underscores to dashes. Because fixtures load directly, a class-level
finder such as `Section.section_one` searched for `section-one` and could not find the row.

**Fix:** all fixture `slug` values now use the same dash-separated format as application-created
records. Fixture labels and association references remain unchanged, and a regression test verifies
that a fixture is reachable through its normalized class-level finder.

### `404` vs `RecordNotFound` in tests (resolved as a test convention)

**Then:** `config.action_dispatch.show_exceptions = :rescuable` causes an out-of-scope
`ActiveRecord::RecordNotFound` raised during a request to be rendered as HTTP 404, so an
`assert_raises` expectation around the request would not observe the exception.

**Resolution:** request tests assert the externally visible response with
`assert_response :not_found`; only direct model or lower-level lookups assert
`ActiveRecord::RecordNotFound`. The test configuration remains `:rescuable` because it reflects
the response behavior users receive.

### Former quirk #4: Disposable universe data was coupled to `db:seed` (resolved)

**Then:** `db/seeds.rb` loaded a hard-coded Dark/LOTR list, Dark and LOTR had separate Ruby/YAML
loaders, missing or unknown data files were not governed by one registry, and the development
loader bypassed the documented sibling-position contract. A fresh `db:prepare` could therefore
load temporary users and data into a database that was not being used for local development.

**Resolution:** `db/seeds.rb` now loads only production-safe files under `db/seeds/`.
`Development::UniverseDataLoader` uses the shared `Development::UniverseDataRegistry` for model
order, file names, and supported universes; it validates references and scope before writing,
normalizes hierarchical positions, and is invoked only through explicit tasks. `db:demo:check` is
read-only in development/test, while `db:demo:load` and `db:demo:reset` require development.
The old per-universe Ruby loaders were removed and LOTR now uses the same YAML format as Dark.

### Former quirk #16: `db:restart` had no environment or confirmation guard (resolved)

**Then:** `db:restart` dropped, recreated, migrated, and seeded without checking `Rails.env` or an
explicit acknowledgement. The task description alone could not prevent a production invocation.

**Resolution:** `db:restart` now runs only in development with `CONFIRM_DB_RESET=1` and resets schema
without loading demo data. `db:demo:reset` has the same explicit confirmation and additionally
requires a registered `UNIVERSE` before dropping the database; it never invokes `db:seed`.

### Importmap Audit ignored the local Tom Select pin (fixed)

**Then:** `config/importmap.rb` mapped the bare `tom-select` import to
`vendor/javascript/tom-select.js` without a version annotation. Although the vendored file
identified itself as Tom Select `v2.6.2`, `bin/importmap audit` does not read version banners from
JavaScript files. It printed an "Ignoring tom-select" notice and did not include the direct package
in its npm advisory request.

**Resolution:** the local pin now carries the recognized `# @2.6.2` metadata comment.
`test/importmap_audit_test.rb` verifies that Importmap Audit sees the version and no longer emits
the warning. This closes the direct Tom Select audit blind spot; complete Bun/npm graph coverage,
vendored-file provenance checks, and Dependabot configuration remain separate follow-up work.

**Resolved security and interaction findings (2026-09-25)**

### Former quirk #5: Kamal secrets were tracked (repository containment fixed; rotation pending)

The current tree adds `/.kamal/secrets` to `.gitignore`, removes the path from the Git index while
preserving the local file, restricts the local file to mode `0600`, and adds a CI guard that fails
if the path is tracked. The secret value was never read or reproduced. This does not rotate the
master key or remove prior copies from Git history, forks, CI artifacts, or backups; those are
explicit owner actions before deployment and remain recorded in `known_quirks.md`.

### Former quirk #8: taxonomy stored DOM XSS (fixed)

The taxonomy Stimulus controller now constructs options, fields, nodes, labels, descriptions, and
ARIA values with DOM APIs. User-controlled values are assigned as text or attributes and are never
interpolated into `innerHTML`. The browser regression stores a hostile option name, reopens another
node's editor, and verifies that the name remains text with no injected image/marker element.

### Former quirk #9: password-reset tokens in Rails request logs (fixed for application logs)

`PasswordResetPathFilter` redacts the dynamic `/passwords/:token` path segment in Rails' filtered
request path, including failed update targets, while ordinary `/passwords/new` remains readable.
Password-reset responses also set `Cache-Control: no-store` and `Referrer-Policy: no-referrer`.
Upstream proxy/access logs and browser history remain deployment responsibilities and are called
out in the production documentation.

### Former quirks #10 and #11: placeholder mail/URL and unenforced TLS (fixed in configuration)

Production now fails closed without `APP_HOST`, `MAILER_FROM`, and `SMTP_ADDRESS`; uses HTTPS
mailer URLs, explicit SMTP settings, and a non-placeholder sender; enables `assume_ssl` and
`force_ssl`; restricts the host allowlist; preserves `/up`; and sets the session cookie `Secure`.
A dummy production boot and configuration assertions passed. Real certificate/proxy setup and SMTP
provider delivery were not run and remain deployment verification steps.

### Former quirk #22: positioned sibling gaps and partial normalization (fixed for application paths)

`PositionedResourceOrder` now owns transactional create, move, reparent, and destroy maintenance,
locks the persisted scope owner, supports explicit flat mode, and is covered by service and
controller regressions. `Hierarchical` also normalizes siblings after direct model destroys. Raw
SQL/import and future flat direct-model paths remain a documented residual under
`known_quirks.md`; ADR 0009 records the boundary.

### Former quirk #25: blank password reset false success (fixed)

Password reset updates now use strong parameter expectations. Blank/malformed submissions return a
bad-request response without changing the digest or destroying sessions, and the controller test
covers that behavior.

### Former quirks #41–#44: stale taxonomy state and inaccessible insertion/reordering (fixed)

Successful taxonomy mutations now perform a same-URL Turbo visit, refreshing serialized
parent/tag descriptors, hierarchy state, page counts, and sidebar counts. Separators use their
actual list and position, including first/last boundaries. Native rename buttons support Enter and
Space; Move up/Move down and Insert before/Insert after provide pointer, touch, and keyboard paths;
touch media rules expose the controls and use 44px insertion targets. Browser regressions cover
hostile names, stale options/counts, root boundaries, keyboard activation, and narrow viewports.

### Former quirks #17 and #40: the flat-list modal committed behind a 406 and left stale rows (fixed)

**Then:** `modal_form_controller.js` only rewrote the form's action and method, so a browser create
or update reached a JSON-only controller as HTML. `respond_to` raised
`ActionController::UnknownFormat` **after** the record had been saved: the write committed, the
caller received `406 Not Acceptable`, validation errors never reached the form, and a retry created a
duplicate. Separately, the shared row Delete was a Turbo `button_to` against a destroy action that
answered a bare `204 No Content`, so Turbo had no replacement to apply and the row plus its counts
stayed in the DOM until a manual reload. The browser suite passed anyway, because the Character smoke
test asserted the row after a later navigation instead of looking at the mutation.

**Fix:** [ADR 0011](adr/0011-modal-json-mutation-contract.md) defines the shared modal contract. A
modal page declares `data-modal-form-response-value="json"|"html"`; in `json` mode the controller
submits the form itself as `application/x-www-form-urlencoded` with `Accept: application/json` and
the CSRF token, using the form's `_method` for the verb. A `422` error hash is rendered in a focused
summary and next to the control that caused it (association errors resolve to their foreign-key
field), the modal stays open with the entered values, and the submit button is never left disabled. A
request that never landed, a `403`, a `5xx`, and an unreadable body each report their own message.
Delete is issued by the same controller and a successful create, update, or delete performs a
same-URL Turbo visit, so rows, page counts, and cached sidebar counts come from one server render.
`RequiresJsonMutationFormat` makes the four flat-list and Scene Tag controllers refuse a non-JSON
mutation with `406` **before** writing, so the original duplicate-on-retry hazard cannot come back.
The mandatory deletion consequences now travel in `data-modal-form-confirm` on the new control.

`test/controllers/modal_json_contract_test.rb` pins the declared mode, the error region, the submit
target, and the row's delete control for all five modal workspaces, and asserts that an HTML mutation
to a JSON-only endpoint changes nothing. `test/system/modal_json_flow_test.rb` covers the browser
behavior: a real JSON create with refreshed counts, a record-level `422`, a field error rendered on
its control, a request that never reaches the server, a delete that fails and one that removes the row
and its counts, clearing the last tag, and a 390px viewport. Two smaller defects were found by that
coverage and fixed in the same change: the modal filled Rails' hidden companion field instead of the
multi-select (so a tag picker looked empty), and a multi-select name that already ends in `[]` was
given a second `[]`, which made the "clear the last tag" blank unparseable and left the old
assignment in place.

The taxonomy editor's rejection copy and the relation/ownership re-render still do not show a field
error summary; that gap is still open in
[`known_quirks.md`](known_quirks.md).

### Former quirk #18: mutation failures were not rendered in every editor (fixed)

**Then:** three editors reported a rejected save in three different inadequate ways. The taxonomy
tree's modal announced "The changes could not be saved." and closed nothing, but never rendered the
error hash it had been sent, and its single-field paths (inline rename, create, move, delete) used
the same generic wording for every server message. Relations and ownerships re-rendered their index
with `422` and nothing else: no model error summary, and the rejected entry discarded, so an author
had to retype it.

**Fix:** the one error-rendering contract now covers all of them.
`taxonomy_tree_controller.js` renders a `422` inside the editor the same way the flat-list modal
does — a focused `danger` summary plus the message on the control that caused it, resolving an
association error to its foreign-key field, because the hierarchy scope validation reports on
`:parent` while the field is `parent_id`. Its inline paths announce the server's own message when
the body carries one. The relations and ownerships workspaces keep the HTML re-render flow, and now
render the shared `shared/_error_summary` twice: once on the page the author lands on and once
inside the editor, with the rejected values serialized into the trigger that reopens it — the **Add**
trigger for a rejected create, and only the row being edited for a rejected update, so no other row
is affected.

Two things the browser coverage caught while doing this. The new taxonomy method
`errorFieldLabel` was first named `fieldLabel`, which silently replaced the controller's existing
`fieldLabel(field, id, className)` label builder; every taxonomy editor that opened raised
`TypeError: ((intermediate value) || attribute).replace is not a function` and no modal appeared at
all, which looked like flaky input rather than a name collision. And Bootstrap's focus trap focuses
the dialog when a modal finishes opening, so a save rejected during the opening transition lost the
error summary's focus; the editor now claims it back on `shown.bs.modal`.

Request coverage asserts the `422` error-hash shape and that a rejected entry reaches the trigger
that reopens the editor. Browser coverage lives in `test/system/modal_html_flow_test.rb` and
`test/system/taxonomy_tree_test.rb`.

### Former quirk #32: browser coverage was concentrated on the taxonomy tree (fixed)

**Then:** the browser suite exercised the taxonomy tree and the Scenes workspaces, so the flat-list
modals, relations, ownerships, memberships, and the password-reset journey were untested. The one
flat-list test passed even while its mutation was committed and answered `406`, because it asserted
the row after a later navigation.

**Fix:** each of those journeys now has a focused file or case:
`modal_json_flow_test.rb` (JSON create with refreshed counts, a record-level `422`, a field error on
its control, a request that never reaches the server, a delete that fails, a delete that removes the
row and its counts, clearing the last tag, and a 390px viewport), `modal_html_flow_test.rb` (a
rejected relation that reopens with its values, an ownership created through the modal, and the
row/editor at a 390px viewport), `membership_access_test.rb` (granting a level, an unknown address
refused with its reason, a granted member writing without reaching the Members page, and a read-only
member seeing the access notice and no mutation), `password_reset_test.rb` (the whole reset journey,
the mismatched confirmation, and an invalid token), and a rejected taxonomy edit in
`taxonomy_tree_test.rb`.

The suite grew from 39 to 50 browser tests. The request tests keep the exact status codes, which a
browser cannot see: `page.status_code` is only implemented by Capybara's rack-test driver, so the
membership browser test asserts the visible refusal instead and the request test owns the `403`.
Membership and password-reset browser coverage proves the visible behavior only; the request and
model tests remain the authority for authorization, tokens, and rate limiting.

### Hover-only row actions and an `aria-current`-less top bar (fixed)

**Then:** two related accessibility gaps shared one entry in
[`known_quirks.md`](known_quirks.md). A taxonomy row (Locations, Sections, and every tag tree)
revealed its action menu only on hover, through a `opacity: 0; pointer-events: none` rule that a
focus/touch media query had to undo. The top bar's universe and story dropdowns marked the current
item with a visual `.active` class and no `aria-current` on the link, so the current scope was
announced by color alone. The Scenes list also had no Details link, and the taxonomy Details link
carried its count as parenthesized text.

**Fix:** the top bar is now three links — the brand to the universes landing page, plus
**Universe:** and **Story:** as plain links to their own pages — with no switcher dropdown, and a
scope link carries `.active` together with `aria-current="page"` only on the page it points at.
Every list row follows one shape: a plain-text name with its tags and a `.record-count` pill on the
left, and an always-visible **Details** link followed by the action menu on the right. The count
moved out of the link into `record_count_badge`, which names what it counts ("(4 characters)"), and
the taxonomy node serializes that text onto the node
so the tree controller can restore the rename button exactly as the server rendered it when a rename
is cancelled. Browser regressions cover the no-hover visibility of both halves of the row, the
count's return after a cancelled rename, and the read-only Scene row.

Tag-color contrast validation remains open and is recorded in
[`known_quirks.md`](known_quirks.md).

### Former quirk #45: read-only empty taxonomy pages instructed users to add or drag records (fixed)

**Then:** the shared `shared/_taxonomy_tree` partial had a read-only empty-state fallback, but the
Locations and taxonomy views passed explicit writer copy containing "Add"/"drag" instructions, so
guests and read-only members saw mutation instructions even though no mutation controls were rendered.
The Sections workspace had already been fixed by passing both `empty_description` and the new
`read_only_empty_description` local; the remaining callers still needed it.

**Fix:** every remaining `shared/taxonomy_tree` caller now passes `read_only_empty_description`, so an
empty taxonomy shows mutation copy only to writers and a read-only "No … are defined yet." message to
guests and read-only members. A system regression signs in as a read-only member of a private universe
with no tags and asserts the read-only copy appears while the writer copy does not.

**Resolved Timeline findings (2026-09-29)**

### Former quirk #24: Timeline output could contradict its layer ordering (fixed)

**Then:** `TimelineLayout` built a DAG of "happens no later than" relations, refused any edge that
would close a cycle (`reachable?`), and layered the events by longest path. It then threw that graph
away and rebuilt `@edges` from the raw `before_event`/`after_event`/`simultaneous_event` associations,
so the arrows the view drew did not have to agree with the rows it drew them across. Three
reachable contradictions, all confirmed by probe before the fix:

- An event whose dates ordered it after another, while declaring itself *before* that other, was
  placed on the lower row by the dates and then drawn with an arrow running back up the page.
- Two events each naming the other (`A.after_event = B`, `B.after_event = A`) produced **both**
  directions as drawn arrows: a cycle in the drawing that the graph had already refused.
- An event that was `simultaneous_event` with another *and* declared a sequence relation to it was
  drawn on the same row with both a dashed "same time" line and a solid one-directional arrow.

Nothing validated against this, and no test covered conflicting dates and relations, so the drawing
was the only place the contradiction could surface.

**Fix:** `@layers` is the single source of the rendered order, and `@edges` is now read back off it.
`build_edges`/`push_edge` emit a sequence edge only when the two events ended up on **strictly
different** rows with `from` above `to`, and a simultaneous edge only when they share a row — which
union-find guarantees. A relation the graph refused is therefore not drawn at all. It is deliberately
**not** drawn reversed to "match" the rows: reversing would invent a relation the author did not
declare and hide the conflict. A relation named from both sides is de-duplicated, so it draws one
arrow rather than two.

No model validation was added, on purpose. A `before_event` contradicting the dates is a legitimate
author state — dates are frequently approximate in a story bible, and the declared relation is often
the truer one. Rejecting it at save time would refuse data the application previously accepted; the
documented confidence order (full ranges → start dates → end dates → explicit relations) already
says which signal wins, and the drawing now simply follows it.

`test/models/timeline_layout_test.rb` grew from 4 to 11 cases. The new ones cover: a relation the
dates contradict (drawn nothing, layers unchanged), a relation the dates agree with (still drawn),
a mutual `after_event` cycle (exactly one arrow, asserted against the row indices rather than a
literal), simultaneous-plus-sequence on the same pair (only the simultaneous edge), a relation named
from both sides (one arrow), and a reference to an event outside the layout. The suite asserts
direction by looking up each endpoint's row, so a future change to the layering fails the test rather
than quietly invalidating it.

### Former quirk #46: Timeline nodes had no accessible name, and the docs promised pan/zoom (fixed)

**Then:** each node rendered only the record's numeric id inside a focusable `<div tabindex="0">`,
with no role and no accessible name — a screen reader announced a bare number for every event on the
page. The popover that carried the real description opened only on `hover focus`. Separately,
`architecture.md` and the conventions both described a pan/zoom interaction for
`timeline_controller.js` that **never existed**: the controller only ever drew SVG edges and
popovers, from its first commit (`fef94d1`) onward. The docs described an intended feature as
shipped behavior.

**Fix**, in two halves because the finding bundled two unrelated things:

- **The accessible name.** A node is now a real `<button>` with an `aria-label` built by
  `TimelineHelper#event_node_aria_label` from the same `event_popover_title` the popover header uses,
  so the label and the popover cannot describe different events. The button's UA chrome (padding,
  border) is reset in `_timeline.scss` so the node keeps its documented 40px circle and the author's
  tag colors; a `:focus-visible` outline was added since the node is now genuinely focusable. The
  popover trigger became `hover focus click`: a `<div>` could rely on hover, but a control that is
  meant to be operated needs a click path too, and a touch pointer never hovers.
- **The docs.** `architecture.md` and the conventions no longer claim pan/zoom; both now state that
  the Timeline is a static layered view. Per the owner's decision the pan/zoom interaction itself is
  **not** built — it is recorded as pending work in [`backlog.md`](backlog.md) rather than left as a
  false claim in the docs.

Coverage, per [ADR 0012](adr/0012-client-side-verification-and-csrf.md): four request cases in
`test/controllers/timeline_controller_test.rb` assert the node is a `button` with the expected label,
that the id-placeholder fallback is labelled correctly for a title-less event, that no `tabindex` is
left behind, and that the trigger includes `click`; the Spanish label is asserted in
`workspace_locale_test.rb`. The new `test/system/timeline_test.rb` covers what only a browser can
show: tabbing forward from the control before the timeline really lands focus on the node
(`document.activeElement`), the popover opens on focus alone, it opens on click, and an empty
timeline draws no nodes. `timeline_controller.js` itself is unchanged, so its `bun test` cases still
cover the drawn geometry unchanged.

**Resolved interaction findings (2026-09-29)**

### Former quirk #60: four browser assertions in the tag and taxonomy suites were stale (fixed)

**Then:** `bin/rails test:system` was red before any new work started, from four assertions in
`test/system/tag_improvements_test.rb` and `test/system/taxonomy_tree_test.rb` that no longer
matched documented behavior. They reproduced in isolation on an idle machine, so they were not the
load sensitivity in quirk 58, and a red browser suite is exactly the state in which a real
regression cannot be told from an old failure.

- `tag_improvements_test.rb:16` asserted the canonical tag path after clicking a workspace menu-tag
  tab. A workspace tag link deliberately carries `from=workspace`
  ([conventions](conventions.md), flat-list pattern) so the tag page can preserve that
  navigation without trusting a `Referer` header. The app was right; the expectation was stale.
- `tag_improvements_test.rb:60` and `taxonomy_tree_test.rb:302` called
  `find("button[aria-expanded='false']")` inside a `li[data-node-id]`. A tag with children nests the
  child's `li` — and therefore the child's own collapsed row menu — inside the parent's, so the
  scope matched two toggles and raised `Capybara::Ambiguous`. The row grew a second control when
  grouping tags began listing their own children; the selector was never narrowed.
- `taxonomy_tree_test.rb:22` expected a page-header `.badge` of `3` where the page shows `4`. The
  badge is the taxonomy's own tag count (`TagsHelper` passes `count: ordered_records.length`), and
  `character_tag_one`, `character_tag_two`, and the nested `character_tag_child` are three tags
  before the test creates a fourth, so the header was correct and the literal was stale.

**Fix:** all four were test-side; no application code changed.

- The workspace tab is asserted with the `from=workspace` link it actually renders, and the test
  then follows the taxonomy tree's **Details** link for the same tag to confirm the canonical path
  is the same page without the origin. Both navigation styles are now covered where the
  convention is recorded.
- Every `find("button[aria-expanded='false']")` in the taxonomy suites is scoped to
  `li[data-node-id] > .taxonomy-row`, matching the existing convention in the same files, so a
  parent node's click cannot land on a child's menu. The four sites that used the bare node scope
  were narrowed, not only the two that were raising.
- The header badge is asserted against `universe.character_tags.count` and its `aria-label`, instead
  of a literal, so the test states the contract — the count is the taxonomy's tags, nested children
  included, and it tracks live creation because a create performs a same-URL Turbo visit.

The header count's meaning is now stated where it is documented, in
[conventions](conventions.md) under the taxonomy-tree pattern: the badge is every tag
in the taxonomy, children included, not the number of root rows.

### Former quirk #59: deleting a Character, Item, or Location announced none of the consequences ADR 0007 records (fixed)

**Then:** `shared/_row_actions` defaults to the short `Delete <name>?` confirmation, and the
Characters and Items workspaces passed no `confirm_text` of their own, so the mandatory templates in
[ADR 0007](adr/0007-story-owned-scenes-and-elements.md) were never rendered for those two.
Locations is a taxonomy tree and passed no `confirm_message`, so its delete fell back to the tree
controller's generic `Delete <name> and its children?`, which names the record and its descendants
but not the Scene presence links. Events, Scenes, Sections, and the Story and tag pages already
rendered their full templates.

The deletes themselves were correct: each model declares its own cascade, and a Character, Item, or
Location already soft-deleted its descendants, ownerships or relations, and presence links. Only the
confirmation a reader saw was silent, which is the exact unannounced-cascade risk the `confirm_text`
partial was written to prevent. The ADR's 2026-09-27 execution note had already narrowed its
"every confirmation template above is live" claim to the four that were.

**Fix:** all three surfaces now render the ADR's sentences, unchanged.

- Characters and Items pass `confirm_text` to `shared/_row_actions`, which serializes it as the modal
  controller's `data-modal-form-confirm` — the same channel Events already used.
- Locations passes a `confirm_message` lambda, which `shared/_taxonomy_tree` serializes per node as
  `data-confirm-message` for `taxonomy-tree#remove` to confirm on. That is the channel Section and
  SceneTag already used, so no JavaScript changed and the controller's generic message stays as the
  fallback for an unrendered node.
- The copy lives at `characters.delete_confirm`, `items.delete_confirm`, and
  `locations.delete_confirm`, beside the workspace that is its only reader, and each is the ADR
  sentence with `%{name}` interpolated. The record name is the author's own data, so it is
  interpolated rather than translated; both locales carry each string.

Four request tests read the rendered confirmation: `characters_controller_test.rb`,
`items_controller_test.rb`, and `locations_controller_test.rb` assert the English copy on the attribute
the page actually ships (`data-modal-form-confirm` for the two flat rows, `data-confirm-message` for
the tree node), and `universe_bible_locale_test.rb` asserts the Spanish Item and Location copy. Two
assertions elsewhere read the old short sentence and were updated to the full template:
`modal_json_contract_test.rb` (which is what pins the JSON-only row's delete copy at all) and the two
`accept_confirm` blocks in `test/system/modal_json_flow_test.rb`, which now accept whatever the row
sends because the copy's content is a request-test concern.

### Former quirk #47: the Event edit selector offered the event itself as a temporal reference (fixed)

**Then:** `EventsController#index` put every universe event in `@events_for_select`, and the modal's
three temporal selects rendered that whole list. One modal form serves every row of the Events list,
so a single server render cannot know which row is about to be edited — but the browser still offered
the row being edited inside all three of **Happens before / Happens after / Same time as**. Picking it
was accepted by the browser and refused by `Event#cannot_reference_self`, and by the
`events_*_event_not_self` check constraints behind it.

**Fix:** the option list is now the browser's half of the same rule the model already enforces.

- A select opts in on the control itself with `data-modal-form-exclude-self`, and the row's identity
  travels on its trigger as `data-modal-form-record-id`, which `shared/_row_actions` now emits. This is
  the same shape `taxonomy_tree_controller.js` already uses to keep a node out of its own `parent_id`
  select, and it is client-side for the same reason: the tree builds one modal per node, and the flat
  list builds one modal for the whole page.
- `modal_form_controller.js#excludeEditedRecord` detaches exactly the one option that belongs to the
  row being opened and `restoreExcludedOptions` re-inserts it, in the place the server rendered it,
  before the next row opens. The create trigger carries no id, so a create offers every event.
- `EventsController` is unchanged: it still sends every universe event, which is the only correct thing
  for a form shared by every row.
- **The option list is never rebuilt from a cached copy**, and that is a finding rather than a style
  choice. The first implementation rebuilt each select with `replaceChildren` from a cached array, and
  the existing `a record-level 422 keeps the modal open` browser case immediately failed with a stale
  element reference. The cause was not Capybara: `replaceChildren` on a `<select>` loses which option
  the control holds, so the *create* form came up with `before_event_id` set to a real event, which
  satisfied `must_be_identifiable`, saved, and replaced the page under the test. Detaching one option
  cannot disturb the others' selection.
- The model validation, the three database constraints, and the `422` path are untouched, so a request
  built by hand — a stale page, a crafted POST — is still refused.

Coverage: five cases in `test/javascript/modal_form_controller_test.js` (the edited row's own option is
dropped, an undeclared select is untouched, the next row gets it back, a create offers everything, and a
create after an edit restores the option), one request test in `events_controller_test.rb` for the
declared contract on the rendered page, and one request test there for the hand-built self reference
still being a `422` keyed on `before_event`. Two browser cases in `test/system/modal_json_flow_test.rb`
replace the one that used to drive the browser into the self-reference: they assert that the editor for
an event does not offer that event, that a create still offers both, and that a create's select is
empty. **A coverage change worth stating plainly:** the removed browser case was the only end-to-end
proof that an association-keyed error (`before_event`) lands on the foreign-key control
(`before_event_id`). That mapping is now unreachable through the Events modal — which is the point of
the fix — and it keeps its unit case in `modal_form_controller_test.js`
(`resolves an association error to its foreign-key field`), while the real-browser proof that a `422`
renders in the summary, on the offending control, and takes focus is `scene_elements_test.rb`'s
"a dialogue with no speaker is refused in the modal, which stays open".

### Former quirk #48: delegated admins could demote or remove themselves into a blank 403 (fixed)

**Then:** the Members workspace rendered the access-level select and the Remove button on every
membership row, including the caller's own, and `MembershipsController#update` and `#destroy` had no
self-membership check. A delegated admin could therefore set their own level down to `write` or `read`,
or soft-delete their own row. The mutation redirected to `universe_memberships_path`, which is
admin-only (`universe_access_for_request` answers `:admin` for every `memberships` action), so the
redirect immediately failed the very authorization the author had just given up: `rescue_from
CanCan::AccessDenied` answers the documented bare `403`, and the browser landed on a bodyless page
with no explanation and no link forward. The owner was never exposed, because the owner is not a
membership at all and its row is hardcoded.

**Fix:** a self-mutation is refused before it is applied. `MembershipsController#own_membership?`
compares the target membership's user with `Current.user`, and both actions redirect to the landing
page with an alert (`memberships.flash.own_change_refused`, `memberships.flash.own_removal_refused`)
instead of redirecting to a page the author can no longer open. The view stops offering the controls
in the first place: the caller's own row keeps its access badge and shows a "You" label where the
change form and the Remove button would be, and another member's row is unaffected. A self-demotion
is now a stated refusal rather than a successful mutation with an unexplained dead end.

The bare `403` is deliberately unchanged for the case it was written for: a signed-in member who is
not an administrator asking for an admin-only page still gets the documented status code. The fix is
that the application no longer *produces* that state through its own UI.

Four request tests in `test/controllers/memberships_controller_test.rb` cover the refused
self-demotion (level unchanged, alert, redirect to the landing page), the refused self-removal (the
row is still there), the absence of change and Remove controls on the caller's own row, and the
presence of both controls on another member's row. No browser test was added: the change is
server-rendered ERB with no client-side path, and the request suite asserts the same markup the
browser would render.

### Former quirk #30: JSON/field contracts had several silent omissions (fixed)

**Then:** three drifts on the contract between a record and the editor that writes it, none of which
was an authorization failure and all of which were invisible to a reader.

- **`Relation` and `Ownership` could not be given a name.** Both models carry an optional `name` that
  `display_string` and the composite slug both *prefer* when it is set, so a named record is labelled
  by its name everywhere — but neither `relation_params` nor `ownership_params` permitted it, neither
  modal had a Name field, and neither `*_fields_json` serialized it. A name could arrive from
  `db/data` or a console and then be impossible to change, rename, or clear through the interface.
- **Stored seconds were discarded on the way to the editor.** `event_fields_json`,
  `relation_fields_json`, and `ownership_fields_json` formatted with `%Y-%m-%dT%H:%M`, and
  `scene_datetime_field_value` did the same, so opening an editor on a record whose stored time had a
  non-zero second and saving it again rewrote that column to zero seconds. `scenes_helper` repeated
  the same truncation in its own helper, so fixing only `modal_fields.rb` would have left Scene as the
  odd one out.
- **The HTML flow answered `302` where the matrix documents a 303.** `RelationsController` and
  `OwnershipsController` redirected on PATCH and DELETE with Rails' default, against the documented
  `status: :see_other` for non-GET verbs. Every other controller in the HTML flow — universes, stories,
  scenes, memberships — already sent it.

**Fix, in three parts:**

- **The name is now part of the contract.** `:name` is permitted by both controllers, both modals
  carry an optional Name field with a hint saying it is optional, and both serializers emit `name`, so
  the row's editor is prefilled with the stored value and a rejected entry keeps what was typed. The
  field is deliberately *not* `required`: the endpoints remain the reliable label, and
  `display_string` falls back to them.
- **A stored second survives an edit.** `ApplicationHelper::DATETIME_LOCAL_FORMAT`
  (`%Y-%m-%dT%H:%M:%S`) is now the one format every in-world editor value is built from, in
  `modal_fields.rb` and in `scenes_helper.rb` alike. It is deliberately a *different* constant from
  `DATE_FORMAT`, which is what a reader is shown; that one stays minute-precision. Every
  `datetime-local` control for those values now carries `step: 1`, because a control whose step is a
  whole minute cannot hold a second even when the value it is handed has one — the serializer and the
  control have to agree, or the browser drops the value the server serialized. Display formatting
  (`in_world_range`, the timeline, `scene_in_world_time`) is unchanged.
- **PATCH and DELETE answer `see_other`.** `create` is a POST, so its 302 is correct and stays.

**A defect the first fix exposed, fixed with it.** Making `name` writable revealed what happens when
it is *un*writable-to: `HasSlug#set_slug` regenerates the slug on every name change, and resolves a
blank or unslugifiable name to a random hex. So clearing a Relation's name replaced its address with
`"4a45ea13"` and discarded the composite slug its demo-data references and class-level lookup depend
on. The new `OptionalName` concern (`app/models/concerns/optional_name.rb`) gives both models one home
for the rule, because they are the only two with an optional name: a blank name is stored as NULL
rather than `""`, and a name that has no slug of its own does not re-address the record. Renaming to a
name that *does* slugify still renames; `Relation` and `Ownership` had no test for clearing or
unslugifiable names before, and now have four cases each.

Coverage: `test/helpers/modal_fields_helper_test.rb` is new and pins the serialized hand-off itself —
the three serializers keep a stored second, `relation`/`ownership` carry `name`, an unset value
serializes as `nil`, and the two datetime formats are distinct. The request tests own what a page
ships: `relations_controller_test.rb`, `ownerships_controller_test.rb`, and `events_controller_test.rb`
each assert `step='1'` on the datetime controls and that the row's trigger carries the stored seconds;
the relations and ownerships files also cover the name being created, prefilled, renamed, cleared, and
`see_other` on PATCH/DELETE. `scenes_controller_test.rb` gained a real open-and-save round trip for a
stored second, `scenes_helper_test.rb` covers the same at the helper, and
`universe_bible_locale_test.rb` asserts the Spanish Name label and that neither field is marked
required.

### Former quirk #61: a dismiss control clicked while the modal was still fading in was silently dropped (fixed)

**Then:** every modal editor offers three ways out — the `btn-close` button, the footer's **Cancel**,
and Escape or a backdrop click — and all of them resolve to the one Bootstrap instance the controller
owns. Bootstrap's `Modal#hide()` returns immediately while that instance is transitioning in, which is
the whole window the opening transition occupies, so a dismiss landing there was dropped without a
word: the modal stayed open, the control looked dead, and only a second attempt closed it. Measured
on 2026-09-30 with Bootstrap 5.3.8 — immediately after `show()` the instance reports
`{isShown: true, isTransitioning: true}`, a **Cancel** click leaves the modal open, and the same click
a second later closes it. The window is wider than the dialog's own 150ms fade: the backdrop fades in
first, and only then does Bootstrap mark the dialog shown and fire `shown.bs.modal`, so the state that
is dropped spans both transitions.

It was invisible to a pointer user, who waits a fraction of a second, and it took the first Escape a
keyboard reader pressed the moment the dialog appeared. It reached every modal workspace, and it was
also why no browser case could open a second editor on the same page: Capybara clicks as soon as the
element exists, so the click landed inside the transition and the first editor kept covering the list.

**Fix:** both editors wrap the instance's own `hide()` instead of intercepting four triggers. While
the dialog is opening, an intent is remembered and re-issued on `shown.bs.modal`, before any focus is
claimed — the same care the focus race on a rejected save already gets.

`modal_form_controller.js` opens that window only when `show()` will really show the dialog. Bootstrap's
`show()` returns without doing anything while the dialog is already open, and no `shown.bs.modal` would
follow to close a window opened anyway, which would have replaced a dismiss that arrives one attempt
late with a dialog that cannot be dismissed at all. So "already open" is read from the dialog's own
events, not guessed: `hidden.bs.modal` clears it. The first version of this fix inferred it from the
previous open alone, and the browser case that dismisses one row's editor and opens the next row's
caught the difference — the second editor no longer deferred, because nothing had marked the first one
closed.

The taxonomy tree editor builds its own `.modal fade` with the same `btn-close`, **Cancel**, Escape,
and backdrop, and had the identical race on its own instance. The recorded finding named only the
shared editor; the owner chose to fix both in the same change, and the two fixes are the same shape.

Coverage: six cases in `test/javascript/modal_form_controller_test.js` — a dismiss during the opening
is honoured once it has opened, one after it has opened is not deferred, the open that replaces the row
supersedes a dismiss it never delivered, an open that does not re-show the dialog still leaves it
dismissable, a dismissal lets the next open defer its own dismiss again, and a deferred dismiss claims
no focus for the dialog that is closing — and four in `test/javascript/taxonomy_tree_controller_test.js`,
which add that a repeated dismiss is honoured once and that a deferred dismiss beats the focus a
rejected save would have claimed. Four of the six and three of the four fail without the fix.

In the browser, `test/system/modal_json_flow_test.rb` and `test/system/taxonomy_tree_test.rb` deliver the
dismiss in the same task as the open through `execute_script`, because Capybara cannot: a case that waits
for the control to be actionable clicks in a later task, which is past the window. The flat-list file
also covers Escape, the dismiss a keyboard reader reaches for, and the row-to-row case the quirk itself
blocked. Each of the same-task cases waits for `shown.bs.modal` and then `hidden.bs.modal` to be
recorded on the body, so "the editor is not on the page" cannot be satisfied by the fraction of a second
before it has finished opening — which is how the first version of these cases passed against the
unfixed code.

**Resolved client-side verification and CSRF findings (2026-09-27)**

### Former quirk #33: client-side code had no tests, no linter, and an unverified CSRF path (fixed)

**Then:** the security-sensitive half of every mutation lived in Stimulus controllers with nothing
checking it. `package.json` had only the CSS build and watch scripts, there were no JavaScript
spec files, and no JavaScript linter, so a controller regression surfaced as a browser test that
already looked green or as a production report. The test environment also disabled
`allow_forgery_protection`, so nothing proved that a `fetch` from those editors carried a token at
all, and Brakeman does not read client-side code.

**Fix:** [ADR 0012](adr/0012-client-side-verification-and-csrf.md) records the decision.

- `bun run test:js` runs Bun's built-in test runner over `test/javascript/`, one file per
  controller, in a happy-dom DOM. `test/javascript/setup.js` provides that DOM and replaces
  `@hotwired/stimulus` and `bootstrap` with minimal stubs, because the application serves both from
  the import map rather than `node_modules`; `bunfig.toml` preloads it. The 62 cases cover the
  request the editors build (token, verb, payload, cleared multi-select), the `422` rendering
  contract, the page-level status region, the drawn Timeline geometry, and the taxonomy row builders
  with a hostile name.
- `bun run lint:js` runs Biome's recommended rules over `app/javascript` and `test/javascript` in
  the new `js-check` CI job. Linting is not formatting: the controllers keep their hand-written
  style.
- `test/javascript/no_html_sink_test.js` fails when a new `innerHTML`/`outerHTML`/
  `insertAdjacentHTML`/`document.write` sink appears in `app/javascript` without a reviewed
  exception, which keeps the DOM-API-only rule from former quirk #8 enforceable.
- `test/controllers/csrf_mutation_test.rb` and `test/system/csrf_token_test.rb` wrap their own
  window in `with_forgery_protection` (`test/test_helpers/forgery_protection_test_helper.rb`).
  Between them they prove that the page's `csrf-token` meta tag is sent by both `fetch`
  implementations, that the server accepts it, and that a missing or forged token is refused with
  `403` and writes nothing — the browser cases do it by removing the meta tag, the request cases by
  replaying the token a real page published.
- A JSON mutation whose token is refused now answers `403` instead of the generic `422` page
  (`ApplicationController`), so the shared editor reports a refusal and keeps the author's input
  rather than claiming the server explained nothing. HTML requests keep Rails' own handling.

The new unit tests also found three defects in the code they were written for, all fixed here:
cancelling an inline taxonomy rename restored the author's unsaved text instead of the name the
server had rendered, a `belongs_to` error keyed on `:parent` was labelled `parent` instead of the
editor's own **Parent tag** label, and a `422` body whose `errors` was not an object was read as an
error on an attribute literally called `errors`. The taxonomy editor's `fetch` also always sent an
`X-CSRF-Token` header, so a page without the meta tag would have sent the literal string
`undefined`; it now omits the header, as the flat-list modal already did. The linter's first run
reported the two self-assigning reload fallbacks and ten `forEach` callbacks that returned a value,
all replaced with `window.location.reload()` and braced bodies.

The deliberately unchanged part: `allow_forgery_protection` is still off for the fast request suite,
so a new mutation path has to be added to one of the two CSRF files on purpose. The browser suite
also remains an initial smoke suite, not exhaustive UI coverage.

**Verification history**

The dated runs below recorded what was checked after each resolved entry. They are kept as evidence
that a fix was verified, not as a description of today's capabilities; the current commands are in
[`development.md`](development.md).

**Follow-up verification (2026-09-27, client-side verification and CSRF — quirk 33)**

- `bun run lint:js` (Biome 2.5.14, recommended rules) — clean over 13 files. Its first run reported
  12 real findings, all fixed in this change.
- `bun run test:js` — 62 tests, 170 assertions, 0 failures, across 4 files.
- `bin/rails test` — 526 tests, 3,185 assertions, 0 failures, 0 errors, 0 skips.
- `bin/rails test:system` — 54 tests, 636 assertions, 0 failures, 0 errors, 0 skips
  (`SE_CHROME_NO_SANDBOX=1`, which this machine needs).
- `bin/rubocop` — 215 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `bin/bundler-audit`, `bin/importmap audit`, `bun audit` — no known vulnerabilities; `bun audit`
  now covers 116 packages including the two new dev dependencies.
- `bun install --frozen-lockfile` — clean against the updated `bun.lock`, which is what CI uses.

Not run: `UNIVERSE=dark|lotr bin/rails db:demo:check` (no `db/data` manifest, schema, or seed file
changed), a destructive `db:demo:reset`/`db:load`, Docker/Kamal build or deployment, production SMTP
delivery, a clean migration-from-zero job, and a browser pass against loaded development data. The
`js-check` CI job itself was not executed here: the same two commands were run locally with the
pinned Bun 1.4.2 that the job installs.

**Follow-up verification (2026-09-25)**

The explicit development-data loader follow-up was verified after ADR 0008:

- `bin/rails test` — 280 tests, 1,701 assertions, 0 failures/errors/skips.
- `bin/rubocop` — 166 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `bin/bundler-audit` — no known vulnerabilities.
- `bin/importmap audit` — no reported vulnerabilities; at this checkpoint vendored Tom Select
  remained ignored (fixed in the follow-up below).
- `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` passed in
  development and test environments.
- `RAILS_ENV=test bin/rails db:seed` passed without loading development data.

Destructive `db:demo:reset`, `db:restart`, Docker/Kamal deployment, production SMTP delivery, a clean
migration-from-zero job, and a live hostile-browser exploit were not run. The loader's transactional
load and rollback paths were covered in the test environment instead.

**Follow-up verification (2026-09-25, Tom Select audit metadata)**

The local Tom Select pin was annotated with its locked version and the importmap regression test
was added:

- `bin/importmap packages` reports `tom-select 2.6.2`.
- `bin/importmap audit` reports no vulnerable packages and no longer prints an
  `Ignoring tom-select` notice.
- `bin/rails test test/importmap_audit_test.rb` — 1 test, 4 assertions, 0 failures/errors/skips.
- `bin/rails test` — 281 tests, 1,707 assertions, 0 failures/errors/skips.
- `bin/rubocop` — 167 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `bin/bundler-audit` — no known vulnerabilities.
- `git diff --check` — clean.

The broader Bun/npm graph audit, vendored-file provenance verification, and Dependabot coverage
remain open under the "Complete dependency, JavaScript, and container supply-chain checks" item in
[`backlog.md`](backlog.md). No destructive database, container, deployment, or browser
operations were run for this tooling-only fix.

**Follow-up verification (2026-09-25, ordering/security/taxonomy hardening)**

- `bin/rails test` — 300 tests, 1,781 assertions, 0 failures/errors/skips.
- `bin/rails test:system` — 10 tests, 107 assertions, 0 failures/errors/skips, including the new
  taxonomy hostile-name, stale-state, boundary insertion, keyboard, and narrow/touch coverage.
- `bin/rubocop` — 173 files, no offenses.
- `node --check app/javascript/controllers/taxonomy_tree_controller.js` — passed.
- A production-configuration smoke boot with dummy non-secret settings confirmed HTTPS mailer URL
  options, `force_ssl`, `assume_ssl`, SMTP address, and the production host allowlist. Missing
  `APP_HOST` fails with only the variable name in the error.
- Password-reset path filtering, multipart mail rendering, cookie flags, ordering service, and
  loader tests passed. No destructive database task, Docker/Kamal deployment, real SMTP delivery,
  credential rotation, Git-history rewrite, or proxy/log-retention verification was performed.

**Follow-up verification (2026-09-25, Scene core)**

- `bin/rails test` — 341 tests, 2,034 assertions, 0 failures/errors/skips.
- `bin/rails test:system` — 12 tests, 151 assertions, 0 failures/errors/skips, including the new
  Scene narrative-order and read-only browser coverage.
- `bin/rubocop` — 179 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` passed in the
  test environment with the new `scenes.yml` manifests.
- `bin/rails db:migrate` applied the schema-only `CreateScenes` migration and regenerated
  `db/schema.rb`; no data operations were added to the migration.

Not run: `bin/bundler-audit`, `bin/importmap audit`, `bun audit` (no dependency or JavaScript pin
changed in this delivery), `db:demo:reset`/`db:demo:load` (destructive, needs approval), a browser
manual pass against loaded development data, Docker/Kamal deployment, and any production SMTP or
proxy verification.

**Follow-up verification (2026-09-25, Scene references and grouping)**

- `bin/rails test` — 405 tests, 2,344 assertions, 1 failure. The single failure is pre-existing and
  unrelated: `UniverseDataLoaderTest#test_loads_the_Dark_universe_and_normalizes_sibling_positions`
  still expects the story name `netflix dark` after commit `0a236a9` renamed it to `Netflix Dark`
  in `db/data/dark/stories.yml`. It was already failing on a clean tree before this work.
- `bin/rails test:system` — 16 tests, 202 assertions, 0 failures/errors/skips, including the new
  Scene Section-grouping, in-world-time, narrow-viewport with a long title/description,
  keyboard-only, and read-only coverage.
- `bin/rubocop` — 187 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `node --check app/javascript/controllers/taxonomy_tree_controller.js` — passed.
- `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` passed in
  development with the new `scenes.yml` references.
- `CONFIRM_DB_RESET=1 UNIVERSE=dark bin/rails db:demo:reset` and `UNIVERSE=lotr bin/rails
  db:demo:load` rebuilt the local development database from the amended/added migrations, and the
  loaded Dark and LOTR universes were queried to confirm the section paths, event links, and
  independent in-world times. `bin/rails db:migrate:status` shows both Scene migrations applied.

Not run: `bin/bundler-audit`, `bin/importmap audit`, `bun audit` (no dependency or importmap pin
changed in these slices), Docker/Kamal deployment, production SMTP delivery, proxy/log-retention
verification, and a browser manual pass against the reloaded development data. No destructive task
was run beyond the standing `db:demo:reset` approval.

**Follow-up verification (2026-09-25, Scene Tag)**

- `bin/rails test` — 440 tests, 2,544 assertions, 1 failure. The remaining failure is the
  pre-existing Dark story-name expectation documented above; the new Scene Tag model, request,
  assignment, loader, authorization, routing, and helper coverage passed.
- `bin/rails test:system` — 18 tests, 225 assertions, 0 failures/errors/skips on the final
  run with a temporary 10-second Capybara wait; the default two-second wait intermittently timed
  out under local browser load. The focused Scene Tag browser file passed with the default wait.
  Coverage includes the Scene Tag taxonomy create/assign journey and read-only path.
- `bin/rubocop` — 196 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings; `bin/bundler-audit`, `bin/importmap audit`, and
  `bun audit` reported no vulnerabilities.
- `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` passed. The
  local development database was rebuilt with the approved Dark reset and LOTR create-only load;
  queries confirmed 8 Dark/5 LOTR Scenes, 4 Scene Tags per Story, nested tags, and tagged/untagged
  Scene assignments. `bin/rails db:migrate:status` shows `CreateSceneTags` applied.
- `git diff --check` — clean.

Not run: Docker/Kamal deployment or boot, production SMTP delivery, proxy/log-retention
verification, and a separate manual browser pass outside the automated system suite. The only
known full-suite failure is the pre-existing `UniverseDataLoaderTest` Dark story-name expectation
recorded in the Scene references and grouping verification section.

**Follow-up verification (2026-09-25, Dark story-name test fix)**

- `bin/rails test` — 440 tests, 2,552 assertions, 0 failures, 0 errors, 0 skips. This clears the
  standing failure recorded in the Scene references/grouping and Scene Tag verification sections
  above. The assertion
  count rose by 8 because the previously failing test aborted at its first bad expectation and
  never ran its remaining assertions.
- Root cause: commit `0a236a9` renamed the `dark` universe's development story to `Netflix Dark`
  in `db/data/dark/stories.yml` but wrote the loader test expectation as the lowercase
  `netflix dark`. The manifest value was always correct, so only the assertion was changed. No
  application code, schema, or demo data was touched.
- `UNIVERSE=dark bin/rails db:demo:check` passed; no YAML manifest changed, so the local
  development database did not need a rebuild.

Not run: `bin/rails test:system` (no behavior, view, or JavaScript change), `bin/rubocop`,
`bin/brakeman`, the dependency audits, `db:demo:reset`/`db:demo:load` (destructive, needs
approval), and Docker/Kamal deployment. `db:demo:check` was re-run for the test-only change
because the assertion reads the checked-in Dark manifest.

**Follow-up verification (2026-09-25, cssbundling rake constant warnings)**

- `bin/rails test` — 440 tests, 2,552 assertions, 0 failures, 0 errors, 0 skips, run three
  consecutive times with no `already initialized constant` output. The count is unchanged from the
  Dark story-name fix above; this change only removes the noise.
- `bin/rubocop` — 196 files, no offenses.
- Root cause was in the test suite, not the gem. `DevelopmentDataTasksTest`'s `setup` block called
  `Rails.application.load_tasks` before each of its three tests. That re-runs the Rakefile and
  re-loads every bundled gem's rake file, and `cssbundling-rails` 1.4.3's
  `lib/tasks/cssbundling/build.rake` assigns `Cssbundling::Tasks::LOCK_FILES` without an
  idempotency guard, so every re-load re-defined the constant and warned. Because the parallel
  test workers are separate processes that start with an empty Rake registry, the
  `unless Rake::Task.task_defined?("db:demo:check")` guard never short-circuited and the number of
  warnings varied run to run.
- Fix: the test now loads only this application's own `lib/tasks/**/*.rake`, memoized once per
  process, which is the only thing it asserts about. Gem rake files are never loaded, so no gem
  constant is redefined. `db:demo:check`, `db:demo:load`, and `db:demo:reset` are still registered
  and asserted exactly as before.
- Not a gem upgrade: `cssbundling-rails` stays pinned at 1.4.3, because the application never
  double-loads rake tasks in normal operation. Fixing the constant redefinition inside the gem was
  judged out of scope.

Not run: `bin/rails test:system`, `bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit`,
`bun audit` (no behavior, view, JavaScript, dependency, or schema change), and Docker/Kamal
deployment.

**Follow-up verification (2026-09-26, shared modal JSON reliability)**

- `bin/rails test` — 516 tests, 3,110 assertions, 0 failures, 0 errors, 0 skips.
- `bin/rails test:system` — 39 tests, 492 assertions, 0 failures, 0 errors, 0 skips on three
  consecutive full runs, including the new Character/Item/Event modal regressions.
  `SE_CHROME_NO_SANDBOX=1` was used because this machine blocks Chrome's user namespace. During
  development one run behaved as if no real mouse input reached the page (dropdown and button clicks
  were ignored) and was not reproducible afterwards; the same symptom appeared in the untouched
  taxonomy suite, so it was an environment problem, not an application one. That work uncovered two
  real races in the new error path, both fixed and both covered: the browser moves focus off a
  submit button that has just been disabled, and Bootstrap's own focus trap focuses the dialog when
  a modal finishes opening, so a save rejected during the opening transition lost the error
  summary's focus to it.
- `bin/rubocop` — 209 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `node --check app/javascript/controllers/modal_form_controller.js` — passed.
- `git diff --check` — clean.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin,
or vendored asset changed in this delivery), `db:demo:reset`/`db:demo:load` (destructive, needs
approval; no `db/data` manifest changed either), Docker/Kamal deployment, and a manual browser pass
outside the automated system suite.

**Follow-up verification (2026-09-26, error UI in every editor, quirks 18 and 32)**

- `bin/rails test` — 521 tests, 3,149 assertions, 0 failures, 0 errors, 0 skips.
- `bin/rails test:system` — 50 tests, 596 assertions, 0 failures, 0 errors, 0 skips, on four
  separate full runs of the final code (with `SE_CHROME_NO_SANDBOX=1`, which this machine needs).
  The suite grew by 11 browser tests.
- `bin/rubocop` — 212 files, no offenses.
- `bin/brakeman --no-pager` — 0 security warnings.
- `node --check` for `modal_form_controller.js` and `taxonomy_tree_controller.js` — passed.
- `git diff --check` — clean.

Two notes for whoever reads the failure history of this file, because both were real and only one
of them was the application's fault. First, a long stretch of intermittent browser failures in this
session was diagnosed as dropped input and turned out to be a method-name collision in the new
taxonomy code: the three tests that click **Edit** in a row menu failed every time, which looks like
an input problem and was not. Second, a genuinely intermittent input problem also exists here: in
some full runs Chrome delivers no `mousedown`/`click` to the page at all, and the affected failures
land in pre-existing tests (`SceneTagsTest`, `WorkspaceNavigationTest`) with "the row/modal never
appeared" symptoms. A recurrence of that shape should be re-run once before it is believed.

The browser suite can also only assert what a browser can see: `page.status_code` exists only on
Capybara's rack-test driver, so the membership browser test asserts the visible refusal and the
request test owns the exact `403`.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin,
or vendored asset changed), `bun run build:css` (no SCSS change), `db:demo:reset`/`db:demo:load`
(destructive, needs approval; no `db/data` manifest changed), Docker/Kamal deployment, and a manual
browser pass outside the automated suite.

**Follow-up verification (2026-09-29, stale browser assertions — quirk 60)**

- `PARALLEL_WORKERS=1 bin/rails test test/system/tag_improvements_test.rb
  test/system/taxonomy_tree_test.rb` — before: 17 runs, 185 assertions, 2 failures, 2 errors. After:
  17 runs, 208 assertions, 0 failures, 0 errors, 0 skips. The extra assertions are the
  `from=workspace` href, the canonical Details-link path, and the badge `aria-label`.
- `PARALLEL_WORKERS=2 bin/rails test:system` — 117 tests, 1,524 assertions, 0 failures, 0 errors,
  0 skips. The full browser suite is green, which is the point of the entry: a regression in a later
  change is now distinguishable from one of these four.
- `bin/rubocop test/system/tag_improvements_test.rb test/system/taxonomy_tree_test.rb` — 2 files,
  no offenses.

Not run: `bin/rails test` and `bin/rails test:system`'s non-browser companions were not extended
because no application, model, or view code changed — the four edits are test expectations and
selectors, and the full browser suite is the suite that covers them. Also not run:
`bin/brakeman --no-pager`, `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no
authorization rule, route, dependency, importmap pin, or schema changed), `bun run check:js` (no
client-side code changed), `UNIVERSE=dark|lotr bin/rails db:demo:check` (no `db/data` manifest
changed), and `db:demo:reset`/`db:restart`/Docker/Kamal deployment (destructive, needs approval).

**Follow-up verification (2026-09-29, membership self-mutation — quirk 48)**

- `bin/rails test` — 1,060 tests, 6,338 assertions, 0 failures, 0 errors, 7 skips.
- `bin/rails test test/controllers/memberships_controller_test.rb` — 14 tests, 60 assertions,
  0 failures, 0 errors, 0 skips.
- `bin/rubocop` — 324 files, no offenses.
- `git diff --check` — clean.

Not run: `bin/rails test:system` (the fix is server-rendered ERB with no client-side path, and the
request suite asserts the markup the browser would render), `bin/brakeman`, `bin/bundler-audit`,
`bin/importmap audit`, and `bun audit` (no authorization rule, route, dependency, importmap pin, or
schema changed in this delivery), `UNIVERSE=dark|lotr bin/rails db:demo:check` (no `db/data`
manifest changed), and `db:demo:reset`/`db:restart`/Docker/Kamal deployment (destructive, needs
approval).

**Follow-up verification (2026-09-29, universe address uniqueness — quirk 26)**

- `bin/rails test` — 1,074 tests, 6,395 assertions, 0 failures, 0 errors, 7 skips.
- `bin/rails test test/models/universe_test.rb test/models/translations_test.rb` — 24 tests,
  195 assertions, 0 failures, 0 errors, 0 skips.
- `bin/rails test test/controllers/universes_controller_test.rb` — 28 tests, 101 assertions,
  0 failures, 0 errors, 0 skips.
- `bin/rails test test/controllers/workspace_locale_test.rb` — 26 tests, 310 assertions,
  0 failures, 0 errors, 0 skips.
- `PARALLEL_WORKERS=2 bin/rails test:system` — 117 tests, 1,501 assertions, **2 failures, 2 errors**,
  0 skips. All four are pre-existing and in a surface this change does not touch, and they were
  recorded as the stale browser assertions finding in [`known_quirks.md`](known_quirks.md) and
  fixed the same day; see [Former quirk #60](#former-quirk-60-four-browser-assertions-in-the-tag-and-taxonomy-suites-were-stale-fixed)
  and its verification section below.
  (`test/system/tag_improvements_test.rb:16,60` and `test/system/taxonomy_tree_test.rb:22,302`:
  a workspace tab link that deliberately carries `from=workspace`, a taxonomy row that now holds two
  collapsed toggles, and a page-header badge that counts the tag the test itself creates). Both
  files reproduce all four on their own
  (`PARALLEL_WORKERS=2 bin/rails test test/system/tag_improvements_test.rb test/system/taxonomy_tree_test.rb`
  — 17 tests, 185 assertions, 2 failures, 2 errors), and none of them creates, renames, or updates a
  universe. An earlier full run on the same day also reported three further errors that did not
  reappear, which is the load sensitivity known quirk 58 describes.
- `PARALLEL_WORKERS=1 bin/rails test test/system/universe_story_test.rb` — 2 tests, 27 assertions,
  0 failures, 0 errors, 0 skips. The first run failed the pre-existing creation journey on an
  "All stories" navigation that never arrived; the identical run passed on re-run with no change,
  which is the flake recorded as known quirk 58 and the reason a single browser run is not read as
  a verdict.
- `bin/brakeman --no-pager` — 1 weak-confidence SQL-injection warning in
  `app/models/concerns/has_many_tags.rb:109`, a string-interpolated `joins` of table and column
  names taken from the model's own reflections. Pre-existing, and unrelated to this change.
- `bin/rubocop` — 324 files, no offenses.
- `git diff --check` — clean.

Not run: a manual browser pass outside the automated suite (no browser was attached to the
session that made this change), `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no
dependency, importmap pin, or vendored asset changed), `bun run check:js` (no client-side code
changed), `UNIVERSE=dark|lotr bin/rails db:demo:check` (no `db/data` manifest changed; the two
registered universes keep distinct addresses), and `db:demo:reset`/`db:restart`/Docker/Kamal
deployment (destructive, needs approval).

**Follow-up verification (2026-09-29, Timeline layering and node accessibility — quirks 24 and 46)**

- `bin/rails test` — 1,084 tests, 6,428 assertions, 0 failures, 0 errors, 7 skips.
- `bin/rails test test/models/timeline_layout_test.rb` — 11 tests, 23 assertions, 0 failures,
  0 errors, 0 skips (4 tests before this change).
- `bin/rails test test/controllers/timeline_controller_test.rb` — 4 tests, 14 assertions, 0 failures,
  0 errors, 0 skips.
- `bin/rails test test/controllers/workspace_locale_test.rb` — includes the new Spanish
  `aria-label` assertion; green.
- `bun run check:js` — 137 tests across 8 files, 0 fail, 361 assertions.
  `timeline_controller.js` is unchanged, so its drawn-geometry cases are the same six as before.
- `bun run build:css` — Sass + PostCSS/autoprefixer clean; the built `.timeline-node` rule carries
  the `padding: 0` reset. `app/assets/builds/` is gitignored and was not edited by hand.
- `bin/rubocop` — 325 files, no offenses.
- `bin/brakeman --no-pager` — the one pre-existing weak-confidence SQL-injection warning in
  `app/models/concerns/has_many_tags.rb:109`, a string-interpolated `joins` of the model's own
  reflected table and column names. Unrelated to this change and already recorded above.
- `PARALLEL_WORKERS=1 bin/rails test test/system/timeline_test.rb` — 4 tests, 39 assertions,
  0 failures, 0 errors, 0 skips. Covers keyboard focus landing on the node, the popover opening on
  focus and on click, the node's computed geometry, and the empty timeline.
- `PARALLEL_WORKERS=1 bin/rails test test/system/timeline_test.rb test/system/workspace_navigation_test.rb`
  — 6 tests, 80 assertions, 0 failures, 0 errors, 0 skips.
- `PARALLEL_WORKERS=2 bin/rails test:system` — 120 tests, ~1,550 assertions, 1 failure and 1 error
  across the two runs, and **not the same two each time**: the first run failed
  `scene_locations_test.rb` (a Role field that appended to its existing value instead of replacing
  it), the second failed `scene_elements_test.rb` (a truncated Content field and a missing
  `.entity-row`). Both files are unmodified by this change and neither touches the Timeline; each
  reproduces green in isolation
  (`PARALLEL_WORKERS=1 bin/rails test test/system/scene_elements_test.rb test/system/scene_locations_test.rb`
  — 11 tests, 149 assertions, 0 failures, 0 errors, 0 skips). This is the load sensitivity recorded as
  known quirk 58: the shape is a partially-typed field and a row that never appeared, and the
  affected files move between runs, which is what distinguishes it from a real regression. Do not
  "fix" a test that failed this way — re-run it with fewer workers first.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin,
or vendored asset changed), `UNIVERSE=dark|lotr bin/rails db:demo:check` and
`db:demo:reset`/`db:restart` (no `db/data` manifest changed; the reset tasks are destructive and
need approval), Docker/Kamal deployment, and a manual browser pass outside the automated suite. The
pan/zoom interaction was not built, so there was no client-side interaction to verify beyond the
node's own focus/click/geometry coverage.

**Follow-up verification (2026-09-30, Event temporal self-reference — quirk 47)**

- `bin/rails test test/controllers/events_controller_test.rb test/controllers/modal_json_contract_test.rb`
  — 26 tests, 183 assertions, 0 failures, 0 errors, 0 skips (4 new cases: the declared contract on the
  rendered page, and the hand-built self reference).
- `bun test test/javascript/modal_form_controller_test.js` — 40 tests, 99 assertions, 0 failures
  (35 before this change; five new cases and one new assertion).
- `bun run check:js` — 142 tests across 8 files, 0 fail, 367 assertions. Biome rejected the first
  version of `restoreExcludedOptions` for a `forEach` callback that returned `insertBefore`'s value;
  the callback now has a block body.
- `bin/rails test` — 1,130 tests, 6,887 assertions, 0 failures, 0 errors, 7 skips.
- `bin/rubocop` — 327 files, no offenses.
- `bin/brakeman --no-pager` — 0 errors, plus the one pre-existing weak-confidence SQL-injection warning
  in `app/models/concerns/has_many_tags.rb:109` recorded above.
- `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=1 bin/rails test test/system/modal_json_flow_test.rb` — 9
  tests, 116 assertions, 0 failures, 0 errors, 0 skips. `SE_CHROME_NO_SANDBOX=1` is required on this
  machine because the AppArmor user-namespace policy blocks Chrome's sandbox;
  `test/application_system_test_case.rb` documents that.
- `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=2 bin/rails test:system` — 122 tests, 1,572 assertions,
  **0 failures, 0 errors**, 0 skips. A first run of the same command reported 14 failures and 8 errors,
  and they were not the same set on a second pass: a sign-in path that landed on `/` instead of
  `/session/new`, a `.modal.show` that never opened, a half-typed Scene Element field. That is the load
  sensitivity known quirk 58 describes, on a surface this change does not touch. Do not "fix" a test
  that failed this way — re-run it with fewer workers first.

Two things found while doing this, neither fixed here and neither part of the finding:

- **A dismiss control clicked while the modal is still fading in is silently dropped.** I first read
  this as "a modal in this application cannot be dismissed", which is wrong: a **Cancel** click and a
  direct `bootstrap.Modal.getInstance(...).hide()` both work — one attempt late. The instance reports
  `{isShown: true, isTransitioning: true}` immediately after `show()`, and Bootstrap's `hide()`
  returns while it is transitioning in, so the first click does nothing. That is recorded as
  **quirk 61** and referenced from the backlog slice that must be delivered before 27.4. It is also why
  no browser case can open a second editor on the same page: Capybara clicks as soon as the element
  exists, so the click lands inside the transition and the first modal keeps covering the list.
- I lost the first draft of the two browser cases to a `git checkout --` during that investigation and
  re-applied them; the file in the tree is the reviewed version and `git diff` shows only those two
  tests plus the helper.

**Follow-up verification (2026-09-30, deletion confirmations — quirk 59)**

- `bin/rails test` — 1,128 tests, 6,876 assertions, 0 failures, 0 errors, 7 skips.
- `bin/rails test test/controllers/characters_controller_test.rb test/controllers/items_controller_test.rb
  test/controllers/locations_controller_test.rb test/controllers/modal_json_contract_test.rb
  test/controllers/universe_bible_locale_test.rb test/models/translations_test.rb` — 78 tests,
  801 assertions, 0 failures, 0 errors, 0 skips.
- `bin/rails test test/docs_test.rb` plus the five other locale/ADR-adjacent controller suites
  (`sections`, `workspace_locale`, `events`, `universe_bible_locale`, `translations`) — 137 tests,
  1,275 assertions, 0 failures, 0 errors, 0 skips. `translations_test` is the check that matters most
  here: the three new keys exist in both locale files, carry the same `%{name}` interpolation, and
  the Events comment that claimed it was "the one delete confirmation of these six workspaces that
  states its own cascade" is no longer a claim.
- `PARALLEL_WORKERS=2 bin/rails test test/system/modal_json_flow_test.rb` — 8 tests, 107 assertions,
  0 failures, 0 errors, 0 skips. Its two delete journeys now accept whatever confirmation the row
  sends; the confirmation's content is a request-test concern, and the request tests read it.
- `PARALLEL_WORKERS=2 bin/rails test:system` — 121 tests, 1,559 assertions, 0 failures, **1 error**:
  `scene_locations_test.rb:79`, a `.modal.show` that never opened while typing into the Location
  picker. That file is unmodified and does not touch a delete confirmation; it reproduces green on
  its own (`PARALLEL_WORKERS=1 bin/rails test test/system/scene_locations_test.rb` — 6 tests,
  73 assertions, 0 failures, 0 errors, 0 skips), which is the load sensitivity known quirk 58
  describes and the same shape recorded in the Timeline verification above.
- `bun run check:js` — 137 tests across 8 files, 0 fail, 361 assertions. No JavaScript changed:
  `taxonomy_tree_controller.js` reads the same `data-confirm-message` attribute Section and SceneTag
  already read, and the Locations page now populates it.
- `bin/rubocop` — 327 files, no offenses.
- `bin/brakeman --no-pager` — 0 errors and the one pre-existing weak-confidence SQL-injection warning
  in `app/models/concerns/has_many_tags.rb:109`, a string-interpolated `joins` of the model's own
  reflected table and column names. Unrelated to this change and already recorded above.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin,
or vendored asset changed), `UNIVERSE=dark|lotr bin/rails db:demo:check`,
`db:demo:reset`/`db:restart`, Docker/Kamal deployment (no `db/data` manifest or schema changed; the
reset tasks are destructive and need approval), and a manual browser pass outside the automated suite.
The three changed confirmations were not observed in a hand-driven browser: the copy is server-rendered
into an attribute and every suite that reads it asserts the rendered value, so a browser could only
show the modal controller passing that attribute to `window.confirm`, which
`test/system/modal_json_flow_test.rb` already exercises for a Character row.

**Follow-up verification (2026-09-30, deferred modal dismiss — quirk 61)**

- `bun test test/javascript/modal_form_controller_test.js` — 46 tests, 108 assertions, 0 failures
  (40 before this change; six new cases).
- `bun test test/javascript/taxonomy_tree_controller_test.js` — 24 tests, 72 assertions, 0 failures
  (20 before this change; four new cases).
- `bun run check:js` — 152 tests across 8 files, 0 fail, 382 assertions. Four of the six new cases in
  `modal_form_controller_test.js` and three of the four in `taxonomy_tree_controller_test.js` fail with
  the deferral disabled, and the `hidden.bs.modal` case fails again when that handler is removed.
- `bin/rails test` — 1,154 tests, 6,997 assertions, 0 failures, 0 errors, 7 skips.
- `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=1 bin/rails test test/system/modal_json_flow_test.rb
  test/system/taxonomy_tree_test.rb` — 25 tests, 322 assertions, 0 failures, 0 errors, 0 skips. Each of
  the three same-task cases fails with the deferral disabled, with `expected to find css
  "body[data-dismiss-closed='yes']"`: the dialog finished opening and never closed, which is the defect
  stated as an assertion.
- `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=2 bin/rails test:system` — 128 tests, 1,652 assertions,
  0 failures, 0 errors, 0 skips.
- `bin/rubocop` — 329 files, no offenses.
- `bin/brakeman --no-pager` — 0 errors and the one pre-existing weak-confidence SQL-injection warning
  in `app/models/concerns/has_many_tags.rb:109` recorded above.

Two findings from doing this, both fixed here:

- **The first browser cases passed against the unfixed code.** `assert_no_selector ".modal.show"` is
  satisfied by the fraction of a second before the dialog has finished opening, and the dialog does not
  carry `show` until after the backdrop's own fade has run — a dismiss delivered in the same task as
  the open arrives before either. Each case now records `shown.bs.modal` and then `hidden.bs.modal` on
  the body and waits for both, which is what makes "it closed" mean something.
- **The second row's editor stopped deferring.** The window was first opened from the previous open's
  state alone, and nothing marked a dismissed dialog closed, so the next open believed the dialog was
  still open: Bootstrap's `show()` was then a no-op, no `shown.bs.modal` would ever close the window,
  and the next dismiss was dropped exactly as before. It surfaced only because the row-to-row browser
  case the defect had blocked could finally be written. That state now comes from `hidden.bs.modal`.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin, or
vendored asset changed), `UNIVERSE=dark|lotr bin/rails db:demo:check`, `db:demo:reset`/`db:restart`
(no `db/data` manifest or schema changed; the reset tasks are destructive and need approval), and a
manual browser pass outside the automated suite. Reduced motion was not exercised: the window this fix
closes is the opening transition itself, and the fix does not depend on which transition produced it.

### Former quirk #53: development and smoke-test credentials were literals in tracked files (fixed)

**Then:** the two development manifests stated their users' passwords outright
(`db/data/lotr/users.yml`, `db/data/dark/users.yml`) and `docs/smoke_test_stories.sh` defaulted to
`PASSWORD=lotr` while documenting that default in its usage comment. The accounts are disposable and
the strings are synthetic, which is exactly why the literals were easy to leave in place: they
looked like data rather than like a credential, so a hygiene scan kept flagging the repository and
the finding sat open across several audits. Backlog item 17 asked for the same fix.

**Fix:** the manifests now name the account and nothing else, and
`Development::LocalPassword` (`app/services/development/local_password.rb`) owns the value. It
resolves `UNIVERSE_MAKER_DEV_PASSWORD` when the developer has exported it — so the login is one they
can type and is the same across every universe — and otherwise generates a value for that load.
`Development::UniverseDataLoader` resolves it once, before the transaction, so every account in one
universe shares one value and a load that fails leaves nothing half-known. After a successful load it
reports the addresses it created and, for a generated value, the exact `export` line that reuses it;
nothing else prints or stores it.

The rejected alternative was to keep a manifest-declared password and read it from an env var with a
literal fallback. That still checks a credential into the repository, which is the whole finding, and
it would keep a working default in place for anyone who forgot to set the variable. The loader
rejects `password` and `password_confirmation` in a user manifest outright, with a message naming
the variable, so the contract is enforced rather than advisory — and the smoke script fails with the
same instruction instead of quietly signing in with a known value. `.env.example` is the value-free
template, tracked through a deliberate `!/.env.example` unignore rule next to `/.env*`, and it states
that nothing in the boot path reads a `.env` file: `bin/dev` starts foreman with `--env /dev/null`, so
the variable has to be exported.

`db:seed`, `db:prepare`, and every deploy path are untouched, and the loader still refuses to write
outside development. The credential report is gated on `Rails.env.development?`, so the test suite
never prints a value even while exercising the loader's write path.

**Verification (2026-10-02)**

- `bin/rails test test/services/development/` — 54 runs, 287 assertions, 0 failures, 0 errors, 0 skips
  (7 new cases in `local_password_test.rb`, 5 in `universe_data_loader_test.rb`).
- `bin/rails test test/deployment/deployment_secrets_test.rb` — 7 runs, 11 assertions, 0 failures,
  0 errors, 3 skips (the three key-file cases skip without local key files). The two new cases were
  checked against the defect: removing the `!/.env.example` rule fails the ignore test, and a value in
  the template fails the value-free test.
- `bin/rails test` — 1,379 runs, 8,585 assertions, 0 failures, 0 errors, 10 skips.
- `SE_CHROME_NO_SANDBOX=1 PARALLEL_WORKERS=2 bin/rails test:system` — 139 tests, 1,827 assertions,
  0 failures, 0 errors, 0 skips.
- `bin/rubocop` — 368 files, no offenses.
- Brakeman: 79 checks, 0 errors, 0 security warnings. The command was `bundle exec brakeman --no-pager
  -f plain`, because `bin/brakeman --no-pager` could not be used at the time: it passed
  `--ensure-latest`, and with a newer Brakeman published it stopped with exit 5 before scanning. A
  pristine `HEAD` checkout failed the same way, so the gate was not caused by this change. It is
  fixed below, in the same day's work.
- `UNIVERSE=dark bin/rails db:demo:check` and `UNIVERSE=lotr bin/rails db:demo:check` — both passed.
- `CONFIRM_DB_RESET=1 UNIVERSE=dark bin/rails db:demo:reset`, then `UNIVERSE=lotr bin/rails
  db:demo:load` — the development database was rebuilt and both universes are present again with 4
  stories and 3 users. Both loads printed their sign-in report.
- Queried the rebuilt database: `dark@dark` and `collaborator@dark` authenticate with the value the
  Dark load printed and share it; `lotr@lotr` authenticates with the value the LOTR load printed and
  rejects the Dark one; all three reject the old literals `dark`, `collaborator`, and `lotr`.
- `bash docs/smoke_test_stories.sh` with no password — fails in under a second with the load
  instruction and exit 1, without contacting the server. With `PASSWORD`, with
  `UNIVERSE_MAKER_DEV_PASSWORD`, and with both — the last run passed, proving `PASSWORD` wins — all
  ten checks passed against a server on :3123 and the script removed its story again.

Not run: `bin/bundler-audit`, `bin/importmap audit`, and `bun audit` (no dependency, importmap pin, or
vendored asset changed), and `bun run check:js` (no file under `app/javascript` changed). No container
build or Kamal validation. The browser was exercised only through the smoke script; the sign-in page
itself was not clicked by hand.

**One thing found and deliberately left alone:** the smoke script's login check reports success for
any `302`, and a failed sign-in also redirects, so `ok - login succeeds` can be true with the wrong
password — which is exactly how the run above with a deliberate wrong password still printed it. The
later checks fail, so the script as a whole still fails, but that one line is weaker than it reads.
Changing it is a separate question from credential hygiene and was not bundled here.

**One mistake worth recording, because nothing reported it:** the first version of the `.gitignore`
change wrote the pattern as `#/.env*`. That comment made `/.env*` inert, so a developer's real `.env`
and `.env.local` stopped being ignored and became untracked-but-visible candidates for a commit. No
test caught it, because the repository-hygiene cases had not been written yet and nothing else looks
at the ignore rules. `git check-ignore --no-index -- .env`, run while confirming that the new template
is tracked, is what found it. The two cases now in `DeploymentSecretsTest` assert both halves of the
rule directly, and each was verified to fail against the defect.

### The Brakeman binstub stopped the scan it was supposed to run (fixed)

**Then:** `bin/brakeman` was the Rails-generated binstub, which does `ARGV.unshift("--ensure-latest")`
before loading the gem. That flag is a tripwire, not a preference: Brakeman exits **before scanning**
whenever a newer version exists anywhere in the world. Brakeman 8.1.0 is published, so on 2026-10-02
`bin/brakeman --no-pager` exited 5 with no report at all — locally and in CI, whose `scan_ruby` job
runs the same command. The failure is quiet in the worst way: the command still prints something, a
version notice, so a reader can take it for a scan that found nothing.

It was found while verifying the credential work above, which needed a security scan and could not get
one. A pristine `HEAD` checkout archived to a scratch directory failed identically, which is what
established that the gate was not a consequence of that change.

**Fix:** the flag is gone, with a comment saying why it must not come back and why upgrading Brakeman
is a separate, owner-made dependency decision. `docs/development.md`'s lint-and-security section states
the same rule, because that document owns the command rather than the incident.
`development.md`'s DataFactor section already said a clean Brakeman run does not cover browser or log
paths; that remains true and is unaffected.

**Verification (2026-10-02)**

- `bin/brakeman --no-pager -f plain` — 79 checks, Controllers 30, Models 58, Templates 99, **Errors 0,
  Security Warnings 0**, exit 0.
- `bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error`, the exact `scan_ruby` command in
  `.github/workflows/ci.yml` and `config/ci.rb` — exit 0, 0 errors, 0 security warnings.
- Before the change, both forms exited 5 and printed only `Brakeman 8.0.6 is not the latest version
  8.1.0`; the same two commands on an archived `HEAD` tree behaved identically.

Not run: `bin/rails test` and `bin/rails test:system` (a binstub that passes one fewer flag touches no
application code, and the full suites were run for the credential change in this same day's work),
`bin/rubocop` (the file is Ruby but is not in RuboCop's inspected paths — 368 files, no offenses, was
reported there), and the dependency audits.

**Two findings this surfaced were deliberately left open**, both now recorded in
[`known_quirks.md`](known_quirks.md) rather than bundled: the smoke script's `login succeeds` check
(number 62) and the DataFactor guidance's stale work-package list (number 63).

### Former quirk #34: dependency auditing did not cover the JavaScript dependency graph (fixed)

**Then:** the repository had three dependency checks and none of them covered the graph. `bin/brakeman`
and `bin/bundler-audit` cover Ruby; `bin/importmap audit` covers the packages `config/importmap.rb`
names, which after the Tom Select version-comment work meant one direct package and nothing else.
Nothing looked at `bun.lock`, so every transitive dependency — Sass, PostCSS, Bootstrap, Biome,
happy-dom — was unaudited, and `.github/dependabot.yml` had only the `bundler` and `github-actions`
ecosystems. The finding had been right about the shape of the problem and wrong about one detail: it
recorded "no JavaScript lockfile exists", which stopped being true before it was written, since
`bun.lock` is committed and CI and Docker both install with `--frozen-lockfile`.

**Fix:** `bun audit` runs in the `scan_js` job next to the importmap audit, and the two ecosystems
were added to Dependabot. The reasoning, the alternatives, and the provenance design behind the
vendored-asset half are in the dated entry for 2026-10-02 above; the summary is that the graph is now
audited in CI, a vendored asset is proved to be the release `bun.lock` locks, and Dependabot watches
`bun.lock` and the image's base version.

One thing this exposed is worth its own note, because it is what made the gate landable: `bun.lock`
resolved `brace-expansion` 5.0.9 with two high and one moderate denial-of-service advisory. The
2026-09-24 audit baseline recorded "bun audit — no current vulnerabilities", which was true of the
advisory database on that date and is not a property of the tree. A committed lockfile has to be
re-audited as the database grows; that is the whole reason the check belongs in CI rather than in a
notebook.

**Verification:** `bun audit` with the pinned Bun 1.4.2 reports no vulnerabilities across 116 packages
and exits 0, against 3 vulnerabilities and exit 1 before the lockfile was corrected;
`bun install --frozen-lockfile` reports no changes; `bin/importmap audit` reports no vulnerable
packages; the vendored-asset cases each fail against a tampered file, a mismatched pin comment, and an
undeclared vendored file.

### Former quirk #35: the production image retained test and build artifacts (fixed)

**Then:** `Dockerfile` set `BUNDLE_WITHOUT="development"`, which leaves the `test` bundle group
installed, so Capybara, Selenium, SimpleCov, and every gem declared in both `development` and `test`
shipped to a production container. The build stage ran `bun install --frozen-lockfile` and the final
stage copied the entire build-stage `/rails` tree, so `node_modules` — several hundred packages of CSS
toolchain — shipped too. Nothing inspected the image, so none of it was visible: the cost was image
size and attack surface with no signal anywhere.

**Fix:** `BUNDLE_WITHOUT="development:test"`, and `node_modules` is removed at the end of the **build**
stage, after precompiling, so the final copy never sees it. The stage matters: a `rm -rf` in the final
stage would have left the bytes in a lower layer and shrunk nothing, which is the finding restated in
a form that looks fixed. The CI `production-boot` job now runs an inspection over the image it built.

The risk in dropping `node_modules` is that `config/initializers/assets.rb` puts two paths inside it on
the propshaft load path and `application.bootstrap.scss` imports `bootstrap-icons/font/bootstrap-icons`
from it, so a wrong assumption shows up as an application with no icon font rather than as a failed
build. The inspection therefore asserts both directions in one pass: `node_modules`, `.git`, and the
development/test gems are **absent**, and `application-*.css`, `bootstrap.bundle.min-*.js`, and
`fonts/bootstrap-icons-*.woff2` are **present** in `public/assets`, which is where precompiling puts
them while `node_modules` still exists.

**Verification (2026-10-02):** the production precompile was run locally and its output read, which is
what established that the digested copies exist independently of `node_modules`; the inspection step's
shell logic was exercised against a staged tree and rejects each of `node_modules`, a `development:test`
gem, a missing font, and a missing Bootstrap bundle. Not run: `docker build`, `docker run`, and the
`production-boot` job itself — no Docker was available in the environment this was done in, so the
image-level result is unverified until CI runs it.

### Former quirk #38: setup and supply-chain reproducibility had gaps (fixed)

**Then:** five reproducibility gaps, recorded on 2026-09-25 against commit `8fcf4d4` and none of them
a current application failure. `bin/dev` ran `gem install foreman` at runtime, unpinned, so every
developer's dev server ran whatever foreman had published most recently. The Dockerfile's comment
pointed at a `.ruby-version` file the repository does not have, which sent the next reader looking
for a pin that lives in `mise.toml`. GitHub Actions were referenced by mutable major tag, so a job
could start running different code without a commit. The Docker base image was referenced by tag,
which its publisher can re-point. Bun was installed by piping `https://bun.sh/install` into `bash`.
And the finding claimed CI and Docker install `libvips` "although the local prerequisites do not
list it".

**Fix and the stale clause.** The five live parts are described in the dated entry for 2026-10-02
above: `foreman` moved into the `Gemfile`'s development group, the base image is pinned to an OCI
index digest, Bun comes from a checksum-verified release archive, and all 22 `uses:` lines are pinned
to commit SHAs with their release tag in a comment. `test/deployment/pin_consistency_test.rb` keeps
the versions in agreement and the pins in shape.

The `libvips` clause was already false when the work started. `154e400` ("add photos", 2026-09-29)
added a prerequisites entry offering libvips or ImageMagick, explaining that `PhotoProcessing`
prefers libvips, and naming the Dockerfile and CI as the places that install it — four days after the
finding was written. Nothing was changed for it, and no duplicate paragraph was added. That is the
whole argument for checking a recorded finding against the tree before working on it.

**Verification:** see the dated entry above, including the five negative checks that confirm the new
test fails when a pin is reverted.

### The production image could not be built at all (fixed)

**Then:** CI's `production-boot` job, added on 2026-10-01 to prove that the production runtime boots,
had never passed. `docker build` died at `assets:precompile`, because `config/environments/production.rb`
raises on a missing `APP_HOST`, `MAILER_FROM`, or `SMTP_ADDRESS` — a deliberate guard, added on
2026-09-25 — while `assets:precompile` boots the production environment and the Dockerfile supplied
none of the three. The job's own comment claimed it "boots the container the way the entrypoint does",
and the run never got as far as the entrypoint.

**Why it stayed invisible:** the finding behind this change asked for a clean production-image
build/boot check and to coordinate with the image-size finding. Following that question is what turned
up the failure, and it was visible from outside the repository — every recent run of `main` fails at
the "Build the production image" step — long before anyone looked at a Dockerfile. A CI job that has
never been green reads exactly like a job that works.

**Fix:** the three names are `ARG`s in the Dockerfile with reserved `.invalid` defaults, passed only to
the precompile step. They are build arguments rather than `ENV` variables, so a running container
still has to be given real ones, and asset digests do not depend on them. No secret is involved, and
the same `.invalid` convention the boot step already used is kept.

**Verification:** `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile`
fails on `APP_HOST` with no arguments and completes with the three `.invalid` names; the GitHub Actions
API shows the build step failing on the six most recent runs of `main`. Not run: `docker build`
itself, for the reason above.

### Former quirk #31: several ordinary list/tree paths had avoidable N+1 or superlinear work (fixed)

**Then:** five query-cost paths in ordinary pages, recorded on 2026-09-24 against commit `8fcf4d4` and
spread across five files. `shared/_row_actions` asked `can_write_universe?` once per row and each
answer read the membership table; the membership page joined users without loading them and the view
dereferenced each one per row; the Events list loaded only tags, so an event with no title and no
dates — named through the event it references — read a temporal association per row; every taxonomy
controller preloaded `children` one level deep while the recursive node partial descended further;
and `TimelineLayout` made three pairwise passes with a reachability walk per candidate edge. The
owner split the finding: the three query shapes first, then the two that change a shared contract and
an algorithm. All five are delivered.

**Row-level authorization: the memo belongs to the view, not the model.** The first attempt memoized
`Universe#access_level_for` per user on the universe object and **failed the suite**, which is the
part worth keeping: `test/models/ability_test.rb` builds a `Scene` from a universe held in a local,
grants and then upgrades a membership, and asks a *fresh* `Ability` about the *same* object. A
model-level answer cannot survive that without a global "the membership table changed" signal or
invalidation that depends on Active Record having set the inverse association — far more machinery
than the bug deserved. So the memo moved to `ApplicationHelper`, on the view context, which is built
and discarded per request, and `universe_test.rb` now pins the model half: a membership change is
visible to the next question about it. A characters page went from 19 membership reads with two rows
and 25 with five to a flat 5.

**The taxonomy tree: one load, and an index instead of an association.** Rails cannot preload an
unknown depth, so `includes(:children)` reached the first level and the rest asked again — twice per
parent row, because `children.any?` on an unloaded association counts separately from the
`children.each` after it, and on the content trees each deeper node asked again for its tags. The fix
is `HierarchyIndex`, the same value-object shape as the `SectionPaths`/`LocationPaths` family: the
page loads its hierarchy once, ordered as `Hierarchical`'s own scope orders it, and the recursive
partial asks the index for children. `hierarchy` is a **required** local rather than a defaulted one,
because a caller that forgot it would render a flat list of roots with no error anywhere.

Two adjacent costs were in the lines being rewritten and the owner approved taking them in the same
change: each node's photo, which the editor's stored-image descriptor reads per row, now arrives with
the load; and the editor descriptors, which were handed a fresh relation for a list the page had
already loaded, now read `HierarchyIndex#records`. Locations went from 35 queries to 15, a tag
workspace from 26 to 15, Sections from 33 to 19.

**`TimelineLayout`: the walk is dead code on a well-formed timeline, and that is provable.** The
reachability walk exists to refuse an edge that closes a cycle, and on a timeline whose events each
stand alone — no simultaneity grouping — with well-formed intervals, a date-pass edge *cannot* close
one. The argument: a group of one event means an edge is justified by that event on each side, so
along any path the declared starts are non-decreasing (`end_x <= start_y` plus a well-formed range)
and the declared ends are non-decreasing (`end_x <= start_y <= end_y`). A pass-2 edge wants
`start_a < start_b` and a pass-3 edge wants `end_a < end_b`, so both contradict the path outright; a
pass-1 edge wants `end_a <= start_b`, which leaves only every involved value being equal — two
zero-length events at one instant, checked separately by `same_instant?`. `dates_speak_first?`
establishes the condition once. A timeline that groups simultaneous events, or that carries an
interval ending before it starts (nothing validates that yet, and quirk 28 is still open), walks every
candidate edge exactly as before: a group of several events can justify one edge through its earliest
event and another through its latest, and a reversed interval breaks the argument.

The adjacency sets became `Set`s, which is the other half of the cost: `include?` ran once per
candidate edge and again for the "already ordered" test, over a graph that a sequential timeline fills
with one edge per pair. `UnionFind#find` is now resolved once per event instead of twice per pair —
on a 400-event timeline that call alone was the largest single cost. The three passes stay pairwise,
because the rules they implement are pairwise; the cubic term is what went.

**Verification.** Every guard was confirmed to fail without its fix: the characters page's count grew
with its rows before the memo, the members list and the events list grew with their rows before their
`includes`, and the locations tree grew with its depth before the index. For the layout, equivalence
was established by a differential harness rather than by reading: the previous implementation was run
beside the new one over 1,200+ randomized inputs drawn from a deliberately coarse pool of times, with
ties, zero-length intervals, reversed intervals, simultaneity chains, and contradictory declarations
included, and every scenario produced identical layers and identical edges. The committed tests pin
the three boundary shapes the fast path has to get right (zero-length instants, a reversed interval, a
contradicting declaration across a simultaneous group) plus a 60-event chain. Not run: a browser
suite — no client-side code changed and the rendered markup is identical.

### Former quirk #63: the DataFactor guidance listed delivered work as pending (fixed)

**Then:** `data_factor_guidance.md` marked §3 (test coverage) and §5 (credential literals) as
`delivered` and §6 (supply-chain checks) joined them later the same day, but §4 "Structured logging
and runtime observability" was still headed `priority: later/high signal` although backlog item 16 had
delivered the structured `request`/`error` events, the request id as the correlation key, the
environment-gated error tracker, and the `/up` regression test. Only §4's *standing rules* — log
redaction, no logged passwords or DSNs, a gated tracker, a deliberate metrics decision — still
applied; its framing as future work sent a reader looking for something to build. The introductory
paragraph of the same section in `known_quirks.md` had the same problem one level up: it named
"observability", "credential hygiene", and "supply-chain checks" as pending `backlog.md` work
packages when two of the three were no longer in that file.

**Why it mattered more than its Low label.** A guidance document's job is to send the next reader to
the right place, and this one was pointing at work that had already been done. The failure mode is
the one this project's documentation rules are written against: a confident, well-written, wrong
paragraph gets acted on. Here the wrong action was cheap — redoing a delivered package — but it also
made the two genuinely open items, container onboarding and shared-helper duplication, harder to see
in a list that was three-quarters wrong.

**Fix:** §4 carries the same `delivered` treatment §3, §5, and §6 received — what was delivered, on
which date, a pointer to [architecture.md](architecture.md#runtime-logging-and-observability) for the
behavior and to `development.md` for the environment variable — and keeps its standing rules as rules
rather than as a to-do list. The Lograge paragraph became a statement about why no formatter gem was
added and what a future one would have to be checked for, which is the decision that still matters to
anyone considering one. The `known_quirks.md` introduction now names the two open items and lists the
delivered ones with their owners. §7 was touched in the same change because the characterization half
of that work package had landed, and marking it `delivered` would have been wrong while marking
nothing would have been stale; a later change on the same day marked it delivered once the extraction
half landed too, so this entry states what was true at the point it was written.

**Verification:** `bin/rails test docs_test.rb`, which resolves every relative link and every
cross-document anchor in the affected files, and a read of each section against the `CHANGELOG.md`
entries it claims to describe.

### Former quirk #64: the apply's outcome was reported once and then lost (fixed)

**Then:** `DraftApplier::Result` carried what was written and why the rest was not, and
`DraftsController#apply_notice` turned that into one flash message; nothing recorded it anywhere. A draft's
page could therefore not say which of its changes had been applied, and deliberately did not try to infer
it, because an apply moves every version it writes and a comparison cannot distinguish "written by this
draft" from "changed by somebody else" (ADR 0021). The drafts list made it worse in the reader's terms: an
applied draft was a row with a change count, a status badge, and `created_at` printed as "Remembered …" —
a moment from *before* anything was applied — and no way at all to see when it had been applied. The
finding named the consequence precisely: an applied draft read as a list of remembered intentions rather
than as a record of what happened, which is the part of "draft history" Phase 5 would want.

**Fix:** the outcome is stored, in two places written by one caller from one object. `draft_change_outcomes`
holds one row per change per run, with the `state` the run left it in (`written`, or one of
`DraftApplier::SKIP_REASONS`) and the author's `answer` where a conflict was answered; `drafts` holds
`closed_at` and three counts, so the list can print a history for every row without resolving anything.
`DraftApplier` writes both halves and its own returned `Result` from one derivation inside the transaction
it already had, and `test/services/draft_applier_test.rb` asserts the columns against the rows rather than
trusting that. The reading is shared: `DraftsHelper#draft_history_sentence` composes the sentence once for
both the list row and the draft's own page, and each change's row gains its stored outcome beside the
values it carries.

**Three decisions inside it that are worth keeping.** The outcome is a **new row**, not columns on
`draft_changes`, because a remembered change is append-only (ADR 0019) and the unique index on
`draft_change_id` then makes "one outcome per change" a database rule rather than a convention. `state` and
`answer` are **two** columns because a change answered `"mine"` *is* written while one answered `"theirs"`
is not, so one column would have to answer two questions. And `closed_at` is **validated**, because without
that rule the moment would quietly become `updated_at` — a timestamp that exists to say a row changed and
is the first column anything writes the next time the draft is touched, which is the same answer today only
by coincidence.

**The question the finding did not ask, and the answer.** The slice also asked whether an applied draft
stays inspectable or is only listed. Three existing decisions answered it before any new code was written:
ADR 0021 says a skipped change "is still listed on the draft's own page, so the author can see what it said
and redo it from the record's own page", ADR 0019 says rejecting a draft records the decision on the draft
rather than deleting what the change said, and `conventions.md` says the two controls render only while
`Draft#open?` — a statement about controls, not about reachability. Hiding the page would have made the
first of those false. So the page stayed, and the history was added to it rather than replacing it.

**What did *not* close.** Finding 68's pointer to this storage was corrected rather than treated as
satisfied: a stored outcome records what the apply decided, so it cannot answer which pending creates the
applier will refuse **before** the apply, and that product decision stays open in
[`backlog.md`](backlog.md). ADR 0024 owns the decision; this entry is why it was the shape it was.

### Former finding: the applier raised a bare 404 for a change it could not interpret (fixed)

**Then:** a remembered `create` naming a `record_type` outside the content registry, or a payload naming a
value the model has no writer for, made `DraftApplier` raise — `ActiveRecord::RecordNotFound` for the first
and `ActiveRecord::UnknownAttributeError` for the second — rather than guessing. That decision was correct
and documented (ADR 0021): such a row could only have been written by something that is not this
application, and the run's transaction makes raising safe. What was wrong was the shape of the answer. The
raise escaped a controller through `rescue_from ActiveRecord::RecordNotFound` and came out as a bare **404**,
which says "this draft does not exist" about a draft the author was looking at, while the draft itself was
sitting there with its changes. The only way forward was **Discard**, and the page that offered it was the
one the 404 replaced.

**Fix:** `DraftIntegrity` asks the prior question — can the applier read this row at all — and the two
actions that can run a draft ask it *before* the run. A refused draft re-renders the page the reader was
already on, as a `422`, with a notice naming the change that cannot be read. Nothing is written, so the
draft stays open, its changes stay listed, and Discard stays reachable. The applier still raises; it is now
the last resort rather than the answer a reader sees.

**Two boundaries were decided rather than discovered.** The flagged rows are the ones the applier would
**raise on**, not every row it cannot fully interpret: an update or a delete with an unregistered
`record_type` is still reported as `:missing` and skipped, because flagging it would refuse a run that works
today over a change that has no answer to give. And a payload key is checked against an unsaved instance
rather than against `column_names`, because what a payload may name is "something with a writer" — a tag id
list and the two virtual photo fields have writers and no columns, and a column check would report ordinary
remembered values as damage. The first implementation asked the class instead of an instance and failed
every remembered create, because Rails generates attribute writers lazily; `drafts_controller_test.rb`'s
story-scoped create case caught it, which is the argument for keeping that case.

The same refusal now runs on a reviewer's approval, because that action is the author's apply — see the
slice 5.2 entry above for why that sharing was the decision the slice turned on.

**What this leaves open, by decision.** The author's way out of a damaged draft is still **Discard**, which
drops the other changes with it, so a draft with one corrupt change among nineteen cannot be applied at all.
The owner decided on 2026-10-05 that the per-change control ADR 0021 deferred is a later phase rather than
part of this fix; it is now backlog item 29, not a note in this file.

### Former finding 70: a submitted draft kept accepting changes, so a reviewer could approve work the submission never described (fixed)

**Then:** `Draft::OPEN_STATUSES` was `%w[draft submitted]`, and `DraftMutation#current_draft` opens or
finds the author's **open** draft. So in a `github` universe an author who kept editing after pressing
**Submit for review** had those changes appended to the same draft a reviewer was reading — after the
submission message was written, and with nothing in the request saying which changes were in it when it
was made. Nothing was hidden: the reviewer's page and the applier both read the draft's changes live, so
there was no change a reviewer could not see. What was lost was the guarantee that what was reviewed is
what was submitted.

**The owner's decision on 2026-10-05 was to fix it in slice 5.5 rather than keep appending.** The
alternative recorded at the time — freeze the draft — was rejected because freezing would also have
decided what happens to the one open draft an author per universe is allowed, which is a larger change
than the problem needs.

**Fix:** `remember_draft_change` refuses a change whose draft is `submitted`, in the caller's own
response shape: a `422` carrying a `base` message for a JSON editor, and a redirect to the draft's own
page with the sentence as an alert for an HTML workspace. `base` is the one attribute with no field
beside it, which is where a refusal that is not about one field belongs in the shared error summary, and
the redirect lands on the page carrying the one control that clears this state. The refusal returns
`true` rather than `false`, because `false` means "this is a `direct` universe, do nothing" and a caller
that fell through would write the record directly — the one failure mode this whole concern exists to
prevent.

**It is `github`'s alone, not `draft_based?`'s.** The interception is reached through
`Universe#draft_based?`, and a `wikipedia` universe can never have a `submitted` draft, so the check on
the draft's status is the only thing that ever refuses. Asserting it through `draft_based?` would have
been a second answer to "which universe is this", which is exactly what ADR 0019 settled.

**Both ways out are the author's own.** A rejected submission moves the draft back to `draft` and the next
change is remembered again; a withdrawn one closes the draft, so the next change opens a fresh one.
`test/controllers/draft_mutation_test.rb` asserts both, plus that a create, an edit, a delete, and the
HTML flow are all refused, and `test/system/review_workflow_test.rb` shows the sentence an author
actually reads in the modal.

### Former finding 68: a list could not say which remembered creates the applier would refuse (resolved)

**Then:** a remembered create is not validated when it is remembered ([ADR
0020](adr/0020-remembering-mutations-instead-of-writing-them.md)), so a pending row in a list workspace can
be a record the universe would refuse to write, and the list could not say so. The stored per-change
outcomes did not answer it either: `draft_change_outcomes` is written by `DraftApplier`, so what it holds is
what an apply decided, not a prediction of one made before it. What the list *could* do without claiming
anything — a pending row with nothing to be called by is titled by the type it would create — was delivered
on 2026-10-04 with `Event#identifiable?` and `DraftsHelper#draft_pending_record_label`. The finding stayed
open for the rest of its question: whether such a row should be badged differently still, or withheld.

**The two engineering answers stay refused, and the reasoning has not moved.** Running the model's
validations on the pending record would be a second answer about a record the applier will build
differently: `DraftPreview#creates_for` assigns the payload sliced to `model.column_names`, so the
collection writers and the two virtual photo attributes are never assigned, and a pending row is not what
the applier constructs. Predicting the applier would mean re-running its decisions outside it, which is
the duplication ADR 0019 settled the other way — the applier goes through the live mutation path rather
than around it, so there is no second copy of the rules to consult early.

**The owner's decision on 2026-10-05 was to leave the row exactly as it is.** The strongest statement
available before an apply is the one the badge already makes: `drafts.pending.states.draft_title` says that
nothing about the row has been checked yet, that it becomes real when the draft is applied, and that the
universe decides then whether it can be written. Withdrawing the row would have contradicted
[`conventions.md`](conventions.md#pending-changes-in-a-list) and ADR 0023 — a list whose only content is a
pending create must not answer that it is empty — and would hide the author's own remembered work, which is
the thing the badges exist to make visible. A fourth badge state was considered and declined: it would
separate rows by a distinction the reader cannot act on differently, since in either case the apply decides,
which makes it a difference in wording rather than in what the reader can do.

**What stays open is a different question.** **What a pending badge has to say beyond its state** in
[`backlog.md`](backlog.md) owns what any badge carries — the fields a remembered edit touched, a count, or
the draft's own page as the only place any of it is said. That is a question about how much of a payload a
row may read, which is the per-row query trade finding 66 records, and it is not reopened by this
decision: nothing here asked whether a badge could say more. Findings 66 and 69 are unchanged, and the
pointer this finding left in the backlog now names the document that owns the pending-row rules rather
than a number that no longer exists.

**Verification.** `bin/rails test test/docs_test.rb` — link, anchor, heading-ownership, index, and
changelog-length checks, which is the whole suite that a documentation-only change can affect. Not run, and
not applicable: `bin/rails test` in full, `bin/rails test:system`, `bin/rubocop`, `bun run check:js`,
`bin/brakeman`, `bin/bundler-audit`, `bin/importmap audit` — no application code, view, JavaScript, schema,
or translated string changed.

### Former finding 66: resolving a draft's records cost a lookup per change (fixed)

**Then:** three reads on every surface that draws a draft were per row. `DraftChange#resolved_record`
asked `RecordTarget` one record at a time, deliberately not remembering its answer so that a record
deleted after the change was written stops resolving; `DraftsHelper#association_names` asked the tag
table one id at a time; and each change's outcome was read on its own. Measured on the tree: a draft's
page issued 25 queries for two remembered changes and 67 for fifteen, a reviewer's page 27 for two and
55 for ten. The right sidebar's pending panel paid the same price **on every page of the universe**,
which is what made the bounded five rows the expensive half rather than the safe one.

**Fix:** `DraftChanges::Reader` resolves a collection of changes in one query per record class and one
per tag class, and every surface that draws a draft reads through it — the author's page, a reviewer's
page, the conflict page, and the panel. After: 26 queries for two changes and 26 for fifteen, and the
panel is flat at 23 however long the draft is.

**Two defects the finding did not name, which measuring it turned up.** Both controllers ended with a
bare `draft_changes.includes(:outcome)` whose return value was discarded: the preload attached to
instances the view never rendered, so every row resolved its own outcome — the third per-row read,
sitting behind a comment that claimed to have removed it. And `drafts/_change` resolved a remembered
**create**'s record unconditionally, which is `RecordTarget.find` with a nil id, one `WHERE id IS NULL`
per remembered create; the panel guarded for this by hand and the page did not. Both were in the same
code path as the finding and were fixed with it, rather than being raised as separate work.

**The refusals did not move.** The reader asks `RecordTarget.model_for` rather than `constantize`, so
the registry gate still decides which `record_type` may be loaded; a soft-deleted record and a
soft-deleted tag stay invisible because the class's default scope applies to `where` exactly as it did
to `find_by`; an id that no longer resolves is dropped rather than printed; and a type outside the
registry is no record rather than a `NameError`. `test/services/draft_changes/reader_test.rb` pins each
of those, because a batched read returning a different set would be worse than the N+1 it replaced.

**What was deliberately left per row.** The conflict page's "theirs" half reads the live record's own
tag list, which is in no remembered payload and so has nothing preloaded; it now reads the association it
has just loaded rather than re-fetching the ids one at a time, and cannot go below one read per row
because the HABTM associations carry an instance-dependent scope and cannot be eager loaded. The right
sidebar's **Review requests** figure, which the finding also listed, stays an uncached `COUNT`: it was
and remains a decision about freshness, and a `MenuCountCache` entry could not promise to lower it on the
page a decision redirects to.

### Former finding: implicit owner access was missing from the association APIs (fixed)

**Then:** `User#universes` and `Universe#members` were `has_many` associations through memberships, and
the owner of a universe is deliberately **not** a membership row — `UniverseMembership` refuses to
record one, because the owner is an implicit admin (`user_is_not_universe_owner`). So an ordinary reader
asking "which universes am I in?" or "who collaborates here?" got an answer with the universe's founder
missing from it, and nothing at the call site could tell: the association returned a relation, it just
returned the wrong rows. Two call sites compensated by hand — `User#accessible_universes` through the
policy-aware `Universe.visible_to`, and the members view, which prints the owner as a separate row above
the memberships — and a third, `Universe#administrators`, spelled the owner out explicitly with a comment
explaining why. The compensation was correct, and the footgun was that new code had a natural-looking
association to reach for that answered a subtly different question.

**Fix:** both are now **methods that union the two ways in**: `Universe#members` is the owner plus every
live membership, and `User#universes` is the owned universes plus the membership ones. The names are
unchanged, so every existing call site keeps working and keeps its meaning; what changed is that the name
now says what a reader would have assumed it said.

**Why methods rather than a scope or a second association.** An association could have been made
owner-aware through a union, which Active Record does not express, or by adding an owner row to
`universe_memberships` — which is exactly the storage decision `user_is_not_universe_owner` refuses. A
method that unions is the smallest honest change: the relationship is real and the storage is asymmetric,
and no schema change is warranted to make an asymmetry look symmetric.

**`accessible_universes` deliberately stayed a different question.** It is what a reader may *open*,
which for a public universe is every universe on the platform and for a private one the owner and its
members. That is a superset `universes` does not approximate, and deriving one from the other would have
made a list of your collaborations claim to be a list of what you can read.
`test/models/user_test.rb` holds the two apart in both directions.

**Not changed, and named.** `app/views/memberships/index.html.erb` still prints the owner as its own row
and iterates the memberships separately, because that table's controls are per-membership: the owner's row
carries a label rather than a level selector, and there is no membership row to edit. The hand-written
compensation is the correct rendering of two different row shapes, not an instance of the footgun this
finding named.

**Verification.** `bin/rails test` — 1962 runs, 12655 assertions, 0 failures, 0 errors, 10 skips (the
pre-existing skips). New cases in `test/models/universe_test.rb` (3: the union, a member's level not
deciding membership, a soft-deleted membership leaving the collaborators while the owner stays) and
`test/models/user_test.rb` (3: the same union from the other end, soft-deleted memberships, and the
`accessible_universes` distinction). `test/models/ability_test.rb` needed no change: it reads
`access_level_for`, which this does not touch. Also run: `bin/rubocop` (449 files, no offenses),
`test/docs_test.rb`, and `bin/brakeman --no-pager` (0 warnings). Not run, and not applicable:
`bun run check:js` (no JavaScript changed), `bin/rails test:system`, `bin/bundler-audit`,
`bin/importmap audit`.

### Former quirk 56: a search write the engine refused asynchronously was invisible (fixed)

**Then:** `Search::IndexRecordJob` and `Search::RemoveRecordJob` handed a document to the engine and
returned whatever it answered with. Meilisearch acknowledges a write with a task and applies it later,
so the refusal arrives *after* the method has already returned — and arrives as nothing at all. A
synchronous error is raised before the task exists; a task the engine later marks `failed` raises
nothing and only exists in the engine's own task log. Both jobs already did `rescue Meilisearch::Error`
and logged a warning, which covers the first kind and structurally cannot cover the second: a job
reading no task cannot tell a written document from a refused one.

The asymmetry with the reindex is what made it a finding rather than a design choice. `Search::Reindexer`
awaited every task **and** checked it, precisely because the engine refuses a whole batch over one
document it dislikes, which is how a reindex once reported "indexed 214 documents" against an empty
index. The reindex had learned that lesson from being burned by it; the queued writes never had,
because nothing in a save path fails loudly enough to teach it. `test/models/searchable_test.rb`
held every declared model's document id to the engine's character rules, which prevents the known way
of causing this — a `:` in an id — but cannot report a refusal for any other reason.

**Fix:** the reading moved into `Search::TaskWaiter`, one place that awaits a task and turns a failure
into a sentence naming the task type and the engine's reason, and all three writers now go through it.
`Search::Reindexer` keeps raising `Search::ReindexFailed`, because a command a person is watching must
not report a document count it never wrote; the two jobs log the document's id alongside the reason,
because a queue of index writes is not worth retrying indefinitely and `bin/rails search:reindex` is
the honest repair. Extracting the reader rather than copying the reindexer's private one is the point:
the two callers now differ only in what they *do* about a refusal, which is the part that was never
the same and never should have been.

**What deliberately did not change.** A save still never blocks on a search service — the job does,
and it is already a background job, but nothing in the request waits on it. A refusal is still logged
rather than retried: a document the engine refuses on a malformed field would be refused identically
on every retry, and `Meilisearch::TimeoutError` from a slow `await` is a `Meilisearch::Error`, so a
timeout is logged by the same rescue rather than escaping into the queue's retry path. A missing task
is still nothing to wait for, so an unconfigured backend and the test backend are unaffected.

**Per-record verification still does not exist.** This makes a refusal *visible*; it does not verify
that the index holds what the database holds. `bin/rails search:status` reports a document count and
`bin/rails search:reindex` is the repair, which is unchanged, and a document quietly missing for a
reason nobody logged is still possible.

**Verification.** `bin/rails test` — 2084 runs, 13155 assertions, 0 failures, 0 errors, 13 skips (the
pre-existing skips). New `test/models/search/task_waiter_test.rb` (5 cases: an applied task, a refused
task's sentence, an error that is not a message hash, no task at all, and that the reading itself raises
nothing so a caller picks its own consequence) and `test/jobs/search_jobs_test.rb` (rewritten, 10
cases): the two synchronous refusals the file already covered, the two asynchronous ones that were
invisible, the two success cases that must stay silent or a line per save would bury the refusals, and
an unconfigured backend that must log nothing. `test/models/search/reindexer_test.rb` needed no change
— its `RecordingBackend` task double satisfies `TaskWaiter` unchanged, which is the check that the
extraction did not alter the reindex's behaviour. Three cases added to
`test/search/meilisearch_integration_test.rb` (12 total), run deliberately against a real engine
(`SEARCH_INTEGRATION=1 bin/rails test test/search`) — 10 runs, 24 assertions, 0 failures — because the
claim the whole fix rests on is that a *real* engine's refusal is readable as a sentence, and a double
cannot establish that. Also verified by hand against a running engine: an index write with a `:` in
its document id now logs `could not index character:not:valid: documentAdditionOrUpdate failed:
Document identifier ... is invalid`, and a removal against an index that does not exist logs
`could not remove character-1: documentDeletion failed: Index ... not found`. Neither line existed
before this change. `bin/rubocop` (472 files, no offenses) and `bin/brakeman --no-pager` (0 warnings).
Not run, and not applicable: `bun run check:js` (no JavaScript changed), `bin/rails test:system` (no
browser-visible behaviour changed), `bin/bundler-audit`, `bin/importmap audit`.

### Quirk: a forward chain of imported relative moments lost its computable dates (fixed)

**Then:** `StoryInterchange::Importers::Events` gave every Event its concrete date up front, then
applied each Scene's `moment` relation exactly once, in reading order. A relation names its target
rather than the target's date, so a span could only be computed from a target that already had a start
when its own turn came. If A was one day after B, B one day after C, and C carried a concrete date, A
was visited before B had acquired its date and was never revisited: a validated 2026-11-12 import
produced `nil`, January 2, and January 1 for A, B, and C. The temporal links were written; the start A
could have had was not. Rewriting the method also exposed a second gap in the same expression: it
advanced by the span amount without reading the direction, so `2 days before <scene>` added two days
instead of subtracting them. The finding named cycles and other relation shapes as needing a policy
too.

**Why a fixed point rather than one ordered pass.** The obvious repair is to order the relations so
every target is resolved first — a topological sort. That needs a graph with no cycles, and the
validator only refuses a Scene naming itself; A referencing B and B referencing A are accepted today.
A sort would therefore need a cycle rule bolted on before it could run, and it would still have to
choose which member of a cycle to date first. Repeating the pass until it computes nothing new needs
neither: each pass fills in only the starts that are now derivable, so an anchored chain resolves from
the anchor outward whatever order the Scenes appear in, and a cycle with no anchor simply stops making
progress. The loop terminates because every pass that continues assigned at least one previously blank
start, and an Event has only one.

**How it reads now.** `resolve_moments` writes every relation once (`simultaneous_event`,
`before_event`, `after_event`) and then repeats a date pass until a pass changes nothing.
`computed_start` is the single place that says what a relation implies: a bare `before`/`after` states
order and no instant, a span subtracts for `before` and adds for `after`, and `at the same time as`
copies the target's start. A relation never overwrites a start the Event already has, so a concrete
`moment` always wins; a cycle whose members all state relations and no date stays relation-only rather
than raising or inventing an instant. The Events section of
[story_interchange.md](features/story_interchange.md) now states that resolution order, its direction
rule, and the cycle outcome, and the finding left [known_quirks.md](known_quirks.md).

**Verification.** Three new cases in `test/lib/story_interchange/import_test.rb`: the forward span
chain in reading order with a `before` span (2050-01-12, 01-11, 01-10, and 01-09), the forward
simultaneity chain from a clock-time anchor, and a two-Event cycle that resolves to two empty starts
and two written links. That file — 37 runs, 413 assertions, 0 failures. Full `bin/rails test` — 3616
runs, 22535 assertions, 0 failures, 0 errors, 13 skips (the pre-existing skips). `bin/rubocop` — 815
files, no offenses. `test/docs_test.rb` — 5 runs, 10 assertions (it also validates this changelog
entry). Not run, and not applicable: `bin/rails test:system` (the importer writes the same Event rows,
so nothing browser-visible changed), `bun run check:js` (no JavaScript changed), `bin/brakeman
--no-pager` (no request, view, or authorization path changed), `bin/bundler-audit`, `bin/importmap
audit`.

### Quirk: the backup truncated timestamp fractions (fixed)

**Then:** `UniverseBackup::DataDump#attributes_for` turned every value that answered `iso8601` into a
string, but called it with no argument. That method writes whole seconds, so a 2026-11-12 probe wrote
`2026-11-12T12:30:00.123456Z` as `2026-11-12T12:30:00Z`. The dump is the archive's authoritative copy
and `updated_at` is the version a remembered change compares against, so the truncation both made the
copy inexact and lost the version a restore would need. Restore does not exist yet, which is why the
finding asked for the precision to be preserved and tested before a round trip was relied on.

**Why the precision lives in the dump rather than in a parser.** The fraction is the database's own:
Rails stores datetimes at microsecond precision, so the same six digits the row holds are the ones the
dump has to write. Reading them back is a `Time.iso8601` parse, which already understands the fraction;
the only change needed was to stop dropping it on the way out.

**How it reads now.** `attributes_for` branches on the value it was handed. A String passes through
untouched. A value that answers `usec` — a `Time`, or an `ActiveSupport::TimeWithZone` — is written as
`iso8601(TIMESTAMP_PRECISION)` with `TIMESTAMP_PRECISION = 6`. Anything else that answers `iso8601` is
written without an argument, because `Date#iso8601` accepts none; the dump has no date columns today,
but the branch keeps a later one from raising. The join tables have no timestamp columns, so their raw
SQL rows are unaffected, and `backup.yml`'s `generated_at` stays whole-second because it names the
archive rather than copying a row. The data-dump paragraph of
[universe_backup.md](features/universe_backup.md#the-data-dump) now states the precision, and the
finding left [known_quirks.md](known_quirks.md).

**Verification.** A new case in `test/services/universe_backup/archive_test.rb` sets a Character's
`updated_at` to `2026-11-12T12:30:00.123456Z` through `update_columns`, reads the archive back, and
asserts both the exact instant and the `.123456` fraction. It failed before the change with the actual
value truncated to the second, and passes after it: 10 runs, 87 assertions. Full `bin/rails test` —
3617 runs, 22538 assertions, 0 failures, 0 errors, 13 skips (the pre-existing skips). `bin/rubocop` —
815 files, no offenses. Not run, and not applicable:
`bin/rails test:system` (the dump writes the same YAML shape for every row, so nothing
browser-visible changed), `bun run check:js` (no JavaScript changed), `bin/brakeman --no-pager` (no
request, view, or authorization path changed), `bin/bundler-audit`, `bin/importmap audit`.

### Quirk: a missing stored photo file aborted the backup (fixed)

**Then:** `UniverseBackup::DataDump#photo_files` reported a Photo with no attachment, but called
`blob.download` for every attachment it had. If the attachment and blob rows existed and the object
they pointed at did not — an interrupted copy, a deleted storage root, a partially restored volume —
Active Storage raised `ActiveStorage::FileNotFoundError`, `UniverseBackupsController#download` failed,
and neither an archive nor a manifest was delivered. A 2026-11-12 probe simulated the storage failure
and reproduced the exception.

**The decision.** The archive is the safety net, and the moment it is needed is the moment something
has already gone wrong in storage. Refusing to deliver anything because one photo out of many is
unreadable would withhold the rest of the data exactly when it is most valuable. The owner chose a
partial archive with an explicit report — machine-readable in `backup.yml`, human-readable in the
archive README — over failing the download. The rejected alternative was to abort with an error naming
the missing photos.

**How it reads now.** `photo_files` rescues only `ActiveStorage::FileNotFoundError`, a genuine
absence, and records the photo as `:missing_storage` with no bytes; any other storage error still
aborts, because a transient failure is not evidence that the object is gone. A row without an
attachment stays `:no_attachment`, so the two conditions remain distinguishable rather than collapsing
into one "missing" list. `Archive#to_s` writes a photo only when bytes exist, so an absent object
cannot become an empty file in the tar. `data/photos.yml` keeps the photo row and its file metadata
but writes a null `archive_path`, `backup.yml`'s `photos` section gains `complete: false` and a
`missing_storage` list of `{slug, archive_path}` entries, and the archive README gains a "Missing photo
files" section naming every absent object. `photos.count` remains the number of files written. The
manifest paragraph of [universe_backup.md](features/universe_backup.md) now states this, and the
finding left [known_quirks.md](known_quirks.md).

**Verification.** A new case in `test/services/universe_backup/archive_test.rb` attaches a photo,
deletes the stored object through its service, and asserts that the archive still builds, no empty
file is written, the row keeps its `file_name` while `archive_path` is null, `photos.complete` is
false with the `{slug, archive_path}` entry, `photos.count` is zero, and the README names the path and
the photo. The file's existing photo case now also asserts `photos.complete: true` and an empty
`missing_storage` list. `test/services/universe_backup/archive_test.rb` — 11 runs, 102 assertions.
Full `bin/rails test` — 3618 runs, 22553 assertions, 0 failures, 0 errors, 13 skips (the pre-existing
skips). `bin/rubocop` on the three changed Ruby files — no offenses. `test/docs_test.rb` — 5 runs, 10
assertions (it also validates the changelog entry). Not run, and not applicable:
`bin/rails test:system` (the archive contents changed, but nothing browser-visible did),
`bun run check:js` (no JavaScript changed), `bin/brakeman --no-pager` (no request, view, or
authorization path changed), `bin/bundler-audit`, `bin/importmap audit`.

### Quirk: browser smoke tests failed intermittently in the full run (fixed)

**Then:** On 2026-11-12 a full `PARALLEL_WORKERS=1 bin/rails test:system` failed the dark-theme Map
and Settings cases and two Scene Element dropdown cases. The four passed when rerun together
serially; the theme assertions had seen light colors and the dropdown assertions had not found an
open menu. Simultaneous reruns also hit SQLite locks, so concurrent processes were not a valid
isolation check, and the cause was recorded as unverified.

**The theme half was a test reading the page it replaced.** A theme save is a real page load, not a
Turbo visit: the form opts out of Turbo because a Drive navigation replaces the body without the
root element's attributes, and the cookie is rendered onto `<html>` by the next server response.
Every failing theme read ran immediately after `click_button "Save theme"` and used a bare
`page.evaluate_script` or `getComputedStyle` call, neither of which retries. The click returns before
the new document exists, so the script answered for the old page, whose root element still carried
the previous theme. Reproduced on 2026-11-17 before any edit: `map_flow_test.rb` failed its first run
with `Expected: "dark"` / `Actual: "light"` on the line that read the attribute after the save.

**How it reads now.** `settings_theme_test.rb` has an `assert_theme(name)` helper around
`assert_selector "html[data-bs-theme='...']"`, and `map_flow_test.rb` uses the same selector
directly; both take `REFRESH_WAIT`. Capybara retries a selector across the navigation, which a bare
script cannot, and the assertion is the server's own answer rather than a paint read that could
precede it. The photo-field case now waits on the attribute instead of the "Theme set to Dark."
toast: the toast is removed four seconds after it connects, so a slow save could hide the very
confirmation a longer wait was waiting for.

**The dropdown half no longer exists.** The two failing cases opened a Scene Element's editor
through the row's action menu. On 2026-11-13 the visible **Edit** control replaced that menu item, so
those cases no longer click a dropdown at all; the only menu left on the page is Delete, which
`click_row_menu_action` already drives by waiting for `.dropdown-menu.show` with `MENU_WAIT`.
Bootstrap's data-api is a static import evaluated before the suite's Stimulus readiness signal
passes, so "the toggle was clicked before its listener existed" is not available here. The observed
shape — a click that opened nothing, passing on rerun — is the dropped-input environment flake this
file has recorded before, not a race a writer can reach. Retrying the toggle click inside the shared
helper was rejected: that would hide a genuinely broken menu, and no case still exercises the
removed path.

**Verification.** `test/system/map_flow_test.rb test/system/settings_theme_test.rb` — five consecutive
runs, 7 runs and 161 assertions each, 0 failures and 0 errors. `test/system/scene_elements_test.rb` —
five consecutive runs, 11 runs and 205 assertions each, 0 failures and 0 errors. Two consecutive full
`PARALLEL_WORKERS=1 bin/rails test:system` runs — 247 runs, 4,681 assertions, 0 failures, 0 errors, 0
skips (548s and 557s). `bin/rubocop` on the two changed test files — no offenses. `test/docs_test.rb` — the
changelog entry and this history file pass the length and structure checks. Not run, and not
applicable: `bin/rails test` beyond the docs test (only test files and documentation changed),
`bun run check:js` (no JavaScript changed), `bin/brakeman --no-pager`, `bin/bundler-audit`, and
`bin/importmap audit` (no request, view, authorization, dependency, or importmap pin changed).
