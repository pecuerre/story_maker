require "test_helper"

class AnalyticsNavigationHelperTest < ActionView::TestCase
  include AnalyticsNavigationHelper

  setup do
    @story = stories(:story_one)
    @scenes = @story.scenes.reorder(:position, :id).to_a
    @paths = SectionPaths.build(@story.sections.reorder(:position, :id).to_a)
  end

  test "offers the sections in tree order, each with its first scene, and ungrouped last" do
    options = analytics_jump_sections(@scenes, @paths)

    assert_equal [ "Section one", "Section one / Section two", "Ungrouped" ],
      options.map { |option| option[:label] }
    assert_equal [ scenes(:scene_one), scenes(:scene_two), scenes(:scene_three) ],
      options.map { |option| option[:scene] }
    assert_equal [ sections(:section_one).id, sections(:section_two).id, nil ],
      options.map { |option| option[:section_id] }
  end

  test "a section with no scene is left out rather than offered as an option that jumps nowhere" do
    @story.sections.create!(name: "Empty act", position: 99)

    labels = analytics_jump_sections(@scenes, @paths).map { |option| option[:label] }

    assert_not_includes labels, "Empty act"
  end

  test "the first scene is the earliest in narrative order, not the first the section was opened with" do
    later = @story.scenes.create!(name: "Added later", position: 99, section: sections(:section_one))

    option = analytics_jump_sections(@story.scenes.reorder(:position, :id).to_a, @paths)
      .find { |entry| entry[:section_id] == sections(:section_one).id }

    assert_equal scenes(:scene_one), option[:scene]
    assert_not_equal later, option[:scene]
  end

  test "ungrouped is absent when every scene belongs to a section" do
    scenes(:scene_three).update!(section: sections(:section_one))

    labels = analytics_jump_sections(@story.scenes.reorder(:position, :id).to_a, @paths)
      .map { |option| option[:label] }

    assert_not_includes labels, "Ungrouped"
  end
end
