# Navigation

The navbar and the two workspace columns: what they contain, in what order, and why. The visual
system — tokens, hues, breakpoints, the shell — is in [visual_design.md](../visual_design.md); the
routing rules are in [conventions.md](../conventions.md#routes) and
[architecture.md](../architecture.md#routing--url-generation-the-sharp-edges).

## Two-step scope selection

The whole interface follows one idea: a reader picks a universe, then a story, and everything
visible is scoped to that choice.

1. **No universe selected yet** (fresh login → the Universes index): workspace navigation is not
   rendered and the main column takes the full width. A guest gets the **public front door** on this
   route — a short statement of the continuity promise, the universe/story model, the collaboration
   rules, and the public universes that can be read without an account — while a signed-in reader
   gets the plain **chooser**, whose only task is selecting or creating a universe.
2. **Universe selected** (`Current.universe`): a 14.5rem workspace sidebar appears on large screens
   and as a left offcanvas below `lg`. At `xl` and above, a 12.75rem right utility sidebar is also
   visible, collapsible to a 3rem icon strip.
3. **Story selected** (`Current.story`): the left sidebar gains the **Story workspace** (Story
   overview, Sections, Scenes, Plots, Export) and the **Story analytics** block (Narrative order,
   Appearances, Scene matrix).

There is deliberately **no fallback to the universe's first story** — a story only becomes current when
the user picks it, and the remembered selection is cleared whenever an authenticated session starts
or ends. A universe may hold any number of stories, so "the first story" would be an arbitrary
choice among equally valid ones. Why is in [architecture.md](../architecture.md#request-lifecycle);
what the reader sees because of it is the explicit **None selected** state below. The top bar's scope
switcher reaches both lists from wherever the reader is; it changes how a choice is made, not the
two-step model.

## Top bar — `app/views/layouts/_navbar.html.erb`

The navbar is deliberately the brand, one scope control, one search box, and up to three actions. The
scope control is a **switcher**, not a pair of destination links: it states where the reader is and
opens the dialog that changes it. The search box issues **no query of its own**: it renders from
`Current`, from `Search::Scope`, and from what a reader types. The notifications bell does issue one,
and says why below.

- **Universe Maker** — the brand, and the landing page (`/`, the universes index). A guest sees the
  public front door there; a signed-in reader sees the universes they may open and creates one with
  **New universe**, so there is no universe picker in the top bar.
- **Scope switcher** — one button showing the current Universe, followed by the current Story when one
  is selected. It opens the scope-switcher dialog, which lists every universe the reader may open
  (`Universe.visible_to`) and every story in the current universe. A universe row links to that
  universe's page and a story row links to that story's page; the current universe and story are
  marked `aria-current="true"` with a check and **Current**, and a private universe carries a
  **Private** badge for a reader who may see it. Each story carries its stored description, because
  similarly named stories are otherwise hard to tell apart. The footer keeps **All universes**
  and **All stories** one click away. A universe row **never selects a story**: the universe page
  remains the full story list, and no story is implied. A guest's dialog lists public universes
  only. Below `lg` the top bar is collapsed, so the same dialog opens from the workspace bar's
  **Switch** button instead.
- **Search** — one GET form between the scope switcher and the actions, plus the dropdown that
  answers while someone types. See [features/search.md](search.md).
- **Draft** — the reader's own pending work, in `.navbar-actions` before the bell and, below `lg`,
  beside the toggler in `.navbar-mobile-actions`, rendered only where a draft can exist: a signed-in
  reader in a universe that remembers changes rather than writing them. It is one word and, when
  something is waiting, a count, and it links to the drafts list; it renders at **zero** as well as at
  any count, because it is also the way in and an entry that appears and disappears with a count needs
  an explanation whenever it is absent. It is the one statement of pending state that needs nothing
  opened — the right sidebar's panel and its **Pending changes** entry are behind the **Tools** drawer
  below `xl` and may be a collapsed icon strip above it, and below `lg` the actions row is inside the
  collapsed menu, which is why the same partial is rendered beside the toggler there. It is deliberately **not** in a page header, whose
  actions are about the page rather than about the universe. It states what is waiting and never
  whether an editing session is on: every mutation is remembered in this mode whether the reader
  pressed **Start editing** or not (ADR 0022), and its figure is the one `DraftPreview#count` that the
  universe page and the sidebar panel also read.
- **Notifications** — a bell dropdown in `.navbar-actions`, beside the account menu rather than
  inside it, and **rendered only for a signed-in reader**: there is nothing there addressed to a
  guest, and asking costs a query. It is server-rendered Bootstrap, which is why this feature added
  no Stimulus controller and no `test/javascript` case. What it shows, and the two rules that decide
  it, are in [conventions.md](../conventions.md#notifications); the figure also moves under a reader
  who is on another page, through the reader stream described in
  [Real-time updates](../conventions.md#real-time-updates).
- **Account** — the other action, a dropdown rendered for every visitor, whose **button states
  whether this browser is signed in**: a guest reads **Log in**, and a signed-in reader reads their own
  name, so the two states are told apart without opening the menu. The name is truncated at `8rem`
  with the full value in `title`, like the scope names, so a long name cannot push the bell out of
  the row. A signed-in reader sees their email, **Settings**, and **Log out**; a reader with the
  platform flag also sees **Import**, because replacing a universe is platform administration rather
  than a page inside one; a guest sees **Log in** and **Settings**. The menu button carries `.active`
  and `aria-current="page"` on the settings page.
- **Settings** — the platform settings page (`/settings`), inside the account menu in
  `.navbar-actions`, and rendered for every visitor including a guest, because its preferences belong
  to the browser rather than to a universe. It is deliberately **not** a **Configuration** link in
  the right utility sidebar. See [settings.md](settings.md).

The switcher is a control, not a destination: it carries no `.active` or `aria-current`, so it never
claims to be the page being viewed. Opening the dialog focuses the current universe, and its rows use
`aria-current="true"` because the current universe and the current story can both be marked; page
links elsewhere keep `aria-current="page"`. Bootstrap supplies the modal's focus trap, Escape key, and
backdrop dismissal. Nonfunctional dashboard links do not appear in the navbar at all; the right
utility sidebar is the intentional home for future placeholders.

## Left sidebar — `app/views/layouts/_left_sidebar.html.erb`

Renders only when `Current.universe` is present. It is one continuous navigation surface (not a stack
of cards) and becomes a left Bootstrap offcanvas below `lg`. It is ordered as two scoped blocks —
universe, story — and each block is a context header plus the section it introduces, so the reader
always knows which scope a link belongs to:

- **Current universe** context: the universe name. The top bar's switcher states the same name and
  opens the universe list, and the universe page lists the stories, so the context block stays a
  statement of scope.
- **Universe Bible**: direct links to Characters, Factions, Locations, Canon, Events, and Items. Canon is
  the universe's list of rules with an optional story owner, and its page contract is in
  [features/canon.md](canon.md). Characters opens its related record tabs (Relations and the derived
  Network, whose rules are in [features/characters.md](characters.md#interaction-network)); Items opens
  Ownerships. **Locations** opens the Locations workspace, whose other two tabs are **Routes** and
  **Map**, so those two have no sidebar entry of their own and the one Locations link stays current
  across all three tabs; the tab strip itself is described in [features/locations.md](locations.md).
  **Events** opens the Event workspace, whose second tab is the **Timeline**, so the Timeline has no
  sidebar entry of its own and that one link stays current across both tabs. Sections remain a
  single-record workspace.
- **Current story** context: the story name — or an explicit **None selected** state with a prompt
  when no story is current. The section/plot/scene counts and the description stay out of this block and
  live on the story's own pages.
- **Story workspace**: **Story overview**, **Sections**, **Scenes**, **Plots**, **Export**, in that
  order, when a story is selected; otherwise All stories plus `aria-disabled` placeholders and a
  prompt to select one. Creating a story belongs to the universe page (and the stories index), never
  to the sidebar. **Sections**, **Scenes**, and **Plots** are real story-scoped links with their own
  cached counts once a story is selected, and none falls back to the universe's first story.
  **Export** is the last entry and opens the Story's export options; its page contract is in
  [features/exports.md](exports.md). The Scenes entry stays current on the **Scene board** too,
  because both are one workspace and the board is its second tab rather than a separate sidebar
  entry.
- **Story analytics**: **Narrative order**, **Appearances**, **Scene matrix**, in that order, and
  only while a story is selected — each is a read of that Story, so the block is absent from the
  picker state rather than offering three dead destinations. **Narrative order** is the one
  signed-in entry: a guest is not offered a link that would only send them to sign in. The other two
  are guest-readable on a public universe. These pages are destinations of their own, not tabs of
  the Scene workspace.

Configuration is **not** in this column: this one stays about universe and story content only.

Real entries show `icon_text_count`; counts are aligned pills. Active entries use a 3px primary
inline-start edge and a soft primary background, with `aria-current="page"`. Placeholder entries are
flat gray with no hover emphasis, and nothing here depends on hover. The sidebar never gains a create
action: creation belongs to the page that lists the records.

## Right sidebar — `app/views/layouts/_right_sidebar.html.erb`

Renders only when `Current.universe` is present. It is a permanent 12.75rem column at `xl` and above,
and a Bootstrap `offcanvas-end` below `xl` (opened from the **Tools** button on the mobile workspace
bar). At `xl` and above its top control collapses it to a **3rem icon strip**, giving the writing
column back 156px; the control is not offered in the drawer, whose header already closes it. The
choice is a **browser preference** (`AppToolsRail`), like the theme and the language, and it is
rendered from a cookie on the first request so the rail never snaps width after load. Expanded is
the default. Collapsed, the intro, the panel's change rows, and the Inspector are hidden; every
entry keeps its icon, its accessible name, and a pointer `title`, and the pending panel keeps its
count as a pill so pending work is still stated. It is one continuous tools scope, so it opens with
a green-accented **Universe tools** context block and then the sections that follow it:

- **Configuration**: **Tags**, which opens the shared taxonomy workspace with **Universe Tags**
  selected by default and **Story Tags** for the story-scoped taxonomies, plus the universe
  **Members** access manager and the **Backup** download, both of which only admins see. The list
  itself is unconditional, so a guest or read-only member still gets **Tags** without an empty
  Configuration header.
- **Collaboration**: the reader's own pending work, which exists only in a universe that remembers changes
  rather than writing them and only for a signed-in reader. It is **a panel and a link**, in that order:
  the panel states how many changes are waiting and names each one with the action and the record, and
  the **Pending changes** entry below it leads to the drafts list. The panel exists because the link alone
  answers "where are they" and not "are there any" — an editor who is told their change was remembered
  would otherwise have to open the draft to find out whether anything is waiting at all. It is a **glance,
  not a second drafts page**: each row resolves the record its change names, so it is capped at
  `DraftPreview::PANEL_LIMIT` and the remainder is counted rather than dropped, and it renders at **zero** as
  well as at any count. The **Review requests** entry described below follows it, and nothing closes the
  group: its **Collaborators**, **Conflicts**, **Branches**, and **Forks** placeholders were removed on
  2026-10-05, because an entry with no route is noise rather than a promise, and **Collaborators** is
  reserved for the page that will replace it. The live block is first because it is the one a reader
  arrives at from the flash that told them their change was remembered; an editor who cannot find that
  change has no way to apply or throw it away. Its presence is **not** conditional on the reader having
  something pending — it is also how a reader reaches the drafts list, and a navigation entry
  that appears and disappears with a count needs an explanation whenever it is absent. The panel is its own
  `<li>` beside the link rather than around it, because the shared link partial is itself a list item and
  a `<li>` inside a `<li>` is hoisted back out by the parser. The **Start editing** / **Stop editing**
  control on the universe page is another way in, and it is the one that opens a draft; both belong to the
  universe workspace rather than to either sidebar.
- **Change history**: the universe's closed drafts, grouped by the day each one closed, and the
  third kind of answer in this group — not the reader's own work, not what a reviewer must decide, but
  what the universe already holds. It is gated on **admin**, because the page names every author who
  has closed a draft here, and it asks for the same reason the review queue does: a list of other
  people's work is itself an answer. It is additionally gated on the universe's collaboration mode being
  draft-based, because a `direct` universe remembers nothing and so has no runs to list — the entry
  could only ever lead to an empty page. Its figure counts **closed drafts**, applied and discarded
  alike, because the page groups by draft and a draft is the row it draws; it is **uncached**, for
  the review queue's reason, since it moves on the very request that ran an apply. Both of its rows
  are the ones `drafts/_change` already renders, and its day heading is the draft's `closed_at` rather
  than a change's own `created_at`, which is when it was first remembered and can be days earlier.
- **Collaborators**: who has changed this universe, each with the number of changes they remembered
  and their share of every change remembered here, and a per-person page that is the change history
  above narrowed to that author — the same
  `histories/_day` grouping and the same `drafts/_change` rows, with the author's own name omitted
  because the page's heading is already that name. It shares the history's two gates: **admin**,
  because the list names every author who has closed a draft here, and a draft-based collaboration
  mode, because a `direct` universe has none. Its figure counts **people** while the history's counts
  **runs**, which is the whole reason these are two entries rather than one filtered page: a reader
  has to be able to ask "how many of us have worked here" and "how much has happened" and get an
  answer to each. A collaborator is read from **closed drafts**, not from memberships — a member who
  has changed nothing has not collaborated, and a writer in a public universe never gets a membership
  row at all. A person who has not collaborated here is a **404**, not an empty page.
- **Review requests**: the reviewer's queue, and the one entry in this group that answers for the reader
  rather than about them. It is gated on **admin**, which is the whole of `review_requests`'s
  authorization (`review_requests`, `memberships`, `histories`, `collaborators`, and
  `universe_backups` are the controllers whose every action asks for `admin` rather than the
  `index`/`show` → `read` rule), because the queue names every author who has submitted something. It is **not** gated on the collaboration mode: the mode is enforced on the one
  control that can make a submission, so a submission made before a mode change is still a queue row
  somebody has to decide, and the queue is a page in every mode. Its figure counts **what is waiting**
  rather than what the queue holds, so decided and withdrawn submissions lower nothing a reviewer is
  being asked to do, and it reads at **zero** rather than disappearing — the entry is also how a reviewer
  reads who let a change through. That figure is **uncached**, unlike the left sidebar's counts: a
  decision has to be able to lower it on the page it redirects to, which a `MenuCountCache` entry could
  not promise for up to its TTL. It costs one `COUNT` over `review_requests.universe_id`, asked only by
  the readers who may see the queue.
- **Inspector**: page-relevant details beside Configuration and Collaboration — the selected story's section and scene counts, and a selected record's relations and ownerships. It renders at most five rows and nothing at all when the page has nothing useful to say, so it stays hidden rather than rendering an empty box. It replaced the Analytics and AI placeholder groups, which had no model or route behind them.

Configuration is about **the universe**: Tags, Members, and Backup. A platform preference belongs in
the top bar's **Settings** entry instead, because a theme is not universe state.

## Navigation entries are honest about what exists

Two rules apply to every navigation surface, and they are the reason the placeholders are rendered
the way they are:

- A tab or link is **never** rendered as a link to a route that does not exist. An entry with no
  destination is an `aria-disabled` placeholder whose `title` says why, and it is additionally styled
  as unavailable, so the visual state and the semantics agree. A tab is never an in-document
  Bootstrap pane either: every destination is a real request with its own canonical URL.
- Nothing a row offers is ever revealed on hover, and a placeholder therefore never looks like
  something to click. The reason, and the rest of the interaction rules, are in
  [visual_design.md](../visual_design.md#accessibility-and-interaction).

## What each block owns

The sidebar is the one place where color carries structure, and the three scope hues, their light and
dark values, and the rule that the story hue is a muted crimson rather than the danger red are in
[visual_design.md](../visual_design.md#theme-tokens). This document owns which block a given entry
belongs to, and the two rules above about honest placeholders and hover-free controls.
