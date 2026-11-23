require "application_system_test_case"

# The scope switcher's two triggers are the part only a browser can show: the top
# bar's control is visible from `lg` up, the workspace bar's Switch button is the
# one below it, and both open the same Bootstrap dialog with focus on the current
# universe.
class ScopeSwitcherTest < ApplicationSystemTestCase
  setup do
    @user = users(:user_one)
    @universe = universes(:universe_one)
    @story = stories(:story_one)
    @other_story = stories(:story_alt)
  end

  teardown do
    page.driver.browser.manage.window.resize_to(1400, 1400) if page.driver.browser
  end

  test "the top bar switcher opens the dialog and changes story" do
    sign_in_via_form(@user)
    visit universe_story_path(universe_slug: @universe.slug, id: @story)

    find("button.navbar-scope-switcher").click

    assert_selector "#scope-switcher.show"
    within "#scope-switcher" do
      assert_selector ".modal-title", text: "Switch universe or story"
      assert_selector "a[href='#{universe_story_path(universe_slug: @universe.slug, id: @story)}'][aria-current='true']"
      # The controller claims focus for the current universe once Bootstrap has
      # finished showing the dialog.
      assert_selector "a[href='#{universe_path(@universe)}'][aria-current='true']:focus"

      find("a", text: @other_story.name).click
    end

    assert_current_path universe_story_path(universe_slug: @universe.slug, id: @other_story),
      wait: REFRESH_WAIT
    assert_selector "button.navbar-scope-switcher", text: @other_story.name
  end

  test "below lg the workspace bar opens the same dialog and changes universe" do
    sign_in_via_form(@user)
    page.driver.browser.manage.window.resize_to(720, 900)
    visit universe_path(@universe)

    assert_no_selector "button.navbar-scope-switcher", visible: true
    within ".mobile-workspace-actions" do
      click_button "Switch"
    end

    assert_selector "#scope-switcher.show"
    within "#scope-switcher" do
      find("a", text: universes(:universe_two).name).click
    end

    assert_current_path universe_path(universes(:universe_two)), wait: REFRESH_WAIT
    assert_selector ".mobile-workspace-universe", text: universes(:universe_two).name
    assert_no_selector "#scope-switcher.show"
  end
end
