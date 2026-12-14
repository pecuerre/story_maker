# Scenes

[ADR 0007](../adr/0007-story-owned-scenes-and-elements.md) accepts the first Scene contract, and the
whole of it is implemented. This is the one home for the Scene domain, its six workspace tabs, its
Elements, and the deletion and validation rules that make them safe. The several Events a Scene may
depict are organized by [ADR 0038](../adr/0038-a-scene-depicts-events-through-ordered-links.md).

Story-level Plot assignments are a separate through-line grouping axis; their domain and editor are
owned by [Plot arcs](plots.md), not duplicated here.

A Story's first Sections and Scenes can be seeded from a code-owned starting shape; that catalogue,
the apply rules, and its direct-universe restriction are owned by
[Story structures](story_structures.md).

Story- and Scene-level trope annotations use the shared curated reference list described in
[Tropes](tropes.md); they are distinct from the Story-local Scene Tag taxonomy.

Schema is in [data_model.md](../data_model.md#stories--sections); the page patterns the Scene pages
reuse are in [conventions.md](../conventions.md#views---three-patterns).

## Model and scope

`Scene belongs_to :story`, includes `HasSlug`, and is **flat rather than hierarchical** — no
`parent_id`. A required `name` is labelled **Title**; `description` is optional and a title-only Scene
is valid. Every Scene also carries a fixed writing `status` — `draft`, `revised`, or `final`, defaulting
to `draft` — validated by the model and a database check constraint; it is an author-chosen label, not
a manuscript state machine. Two independent facts sit beside it: an `archived` boolean (default
`false`) that withholds the Scene from the printable manuscript without deleting it or changing its
position, and an optional `scene_status_label_id` naming a Story-owned `SceneStatusLabel` from the
same Story. The status label is a custom vocabulary entry beside the fixed status, never a replacement
for it. `drafting_contract` is an optional free-text note recording the scene's
one place, one beat of time, one point of view, and dramatic question; it is writer's guidance, not
prose, and a story interchange import writes a scene's closing `DRAFTING CONTRACT` block into it.
Whether a browser draws and edits that note is the `AppDraftingContract` display preference described
in [settings.md](settings.md); the import and the Scene API write and return it either way.
`belongs_to :section, optional: true` carries the organizational group,
and the single optional `datetime` carries the in-world time point. The Events a Scene depicts are its own ordered
link rows (`SceneEvent`), so a Scene may depict several; each link carries the author's free-text
`role` and a `position`, and `Scene#event_id` no longer exists. The editor's searchable
`event_ids` writer reconciles those links after save, and its create-only `create_event` virtual
attribute adds one Event named after the Scene. `belongs_to :pov_character,
class_name: "Character", optional: true` names the single character whose perspective presents the
scene; it must belong to the scene's universe and is independent of both the Event links and the
in-world time. The Event links and the datetime are **independent**: neither writes, clears, nor
validates against the other, and a disagreement between them is not detected. Blank means no point of
view is recorded. `has_many_tags :scene_tag, scope: :story_id` supplies optional Story Tag
assignments. `Scene#universe` resolves through `story.universe`.

`SceneTag belongs_to :story`, includes `Hierarchical`, `HasColor`, `HasSlug`, and the inverse
`has_many_tagged :scene, scope: :story_id`. Definitions use the same positioned controller contract as
Section Tags, while the Scene form uses `scene_tag_ids` and the shared scoped association; no default
tag is assigned.

A `Story` owns the contiguous, narrative-order `Scene.position`. A Scene never causes a Story to be
selected implicitly, and the global Scene list is ordered by `(position, id)` and is **not** grouped
by Section. `ScenesController` uses the flat mode of `PositionedResourceOrder` through
`maintains_flat_positions_for :scene` with `@story` as the sibling collection and scope owner.

## Ownership resolution

`UniverseScopeResolver` is the single answer to which universe owns a record. `Ability#universe_for`
and `ApplicationHelper#universe_for_record` both delegate to it, so record-level authorization and the
mutation controls a view renders cannot drift. It resolves a record through its own `#universe` or
through a declared owner association (`story`, `scene`, `section`, `scene_element`). `SceneElement`,
`SceneCharacter`, `SceneItem`, `SceneLocation`, and `SceneEvent` all reach their Universe through
`scene`, so none needs a new entry; `SceneDialogueTurn` delegates through its `scene_element`. Do not re-implement the
walk in a view or a controller, and do not add a controller-specific visibility rule.

Controllers resolve `@story` through `Current.universe.stories.find(...)`, then Scenes through that
Story, and Scene-owned records through that Scene. Never use `Scene.find`, a universe-level Scene
route, or a controller-specific visibility rule. Public read actions still pass through the shared
authorization callback.

## Validation, not exceptions

Same-Story and same-Universe scope is an application rule: a real foreign key cannot prove it. The
`Scene` model adds `section_belongs_to_story`, `optional_references_exist`, and
`datetime_is_a_valid_point`. A malformed `section_id` therefore renders a `422` field error through
the ordinary HTML re-render flow instead of raising a foreign-key exception, and an unparseable
`datetime` is reported instead of being silently cast to `nil`. The editor re-renders the submitted
raw value, so a rejected entry is never cleared from the field.

`SceneEvent` proves the Event it links is real, belongs to the Scene's Universe, and is not already
linked to the same Scene while the link is live; a blank link is refused. Its unique index is partial
over live rows, so a removed link can be created again without resurrecting the old one.

The Scene-owned records prove their shared Universe the same way:
`SceneDialogueTurn#speaker_belongs_to_scene_universe`, `SceneCharacter#character_belongs_to_the_scene_universe`,
`SceneItem#item_belongs_to_the_scene_universe`, `SceneLocation#location_belongs_to_the_scene_universe`,
and `SceneEvent#event_belongs_to_the_scene_universe`
compare against `scene.story.universe_id`.
The same-Universe rule is also in each controller, where a foreign id is a `404` because the record is
resolved through `Current.universe`. The development-data loader proves it a third time: a
Scene-owned record's Universe is resolved through its Scene, and a manifest may only reference records
from its own universe directory. `scene_elements` additionally carries a database `check_constraint`
on `kind`, and the three Scene-owned presence join tables carry real foreign keys and a unique pair
index, so every uniqueness rule is proved in the model *and* the database.

## Routes and responses

| Purpose | Canonical URL | Mutation response |
|---|---|---|
| Global Scene list | `/u/:universe_slug/s/:story_id/scenes` | HTML |
| Scene Details | `/u/:universe_slug/s/:story_id/scenes/:scene_id` | HTML |
| Narrative-order move | `PATCH /u/:universe_slug/s/:story_id/scenes/:id/move` | HTML |
| Section grouping | `PATCH /u/:universe_slug/s/:story_id/scenes/group` | HTML |
| Scene Tag taxonomy | `/u/:universe_slug/s/:story_id/scene_tags` | JSON mutations, HTML index |
| New / Edit Scene | `.../scenes/new`, `.../scenes/:id/edit` | HTML |
| Scene Elements | `.../scenes/:scene_id/elements`, `.../elements/:id`, `.../elements/:id/move` | JSON only |
| Scene Dialogue Turns | `.../elements/:scene_element_id/dialogue_turns`, `.../dialogue_turns/:id`, `.../dialogue_turns/:id/move` | JSON only |
| Scene Events tab | `.../scenes/:scene_id/events`, `.../events/:id`, `.../events/:id/move` | HTML index, JSON mutations |
| Scene Characters tab | `.../scenes/:scene_id/characters` | HTML index, JSON mutations |
| Scene Items tab | `.../scenes/:scene_id/items` | HTML index, JSON mutations |
| Scene Locations tab | `.../scenes/:scene_id/locations` | HTML index, JSON mutations |
| Scene Tropes tab | `.../scenes/:scene_id/tropes` | HTML index, JSON mutations |
| Story-wide Scene matrix | `/u/:universe_slug/s/:story_id/scene_matrix` | Read-only HTML |
| Story-wide Scene board | `/u/:universe_slug/s/:story_id/scene_board` | HTML read; moves and regroups through the Scene actions |

Scenes have no Universe-level route. Every Scene and Scene Tag route includes its Story, and all
route-helper keys are passed by name.

`ScenesController` answers HTML only and follows the redirect/re-render flow: a successful
create/update redirects to Scene Details, a move redirects back to the list with a `303`, and grouping
redirects back to the Sections workspace with a `303`. The Scene record flow never uses the shared
modal path, so it inherits nothing from it. Element and presence-link mutations reuse
`modal_form_controller.js` under
[ADR 0011](../adr/0011-modal-json-mutation-contract.md) instead of a second editor, so their JSON
submission, `422` rendering, pending state, and post-mutation refresh are the same contract already
covered for Characters, Items, and Events. The nested turn editor uses `scene_turns_controller.js`
for add/edit and hands move/delete to `modal_form_controller.js`; all four turn actions preserve the
same JSON, error, pending, and server-refresh behavior.

`SceneDialogueTurnsController` has no read action — turns are read with their Element on Scene Details.Create, update, delete, and move are JSON-only and pass through `RequiresJsonMutationFormat` before
writing. In `direct` mode, create returns `201`, update and move return `200`, each with the JSON
fields `id`, `speaker_id`, `speaker_value`, `speaker_name`, `body`, `parenthetical`, `position`,
`update_url`, `move_up_url`, `move_down_url`, and `destroy_url`; delete returns `204` with no body.
In other collaboration modes, the shared `DraftMutation` contract remembers the change and returns
`202` (see [architecture.md](../architecture.md#response-formats-per-controller)).
The turn is resolved through the request's authorized Universe → Story → Scene → Element path; a turn
belonging to another Element is a `404`. An unknown or other-Universe speaker is a `422` model error,
a narration Element refuses a turn with `422`, and an unknown move direction is `400`. The picker's
`non_character` value is a control, not a record: the controller stores a null `speaker_id` and
requires the line to carry the tag. Guests cannot mutate and are sent to sign in; a read-only member
receives `403`. HTML mutations are refused with `406` before any write. CSRF protection applies to
all four mutation verbs.

`SceneEventsController` follows the same read-page/JSON-mutation contract as the presence tabs. Its
links are resolved through the request's authorized Universe → Story → Scene path, so a link belonging
to another Scene, Story, or Universe is a `404`. Create returns `201`, update and move `200`, delete
`204`; a draft-based universe remembers the change and returns `202`. An Event that is unknown or from
another Universe is a `404`, a duplicate link is a `422` model error, a missing `event_id`,
an unknown `direction`, or an update with neither editable field is a `400`, and an HTML mutation is
refused with `406` before any write. Move is the only way to reorder the links.

Documented per-action failures: a malformed `section_id`/`datetime` or foreign Scene Tag
assignment in the editor is a `422` re-render; a foreign or unknown grouping target, scene, Element,
dialogue turn, event link, presence link, or Character is a `404`; a missing or unknown `direction`, a create with
no `character_id`, or an update with neither field is a `400`. `SceneElementsController` has **no** read
action — Elements are read on Scene Details — so every one of its actions is authenticated and none of
them may be reached with an HTML request.

A move is a single transactional service call: the controller converts `direction=up|down` into the
neighboring target position and lets `PositionedResourceOrder` clamp and normalize, so a move at a
sequence boundary is a no-op with explicit flash copy rather than a partial write. An unknown
`direction` is a `400`, never a silent success.

Grouping is a different kind of change, so it is a different action: `ScenesController#group` posts
the chosen `scene_id` and `section_id` to `/scenes/group` (a collection route, so the workspace form
needs no client-side scripting) and resolves the Section through `@story.sections.find`. A Section from
another story or universe is a `404`. Both keys are required, and a blank `section_id` is the explicit
**Ungrouped** choice — `params.expect` rejects a blank scalar, so that one key is checked for presence
directly. The flash copy always states that the narrative position did not change.

## The list, the filter, and the ordering

A Story can hold hundreds of Scenes, so the canonical list narrows with a GET search area instead of
growing without limit. `SceneFilter` (`app/models/scene_filter.rb`) is the value object that owns this
list's keys: `q` (title and short description), `section_id` (a Section of this Story or the literal
`ungrouped`), `scene_tag_id` (a Scene Tag of this Story), `status` (one of `Scene::STATUSES`),
`scene_status_label_id` (one of this Story's custom status labels), `archived` (`true` for archived
Scenes only or `false` for active Scenes only), and inclusive in-world `from`/`to` **days**. Filters
combine with `AND`. It is a `ListFilter`, so the
contract it shares with every other workspace's filter — how a value is validated and dropped, what a
canonical query is, how a filtered list treats pending rows, and what an empty result says — is in
[`list_filters.md`](list_filters.md), not here. What is this list's alone:

- The filter never reorders, regroups, or renumbers. `Scene#position` is the only order there is, so
  this list has no sort control; a workspace that offers one is making a different decision, in
  [`list_filters.md`](list_filters.md#what-this-contract-does-not-decide).
- A filter value is validated against the already-loaded story-scoped lists or, for `status`, the
  code-owned vocabulary, so a foreign or unknown value is dropped and reported instead of reaching the
  query. The tag filter narrows through the scoped inverse association
  (`SceneTag#tagged_records.select(:id)`), so it cannot disclose another Story's scenes. The custom
  label filter is validated against this Story's loaded labels, and an unknown archive value is
  dropped like any other unusable filter value.
- The position badge, the story total, and the Move boundary state come from the whole sequence — one
  aggregate query (`COUNT(*)`, `MIN(position)`, `MAX(position)`) — never from the filtered rows, so a
  narrowed list cannot mistake its first visible row for the first scene of the Story.
- The index redirects a form submission once (`302`) to the canonical query, and the recognized keys of
  a `move` or `destroy` are carried back to the same list. Both come from `FilteredListQuery`; the one
  thing it cannot know is where this list's own URL is, which is `ScenesController`'s
  `#filtered_list_path_with`.
- The two empty states are this list's own words: a Story without scenes says **No scenes yet** (and
  only a writer is told to add one), while a filter matching nothing says **No scenes match these
  filters**, repeats the active filters, and offers **Clear filters**.
- Add a new key in `SceneFilter::PARAMS`, in the form, and in the helper that labels it — not in a
  controller condition.

The page states that the order is the order the story is told, not in-world chronography, and that a
section group only organizes a scene. Move up/Move down are real `button_to` forms that post
`direction=up|down`, are keyboard operable, and are disabled at the boundaries. Section assignment is a
separate action that changes only `section_id` and never touches `position`. Do not add a second
ordering path or a drag-only control.

A Scene's **Element** sequence follows the same rules inside its own Scene, except that its endpoint is
JSON-only: there is no Turbo form to follow, so the visible Move buttons are issued by
`modal_form_controller.js#move`, which `PATCH`es the same `move` action and then performs the same-URL
refresh a save performs.

## Moving between Scenes

Scene Details opens and closes with the same **narrative rail**: the two Scenes on either side of this
one in the Story's telling order. The top rail sits below the workspace tabs, above the Elements; the
bottom rail follows the drafting contract. Both are read-only, both render for every access level, and
neither is a write path, so a guest and a read-only member see exactly the links a writer sees.

- **The rail always follows the whole Story.** It never reads a filtered list's query, and it never
  means "next matching Scene". A filter narrows a list; it is not a second narrative order, so walking
  only matching rows would silently skip Scenes the reader cannot reach. The header's position
  sentence and every rail meta line name the whole sequence, and **All scenes** remains the canonical
  list.
- **The neighbours come from `(position, id)` within the Story.** `ScenesController#adjacent_scenes`
  reads `@story.scenes` before and after the current pair, so another Story's or Universe's Scene can
  never be named and the canonical tie-break is preserved. The association's default scope excludes a
  soft-deleted Scene, and no filter is carried into Scene Details.
- **Each link names what it opens.** The direction, the neighbour's title, and its whole-story position
  with its Section path or **Ungrouped** are all visible, and the link's accessible name carries the
  direction, position, and title. The top pair carries `rel="prev"`/`rel="next"`; the bottom pair is the
  same destination without the document relationship.
- **A boundary is text, not a disabled control.** The first Scene says **Start of the story** and the
  last says **End of the story**, each with its position, rather than drawing a dead link that might
  appear to work later. A Story with one Scene says so once, and the bottom rail is omitted because
  there is no second destination to offer.
- **The rail is not a second ordering path.** It creates no record, changes no `position`, and has no
  mutation route or form. Moving a Scene still happens only through the Scenes list or board's
  **Move up**/**Move down** controls.

## Narrative order beside the Timeline

The **Narrative order** entry in the Story analytics block of the left sidebar
(`GET /u/:universe_slug/s/:story_id/narrative_order`) is a signed-in, read-only comparison of the
Story's `Scene.position` sequence with the Universe Timeline. `NarrativeOrdersController#show`
resolves the Story through the request's `Current.story` and builds `TimelineLayout` over the
universe's Events, so the page cannot disagree with the Timeline about Event order. It has no
mutation route, no form, and no stored result. The design reasoning is in
[ADR 0037](../adr/0037-compare-narrative-order-with-the-timeline-read-only.md).

The entry is the one signed-in destination in the Story analytics block: a guest is sent to sign in
and is not shown the entry. After authentication the ordinary universe read rule applies — any
signed-in reader may open it on a public universe, and a private universe keeps its
owner/membership rule. It is a destination of its own rather than a tab of the Scene workspace, and
`_left_sidebar.html.erb` renders it only for a signed-in reader.

**A conflict is one Scene, not a disagreement between the two orders.** `Scene.position` orders
telling and the Timeline orders happening, so a reversal is a flashback, a parallel thread, or a
cold open, never an error. The page reports a conflict only when a Scene links Events with a known
start or end and the Scene's own `datetime` falls outside **every** one of their intervals — before
every start or after every end. A time inside any linked Event is consistent with at least one fact
the Scene records; a `datetime` with no Event link, and an Event with no dates, claim nothing to
disagree with. The Event supplies the timeline place; the `datetime` is shown beside it and is never
used to move it. Nothing is rewritten, normalized, or resolved.

**A Scene is placed by the earliest of its Events the Timeline can place.** A Scene with no Event link
is *unlinked*; a Scene whose Events all lack a place is *unsequenced*. The link order breaks a tie
between Events in the same Timeline row. Both unlinked and unsequenced end the current *run*, so the
next placed Scene starts a new run and is labelled **First in this run**; the comparison never reaches
across a gap. Inside a
run the step is **Later**, **Earlier**, **Same time** (the placement Events share a simultaneity group), or
**No known order** (the same row, different groups). `TimelineLayout#layer_for`, `#placed?`, and
`#same_group?` are the read-only authority for those facts; do not recompute them in the view or the
controller. The left column lists every Event the Scene links, in the Scene's own order, so the
placement Event is never the only one named.

The page shows the whole Story and the whole Universe Timeline: no filter, sort, or pagination,
because a narrowed sequence is not the telling order and a filtered Timeline is not the Timeline.
The right column is the Timeline's own rows with the narrative positions of this Story's Scenes
attached; Events this Story never depicts stay visible but secondary, and Events with no recorded
time sit in a separate **No recorded time** group instead of an arbitrary numbered row. The left
column is the whole narrative sequence with each Scene's own time and step. Pending draft changes
are not projected: the page reads saved records, like the Timeline.

The page has two views of that one comparison, each with its own URL: the side-by-side **List**
(the default) and the **Chart** (`?view=chart`). The chart draws the same Scenes instead of listing
them. Both columns hold every Scene, so both counts are the Story's Scene count: the left column is
`position` order, and the right column is the same Scenes sorted by their placement Event's Timeline
row and then by `position`. A Scene the Timeline cannot place keeps narrative order in a band below a
dashed rule; it is drawn rather than dropped, because a chart that left it out would claim a shorter
Story. One line joins a Scene's two bars, so a line that crosses the field is a reversal — a
flashback, a cold open, or a parallel thread — and never a call about intent. At rest the lines are a
light rule; pointing at or focusing a bar lifts that Scene's two bars and its line and shows its facts
in the panel below the chart. `NarrativeChartLayout` owns the column order, the coordinates, and the
connector paths, so the view sorts nothing, and each bar is a link whose accessible name gives its
own column's position, the Scene, and the step. The chart is read-only like the list and is the same
Story and the same Scenes: its right column is the chronological order of **this Story's** Scenes,
not the Timeline's Event list, so an Event no Scene depicts has no bar here. The List view stays the
complete Timeline reading and the text alternative. The chart's design reasoning is in
[ADR 0048](../adr/0048-give-the-narrative-order-comparison-a-chart-view.md).

## The Story-wide Scene matrix

`GET /u/:universe_slug/s/:story_id/scene_matrix` (`SceneMatricesController#show`) is the whole Story as
a table: one row per Scene in `(position, id)` order and one column for each fact the Story already
stores on it — Section path, Scene Tags, point of view, in-world time, linked Events, Element count,
word count, and participant count. It is the table counterpart to the Appearance grid, reached from
the **Scene matrix** entry in the Story analytics block of the left sidebar, and it is a **read**: no
form, no mutation route, no CSRF surface, and no stored result. Its only script is the shared
`analytics-navigation` controller, which scrolls and marks a jump and changes no row.

- **Rows and columns are the whole Story.** There is no filter, sort, or pagination: a narrowed matrix
  is not the Story at once, and `Scene#position` stays the only order. Section grouping is a column,
  never a second grouping of the table, because grouping does not change the telling order.
- **Every fact is already stored.** `SceneMatrix` preloads each Scene's Section, point of view, Scene
  Tags, and Event links; the Element and participant counts are one grouped query each; and the prose
  column is `WordCounts#for_scene`, the per-Scene reader over the Story's existing totals. A Story of
  hundreds of Scenes costs the same number of queries as a short one.
- **Presence is the union, not a sum.** The participant count is `SceneParticipants.counts_by_scene`,
  so it is the same number the Characters tab, the Scenes list, and the Appearance grid report. A
  Character who both participates and speaks is counted once, and a prose mention never adds to it.
- **An absent fact is stated, not left blank.** An untagged Scene says **No tags**, one with no
  recording says **No point of view recorded** or **No in-world time recorded**, and one with no link
  says **No events linked**. A zero count is a real measurement and stays a number.
- **Every row links out rather than editing in place.** The Scene title opens Scene Details, and each
  linked Event opens its own Universe page. The page never becomes a second editor with its own
  validation; writing stays on the ordinary draft-backed Scene form.
- **The matrix carries the Appearance grid's navigator.** **Jump to** lists its Scenes and the
  Sections that hold one; a Scene or Section goes to its row. The frame scrolls sideways, the header
  row stays below the fixed navbar, and the live readout counts what is outside the viewport. The
  control, its refusal to narrow, and its print behavior are documented once with
  [the grid](appearances.md#navigating-a-wide-grid).
- **Access follows the Story.** A guest may read a public Universe's matrix, a private Universe keeps
  its owner/membership rule, and another Universe's Story is a `404`. An empty Story says **No scenes
  yet**, with the writer's copy offering the first Scene and the read-only copy not doing so.

The table is its own accessible equivalent, and its painted rules are in
[visual_design.md](../visual_design.md#scene-matrix).

## The Story-wide Scene planning board

`GET /u/:universe_slug/s/:story_id/scene_board` (`SceneBoardsController#show`) shows the Story's shape
as columns: every Section in the Story's tree order, plus the **Ungrouped** column, with each column's
Scenes as cards in `Scene#position` order. It is the second tab of the Scene workspace, reached from
`StoryWorkspaceHelper#story_workspace_tabs` beside the Scenes list, and it has no record and no
mutation route of its own: a card posts the same `ScenesController#move` and `#group` actions the
Scenes list and the Sections workspace already post.

- **The columns are the whole Section tree, even when a column is empty.** A Section with no Scenes
  keeps its column and says **No scenes here**, because an empty column is where the next Scene goes;
  dropping it would hide part of the outline. The **Ungrouped** column is always last, so a Scene
  with no Section can never fall off the board. A Story with no Scenes at all gets the same **No
  scenes yet** empty state as the list and the matrix.
- **Grouping is a column, never a second order.** Each column keeps its Scenes in the Story's
  narrative position, so the board never sorts by title or renumbers anything.
- **The board's copy separates the two operations.** Its intro says a card's number is the Scene's
  place in the Story's narrative order rather than in its column, that the arrows move it in that
  order across every column, and that changing its section only moves the card to another column.
  Each writer's arrow pair sits under a visible **Narrative order** label, and the disclosure is
  **Change section only**, because an arrow beside a column otherwise reads as moving the card
  inside that column.
- **The board reads less than the matrix.** It draws only the Section tree and the Story's Scenes, so
  it does not pay the matrix's Element, word, and participant counts for cards that show none of
  them. Both pages read the same stored records.
- **A writer's card carries the existing move and regroup controls, never a new write.** Move up and
  Move down post `direction=up|down`; the Move control is disabled at the whole sequence's real first
  and last positions, exactly as the list disables it. **Change section only** is a native disclosure
  holding a Section selector and a **Save section** submit that posts `scene_id` and `section_id` to
  `group`, so regrouping changes only the grouping and never the narrative position. There is no drag
  gesture, no in-place field editing, and no client-side scripting; a read-only member and a guest
  see the same cards with no controls. A card that edits a field is the ordinary draft-backed editor.
- **A mutation returns to the workspace that posted it.** Both forms send
  `return_to=scene_board`, and the controller recognizes only that named destination; an unknown
  value falls back to the action's ordinary destination, so the parameter can never name a URL. In a
  draft-based universe the change is remembered and the ordinary referrer returns the author to the
  board.
- **Every destination is a link.** A Section heading opens its Section page, and a card's title opens
  Scene Details with the Scene's 1-based position pill. No control exists only on hover.
- **Access follows the Story**, exactly as the matrix does: a guest may read a public Universe's
  board, a private Universe keeps its owner/membership rule, and another Universe's Story is a `404`.

The board's painted rules, including the scroll region, the sticky column headings, and the card
controls, are in [visual_design.md](../visual_design.md#scene-board).

## Elements

`SceneElement belongs_to :scene`; it is an ordered child component rather than a standalone navigable
content model, so it has no public slug requirement, and it is flat rather than hierarchical. Its
`kind` is `narration` or `dialogue` — **never** a column named `type`, which Active Record reserves
for single-table inheritance — and both the model validation and a database `check_constraint` enforce
the pair. `name` is required and labelled **Title**, `body` is optional and labelled **Content**, and
`position` is flat and contiguous inside its own Scene. `position` is deliberately **not** a permitted
form field: the Move controls are the only way to order Elements.

The Element list and its modal render on Scene Details (`scenes/_elements`), because the Scene above
it already carries identity, references, and tags; splitting the prose onto a second page would add
navigation without adding meaning. **It is the page's first substantive block, above the identity
card**: Scene Details is where a writer returns to write, and prose that sits below a dozen reference
facts is prose a writer has to scroll to. The identity facts remain on the same page, below the
prose, and the drafting contract still closes it. Each row's kind badge is followed by that kind's
own measure: a Narration reports its stored word count and a Dialogue reports how many spoken lines
it holds. Both numbers come from records the page already loaded. A Scene may hold any number of
Elements, including none, so the empty state says so instead of implying a Scene is unfinished.

**Editing is a visible control on every row**, beside its Move up/Move down buttons, rather than an
entry in the row's overflow menu; Delete stays in that menu, because it is destructive and is not
what a writer reaches for mid-draft. The button is short and its accessible name carries the Element,
so a reader of the page's control list hears "Edit The hollow tree" rather than six identical
"Edit" buttons.

**Narration and Dialogue are the same editor with two different sets of rules**, so the modal reads a
required **Title**, a **Scene element type** selector, and, for Narration only, an optional **Content**
textarea. A Dialogue has no Content field: its prose is its ordered turns, so the Dialogue-only turn
fields are hidden for Narration and Content is hidden for Dialogue. `scene_element_form_controller.js`
and `scene_turns_controller.js` own that presentation; the server is what enforces it.

The Content field is sized for long-form prose rather than for a form value: ten rendered rows, a
minimum height, and `field-sizing: content` where the browser supports it, so the field grows with
the paragraph instead of scrolling inside five rows. On viewports below `sm` the dialog is
full-screen, which gives a phone's on-screen keyboard room above the text. **Dismissing an editor
whose values have changed asks before the text is discarded** — Scene Elements is the one editor that
opts in to the shared controller's guard ([conventions.md](../conventions.md#views---three-patterns)).
The comparison is against the values the editor opened with, so an author who reads a stored Element
and closes it again is not asked, and every other modal editor still closes on Cancel without a
confirmation. A rejected save keeps everything the author typed, in place, with the errors in the modal.

`SceneDialogueTurn belongs_to :scene_element` and records one line's optional same-Universe
`speaker`, optional plain-text `body`, optional `parenthetical`/delivery note, and flat contiguous
`position` within that Element. A turn with **no** speaker is a **non-character speaker**: the line
itself carries the tag (`review-chair: …`) and the row contributes no Character to participation. It
has no URL, public slug, or independent Universe; its Universe is resolved through
`scene_element → scene → story → universe`. **The turns are the Dialogue's cast**: there is no separate
block-level speaker list, so the cast cannot disagree with the lines it describes, and a Dialogue with
no turns yet is a valid empty block. A Character turn contributes to derived speaker participation and
appearance, with duplicates collapsed to one Character/Element; it never creates a `SceneCharacter`
presence link. `position` is not a form field; only the editor's Move up/Move down operations change
turn order. The table, manifest reference, and validation details are in
[data_model.md](../data_model.md).

The ordered turns are edited inside the existing **Elements** modal, not on a new page. A new Element
must first be saved as Dialogue so it has a scoped id; reopening it then exposes the turn editor. The
modal shows each turn's speaker, line, and optional delivery note, and supports adding a turn, editing
those three fields, and moving a turn up or down, with sequence-boundary moves disabled. The speaker
picker ends with **Non-character speaker**; choosing it stores no Character and the author writes the
speaker tag at the start of the line. Switching an Element to Narration hides the turn entry fields
while keeping existing turn rows available to remove;
the server refuses to save Narration while any turns remain. Turn mutations use the nested JSON-only
endpoints and server-provided scoped URLs. A saved turn is appended to the open list from the response,
so writing a conversation does not close the editor between lines. A draft-based Universe returns only
a receipt, so its row is appended as a clearly badged **Saved to draft** row with no move/edit/delete
controls until the draft is applied. Editing, moving, and deleting a turn keep the page-refresh
contract, and derived participation is refreshed with it. Every visible label, confirmation, and
empty/save-first message is localized. A turn reads as one sentence — **speaker**: line (delivery
note) — with its actions as icons at the right edge, so a long line wraps without pushing the
speaker or the controls out of place.

A registered Character name written in an Element body is marked on Scene Details by the prose mention
index, which is a separate read and never creates presence; its rules are in
[mentions.md](mentions.md). The marking survives an edit: a successfully saved Element refreshes the
list from the server, so the same index marks the new prose.

In a draft-based Universe, saving an Element is **remembered rather than written**, and the refreshed
Scene Details page states that in its own flow and links to the draft. The Elements list has no pending
row of its own to badge — a remembered create has no id, a body, or a position to show — so the alert
is what tells the author their prose is waiting rather than missing. See
[architecture.md](../architecture.md#response-formats-per-controller) for the flash entry both response
flows leave.

## Participation is a union, never a sum

This is the single most repeated rule in the Scene system, and it is one rule:

- `SceneCharacter belongs_to :scene` and `belongs_to :character` and carries a nullable free-text
  `role`, so it is a join model rather than a HABTM association. A blank role means no role and is
  never checked against a vocabulary.
- `SceneItem belongs_to :scene` and `belongs_to :item`, and `SceneLocation belongs_to :scene` and
  `belongs_to :location`, with the same nullable free-text `role` and the same same-Universe rule. They
  are join models for the same reason.
- Participation has **two independent sources** and nothing merges them into one stored row: an
  explicit `SceneCharacter` link, and a Character who speaks in one of the Scene's Dialogue Elements.
  Speech is derived from the line-level turns. `SceneParticipants` reports the union — a Character who
  both participates and speaks is one participant, never two. Never create a presence row for a
  speaker, and never add the sources together for a count.
- Speaking is **not** a presence link: it never creates a `SceneCharacter` row. A non-character
  speaker names no Character, so it contributes neither a participant nor an appearance.
- `SceneAppearances` is the same union in the reverse direction, and adds each Event link as a
  third source, so it is also a union and never a sum.

The Story-wide grid that reads this union beside the prose mention layer is in
[appearances.md](appearances.md).

The Characters tab (`/scenes/:id/characters`) is a real read page — a guest and a read-only member see
exactly what a writer sees minus the controls. Its rows are one per Character in the union, ordered by
name: a stored `SceneCharacter` link labelled **Participant** showing its role or **No role recorded**,
and a Character who only speaks labelled **Speaks in N element(s)** and naming the Elements, with no
add/edit/remove menu at all, because there is no stored row to act on. A Character who is both carries
both labels on a single row. A duplicate is the model's uniqueness error rendered in the modal rather
than a hidden option, since a stale page or a second window can submit one anyway. Removing a link
never removes a Character, and never changes who speaks in an Element: those are separate links with
separate consequences.

`/items` and `/locations` follow the same page shape — a read page whose mutations are JSON-only — with
one difference that follows from the domain: neither an Item nor a Location has a derived second
source, so there is no union to reconcile and no row without a link. Every row is a stored link, and
the row list, the page count, and the count a mutation changes are the same rows. The Locations tab is
plural and hierarchical, so each row carries its full ancestor path from `LocationPaths` and the picker
is depth-indented in root-first order. Both tabs offer every Universe Item/Location, because those
records are shared by every Story in the Universe.

The **Events** tab (`/scenes/:id/events`) is the Scene's link to the Universe's shared Events. It is a
real read page — guests and read-only members see the same list without the controls — and its rows are
the Scene's `SceneEvent` links in their own order, each naming the Event and the author's role or **No
role recorded**. **Add event** opens the shared editor with a picker of every Universe Event and an
optional free-text role; a row can repoint its Event, edit the role, move up or down, or be removed. A
Scene may depict any number of Events, and the same Event may be depicted by any number of Scenes;
neither side copies the other. Removing a link deletes neither the Event nor the Scene and never
touches the Scene's `datetime`. The role is never a vocabulary, and the picker offers every Event
rather than hiding the ones already linked, so a duplicate submitted by a stale page is an ordinary
`422` rather than a missing option. The links reach the Universe through their Scene, so only the
Scene's own tabs can change them.

The **Tropes** tab (`/scenes/:id/tropes`) has the same page shape and mutation contract, but its rows
are catalogue assignments rather than shared universe records: it lists only the references this Scene
carries, with each one's description, craft note, source, and context note. **Add trope** opens the
shared editor with a picker of the whole code-owned catalogue (alphabetical and searchable) and an
optional context note; a row can re-annotate or withdraw its assignment. A new Scene has no
assignments to show, so the tab's empty state points at **Add trope** rather than at the Scene editor.
The catalogue, the Story-level annotation that remains on the Story form, and the annotation rules are
owned by [Tropes](tropes.md).

Every one of these modal tabs must wrap `data-controller="modal-form"` in a wrapper element that
contains the modal **and** every control that opens it, because a Stimulus target outside the
controller's element is not a target and the editor would silently never connect.

## Path value objects

`SectionPaths`, `SceneTagPaths`, and `LocationPaths` are value objects, not tables. Each turns one
ordered list into every root-first ancestor path and the depth-indented selector options, so neither
the Scenes list nor the Sections workspace walks ancestors per Scene. Preloading an arbitrary tree
depth with `includes` is not possible and `ancestor_chain` would query per level per Scene, so list
pages build the index once instead.

## "Appears in scenes" traces a record forward

The Character, Item, Location, and Event details pages each end with an **Appears in scenes of
&lt;Story&gt;** section, the reverse of the Events, Characters, Items, and Locations tabs. It is deliberately not a new workspace: the same
links would be broken if it were. `SceneAppearances` reports the **union** of a stored presence link, a
derived Dialogue speaker, and an Event link — one row per Scene, never a sum — ordered by Scene
`position`. A row is labelled with the reason(s) it appears, so **Linked**, **Speaks in N element(s)**,
and **Depicted** are never collapsed into a single word, and a role is only ever shown for a stored
link. The whole section is read-only navigation, so it renders for every access level: the Scenes it
points at are readable by exactly the people who can read the record it is attached to, and every link
carries an explicit `story_id` because a Scene has no Universe-level URL.

The section is scoped to `Current.story`. With no Story selected there is nothing to list, so the
section says so and offers the story list — the same explicit selection the sidebar asks for, never a
fallback to the Universe's first Story.

A Location's details page adds one step to this: its **Who is here** section names the participants
and factions of each Scene that happens there. That section is owned by
[features/locations.md](locations.md); it reads the same participation union and adds no second way
to record presence.

## The Sections workspace's ungrouped block

The Sections tree shows a Section's `short_summary` as the row's second line, with references
reduced to record names and never links; a Section with none keeps a one-line row. The Section
page shows the same summary under its title and keeps the full description as a fact. The
shared taxonomy editor opens in the wide, scrollable dialog the other record editors use and
reads name, tags, parent, short summary, description, photo in that order.

The Sections workspace keeps its taxonomy tree and adds an **Ungrouped scenes** list below it: only
the Scenes that belong to no Section, in canonical narrative order, because a grouped Scene is read on
its own Section's page. The badge above that list states how many ungrouped Scenes it holds
(`scenes.grouping.count`, a pluralized label rather than a bare figure or an appended "s"), and the
move form offers only the
ungrouped Scenes of that list: the form belongs to the Ungrouped block, so a grouped Scene is
regrouped from its own Section's page through the editor's Section selector instead. The form is not
rendered at all when nothing is ungrouped. Drag-and-drop is not offered, so the move is always
available by keyboard and on touch. Read-only members and guests see the same list with no controls,
and the tree's read-only empty state has its own copy, so a read-only member is not told to add or
drag records.

## Writing status

Every Scene carries one fixed status: **Draft**, **Revised**, or **Final**. The value is one of
`Scene::STATUSES`, a new Scene starts as `draft`, and the model's inclusion validation and a database
check constraint keep an unknown value out. The status is an author-chosen writing label; it never
changes `position`, grouping, participation, or prose.

The Scene editor offers the status beside the title and description, Scene Details states it as a
fact, and every row of the Scenes list carries the matching badge. The Scenes filter accepts
`status`, validates it against the same code-owned vocabulary, and reports an unknown value like any
other unusable filter value. The list's status badge is informational; the list is never silently
narrowed to final Scenes.

The export's **Final scenes only** choice reads this status to decide which Scenes print. It is
independent of the export scope, defaults to off, and is owned by [Exports](exports.md#scene-status).
The bearer-token Scene API returns `status` in its JSON and accepts it on create and update alongside
the other Scene fields.

### Custom status labels

A Story may define any number of `SceneStatusLabel` rows, each with a required name and slug unique
among its live labels within that Story. They are managed at
`/u/:universe_slug/s/:story_id/scene_status_labels` (`SceneStatusLabelsController`): the index lists
the labels with Scene counts, a label's Details page lists its Scenes in narrative order, and create,
update, and destroy are JSON-only and draft-aware like Plots. The Scenes list and the Scene editor link
to that workspace. A label is optional on a Scene and must belong to that Scene's Story; a foreign or
unknown label is a validation error on the form and a `422` on the API. Soft-deleting a label clears
it from every Scene that carried it while leaving each Scene's fixed status, prose, and assignment
intact. The label appears beside the fixed-status badge on the Scenes list and Scene Details and is
filterable by `scene_status_label_id`. The fixed `draft`/`revised`/`final` vocabulary is unchanged.

### Archive

`Scene#archived` is a separate boolean, never a fourth status and never a soft delete. An archived
Scene stays in the Story's narrative order, list, board, matrix, Scene Details, API JSON, and backups,
with an **Archived** badge, and keeps its fixed status, custom label, prose, and participant links.
`Manuscript` excludes archived Scenes before it assembles the Section tree and prose, for every
export scope and whether or not **Final scenes only** is chosen. The Scene editor carries the checkbox,
the filter accepts `archived=true|false`, and the bearer-token API returns and accepts `archived`.
Archiving changes neither the writing status nor the narrative position. The story-interchange
directory does not carry the archive flag or custom status labels; an imported Scene starts active and
unlabelled. The Universe backup's data dump does carry both columns and the label table.

## The editor and its tabs

Scene Details (`/scenes/:id`) is the canonical, inspectable page: it renders the Title, narrative
position, writing status (with its custom label and archive state when present), Section group, Scene
Tags, linked Events, formatted in-world time, point of view, and story context for writers, read-only
members, and guests, and gives only writers an **Edit scene** action. The short description is deliberately not printed there; it stays on the record, in
the editor, and in the Scenes list. When the browser's drafting contract preference is **Show**, the
drafting contract closes the page in its own section below the Elements, because it is the writer's
note about the scene as a whole rather than an identity fact. Its stored Markdown is rendered as
Markdown — a bullet line is a list row, and a `[[kind:slug]]` reference is the same link a record
description makes — instead of printing the source block verbatim. When the preference is **Hide**
the section is absent entirely, and nothing else on the page changes. The form lives once, at
`/scenes/:id/edit`
(`scenes/_form`, reused by `new`), so there is no second edit surface and no second form for the same
fields. The editor's workspace tabs go
through `shared/_content_tabs`: **Scene Details**, **Events**, **Characters**, **Items**, **Locations**,
and **Tropes** are all live links, each its own canonical page. A tab is never a link to a route that
does not exist and never an in-document Bootstrap pane.

The Scene form opens on the title, photo, short description, the fixed **Status** selector, the
optional **Custom status label** selector with its link to the label workspace, the **Archive this
scene** checkbox, and the **Section** selector (with **Ungrouped** and depth-indented Section names),
because grouping is the one optional choice a new Scene usually makes at creation. Every other
optional field sits in a
native `<details>` disclosure whose summary names the field and states what is stored — a tag count,
the in-world time, the point-of-view character — so a closed group still answers the question. A
group opens itself when one of its fields was rejected, so the error summary never points at a
control hidden inside a closed group. The disclosures work without JavaScript, and each searchable
picker keeps the native multiple `<select>` underneath, so the same form still submits when the
script does not run. While the browser's drafting contract preference is **Show**, the **Drafting
contract** textarea is the first group and keeps the author's scene note as written; when the
preference is **Hide** the group is absent, so the note can be neither seen nor edited there, and an
update leaves the stored column untouched. **Scene tags** holds the searchable multi-select with
root-first tag paths, **Plot arcs** holds the Story's plots, and **In-world time** holds the
`datetime-local` field. Each field has copy stating what it does *not* do. **Events** holds a
searchable multi-select of every Event in the Universe, so a Scene can link the Events it depicts
directly from the editor; a blank choice removes the Scene's links without deleting the Events. The
field carries the links themselves, not their role or order, which stay on the Events tab. A
create-only **Create an event from this scene** checkbox saves one new Event named after the Scene,
timed by the `datetime` field when one is set, and links it. Trope references are deliberately **not**
a field of this form: the full catalogue is too long to stack there, so the **Tropes** tab lists
only the references the Scene carries and offers the rest through its editor's picker.

`Story#menu_scene_count` uses its own cache scope (`Story::SCENE_MENU_COUNT_SCOPE`, referenced by
`Scene` itself) so it never overwrites `menu_section_count`; `Scene` declares
`invalidates_menu_counts_for :story, cache_scope: Story::SCENE_MENU_COUNT_SCOPE`.

The editor's **Point of view** group holds the optional selector — the universe's characters plus
**None** — and names the character whose perspective presents this scene. It is separate from who
takes part and who speaks: choosing one does not make them a participant, and it does not say which
lines belong to whom. Clearing it records no point of view rather than choosing nobody.

## Counts on the list

The Scenes list shows an **Element** count and a **Characters take part** count. They are read for the
whole page in grouped queries — never one query per row — and the participant count unions explicit
links and turn speakers exactly as the Characters tab does. Each row also
carries its writing-status badge, its custom status label when one is assigned, and an **Archived**
badge when the Scene is archived. Item and Location counts are deliberately absent: they would need
one extra grouped query each per page, and the three workspace tabs are the place that detail
belongs. Do not render placeholder counts for them.

## Word counts

A Story's prose is Element Content plus Dialogue turn lines. Each of those records stores its own
`word_count` (`WordCountable`, recomputed on every save), so no page loads a body to draw a number.
`WordCounts` sums those stored columns with four fixed queries per Story and answers two
questions: the Story's whole total, including ungrouped Scenes, and each Section's total, which
includes every descendant Section's Scenes because a parent Section is how a chapter groups its
parts. The Sections tree shows a Section's total on its row, the Section page states it as a fact,
and the Story page states the Story's total in the structure card. Element titles, turn
parentheticals, Scene descriptions, and Section descriptions are **not** counted; only prose bodies
are. `bin/rails word_counts:recount` fills the stored counts for records that predate the column.

A Story may also carry an optional `word_target`, a positive whole number of words entered in the
Story form. The structure card then draws a progress bar and a `written of target` sentence from the
same `WordCounts` total; the target is the only stored value, and it never becomes a second count.
The bar caps at 100% while the sentence keeps the real total, so passing the target remains visible.
A Story without a target shows no bar, and only a writer is offered the link that sets one.

## The deletion contract

It is asymmetric, and the asymmetry is deliberate:

- Scene-owned **Elements** and **presence links** (characters, items, locations) cascade with Scene
  or Story deletion; an Element's dialogue turns cascade with it. Scene Tag *definitions* are removed
  with their Story.
- A Scene's **trope assignments** survive a soft delete, so a restored Scene returns with them, and
  are removed when the Scene is hard-destroyed. Removing one from the Tropes tab hard-deletes that
  assignment and frees the same catalogue reference for that Scene again; the shared catalogue and
  any other Scene's assignment are untouched.
- **Join-table rows are deliberately retained**, not cascaded: a Scene's Scene Tag assignments and a
  Character's tag assignments survive a soft delete. That is what makes a **restore** complete — the
  record returns with its tags intact — and it is why `soft_delete` walks only the `soft_deletes`
  list and never touches a HABTM join table. ADR 0007's Decision section was written against the
  hard-delete contract and predates this; the divergence is recorded in that ADR's dated execution
  notes.
- Deleting a **Section** clears Scene references (`section_id` nullified) and deleting an **Event**
  clears the temporal reference, while preserving Scene narrative order. Neither removes a Scene.
- Deleting a shared Character, Item, or Location soft-deletes its presence links in addition to the
  existing model-dependent behavior, and never removes a Scene. A Character's tag assignments and the
  Dialogue turns that name it are retained, for the restore reason above. A hard destroy removes turn
  rows that reference that Character, rather than leaving an orphaned FK.
- Event retains its existing child and temporal-referrer cleanup.

A soft delete follows the shared rules in [data_model.md](../data_model.md#soft-delete): a deleted
Scene is hidden from every ordinary query, its Elements and presence links are soft-deleted with it,
and the positioned controller normalizes the remaining siblings in the same transaction. A Scene or
Element deleted **outside** that controller — a console, an import, a cascade — is normalized by the
model instead, on the same three moments every positioned record uses; the rule for which is in
[data_model.md](../data_model.md#hierarchies--positions). The exact
confirmation copy is in [ADR 0007](../adr/0007-story-owned-scenes-and-elements.md) and must not be
replaced with only "Delete {record}?" merely to save space.
