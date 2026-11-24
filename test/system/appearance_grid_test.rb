require "application_system_test_case"

# The appearance grid's column headers are position pills, and the Scene's name
# and Section are behind a Bootstrap popover on hover or keyboard focus. Only a
# browser can show that the popover opens, so the case lives here.
class AppearanceGridTest < ApplicationSystemTestCase
  test "a reader jumps to a Scene column and a Character row, and the readout follows" do
    universe = universes(:universe_one)
    story = stories(:story_one)
    character = characters(:character_one)
    # A wide grid: the fixtures' three Scenes fit, so the scroll behaviour only
    # appears once the Story is wider than its content column.
    extended = 18.times.map do |index|
      story.scenes.create!(name: "Extended scene #{index + 1}", position: 10 + index)
    end
    extended.first.scene_characters.create!(character: character)

    sign_in_via_form(users(:user_one))
    visit universe_story_appearances_path(universe_slug: universe.slug, story_id: story)

    select "Scene 18 · Extended scene 8", from: "Jump to"

    assert_text "Jumped to Scene 18 · Extended scene 8."
    assert_selector ".appearance-grid thead th.is-jump-target-column", count: 1
    assert_operator page.evaluate_script("document.querySelector('.appearance-grid-scroll').scrollLeft"), :>, 0
    assert_selector ".analytics-nav-hint", text: /more scenes? to the right/

    select "Character one", from: "Jump to"

    assert_text "Jumped to Character one."
    assert_selector ".appearance-grid tbody tr.is-jump-target th", text: "Character one"
  end

  test "a scene header opens a popover naming its section and scene" do
    universe = universes(:universe_one)
    story = stories(:story_one)
    act = story.sections.create!(name: "Act One")
    sequence = story.sections.create!(name: "The Long Night", parent: act)
    scenes(:scene_two).update!(section: sequence)

    sign_in_via_form(users(:user_one))
    visit universe_story_appearances_path(universe_slug: universe.slug, story_id: story)

    header = find("a.appearance-grid-scene-link[aria-label='Scene 2: Scene two']")
    assert_equal "2", header.find(".appearance-grid-position").text.strip

    page.execute_script("arguments[0].focus()", header.native)

    assert_selector ".popover.show"
    assert_no_selector ".popover.show .popover-header"
    body = find(".popover.show .popover-body").text
    assert_equal [ "Act One", "The Long Night", "Scene: (2) Scene two" ],
      body.split("\n").map(&:strip)
  end
end
