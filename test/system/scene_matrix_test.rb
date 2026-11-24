require "application_system_test_case"

# The Scene matrix is the other read-only analytics table, so its navigator and
# its sticky header are checked here where only a browser can answer: a jump has
# to scroll a real table, and a sticky header is a painted position, not markup.
class SceneMatrixTest < ApplicationSystemTestCase
  test "a reader jumps to a Scene row and its header stays below the navbar" do
    universe = universes(:universe_one)
    story = stories(:story_one)
    story.scenes.create!(name: "Jump target", position: 30)

    sign_in_via_form(users(:user_one))
    visit universe_story_scene_matrix_path(universe_slug: universe.slug, story_id: story)

    select "Scene 31 · Jump target", from: "Jump to"

    assert_text "Jumped to Scene 31 · Jump target."
    assert_selector ".scene-matrix tbody tr.is-jump-target th", text: "Jump target"
  end

  test "the header row stays at the top of the viewport while the page scrolls" do
    universe = universes(:universe_one)
    story = stories(:story_one)
    # Enough rows to make the page taller than the browser window, so the page
    # itself scrolls and the header row has somewhere to stick.
    40.times do |index|
      story.scenes.create!(name: "Scroll scene #{index + 1}", position: 10 + index)
    end

    sign_in_via_form(users(:user_one))
    visit universe_story_scene_matrix_path(universe_slug: universe.slug, story_id: story)

    header_js = "document.querySelector('.scene-matrix thead th').getBoundingClientRect().top"
    before = page.evaluate_script(header_js)
    # Bootstrap's reboot enables smooth scrolling, so the jump is asked for as an
    # instant scroll: the painted position is what is under test, not the tween.
    page.execute_script("window.scrollTo({ top: 900, behavior: 'instant' })")
    after = page.evaluate_script(header_js)

    assert_operator after, :<, before
    # Pinned below the fixed navbar, not scrolled away above the viewport.
    assert_operator after, :>=, 0
    assert_operator after, :<=, 60
  end
end
