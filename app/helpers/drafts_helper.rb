# Reading a remembered change, on a draft's own page, on the page that resolves a
# conflict, and in the lists around it.
#
# A change is the author's *statement of intent*, and this helper's whole job is to
# say what that statement is: which record it is about, what it would do to it,
# and what values it carries. What became of it is a separate fact with a separate
# source — `DraftChangeOutcome`, written by the apply that decided it — and this
# helper reads that too, but only where one exists. It does not infer an outcome
# from a version stamp: only the apply can know, and a page that guessed would be
# reporting a second answer about the same record (ADR 0019, ADR 0024).
#
# The same reading answers three kinds of page. A draft's own page prints a change;
# a list workspace has to say what the same change would do to *its* rows — a
# remembered create appears in the list it would have joined, a remembered edit
# and delete badge the record that is still there; and the conflict page prints
# the change *beside the record as it stands now*, which is the only way an author
# can choose between them. All three are answers about one reader's one open
# draft, so all three are read through one `DraftPreview`, built once per request.
#
# Three shapes need reading rather than printing:
#
# * **A record type** is named with the same word a search result badge uses
#   (`Search::Kinds`), so a Character is called a character here and in the
#   dropdown. Three content models are not search documents at all — a Scene's
#   three presence links — and `searches.kinds` deliberately does not name them,
#   so `drafts.kinds` names exactly those three.
# * **A submitted id list** — a tag assignment, or a Dialogue's speakers — is ids,
#   which means nothing to a reader. Every one of them is a collection writer on
#   the model, so the names are one association hop from the key the form sent
#   (`character_tag_ids` → `character_tags`, `character_ids` → `characters`), and
#   the row can print what the change is actually about. It is labelled by that
#   association as well, because "Character tags" is the word the editor sees
#   everywhere else and `character_tag_ids` is a name nobody uses.
# * **A single submitted id** — a Section's parent, a Scene's event, an Event's
#   temporal references — is labelled the same way, one hop from the column to the
#   association (`before_event_id` → `before_event`), so the row says the word the
#   editor's own control is labelled with rather than a humanized column name.
# * **A photo** is stored as a `data:` URL and removed by a boolean. Printing
#   either would put a base64 blob or a bare `0` on the page, so both are stated,
#   and both are labelled by the one shared word rather than by a column no model
#   has.
module DraftsHelper
  TROPE_ASSIGNMENT_ASSOCIATIONS = {
    "story_tropes_attributes" => :story_tropes,
    "scene_tropes_attributes" => :scene_tropes
  }.freeze
  # The payload keys this page names for itself rather than through a model's own
  # attribute name — three keys, resolved to two words, shared by every model in
  # the registry.
  #
  # **The photo writers are not columns.** `HasPhoto` keeps `photo_data` and
  # `remove_photo` in instance variables, so no model has either in `column_names`,
  # `human_attribute_name` cannot be asked about them, and an
  # `activerecord.attributes` entry cannot exist for them on any of the twenty
  # models that include the concern. Their *values* were already stated here — a new
  # photo or a removed one, because the raw payload is a `data:` URL and a boolean —
  # so one shared label is what was missing, and twenty copies of one word would
  # be a vocabulary kept in step by hand for no gain.
  #
  # **`position` is a column, but nothing else labels it.** A record's order changes
  # only through the Move controls and a taxonomy tree's insert-at field, which
  # carry their own translated names, so this page is the only reader of the
  # attribute and the drafts block is the only place that needs a word for it. The
  # number beside it is real: a remembered move is "what would move, and to where".
  SHARED_LABEL_KEYS = {
    "photo_data" => "drafts.attributes.photo_label",
    "remove_photo" => "drafts.attributes.photo_label",
    "position" => "drafts.attributes.position"
  }.freeze

  # How many fields a pending badge's tooltip names before it counts the rest.
  #
  # **A badge is rendered on every row of every list workspace in the universe**,
  # which is the same reason `DraftPreview::PANEL_LIMIT` bounds the sidebar panel:
  # a row's own reading has to be bounded, because the page draws the row whatever
  # the reader's draft happens to contain. The count beyond the limit is stated
  # rather than dropped, so bounding the list does not make it a partial answer.
  FIELD_LIMIT = 4

  # The key one payload key is named by when the name is not a model's own
  # attribute, or nil when it is. Read by `draft_change_label` to render, and by
  # `TranslationsTest`, which requires a name in **both** locale files for every key
  # a remembered change can carry — the assertion that keeps this page from printing
  # a humanized English column name beside Spanish chrome again.
  def self.shared_label_key(name)
    SHARED_LABEL_KEYS[name.to_s]
  end

  # The `human_attribute_name` argument for one payload key, or nil when the key is
  # one of `SHARED_LABEL_KEYS`.
  #
  # **A submitted id list is labelled by the collection it fills** rather than by
  # the writer that submitted it: the editor sees "Character tags" everywhere else
  # and has no idea what a `character_tag_ids` is.
  #
  # **A submitted foreign key is labelled by the association it points at**, for
  # the same reason and by the same hop. A form submits `before_event_id` and labels
  # its control from `before_event`, so the page prints the word the editor already
  # knows instead of humanizing the column — which is how an Event's temporal
  # reference read "Before event" on a Spanish page beside the translated
  # `errors.add(:before_event, …)` that names the same thing "Ocurre antes". The
  # association is used only when the model actually declares one, so a key that is
  # not a reference keeps the column-name path it was already on.
  def self.label_field(model, name, association = nil)
    return association.name if association
    return if shared_label_key(name)

    key = name.to_s
    return key unless key.end_with?("_id")

    model&.reflect_on_association(key.delete_suffix("_id"))&.name || key
  end

  # This request's reading of one draft's changes, built once and shared by every row
  # that draws one.
  #
  # **It exists because the per-row reads it replaced cost a query per change.**
  # `DraftChange#resolved_record` asks `RecordTarget` one row at a time and
  # `association_names` asked the tag table one id at a time, so a draft assembled from a
  # long editing session cost a query per row — and the sidebar's pending panel pays that
  # on every page of the universe. `DraftChanges::Reader` asks once per **class** instead
  # of once per id, so the number of queries is bounded by the models a draft touches
  # rather than by how long its author has been editing.
  #
  # **Memoized on the view, for the same reason `draft_preview` is.** The drafts page and
  # a reviewer's page each render a whole draft through this helper, and the sidebar panel
  # renders a slice of one beside them; three readers over one draft would be three times
  # the queries it exists to reduce. Nothing here outlives the request that built it.
  #
  # **The reader holds records, not words.** Turning a resolved row into a label is
  # `record_label`'s job and stays in the view layer, because that ladder is the one this
  # application has everywhere else and a service that re-derived it would be the second
  # copy ADR 0023 refused to write.
  def draft_changes_reader(changes)
    @draft_changes_readers ||= {}

    collection = changes.to_a

    @draft_changes_readers[collection.object_id] ||= DraftChanges::Reader.new(collection)
  end

  # One change's resolved record, read through the reader for the collection it belongs
  # to. `nil` for a remembered create, which names no record, and for a record somebody
  # has since deleted — the same two answers `DraftChange#resolved_record` gives, with the
  # create's `WHERE id IS NULL` query no longer asked.
  #
  # **The collection is what makes the batching possible**, so a row that knows only its
  # own change gets a reader of one and the per-id read is back for that row alone. That
  # is why `drafts/_change` passes the collection it was rendered from rather than
  # letting this method guess it: a change does not know its siblings.
  def draft_change_record(change, changes = nil)
    draft_changes_reader(changes || [ change ]).entry_for(change).record
  end

  # The collection of changes a row was rendered from, read out of the partial's own
  # locals.
  #
  # **It is passed explicitly because a change does not know its siblings.**
  # `drafts/_change` and `layouts/_draft_pending_panel` are both handed the collection
  # their caller is iterating, which is what makes one page's rows share one reader; a
  # partial rendered without one falls back to a reader of a single change, so a new
  # caller has to hand the collection over deliberately rather than have it inferred.
  def draft_changes(local_assigns)
    local_assigns[:changes]
  end

  # **What a closed draft's history says**, as one line: when it stopped being
  # actionable, and what the run that closed it did to its changes.
  #
  # **One surface reads it: the draft's own page.** It used to be two, because the
  # drafts list carried closed drafts behind the pending ones; `index` is scoped to
  # the open statuses now and history has its own page, which composes the same fact
  # from the same columns rather than from this sentence. The helper stays rather than
  # being inlined because the page is where a reader lands from the apply's own
  # redirect, and because the history page will need this reading — a list that
  # composed its own copy of the tally is how a page and a list come to disagree
  # about what an apply did (ADR 0024).
  #
  # The counts come from the draft's own columns rather than from its outcome rows:
  # a list that had to group the outcome table first would be one list in the
  # application that resolves per row. The rows themselves are what a draft's page
  # draws per change, so both are stored by the same run in the same transaction.
  #
  # Nothing is said about a draft that is still open, and nothing about the
  # remembered values — those are the draft's own page, one row per change. This is
  # the moment and the tally, and it is empty rather than speculative for a draft
  # whose closure left nothing to report.
  def draft_history_sentence(draft)
    sentences = [ draft_closure_sentence(draft) ]
    sentences += draft_apply_count_sentences(draft) if draft.closed?

    safe_join(sentences.compact, " ")
  end

  # What one change's own row says about what became of it: the badge that names
  # the state, and the sentence that says why — or nil when the draft has not been
  # applied yet, because an open change has no outcome and a badge guessing at one
  # would be the second answer this page used to be careful not to give.
  #
  # A change the author answered `"theirs"` is badged as that rather than as the
  # conflict that put it there, because the two are different outcomes: one was
  # refused, the other was decided. The badge key is therefore the outcome's own
  # vocabulary, and `kept` is the one state that is not a reason.
  def draft_change_outcome_badge(outcome)
    t("drafts.outcomes.badge.#{outcome.kept? ? :kept : outcome.state}")
  end

  # Why a change was not written, or nil when it was — a written change needs no
  # explanation, and its badge already says so. The sentence is what makes a
  # skipped row actionable: it names the one thing the author can still do about
  # it, which is redo it from the record's own page.
  def draft_change_outcome_reason(outcome)
    return if outcome.written?

    t("drafts.outcomes.reason.#{outcome.kept? ? :kept : outcome.state}")
  end

  # This request's reader's view of their own open draft, built once.
  #
  # It is memoized on the view rather than fetched per call because the same three
  # answers are asked by the right sidebar, by every list workspace, and by each
  # row of those lists — and `Draft.open_for` is a query. The memoization lives
  # for one request and dies with the view, which is the same lifetime `Current`
  # itself has: nothing here is ever read on a later request.
  def draft_preview
    return @draft_preview if defined?(@draft_preview)

    @draft_preview = DraftPreview.new(user: Current.user, universe: Current.universe)
  end

  # What a row should say about a record, as one of three badge states: `:draft`
  # for a record a remembered create would have made, `:edit`, `:deletion`, or nil
  # when the row has nothing pending on it.
  #
  # **An unsaved record is `:draft` by construction.** Nothing else puts one in a
  # list: `DraftPreview#creates_for` is the only source of them, and it builds them
  # for exactly this purpose. The badge partial therefore derives its own state from
  # the record, so a stored row and a pending one are answered by one call.
  def draft_pending_state(record)
    return :draft if record.present? && record.new_record?

    draft_preview.state_for(record)
  end

  # The badge's tooltip: the state sentence, plus **what the draft would write**
  # and **how many remembered changes** are waiting on this record.
  #
  # **This is the one reading of the pending fields, and every badge goes through
  # it** — a list row, a tag's list of tagged records, and a record's own details
  # page are the same question asked in three places, which is why the answer
  # belongs here rather than in a partial each of them could vary. The alternative
  # the conflict phase left open — the drafts page being the only place any of it
  # is said — is what this replaces: a row badged "Pending edit" with no way to
  # see which fields were touched is a claim the reader can do nothing with.
  #
  # **It says fields, not values.** The row underneath the badge still shows the
  # stored values, and a badge that printed what the draft would write would put
  # two versions of one record side by side and leave the reader guessing which
  # one is the universe. The names are what make the claim checkable: a reader who
  # sees "Name, Character tags" knows which columns to open the draft for.
  #
  # **A remembered delete carries no payload at all** — `DraftMutation` remembers
  # nothing about a record beyond its identity and version — so a deletion says
  # how many changes are waiting and never names a field, which is the truth
  # rather than a gap.
  #
  # nil when the record has nothing pending on it, which is the same answer
  # `draft_pending_state` gives and is what keeps the badge from rendering.
  def draft_pending_title(record)
    state = draft_pending_state(record)
    return if state.blank?

    [ t("drafts.pending.states.#{state}_title"), *draft_pending_detail(record, state) ].join(" ")
  end

  # The records this draft would have added to `model`'s list, as unsaved
  # instances. Empty in a `direct` universe, for a guest, and for a model nobody
  # has remembered a create of, so a workspace can call it unconditionally.
  #
  # **`story:` narrows the answer to one Story's list**, and a workspace inside a
  # Story passes it. It is a keyword rather than a second method so a caller
  # cannot silently ask the unscoped question from a page that has a story, which
  # is the mistake `DraftPreview#records_in` describes: a draft belongs to a
  # universe, so the unscoped answer for a story-scoped model carries creates that
  # belong to the story's siblings. A workspace with no story of its own — the six
  # universe-level lists and the taxonomy trees — omits it and keeps the unscoped
  # answer, which is the whole answer for a universe-scoped model.
  def draft_pending_creates_for(model, story: nil)
    draft_preview.creates_for(model, within: story)
  end

  # The photo a pending row should draw, as a `data:` URL an `<img>` can use, or
  # nothing.
  #
  # **A payload's photo is not an image until it is checked, so it is checked here.**
  # `DraftPreview` holds whatever reached the controller and the applier is what
  # decodes and re-encodes it; this gate is the cheap half of that — a value that is
  # not a `data:` image URL never reaches the page, so a hand-edited payload or a
  # `javascript:` value cannot become an `img src`. The expensive half stays where
  # it is, because the honest answer to "would this become a stored photo" is the
  # apply's, and a row that draws a crop the apply will later refuse is the truthful
  # one: the change is still remembered and nothing about it has been written.
  def draft_pending_photo(record)
    data_url = draft_preview.photo_for(record)
    return if data_url.blank?
    return unless PhotoProcessing::DATA_URL.match?(data_url)

    data_url
  end

  # The records a pending row carries under a tag, and the tag ids it carries them
  # under. Read off the association the tags were assigned to, so it is the record's
  # own tags rather than a second derivation from the payload.
  def draft_pending_record_tag_ids(record, model)
    association = model.tagged_records_join_association
    return [] if association.blank?

    Array(record.public_send(association)).map(&:id)
  end

  # The remembered creates that would carry one tag, in the order they were
  # remembered: what a tag's own details page lists that does not exist yet.
  #
  # **The tag's element class comes from the tag's own association**, not from a
  # list of taxonomies — a `CharacterTag` names `Character` and a `SceneTag` names
  # `Scene`, which is the same fact `tagged_records` reads, so a tag page and this
  # cannot disagree about which records a taxonomy is for. `include_descendants`
  # follows the toggle already on that page, so a remembered create carrying a child
  # tag appears under the parent exactly when a stored record carrying it would.
  #
  # **`story:` is passed by the two tag pages that live inside a Story** — Sections
  # and Scenes — for the reason `DraftPreview#creates_for` gives: this tag page's
  # stored records are that story's, so a remembered create belonging to another
  # story is not an answer to "which records carry this tag" here. The six
  # universe-level tag pages omit it, which is the whole answer for them.
  def draft_pending_records_for_tag(tag, include_descendants: false, story: nil)
    model = tagged_records_class_for(tag)
    return [] if model.blank?

    ids = [ tag.id, *(include_descendants ? tag.descendant_ids : []) ]
    draft_pending_creates_for(model, story: story).select do |record|
      (draft_pending_record_tag_ids(record, model) & ids).any?
    end
  end

  # The records a taxonomy tree's remembered creates would have added, resolved
  # from the tree's own `model_param` (`"character_tag"` → `CharacterTag`).
  #
  # `RecordTarget.model_for` is the gate, so a `model_param` names a content class
  # or nothing — the tree is rendered from a fixed set of workspaces, and a param
  # that named something else would find no pending rows rather than a constant.
  #
  # **`story:` is passed by the Sections tree**, which is the one taxonomy drawn
  # inside a Story; the seven universe-level trees omit it. See
  # `DraftPreview#creates_for` for why a story-scoped tree has to narrow.
  def draft_pending_taxonomy_creates(model_param, story: nil)
    model = RecordTarget.model_for(model_param.to_s.camelize)

    model ? draft_pending_creates_for(model, story: story) : []
  end

  # What a change's row calls itself: the record's own label when the change names
  # one that is still there, and the type it would create when it does not.
  #
  # `record` is passed in rather than resolved here because the row needs the same
  # answer twice — to decide whether to link and to write the link — and
  # `DraftChange#resolved_record` deliberately does not remember its answer, so a
  # second call would be a second query and could disagree if the record changed
  # between them.
  def draft_change_subject(change, record)
    return t("drafts.show.new_record", kind: draft_change_kind(change)) if record.nil?

    record_label(record)
  end

  # What the page an author lands on says after a change was remembered, from the
  # entry `DraftMutation#render_draft_change` left in the flash.
  #
  # **The type is named, the record is not.** A remembered create has no record to
  # name yet, and the draft's own page — which the alert links to — prints the
  # values the change carries. Naming the type is what the generic sentence could
  # not do: "a new Scene is in your draft" tells an author their creation was
  # remembered, where "your change was remembered" left them working out which
  # change and whether it was the one that had just failed to appear.
  #
  # The entry is a plain hash from a cookie-backed session, so its keys are read
  # with indifferent access rather than assumed to be symbols.
  def draft_remembered_sentence(remembered)
    remembered = remembered.with_indifferent_access
    kind = draft_record_kind(remembered[:record_type])

    t("drafts.remembered.#{remembered[:action]}", kind: kind)
  end

  # What a **pending row** calls itself: the record's own label where it has one to
  # give, and otherwise the type the change would create — the same sentence
  # `draft_change_subject` gives a remembered create on a draft's page and in the
  # sidebar panel.
  #
  # The fallback is what a change's payload cannot supply is for. A remembered
  # create is built straight from the payload without being validated (ADR 0020),
  # so it can be a record the universe would refuse: an Event with no title and no
  # dates has no label of its own and `Event#display_label`'s last rung is a
  # phrase about an id it does not have, and a nameless Character has no label at
  # all. Printing either would put a row in a list that reads as a stored record —
  # or as a row with no subject — for something that does not exist and may never
  # be written.
  #
  # **This asks the model, rather than re-deriving the label's ladder.** `Event`
  # publishes `#identifiable?` for exactly this question, because "can this record
  # call itself?" is the model's own rule and a view that answered it by comparing
  # a rendered string against a translated fallback would be a second copy of the
  # ladder that could drift from the first.
  #
  # Nothing here validates the record or withholds the row: whether the applier
  # will accept a remembered create is not knowable before the apply, and a stored
  # outcome records what the apply decided rather than predicting it (ADR 0024),
  # so the row does not claim to be one. It says what the change would create and
  # leaves the decision to the apply, which is where the model's own validations
  # are authoritative.
  def draft_pending_record_label(record)
    label = record_label(record)
    return label if label.present? && draft_identifiable?(record)

    t("drafts.show.new_record", kind: draft_record_kind(record.class.name))
  end

  # The word for the record type a change names, whether or not the record is
  # still there: a change about a record somebody else has since deleted still
  # has to say what it was about.
  def draft_change_kind(change)
    draft_record_kind(change.record_type)
  end

  # The word for a record type, derived once from the content registry and the
  # search declarations rather than listed per workspace.
  #
  # **Asked as a capability, not called.** `searchable?` is defined by the
  # `Searchable` concern, and a Scene's three presence links deliberately do not
  # include it — they are a statement inside a Scene rather than a document an
  # index can hold — so calling it raised `NoMethodError` and took the whole page
  # with it, the sidebar's pending panel included. `draft_identifiable?` already
  # asks the same question of a model for the same reason; the answer for a model
  # that cannot search is `drafts.kinds.<param_key>`, which is exactly why those
  # three keys exist beside every other one. That branch also asked
  # `model_name.param`, which is not a method `ActiveModel::Name` has, so it had
  # never actually been reached — the crash above stood in front of it.
  def draft_record_kind(record_type)
    model = RecordTarget.model_for(record_type)
    return t("drafts.kinds.unknown") if model.nil?

    declaration = model.respond_to?(:searchable?) && model.searchable? ? model.search_declaration : nil
    return t("drafts.kinds.#{model.model_name.param_key}") if declaration.nil?

    Search::Kinds.label_for(declaration.kind, declaration.taxonomy)
  end

  # The remembered attributes, as `[ label, value ]` pairs, in the order the
  # payload stores them.
  #
  # **The scope column is resolved rather than dropped.** It used to be skipped
  # because the page is already inside the universe it would place the record in and a
  # bare `story_id` is a number the reader cannot name — but "cannot name as a number"
  # is not the same as "cannot say", and the answer was available as a name. It is now
  # printed through the reader's `scope`, resolved once per owner class for the whole
  # draft, so the row says *where* the record would go rather than only what it would
  # be called. A change whose scope is the universe still prints nothing for it, which
  # is the one case the original reasoning was right about.
  #
  # Everything else is kept, including the values a column does not hold, because a tag
  # list or a photo is the part of the change that `record.changes` would have dropped.
  #
  # `changes` is the collection this change belongs to, and it is how the id lists are
  # resolved in one pass rather than one id at a time — see `draft_changes_reader`. It
  # is passed rather than derived because a change does not know its siblings, so a
  # caller holding the collection is the only one that can say them.
  def draft_change_attributes(change, changes = nil)
    return [] if change.payload.blank?

    model = RecordTarget.model_for(change.record_type)
    entry = draft_changes_reader(changes || [ change ]).entry_for(change)

    change.payload.filter_map do |name, value|
      if name == change.scope_attribute
        scope = draft_change_scope_value(entry)
        next if scope.nil?
        next [ draft_change_label(model, name, nil), scope ]
      end

      association = id_list_association(model, name)
      [ draft_change_label(model, name, association),
        draft_change_value(model, name, value, association, entry: entry, key: name) ]
    end
  end

  # The scope a change would be written under, as the reader's word for it — the
  # Story's own name rather than the `story_id` the payload carries.
  #
  # **nil means "this page has no scope row at all", which is the universe's case
  # and only the universe's.** The page is already inside the universe a
  # `universe_id` names, so a row saying so would repeat the address bar. Every
  # narrower owner is named, including one that no longer resolves: a change whose
  # story has been deleted still has to say *something* about where it would go,
  # and `shared.detail_fact.blank` is this application's one honest way to say
  # "nothing" — the same cell a missing value gets everywhere else.
  #
  # **The record goes through `record_label`**, the same ladder a live row uses, so a
  # Story is called by its name here exactly as it is in a list. The reader resolves
  # the row and this turns it into a word; a Reader that printed names itself would
  # need a second copy of that ladder, which ADR 0023 rejected.
  def draft_change_scope_value(entry)
    return if entry.change.universe_scoped?

    record = entry.scope

    record.present? ? record_label(record) : t("shared.detail_fact.blank")
  end

  # The record's side of one conflict, as the same `[ label, value ]` pairs the
  # change's own half prints — so "your change" and "theirs" are two columns of
  # the same rows and the reader compares them line against line.
  #
  # Only what the record can actually answer is listed. A field is dropped when
  # it is not an attribute the model has or an id list it has a collection for,
  # which is what keeps the two photo writers (`photo_data`, `remove_photo` —
  # form fields with no reader) from printing an object description, and what
  # keeps a payload naming a column nobody has from raising here: the page is
  # showing a *conflict*, not re-running the applier's write.
  #
  # An empty answer is the honest one for a remembered delete, which carries no
  # payload at all: there is no field the record is being asked about, and the
  # page says the record simply stays instead of printing an empty column.
  #
  # **An id list is read off the loaded association rather than re-fetched by id.** This
  # half asks what is stored *now*, so it reads the live record rather than the payload,
  # and reading `character_tag_ids` loads the association and then throws the records
  # away — the ids it returned had to be fetched again one at a time to be printed. One
  # association read per row is the floor here (the HABTM carries an instance-dependent
  # scope and cannot be eager loaded), and this is that floor rather than twice it.
  def draft_conflict_current_attributes(report)
    change = report.change
    return [] if change.payload.blank? || report.record.nil?

    model = RecordTarget.model_for(change.record_type)
    record = report.record

    change.payload.filter_map do |name, _value|
      # The scope column is dropped here, and the drafts page above now prints it.
      # **The two are consistent by construction rather than by luck**: a conflict is
      # never a create (`DraftConflictDetector` answers one `:writable`), an update's
      # payload is `record.changes` and carries no column the author did not change,
      # and a delete carries no payload at all — so a scope column cannot reach this
      # half, and the branch above it cannot fire for it either. Naming the stored
      # scope here would be a per-row association read on a page whose cost is
      # deliberately bounded, in service of a branch nothing reaches.
      next if name == change.scope_attribute
      next if model.blank? || !record.respond_to?(name)
      trope_association = trope_assignment_association(model, name)
      next unless model.column_names.include?(name) || id_list_association(model, name) || trope_association

      association = id_list_association(model, name)
      value = if trope_association
        record.public_send(trope_association).map do |assignment|
          { "trope_slug" => assignment.trope_slug, "selected" => "1", "context_note" => assignment.context_note }
        end
      else
        association.present? ? record.public_send(association.name) : record.public_send(name)
      end
      [ draft_change_label(model, name, association),
        draft_change_value(model, name, value, association, resolved: association.present?) ]
    end
  end

  # What the two buttons do, for the conflict this row is asking about. There are
  # three answers rather than one because there are three different decisions:
  # overwriting a record that moved, bringing back a record somebody deleted, and
  # deleting a record that moved underneath the author. A sentence that described
  # all three would be wrong on two of them, which is worse than saying nothing.
  def draft_conflict_choice(report)
    return t("drafts.conflicts.choose.deleted") if report.state == :deleted

    t("drafts.conflicts.choose.#{report.change.deleting? ? :removed : :moved}")
  end

  private
    # The rest of a pending badge's tooltip, after the state sentence: which fields
    # an edit would write, how many remembered changes are waiting, and — when there
    # are more fields than the badge will name — how many it left out.
    #
    # **A single remembered change adds nothing at all.** One edit is already fully
    # described by "Your draft holds an edit to this record": a count of one repeats
    # it, and one field name on its own would be a sentence about the most ordinary
    # badge on the page. Both are therefore answers to **more than one** remembered
    # change on the same record, which is exactly the case the badge could not
    # previously express — three edits on three fields carried one badge and nothing
    # else. A badge is drawn on every row of every list workspace in the universe, so
    # what it says when there is nothing surprising to say is as much a part of its
    # design as what it says when there is.
    #
    # A **deletion names no field at all**, whatever its count, because a remembered
    # delete carries no payload: there is nothing the draft would write, and a
    # sentence listing fields beside "applying the draft removes it" would be
    # inventing them. A **create** names none either, because its row already renders
    # every value the author submitted.
    #
    # These three are private on purpose: the tooltip is one contract, and a public
    # helper is an invitation for a view to compose its own half of it.
    def draft_pending_detail(record, state)
      return [] if state == :draft

      pending = draft_preview.pending_for(record)
      return [] if pending.nil? || pending.count < 2

      sentences = []
      sentences.concat(draft_pending_field_sentences(record, pending)) if pending.edit?
      sentences << t("drafts.pending.changes", count: pending.count)
      sentences
    end

    # The field sentence, and the tail that keeps it bounded.
    #
    # **The list is bounded at `FIELD_LIMIT`**, for the reason `PANEL_LIMIT` bounds
    # the panel rather than a reason about taste: this renders on every list row of
    # every page of the universe, and an author who has edited twenty columns of one
    # record twenty times should not get a tooltip nobody can read. The overflow is
    # counted rather than dropped, so a bounded list is still a complete one.
    def draft_pending_field_sentences(record, pending)
      names = draft_pending_field_names(record, pending)
      return [] if names.empty?

      sentences = [ t("drafts.pending.fields", fields: names.first(FIELD_LIMIT).to_sentence) ]
      overflow = names.size - FIELD_LIMIT
      sentences << t("drafts.pending.fields_more", count: overflow) if overflow.positive?
      sentences
    end

    # The names a pending edit's payload keys resolve to, **through the same
    # derivation the drafts page and the conflict page use**, so a badge calls a
    # column "Character tags" where the draft's own page does rather than printing
    # `character_tag_ids` into a tooltip. The model's own class is read off the row's
    # record, because the payload's keys mean nothing without it.
    #
    # Deduplicated by name as well as by key: the two photo writers share one label,
    # and a tooltip listing "Photo, Photo" is a rendering bug rather than a fact
    # about the draft.
    def draft_pending_field_names(record, pending)
      model = record.class

      pending.attribute_names.filter_map do |name|
        draft_change_label(model, name, id_list_association(model, name))
      end.uniq
    end

    # When this draft stopped being actionable, as a sentence named by its own
    # status: `Applied …` and `Discarded …` are different facts and `status` is
    # what tells them apart, so the keys are the statuses rather than two more
    # booleans on the model.
    #
    # It is nil for an open draft — there is no moment yet — and the `_html` suffix
    # is what lets the moment be a `<time>` element with the machine-readable
    # attribute beside the readable one, which is the same shape the row's
    # "remembered at" line already uses.
    def draft_closure_sentence(draft)
      return if draft.open? || draft.closed_at.blank?

      t("drafts.history.#{draft.status}_html",
        at: time_tag(draft.closed_at, l(draft.closed_at, format: :short)))
    end

    # What the run did, in as many sentences as there are distinct outcomes — up to
    # three, and they stay separate for the reason the flash's sentences do: a
    # change dropped on purpose was not skipped, so folding the kept count into
    # either of the others would report the run as failed when the author simply
    # decided.
    #
    # The fourth sentence is the absence of all three. It is not "0 changes are
    # live" — a run that wrote nothing is a fact worth stating plainly, and it is
    # the sentence a discarded draft gets as well as an applied one with nothing in
    # it.
    def draft_apply_count_sentences(draft)
      sentences = []
      sentences << t("drafts.history.live", count: draft.applied_count) if draft.applied_count.positive?
      sentences << t("drafts.history.not_applied", count: draft.skipped_count) if draft.skipped_count.positive?
      sentences << t("drafts.history.kept", count: draft.kept_count) if draft.kept_count.positive?
      sentences << t("drafts.history.nothing_written") if sentences.empty?

      sentences
    end

    # The record class one taxonomy's tags are for, or nil when the class does not
    # declare an inverse side. Read off the tag's own association so this answers
    # the same question as `HasManyTags#tagged_records` and cannot drift from it.
    def tagged_records_class_for(tag)
      association = tag.class.tagged_records_association
      return if association.blank?

      tag.class.reflect_on_association(association)&.klass
    end

    # Whether the model can name this record at all. A model that has its own rule
    # for the question publishes it (`Event#identifiable?`), and a model that does
    # not is answerable by its own label — every other model's label *is* its name
    # or its endpoints, so a blank label is the whole answer.
    def draft_identifiable?(record)
      record.respond_to?(:identifiable?) ? record.identifiable? : true
    end

    # The attribute's own name, resolved the way every form label and every
    # `errors.format` sentence in this application resolves it: one key per model
    # per attribute, so a form, an error message, and this page cannot disagree
    # about what a column is called. A column the locale has not named falls back
    # to a humanized English name, which is the documented behaviour of
    # `human_attribute_name` — and on this page that fallback is a defect, because
    # a Spanish reader then sees English beside the page's Spanish chrome.
    def draft_change_label(model, name, association)
      shared = DraftsHelper.shared_label_key(name)
      return t(shared) if shared.present?

      field = DraftsHelper.label_field(model, name, association)

      model&.human_attribute_name(field) || field.humanize
    end

    # One remembered value, as the reader should see it. `nil` never reaches the
    # page as a blank cell, because a blank value is a state worth naming and
    # `shared.detail_fact.blank` is this application's one answer to it.
    #
    # An id list resolves through the reader's entry rather than one id at a time. `entry` is
    # nil on the conflict page's "theirs" half, which reads the live record's own tag list
    # and is handed the **records** the loaded association already holds, so nothing is
    # fetched again. `resolved` says which of the two the value already is.
    def draft_change_value(model, name, value, association, entry: nil, key: nil, resolved: false)
      if model == Scene && name.to_s == "status" && Scene::STATUSES.include?(value.to_s)
        return t("scenes.statuses.#{value}")
      end
      if model == Scene && name.to_s == "archived"
        return t(ActiveModel::Type::Boolean.new.cast(value) ? "scenes.archive_states.archived" : "scenes.archive_states.active")
      end
      if model == Scene && name.to_s == "scene_status_label_id"
        label = SceneStatusLabel.with_deleted.find_by(id: value)
        return label&.name.presence || t("shared.detail_fact.blank")
      end
      return trope_assignment_summary(value) if trope_assignment_association(model, name)
      return trope_reference_name(value) if model == SceneTrope && name.to_s == "trope_slug"

      if association.present?
        return association_names(association, value, entry: entry&.tags_for(key), resolved: resolved)
      end

      return t("drafts.attributes.photo") if name == "photo_data"
      return t("drafts.attributes.photo_removed") if name == "remove_photo" && truthy?(value)
      return value.to_sentence if value.is_a?(Array)

      value.presence || t("shared.detail_fact.blank")
    end

    # One stored catalogue reference as the reader sees it. A remembered Scene
    # trope create carries the stable slug, which is a value rather than a name;
    # the drafts and conflict pages print the catalogue's own label instead.
    def trope_reference_name(value)
      TropeCatalog.find(value)&.name || value.presence || t("shared.detail_fact.blank")
    end

    # Nested trope forms are one atomic Story/Scene mutation, but their payload is
    # structured input rather than a printable column value. Render the selected
    # references and use-specific notes instead of exposing the nested params hash.
    def trope_assignment_summary(value)
      assignments = value.is_a?(Hash) ? value.values : Array(value)
      descriptions = assignments.filter_map do |attributes|
        values = attributes.respond_to?(:to_h) ? attributes.to_h.stringify_keys : {}
        next if ActiveModel::Type::Boolean.new.cast(values["_destroy"])
        next if values.key?("selected") && !ActiveModel::Type::Boolean.new.cast(values["selected"])

        entry = TropeCatalog.find(values["trope_slug"])
        next unless entry

        values["context_note"].present? ? "#{entry.name}: #{values["context_note"]}" : entry.name
      end

      descriptions.to_sentence.presence || t("drafts.attributes.tropes_none")
    end

    def trope_assignment_association(model, name)
      return unless model.present?

      association = TROPE_ASSIGNMENT_ASSOCIATIONS[name.to_s]
      association if association && model.reflect_on_association(association)
    end

    # A submitted id list the model has a collection for: a tag assignment, or a
    # Dialogue's speakers. The association is derived from the key rather than
    # listed, because the key a form submits and the collection it fills have the
    # same name in every case this application has.
    def id_list_association(model, name)
      return if model.blank? || !name.end_with?("_ids")

      model.reflect_on_association(name.delete_suffix("_ids").pluralize)
    end

    # The names behind a list, joined in the reader's language — `to_sentence` reads
    # `support.array`, which both locale files carry. A tag that no longer resolves is
    # dropped rather than printed: it names nothing, and the change it was part of is the
    # author's statement about the tags that are still there.
    #
    # **Three ways in, one sentence out.** `entry` is the reader's already-resolved answer
    # for a remembered payload key, which is what a page of twenty changes uses so the tag
    # table is asked once rather than twenty times; **order is the author's there, not the
    # query's**, so the records are mapped back onto the submitted ids. `resolved: true`
    # means the caller already holds records — the conflict page's live half, which reads
    # an association it has just loaded. Anything else is a bare id list, resolved here in
    # one query rather than one per id.
    def association_names(association, value, entry: nil, resolved: false)
      records = if entry
        # The author's order, mapped back onto the submitted ids rather than printed as
        # the query returned them.
        Array(value).filter_map { |id| entry.find { |record| record.id == id } }
      elsif resolved
        Array(value)
      else
        # One query for the whole list, which is what this path is for: a caller with no
        # reader and no loaded association still does not pay one query per id.
        association.klass.where(id: Array(value)).to_a
      end

      records.map { |record| record_label(record) }.to_sentence.presence || t("shared.detail_fact.blank")
    end

    def truthy?(value)
      ActiveModel::Type::Boolean.new.cast(value).present?
    end
end
