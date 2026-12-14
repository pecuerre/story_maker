# Scene-specific descriptors for the stable HTML editor and the grouping
# workspace, plus the two answers every Scene participation surface shares. Scene
# JSON is not used: the Scene flow keeps the HTML
# redirect/re-render responsibility, and the JSON+Stimulus responsibility stays
# with the Element and presence-link flows added in later slices.
module ScenesHelper
  # The label beside a stored Scene status. The value is code-owned data, so only
  # the label is translated; `scene_status_label` is the one answer the row, the
  # details page, the form, and the filter summary use.
  def scene_status_label(status)
    t("scenes.statuses.#{status}")
  end

  def scene_archived_label
    t("scenes.archived")
  end

  # The Section group of a Scene, or nil when it is ungrouped. Grouping is
  # organization only, so this is never used to derive an order.
  def scene_grouping_label(scene, section_paths)
    section_paths.label_for(scene.section_id)
  end

  # The same label for a group heading, where a nil id is the Ungrouped group
  # rather than an unknown Section. The word comes from `SectionPaths` rather
  # than from this helper, so the Section selector and this heading cannot
  # disagree about what the group is called.
  def scene_grouping_label_by_id(section_paths, section_id)
    section_paths.label_for(section_id) || section_paths.ungrouped_label
  end

  # [ label, value ] pairs for a picker of universe records, in the order it is
  # given.
  #
  # The label is the author's own record name and the value is the record id, so
  # neither is translated. `[ label, value ]` is Rails' own order and the reverse
  # of what a `data-*` pair or a serialized hash looks like, which is why the three
  # Scene pickers that offer a flat list share one method rather than three
  # spellings: a reversed pair still renders a full-looking dropdown and submits
  # the wrong value, and a name sent where an id belongs fails the model's
  # reference validation rather than selecting the wrong row.
  def name_id_choices(records)
    records.map { |record| [ record.name, record.id ] }
  end

  # The free-text role as a Scene row states it, or the honest statement that the
  # author recorded the appearance without saying how.
  #
  # A blank role is a real state, not a missing value, so it is stated rather than
  # rendered as an empty cell. Only the fallback sentence is chrome: the role
  # itself is the author's own words and is returned unchanged.
  #
  # This has one home because five surfaces answer the same question — the
  # Characters, Items, Locations, and Events tabs, and the "Appears in Scenes"
  # section on a record's own details page — and a Character linked in one of them
  # and the same Character on another page have to be described identically. Both
  # entry types answer `#role`, which is the only thing this reads.
  #
  # It takes no view of *why* a row exists. `SceneAppearances::Entry` calls it only
  # for a stored link, because a derived speaker and a depicted Event never carry
  # a role at all; the three tabs have no such row to confuse.
  def scene_role_label(entry)
    entry.role.presence || t("scenes.participation.no_role")
  end

  # [ label, value ] pairs for the Events tab's picker: every Universe Event, in
  # the order it is given.
  #
  # The label is the Event's own `display_label` rather than the `display_string`
  # a search document stores, so the picker reads in the reader's language; the
  # value is the record id. Neither is translated. The modal supplies its own
  # blank **Choose an event** option, and a blank submission is a `400` rather
  # than a link to no Event.
  def scene_event_choices(events)
    events.map { |event| [ event.display_label, event.id ] }
  end

  # [ label, value ] pairs for the optional point-of-view selector: the
  # universe's characters. The blank **None** option comes from the form's own
  # `include_blank`, so the select carries it exactly once. Any character of the
  # universe may present any of its stories' scenes; the same-Universe rule is
  # enforced by the model, and a blank value records no point of view.
  def scene_pov_character_choices(characters)
    characters.map { |character| [ character.name, character.id ] }
  end

  # The Scene's own in-world time point, formatted with the same minute
  # precision as the event datetimes. It is deliberately not derived from the
  # linked Event.
  def scene_in_world_time(scene)
    return if scene.datetime.blank?

    scene.datetime.strftime("%Y-%m-%d %H:%M")
  end

  # [ label, value ] pairs for the optional Scene Tag selector. The path is
  # built from the already-loaded Story list so a nested tag does not trigger a
  # parent query for every checkbox/option.
  def scene_tag_choices(tags, paths = SceneTagPaths.build(tags))
    paths.choices.presence || tags.map { |tag| [ paths.label_for(tag) || tag.name, tag.id ] }
  end

  # What the datetime-local field must render. A rejected value is kept as the
  # author typed it, so a validation error never silently clears the input. A
  # stored value keeps its seconds, so opening this form and saving it again
  # round-trips the column instead of rewriting it to zero seconds.
  def scene_datetime_field_value(scene)
    return scene.datetime.strftime(ApplicationHelper::DATETIME_LOCAL_FORMAT) if scene.datetime.present?

    raw = scene.read_attribute_before_type_cast(:datetime)
    raw.is_a?(String) ? raw : nil
  end

  # Whether one of the Scene editor's optional groups must start open because a
  # field inside it was rejected. A group's summary is the only control that
  # reveals the field, so recovery opens it rather than hiding the control the
  # error summary sent the author to. The attributes are the model's own error
  # keys, not the form's `_id` names: `Scene` reports a rejected reference under
  # `section`, `pov_character`, `plots`, `events`, and `scene_tags`.
  def scene_form_group_open?(scene, *attributes)
    attributes.any? { |attribute| scene.errors.include?(attribute) }
  end

  # "Label: value" descriptions of the filters currently in effect, in the order
  # the search area lists them. The result set of a long story is otherwise
  # ambiguous, and an empty result has to be able to say what caused it.
  #
  # Each entry is its own key rather than one frame with the field name
  # interpolated, because "In-world from 2026-09-11" is a different sentence in
  # each language than "Section: <path>" is.
  def scene_filter_summaries(filter, section_paths, scene_tag_paths)
    summaries = []
    summaries << t("scenes.filter.summaries.search", value: filter.text) if filter.text.present?
    if filter.ungrouped?
      summaries << t("scenes.filter.summaries.section", value: section_paths.ungrouped_label)
    elsif filter.section_id
      summaries << t("scenes.filter.summaries.section", value: section_paths.label_for(filter.section_id))
    end
    if filter.scene_tag
      summaries << t("scenes.filter.summaries.scene_tag", value: scene_tag_paths.label_for(filter.scene_tag))
    end
    summaries << t("scenes.filter.summaries.status", value: scene_status_label(filter.status)) if filter.status
    if filter.scene_status_label
      summaries << t("scenes.filter.summaries.custom_status", value: filter.scene_status_label.name)
    end
    unless filter.archived.nil?
      summaries << t("scenes.filter.summaries.archived",
        value: t("scenes.filter.archived_values.#{filter.archived? ? "archived" : "active"}"))
    end
    summaries << t("scenes.filter.summaries.from", value: filter.from_date.iso8601) if filter.from_date
    summaries << t("scenes.filter.summaries.to", value: filter.to_date.iso8601) if filter.to_date
    summaries
  end
end
