module AnalyticsNavigationHelper
  # The Sections a reader can jump to, in the Story's tree order and with the
  # first Scene each one holds in narrative order. Ungrouped comes last because
  # it is the group that is not a Section, not the first branch of the tree.
  #
  # A Section with no Scene is left out: an option that jumps nowhere is worse
  # than an option that is not there. The Scenes arrive in `(position, id)`
  # order from `AppearanceGrid` and `SceneMatrix`, so `first` is the earliest
  # Scene in that Section without a second sort.
  #
  # Each entry is `{ label:, scene:, section_id: }`; `section_id` is nil for
  # Ungrouped, which is also what tells the navigator which option value to
  # render. The id is read rather than the association so the grid, whose Scenes
  # are not preloaded with their Sections, pays no query per option.
  def analytics_jump_sections(scenes, section_paths)
    first_scene_by_section = scenes.group_by(&:section_id)

    grouped = section_paths.grouping_options.filter_map do |_label, section_id|
      next if section_id.blank?

      first_scene = first_scene_by_section[section_id]&.first
      next if first_scene.nil?

      { label: section_paths.label_for(section_id), scene: first_scene, section_id: section_id }
    end

    ungrouped = first_scene_by_section[nil]&.first
    grouped << { label: section_paths.ungrouped_label, scene: ungrouped, section_id: nil } if ungrouped

    grouped
  end
end
