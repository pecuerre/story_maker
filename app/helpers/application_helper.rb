module ApplicationHelper
  def active_if(*controllers)
    controllers = controllers.map { |controller| controller.to_s }
    " active" if controllers.include?(controller.controller_name)
  end

  def aria_current_for(*controllers)
    controllers = controllers.map { |controller| controller.to_s }
    controllers.include?(controller.controller_name) ? { current: "page" } : {}
  end

  def visible?(*controllers)
    controllers = controllers.map { |controller| controller.to_s }
    controllers.include?(controller.controller_name)
  end

  # The appearance this request renders with. It comes from a signed cookie
  # rather than from `Current`, because it is a property of the browser and not
  # of the session, universe, or story the request happens to carry. Memoized for
  # the render: the layout and the settings form must not disagree.
  def current_theme
    @current_theme ||= AppTheme.read(cookies)
  end

  # Whether this browser shows the tools rail collapsed. Read from the same
  # browser preference the rail's own toggle writes, so the first paint already
  # has the chosen width instead of snapping after the controller connects.
  def tools_rail_collapsed?
    @tools_rail_collapsed ||= AppToolsRail.collapsed?(cookies)
  end

  # The language this request renders in. Read from the same kind of signed
  # cookie as the theme, and therefore subject to the same "unknown value is the
  # default" rule. `I18n.locale` is already set from this by
  # `ApplicationController#switch_locale`; the helper exists so a view can ask
  # what it is without reaching into `I18n` directly, and so the settings form
  # and the layout cannot disagree about it.
  def current_locale
    @current_locale ||= AppLocale.read(cookies)
  end

  # Where this reader is sent when they sign in with nothing to return to. Read
  # from a signed cookie for the same reason as the theme and the language, and
  # therefore subject to the same "unknown value is the default" rule.
  def current_start_page
    @current_start_page ||= AppStartPage.read(cookies)
  end

  # Whether this browser shows a Scene's drafting contract. Also read from a
  # signed cookie, and memoized so Scene Details and the editor cannot disagree
  # within one render. Hiding it changes only what these pages draw: the stored
  # note, and what an import writes, are untouched.
  def current_drafting_contract
    @current_drafting_contract ||= AppDraftingContract.read(cookies)
  end

  def drafting_contract_visible?
    current_drafting_contract == "show"
  end

  # The settings sections, in the order the vertical navigation lists them. Each
  # one owns a real destination, so the navigation is URL-backed like every other
  # tab strip in the application: no `data-bs-toggle`, no in-document panes. The
  # first section owns the page's own URL (`/settings`) rather than a query
  # parameter, so one section does not have two addresses; a later section that
  # needs its own state gets `?section=…`, which is that own state rather than a
  # second route for the same page.
  #
  # Adding a section is one entry here, one in `settings_sections`, and one panel
  # in the view — the sections are a list rather than a pair of booleans for
  # exactly that reason.
  SETTINGS_SECTIONS = %w[appearance language start_page drafting_contract].freeze

  # The sections this particular reader may open. It is `SETTINGS_SECTIONS` plus
  # whatever the reader is entitled to, rather than a filtered view of a list that
  # names everything: `limits` is the platform's own configuration rather than a
  # browser preference, so it exists for an operator and for nobody else, and the
  # page a guest or a plain reader sees must be the page they have always seen.
  #
  # `current_settings_section` answers from this same list, so a section that is
  # not available cannot be reached by guessing `?section=limits` either — it is the
  # first section, exactly as an unrecognised parameter is.
  def settings_sections
    SETTINGS_SECTIONS + (platform_admin? ? %w[limits] : [])
  end

  # The one question this page asks that is not about a browser: may this account
  # configure the platform? The answer is a column rather than a membership, because
  # there is no universe to hold the membership — see `Ability`.
  def platform_admin?
    Current.user&.platform_admin? || false
  end

  def settings_tabs
    tabs = [
      { label: t("settings.tabs.appearance"), icon: "palette", path: settings_path,
        active: settings_section?("appearance") },
      { label: t("settings.tabs.language"), icon: "translate", path: settings_path(section: "language"),
        active: settings_section?("language") },
      { label: t("settings.tabs.start_page"), icon: "box-arrow-in-right", path: settings_path(section: "start_page"),
        active: settings_section?("start_page") },
      { label: t("settings.tabs.drafting_contract"), icon: "file-text",
        path: settings_path(section: "drafting_contract"), active: settings_section?("drafting_contract") }
    ]

    return tabs unless platform_admin?

    tabs << { label: t("settings.tabs.limits"), icon: "shield-lock", path: settings_path(section: "limits"),
      active: settings_section?("limits") }
  end

  # Which settings section this request is showing. The query parameter is the
  # only thing that distinguishes them, so the navigation, the panel, and the
  # redirect after a save all read this one answer. An absent or unrecognised
  # parameter is the first section, which is the page's own address — so
  # `/settings` and `/settings?section=nonsense` are the same page rather than an
  # error.
  #
  # The answer is drawn from `settings_sections` rather than from the constant, so a
  # section this reader is not entitled to is treated as unrecognised: a URL is not
  # an authorization, and `?section=limits` typed by a plain reader has to land on
  # the first section exactly as a typo would.
  def current_settings_section
    requested = params[:section].to_s
    sections = settings_sections
    sections.include?(requested) ? requested : sections.first
  end

  def settings_section?(name)
    current_settings_section == name.to_s
  end

  def settings_path_for(section)
    section == settings_sections.first ? settings_path : settings_path(section: section)
  end

  def icon(name)
    content_tag(:i, "", class: "bi bi-#{name}")
  end

  # A sidebar link's content: an icon, a visible label, and an optional count
  # pill. The pill's accessible name is the *record type* in the plural, which
  # is why `count_label` is an I18n key rather than the visible `text`: the
  # visible label may read "Ownerships" while the count is announced as
  # "ownerships", and neither is derived from the other.
  def icon_text_count(icon, text, count = nil, count_label: nil)
    content_tag(:span, class: "sidebar-link-content d-flex align-items-center gap-2 w-100") do
      concat content_tag(:i, "", class: "bi bi-#{icon}", aria: { hidden: true })
      concat content_tag(:span, text, class: "sidebar-link-label")
      unless count.nil?
        concat content_tag(:span, count,
          class: "sidebar-count",
          aria: { label: t(count_label || text, count: count) })
      end
    end
  end

  # Stories listed on the universe page and in the scope switcher's dialog, so
  # neither surface pays for a second query. Memoized per request.
  def nav_stories
    return [] if Current.universe.nil?

    @nav_stories ||= Current.universe.stories.order(:id).to_a
  end

  # The universes the scope switcher may offer, in the order it lists them. The
  # list is `Universe.visible_to`, so it is the reader's access boundary rather
  # than a second visibility rule: a guest gets public universes, and a private
  # one appears only for an owner or member. Memoized per request so the top bar
  # and the dialog cannot disagree.
  def scope_switcher_universes
    @scope_switcher_universes ||= Universe.visible_to(Current.user).order(:name).to_a
  end

  # Whether this reader may read, write, or administer a universe. Every one of
  # these reaches `Universe#access_level_for`, which reads the membership table,
  # and a list page asks about every row it renders — so an answer is remembered
  # per universe for the length of one render. The memo is on the view context,
  # which is built and discarded per request, rather than on the model: a
  # membership write followed by a second question has to see the write, which is
  # what `test/models/ability_test.rb` holds.
  def can_read_universe?(universe = Current.universe)
    universe_ability(universe, :read)
  end

  def can_write_universe?(universe = Current.universe)
    universe_ability(universe, :write)
  end

  def can_administer_universe?(universe = Current.universe)
    universe_ability(universe, :admin)
  end

  # The one universe action that is the owner's rather than an administrator's:
  # deleting it for good. It goes through the same ability as the controller
  # check, so the control and the refusal cannot disagree.
  def can_purge_universe?(universe = Current.universe)
    universe_ability(universe, :purge)
  end

  def universe_access_level(universe = Current.universe)
    return if universe.nil?

    levels = universe_access_levels
    return levels[universe.id] if levels.key?(universe.id)

    levels[universe.id] = current_ability.access_level_for(universe)
  end

  def universe_access_label(universe = Current.universe)
    return nil if universe.nil?

    case universe_access_level(universe)
    when "admin" then t("universe_access.admin")
    when "write" then t("universe_access.contributor")
    when "read" then t("universe_access.read_only")
    else universe.private? ? t("universe_access.none") : t("universe_access.public_read_only")
    end
  end

  # The editing session, as three questions the universe page asks. They sit next
  # to the `can_*_universe?` predicates because all four are about what this
  # request's reader may do here, and because `draft_editing?` is only meaningful
  # once `draft_editing_available?` has said the control may be rendered at all.
  #
  # `draft_editing_available?` is the whole visibility rule for the control: a
  # universe that writes changes straight through has no editing session, and a
  # reader who cannot write has nothing to edit. It is deliberately the same
  # condition `DraftEditingController` enforces, so the button is never offered to
  # someone the server would refuse.
  def draft_editing_available?(universe = Current.universe)
    universe.present? && universe.draft_based? && authenticated? && can_write_universe?(universe)
  end

  # Whether this browser is editing this universe in this session. A false answer
  # means nothing at all was changed — the open draft, and every change in it, is
  # still there, reachable from the right sidebar (ADR 0022).
  def draft_editing?(universe = Current.universe)
    return false unless draft_editing_available?(universe)

    DraftEditingSession.active?(session: session, user: Current.user, universe: universe)
  end

  # Universe authorization and this helper must resolve a record's Universe the
  # same way, or a writer sees missing controls while a record-level check
  # denies an allowed mutation. Both use the shared resolver.
  def universe_for_record(record)
    UniverseScopeResolver.universe_for(record)
  end

  def entity_tag_badge(entity)
    return if entity.nil?

    entity_class_name = entity.class.name.demodulize.underscore

    if entity_class_name.ends_with?("_tag")
      return tag_badge(entity)
    end

    association_name = "#{entity_class_name}_tags"
    return unless entity.respond_to?(association_name)

    safe_join(entity.send(association_name).map { |tag| tag_badge(tag) }, " ")
  end

  # A record's stored photo, as a URL an editor can show before a replacement is
  # chosen, or nothing. A record that has no photo — the normal case — is simply
  # `nil`.
  def record_photo_url(record)
    stored_photo_url(record&.photo)
  end

  # One stored photo's URL, or nothing. The bytes are served by this application
  # under the Universe that owns the photo, never by Active Storage's own signed
  # blob URL: that URL names the file rather than the reader and keeps working
  # after access to a private Universe ends. A model cannot produce this URL
  # itself because URL generation belongs to the request.
  def stored_photo_url(photo)
    return if photo.blank?

    # A page request has already resolved the photo's Universe, and a taxonomy
    # workspace renders one of these per node. Comparing ids uses the loaded row
    # rather than asking every photo for its Universe again.
    universe = Current.universe if photo.universe_id == Current.universe&.id
    universe ||= photo.universe

    universe_photo_path(universe_slug: universe.slug, id: photo)
  end

  # One labelled value in a details page's identity block. A missing value
  # renders explicit copy instead of a blank row, and the copy is per-fact so a
  # page never implies a value it does not have.
  def detail_fact(label, value, blank: nil)
    { label: label, value: value.presence || blank || t("shared.detail_fact.blank") }
  end

  # One in-world interval, for the details pages of Event, Relation, and
  # Ownership. All three store an optional pair of datetimes, and an open or
  # absent bound is stated as such instead of being hidden or guessed.
  def in_world_range(from, to, empty: nil)
    from_label = from&.strftime(DATE_FORMAT)
    to_label = to&.strftime(DATE_FORMAT)

    return empty || t("shared.in_world_range.empty") if from_label.blank? && to_label.blank?
    return t("shared.in_world_range.from", date: from_label) if to_label.blank?
    return t("shared.in_world_range.until", date: to_label) if from_label.blank?

    "#{from_label} – #{to_label}"
  end

  DATE_FORMAT = "%Y-%m-%d %H:%M"

  # The value a `datetime-local` editor control has to carry, which is a stored
  # value rather than a display one: `DATE_FORMAT` above is what a *reader* is
  # shown, while this is what the browser is handed so that opening an editor and
  # saving it again round-trips the column instead of quietly rewriting it. It
  # keeps seconds for that reason, and every control that follows this contract
  # also carries `step: 1`, because a control whose step is a whole minute
  # cannot hold a second even when the value it is given has one.
  DATETIME_LOCAL_FORMAT = "%Y-%m-%dT%H:%M:%S"

  # The route into a record's own page, rendered as the first item of the row's
  # action menu. The row's name links there too, so this is the explicit action
  # rather than the only route; its accessible name repeats the record name so a
  # screen reader can tell one row's Details item from another.
  #
  # The icon is the menu's own vocabulary: every item in a row menu carries one,
  # and the information mark reads as "about this record" rather than as an
  # external-tab arrow.
  def record_details_link(path, record:, classes: %w[dropdown-item])
    link_to path, class: classes.join(" "), aria: { label: t("shared.record_details_link.aria", name: record_label(record)) } do
      safe_join([ tag.i(class: "bi bi-info-circle me-2", aria: { hidden: true }),
        t("shared.record_details_link.text") ])
    end
  end

  # The name a list row shows, as a link to the record it names. It sits beside
  # the row's Details action rather than replacing it; its accessible name is the
  # visible label itself, while Details repeats the record name, so the two links
  # to one page stay distinct in a long list.
  #
  # `label` is for a row whose visible text is already composed: an Event's
  # `display_label` in the reader's language, a `display_string`, or a Relation's
  # sentence with its tag badge.
  def record_title_link(path, record:, label: record_label(record))
    link_to label, path, class: "entity-title entity-title-link"
  end

  # The Edit control a record's own details page puts beside Back. It is the same
  # trigger a list row's overflow menu renders, so it opens the workspace's own
  # modal rather than a second editor: the page must hold a `modal-form`
  # controller and the workspace's editor modal, which is what `shared/_record_details`
  # and each details page set up for a writer.
  #
  # Only writers get one. The caller renders it only inside that branch, and the
  # shared details partial keeps the same guard so a page cannot hand a guest a
  # control its workspace would not.
  def record_edit_control(record, path:, values:)
    label = t("shared.row_actions.edit_title", label: t(record.model_name.singular_route_key, count: 1))

    button_tag type: "button", class: "btn btn-primary",
      data: {
        action: "modal-form#open",
        modal_form_url: path,
        modal_form_method: "patch",
        modal_form_record_id: record.id,
        modal_form_title: label,
        modal_form_values_value: values
      } do
      concat content_tag(:i, "", class: "bi bi-pencil", aria: { hidden: true })
      concat content_tag(:span, label)
    end
  end

  # How a record is named wherever a shared partial has to name it without
  # knowing the model: a row action's delete confirmation, a record's own details
  # page, a taxonomy page's list of what carries a tag.
  #
  # `#display_label` first, because that is a `#display_string` whose chrome has
  # been resolved in the reader's language. Only the models whose label *is* a
  # sentence define it — `Event` and `Ownership` today — and a `#display_string`
  # that is the author's own words or a neutral pair (`Relation`) is already the
  # same in every language, so it needs no second form. This is the one place
  # that order is written, because five shared partials reading it separately is
  # how a row and its own page end up disagreeing about a record's name.
  def record_label(record)
    record.try(:display_label) || record.try(:display_string) || record.try(:name) || record.to_s
  end

  # A count and the record type it counts, as one phrase: "3 characters".
  #
  # `label` is an I18n key, not a finished noun. Every workspace already passes a
  # bare word here (`count_label: "character"`, `details_count_label: "scene"`),
  # and those words are the keys defined at the root of the locale files, so the
  # plural is chosen by the locale instead of by appending an "s" here. That is
  # the only reason the record-type nouns sit at the root rather than under
  # `shared`: a caller passes the same key to `page_header`, to a taxonomy tree,
  # and to a count badge, and all of them resolve it the same way.
  def count_with_label(count, label = "item")
    t("shared.count.with_count", count: count, label: t(label, count: count))
  end

  # The number of related records a record's own page will list: "(4
  # characters)". The label is part of the text, so a bare figure is never
  # ambiguous in a list of many rows.
  def record_count_text(count, label = "item")
    "(#{count_with_label(count, label)})"
  end

  # That count as a left-aligned pill next to the name and its tag badges. It is
  # never part of the Details link, and the visible text is its own accessible
  # name, so nothing is announced twice. A nil count (a page with nothing to
  # list) renders nothing rather than a zero.
  def record_count_badge(count, label = "item")
    return if count.nil?

    content_tag(:span, record_count_text(count, label), class: "record-count")
  end

  # A record's Markdown description as safe HTML, with `[[kind:slug]]` references
  # resolved to links inside its own Universe. `MarkdownDescription` owns the
  # dialect and the reference rules; this is only the view's entry point, so a
  # second surface cannot invent a different rendering. Characters and Factions
  # both reach it here.
  def markdown_description_html(record)
    MarkdownDescription.new(record.universe, record.description).to_html
  end

  # A Scene's drafting contract as safe HTML. It is stored as the Markdown note
  # the source carried in, so it goes through the same dialect and the same
  # reference rules as a record description; the Scene's own Universe resolves
  # any `[[kind:slug]]` reference, and the sanitized output keeps a bullet list
  # a list rather than the block of source a raw print produced.
  def drafting_contract_html(scene)
    MarkdownDescription.new(scene.story.universe, scene.drafting_contract).to_html
  end

  # The short summary at the top of a record's details page, as one safe line in
  # which a reference is the link it is inside the description. The summary is
  # not Markdown, so no heading, emphasis, or table is interpreted there.
  #
  # The Universe is `Current`'s rather than the record's own so that a row of a
  # list does not pay an association load per record; every record a list shows
  # is already scoped to the Universe being read.
  def summary_html(record)
    MarkdownDescription.new(Current.universe, record_summary(record)).to_inline_html
  end

  # The same summary as plain text for a list row: a reference is reduced to the
  # name of the record it names and never becomes a link, because the row
  # already carries its own Details link. The value is plain text, so the view
  # escapes it like any other string.
  def summary_text(record)
    MarkdownDescription.new(Current.universe, record_summary(record)).as_plain_text
  end

  # The one line a taxonomy tree row prints below its name. A content record
  # with a short summary shows **only** that summary, reduced to plain text: a
  # Location row is a glance, and the full profile belongs to the details page.
  # A Section's short summary is the imported chapter summary, and a tag
  # taxonomy has no summary at all, so its description is the row's line. `nil`
  # means the row has no second line, which is different from an empty one.
  def taxonomy_row_description(record)
    return record.description unless record.respond_to?(:summary) || record.respond_to?(:short_summary)

    summary_text(record).presence
  end

  private
    # Section carries the imported chapter `short_summary`; every other content
    # record spells the same answer `summary`. A record with neither has no
    # summary line, so the caller falls back to its description.
    def record_summary(record)
      if record.respond_to?(:short_summary) && record.short_summary.present?
        record.short_summary
      elsif record.respond_to?(:summary)
        record.summary
      end
    end

    # `key?` rather than a truthy test in both memos: "cannot write" and "no access
    # level" are answers this render repeats as often as the positive ones, and a
    # cached `false` or `nil` that read as a miss would put the query straight back.
    # Keyed by universe id because `_row_actions` asks about the record's universe
    # rather than the current one, and one universe's answer must never stand in
    # for another's.
    def universe_ability(universe, action)
      return false if universe.blank?

      abilities = (@universe_abilities ||= {})
      key = [ universe.id, action ]
      return abilities[key] if abilities.key?(key)

      abilities[key] = current_ability.can?(action, universe)
    end

    def universe_access_levels
      @universe_access_levels ||= {}
    end

    def tag_badge(tag)
      bgcolor = tag.respond_to?(:bgcolor) ? tag.bgcolor : "#d3d3d3"
      fgcolor = tag.respond_to?(:fgcolor) ? tag.fgcolor : "#000000"
      content_tag(:span, tag.name,
        class: "badge rounded-pill taxonomy-tag text-dark",
        style: "background-color: #{bgcolor} !important; color: #{fgcolor} !important;"
      )
    end
end
