# Changelog

Universe Maker does not have release versions yet. This file is a date-based history of the
project instead, and it is the **short form**: one or two sentences per entry, **never a paragraph**,
naming the subject of the change. An entry over 60 words fails `test/docs_test.rb`. It records
application code, site/UI behavior, schema and data, tests, documentation, configuration, security,
and tooling.

The length is the point, not a matter of taste: this file is read to answer "when did this change,
and what was it?", and a paragraph answers a different question — why it was done that way — at the
cost of making every other entry harder to find. That reasoning has its own home.

The **long form** — the reasoning behind a change, the alternatives that were rejected, the
verification it went through, and the quirks and tech debt that have been resolved — lives in
[`docs/delivery_history.md`](docs/delivery_history.md). This project's earlier history, reconstructed
from the repository's Git history through 2026-09-25, moved there too. That file is a frozen
historical record and may disagree with the code today; this one is the index of what changed, when,
and under which label. Every entry here summarizes the matching entry in that file, so when a summary
is not enough, the history file is where the reasoning is. Its dated entries keep the older
`- **[label]**` prefix form, because a frozen record is not reformatted; the format rules below are
stated here and apply here.

Entries are grouped by calendar date in reverse chronological order; related changes from the same
day are consolidated into one entry. Inside a date, each label is its own `###` heading with that
label's entries as a plain list below it, so a label is named once per date instead of on every
line, and the groups appear in the legend order below. Inside one group the entries stay in reverse
chronological order. A blank line surrounds every heading, and one blank line separates one date
section from the next; no blank line appears between two entries of the same label. Dates without
recorded project changes are omitted.

Labels used below, in the order their groups appear:

- `added` — a new capability, model, workflow, or interface
- `changed` — behavior, architecture, data shape, or visual design was reworked
- `fixed` — a correctness, persistence, routing, or usability problem was resolved
- `security` — authentication, authorization, privacy, or data-integrity hardening
- `docs` — project knowledge, decisions, or contributor guidance changed
- `chore` — tests, fixtures, seed data, dependency, CI, or maintenance work
- `planned` — a documented future direction; not implemented in that entry

## 2026-12-15

### added

- **Scene archive and custom status labels.** Scenes gain a separate `archived` flag withheld from the printable manuscript and a Story-owned `SceneStatusLabel` vocabulary managed at `/scene_status_labels`, both returned and accepted by the Scene API and carried by backups.

### fixed

- **Taxonomy editor focus and errors.** Opening the tree's create/edit modal now moves focus to its first field, keeps focus already inside the editor, and replaces field messages on repeated rejections instead of stacking them.
- **New tag default colors.** The tag create modal starts from the table's `#d3d3d3` background and `#000000` foreground instead of opening with an unreadable black-on-black warning.
- **Backup snapshot consistency.** A Universe backup now reads its tables, joins, and projection in one read transaction and filters join rows to the dumped ids, so a concurrent write cannot produce an internal mismatch.
- **Grouping tag preservation.** The shared tag-id writers and the Scene tag writer now keep existing non-taggable grouping tag assignments when an editor submits only its taggable choices.

### docs

- **Row navigation review.** The name link, row-menu toggle, Details item, read-only name route, and taxonomy editor accessible names were checked with Chromium's accessibility tree and keyboard focus; item 100 leaves the backlog.
- **Scene status docs.** Scenes, exports, data model, backup, interchange, and filter docs describe archive and custom labels; the two related quirks leave `known_quirks.md` and item 54 leaves the backlog.

## 2026-12-14

### added

- **Timeline pan/zoom.** The Timeline now sits in a bounded viewport with drag and pinch panning, 80–160% zoom from toolbar, keyboard, and Ctrl/⌘ wheel, steady 40px nodes and markers, and SVG edges that stay aligned under the shared transform.

### docs

- **Timeline pan/zoom comparison.** A static prototype compares the current wrapped Timeline with a bounded pan/zoom viewport that keeps node and marker sizes steady, aligns SVG edges, and offers keyboard, touch, and toolbar paths, measured across small, crowded, and empty states at both widths.
- **Timeline pan/zoom acceptance.** The prototype records the owner's acceptance, and the events and conventions docs describe the built viewport; the item leaves the backlog.

## 2026-12-13

### added

- **Story word targets.** A Story carries an optional word target, and its page draws a progress bar from the existing `WordCounts` total instead of storing a second count.

### changed

- **Browser suite is manual.** `bin/rails test:system` no longer runs on every push: the CI `system-test` job runs only on a manual `workflow_dispatch`, and `bin/ci` keeps it as a commented step.
- **Account button states the session.** The top bar's account button now reads **Log in** for a guest and the signed-in reader's own name instead of **Account** in both states; a long name truncates at 8rem and the menu beneath it is unchanged.

### chore

- **Browser suite age reminder.** `SystemTestCadence` reads the last full browser run recorded in `docs/development.md`, and `bin/rails test` prints the elapsed days once that record is more than a week old.
- **Recorded browser run.** `docs/development.md` records the 2026-12-13 full browser run (259 tests, green, serial, 737.6 s).

### planned

- **Trope model review.** A backlog item opens a decision on whether the ten-entry code-owned catalogue and its Story and Scene annotations are the right shape for tropes, before any further trope work.

## 2026-12-08

### docs

- **Visual design section order.** Search-box and shell paragraphs that had drifted under the held-update notice in `docs/visual_design.md` moved back to their own sections; no wording changed.

### planned

- **Visual design critique.** A rendered review of the built Index direction added backlog items 118–130: Story overview layout, a copy budget, Scenes list columns, scope hue, navbar, type scale, tag chips, board cards, and the tools rail.
- **Backlog additions.** The three loose FUTURE WORK notes became items 114–116, and the matching Location chronology read joined them as item 117; both analytics reads are sliced into research, design, and implementation.

## 2026-12-03

### docs

- **Claude Code entry point.** A root `CLAUDE.md` imports `AGENTS.md` and adds only Claude-specific working notes on navigating the docs, verifying, and handing off.
- **Documentation-against-code review.** Eleven verified findings joined `docs/known_quirks.md`, including silent data loss in two modal editors, missing JSON guards on seven tag controllers, and stale living docs.
- **Review recommendations.** Thirteen items joined `docs/backlog.md`: trash and restore, API token issuance, account provisioning, direct-mode history, structured routes, invented calendars, and documentation index tests.

## 2026-11-24

### added

- **Analytics navigation.** The Appearance grid and Scene matrix now offer a **Jump to** control, a live readout of what is outside the frame, and a header row that stays below the navbar; both remain whole-Story reads with no filter.

### docs

- **Analytics navigation comparison.** A static prototype compares the Appearance grid and Scene matrix as they are with a jump control, a frozen header row, and a live scroll readout, at both widths and in both themes.

## 2026-11-23

### changed

- **Export scope labels.** The Export page marks each card **One story** or **Whole universe**, names the scope in its action, and lists what that output carries and leaves behind; the two long prose notes moved into those lists.

### docs

- **Export scope comparison.** A static prototype compares the Export page's two primary actions with per-card story/universe markers, scope-naming actions, and include/stays-behind lists, measured at both widths across the three printable scopes.

## 2026-11-20

### added

- **Scope switcher.** The top bar now states the current Universe and Story in one control that opens a dialog listing the universes the reader may open and the current universe's stories; below `lg` the workspace bar's **Switch** button opens the same dialog.

### changed

- **Phone workspace bar.** The bar now wraps as a row and keeps the translated scope context whole when the Menu, Switch, and Tools buttons do not leave it room.

### docs

- **Scope switcher documentation.** The navigation, visual-design, and development docs describe the one-control top bar, the dialog's access and current markers, and the phone placement; the scope-switching prototype records the owner's choice.

## 2026-11-19

### added

- **Collapsible tools rail.** At `xl` and above the right sidebar collapses to a 3rem icon strip from a control at its top, with labels kept for assistive technology and hover, a pending-count pill, and the choice remembered in the browser.
- **Scene neighbour rail.** Scene Details now opens and closes with previous/next links to the adjacent Scenes in narrative order, with named story boundaries and one-scene copy; the rail is read-only and never follows a filtered list.

### fixed

- **Draft indicator below `lg`.** The pending-work indicator now sits beside the collapsed navbar's toggler, so it is visible on the first paint at tablet and phone widths without opening the menu.
- **Long navbar scope names.** The `lg` bar now allows its search, link list, and scope items to shrink, and the scope name truncates within its `12rem` maximum, so a long Universe or Story name no longer widens the bar at 992px.

### docs

- **Scope switching comparison.** A static prototype compares the current two-step Universe/Story route with top-bar scope menus and one switcher dialog, in selected, no-story, and guest states at desktop and phone widths, with bar fit measured.
- **Workspace width decision.** The prototype records the owner's choice of the collapsible rail over the compact rail and the tools drawer below 1400, and item 82 leaves the backlog.
- **Prototype directory.** The four comparison prototypes now live in `docs/prototypes/`, and the visual-design guide, visual directions, backlog, and docs index use the new paths.
- **Workspace width comparison at common viewports.** The prototype now adds 1400, 1366, and 1024 px, reports the navigation rail's scrolling under long scope names and the workspace bar's height, and measures gains against the current width.
- **Workspace width comparison.** A static prototype compares the current rails with a compact rail, a collapsible rail, and a tools drawer below 1400, measured at the `lg`/`xl` boundaries and at 200% zoom; the backlog's 30rem rail figure is corrected to the built 27.25rem.

## 2026-11-18

### changed

- **Scene board order guidance.** The board's intro now says the card arrows move a scene across every column in the Story's narrative order while a section change only moves the card, and the card controls read **Narrative order** and **Change section only**.
- **Advanced filters disclosure across the list workspaces.** The Scenes, Characters, Items, Events, Relations, Ownerships, Canon, and Locations filters keep search and order in the first row and put the narrowing controls behind an **Advanced filters** disclosure that reports its active count while closed; a closed group still submits its fields.

### docs

- **Scene neighbour comparison.** A static prototype compares Scene Details without previous/next links against a narrative rail above the Elements, below the drafting contract, or both, with first/last/only boundaries and whole-story or filtered arrivals; no application view changed.
- **Scene filter layout comparison.** A static prototype compares the current Scenes filter with an always-visible search plus an **Advanced filters** disclosure, across both widths and every filter state; no application view changed.
- **Comparison prototypes in the guide.** A UI change with more than one reasonable shape now starts as a static current-vs-proposed page under `docs/`, with both states, themes, and widths measured before any view changes.

## 2026-11-17

### fixed

- **Coverage gate on partial runs.** The line/branch floors now apply only to a whole-suite run: a test file, directory, name filter, or exclude filter turns the gate off with a warning, so `CI=1 bin/rails test test/models/session_test.rb` no longer fails for low coverage; the finding leaves `known_quirks.md`.
- **Browser theme test race.** The Settings and Map theme cases now wait for the server-rendered `data-bs-theme` before reading a color or attribute, so a full-page theme save can no longer be answered by the page it replaces.
- **Browser dropdown test race.** The two Scene Element cases that failed on 2026-11-12 now use the visible Edit control instead of the row menu, and the remaining menu waits for Bootstrap to show it, so the intermittent finding leaves `known_quirks.md`.
- **Backup missing photo files.** A stored photo file that cannot be read no longer aborts the archive: the bytes are omitted, `backup.yml` and the archive README name them, and `photos.complete` is false; the finding leaves `known_quirks.md`.
- **Backup timestamp fractions.** The table dump now writes datetimes with all six sub-second digits, so a restored row reproduces its stored instant and `updated_at` version instead of losing the fraction; the finding leaves `known_quirks.md`.
- **Interchange moment chains.** An imported forward chain of relative `moment`s now resolves from its anchored end, a `before` span subtracts instead of adding, and a cycle without an anchor stays relation-only; the finding leaves `known_quirks.md`.

## 2026-11-15

### added

- **Narrative order chart view.** The comparison gains a URL-backed **Chart** view: every scene is a bar in both columns, one line joins it to itself, and pointing at or focusing a bar lifts that scene out of the dimmed field.

### changed

- **Appearance grid headers.** A scene column now shows only its narrative position pill; hovering or focusing it opens a body-only popover listing the section path level by level and the scene, and a cell's two marks stay side by side.
- **Story interchange chapters follow acts.** An imported chapter now names its Section from the README `full_title` and sits under a parent Section named by its `act` frontmatter, so the acts arrive as the chapter hierarchy instead of only as description text.

### fixed

- **Interchange export drafting contract.** A Scene's stored `drafting_contract` is now written as the closing `DRAFTING CONTRACT` comment the import reads, so the note no longer disappears from an exported source; the finding leaves `known_quirks.md`.
- **Interchange export prose.** A narration line beginning `## ` or Scene prose containing an HTML comment opener now refuses the archive and names the Scene and line, instead of downloading a source that would split the Element or drop the sentence; the finding leaves `known_quirks.md`.
- **Interchange export slugs.** A record whose slug another record already holds is exported with its kind appended and its stored references rewritten, and a Scene sharing its Story-wide address gets the same suffix, so a valid Universe no longer downloads an unimportable source.
- **Interchange Scene order.** Every exported Scene now carries its Story-wide narrative `position`, and the import numbers Scenes from it, so a Story that interleaves Sections or ungrouped Scenes round-trips in the same order.

### security

- **Interchange download limit.** The whole-Universe archive download is now five requests per five minutes per signed-in account or client address, so one client can no longer assemble an expanding public Universe on demand; the finding leaves `known_quirks.md`.
- **Interchange import symlinks.** The validator and the document reader now refuse any file or directory that resolves outside the source directory, so a nested symlink can no longer read server files or name the Universe, and the finding leaves `known_quirks.md`.
- **Private photo access.** A stored photo is now served by `PhotosController` under the Universe's read policy instead of an Active Storage bearer URL, and the framework's blob routes are unmounted; `Cache-Control: private, no-store` makes a revoked member's next fetch ask again.

### chore

- **Spanish-chrome matcher phrase boundary.** The English-chrome check now matches whole phrases, so the Spanish “se ha recordado” no longer reads as the English “a record”; the status case asserts Spanish again and the false finding leaves `known_quirks.md`.

## 2026-11-14

### changed

- **Scene board title links.** Board card titles now use the same link color at rest and hover underline as a row's name.
- **Taxonomy editing is modal-only.** Inline rename and inline create are gone; Add and Add child open the record editor, with the parent preset for a child, and Insert before/after is removed.
- **Details in row menus.** Every writer's row menu opens with **Details** to the record; the row name is the visible route for every access level.
- **List row name links.** Every flat list's and taxonomy tree's row name now opens its record.
- **Tags scope switch.** The Universe/Story selector is a URL-backed segmented control instead of a second tab strip, so only the taxonomy below it reads as tabs; the URLs and both languages are unchanged.
- **Index rollout: Members and platform forms.** The Members list is a row list with quiet access chips instead of a table, and the add-member, import, and universe-delete forms are a single panel rather than a card inside a card.
- **Index rollout: Story planning workspaces.** The Scenes filter joins the quiet `.list-filter` block, and the Sections workspace's **Move scene** submit is an outline button so the header's add action stays the page's only solid primary.
- **Index rollout: Universe record workspaces.** The Items, Events, Relations, Ownerships, Canon, Locations, and tag lists now use the quiet `.list-filter` block instead of a filter card, matching the Characters prototype.
- **Index prototype review.** Dark destructive text is re-tinted, the phone scope line wraps instead of clipping in Spanish, row actions reach a 40px touch target, and the Story structure card's kicker no longer repeats its heading.
- **Index prototype.** The workspace shell and the Story overview, empty overview, Characters list, Tags tree, Character details, Scene details, and Scene editor now render the Index palette, serif display type, 46px rows, and hairline fact rules in both themes.

### fixed

- **Stale Members browser test.** The grant-access system test waits for the Members row and scopes its access select there instead of querying the removed table.
- **Row Details icon.** The shared Details link and the collaborators History link are text-only, so same-tab navigation no longer wears the new-tab icon.

### docs

- **Index chosen.** The owner chose Index as the visual direction on 2026-11-14; ADR 0047 records the decision and the prototype stage is unblocked.
- **Visual directions exploration.** Three directions — Index, Ledger, and Folio — are presented with light and dark palettes, typography, density, contrast checks, tradeoffs, and a recommendation in `docs/visual_directions.md`, with a review prototype in `docs/prototypes/visual_directions_prototype.html`.

### chore

- **Photo file-button theme coverage.** A browser case reads the photo field's `::file-selector-button` fill and label contrast in both themes, so a file picker that keeps the light palette fails the suite.

### planned

- **Screen-reader review of row navigation.** Backlog item 100 records the focused assistive review of the name links, row menus, and taxonomy editor for much later.

## 2026-11-13

### added

- **Scene writing entry point.** Scene Details now opens with its Element list above the identity facts, and every row carries a visible **Edit** button beside its Move controls instead of hiding the editor in the row menu.
- **Element discard guard.** The Scene Element editor asks before dismissing changed prose, while an untouched editor still closes on Cancel.

### changed

- **Rendered-audit action hierarchy.** List filters are outline buttons behind one solid primary, Scene headers lead with their edit action, and the Story structure card is a quiet destination list instead of three equal outline buttons; an empty Story's header opens that starting-structure card.
- **Row density and focus ring.** Flat-list summaries are clamped to one line so Character and Scene rows share a height, and plain links and summaries draw the 2px primary focus ring instead of the browser's black outline.
- **Scene editor disclosures.** The Scene form keeps the title, description, status, and Section visible and folds tags, plots, in-world time, Events, point of view, and the drafting contract into state-reporting disclosure groups that open on error.
- **Element editor comfort.** The Content field is a tall, growing textarea rather than a five-row box, and the Element dialog is full-screen on phones.

### fixed

- **Draft-mode Element feedback.** A remembered Element save now lands on the page-level draft alert, so Scene Details says the prose went into the draft instead of looking unchanged.

### chore

- **Untracked database artifacts.** `.gitignore` now ignores `db/*.sqlite3` files so a stray database created there by an external tool stays out of `git status`; the application keeps its databases in `storage/`.

### docs

- **Rendered visual audit.** The running workspace was walked at 1440, 768, 390, and 720 CSS pixels in both themes and in Spanish, and its measured findings are recorded in `docs/delivery_history.md`; its three independent defects became backlog follow-ups and its hierarchy review a fix task.
- **Visual design brief.** The owner's aim is a denser reference atlas for a solo writer, with Novelcrafter, Wikipedia, and Wikidata as references, recorded with constraints and representative screens in `docs/visual_design_brief.md`.
- **Scene role vocabulary.** Closed the structured-roles idea after checking every stored role: 66 of 96 Scene links carry one, 65 are distinct, and none recurs across Scenes, so free-text roles stay the design.

## 2026-11-12

### changed

- **Story starting guide.** An empty Story now opens with a dismissible guide that names both ways to begin — a starting structure or a manually added Section and Scene — and states that a template and tags are optional.
- **Story overview action hierarchy.** The Story overview now has one context-aware primary action — **Open sections** for an empty Story and **Open scenes** once it has content — while the other destinations stay in the body cards.
- **Top-bar draft indicator.** Pending work now appears in the navbar as a **Draft** link with a count on every page, and the universe page states that count before an editing session starts instead of only during one.

### fixed

- **Scene links from universe profiles.** A `[[scene:slug]]` in a Universe file now imports when exactly one Story defines the scene, and is refused as ambiguous when two Stories share that address.
- **Draft-mode creation feedback.** A remembered change now lands on a page-level alert that names what was remembered and links to its draft, instead of relying on a four-second toast over a blank creation form.
- **Editor focus on close.** Closing a shared flat-list or taxonomy tree editor now returns focus to the control that opened it, or to the row's menu toggle, instead of leaving the reader on the page body.
- **Story header layout.** The Story overview's actions wrap inside the header at desktop and tablet widths instead of running into the right sidebar, and translated actions no longer widen the document.
- **Dark-theme outline buttons.** Outline button text, borders, hover, and pressed states now use the dark theme's re-tinted colors, so the Story header's controls meet the AA contrast targets.

### docs

- **Visual shell guidance.** Corrected the visual-design and manual-verification descriptions of the right sidebar to match its live Configuration, Collaboration, and Inspector sections, and added the Scene filter's Status control.
- **Project review.** Recorded verified security, backup, interchange, and test-suite findings, and corrected the affected operational documentation.
- **Visual baseline triage.** Closed the initial walkthrough and added separate backlog items for its findings and remaining validation.
- **Visual and task baseline.** Recorded a partial browser walkthrough, measured Story-header and dark-theme contrast issues, and identified the checks still needed.

### chore

- **Faction editor browser test.** The expected field list now includes the Background color and Foreground color controls the editor renders.

### planned

- **Visual design initiative.** Added a staged backlog plan for a design brief, browser audit, alternative directions, prototype, and approved rollout.
- **UI and UX review.** Added source-based design observations and numbered, independently reviewable improvement ideas to the backlog in a suggested order.

## 2026-11-11

### added

- **Story interchange download.** The Export page now offers the whole Universe as a `.tar.gz` of story-interchange Markdown files that the importer reads back, and the printable section now carries its own "About the export" notes.

## 2026-11-10

### added

- **Diagram Relations layer.** The Character network now draws a Relation between two Characters as a dashed line, colored by the pair's Relation tag, and keeps interaction solid and faction membership dotted.
- **Plot Scene assignments on import.** A Scene's optional `plot` frontmatter now assigns it to that Plot, and the Plots slice writes the join after every Scene exists.

### changed

- **Network view checkboxes.** The Network tab's two toggle buttons became three stacked checkboxes that all start checked, labelled **Show characters with no connections**, **Show relations between characters**, and **Show faction membership**.
- **Network line precedence.** A pair shows interaction over Relation over faction membership, except that interaction and Relation both draw and overlap; solid and dotted lines are now one neutral color.
- **Network legend.** Every entry in the diagram's legend now sits on its own line.
- **Character tags from frontmatter.** The interchange import turns a Character's `pronouns` and comma-separated `languages` into shared Universe Character Tags, skipping `TBD`, instead of reporting them as unknown keys.
- **Scene links and slugs.** The interchange accepts `[[scene:slug]]` story-wide and writes imported Scenes with the source's bare scene slug (no chapter prefix), so those links resolve.
- **Chapter README frontmatter.** The import now reads a chapter README's YAML frontmatter: `summary` fills the Section's new `short_summary`, the other keys become its description, and the body is ignored.
- **Section summary views.** The Sections tree shows `short_summary` as a row's second line, the details page shows it under the title, and the shared editor opens the wide scrollable dialog.
- **Section editor fields.** The Section form now edits `short_summary` and reads name, tags, parent, short summary, description, photo in that order.

### docs

- **Network documentation.** The Characters and Factions documents describe the dashed Relations layer, line precedence, neutral solid and dotted colors, and the three checkbox controls.

## 2026-11-09

### added

- **Drafting contract visibility.** Settings now has a browser-owned Drafting contract section that shows or hides the note on Scene Details and in the Scene editor, while the import still stores it.
- **Chapter tag on import.** A story-interchange run now creates one **Chapter** Section Tag per Story and labels every imported chapter Section with it.

### changed

- **Drafting contract rendering.** Scene Details renders the stored contract as Markdown on a bordered note surface instead of printing its source block verbatim.
- **Story sidebar reorganized.** Sections and Plots are standalone Story workspace entries, Narrative order, Appearances, and Scene matrix moved to a new Story analytics block, and the Scenes workspace keeps only the Scenes and Scene board tabs.
- **Locations workspace tabs.** Routes and Map left the Universe Bible sidebar and now open as the second and third tabs of the Locations workspace, beside the Locations tree.

## 2026-11-08

### added

- **Public front door.** A guest at `/` now sees a landing page introducing the continuity promise and the universe/story model, with public universes listed below; a signed-in reader still gets the plain chooser.
- **Scenes-per-character chart.** The Story overview now draws one bar per Character for the Scenes they appear in, using the existing participation union and the Story's whole Scene count as the scale, with a table equivalent.
- **Non-character dialogue speakers.** A Dialogue turn can now store no Character; the editor's "Non-character speaker" option puts the speaker tag at the start of the line, and the interchange import keeps a bare `@slug` line that way instead of dropping it.

### changed

- **Non-character speakers in the export.** The printable manuscript reads a non-character turn's `registry-clerk: …` tag as the speaker and prints the speech alone instead of the "Non-character speaker" label plus the tag.

### docs

- **Non-character speaker docs.** The Scenes, story-interchange, exports, and data-model documents describe the nullable `speaker_id` and the tag kept in the line.

## 2026-11-07

### added

- **Scene `moment` import.** The story-interchange validator reads the parseable scene `moment` field, and the import writes one Event per Scene with its datetime and any before/after/simultaneous relation, linking each Event to its Scene.
- **Scene form Events field.** The Scene editor links Events through a searchable multi-select, and a create-only "Create an event from this scene" checkbox saves a new Event named after the Scene and links it.

### docs

- **Scene and interchange docs for `moment`.** The story-interchange and Scenes documents now own the `moment` grammar, the Event-per-Scene import, and the editor's Event field.

## 2026-11-06

### added

- **Faction colors.** A Faction now has editable `bgcolor` and `fgcolor`, and the Character network paints its same-faction dotted links with the Faction's `bgcolor`.
- **Faction links on the Network.** The Network tab draws same-faction Characters as dotted links by default, switchable off in the options bar, without changing any interaction score.
- **Relation-tagged network lines.** A network edge takes the color of the pair's first tagged Relation, and the connections table repeats the tag badge so the color is not the only signal.
- **Network unconnected toggle.** The Network tab can include Characters with no recorded connection, drawn as dashed rings in a band below the graph through a URL-backed control, and summarizes the connected count against the Universe's Character total.
- **Character interaction network.** The Characters workspace's Network tab derives pairwise interaction from shared scenes, shared dialogue, and back-and-forth exchanges, drawing a force-directed SVG and a ranked table.

### changed

- **Stable Network toggles.** The Network tab's two view controls now hide and show layers in place with Stimulus, so nodes keep their positions; without JavaScript the links still navigate to the server-rendered alternative.
- **Network defaults and layout.** Unconnected Characters and faction links are on by default, every node shares one force layout with faction links as springs, and Characters with no interaction are no longer parked in a separate band.
- **Colored Relation tags in the list.** A Relation row renders its first tag as the tag's colored badge inside the endpoint sentence instead of as plain text.

## 2026-11-05

### added

- **Story interchange relationships.** A character file's `## Relationships` bullets become Relations, with a Relation tag created for every `type:` the source names and one relation per character pair.

### fixed

- **Wrapped scene dialogue.** A story interchange Scene dialogue turn now continues across physical lines until its closing quote, so a source that wraps spoken lines imports instead of failing validation.
- **Modal editor focus.** A field clicked while a record or taxonomy editor is still opening keeps focus, so a character select no longer closes instantly and commits an option the reader did not choose.

## 2026-11-03

### added

- **Collaborator share.** Each row on the admin-only Collaborators page also prints the person's whole-number percentage of the changes remembered in the universe, rounded so the displayed shares add up to 100.

### changed

- **Export page opens a new tab.** The printable manuscript opens in a new tab from the export options, which keeps the scope choice beside the document.
- **Hyphenated dialogue lines.** A manuscript dialogue turn prints as a hyphenated line with an italic speaker and a colon, instead of a speaker label above the speech.
- **Dialogue speakers removed.** A Dialogue's cast is now derived from its ordered turns, the block-level speaker roster and its join table are gone, and an empty Dialogue is valid.
- **Scene element editor order and labels.** The modal reads Title before Scene element type, hides Content for a Dialogue and the turn fields for a Narration, and is wider.
- **Dialogue turn rows.** A turn now reads as `speaker: line (delivery note)` with icon-only actions at the right edge, instead of wrapping across separate columns.

### fixed

- **Printable appendix references.** The bible appendix renders a record's Markdown profile with its headings demoted under the entry, and a `[[kind:slug]]` reference reads as the record's name with no link.
- **Add dialogue turn.** Adding a turn no longer closes the modal: a stored turn joins the open list, and a draft-based Universe appends a clearly badged pending row.

### docs

- **Scene dialogue documentation.** The Scene, data model, interchange, export, appearance, backup, and development documents describe turns as the Dialogue's whole cast.

## 2026-11-02

### added

- **Scene drafting contract.** A Scene has an optional `drafting_contract` note, shown on Scene Details, editable in the Scene editor, carried by the Scene API, and filled by a story interchange import from the scene file's closing `DRAFTING CONTRACT` comment.
- **Plot short summary.** A Plot has an optional `short_summary` shown as plain text in the Plots list, editable in its shared modal, and carried by the JSON API; the Plot details page gains an Edit plot control that opens that modal.
- **Item short summary.** An Item now has a one-line short summary shown as a plain-text list row and at the top of its Details page, and its search body and JSON API carry it.

### changed

- **Scene details layout.** The short description is hidden on Scene Details, the drafting contract closes the page below the Elements, and each Element row states a Narration's word count or a Dialogue's line count.
- **Scene element editor.** The modal is wider and hides the control the chosen kind does not use: Content for a Dialogue and the turn entry fields for a Narration.
- **Story interchange scenes.** The import now reads the source's `#` title and alternating `## Narration`/`## Dialog` blocks, writing one Element per block and a dialogue turn per `@[[character:slug]]` line; chapter and sequence come from the path, and `id` is the backlog item.
- **Story interchange plots.** Plot frontmatter now keeps only `name` and `slug`; `Short summary` writes the new column, and the identity block and every other section become one Markdown description.
- **Plot details prose.** The Plot details page renders its description as Markdown with section headings and record links, and the Plots list no longer prints the long description.
- **Item editor layout.** The Item modal is now wide and scrollable like the Faction one, and reads name, tags, photo, short summary, and description in that order.

### docs

- **Scene import documentation.** The interchange and Scene documents describe the narration/dialog blocks, dialogue speakers, path-based chapter and sequence, and the new drafting contract.
- **Plot documentation.** The interchange and Plot documents describe the summary/description split and the details-page editor control.

## 2026-11-01

### added

- **Canon details editor.** A writer's canon rule page carries an Edit control that opens the workspace modal, returns to the rule after a save, and re-renders that page when a save is refused.
- **Canon list filter.** The Canon list narrows by free text, canon type, and owner — one story or the universe-wide rules — and offers a reader-chosen order; a narrowed list says what emptied it and keeps the filter through a mutation.
- **Edit from a details page.** A writer's Character, Faction, Location, and Item pages carry an Edit control that opens the workspace's own editor modal in place; guests and read-only members see the page without it.
- **Location short summary.** A Location now has a one-line short summary, shown as a plain-text tree row and at the top of its Details page, and its wide editor reads name, parent, tags, photo, summary, description.

### changed

- **Faction editor layout.** The Faction modal now reads name, tags, photo, short summary, and description in that order.
- **Character editor layout.** The Character modal is now wide and scrollable like the Faction one, and reads name, aliases, pronouns, tags, factions, photo, short summary, and description in that order.
- **Canon details prose.** The rule statement and source passage render as Markdown on the details page, so paragraphs, lists, and `[[kind:slug]]` references read as written; list rows stay one plain line.
- **Canon list rows.** A rule's ledger id now leads its row, and its statement and source passage show as plain text with references named but not linked, matching the other flat lists.

- **Canon import items.** A canon item is read from its `- K16. What it is` header line and the text beneath it, written whole as the rule statement with the source passage left empty.

### fixed

- **Scene dialogue turn editor.** Add turn appends the saved line to the open modal instead of closing it, keeping the editor open for the next line; a remembered draft change still refreshes the page.
- **Scrollable modal footers.** A modal whose body and footer sit inside a server-rendered form now keeps its footer visible, because the form shrinks around the scrolling body instead of pushing the actions past the dialog.
- **Duplicated photo control.** A photo field that reconnects, such as on a restored Turbo snapshot, rebuilds its input, preview, and Remove box in place instead of showing a second one.
- **Canon error summary subject.** A rejected canon save no longer reads "this this canon rule" in English, because the shared sentence already supplies the "this".

### docs

- **Canon details documentation.** The canon document records the Markdown details prose and the Edit control that returns to the rule after a save.
- **Canon list documentation.** The canon and list-filter documents record the id-first row, the plain-text prose, and the narrow-by-text, type, owner, and order contract.

- **Details-page editor contract.** Conventions and the Character, Faction, Location, and Item documents state that a details page reuses its workspace editor rather than adding an edit route.

## 2026-10-31

### changed

- **Item profile simplified.** An Item keeps its name, tags, parent, children, and one Markdown description; the what-it-does, how-it-is-used, side-effects, origin, value, cannot, constraints, history, and jargon columns are gone.
- **Item import.** Every Item body section now writes the Markdown description, with `[[kind:slug]]` links kept as written; only the old frontmatter keys with no column are reported.
- **Location profile simplified.** A Location keeps its name, tags, parent, children, and one Markdown description; the sensory, layout, significance, history, and access columns are gone.
- **Location import.** Every Location body section now writes the Markdown description, with `[[kind:slug]]` links kept as written; only the old frontmatter keys with no column are reported.
- **Canon reference label.** A `[[rule:ID]]` or `[[canon:ID]]` still links its rule, but the link and the summary text now read as the ledger id (`K47`) rather than the rule's full name.
- **Summary references.** A Character or Faction summary may name a record with `[[kind:slug]]`: the details page links it, and a list row shows that record's name with no link instead of the raw brackets.
- **Location and item interchange source format.** Location and tech frontmatter now needs only `name` and `slug`; the moved fields live under `Information`, and an item's `Invented by` bullet still writes `origin`.
- **Import record notes.** The preview and a completed run now name what could not be imported beside each record, such as an unmapped section or an unlinked affiliation, instead of showing its subsection and word counts.
- **Faction interchange source format.** Faction frontmatter now needs only `name` and `slug`; `type`, `home`, `status`, and `backlog` live under `Information`, and `Mission` stays a description section when `Short summary` is present.
- **Import record list.** The preview and a completed run now list every record each slice writes, marking only the records that keep content the app cannot store with their subsection and word counts.
- **Section import from chapter README.** A chapter README's identity block becomes the Section description, and its `##` subsections are reported instead of dropped.
- **Import preview report.** The preview and a completed run list each partly written record once, with its subsection and word counts, instead of repeating every skipped heading and key.
- **Character import membership.** A Character import now turns each `[[faction:slug]]` in its `affiliation` frontmatter into the Faction membership; a bare institution name is reported instead of guessed into one.
- **Faction profile simplified.** A Faction keeps its name, tags, short summary, and one Markdown description; the mission, aims, structure, divisions, resources, would-never, and would-absolutely columns are gone.
- **Faction details list members.** The page renders the Markdown description, then the Characters affiliated with the Faction.

### chore

- **Demo item data.** Dark and Lord of the Rings items carry the simplified profile, with their old profile answers folded into description sections and a canon and Character link on the One Ring.
- **Demo location data.** Dark and Lord of the Rings locations carry the simplified profile, with their old profile answers folded into description sections and a canon and Character link in two of them.
- **Compose config mount test.** The deployment test now expects the `./config` bind mount the development service already uses.
- **Compose config mount.** The development service bind-mounts `config/`, so locale and other configuration changes need a container restart rather than an image rebuild.
- **Demo faction data.** Dark and Lord of the Rings factions carry the simplified profile, with their old profile answers folded into description sections.

## 2026-10-30

### added

- **Markdown character description.** A Character's details page renders `##` headings, bold, lists, tables, and safe links from its stored Markdown description.
- **Typed record links.** `[[character:slug]]`, `[[location:slug]]`, and the other typed reference forms become links to the named record; the interchange validator and import read the same forms.

### changed

- **Character interchange source format.** Character frontmatter now needs only `name`, `slug`, and `affiliation`; `Short summary` writes the summary, `Information` and the other sections write the description, and `[[canon:ID]]` is accepted beside `[[rule:ID]]`.
- **Character profile simplified.** A Character keeps its name, tags, factions, pronouns, aliases, short summary, and one Markdown description; the separate wants, needs, lies, contradictions, pressure, and never columns are gone.
- **Character knowledge records removed.** The `CharacterKnowledge` model, form, routes, demo records, and search/report surfaces are gone; knowledge prose lives in the description's `## Knowledge` section.
- **Character interchange mapping.** The `At a glance` section writes the summary and every other body section writes the description as written, so the body is no longer reported section by section.

### chore

- **Demo character data.** Dark and Lord of the Rings characters carry the simplified profile and move their old knowledge records into Markdown descriptions.

## 2026-10-29

### added

- **Canon rule identity.** A canon rule now has a required name and slug, an optional category, and an optional canon type, so the list, editor, details page, and search show a short title and the ledger's own grouping.
- **Permanent universe deletion.** The owner can erase a universe and every row it owns — Bible records, stories, scenes, pending drafts, photos, and soft-deleted content — from a dedicated danger-zone page.
- **Import run page.** A completed story-interchange import writes a `StoryInterchangeRun` in the same transaction and redirects to its page, which lists every source item the run reported instead of writing.
- **Section, Scene, and Element import.** The story-interchange import writes one Section per chapter directory, each Scene with its point of view, location, status, and position, and one Narration Element per prose paragraph, reporting timeline, branch, id, and depends_on.
- **Location, Item, Story, and Plot import.** The story-interchange import writes Locations and Items from their profile sections, a Story from each story directory's README heading, and Story-owned Plots with their description, reporting every section and key that has no column.
- **Character and Faction import.** The story-interchange import writes Characters and Factions from their frontmatter and mapped profile sections, resolves `[[slug]]` references to records the run writes, and reports every section, key, and reference it deliberately leaves behind.
- **Story interchange import.** A platform-admin page and the `story_interchange:import` task write a source into its named universe through a registry of record-type slices, starting with canon rules.
- **Universe backup archive.** An admin-only `.tar.gz` carries a lossless table dump, the stored photo files, and a readable story-interchange projection, with memberships and change history explicitly deferred.

### changed

- **Canon leading notes.** A leading amendment note stays in the rule's source passage but no longer becomes an untitled rule's name or statement.
- **Canon questions and text.** Open canon questions are imported as rules of type `open`, and the text cleaner also drops tables, strikethrough, heading markers, and bullet markers.
- **Canon rule identity constraints.** `slug` and `name` are now `NOT NULL` in the table, after the source was re-imported into the development universe.
- **Canon import text.** A canon item is read whole instead of only its opening line, so its statement is a complete first sentence and its source keeps the item's text; Markdown and source file paths are stripped, and a title's citation stays in the body.
- **Canon import identity.** The Canon slice writes each ledger item's lowercased id as its slug, its title as the name, its prefix as the canon type, and its area file as the category.
- **Canon rule display and search.** A rule is titled by its name instead of its statement, its statement and source are searched together, and its slug is assigned once so a rename does not re-address it.
- **Universe list rows.** The Universes index now uses the standard list-row layout instead of a table, so each row carries the name, visibility, contents, activity, a Details link, and the admin menu, which is no longer clipped by a scrolling table wrapper.
- **Universe backup join rows.** The dump builds its join-table query with Arel instead of quoted SQL interpolation, so Brakeman reports no SQL-injection warning and the row order is unchanged.
- **Story interchange README rule.** A `README.md` is documentation at every depth, so the import skips entity, plot, and chapter READMEs and ignores their example references, while still reading the universe name from `universe/README.md` and the story name from the story README.
- **Story interchange prose parsing.** A Scene's `##` title heading now names the record instead of hiding its prose, a chapter README supplies its Section's name, HTML comments are stripped, and a file directly under `universe/` with no slice is reported.

### fixed

- **Universe delete menu.** The action menus now open the permanent-delete confirmation page instead of soft-deleting in one click, and its submit button starts disabled until the typed name matches.
- **Import flash overflow.** The post-run flash no longer carries the full reported list, which overflowed the session cookie and answered a completed import with a 500.

### security

- **Owner-only universe purge.** Permanent deletion asks for a new `:owner` ability level, so administrators keep the soft delete but receive 403, and the server requires the universe name exactly as written.
- **Import safety.** Import asks for the platform flag, accepts only a folder name under `STORY_INTERCHANGE_IMPORT_ROOT`, requires a destructive confirmation, and refuses a target universe with open drafts or other members.
- **Universe backup access.** The backup page and download require Universe admin, the download is served no-store, and the archive states which sensitive tables it omits.

### docs

- **Canon open-question documentation.** Adds ADR 0046 for importing an open question as a rule of type `open`, and updates the ledger and canon documents to say so.
- **Canon import text documentation.** Records whole-item capture, the plain-prose cleaning rules, and the title citation that stays in the body in the interchange document.
- **Canon import documentation.** Records the ledger id, title, prefix, and area-file mapping in the interchange document, and the backup projection's one-file-per-category canon shape.
- **Canon rule identity documentation.** Adds ADR 0045, records the name, slug, category, and canon type in the canon, data-model, and conventions documents, and notes that ADR 0039's addressed-by-id choice is superseded in part.
- **Universe deletion documentation.** Adds the feature document and ADR 0044 for the owner-only purge, the typed-name confirmation, the association walk, and what survives it.
- **Interchange source structure.** The story-interchange document now describes README documentation at every depth, the universe-name heading, chapter README naming, Scene title headings, comment stripping, and the reported `universe/inspirations.md`.
- **Section and Scene import mapping.** Records chapter-to-Section naming, the frontmatter that becomes Scene fields, prose as Narration Elements, and why timeline, branch, depends_on, and Scene Tags stay reported.
- **Location, Item, Story, and Plot import mapping.** Records the grouped-answer split, the flat Location and Item hierarchy, `invented_by` becoming `origin`, and the Story-before-Plot slices in the interchange document.
- **Character and Faction import mapping.** Records the section-to-profile mapping, the reported sections and frontmatter keys, and why affiliation, knowledge, and Relations stay reported rather than written.
- **Story interchange import documentation.** Adds ADR 0043 and the import, safety, confirmation, slice-registry, and import-root rules to the interchange feature document.
- **Universe backup documentation.** Adds ADR 0042 and the feature document for the archive format, admin gate, deferred tables, and restore boundary, with links from export, navigation, and architecture.

### chore

- **Canon open-question and cleaning coverage.** The synthetic source now writes its open question instead of reporting it, covers tables, strikethrough, bullets, and leading notes, and uses an unmapped character section for the large-reported-list cookie case.
- **Canon import text coverage.** Adds multi-line capture, Markdown and file-path cleaning, and title-citation cases to the synthetic ledger tests.
- **Canon import coverage.** The synthetic ledger pins the parsed slug, name, canon type, category, dash separators, and untitled fallback, and the archive test pins the projection's canon files.
- **Canon rule fixtures and manifests.** The canon fixtures and both development manifests carry names, slugs, categories, and canon types, and the model tests cover slug derivation, stability, uniqueness, and type validation.
- **Permanent deletion tests.** Adds the purge graph walk, the owner/admin/guest request cases, the exact-name browser flow, and the CSRF case for the new HTML mutation.
- **Compose test volumes.** `DevelopmentComposeTest` now expects the read-only story-interchange source mount `compose.yaml` already declares.
- **Compose import source.** `docker compose` passes `STORY_INTERCHANGE_IMPORT_ROOT` and bind-mounts the host tree named by `STORY_INTERCHANGE_SOURCE_DIR` read-only at `/sources/tcs.git`, so the import page can list it.

## 2026-10-28

### added

- **Story interchange validator.** Reads a tcs-style universe and story tree, checking frontmatter, slugs, canon ids, scene numbering, and references and returning record counts without writing.
- **Scene writing status.** Scenes carry a fixed draft, revised, or final status, defaulting to draft, with a list badge, a details fact, and an editor field.
- **Story structure templates.** An empty Story in a direct universe can start from a code-owned three-act or Hero's Journey shape that creates named Sections and Scenes, never prose or Universe records.
- **Scene board controls.** Writers can move a Scene up or down and regroup it into another Section from its board card, posting the existing Scene actions and returning to the board.
- **Scene board.** Adds a read-only Story page with every Section as a column plus the ungrouped scenes, each card linking to Scene Details in narrative order.
- **Scene matrix.** Adds a read-only Story page with one row per Scene in narrative order and columns for section, tags, point of view, in-world time, linked events, element count, word count, and participant count.
- **Appearance grid.** Adds a read-only Story page with one row per Character and one column per Scene, drawing recorded presence and prose mentions as separate marks with an accessible table and print styles.
- **Prose mentions.** A read-time index matches Character names and aliases in Element bodies, lists unrecorded mentions on the Character page, links names on Scene Details, and marks them in the printable manuscript without recording presence.
- **Universe canon rules.** Adds a Canon Rule with a required statement, optional source passage, and an optional Story owner, plus its `/u/:slug/canon` workspace, details page, discussion thread, search kind, and demo data.
- **Canon rule development data.** Each demo universe carries one universe-wide rule and one story-owned rule, loaded after its Stories.

### changed

- **Final-only manuscript export.** The export page adds an unchecked **Final scenes only** option that narrows the printed Scenes without changing the content scope or narrative order.
- **Scope resolution prefers a record's own universe.** `UniverseScopeResolver.owner_association_for` reads `universe_id` before the owner associations, so an optional story reference cannot hide a universe-wide rule from a class-level check or a remembered create.

### docs

- **Story interchange contract.** Adds ADR 0041 and the feature document defining the universe and story layout, frontmatter, profile-section mapping, canon ledger, references, and validator.
- **Story-structure import backlog refreshed.** Updates the layout and import items to tcs's current `universe/` and `stories/<story>/` split, its per-area canon files, and its story-owned Plots directory.
- **Spanish draft-page fallback finding.** Records in known quirks the deferred untranslated “a record” observation from the status test.
- **Scene status documentation.** Records the fixed vocabulary, filter, badges, export choice, schema row, and validation, and narrows the backlog item to the archive and custom labels.
- **Story structure documentation.** Adds the Story structures feature document and ADR 0040, links them from Scenes and the docs index, refreshes the ADR index, and removes the delivered backlog item.
- **Scene board control documentation.** Records the card controls, the named board return destination, and the no-drag rule in Scenes and Visual design, and removes the delivered slice from the backlog.
- **Scene board documentation.** Adds the board section and route row to Scenes, the painted column rules to Visual design, and removes the delivered slice from the backlog.
- **Scene matrix documentation.** Adds the matrix section and route row to Scenes, the painted table rules to Visual design, and removes the delivered slice from the backlog.
- **Scene planning slices.** Splits the Scene planning board and matrix backlog note into three numbered slices — read-only matrix, read-only board, then reorder and regroup — so each lands separately.
- **Appearance grid documentation.** Adds the appearances feature document and links it from Scenes, the grid's visual rules, and the docs index.
- **Prose mention documentation.** Adds the mentions feature document and links it from Characters, Scenes, Export, and the visual pattern reference.
- **Canon rules decision and owners.** Records ADR 0039, the Canon feature document, the schema and validation rows, the Universe Bible entry, the search kind, and the refreshed mutation-controller counts.
- **Backlog canon item removed.** Canon rules are shipped, and the import item now points at the record it builds on.

### chore

- **Scene status coverage and demo data.** Adds statuses to the fixtures and both demo universes, plus model, filter, controller, API, manuscript, and export coverage.
- **Story structure coverage.** Adds catalogue, applier, controller, CSRF, and Spanish chrome tests for the new apply path.
- **Canon fixtures and contract rows.** Adds canon fixtures, model and request tests, the modal and draft contract rows, the Spanish page case, and the updated menu and summary counts.

## 2026-10-27

### added

- **Story book export.** Adds a Story-scoped Export page whose printable HTML manuscript assembles Sections and Scenes with prose, optional scene notes, and optional universe appendices, linked from the story sidebar.
- **Narrative order beside the Timeline.** Adds a signed-in, read-only Story tab that lists the Scene sequence beside the Timeline, labels each step, and reports a Scene whose own time falls outside its linked Event.
- **Ordered Scene-to-Event links.** A Scene now depicts any number of Events through its own Events tab, each link carrying an optional free-text role and its own order; the single `event_id` and its form selector are gone.

### changed

- **Narrative comparison with several linked Events.** A Scene is placed by the earliest linked Event the Timeline can place, and conflicts only when its own time is outside every claiming Event.
- **Scene API event links.** Scene JSON returns an ordered `events` array instead of `event_id`, and creating or updating a Scene no longer accepts a single `event_id`.

### chore

- **Universes system test counts.** Aligns the browser test's entity totals with the factions fixtures and the controller test, which already expected 15 and 5.
- **Settings limits test race.** Moves the save and flash assertions into request tests and keeps the browser case to the section's visibility and authorization, avoiding the auto-dismissing toast and parallel-suite click races.

### docs

- **Backlog triage of the loose notes.** Converts the five FUTURE WORK notes into numbered items 61–67, merges prose highlighting into the mention index, and splits the tcs importer into a layout, a reusable path, and record-type slices.
- **Competitor feature survey.** Adds twelve numbered backlog items drawn from Novelcrafter, PlotLens, Novilot, and Sudowrite, and removes the four "check site" notes they replaced.
- **Story book export documentation.** Adds the export feature document and records the sidebar entry, the three scopes, the assembly order, and the printable layout.
- **Scene-to-Event decision and owners.** Records ADR 0038 and updates Scenes, Events, data model, i18n, and the backlog for ordered Scene-to-Event links.

### planned

- **Narrative order beside the Timeline.** Records a proposed signed-in, read-only story tab that compares the Scene sequence with the Timeline and defines a conflict as one Scene's own time falling outside its linked Event.

## 2026-10-26

### added

- **Character pronouns and aliases.** Characters record optional pronouns and aliases in the modal, show them on the details page and in the API, and match both in list search.
- **Story and Section word counts.** Element Content and Dialogue turn lines now store a word count, and the Sections tree, a Section page, and the Story page state the total, with each Section rolling up its child Sections' prose.

### fixed

- **Story overview photo.** The Story overview renders the Story photo beside its structure card again, restoring the details-page photo rule the October dashboard redesign had dropped there.
- **Stale Story-page locale assertion.** The Spanish Story-page test now reads the shared-world sentence from the card the page actually renders instead of a removed `.col-md-7` selector.

### security

- **Linked-text query warning.** `ListFilter#narrowed_by_linked_text` passes each endpoint subquery as a query value, keeping the reader's text a bind in every branch, and an Ownership filter test proves the SQL contains none of it. Brakeman now reports no warnings.

### docs

- **Two accepted ADRs no longer cite retired finding numbers.** The stale pointers in ADR 0023 and ADR 0024 now name the behavior they meant and link the document that owns it.

### chore

- **Stale character-modal system assertions.** The draft and navigation browser tests now fill in the renamed "At a glance" field instead of the removed "Description" one.

## 2026-10-25

### added

- **Scene Tropes tab.** Scene tropes move out of the oversized editor stack into their own workspace tab, which lists only the references the scene carries and offers the catalogue through an add picker with context notes.
- **Dropping one remembered change.** Each change on a draft's page now has a confirmed drop control that removes it from a working draft, so one unreadable change no longer forces **Discard** of the whole draft.
- **Item profiles.** Adds nine optional prose answers covering function, use, side effects, origin, value, limits, constraints, history, and jargon, editable in the modal and shown on the details page with current and previous owners, searchable, filterable, and returned by the API.
- **Location presence.** The details page now answers who is at a place in the current Story, one row per Scene, naming factions, participants, and each person's role as the reason, all derived from Scene links with no new storage.
- **Location profiles.** Adds eighteen optional prose answers covering sensory detail, layout, significance, history, and control and access, editable in the tree modal and shown on the details page, searchable, filterable, and returned by the API.
- **Character profiles and knowledge records.** Replaces the Character description with structured profile fields, optional multi-Faction membership, and knowledge changes that capture when and from whom something was learned and whether it changes the Character's plan.
- **Faction-to-faction relationships.** Adds directed, universe-scoped Faction links with optional names, descriptions, dates, details pages, HTML edits, soft-delete cascades, searchable records, and connected Dark/LOTR examples.
- **Faction profiles and taxonomy.** Adds universe-scoped Factions, a `FactionTag` tree, searchable profiles and draft-aware JSON edits, with connected Dark/LOTR examples; Character membership and Faction relationships remain separate pending slices.
- **Development Compose onboarding.** Adds a separate development image and entrypoint, isolated persistent SQLite/upload storage, a loopback-only port, a CSS build, demo loading on first start, and an `/up` health check.
- **Universe Map diagram.** Adds a responsive, keyboard-accessible SVG of the Location hierarchy and directional Routes, laid out from live records without storing coordinates.
- **Universe Map foundation.** Adds a read-only, universe-scoped page for the Location hierarchy and directional Routes, with localized empty states and links to record details.
- **Universe Routes.** Adds directional paths between same-Universe Locations with optional free-form distance and travel time, plus list/details pages, draft-aware HTML and API mutations, search, sample data, and soft-delete cascades.

### changed

- **Searchable alphabetical trope picker.** The Scene Tropes editor sorts the catalogue by name and turns the select into a Tom Select control with a search field, so a growing catalogue stays browsable.
- **Scene trope assignments are independent draft records.** Adding, annotating, or removing one on the new tab is remembered as a `SceneTrope` change rather than a nested Scene payload; an older remembered nested payload still applies.
- **Compose reloads application code and rebuilds CSS on edits.** The development container mounts `app/` and `lib/`, runs Rails with development reloading, and starts the CSS watcher alongside the server.
- **Compose repeats the local demo sign-in on startup.** The generated password is stored with mode `0600` in the project volume and printed when the container starts, rather than being available only in first-load output.

### fixed

- **Spanish taxonomy and Item ownership copy.** Adds the missing taxonomy parent label and current/historical owner sentences so those locale pages render without missing-translation errors.

### security

- **October 2026 runtime and dependency security updates.** Moves the Rails runtime to Ruby 3.4.12 and the Bun build toolchain to 1.4.4, and updates `happy-dom` and `source-map-js` past their published advisories.

### docs

- **Per-change draft dropping is documented.** ADR 0036 owns the decision, and conventions, architecture, and data model state the control's status and access rules.
- **Location presence is documented.** `docs/features/locations.md` owns the Who is here rules, including the multi-Location Scene boundary, and `docs/features/scenes.md` links to it; the presence backlog item is complete.
- **Location profiles are documented.** Adds `docs/features/locations.md` as the owner of the profile answers and the Locations workspace.
- **A LOTR draft-based demo universe.** Adds a checked-in open draft with pending create, edit, and delete examples, while Dark remains direct; the backlog item is complete.
- **Container onboarding is verified.** The clean-storage Compose startup passed its image, CSS, migration, demo-data, persistence, and `/up` checks; the backlog item and matching finding are closed.
- **Compose credential persistence is documented.** The generated development password is stored only in the private volume and printed on container startup.
- **Container development guidance covers automatic source reloads.** Agents rebuild the image for changes outside the live-mounted paths, so ordinary app and CSS edits need no container rebuild.
- **The stale Collaboration and universe analysis backlog entry is removed.** Existing collaboration work is documented in its feature guidance, while specific analyzer ideas remain separately listed as future work.
- **Meetings use Events and Scene presence.** A gathering is represented by an Event and its linked Scenes; attendee and Location records stay on Scenes, with no separate Meeting model or page.
- **Map leaves the story-planning backlog.** The text foundation and derived SVG layout are complete; the Map feature document owns their current behavior.
- **Map E1 leaves the backlog.** The scoped text-and-list page is documented; the automatically derived graphical layout remains pending as E2.
- **Map work is split into two pending slices.** The derived, read-only view over Locations and Routes is decided; the backlog separates its scoped page foundation from the graphical layout.
- **A Brakeman ListFilter warning is deferred.** The weak-confidence SQL warning is recorded for separate verification, not changed as part of Routes.
- **Routes leave the story-planning backlog.** The feature spec records the combined path-and-measurement model; Map and Meetings remain pending.

### chore

- **Dark Character tags no longer stand in for factions.** Removes the **Factions** Character tag and its **Sic Mundus** and **Erit Lux** children, so faction membership comes only from the Faction model.
- **Development manifests can load remembered changes.** Extends the checked-in data loader to resolve draft targets, create scopes, and version stamps without storing database ids.

## 2026-10-24

### added

- **Contextual trope references.** Adds ten curated, sourced examples with original descriptions and manual Story/Scene annotations; Story changes now follow draft mode, and context notes avoid universal good/bad labels.
- **Story-owned Plot arcs.** Adds named through-lines assignable across Scenes and Sections, with a searchable workspace, details page, draft-aware mutations, and Dark/LOTR examples.
- **Turn-level dialogue editor.** Adds ordered turn display and add/edit/speaker/move controls to the Scene Elements modal, with direct and draft-aware refresh behavior, localized copy, and browser coverage (item 9, Slice A3).
- **Turn-level dialogue endpoints.** Adds scoped JSON create, edit, delete, and move mutations for Scene Dialogue Turns, with authorization, validation, format, and CSRF coverage (item 9, Slice A2).
- **Turn-level dialogue foundation.** Adds per-Element turns with scoped speakers, ordering, Dark/LOTR sample data, derived participation, and draft/position-repair support; block-level speaker rosters remain independent (item 9, Slice A1).

### docs

- **The pending backlog is triaged into numbered items.** Removes the delivered Scene point-of-view and character-presence ideas, records the two Story-overview failures and a no-assertion test from the full suite, and gives the remaining work stable numbers from 35.
- **Tropes leave the story-planning backlog.** ADR 0032 records the curated shared catalogue and contextual annotation decision; `docs/features/tropes.md` owns the live behavior.
- **Plot arcs leave the story-planning backlog.** ADR 0031 records the same-Story many-to-many decision; `docs/features/plots.md` owns its current behavior.
- **Turn-level dialogue leaves the story-planning backlog.** Slice A is complete; item 9 now lists only its pending Plot, Tropes, Routes, Map, Distances, and Meetings slices.
- **Unrelated full-suite failures are deferred for later triage.** The backlog records story/photo, localization, modal-contract, and client-string failures found while verifying A1.
- **Turn-level dialogue is split into three ordered subslices.** The backlog separates the data foundation, JSON mutations, and modal/browser workflow, and records existing workspace changes for later review.

## 2026-10-22

### added

- **Scene point of view.** A Scene may optionally name one same-Universe Character whose perspective presents it, shown on Scene Details and chosen on the edit form; blank means none. Adds the `pov_character_id` foreign key and same-Universe validation, the editor and details UI in both locales, tests, and connected Dark/LOTR data; POV structure leaves backlog item 9's unsettled list.

### changed

- **Universes index shows what each universe holds.** Each row now renders story and entity counts plus recent activity beside visibility, cached per universe so the list does not recount on every render; backlog item 7 leaves the backlog.

## 2026-10-21

### added

- **Story overview dashboard.** The Story show page becomes a compact working dashboard: story description, section count, section-tree preview, recently edited sections, quick "Add section" action, and Universe Bible links; backlog item 6 leaves the backlog.

### changed

- **Location tree nodes show parent context.** Each node shows `in %{parent}` beside its name so a reader can see where a location sits in the hierarchy at a glance; the parent is read from the hierarchy already in memory, with no extra query per row.
- **Item list rows show current and historical owners.** Each row renders who now holds the item and who held it before, derived from ownerships' open/closed `from_date`/`to_date` intervals; eager-loaded so the list does not issue one query per row.
- **Event list rows show the in-world date range and related events.** Each row renders the `start_datetime`–`end_datetime` window plus the before/after/simultaneous references as metadata, reusing `in_world_range` and `display_label`; no new source fields.
- **Character list rows show relation and ownership counts.** Each row renders derived relation and ownership count badges next to the name and tags, eager-loaded so the list does not issue one query per row.
- **Relation list rows render as a readable sentence.** A row now shows `Character one — Relation tag one → Character two` (the tag as the verb) with the in-world date range as metadata; relations without a tag fall back to `Character one → Character two`.

### docs

- **Backlog item 5 leaves the backlog.** All five slices shipped on 2026-10-21: relations sentence (30), character counts (31), event dates and related events (32), item owners (33), and location parent/child context (34).

- **Backlog item 5 sliced into five independently schedulable items.** Richer relationship and entity rows is now slices 30–34: relations sentence + date range, character relation/ownership counts, event date range + related events, item current/historical owners, and location parent/child context.

## 2026-10-20

### added

- **Per-token limits and token management on the API surface.** A token now carries its own mutation budget inside the universe's, `GET`s on the bearer-token surface are counted against the same per-token ceiling, and the new API Tokens page lists a reader's own tokens and revokes them (slice 4).

## 2026-10-19

### added

- **The API write surface for the HTML-only records.** Scenes (create, update, destroy, move, group), stories, relations, and ownerships now answer create, update, and destroy as JSON on the bearer-token surface, so an agent can create a Scene (slice 3).
- **The API read surface.** Stories, sections, scenes, locations, items, events, relations, ownerships, and every tag taxonomy answer `index` and `show` as JSON on the bearer-token surface, and `SceneElementsController` gains a `scene_id`-scoped index so Elements are readable through the API (slice 2).
- **API tokens and the JSON-only API surface.** A bearer-token credential (`api_tokens`, `api_token_universes`) resolves `Authorization: Bearer …` into `Current.user` and `Current.api_token`, narrows a request to the token's universes, and backs `Api::BaseController`; slice 1 proves it with characters index, show, and create/update/destroy as JSON.
- **A contextual inspector on the right utility sidebar.** It replaces the Analytics and AI placeholders with up to five rows of page-relevant details — a selected story's sections and scenes, and a selected record's relations and ownerships — and stays hidden when there is nothing useful to show.

## 2026-10-18

### added

- **Locations and all eight tag taxonomies can be filtered.** The filter area lives in the shared
  taxonomy tree, trees keep the order they were dragged in and offer no reader sort, and the header
  badge reads the narrowed count instead of the taxonomy total.
- **The Relations and Ownerships lists can be filtered.** Free text, the list's own tag, and a chosen
  order narrow both; the text reaches the names of the two records each one links rather than only
  the optional own name, and the Ownerships label's translated sentence is deliberately not
  searchable.
- **A Relations or Ownerships filter survives a re-render and a delete.** A rejected create or update
  re-renders the same narrowed list beside the error summary, and deleting from a narrowed list
  returns to it.

## 2026-10-16

### added

- **The Items and Events lists can be filtered.** Free text, a tag, an inclusive day range, and a
  chosen order narrow both lists, and the Events edit form's temporal-reference pickers follow the
  filter.
- **The Characters list can be narrowed and reordered.** Free text, a character tag, and a choice of
  order all travel in the URL; an order this list does not offer is ignored and reported.
- **A filtered list can be reordered without renumbering anything.** A chosen order is resolved against
  an allowlist and always ends with the same tiebreaker, and a sort selects nothing, so it neither
  empties a list nor hides the reader's pending rows.

### fixed

- **The Events filter form renders again.** A stray quote after the sort select kept the template
  from compiling.
- **A scene filter case no longer races the Turbo navigation behind it.** Waiting for the titles was
  not enough to know the clear had landed, so the next submit could arrive empty.

### docs

- **The Events list documents its own filter.** The Events list's filter rules now live beside the
  Timeline algorithm instead of only in the filter's code.

## 2026-10-15

### added

- **A list filter is now one contract rather than a per-workspace decision.** `ListFilter` and
  `FilteredListQuery` hold the narrowing, canonical-query, and reporting rules `SceneFilter` already
  used, and `docs/features/list_filters.md` owns them.

### changed

- **The nine story-scoped controllers no longer look their story up again.** One shared `set_story`
  callback assigns the story `set_current_story` already resolved, which also halves the story
  queries on every story-scoped page.

### fixed

- **The tag editor warns about a color pair it cannot read.** A `#rrggbb` pair under the WCAG AA
  4.5:1 that body text needs gets one sentence under the two color controls, naming the ratio and
  saying the tag still saves; this was the open list's tag-contrast footgun.

### security

- **A request now acts on the object it authorized.** `UniversesController` had been finding its
  universe a second time by slug, after the authorization answer, so a renamed slug that someone else
  had taken over turned the universe settings form into a write to a universe the writer holds no
  membership in.

### docs

- **The large-list filter backlog item is now five ordered slices.** Each names its workspaces, the
  open questions it has to settle, and what it must not rebuild, and the pending-row rule is decided
  once for all of them.
- **The contrast rule and its warning each have one home.** `visual_design.md` keeps the rule and links
  to the tag editor, which now states what the warning is and that it does not block a save.
- **"One resolution, one object" is written down in `architecture.md`,** with the controller rule in
  `conventions.md` and the closed finding in `delivery_history.md`.

### chore

- **The eleven demo tag records that failed contrast now carry a legible foreground.** Black became
  white on the seven dark backgrounds and white became black on the one light background, in
  `db/data/dark` and `db/data/lotr`, so the repository's own example data follows the rule
  `visual_design.md` states.
- **`SettingsLimitsTest` no longer races the toast it asserts on.** The limits save is a full page
  load answering with a flash the toast controller removes after four seconds, so Capybara's
  two-second wait could expire before the page carrying it had loaded.

## 2026-10-14

### planned

- **The external-tools API is now specified as four ordered slices in the backlog.** The credential,
  the read surface, the HTML-only writes, and the per-token limits, with the JSON mutations,
  authorization, and throttle already in place named as what they will reuse.

## 2026-10-13

### added

- **The costly and privileged mutations get their own ceilings.** A photo upload, a membership grant,
  and a discussion reply each spend a separate per-minute limit an admin sets on the universe form,
  inside the overall change budget rather than instead of it.

- **Creating a universe is now counted, and the number is the platform's.** `platform_settings` holds
  that ceiling and the platform settings page gains a Limits section, so the one mutation with no
  universe behind it is no longer the one write nothing counts.

### fixed

- **The browser suite's readiness guard was waiting for a class nothing ever sets.** `visit` now waits
  for Stimulus and Turbo to have started and every controller the page names to be connected.

- **A row's action menu can now be opened and used through one helper.** Every row-menu interaction in
  the browser suite goes through it, and it waits for the menu to be open before clicking the entry.

- **A click that starts a Turbo navigation is now awaited before the next command.** Three system
  cases read the page that was still on its way out, which is how **Review** could once land in the
  review queue instead of in the author's own draft.

### security

- **A new `users.platform_admin` flag guards the one setting that is not inside a universe.** It
  defaults to false, nothing in the interface sets it, and `Ability` answers it with a `:platform`
  level rather than borrowing a universe's `admin`.

### docs

- **The per-endpoint throttle decision is recorded as ADR 0029, and ADR 0028's deferred cost is
  marked resolved.** It fixes the sub-limit reading, the three universe groups, and why universe
  creation needed an owner of its own.

## 2026-10-12

### added

- **A universe's mutation limit is now the admin's to set from the universe form.** The field shows
  the stored budget rather than the number in force, and clearing it stores "no limit" instead of
  zero.

- **Every universe now has a mutation budget, and a new one is limited from creation.** An account
  gets 60 content mutations per minute in each universe, counted in the cache and refused past the
  budget; the limit is a column an admin sets, and `NULL` means unlimited.

### chore

- **The test environment's cache now counts instead of doing nothing.** That is what makes a rate limit
  observable in a request test, and it revealed that sign-in and password reset had been inert for the
  whole suite; both are tested now.

### docs

- **The mutation-budget decision is recorded as an ADR, and the finding it closes has left the open
  list.** The reasoning for counting by hand, for enforcing after authorization, and for the nullable
  column lives in ADR 0028.

## 2026-10-11

### fixed

- **A remembered create no longer appears in a story's lists when it belongs to another story.**
  Every story-scoped workspace now lists only the creates naming its own story, and the drafts page
  prints the story or scene a create would be written under, which closes that footgun.

- **A class-level check and a record check now come from one rule.** `Ability#define_rule` declares
  each access level once and derives both answers from it, which closes the recorded footgun where
  CanCan allowed any class its instance blocks were declared on.

### security

- **A model nested below a story, scene, or section can no longer lose its authorization checks and
  its mutation controls silently.** Every registered content model is now tested to resolve its
  universe for every persisted row, and `UniverseScopeResolver.records_in` raises a named
  `UnresolvableModel` for a model it cannot filter rather than querying a column that is not there.

- **A class-level authorization check is now answered from the database.** `Ability#can?` intercepts
  a class subject rather than letting CanCan match an instance block against it, and answers whether
  the request's authorized universe holds at least one record the user may act on; with no such
  universe the answer is `false`.

### docs

- **The remembered-create footgun has moved to the delivery history and `known_quirks.md` is
  renumbered.** The rule a pending row follows now lives in `conventions.md`.

- **The content-class registry is no longer an open footgun.** Registering a new model in
  `Ability::CONTENT_CLASS_NAMES` is a step ADR 0019 decided and the new-model checklist already
  requires, and the inverted registry test fails the build over a model nobody registered, so the
  finding moved to the delivery history and `known_quirks.md` is renumbered.

- **The registry and `RecordTarget` no longer describe a convention as the only guard.** The
  class-level check rule has one owner in `conventions.md`, the closed finding has moved to the
  delivery history, and `known_quirks.md` is renumbered.

### planned

- **Mutation throttling is planned as three slices, per universe and set by that universe's admins.**
  The open finding stays open until the first slice enforces a limit by default; see
  [backlog](docs/backlog.md).

## 2026-10-10

### changed

- **A start that finds an open draft says so.** Pressing **Start editing** where this author already has a
  draft open now reports the resume and how many remembered changes are waiting, rather than printing the
  same sentence a first start prints.

- **Both drafts pages say a draft is one draft at a time.** The workflow guide states that everything
  remembered goes onto one draft and that a second direction means applying or discarding what is waiting.

### fixed

- **A renamed story or scene no longer leaves its documents pointing at nothing.** The three levels
  a stored search path embeds a slug at — universe, story, scene — each queue their own bounded
  reindex now; this was quirk 57.

- **A rendered discussion message carries no block whitespace.** `DiscussionMessage#rendered_body` strips
  the newline Redcarpet leaves with the paragraph tags it adds, which had been failing the thread's own
  text assertion since markdown arrived; the method now has model-level coverage of its markdown, its
  paragraph breaks, and its HTML filtering.

- **One dead link in the delivery history.** The finding about discussion markdown pointed at ADR 0019 by
  a path that resolved to nothing, which is what `DocsTest` reports.

### docs

- **The DataFactor guidance points at findings that have already left.** Its two passes over
  `known_quirks.md` named five fixed security findings; they now name the open list and the documents
  that own the standing rules, with the residual owner actions left where they are still owed.

- **The open-quirks list is numbered from 1 and every footgun is a named finding.** The two audit
  findings and the eight contract-dependent footguns are now ten entries in one list, each labelled
  Medium or Footgun, and a number is a position that is reused when an entry leaves rather than an
  identity another document may cite.

- **Two open findings pointed at code that had moved.** The `HasColor` contrast footgun and the two
  `Ability` citations now name the lines holding the validation, the content-class registry, and the
  instance blocks.

- **The missing-fixture finding is one table now.** `docs/development.md` lists the fixture set as the
  directory actually holds it, and finding 37 and its backlog item describe memberships alone.

- **The missing-fixture finding names three tables, not five.** The two taxonomies have their fixture files
  now, so finding 37 and its backlog item describe the records and memberships slices that remain.

- **Finding 37 now carries its three slices.** The missing-fixture finding is split into the two
  taxonomies, the two records plus the `Character` in `universe_two`, and memberships, in the order
  they should be closed; the backlog item points at that order instead of restating it.

- **A draft is one line of work.** [ADR 0027](docs/adr/0027-a-draft-is-one-line-of-work.md) settles the
  product decision that finding 72 recorded without one: there is no branch, fork, or merge, and a second
  line of work is bought by closing the first.

- **The editing-session test pointed at a system test that does not exist.** It now names the browser
  journey that actually covers the control.

### chore

- **The unused PWA scaffold is gone.** `app/views/pwa/manifest.json.erb` and `service-worker.js` had no
  route, no layout link, and no service-worker registration, so nothing ever served them; this was
  quirk 50.

- **`UniverseTest`'s owner-has-no-row assertion is no longer vacuous.** With the fixture giving
  `user_one` a read membership in universe two, the test now proves the owner holds that row *there*
  before asserting they hold none in their own universe.

- **`universe_memberships.yml` joins the fixtures, which closes quirk 37.** The row is `user_one`
  holding a read membership in universe two, and the cross-scope membership case now reads it instead
  of building the row it refuses to reach; the guide states why it is deliberately not the pair the
  membership tests arrange.

- **`relations.yml` and `ownerships.yml` join the fixtures.** Each takes the shape the other content
  fixtures have, and `characters.yml` gains the universe-two record they point at across a scope
  boundary; it was the second slice of quirk 37.

- **`relation_tags.yml` and `ownership_tags.yml` join the fixtures.** Each takes the three-row shape the
  other universe-level taxonomies already have, and the relation tags index now arranges the empty taxonomy
  it asserts rather than inheriting one; it was the first slice of quirk 37.

## 2026-10-07

### changed

- **A pending badge says what the draft would write.** A badge on a record carrying more than one
  remembered change now names the fields an edit would write and how many changes are waiting, read
  once by `DraftPreview` beside the state it already showed; this was backlog item 26.

- **A pending row shows the tags and the photo its author submitted.** A remembered create resolves
  its tag list onto the record's own association and draws its photo, so it no longer appears in a
  list with less than was typed into it; this was quirk 69.

- **The three surfaces outside the list workspaces are decided.** A record's own details page carries
  the pending badge, a tag's list of the records carrying it includes the pending rows that carry that
  tag, and the search dropdown is left clean on purpose; this was backlog item 27.

### fixed

- **A Spanish drafts page prints no English attribute names.** The seven models the Scenes workspace
  owns, and the two photo writers, `position`, and every single submitted id the page prints, now have
  a label in both locale files; a foreign key is labelled by the association it points at. This was
  quirk 67.

- **A remembered presence link no longer crashes the drafts page.** `DraftsHelper#draft_record_kind`
  asked a model for `searchable?`, which the three Scene presence links deliberately do not define, so
  the draft's page and the sidebar pending panel raised on **every page of the universe**.

- **A search write the engine refuses after accepting it is no longer silent.** `Search::IndexRecordJob`
  and `Search::RemoveRecordJob` read the task a write answers with through the new
  `Search::TaskWaiter`, so a refused document logs its id and the engine's reason instead of only
  existing in the engine's own task log.

## 2026-10-10

### fixed

- **Discussion messages now render markdown.** The `DiscussionMessage#rendered_body` method now renders
  message body as sanitized HTML via Redcarpet, so markdown syntax like `**bold**`, `# heading`, and
  `- item` is rendered rather than appearing verbatim. This was quirk 74.

## 2026-10-06

### added

- **`bin/rails positions:normalize` and `positions:status` renumber and report on ordered sequences.**
  They are the path for a write that skipped the model — raw SQL, an import — and the check writes
  nothing and exits non-zero, so a skipped step is visible; `Hierarchical` now declares its scope
  column at class level so both agree with the model.

### fixed

- **`bin/rails test` no longer reads the developer's `.env`.** Loading a Kamal configuration in a
  test pulled the ignored file into the test process through Kamal's `dotenv` dependency, which made
  the data-loader test fail on roughly one run in three; the Kamal test now restores the environment
  and asserts it.
- **A positioned record that is destroyed, soft-deleted, or restored outside `PositionedResourceOrder`
  renumbers its own sequence.** The new `OrderedSequence` concern repairs every positioned model on
  those three moments, including the flat Scene and Scene Element sequences that had no callback at
  all; `SoftDeletable` grew the `soft_delete` and `restore` callbacks it never had.
- **No route advertises an action its controller lacks or a page it cannot render.** Sessions and
  passwords are restricted to their flows' actions, and the four modal-edited content models lost the
  template-less `new`/`edit` pages they advertised.
- **`User` validates the columns its schema declares `NOT NULL`.** A nameless or address-less record
  is a validation error rather than a `NotNullViolation` from `save!`.
- **A reversed interval is refused; an open one is not.** An Event, Relation, or Ownership whose end
  precedes its start no longer saves; a nil end still means an interval that is open or unknown.
- **A composite slug reads its tag segment in a defined order,** so equivalent records reach the same
  address whatever order their tags were supplied in.
- **Sign-out is covered in the browser by the control a reader clicks,** rather than by a scripted DOM
  click that worked around a test failure which does not occur.
- **The smoke script stops at a failed login and says why.** It asserted a `302`, which
  `SessionsController#create` returns on rejection as well as on success; it now asserts the redirect
  target and the signed session cookie.
- **The smoke script owns one temporary directory and removes the story it creates on every exit
  path**, and forces `RAILS_ENV=development` — no fixed `/tmp` names for two runs to collide on, no
  `Ctrl-C` that strands a story in the development database.

### docs

- **`known_quirks.md` holds only open findings again.** Four kinds of thing had drifted into it — logs of
  what had been fixed, three decisions an ADR already owns as a cost, two descriptions of the current
  system written as findings, and a preamble narrating delivered work; each moved to its owner.
- **Two known-quirk entries that were already fixed left the file.** Findings 39 and 62 still described
  the smoke script's environment handling and login check after both were fixed and recorded in the
  delivery history; a stale pointer to the long-removed finding 51 went with them.
- **`docs/development.md` names the fixtures that exist and the five that do not,** and
  `docs/README.md` no longer advertises an absent directory.
- **Every open known-quirk was re-verified against the tree, and four needed correcting.** Two claimed
  defects that were already fixed or never existed, one claimed no coverage gate where one exists, and
  one overstated how silent the search index jobs are.
- **Two stale quirks entries were checked against the tree and corrected.** Finding 23 claimed the legacy
  tag join tables lack database integrity constraints, which a migration had already fixed eight days
  earlier; the framework-routes footgun called Active Storage unused when it serves every record photo.
- **`docs/known_quirks.md` no longer claims the Scene mutation guards are a finding.** The unnumbered
  "Scenes are covered" paragraph was resolved-status prose already owned by `docs/features/scenes.md`
  and `docs/conventions.md`, so the file keeps only open findings again.

### added

- **`script/demo` runs the development data tasks with the password from `.env`.** `script/demo reset dark lotr` resets one universe and create-only loads the next, so a reset reuses the configured `UNIVERSE_MAKER_DEV_PASSWORD` instead of generating a new one; the value is read from the file and never printed or passed on a command line.

## 2026-10-05

### added

- **Owners and admins can see who has changed a universe.** The sidebar's **Collaborators** entry lists
  everybody who has applied or discarded a draft here with the number of changes they remembered, and
  each row leads to that person's history — the universe's change history narrowed to one author.
- **A universe has a change history.** Owners and admins open every closed draft in the universe grouped
  by the day it closed, each change drawn as the same row a draft's own page shows. A discarded draft is
  listed too, and says that nothing was written.
- **A page says so when another reader's write changes what it would show.** A signed websocket stream
  per universe, per thread, and per reader publishes a refresh rather than content, so the page is
  re-read in the reader's own session and language.
- **A live update is held while the page holds unsent work.** A half-typed reply, a reviewer's notes, or
  an open editor are not discarded: the update waits and a floating notice offers it.
- **A reply in a discussion notifies the people already in the thread.** A fourth notification kind goes
  to everybody else who posted there and can still read the universe, and links at the thread.
- **In-app notifications for the review workflow.** A `notifications` table records a submission handed
  over and each decision, a bell in the top bar shows what is unread, and `/notifications` lists it.
- **The reviewer's queue is reachable from the workspace.** The right sidebar's Collaboration group gains a
  **Review requests** entry for owners and admins, whose uncached figure counts submissions still waiting
  rather than what the queue holds, so a decision lowers it on the page it redirects to.
- **An author can submit a draft for review.** In `github` mode the draft page's primary control becomes a
  form with an optional message instead of **Apply changes**, and the mode is refused on the actions too.
- **The author reads where their submission stands.** The newest submission's status, moment, their own
  message and the reviewer's notes are printed on the draft's own page.
- **Discarding a submitted draft withdraws the submission** in the same transaction, with a fourth status
  that carries no reviewer because nobody reviewed it.

### changed

- **Pending changes lists pending work only.** The drafts list is scoped to the open statuses, so an
  applied or discarded draft is no longer a row there; its own page still says what became of it.
- **The Collaboration sidebar group no longer offers Conflicts, Branches, or Forks.** Three
  `aria-disabled` entries with no model and no product decision behind them are gone; Collaborators is
  held for the page that will replace it.
- **The test environment's cable adapter is `async` rather than `test`,** so a browser test can observe
  a real delivery instead of only a recorded broadcast.
- **`User#universes` and `Universe#members` answer with the owner in them.** Both were membership-only
  associations and the owner of a universe is deliberately not a membership row, so both omitted the
  universe's founder. That finding has left the open-quirks list.
- **A draft that is with a reviewer refuses new changes.** A change arriving while the submission is
  pending is refused in words, in each workspace's own response shape, instead of joining the draft under
  the reviewer. Finding 70 has left the open-quirks list.
- **A reviewer can leave a note with an approval.** The approve control is now a form with an optional note
  for the author, stored as nothing when the box is empty and carried through the conflict question an
  approval is asked before it is written. A rejection's notes stay required.
- **A page that draws a draft no longer costs a query per remembered change.** `DraftChanges::Reader`
  resolves a whole collection of changes in one query per record class and one per tag class, and the
  draft's page, a reviewer's page, the conflict page and the sidebar's pending panel all read through
  it. Finding 66 has left the open-quirks list.
- **A remembered create no longer asks for a record it does not have.** Resolving one was
  `WHERE id IS NULL`, on every row of every page that draws a draft.

### fixed

- **Signing in no longer logs its own form fields as unpermitted parameters.** `SessionsController#create`
  read the two credentials with `params.permit` on the top-level params, so `authenticity_token` and
  `commit` were named as unpermitted on every attempt; it reads them by name with `params.expect` now.

### docs

- **Reading top-level params is no longer left to `params.permit`.** The conventions state why a bare
  permit list names a form's own fields, and why several bare keys are destructured rather than
  permitted together.

- **The collaboration polish phase leaves the backlog with nothing pending.** Its three slices are
  delivered and the decisions it deferred are open findings, not an unfinished item.
- **The collaboration item's deliberate deferrals are now open findings.** Per-record conflict
  detection, a draft's linearity, in-app-only notification, plain-text discussion messages, and
  asynchronous explicit application each reach a reader today, so each is recorded as a verified open
  quirk rather than as a decision nobody has made.
- **Two ADRs record the notification and live-update decisions.** A notification is a stored sentence
  with no foreign key and one recipient rule per kind; a live update is a signed refresh, never
  rendered content.
- **`discussion_reply` is now named in the data model's two notification entries**, which still listed
  the three review kinds and would have read as the whole set.
- **Finding 68 is settled: a pending row stays badged as it is and is never withheld.** A remembered
  create the apply may refuse keeps its **Draft** badge, whose title says nothing about it has been
  checked; predicting the applier or validating a half-built record is refused. What any pending badge
  carries beyond its state stays in the backlog.

## 2026-10-04

### added

- **A reviewer can approve or reject a submitted draft.** The queue and each submission are new
  owner-and-admin pages; approving runs the author's own apply through the applier, and rejecting hands
  the draft back with the required notes. Both decisions go through the shared apply concern.
- **A draft can be submitted for review.** `review_requests` stores one author's request that somebody
  else apply a draft, and `Draft#submit!` creates it and moves the draft to `submitted` together. A
  rejection has to say why; only one review per draft is in flight. See
  [ADR 0019](docs/adr/0019-collaboration-foundations.md).
- **A closed draft keeps its history.** The drafts list and the draft's own page now say when it stopped
  being actionable and what its apply wrote, refused, or left alone.
- **Each remembered change says what became of it** once an apply has decided, beside the values it
  carried. See [ADR 0024](docs/adr/0024-an-applies-outcome-is-stored-and-a-closed-draft-stays-inspectable.md).
- **The whole `wikipedia` journey is covered end to end.** A request test and a browser test walk start
  editing, a remembered create, edit, and deletion, the pending rows in the lists, one apply, and the live
  records, with conflict resolution reachable on the way there.
- **Both drafts pages now say how the workflow works**, in three steps, where a draft can exist at all.
- **A pending row with nothing to be called by is titled by the type it would create** instead of printing a
  placeholder id or no subject, and its badge says that nothing about it has been checked until you apply.
- **A conflicting apply opens a resolution page instead of reporting its conflicts.** Each row names the record and type, what you want and what theirs means, and offers **Apply theirs** / **Apply mine**; "mine" on a deleted record restores it and applies your edit.
- **`DraftApplier` honors those answers.** "Theirs" discards the change, "mine" writes it over the current values, and the returned summary counts which changes were answered and how.
- **`DraftConflictDetector` reports whether each remembered change can still be written.** It names the two
  conflicts — a record that moved and a record somebody has deleted — separately from a change that is
  already gone and one whose record does not resolve, and it carries the record's current state.
- **A remembered create shows in the list it would have joined, badged Draft; a remembered edit and a
  remembered delete badge the record that is still there.** All nine list workspaces carry it, and a row is
  never rewritten to match its badge. See [ADR 0023](docs/adr/0023-pending-changes-are-read-from-the-draft-and-drawn-as-badges.md).
- **The right sidebar's Collaboration group leads with a panel of the reader's pending changes**, above the
  Pending changes link. It is bounded, and it renders at zero as well as at any count.
- **`DraftPreview` reads one reader's open draft** and answers what is waiting, what is waiting on a record,
  and what the draft would have created. A pending record is an unsaved instance of the model.

### changed

- **`DraftApplier` asks the detector instead of repeating the version comparison**, and its skip reasons are
  named: an update onto a soft-deleted record is now reported as `deleted` rather than as `missing`, and a
  delete of an already-deleted record as `gone`. `RecordTarget.find_including_deleted` and
  `RecordTarget.soft_deleted?` are the one reader of that question.
- **A list whose only content is a remembered create no longer says it is empty.** Every workspace's
  empty-state guard counts pending rows, including the taxonomy tree's.
- **A remembered Scene that names a section is no longer listed as ungrouped**, and a filtered Scenes list
  stays filtered: a record that does not exist cannot answer a question about one that does.
- **The pending-change count is one sentence in `drafts.pending.count`**, read by the universe page's
  control and the sidebar panel alike, replacing `drafts.editing.pending_changes`. Both read the same
  `DraftPreview`, so the button and the panel cannot disagree and the page no longer looks the draft up twice.

### docs

- **Phase 3's conflict resolution left the backlog, and finding 63 left the open-quirks list with it.**
  `conventions.md` and `architecture.md` describe the drafts' third page, ADR 0021 is annotated, and what
  the phase did not settle stays where it lives: findings 64/68, the badge decision as a backlog item, and
  two stale ADR pointers deferred to FUTURE WORK.
- **The draft system's completed phase left the backlog**, and three open decisions about it joined it:
  what a pending badge says beyond its state, what a pending record shows outside the list workspaces,
  and the missing draft-based development universe. Two stale slice-number citations inside the still-open
  phase entries now name the stage by what it added.
- **ADR 0023** states why the draft is the query rather than a join into each list, why a pending record is
  an unsaved model, and why a row is never rewritten to match its badge.
- **Finding 66** now covers the sidebar panel, which pays the same per-change record lookup on every page of
  a universe; the remembered-create footgun covers the lists as well as the drafts page.
- **Finding 68 records that a remembered create is not validated, so a list can show a pending row the
  universe would have refused** — verified: an Event with no title and no dates answers 202 and lists as
  "Event #", where the direct path answers 422. **Finding 69** records that a pending row carries no tags
  and no photo.

### fixed

- **A draft the applier cannot read no longer answers 404.** An unregistered record type or a value the
  model has no writer for is refused in words, naming the change, with nothing written and the draft still
  open. On an author's apply and on a reviewer's approval alike.
- **A remembered change whose record has moved is no longer reported once and then closed with its draft**
  (former finding 63): the resolution page asks first, so the author chooses instead of retyping — "mine"
  writes their values, "theirs" drops them, and a conflict left unanswered still reports rather than writes.
- **CI caps Rails request tests at two workers and serializes browser tests, eliminating SQLite lock contention; artifact uploads run
  on Node 24, and the CSS watcher no longer pulls the vulnerable `braces` dependency graph.**
- **The taxonomy tree no longer restores its empty state over a remembered create.** The client-side check
  learned about the new read-only pending row, matching the server's suppression.

## 2026-10-03

### added

- **The universe page has a Start editing / Stop editing control and a pending-change count.**
  `DraftEditingController` is a POST/DELETE singleton at `/u/:universe_slug/editing`, rendered only where
  it is enforced. See [ADR 0022](docs/adr/0022-an-editing-session-claims-the-browser-and-one-draft-stays-open.md).
- **A draft has a page: `/u/:universe_slug/drafts` lists your own drafts and `DraftsController` shows,
  applies, and discards them.** The right sidebar carries a **Pending changes** entry wherever a draft
  can exist. See [ADR 0021](docs/adr/0021-applying-a-draft-through-the-live-mutation-path.md).
- **Applying a draft writes through the live mutation path.** `DraftApplier` routes an ordered collection
  through `PositionedResourceOrder` and the rest through the model, deciding which from the model's own
  columns; a change whose record has moved is reported rather than written, and the draft closes either way.
- **A mutation in a non-direct universe is remembered instead of written.** `DraftMutation` is called from
  every mutation controller and stores the change in the author's open draft; all twenty answer it in their
  own response flow, and a Scene's move, grouping, and a Scene Element's move are intercepted too.
  See [ADR 0020](docs/adr/0020-remembering-mutations-instead-of-writing-them.md).
- **`drafts` and `draft_changes` store one author's remembered changes for a universe.** The
  remembered attributes live in `payload` and the version in `base_version`, which only
  `DraftChange.capture_base_version` may fill so the stamp is always a comparable string.
- **A remembered change is append-only.** `draft_changes` carries `created_at` and no `updated_at`,
  and updating one raises rather than letting a payload drift away from the version it was captured
  against.

### changed

- **Which column places a record in its scope has one answer.**
  `UniverseScopeResolver.owner_association_for` names it from the model's own columns, read by the
  remembering path, the applier, and a draft's page alike.
- **The right sidebar's Collaboration group leads with a live entry.** **Pending changes** points at
  the reader's own drafts, rendered only where a draft can exist.
- **A discussion message says who wrote it and when.** The author and a localized moment share one
  line above the body, with the exact instant kept in a `<time datetime>`; a blank author falls back
  to `shared.detail_fact.blank` instead of an empty span.
- **An empty thread has two empty states.** A writer is invited to start the conversation, while a
  guest and a read-only member are only told what will appear there, matching the split every list
  already makes.

### fixed

- **Two tabs can no longer open two drafts for one author.** `drafts` gained a partial unique index over
  the open statuses, and `Draft.open_for!` re-reads the winner's row on a lost race.
- **A draft-based universe no longer collects changes no page can show.** A remembered change can now
  be listed, applied, or discarded, so a mode change is no longer a state its editors cannot get out of.
- **A taxonomy tree costs one query for its rows, whatever its depth.** Every tree page loads its
  whole hierarchy once and a new `HierarchyIndex` answers roots and children in memory, carrying each
  node's tags and photo with it.
- **`TimelineLayout` no longer walks the graph once per candidate edge.** Three pairwise date passes
  stay, and the cycle test now runs only where a contradiction can actually arrive.
- **A row menu no longer reads the membership table once per row.** The universe ability helpers
  remember their answer per universe for one render, so a list page's cost stops following its row
  count; `Universe#access_level_for` still reads the table on every call.
- **The Members list loads its users with its memberships, and the Events list loads each event's
  three temporal references**, so a relation-only event's label is no longer a query per row.
- **`test/models/discussion_test.rb` no longer counts the `discussions` table.** `fixtures :all`
  never cleans a table it has no fixture file for, so one stray thread left in the test database
  failed a cascade that was working; the test now names the thread and messages that must be gone.
- **The thread page renders in Spanish.** `activesupport` ships no `es.yml`, so `time.formats.short`
  and the month and weekday names it reaches for were missing and raised
  `I18n::MissingTranslationData`; they are translated beside the other Rails-subset keys.

### docs

- **An entry is a summary, not a paragraph.** `AGENTS.md` and this file's preamble now state the
  length rule with emphasis: one or two sentences naming the subject, with the reasoning in
  [`docs/delivery_history.md`](docs/delivery_history.md). The 27 entries that had grown into
  paragraphs were reduced to the same bound, with nothing dropped.
- **A label is a heading, not a prefix.** Each date section now carries one `###` heading per
  label with that label's entries as a plain list below it, instead of repeating `- **[label]**` on
  every entry. No entry was added, removed, or reworded.
- **The draft system's open limits are recorded as findings.** A reported conflict has to be retyped, an
  apply's outcome is lost, two tabs can open two drafts, a draft's page costs a query per row, and a
  Spanish reader sees English attribute names for the Scene-owned models.
- **A draft has no development manifest, and the reason is that one is not expressible.** A change's
  version stamp is a moment rather than a reference, and a `Draft` has no slug a manifest could name.

### chore

- **Query counting moved into one shared test helper**, with an optional SQL pattern so a page test
  counts its own subject instead of everything the layout issues.
- `test/docs_test.rb` now fails when a `CHANGELOG.md` entry runs past 60 words, so a paragraph
  fails the suite instead of being skimmed.

## 2026-10-02

### added

- **Every record has a discussion page.** A **Discuss** control on a details page opens or creates the record's thread, and a reply posts to the thread's own action. The thread is guest-readable and append-only; only the composer differs between readers, so a guest and a read-only member see the same messages. A `GET` never creates a thread.
- **`Searchable#search_url` is public.** It was a search detail; the thread page's back link and the details controls now use it, so a details page, a back link, and a stored search document cannot drift apart. A Scene presence link answers with its Scene's page.
- **Every record can carry a discussion.** `discussions` holds one thread per `record_type`/`record_id` pair and `discussion_messages` holds the replies; the polymorphic pair carries no foreign key and is resolved only through `RecordTarget`, which rejects a type outside the content registry as a field error. `HasDiscussion` is in all 21 content and tag models except `Photo`.
- **A universe has a collaboration mode.** `universes.collaboration_mode` is a `NOT NULL` string defaulting to `direct`, with `wikipedia` and `github`, and it is the first slice of the collaboration system. `Universe` owns the value list and the `direct?`/`wikipedia?`/`github?`/`draft_based?` predicates, an unrecognized stored value counts as draft-based, and the admin-level universe form is where it is set.
- **A version stamp for a remembered change.** `VersionStamp` captures a record's version as a fixed-format UTC string and compares stamps as strings, because the collaboration plan's `base_version` string was never equal to the `Time` it was compared against and every stored change would have been a conflict. An unknown base counts as moved on purpose.
- **Structured runtime logging.** Every completed request writes one JSON `request` event (`request_id`, method, filtered path, status, format, controller, action, duration) and every reported exception a JSON `error` event, beside the human-readable lines Rails already writes. Both are allowlists: no client IP, cookie, session, parameter, or account is emitted.
- **Optional error tracking.** Setting `ERROR_TRACKING_DSN` to an https URL forwards unhandled errors to a collector as redacted JSON through `Net::HTTP`, with **no dependency added**; without the variable nothing is initialized and no request leaves the process, a malformed value fails the boot, and a collector that is down costs one log line.
- **Request id as the correlation key.** The request id now appears in the structured event, in the `request_id` log tag every line of the request already carries, and in the `X-Request-Id` response header, and it is published into `Rails.error`'s execution context so an error raised anywhere in a request is reported with the request that raised it.

### fixed

- **The demo-data registry can name a model that has no slug.** A registry definition may declare `identifier_field:`, which is how a discussion thread is referenced by its title. Deriving that field from the model's columns instead made the identifier depend on a schema that `db:demo:reset`'s preflight deliberately runs without, so the checked-in manifests passed `db:demo:check` and failed the reset.
- **The content-registry test no longer passes by not looking.** `test/models/ability_test.rb` reads `ApplicationRecord.descendants`, and Zeitwerk loads a model only once something names it — so a model this worker had not touched was missing and reported as one that "no longer exists". Every name the test reasons about is now loaded first.
- **The production image builds again.** `assets:precompile` boots the production environment, which refuses to start without `APP_HOST`, `MAILER_FROM`, and `SMTP_ADDRESS`, so `docker build` failed. Those three names are now build arguments with reserved `.invalid` defaults, scoped to that one step.
- **An unknown optional reference id is now a 422 field error instead of a 500.** A `parent_id`, `before_event_id`, `after_event_id`, or `simultaneous_event_id` naming nothing used to answer with a foreign-key exception and no error summary; three model validations now put a message on the attribute that carried the id. This closes known quirk 19.

### security

- **A polymorphic record reference now resolves only through a registry-gated resolver.** `RecordTarget` matches `record_type` against `Ability::CONTENT_CLASS_NAMES` before constantizing it, requires the record to belong to the authorized universe, and refuses every bad reference as one indistinguishable 404 rather than a permission oracle. It hands back instances only; the content rules are CanCan instance blocks.
- **Development credentials are no longer literals in tracked files.** `db/data/*/users.yml` name the account only; the loader takes the password from `UNIVERSE_MAKER_DEV_PASSWORD` or generates one for the load and prints the exact `export` line, and a manifest that states one is rejected. A value-free `.env.example` names the variable. This closes known quirk 53.
- **`bun.lock` no longer resolves a vulnerable `brace-expansion`.** The newly added `bun audit` check found 5.0.9 behind `nodemon > minimatch`, with two high and one moderate denial-of-service advisory; `bun audit fix` moved it to 5.0.12, still inside every dependent's range and without touching `package.json`. This closes known quirk 34.

### docs

- Two documentation corrections came with ADR 0019: `known_quirks.md` claimed the new-model workflow does not require registry registration, and ADR 0017 and ADR 0018 were missing from the ADR index.
- `data_model.md` now carries the collaboration-mode column and its validation and links the decision to [ADR 0019](docs/adr/0019-collaboration-foundations.md), which already owned it; the ADR was not rewritten to match the code.
- **ADR 0019 settles the collaboration foundations before the feature is built.** It records the collaboration-mode column, `RecordTarget` as the one answer to which record a polymorphic reference names, the content registry inverted so an unregistered model fails the suite, the discussion thread as a fourth page shape, and `updated_at` as the version stamp.
- The DataFactor guidance now says what is still pending. Its logging and observability section is marked delivered and points at the contract it produced, its shared-helper-duplication section records both halves of that work package and why each extraction was made, and `known_quirks.md` no longer lists delivered work as open. This closes known quirk 63.
- The serialized editor contracts are stated where the helpers are documented: `conventions.md` says a descriptor *is* the editor's definition and names the nested-record, datetime, and Scene participation helpers with the tests that hold them, and `features/tags.md` records the derived taxonomy copy.
- The pinned toolchain versions now have one home in `docs/development.md`: a table of every place the Ruby and Bun versions are named, what each pin is and why, and what a bump has to move. `data_factor_guidance.md` §6 is marked delivered with the reasoning, and the backlog item behind this work is closed.
- The JavaScript dependency contract is stated where the commands are: what `bun audit` and `bin/importmap audit` each cover, and how to keep a vendored asset, its manifest entry, and `bun.lock` synchronized.
- `architecture.md` records the runtime logging and observability contract — the two structured events, the request id as the correlation key, the error collector's authentication/cardinality/retention/privacy rules, and the deliberate absence of a metrics endpoint. The backlog item that asked for all of it is closed.
- The development credential contract now has one home in `db/data/README.md`: how the loader resolves the password, why two universes loaded separately get different ones, and why `.env.example` is documentation rather than configuration the app reads.
- Two verified findings are recorded in `known_quirks.md` for later: the smoke script's login check accepts any `302`, which a rejected sign-in also returns, and the DataFactor guidance still lists observability and credential hygiene as pending work after both were delivered.

### chore

- **The tag workspace's copy is derived from its type name.** The two hand-maintained metadata tables of five I18n keys each are now built from the taxonomy type lists through one suffix table, so a taxonomy can no longer be listed without all five keys. Output is byte-identical.
- **The two hierarchical editors are one editor, and the in-world datetime has one serializer.** `location_taxonomy_fields` and `section_taxonomy_fields` delegate to a shared builder, and six copies of the `datetime-local` formatting expression became one named method — the one that had already drifted once, silently, in the shape that rewrote a stored second. Output is byte-identical.
- **The Scene participation surfaces answer two questions in one place.** The Characters, Items, and Locations tabs, the Dialogue speaker picker, and the "Appears in Scenes" section each spelled out the same blank-role sentence and the same name/id pairs; those moved to two shared helpers, with a new test holding all four surfaces.
- **The shared editor's serialized contracts are now pinned.** New helper tests hold each `*_fields_json` key set, all eight taxonomies' editor descriptors against their own tables' columns, the tag-workspace metadata derivations, and the parent selector's blank option and depth indentation; the modal contract test reads each rendered editor back out of the page. No application code changed.
- **The toolchain pins are real pins now.** `foreman` is a bundled dependency instead of an unpinned `gem install` in `bin/dev`, the Docker base image is pinned to its OCI **index digest**, Bun is installed from a SHA-256-verified release archive, and every GitHub Action is pinned to a commit SHA. This closes known quirk 38.
- A new test asserts that every Ruby and Bun version in the repository agrees and that each pin still has its shape — a `sha256` digest on the image, a SHA with a version comment on every action, nothing installed by `bin/dev` — so a version bump that misses one place fails the suite.
- CI's `scan_js` job now runs `bun audit` beside `bin/importmap audit`. The importmap audit only ever saw the packages `config/importmap.rb` names; nothing inspected the dependency graph below them, and Dependabot has no Bun security updates to cover that gap.
- `config/vendored_javascript.yml` and a new test prove what Importmap Audit cannot: that every file in `vendor/javascript/` is the release `bun.lock` locks. The pin's version comment, the resolved version, and the `package.json` range must be one version, and the committed bytes must be identical to the copy Bun extracted from the integrity-checked tarball.
- **The production image no longer carries test or build artifacts.** It excludes the `development` and `test` bundle groups and drops `node_modules` after precompiling, and the `production-boot` job now inspects the built image for both as well as for the `node_modules`-derived stylesheet, Bootstrap bundle, and icon font. This closes known quirk 35.
- Dependabot gained the `bun` ecosystem — `npm` does not reliably rewrite a Bun lockfile, which would fail the frozen install on every update PR — and a `docker` ecosystem for the image's base version.
- `config/deploy.yml` is validated on every test run through Kamal's own loader, which is the safe way to check a deployment file that `bin/kamal config` cannot print in shared CI. A mistyped key fails the suite rather than a deploy.
- `bin/brakeman` no longer passes `--ensure-latest`, so the security scan runs again: that flag made Brakeman exit before scanning whenever a newer version was published, which silently disabled the scan locally and in CI. It now reports 0 errors and 0 warnings across 79 checks with the pinned version.
- `GET /up` now has a regression test: the health check is pinned in the test environment as well as in CI's production boot job, so the one route no other test would notice losing is covered.

## 2026-10-01

### added

- `popover_controller.js`, so an explanation can be attached to a control that is not otherwise interactive, with its title and content rendered by the server rather than written in JavaScript.
- A **Start page** preference: a sign-in with nothing to return to lands on the universe and story the reader was last working in, on by default, and `/settings` has a third section for it because it is navigation state rather than display state.
- The remembered destination is a signed browser cookie bound to the account that wrote it, and is re-resolved and re-authorized on every read, so a stale value answers the universes list instead of a dead or forbidden page.
- The `dark` development universe now holds **three stories** — `netflix-dark`, `netflix-darker`, and `bethesda-dark` — sharing one set of Characters, Locations, Items, and Events while each declares its own Sections, Section Tags, Scene Tags, and scene sequence, so the login → universe → story flow and a multi-story universe can be exercised by hand.
- A browser test for the login → universe → story flow with several stories present, and loader coverage that the shared universe records and the story-scoped records stay separate.

### changed

- Every workspace with a tab strip now states what it holds in a sentence **below** the strip and above the list, not in the page header, so the header states only what identifies the page. Characters, Relations, Locations, Events, Items, Ownerships, the Timeline, and every taxonomy tree are on the new `shared/_content_intro`; the copy itself is unchanged.
- A taxonomy tag's identity card separates information from settings: the **description** takes the card's whole width, and the **scope** and **colour** are one quiet `label: value` line at its bottom. What a scope means moved behind that line's info button, so it is no longer read by every visitor.
- The **Timeline is the second tab of the Event workspace** rather than a sidebar entry of its own. The sidebar keeps one Events link, current across both tabs; the route and its URL are unchanged.
- The universe page is a single column: the story list card sits above the Universe Bible card, and each one spans the full page width instead of sharing a row.

### fixed

- `db:demo:reset` and `db:restart` now rebuild the development database only: the drop and the create go through Active Record's per-configuration `drop`/`create` instead of `drop_current`/`create_current`, which widened to the test environment in development and emptied `storage/test.sqlite3` along with it. The scope is stated in `Development::DatabaseReset.db_configs`, and the reset no longer depends on a second database existing for its connection lifecycle.
- `db:demo:reset` and `db:restart` rebuild through `Development::DatabaseReset`, which gives each phase its own connection lifecycle: `db:drop` unlinked the SQLite file while the process still held a connection to it, so the reset reported success and left no database at all whenever the second, test database was not also created.
- That reset now runs the migration files instead of loading `db/schema.rb`, so amending a shipped migration takes effect on a fresh database — known quirk 55 — and it verifies the rebuilt database from the file before reporting success.
- The `migrations-from-zero` CI job now actually migrates from zero: it creates `schema_migrations` before `db:migrate` so the migration files execute instead of `db/schema.rb` being loaded, and a guard step fails the job if a `schema_sha1` was recorded. It previously reported all 36 migrations `up` while comparing the schema dump against itself.

### security

- A GitHub fine-grained personal access token was pasted into `docs/backlog.md` by mistake and committed in `af2fcde`. The text is redacted; the owner reports it as read-only against a public repository, so this was a hygiene failure rather than a disclosure, and revoking it is a cheap precaution. No other secret-shaped string was found in the tracked tree.
- **Sessions now end on a lifetime and are bound to the user agent.** A new `expires_at` is the absolute deadline and a new `last_used_at` drives an idle timeout; the cookie expires with the deadline, a refused session is destroyed, `PurgeExpiredSessionsJob` clears dead rows, and `ApplicationCable::Connection` applies the same checks the request path does.
- A session is bound to the **user agent** that created it and deliberately **not** to the IP address, because an address identifies a network rather than a person and mobile, VPN, and office/home switching all change it legitimately.

### docs

- The backlog item asking for measured test coverage and a CI gate is closed, and `development.md` records the local command, the exclusions, the thresholds, and what a line percentage does not prove.
- `known_quirks.md` records what the coverage measurement found and, equally, what a low number does not mean: `database_reset.rb` reads low because its test runs the reset in its own process, `search/client.rb` is verified out of band against a real engine, and `universe_authorization.rb`'s guest branches are unreachable while every controller still runs `require_authentication` first.
- The backlog item asking for the demo reset to stay inside the development database is closed, and `development.md` now records the reset's scope there and why it no longer depends on a second database for its connection lifecycle.
- The backlog question of whether to define a `code_style.md` is closed as **NEVER**: `.rubocop.yml`, `biome.json`, and `docs/conventions.md` already own Ruby, JavaScript, and code-pattern rules, and a fourth document would duplicate them.
- `development.md` records why the reset owns its connection lifecycle and why it migrates rather than loading the schema dump, and corrects the sections that described both as broken; known quirk 36 records what CI's `migrations-from-zero` job did and now does.
- `features/settings.md` documents the three preferences and why the start page is not Appearance; `architecture.md` and `data_model.md` record the remembered destination and the session columns; ADR 0017 and ADR 0018 state the decisions.
- Quirk 12 leaves `known_quirks.md` for the history file, and quirk 58 records a **pre-existing** system-test failure: Capybara's synthetic click misses controls inside the `position: fixed-top` navbar, which is why `authentication_test.rb`'s sign-out case has been failing before any of this work.

### chore

- **Test coverage is measured and gated.** SimpleCov runs from `test/coverage_helper.rb` with branch coverage, and CI fails below 90% line / 75% branch against a measured 94.59% / 80.99% baseline. The gate applies only to a whole-suite run; reports live in the already-ignored `tmp/`, and the HTML is uploaded from CI as the `coverage` artifact.
- A `production-boot` CI job builds the production image and requires `GET /up` to answer `200`, so a Dockerfile, asset-pipeline, or production-environment change that only breaks at boot fails in CI rather than on the server. Only throwaway values are used. This closes the boot half of known quirk 36; Kamal configuration and mailer delivery remain unverified.
- Coverage's `merge_subprocesses` is on because `parallelize(workers:)` forks one process per worker and a forked worker's coverage never reaches the parent without it — the report otherwise read a few percent with nothing to explain it.
- Coverage found three behaviours with no test at all, each now covered by asserting what it does rather than by padding: the **websocket connection**'s session rules, the **search jobs**' handling of an engine that accepts a write and refuses it later, and both of `Search::ReindexUniverseJob`'s cases.
- The tag side of the tags DSL is `has_many_tagged`, not the misspelled `has_many_tagd`: the method, all eight tag models that declare it, and the five documents that name it are corrected. The duplicated fragment left in the same method's comment went with it.
- `test/services/development/database_reset_test.rb` runs the real reset in its own process against a database of its own and reads the rebuilt file straight from `sqlite_master`, so a reset that rebuilds nothing, omits a migration, or loads the schema dump fails instead of passing.
- That test also runs `db:demo:reset` with a development, test, and production database beside each other and no `DATABASE_URL` or `SKIP_TEST_DATABASE` — the shape in which the old scope reached the test database — and fails unless the test and production files keep their contents.
- The Dark manifests give **Bartosz** a Character record; the "Jonas meets Bartosz" Event already named him, and the two new stories need him to speak.

## 2026-09-30

### changed

- Every model's own validation message is a key, which was the last English a Spanish page could show.
- The four Stimulus controllers read their strings from the server, which finishes the internationalization work.
- The last three untranslated views are translated, and the search surface's own labels with them.
- A record's label and a search document's title are now two different things, and the reason is written down.
- The **Scene workspace** now renders in Spanish: the story-scoped `scenes/*` list and filter, Scene Details and its Element editor, the shared `new`/`edit` form, the Characters/Items/Locations tabs, both story taxonomies, the Sections workspace's ungrouped block, and a universe record's "Appears in scenes" section — 21 of the 100 ERB views, plus the controllers, helpers, and model labels they read.
- The **Universe Bible workspaces** now render in Spanish as well: `characters/*`, `locations/*`, `events/*`, `items/*`, `relations/*`, `ownerships/*`, the six universe-level `*_tags` indexes and their `show` pages, the modal editors those lists open, and the flash confirmations of the two workspaces that use the HTML redirect flow.
- The modal editors' field labels are translated where they are **produced**, not where they are printed.
- The residual duplication the heading-ownership test cannot see is removed — the same fact stated under two different headings, which is the case a heading test structurally cannot catch.
- The `db/data` guidance in `development.md` and `conventions.md` were a third and fourth statement of the same rules.
- `docs/development.md`'s "Scene delivery (complete)" no longer narrates what each delivery slice added.
- The documentation is reorganized around **one fact, one home**, and each feature now has a single document that owns its rules.
- `data_model.md` now keeps only the schema — tables, columns, indexes, constraints, the taxonomy matrix, soft delete, slugs, positions — and its Scene section is reduced to the two migration facts, with the behavior narrative left to the documents that own it.

### fixed

- `has_many_tags.rb`'s "include child tags" query no longer splices table and column names into a SQL string, so `bin/brakeman` reports no warnings and CI's `scan_ruby` job passes again. The join is built by Arel now, which also closes the backlog item that named the warning.
- The `migrations-from-zero` CI job runs `db:drop`, `db:create`, and `db:migrate` as three separate processes; as one command, `db:drop` unlinked the SQLite file while the connection still pointed at it, so the migration wrote to the deleted inode and the next process found no schema.
- The client-side i18n test no longer leaves its own four-key string table installed for the files that run after it, so `bun run test:js` passes whichever order Bun discovers the test files in.
- The search dropdown's shortfall message is a plural now, so one character says "character" — the sentence used to be assembled in the controller, where no locale could choose a different form.
- The **Relations and Ownerships rows** built their delete confirmation's record name as an English frame — `relation_name = "#{relation.character1.name} and #{relation.character2.name}"` — which the Universe Bible slice translated around but not in.
- A **dismiss control clicked while a modal is still fading in is no longer dropped**, in both shared editors.
- A **Relation or Ownership can now be named**, and a stored in-world time survives an edit.
- The **Event editor** no longer offers the event being edited as one of its own `Happens before` / `Happens after` / `Same time as` references.
- Deleting a **Character, Item, or Location** now says what it deletes.
- Two translation defects on the same code path: a determiner a language agrees in gender cannot be derived from an interpolated noun, and a model-level `errors.add` message is chrome too — `Scene`'s five messages were still English literals.
- Three Spanish sentences this surface exposed were ungrammatical in **both** languages, and both fixes are the same rule.
- `config/locales/es.yml` was missing `errors.messages.required`, which Rails defines in English only, so a Spanish page rejecting a **missing** `belongs_to` raised `I18n::MissingTranslationData` while its other messages rendered. The key is added and the parity test's Rails-key check now covers it.
- A `blank:` state that cannot be reached is a translation nothing renders, and it is worse than a missing one because a reviewer cannot tell it apart from a real state.
- `TaggedRecordCounts` counted soft-deleted records, so a taxonomy's `(N characters)` pill kept a deleted record. Its grouped query is raw SQL, where the element model's `default_scope` does not apply, so the subquery now filters `deleted_at` alongside `universe_id`/`story_id`.
- `SectionsController` and `LocationsController` had no format guard, so an HTML request committed the record and only then answered `406`. Both now include `RequiresJsonMutationFormat` on create/update/destroy, matching the eight controllers that already had it.
- `config/locales/es.yml` carried **two** `errors:` blocks, and a repeated mapping key is not an error to Psych: the later value silently replaces the earlier one.
- The translation parity test decided which keys the application owns by **namespace**, exempting all of `errors`, so the two keys this app owns beside Rails' own were never compared between the two locale files. Ownership is now decided **per key**, read from the framework' own locale files rather than a hardcoded list.
- `docs/adr/README.md` did not mention `docs/features/`, so the eight feature documents were unreachable from the ADR index that 16 of 17 ADRs link to.
- ADR 0014 (global search) was the only one of seventeen with no `## Related documentation` section, although `adr/README.md` and `0000-template.md` both require it; its cross-references lived in a header line instead. It now has the standard section and points at `features/search.md` as the search subsystem's home.
- The Scene editor's workspace tabs were documented as two live links and two `aria-disabled` placeholders in three places, long after Items and Locations shipped.
- `docs/architecture.md` cited "former quirk #18" for the sidebar count cache, but quirk 18 in `docs/delivery_history.md` is about mutation failures in editors; the sidebar-count finding is a separate, differently named heading.
- `docs/conventions.md` said `HasManyTags` enforces the shared universe or story scope "for all seven content/tag pairs".
- `docs/data_model.md` listed `db/data/star_wars/` as an existing universe directory alongside `dark` and `lotr`; only those two exist. `docs/development.md` still shows it, and is left as it is, because there it is explicitly annotated `# future universe data`.
- Removed two dead links to `docs/schema.txt`, a file that does not exist, from `docs/data_model.md` and `docs/README.md`. The ownership graph and the per-table reference in `docs/data_model.md` already cover what that link promised.
- `docs/conventions.md` carried its own errata in the body and a stale delivery promise about the Scene slices, long shipped. The Event taxonomy is now stated as current fact and the delivery sentence is gone.

### docs

- `docs/development.md` records why the CI migration commands must be separate processes, and that Bun runs every client-side test file in one process with shared module state.
- **The changelog was too detailed to be readable, and the fix was to split it in two rather than to trim it.**
- `docs/features/i18n.md` records the decision this slice settled: a search document's title is a record's label **in the default locale** while a view resolves `#display_label` in the reader's language, why `Relation` needs no second form, and what a change to the stored wording costs.
- `docs/features/i18n.md` records the three translation rules this surface settled: a determiner a language agrees in gender is its own interpolation beside the noun, a link inside a sentence is one `_html` key with the link as the interpolation, and a value object that is not a view resolves its keys with `I18n.t`.
- Known quirk 61 records that a dismiss control clicked while a modal is still fading in is silently dropped: **Cancel**, `btn-close`, Escape, and a backdrop click all resolve to the one Bootstrap instance `modal_form_controller.js` owns, so the first attempt does nothing and only the second closes the modal.
- `docs/features/i18n.md` records four more rules this surface settled: a frozen constant cannot hold a route-helper lambda, `label_key` is dropped from the serialized descriptor, a sentence decides its own determiner while a single-noun slot takes the singular, and a `form_with scope:` modal has no model to read attribute names from and must name its own labels.
- ADR 0007's deletion contract was written against the hard delete and does not describe the shipped soft delete.
- ADR 0015 claimed "Destroying the record's universe does remove them, because `Photo` belongs to it", and no such cascade exists: `Universe` declares no `has_many :photos`, its `soft_deletes` omits photos, and `db/schema.rb`'s foreign key has no `on_delete:`, so it is `NO ACTION` and would not cascade even on a hard delete.
- ADR 0016 no longer repeats ADR 0013's reasons for rejecting a `users.locale` column; it cites that ADR and states only what the locale adds — a queued password reset written in the reader's own language, and cookie precedence for a signed-out reader.
- Two things were checked and deliberately left alone, so they are not "fixed" later.
- Eleven smaller second statements were replaced by links to the owning section: the photo cropper, `PhotoParams`, the `PHOTO_FIELD` descriptor, the identity card's photo layout, the navbar and sidebar hues, the taxonomy row's overflow menu, the hover-reveal rule, the browser-theme premise, the `@layers` Timeline rule, and the amended-migration mechanism.
- `conventions.md` stated the identity card's photo layout **twice** — once in "Record details pages" and once in the Helpers list — and `visual_design.md` stated it a third time. Only the first survives; the other two link to it.
- Verified that this pass lost no content either: every distinctive class name, method name, shared partial, task name, and registry constant referenced by the five documents before the whole refactor is still referenced after it — 142 tokens, none missing.
- A measurement pass over the living documents now shows five remaining cross-document repeats of 14 or more words, down from more than fifteen pairs.
- Replaced the flat "read these five documents before changing code" list in `AGENTS.md` and `docs/README.md` with a subject-to-owner table.
- `docs/known_quirks.md` finding 37 tracked the dead `schema.txt` links; that clause is removed and the rest of the finding is kept open.
- `AGENTS.md` and `docs/README.md` now carry a subject-to-owner table that maps each subject — the five core documents plus the seven feature documents — to the document that owns it, and both state that a feature's rules live in exactly one `docs/features/` document.
- Three cross-references in two ADRs were repointed at their sections' new homes, so the reader is not sent to a section that no longer exists: ADR 0015's photo links now point at `features/photos.md` and `development.md#testing-record-photos`, and ADR 0007's soft-delete link now points only at `data_model.md`.
- `docs/development.md`'s `## Photos` heading is renamed `## Testing record photos`, so the test workflow keeps its home while the photo contract has one.
- Verified that the reorganization lost no content: every distinctive class name, method name, shared partial, and helper referenced by the four documents before the move is still referenced after it. `shared/_search_bar` and `TimelineController` were the only two mentions lost, and both were restored.
- The changelog's historical entries are now summaries: all 299 entries across the 22 recorded dates were reduced to one or two sentences each, derived from the long form rather than rewritten.

### chore

- The photo tests measure a stored image through the same libvips-then-ImageMagick pair `PhotoProcessing` uses, instead of shelling out to ImageMagick's `identify` and `convert`, which CI does not install — that is why the `test` and `system-test` jobs were red.
- Two checks now guard the validation messages only a *rejected* request can reach: `model_error_message_literals_test.rb` fails on a quoted string in `errors.add` or `message:`, and `spanish_chrome_test.rb` drives the failing requests and asserts the Spanish answer carries no English.
- `docs/adr_audit.md` — the point-in-time audit of all sixteen accepted ADRs against the code — was removed once its findings had been acted on, since it duplicated what this entry and the two ADR notes now record.
- Added `test/docs_test.rb`, which makes the documentation's own consistency a test rather than a convention nobody checks.
- The heading-ownership test ships with the documentation's existing duplication debt listed explicitly, naming both the heading and the documents that currently own it, so the suite is green while the debt is paid.
- `test/docs_test.rb` now also checks links **out of** historical records (`docs/adr/**`, `docs/delivery_history.md`).
- `KNOWN_DUPLICATED_HEADINGS` in `test/docs_test.rb` is now **empty**.

## 2026-09-29

### added

- The application can now be read in Spanish, and the language is a browser-owned preference chosen on the settings page.
- Every "main" record and tag can now carry one optional photo: universes, stories, sections, scenes, characters, locations, items, events, relations, ownerships, and all eight tag models.

### changed

- The Universe and Story workspaces now render in Spanish as well: `universes/*` (index, show, new, edit, `_form`, `_universe`), `stories/*`, `memberships/*`, `sections/{index,show}`, `tags/index` (the taxonomy workspace), `timeline/index`, and the Universes, Stories, and Memberships controller flash and confirmation messages.
- The Sections workspace, the taxonomy workspace, and the Timeline read their copy from the locale too: the add-section action, the per-section delete confirmation, the per-taxonomy workspace copy, and the Timeline's event popover labels and relationship phrases.
- Application chrome now lives behind `t("dotted.key")` in `config/locales/en.yml`, with a Spanish `config/locales/es.yml` mirroring it.
- A missing translation is now a test failure rather than a silent English string on a Spanish page.
- A workspace's count label is now an I18n key rather than an English noun, so the plural comes from the locale instead of from an appended "s".
- On a tag page reached from a workspace menu tab, the tab strip now sits between the page header and the tag's identity card instead of below the card, so the navigation reads as one piece the way it does on every other workspace page.
- Non-taggable grouping tags now show each direct child tag with its own assigned records instead of flattening descendant results; the include-descendants checkbox remains on taggable tags.

### fixed

- The Timeline could draw arrows that contradicted its own layout (known quirk 24, now in `docs/delivery_history.md`).
- A Timeline node is now reachable and understandable without a mouse (known quirk 46).
- The browser suite is green again: four stale assertions in `test/system/tag_improvements_test.rb` and `test/system/taxonomy_tree_test.rb` were red before any new work started (known quirk 60, now in `docs/delivery_history.md`).
- Two universes whose names slugify alike no longer fail with a `500`.
- Signing in no longer leaves the visitor on the sign-in page.

### docs

- The docs described a Timeline pan/zoom interaction that has never existed: it was claimed from the feature's first commit (`fef94d1`) while `timeline_controller.js` only ever drew edges and popovers.
- The browser suite is red for a reason that is now written down instead of being rediscovered.
- Quirk 48 — a delegated admin demoting or removing their own membership — was already fixed earlier today but still listed as open.
- Added [ADR 0016](adr/0016-internationalization-and-browser-locale.md) for the translation contract: why the language is a cookie rather than a `User` column, why only chrome is translated, why a missing key fails instead of falling back to English, and why a value that travels in a URL is not translated.
- Documentation no longer cites a backlog item number, because a number is deleted from `docs/backlog.md` when its item completes and the citation then points at nothing.
- ADR 0007 claimed that every one of its mandatory deletion-confirmation templates was live.
- `AGENTS.md` and the development guide now require clarifying a request before coding starts.
- Updated the tag data model, workspace conventions, and development guide with the grouping, menu-navigation, and demo-data verification behavior.

### chore

- Dark demo data now calls the Character grouping tag **Factions** and pins both **Factions** and the assignable **Family Nielsen** tag in the workspace menu. Request tests cover grouped child results and the different workspace/taxonomy navigation paths.

### planned

- `docs/backlog.md`'s internationalization item is now written as ordered slices recording the measured string surface, instead of a one-line note, so the remaining work can be picked up one slice at a time.
- Backlog item 26 records a safety follow-up: `db:demo:reset` invoked Rails `db:drop`, which also dropped the local test database. The implementation remains deferred; approval for a development-data reset must never extend to test or production databases.

## 2026-09-28

### added

- Every content table with a user-facing delete action now carries a nullable `deleted_at`, and a delete marks that column instead of removing the row.
- The settings page now has a **Go back** action in its header.
- Every tag details page now has an **"Include records from child tags" toggle** (enabled by default).
- Tags can now be **groupings that are not assignable**.

### changed

- Controllers now call `soft_delete` instead of `destroy!`, and `PositionedResourceOrder` soft-deletes through the same transaction that normalizes the remaining siblings' positions, so a soft-deleted record leaves the same contiguous gap a hard delete would.
- The top bar's **Settings** entry moved into the **account dropdown**, which is now the bar's only action and is rendered for every visitor: a signed-in reader sees their email, **Settings**, and **Log out**, while a guest sees **Log in** and **Settings** instead of a standalone login button.
- The taxonomy editor's field descriptors are now built by shared `ModalFields` helpers (`taxonomy_tag_fields` for every taxonomy, `content_tag_taxonomy_fields` for the four content tags) instead of eight hand-maintained copies, and the tag workspace config is declarative `TagsHelper` metadata with the mechanical keys derived from the type name.
- Flash messages are now **floating toasts fixed to the top-right corner** instead of in-page alerts.

### fixed

- Signing in from any page now returns the reader to **that page** instead of the landing page. The sign-in page remembers where it was opened from (a same-host referer), the same way a protected action already remembered the page that refused access; an external site cannot choose the destination.
- Read-only empty taxonomy pages no longer instruct guests and read-only members to "Add" or drag records. Every remaining `shared/taxonomy_tree` caller now passes `read_only_empty_description`, so an empty taxonomy shows mutation copy only to writers (quirk 45).
- The eight tag controllers no longer advertise `new` and `edit` routes that have no template or action.
- A delegated admin could **demote or remove their own membership** and land on a bodyless `403` from the redirect that re-ran the authorization they had just lost. `MembershipsController` now refuses a self-mutation with a redirect and alert, and the view renders a "You" label instead of controls on the caller's own row.
- Text typed into the top-bar search field **went dark the moment the field was focused**, because Bootstrap's `.form-control:focus` repaints `color` from the body color and outranks the plain class selector. The input's own `&:focus` block now restates the bar's text color.
- The search box's **"Go to" rows were dark on dark** — the theme's link blue on the bar's near-black panel at 2.6:1 — because the controller names them `navbar-search-#{kind}` and the stylesheet only styled `result` and `message`. That row kind is now styled with the panel's own surface and text color.
- The top-bar search box's **See all results** link was drawn across the bottom of the input, hiding the text and caret as soon as results arrived, because `bottom: 0` resolved against the field rather than the results. The dropdown and the link are now one `.navbar-search-panel` box, with the link in flow as its footer.

### security

- Changing a record's **owning scope no longer strands its dependents** in the old universe or story.
- The seven **legacy tag join tables** now carry the **real foreign keys and a unique-pair index** the Scene-era join tables already had, so a duplicate or orphan join row is rejected by the database itself rather than only by the scoped association reads.

### docs

- `data_model.md` documents the `taggable` and `show_in_menu` tag columns, `universe_maker_conventions.md` states the shared tag-editor field builders and the `show_in_menu` tab rule, and `architecture.md` describes the batch-loaded tag badges on a tag's details page.
- `AGENTS.md` now requires checking [`known_quirks.md`](known_quirks.md) for a related open quirk before starting any [`backlog.md`](backlog.md) item and asking the owner whether to fix it in the same change, so a backlog task cannot silently inherit a known hole in the same model, table, controller, route, or code path.
- `visual_design.md` now says that both kinds of row in the search panel wear the same row treatment and that the highlight is keyed on the title, and `universe_maker_conventions.md` states the rule behind it: every option row is painted by the panel and never inherits from the page.
- `visual_design.md` describes the link as the panel's footer with the reason it is in flow, and `universe_maker_conventions.md` states the rule behind it: nothing inside the dropdown is positioned against the form, because anything that is resolves against a form no taller than the field.

### chore

- New `test/models/soft_deletable_test.rb` covers the default scope, the cascade, restore, the Section/Event nullify behavior, and the partial-unique-index re-creation rule; the scene-elements destroy test now asserts the element is soft-deleted and its speaker links are kept for restore.
- Fixtures set `taggable` and `show_in_menu`, both development universes exercise grouping and menu tags, and new cases cover the defaults, the editor dropdown filter, the workspace menu tab, the details-page badges, the modal checkboxes, and the read-only empty copy.
- CI now proves the migrations run from an empty database.
- A new `test/system/search_test.rb` case measures **every** option in the list instead of one named row: it composites the painted colors in the browser and holds the *worst* row — whichever kind it is — to AA, holds the panel to a single highlight fill across kinds, and holds the keyboard cursor to a visible change of surface.
- `test/system/search_test.rb` asserted nothing about where the panel's parts land, and four of its cases were intermittently failing: Stimulus resolves each controller through a dynamic `import()` and connects it on a later turn of the router, so a keystroke delivered in between is dropped and the box stays silent.

### planned

- `docs/backlog.md` items 20–25 now hold the full collaboration system plan: six phases covering universe collaboration modes (`direct`/`wikipedia`/`github`), per-record discussions, a draft/apply mutation system with per-record conflict resolution ("theirs"/"mine"), a GitHub-style review workflow for owner+admins, and in-app notifications.

## 2026-09-27

### added

- A **magic search bar** in the top bar, on every page and for guests.
- The search itself is **Meilisearch**, behind one `Search::Client` and a `Searchable` model concern: 19 models declare, next to their own fields, what they contribute to the index (`searchable kind:, title:, body:, route:, scope:, taxonomy:`), and `Search::Registry` holds the list a reindex reads.
- Search is a **read that answers in two formats** — the results page and the dropdown — which is a new response pattern for a controller with no mutation path at all, and the first read-only flow here to serve both.
- A missing or broken engine is a **stated state, not a failure**: `Search.backend` is `Search::UnavailableBackend` when `MEILISEARCH_URL` is unset, every engine error is re-raised as `Search::Unavailable`, and the page or payload says so with the reason while the rest of the page renders.
- A **Settings** page at `/settings` with vertical tabs, reached from one new **Settings** entry in the top bar next to the account menu and rendered for every visitor, guest included.
- Dark mode. `AppTheme` holds the whole feature: two known names, `light` as the default, and one **signed** cookie (`um_theme`, a year, `HttpOnly`, `SameSite=Lax`, `Secure` in production) — no migration, no model, and no authorization.
- Backlog slices **11.8, 11.9, and 11.10**, which complete **Epic 11 — Add Scenes to a Story** in every slice it specified.
- `SceneItem` (`scene_items`: `scene_id` + `item_id` with real foreign keys, a unique pair index, and a nullable free-text `role`) is a join model for the same reason `SceneCharacter` is: the role is part of the decision, and a blank role means no role rather than an empty annotation.
- `SceneLocation` (`scene_locations`, the same shape) with the **plural Locations** tab, because a Scene may use any number of places.
- `SceneAppearances` and the **Appears in scenes of &lt;Story&gt;** section on the Character, Item, Location, and Event details pages: the reverse of the three workspace tabs, so a shared universe record can be traced forward into the Story's narrative sequence.
- `test/models/scene_continuity_queries_test.rb` pins the shapes a later checker will read: several Scenes may depict one Event, narrative order is `position` even when in-world `datetime`s disagree, the Event reference and Scene datetime stay independent, one shared record can appear in many Scenes across Stories, and no query blends two Stories.
- Connected development data for all three new models in `db/data/dark` and `db/data/lotr`: an Item in two Scenes, two Items in one Scene, a Scene with three linked Locations, a nested Location beside a top-level one, and Scenes with no Item or Location so each empty state is reachable.
- Backlog slices **11.6 and 11.7** — Scene Elements with Dialogue speakers, and Character presence in a Scene.
- Participation in a Scene is read from its two independent sources — an explicit `SceneCharacter` link and a Character who speaks in a Dialogue Element — and reported as their **union** through the new `SceneParticipants` value object.
- Connected development data for both new models in `db/data/dark` and `db/data/lotr`: a Scene with no Elements, a Dialogue whose speakers are not stored participants, a one-speaker and a three-speaker dialogue, two title-only Element blocks, a populated role, and two blank roles.
- Closed known quirk 33 with a real client-side pipeline, recorded as [ADR 0012](adr/0012-client-side-verification-and-csrf.md).
- `test/javascript/no_html_sink_test.js` fails when a new `innerHTML`/`outerHTML`/`insertAdjacentHTML`/`document.write` sink appears in `app/javascript` without a reviewed exception, so the DOM-API-only rule behind the resolved DOM-XSS finding is enforced rather than advisory.

### changed

- **`bin/dev` now starts the search engine too**
- `Procfile.dev` now carries `MEILISEARCH_URL` and `MEILISEARCH_API_KEY` on its `web` line, so `bin/dev` reaches a local engine without the developer exporting anything first.
- The light-only literal surfaces in the custom stylesheets became `--um-*` tokens (`--um-surface-raised`, `--um-row-hover`, `--um-surface-veil`, `--um-tag-badge-border`) with a `[data-bs-theme="dark"]` value, and every existing `--um-*` token that carried a light-only value is re-tinted there.
- All four Scene workspace tabs are now live links, so the tab shell renders no `aria-disabled` placeholder and no tab ever points at a route that does not exist.
- `shared/detail_section` accepts a pre-rendered `empty_action` for the empty case. The section's own block is the record list, which an empty section has no use for, so the two could not share it; existing callers pass no `empty_action` and are unaffected.

### fixed

- `bin/rails search:status` **crashed** in the state it exists to diagnose: it asked for a document count unconditionally, so a missing index raised `Search::Unavailable` instead of reporting the state. The count is now asked for only when the index exists, and the missing case is reported with the command that fixes it.
- The search dropdown's **matched run was harder to read than the rest of the title**, which is the opposite of a highlight.
- The top-bar search box's **scope** dropdown rendered as an opaque, square-cornered panel inside the rounded field: the bar declared `--bs-form-select-*` custom properties, but Bootstrap 5.3 compiles `.form-select` from Sass variables and never reads them, so the rule was a no-op. It now wears no surface of its own and uses the bar' own chevron.
- Three **engine-contract bugs that failed silently**, found by running against the real engine rather than a stand-in: a `:` in a document id made it reject every batch, so a reindex reported 214 documents over an empty index, and a kind-based id let the eight taxonomies overwrite each other.
- Search is available to guests and to read-only members: the top bar renders the box everywhere, and `Authentication` denies a request without an explicit `allow_unauthenticated_access`, so the search endpoint was redirecting every signed-out visitor to the sign-in form.
- The settings form opts out of Turbo (`data: { turbo: false }`): Turbo Drive replaces the body and head but not attributes on the **root** element, so a Turbo submission stored the new theme and kept painting the old one.
- `.navbar-actions` is now a flex row, so the new settings entry and the account menu sit side by side instead of stacking once the bar holds more than one action.
- The development-data loader logged every join record as `Created SceneItem: record`, which made a load impossible to verify by reading its own output and applied to `SceneCharacter` since slice 11.7. It now names a link row by the records it joins (`Created SceneItem: scene.secrets -> item.jonas-key`).
- A system-test click delivered before Stimulus and Turbo had connected was silently dropped on some machines, so a case that had not waited for the page to be interactive failed for a reason that had nothing to do with the flow under test — the existing Scene tests failed this way on a clean checkout.
- Three defects the new unit tests found: cancelling an inline taxonomy rename restored the author's unsaved text, not the server's name, a `belongs_to` error on `:parent` was labelled `parent` rather than the editor's **Parent tag** label, and a `422` body whose `errors` was not an object was read as an attribute called `errors`.
- The taxonomy editor's `fetch` always sent an `X-CSRF-Token` header, so a page without the meta tag would have sent the literal string `undefined` and been refused as an invalid token rather than a missing one. It now omits the header, as the flat-list modal already did.

### security

- Both new endpoints refuse an HTML mutation with `406` **before** anything is written, refuse a mutation without a valid CSRF token with `403` and write nothing, and resolve every record through the authorized Universe → Story → Scene path, so a foreign Scene, presence link, Item, or Location is a `404` rather than a cross-scope write.
- Both new endpoints refuse an HTML mutation with `406` **before** anything is written, refuse a mutation without a valid CSRF token with `403` and write nothing, and resolve every record through the authorized Universe → Story → Scene path, so a foreign Scene, Element, presence link, or Character is a `404` rather than a cross-scope write.
- A mutation that arrives without a valid CSRF token is now refused as a refusal rather than as a validation failure: `ApplicationController` answers `403` for a JSON request whose token Rails rejects, so the shared editor says the change was refused and keeps the author's input instead of reporting that the server explained nothing.

### docs

- `development.md` now states the one Sass rule the warning above exposed: the pinned compiler resolves no global built-in module namespace, so `color.mix` needs an explicit `@use "sass:color";` as the file's first rule, and the compile step silences only the `@import` deprecation, not the global-builtin one.
- `AGENTS.md` now states that the owner makes **every** commit and push: an agent codes, runs services, and resets the development database, and leaves the work in the working tree.
- New [ADR 0014](adr/0014-global-search-with-meilisearch.md) records why Meilisearch rather than SQL `LIKE`, SQLite FTS5, or a SQL fallback behind the engine, and what an engine outage, a rename, and an index rebuild each cost.
- New [ADR 0013](adr/0013-platform-settings-and-browser-theme.md) records why settings is browser-owned, server-rendered, and outside the universe workspace, and what a later per-account preference or instant toggle would have to change.
- `docs/architecture.md`, `docs/data_model.md`, `docs/conventions.md`, `docs/visual_design.md`, `docs/development.md`, `docs/known_quirks.md`, and ADR 0007 record the delivered Scene state: every route in the ADR's target-URL table is live, the third presence link, the plural Locations tab, `LocationPaths`, the `SceneAppearances` union and its story scoping, and the manual verification steps.
- `docs/architecture.md`, `docs/data_model.md`, `docs/conventions.md`, `docs/visual_design.md`, `docs/development.md`, and ADR 0007 record the delivered Scene slices, the hybrid response split, the two flat ordered sequences, the participation union, and the manual verification steps.
- `docs/known_quirks.md` now holds only open findings.
- `docs/development.md` documents the client-side commands, the test layout, and the `js-check` job; `docs/architecture.md` records the test-environment CSRF rule and the token in the editor data flow; `docs/universe_maker_conventions.md` states the client-side rules every editor follows.

### chore

- The CSS build is **warning-free again**: the two `mix()` calls that derive the top-bar search field's opaque surfaces were the project's last use of a deprecated global built-in, and this pinned Sass no longer resolves global built-in module namespaces, so `color.mix` has to be namespaced explicitly.
- The test environment now uses the `:test` queue adapter, so the suite can assert what a save would have indexed without running anything, and `test/support/search_test_backend.rb` stands in for the engine: it records the query it was asked and replays chosen hits, proving what the application does with an answer without pretending to search.
- `test/models/app_theme_test.rb` pins the theme whitelist and cookie contract, `settings_controller_test.rb` covers the page for a guest and for a signed-in user with no universe plus the redirect and every refusal path, `navigation_test.rb` pins the top-bar entry, and `csrf_mutation_test.rb` proves the new HTML mutation needs a token.
- New coverage for the delivered Scene slices: model tests for Scene items, Scene locations, `LocationPaths`, appearances, and continuity queries, controller tests for the Scene item, location, and appearance endpoints, and system tests for items, locations, and appearances.
- New client-side coverage: `test/javascript/scene_element_form_controller_test.js` and five cases for the shared modal controller's `move` action, bringing the Bun suite to 75 cases.
- Biome's first run reported twelve real problems, all fixed here: two self-assigning `window.location.href = window.location.href` reload fallbacks became `window.location.reload()`, and ten `forEach` callbacks that returned a value gained braced bodies.
- `@biomejs/biome` and `@happy-dom/global-registrator` are the project's first development-only JavaScript dependencies, pinned through the committed `bun.lock`; `bun install --frozen-lockfile` is clean, and `bun audit` reports no vulnerabilities across 116 packages.

## 2026-09-26

### added

- Completed backlog item 11.5, the shared modal reliability slice that Scene Elements depend on, recorded as [ADR 0011](adr/0011-modal-json-mutation-contract.md).
- A rejected save is now visible, explained, and recoverable in the modal it came from.
- A mutation that never went through a form — a row delete — or a request that failed outside a modal now reports itself in one page-level live region rendered by the layout beside the flash messages: a confirmation is visually hidden and only announced, a failure renders a visible alert and takes focus.
- Completed backlog item 11.4.1, part (b) — the Scenes workspace gained a **Find scenes** search area, because a story can hold hundreds or thousands of scenes.
- The filtered list keeps the story's canonical meaning.

### changed

- Delete in a JSON-only workspace is a first-class mutation instead of a Turbo form against a `204`.
- A JSON-only mutation controller can no longer commit behind its own error.
- The Sections workspace **Move scene** form now offers only the ungrouped scenes its own surface lists, and its source selector is labelled **Ungrouped scene** so the control matches the block it lives in.
- Completed backlog item 22. The top bar is now three links and the account menu, with no switcher dropdown: **Universe Maker** is the brand and the landing page, and **Universe: …** / **Story: …** are plain links to the current universe page and the current story page.
- Completed backlog item 23. Every list row now has one shape: a plain-text name with its tag badges and, where a count exists, a `.record-count` pill on the left, and a right-hand group holding an always-visible **Details** link followed by an always-visible `[…]` action menu.
- Completed backlog item 11.4.1, part (b) for the Sections workspace.

### fixed

- Closed known quirk 18 — a rejected mutation now explains itself in every editor instead of only announcing that something went wrong.
- The other half of quirk 18 is closed for the two HTML-flow modal workspaces: Relations and ownerships render the shared `shared/_error_summary` twice, once on the page the author lands on and once inside the reopened editor, and serialize the rejected values into the trigger, so a refused form no longer has to be retyped from scratch.
- Closed known quirk 32 — the browser suite had only covered the taxonomy tree and the Scenes workspaces, and its one flat-list test passed even while its mutation was committed and answered `406`.
- Two defects in this work were found only by the browser coverage and are fixed here.
- The flat-list modal committed a write and then answered `406 ActionController::UnknownFormat`, so a browser create or update saved the record, showed no error, and duplicated the record on a retry. Validation failures now reach the form instead of disappearing.
- Deleting a row in Characters, Items, or Events left the row and the counts in the DOM until a manual reload, and a second click could target a missing record. The row is now removed and the page and sidebar counts refreshed from the server.
- Two defects the new browser coverage found: opening a tag editor filled Rails' hidden companion field instead of the visible multi-select, and a multi-select whose name already ended in `[]` was given a second `[]`, so removing the last tag left the stored assignment in place.
- A count on a row now says what it counts instead of showing a bare figure.

### docs

- Every place the list-row contract is written down was updated after the count-label and Sections-workspace changes, so the count pill, the ungrouped-only move form, and the badge wording are described the same way in `architecture.md`, `conventions.md`, `visual_design.md`, `data_model.md`, `development.md`, the ADR 0007 execution note, and the relevant code comments.
- Recorded the delivered slice in the Scene architecture (a new "The story's Scene list is filtered, never re-ordered" section), the conventions, the visual design, the development guide, and an ADR 0007 execution note that states how the "separate grouped outline" decision is now implemented.
- Adopted the known-quirks discipline for the shared backlog: `docs/backlog.md` now holds pending work only, and finished work leaves it.
- The backlog's finished items were removed — 12 (taxonomy modal XSS and stale state), 13 (tree insertion and reordering), 21 (taxonomy editor visuals), 22 (details pages), 23 (navigation and sidebar visual pass), plus the delivered Epic 11 slice write-ups — since each was already recorded in a changelog entry.
- Dropped the now-done backlog pointers from `docs/architecture.md` and from the `SectionsController#show` and `sections/show.html.erb` comments; they described shipped behavior as pending. No application behavior, schema, or data changed.

### chore

- Post-mutation browser assertions now use a shared `REFRESH_WAIT` in `ApplicationSystemTestCase`: a mutation ends in a full same-URL navigation, so the first assertion after one waits ten seconds instead of Capybara's two. It only changes how long a passing refresh may take.
- Reworked the Dark `db/data/dark/scenes.yml` sample data (12 scenes) so grouping and narrative order are visibly different things: three scenes share Season 1 / Episode 1, three are ungrouped — including one told last but set in 1953 and one unfinished title-only scene — and each remaining section keeps a single scene.

## 2026-09-25

### added

- Completed backlog item 22. Every standard element and every element tag now has its own read-only details page — Character, Location, Item, Event, Relation, Ownership, Section, and the Character, Relation, Location, Event, Item, Ownership, Section, and Scene tags.
- `HasManyTags#tagged_records` (the scoped inverse association, ordered by name) backs each tag's page and cannot disclose another universe's or story's records.
- Completed Epic 11 slice 11.4, Scene Tag taxonomy and assignment.
- Scene Details and the canonical Scenes list now show preloaded Scene Tag badges, and the single HTML Scene editor can assign or clear optional same-story tags without changing narrative position.
- Added model, request, authorization, routing, development-loader, helper, and focused browser coverage for the new taxonomy and assignment paths; updated the Scene architecture, data model, conventions, visual design, development guide, ADR execution note, and known-quirk boundary.
- Completed Epic 11 slices 11.2 and 11.3, the Scene references and Section grouping work.
- `Scene` now belongs to an optional `Section` (same Story) and an optional `Event` (same Universe).
- The Scene editor gained **Organization** and **In-world time** fieldsets (Section selector with **Ungrouped** and depth-indented Section paths, Event selector with **None**, and a `datetime-local` field) plus explicit copy separating narrative order from in-world time, and a URL-backed **Scene Details / Characters / Items / Locations** tab shell.
- Section grouping shipped with two complementary paths, as ADR 0007 specifies: the Scene Details form assigns a Scene to **Ungrouped** or one Section, and the Sections workspace gained a **Grouped scenes** outline that keeps the existing taxonomy tree.
- `SectionPaths` builds every root-first Section ancestor path and the depth-indented selector options from one ordered query, so list pages never walk ancestors per Scene.
- Completed Epic 11 slice 11.1, the core Scene vertical slice: a schema-only `scenes` migration (real `story_id` foreign key, indexed `position`, `slug`) and `Scene` model with a required Title, optional short description, and no `parent_id`.
- Added story-scoped Scene routes and `ScenesController` on the HTML redirect/re-render flow: the canonical `/u/:universe_slug/s/:story_id/scenes` list with narrative-position badges and description previews, a full add/edit/delete journey, one shared editor form, and a keyboard- and touch-operable `move` action.
- Populated the disposable LOTR development universe with world-building sample data so every content model is exercised: 7 characters and 8 character tags, 12 hierarchically nested locations and 6 location tags, 5 items and 5 item tags, 5 relations with symmetric/asymmetric relation tags, 5 ownerships with date ranges, and 6 events forming a chained timeline with event tags.
- Created this date-based `CHANGELOG.md` and added a standing rule to record every future code, site, data, test, documentation, configuration, security, and tooling change.
- Implemented ADR 0008's registry-driven development universe loader: shared model order, strict YAML/file/reference/scope validation, normalized sibling positions, explicit `db:demo:check/load/reset` tasks, and common YAML data for Dark and LOTR.

### changed

- Moved **Configuration** out of the left workspace sidebar and into the right utility sidebar, which was renamed from **Settings** to match.
- Completed backlog item 21, the taxonomy editor's visual pass.
- Completed backlog item 23. Placeholder navigation is flat disabled gray with no hover emphasis, matching its `aria-disabled` semantics.
- `UniverseScopeResolver` is now the single answer to which universe owns a record; `Ability#universe_for` and `ApplicationHelper#universe_for_record` both delegate to it instead of duplicating the walk, and it resolves Scene-owned and Section-owned records through their owner.
- Deleting a Section or an Event now nullifies its Scene references instead of being silent about it, and the Story, Section, and Event delete confirmations use the mandatory ADR 0007 consequence templates. Deleting a shared record still never removes a Scene.
- The shared tree accepts a per-node `confirm_message` and a `read_only_empty_description`, and the shared row actions accept a `confirm_text`, so destructive copy and read-only empty states come from the server. The Sections workspace read-only empty state no longer tells a read-only member to add or drag sections.
- `shared/_content_tabs` can render a tab without a destination as an `aria-disabled` placeholder, which keeps a workspace tab from becoming a dead link.
- The left-sidebar **Scenes** entry is now a real story-scoped link with its own cached count while a Story is selected, and stays an `aria-disabled` placeholder with the existing "select a story" prompt when no Story is current — it never falls back to the first Story.

### fixed

- Corrected the `UniverseDataLoaderTest` Dark story-name expectation to `Netflix Dark`.
- Stopped `DevelopmentDataTasksTest` from calling `Rails.application.load_tasks` once per test.
- `MaintainsSiblingPositions` no longer assumes a `parent_id`: flat sequences omit the ordering parent entirely, so a parentless flat record works through the shared service.
- Gave `Story` two separate sidebar count cache entries. `menu_scene_count` uses its own `cache_scope`, so adding a second scalar metric can no longer overwrite the section count; `InvalidatesMenuCounts` takes an optional `cache_scope:` for exactly this case.
- Added ADR 0009 and `PositionedResourceOrder`: positioned controller mutations now maintain hierarchical and explicitly flat sequences transactionally across create, move, reparent, and destroy, with focused service/controller tests and flat development-data metadata.
- Completed backlog items 12 and 13: taxonomy parent/tag options and counts no longer remain stale, boundary insertion uses the actual list, native rename supports Enter/Space, and Move/Insert controls plus touch-visible targets provide non-drag editing. Added ADRs 0010 and focused keyboard/touch/system regressions.
- Hardened event temporal references with same-universe validation, model and database self-reference checks, and safe cleanup when referenced events are deleted.
- Hardened the development loader after review: reset tasks guard before any drop, environment overrides are test-only, association types/targets are validated, file/position contracts are strict, and incomplete schemas can be repaired by the reset path.

### security

- Registered `Scene` in the `Ability` content registry; Scenes resolve their Universe through `scene.story.universe`, so public read stays open to guests while every mutation still requires the shared universe read/write/admin policy. Cross-scope story/scene lookups return 404.
- Removed `.kamal/secrets` from Git tracking, added an ignore rule and CI guard, restricted the preserved local file to mode `0600`, and documented that master-key rotation and history cleanup remain owner actions. The secret value was not read or changed.
- Redacted password-reset tokens from Rails request paths, added no-store/no-referrer reset headers, strong-parameter validation, and regression coverage for blank resets and rendered multipart mail.
- Made production mail/URL/SMTP settings explicit and fail-closed, enabled HTTPS redirects/HSTS behavior, restricted the production host allowlist, and marked the session cookie `Secure`; added mailer, cookie, and production-configuration coverage.
- Rebuilt taxonomy dynamic fields and nodes with DOM APIs instead of `innerHTML`, added hostile-name browser coverage, and refreshed server-rendered taxonomy state after every successful mutation.
- Added machine-readable Tom Select version metadata to the local importmap pin and a regression test, so `bin/importmap audit` includes Tom Select 2.6.2 instead of skipping it. Complete Bun/npm graph, vendored-file provenance, and Dependabot coverage remain separate follow-up work.
- Hardened the authentication and request lifecycle: stale authentication cookies are invalidated, remembered story context is cleared at account boundaries, and password resets safely invalidate the current browser session.
- Made the universe visibility flag explicit and non-null, centralized public/private read-write-admin authorization, and enforced same-universe/same-story scope on tag associations and reads. Private-universe non-members now receive the same 404 response as an unknown universe.
- Removed development data from `db:seed`/`db:prepare` and added environment and confirmation guards to destructive development database tasks; CI now validates checked-in data manifests instead of replanting demo records.

### docs

- Updated the architecture, conventions, visual design, and development docs for the sidebar move: the left workspace sidebar is two universe/story scope blocks, and the right utility sidebar is the tools scope with a green **Universe tools** context block followed by **Configuration** (Tags plus the admin Members manager) and the reserved Collaboration, Analytics, and AI groups.
- Separated consecutive date sections with a blank line, so every `##` heading is surrounded by one. The regrouped layout had left a date's last entry flush against the next heading; the blank-line rule is now "between label groups and between dates, never inside a group".
- Regularized this file's layout: entries inside a date are now grouped by label in the legend order, and the only blank line inside a date is the one between two label groups.
- Removed the completed backlog item for the explicit development universe-data loader after verifying the delivered state: `Development::UniverseDataRegistry`/`UniverseDataLoader`, the guarded `db:demo:check/load/reset` tasks, and YAML-only `db/data/dark` and `db/data/lotr` manifests, whose `db:demo:check` runs both pass.
- Updated the architecture, data model, conventions, visual design, and development docs for the two slices, marked backlog items 11.2 and 11.3 complete, and refreshed the known-quirk entries for optional-reference errors and ownership-scope resolution.
- Made the demo-YAML lifecycle explicit across contributor and agent guidance: every add/delete/update under `db/data/**/*.yml` must be validated and followed by a local development database reset (plus create-only loads for any additional universes wanted locally).
- Distilled the 2026-09-25 DataFactor report into the agent guide, a durable quality guidance document, ADR 0006, focused backlog items, and verified follow-up quirks.
- Completed Epic 11 slice 11.0 as a documentation-only decision: ADR 0007 fixes story-owned narrative ordering, the Scene/Scene Element field contract, independent Event/time references, URL-backed workspace and JSON/HTML response boundaries, Section grouping, and the detailed deletion confirmations.
- Clarified the slice 11.0 review findings: Scene uses one Event-compatible datetime point, shared-record deletion copy now discloses existing dependent destroys, Scene destroy is explicitly HTML, and flat ordering must extend the existing positioned-controller concern rather than bypass it.

### chore

- Added a focused browser test for the sidebar scope hues: each context block must share the computed background of the section it introduces, the three scopes must stay visually distinct, and the right utility sidebar's context must be the greenish one.
- Added model, request, routing-independent, and focused browser coverage for the new details pages, the Details links and their counts, `TaggedRecordCounts`, `tagged_records`, and the sidebar structure; updated the architecture, conventions, visual design, data model, known-quirk annotations, and backlog entries.
- Added Scene Tag fixtures and connected nested/tagged/untagged Dark and LOTR development data, updated the shared loader registry, and verified both `db:demo:check` manifests.
- `Development::UniverseDataRegistry` loads `Scene` after `Event` so a Scene can reference a shared universe event, and the loader proves a Scene's Section belongs to the same story before writing.
- Documented that editing an applied migration silently does nothing on a fresh database in this project: Rails 8.1's `initialize_database` loads `db/schema.rb` when the database has no `schema_migrations` table, so the Scene references needed a new migration.
- Renamed the main development story in the `dark` universe to `netflix dark` (slug `netflix-dark`) and updated every story-scoped YAML reference so the universe and story are distinct in the UI.
- Added `scenes.yml` development data for the Dark (8 scenes) and LOTR (5 scenes) universes, including a title-only scene and explicit narrative positions, registered `Scene` as a flat story-scoped position group in the development-data registry, and added scene fixtures.
- Added model, request, routing, ability, menu-count, ordering-service, and browser coverage for the slice, and updated the architecture, data model, conventions, visual design, development, backlog, and known-quirks documentation.

### planned

- Documented the Epic 11 Scenes domain model, UX contract, delivery slices, tests, and development-data requirements in the shared backlog; the feature is not implemented yet.
- Kept the newly recorded soft-delete/recycle-bin idea as later work; it is not part of slice 11.0 and requires a separate persistence, restore, authorization, and relation-tracking decision before implementation.

## 2026-09-24

### added

- Added the initial browser system-test suite for sign-in/sign-out, universes and stories, story-scoped sections, character creation, and timeline navigation; CI now runs these tests and preserves failure screenshots.

### changed

- Refreshed the Bootstrap visual system and application shell with shared theme tokens, page headers, content surfaces, empty states, flash messages, row actions, taxonomy styling, and responsive layout improvements.
- Reorganized navigation into a clearer top bar, Universe Bible sidebar, Configuration/Tags area, Settings panel, and URL-backed workspace tabs for related records.

### fixed

- Made story URLs consistently use the short `/s/:id` shape and required explicit story scope for section and section-tag URLs; added a test guard against positional universe-scoped route-helper arguments.
- Corrected event title/name/slug synchronization and restored predictable generated slugs for renamed records and relation/ownership composites.
- Prevented story selections from surviving logout, account changes, password resets, or stale sessions; added universe-name validation and access-aware navigation/actions.
- Normalized fixture slugs, corrected a visibility helper, and expanded regression coverage for routing, navigation, authentication, authorization, and workspace flows.

### security

- Added universe memberships with read, write, and admin levels, public/private universe visibility, authorization for all universe- and story-scoped content, and an admin-only membership manager.

### docs

- Added the agent guide, vision, ADRs, architecture/data-model/conventions/development references, known and resolved quirk records, and the shared backlog; removed vestigial code and refreshed the project README.

### chore

- Made migrations schema-only and consolidated the current schema history; expanded per-universe development data under `db/data/` and documented the disposable-data boundary.
- Repaired the GitHub Actions workflow, pinned reproducible Bun installs, and made Chrome/system-test setup and teardown more reliable.

## 2026-09-23

### added

- Added the project vision document and expanded the architecture, data-model, and development documentation around the new universe/story boundaries.

### changed

- Completed the multi-story Universe model: Universe is the top-level container, world-building records are shared at universe scope, and stories are selected and remembered explicitly rather than falling back to the first story.
- Made sections and section tags story-scoped, added the nested story routes, and tightened cross-story hierarchy and tag validation.
- Added Universe and Story context/switchers to the top bar and improved navigation for both the universe overview and story workspaces.
- Made tags optional on every content model and removed default-tag creation and required-tag validation so untagged records remain valid.

### fixed

- Repaired section-tag associations and data loaders after moving them under stories.
- Cached sidebar entity counts and invalidated them after relevant committed writes, eliminating repeated count queries on every page.
- Repaired taxonomy and navigation tests after the scope and naming changes.

### chore

- Consolidated migrations into schema-only create migrations, refreshed fixtures and tests, normalized the project to Bun, and made demo data available through universe directories.

## 2026-09-22

### changed

- Replaced the early per-content “type” taxonomies with hierarchical tags and standardized content-to-taxonomy links as many-to-many associations, updating models, controllers, views, routes, fixtures, migrations, and demo data together.
- Refined the left navigation and sidebar presentation as the taxonomy workspaces expanded.

## 2026-09-21

### changed

- Improved the sidebar and universe/story menu structure, labels, and visual presentation in preparation for the larger workspace redesign.

## 2026-09-15

### fixed

- Adjusted the application route shape to keep the new universe scope consistent across navigation and resource URLs.

## 2026-09-14

### changed

- Replaced the original Story-centered root with a Universe-centered domain across controllers, models, routes, views, deployment metadata, demo data, tests, and documentation.
- Added more navigation options while the top-level universe model was introduced.

## 2026-09-12

### added

- Added foreground-color support to taxonomy tags and the relevant editor/badge UI.

### changed

- Expanded the Dark development dataset and moved its seed records toward YAML files with ordered loaders and symbolic references for sections, content, taxonomies, relations, and ownerships.

### fixed

- Updated test fixtures and expectations to match the expanded YAML-backed data.

### chore

- Added and refreshed frontend dependency locks, fixtures, and tests during the data migration; the temporary Yarn setup was later replaced by the project-wide Bun standard.

## 2026-09-11

### added

- Made the Timeline functional with event layout, edges, popovers, and an interactive timeline controller.

### changed

- Added taxonomy colors, many-to-many element/taxonomy support, Tom Select pillbox multi-selects, slugs across models, and a refactored per-universe seed-data layout.
- Improved the left menu and interactive editors as the world-building workspaces became more complete.

### docs

- Added the Mozilla Public License 2.0 to the project.

## 2026-09-10

### added

- Added the first Event and Timeline models, routes, views, layout algorithm, and timeline styling.
- Added entity counts to the navigation menus.

## 2026-09-09

### changed

- Refactored routes and the character workspace, improved the complete character view, and refreshed visual navigation and menus.

### fixed

- Repaired ownership persistence and taxonomy drag-and-drop behavior.
- Corrected data/controller integration issues found while expanding the content workspaces.

## 2026-09-07

### added

- Added Ownerships and Ownership Types, including their controllers, views, routes, schema, fixtures, navigation entries, and tests.

## 2026-09-05

### changed

- Added conventional list/modal views for Characters and Items and improved the surrounding menu.

## 2026-09-04

### added

- Added Locations, Items, Characters, and Relations, together with their first taxonomy models, schema, controllers, views, routes, fixtures, and navigation.

### changed

- Organized migrations and taxonomy nodes, and made taxonomy selection required in the early content workflow (this was later relaxed when tags became optional everywhere).
- Improved menus and visual consistency across the growing workspace.

### fixed

- Repaired item persistence, taxonomy drag-and-drop, and associated tests.

## 2026-09-03

### added

- Added Sections and made Sections work as a taxonomy, completing and hardening the tree-based taxonomy editor.

### changed

- Improved seed data, test coverage, and menu organization around the new section hierarchy.

## 2026-09-02

### added

- Added Section Types and the first interactive taxonomy-tree editor.

### fixed

- Corrected route generation and the right-sidebar presentation.

## 2026-09-01

### added

- Established the Rails 8 application foundation with SQLite, Solid Cache/Queue/Cable, Docker/Kamal deployment files, CI/security tooling, Bootstrap, Sass/PostCSS, and the initial development workflow.
- Added Users, Sessions, Stories, password reset, sign-in/sign-out, and the first Story CRUD workspace.

### changed

- Added story slugs, initial Dark/LOTR seed data, and the initial navigation shell.
