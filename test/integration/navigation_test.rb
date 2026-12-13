require "test_helper"

class NavigationTest < ActionDispatch::IntegrationTest
  setup do
    @universe = universes(:universe_one)
    @story = stories(:story_one)
    sign_in_as(users(:user_one))
  end

  test "without a selected universe the top bar only offers the landing page" do
    get universes_url

    assert_response :success
    assert_select "aside.workspace-sidebar", 0
    assert_select "aside.right-sidebar", 0
    assert_select "main#main-content", 1
    # The brand is the landing page, so there is no scope control until a
    # universe is current: this page is the picker.
    assert_select "nav a.navbar-brand[href=?]", root_path, text: "Universe Maker"
    assert_select "nav .navbar-nav .nav-item", 0
    assert_select "nav .navbar-nav a", 0
    assert_select "#scope-switcher", 0
    # The navbar carries two Bootstrap dropdowns for a signed-in reader — the
    # notifications bell and the account menu — and the search results panel is the
    # search box's own listbox, not a third menu.
    assert_select "nav .navbar-actions .dropdown", 2
    assert_select "nav .dropdown .notification-menu", 1
    assert_select ".page-header h1", text: "Universes"
    assert_select ".page-actions a", text: /New universe/
    assert_select "a", text: "Dashboard", count: 0
    assert_select "aside", text: /Universe Analyzer/, count: 0
  end

  test "the search box is on every page, and offers the platform where there is no universe" do
    {
      universes_url => search_path,
      universe_url(@universe) => universe_search_path(universe_slug: @universe.slug),
      universe_story_url(universe_slug: @universe.slug, id: @story) => universe_search_path(universe_slug: @universe.slug)
    }.each do |page, form_action|
      get page

      assert_response :success
      assert_select "nav form.navbar-search[data-controller=search][action=?]", form_action, count: 1
      assert_select "nav input[name=q][role=combobox][aria-expanded=false]", 1
      # The results panel is a listbox the controller fills; it starts empty and
      # hidden, so a reader without scripting never meets a stale answer.
      assert_select "nav [role=listbox][data-search-target=results][hidden]", 1
      assert_select "nav [role=status][aria-live=polite][data-search-target=status]", 1
    end

    get universes_url
    assert_select "nav select[name=scope] option[value=platform][selected]", 1

    get universe_url(@universe)
    assert_select "nav select[name=scope] option[value=universe][selected]", 1
  end

  test "a selected universe shows the workspace, direct Bible links, and tools" do
    get universe_url(@universe)

    assert_response :success
    assert_select "nav a.navbar-brand[href=?]", root_path, text: "Universe Maker"
    # One scope control states the current universe and opens the switcher. It is
    # not a destination, so it claims no page as current; the dialog marks the
    # current universe and story instead.
    assert_select "nav .navbar-nav .nav-item", 1
    assert_select "nav button.navbar-scope-switcher[data-bs-toggle=modal][data-bs-target=?]",
      "#scope-switcher", text: /#{@universe.name}/
    assert_select "nav .navbar-nav a", 0
    assert_select "#scope-switcher .modal-title", text: "Switch universe or story"
    assert_select "#scope-switcher a[href=?][aria-current=true]", universe_path(@universe) do
      assert_select ".badge", text: "Current"
    end
    assert_select "#scope-switcher a[href=?]", universe_path(universes(:universe_two))
    assert_select "#scope-switcher a[href=?]", universe_story_path(universe_slug: @universe.slug, id: @story),
      text: /#{@story.name}/
    assert_select "#scope-switcher a[href=?][aria-current=true]",
      universe_story_path(universe_slug: @universe.slug, id: @story), count: 0
    assert_select "#scope-switcher .scope-switcher-group", text: /No story is current/
    assert_select "#scope-switcher a[href=?]", universe_stories_path(universe_slug: @universe.slug), text: "All stories"
    assert_select "#scope-switcher a[href=?]", universes_path, text: "All universes"
    assert_select "nav .navbar-actions .dropdown", 2

    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Story workspace"
    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Universe Bible"
    # Story analytics needs a selected story, so it is absent from the picker state.
    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Story analytics", count: 0
    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Configuration", count: 0
    assert_select "aside.workspace-sidebar a", text: "All stories"
    assert_select "aside.workspace-sidebar a", text: "New story", count: 0
    assert_select "aside.workspace-sidebar a.sidebar-link[href='#'][aria-disabled=true][data-placeholder-link=true]",
      text: /Scenes/
    assert_select "aside.workspace-sidebar a.sidebar-link[href='#'][aria-disabled=true][data-placeholder-link=true]",
      text: /Plots/
    assert_select "aside.workspace-sidebar a.sidebar-link[href='#'][aria-disabled=true][data-placeholder-link=true]",
      text: /Sections/
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story),
      count: 0
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: @story),
      count: 0

    assert_select "aside.workspace-sidebar section[aria-labelledby='universe-bible-title'] .sidebar-group-title", 0
    {
      characters: universe_characters_path(universe_slug: @universe.slug),
      locations: universe_locations_path(universe_slug: @universe.slug),
      events: universe_events_path(universe_slug: @universe.slug),
      items: universe_items_path(universe_slug: @universe.slug)
    }.each do |label, path|
      assert_select "aside.workspace-sidebar section[aria-labelledby='universe-bible-title'] a.sidebar-link[href=?]",
        path do
        assert_select ".sidebar-link-label", text: label.to_s.capitalize
      end
    end
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_relations_path(universe_slug: @universe.slug), count: 0
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_ownerships_path(universe_slug: @universe.slug), count: 0
    # Routes and Map are the other two tabs of the Locations workspace rather
    # than destinations of their own, so the sidebar keeps one Locations entry
    # and the two routes are reachable from its tab strip.
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_routes_path(universe_slug: @universe.slug), count: 0
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_map_path(universe_slug: @universe.slug), count: 0

    # Configuration and Tags moved to the right utility sidebar, so the left
    # column keeps no tools section and no taxonomy entry.
    assert_select "aside.workspace-sidebar section[aria-labelledby='configuration-title']", count: 0
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_tags_path(universe_slug: @universe.slug), count: 0
    # The Timeline is the second tab of the Event workspace rather than a
    # destination of its own, so the sidebar has no separate entry for it and the
    # route is reachable from the Event workspace's tab strip.
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_timeline_path(universe_slug: @universe.slug), count: 0
    assert_select "aside.workspace-sidebar a", text: "Tags", count: 0
    assert_select "aside.workspace-sidebar a", text: "Members", count: 0

    assert_select "aside.right-sidebar.offcanvas-xl.offcanvas-end", 1
    assert_select "button[data-bs-target='#workspace-tools-navigation']", text: /Tools/
    assert_select "aside.right-sidebar .sidebar-section-title", text: "Configuration"
    assert_select "aside.right-sidebar .sidebar-section-title", text: "Collaboration"
    assert_select "aside.right-sidebar .sidebar-section-title", text: "Settings", count: 0
    assert_select "aside.right-sidebar .sidebar-context--tools .sidebar-eyebrow", text: "Universe tools"
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link", text: "Tags"
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link[href=?]",
      universe_tags_path(universe_slug: @universe.slug)
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link", text: "Members"

    # The Collaboration group keeps no placeholder. Conflicts, Branches, and Forks
    # were removed as noise with no model and no product decision behind them, and
    # Collaborators is reserved for the pages that will replace them, so what is
    # left in this group is the two live entries above.
    assert_select "aside.right-sidebar section[aria-labelledby='collaboration-tools-title'] a[href='#']", count: 0
    assert_select "aside.right-sidebar section[aria-labelledby='collaboration-tools-title'] a.sidebar-placeholder-link", count: 0
  end

  test "the scope switcher shows the reader's access boundary and both current scopes" do
    private_universe = Universe.create!(owner: users(:user_two), name: "Private archive", private: true)
    UniverseMembership.create!(universe: private_universe, user: users(:user_one), access_level: :read)
    hidden_universe = Universe.create!(owner: users(:user_two), name: "Hidden archive", private: true)

    get universe_story_url(universe_slug: @universe.slug, id: @story)

    assert_response :success
    assert_select "#scope-switcher a[href=?]", universe_path(private_universe) do
      assert_select ".badge", text: "Private"
    end
    assert_select "#scope-switcher a", text: /Hidden archive/, count: 0
    assert_select "#scope-switcher a[href=?][aria-current=true]", universe_path(@universe)
    assert_select "#scope-switcher a[href=?][aria-current=true]",
      universe_story_path(universe_slug: @universe.slug, id: @story)
    assert_select "#scope-switcher .scope-switcher-description", text: @story.description

    # A guest's list is public universes only; a private universe's name is not
    # information a guest may have, so it is absent rather than disabled.
    sign_out
    get universe_url(@universe)

    assert_response :success
    assert_select "#scope-switcher a[href=?]", universe_path(private_universe), count: 0
    assert_select "#scope-switcher a", text: /Private archive/, count: 0
    assert_select "#scope-switcher a[href=?]", universe_path(@universe)
    assert_select "#scope-switcher a[href=?]", universe_path(universes(:universe_two))
  end

  test "the scope switcher says when a universe has no stories" do
    universe = Universe.create!(owner: users(:user_one), name: "Empty archive")

    get universe_url(universe)

    assert_response :success
    assert_select "#scope-switcher .scope-switcher-empty", text: "This universe has no stories yet."
    assert_select "#scope-switcher a[href=?]", universe_stories_path(universe_slug: universe.slug), text: "All stories"
  end

  test "the universe page is the story picker and owns New story" do
    get universe_url(@universe)

    assert_response :success
    assert_select ".page-actions a[href=?]", new_universe_story_path(universe_slug: @universe.slug),
      text: /New story/
    assert_select ".page-actions a[href=?]", universe_stories_path(universe_slug: @universe.slug),
      text: "All stories"
    assert_select ".list-group a[href=?]",
      universe_story_path(universe_slug: @universe.slug, id: @story), text: @story.name
  end

  test "a read-only member and a guest are not offered New story" do
    private_universe = Universe.create!(owner: users(:user_two), name: "Private universe", private: true)
    UniverseMembership.create!(universe: private_universe, user: users(:user_one), access_level: :read)

    get universe_url(private_universe)
    assert_response :success
    assert_select ".page-actions a[href=?]", new_universe_story_path(universe_slug: private_universe.slug),
      count: 0

    sign_out
    get universe_url(@universe)
    assert_response :success
    assert_select ".page-actions a[href=?]", new_universe_story_path(universe_slug: @universe.slug), count: 0
  end

  test "a guest keeps Tags in the right Configuration section without Members" do
    sign_out
    get universe_url(@universe)

    assert_response :success
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link", text: "Tags"
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link",
      text: "Members", count: 0
  end

  test "a selected story adds story structure while the right Configuration contains Tags" do
    get universe_story_url(universe_slug: @universe.slug, id: @story)

    assert_response :success
    # One scope control states both names and never claims a page as current; the
    # dialog marks the current universe and story instead.
    assert_select "nav .navbar-nav .nav-item", 1
    assert_select "nav button.navbar-scope-switcher", text: /#{@universe.name}/
    assert_select "nav button.navbar-scope-switcher", text: /#{@story.name}/
    assert_select "nav .navbar-nav a.nav-link", 0
    assert_select "#scope-switcher a[href=?][aria-current=true]",
      universe_story_path(universe_slug: @universe.slug, id: @story) do
      assert_select ".badge", text: "Current"
    end
    assert_select "#scope-switcher a[href=?][aria-current=true]", universe_path(@universe)
    assert_select "nav .navbar-actions .dropdown", 2

    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Story workspace"
    assert_select "aside.workspace-sidebar a.sidebar-link[href=?]",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: @story) do
      assert_select ".sidebar-link-label", text: "Sections"
      assert_select ".sidebar-count", text: "2"
    end
    assert_select "aside.workspace-sidebar a.sidebar-link[href=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story) do
      assert_select ".sidebar-link-label", text: "Scenes"
      assert_select ".sidebar-count", text: "3"
    end
    assert_select "aside.workspace-sidebar a.sidebar-link[href=?]",
      universe_story_plots_path(universe_slug: @universe.slug, story_id: @story) do
      assert_select ".sidebar-link-label", text: "Plots"
      assert_select ".sidebar-count", text: "1"
    end
    assert_select "aside.workspace-sidebar a.sidebar-link[href='#']", text: /Scenes/, count: 0
    assert_select "aside.workspace-sidebar a.sidebar-link[href='#']", text: /Plots/, count: 0
    # The Story workspace order is the reading order of the Story itself.
    assert_select "aside.workspace-sidebar section[aria-labelledby='story-workspace-title'] .sidebar-link-label" do |labels|
      assert_equal [ "Story overview", "Sections", "Scenes", "Plots", "Export" ], labels.map(&:text)
    end
    # Story analytics is its own block, and the Scene workspace no longer owns
    # these destinations as tabs.
    assert_select "aside.workspace-sidebar .sidebar-section-title", text: "Story analytics"
    assert_select "aside.workspace-sidebar section[aria-labelledby='story-analytics-title'] .sidebar-link-label" do |labels|
      assert_equal [ "Narrative order", "Appearances", "Scene matrix" ], labels.map(&:text)
    end
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_tags_path(universe_slug: @universe.slug), count: 0
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link", text: "Tags"
    assert_select "aside.right-sidebar section[aria-labelledby='configuration-title'] a.sidebar-link", text: "Members"

    # The inspector shows page-relevant details beside Configuration and
    # Collaboration: a selected story's section, Plot, and scene counts.
    assert_select "aside.right-sidebar .sidebar-section-title", text: "Inspector"
    assert_select "aside.right-sidebar #inspector-title", 1
    assert_select "aside.right-sidebar section[aria-labelledby='inspector-title'] .inspector-row", 3
    assert_select "aside.right-sidebar .inspector-row-label", text: "Sections"
    assert_select "aside.right-sidebar .inspector-row-value", text: "2"
    assert_select "aside.right-sidebar .inspector-row-label", text: "Plots"
    assert_select "aside.right-sidebar .inspector-row-value", text: "1"
    assert_select "aside.right-sidebar .inspector-row-value", text: "3"
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_story_section_tags_path(universe_slug: @universe.slug, story_id: @story), count: 0
    assert_select "aside.workspace-sidebar a[href=?]",
      universe_story_scene_tags_path(universe_slug: @universe.slug, story_id: @story), count: 0

    {
      characters: universe_characters_path(universe_slug: @universe.slug),
      locations: universe_locations_path(universe_slug: @universe.slug),
      events: universe_events_path(universe_slug: @universe.slug),
      items: universe_items_path(universe_slug: @universe.slug)
    }.each do |label, path|
      assert_select "aside.workspace-sidebar a.sidebar-link[href=?]", path do
        assert_select ".sidebar-link-label", text: label.to_s.capitalize
      end
    end

    # The Event entry stays current while its Timeline tab is open, because the
    # two are one workspace rather than two destinations.
    get universe_timeline_url(universe_slug: @universe.slug)

    assert_select "aside.workspace-sidebar a.sidebar-link.active[aria-current=page][href=?]",
      universe_events_path(universe_slug: @universe.slug)

    # The selected story is remembered for the rest of the session.
    get universe_url(@universe)
    assert_select "aside.workspace-sidebar a.sidebar-link[href=?]",
      universe_story_path(universe_slug: @universe.slug, id: @story),
      text: /Story overview/
  end

  test "another page of the same universe keeps the story context without claiming a current page" do
    get universe_story_url(universe_slug: @universe.slug, id: @story)
    get universe_characters_url(universe_slug: @universe.slug)

    assert_response :success
    assert_select "nav button.navbar-scope-switcher", text: /#{@story.name}/
    assert_select "nav .navbar-nav a.nav-link", 0
    assert_select "aside.workspace-sidebar a.sidebar-link.active[aria-current=page][href=?]",
      universe_characters_path(universe_slug: @universe.slug)
    assert_select "aside.workspace-sidebar a.sidebar-link[href=?]",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: @story)
    assert_select "nav.content-tabs a", 4
    assert_select "nav.content-tabs a.active[aria-current=page][href=?]",
      universe_characters_path(universe_slug: @universe.slug)
    {
      characters: universe_characters_path(universe_slug: @universe.slug),
      relations: universe_relations_path(universe_slug: @universe.slug),
      network: universe_character_network_path(universe_slug: @universe.slug),
      "Character tag one": universe_character_tag_path(
        universe_slug: @universe.slug, id: character_tags(:character_tag_one), from: "workspace"
      )
    }.each do |label, path|
      assert_select "nav.content-tabs a[href=?]", path, text: label.to_s.capitalize
    end
  end

  test "settings is a top bar entry on every page, not a Configuration link" do
    # A theme belongs to the browser rather than to a universe, so the entry
    # follows the reader out of the workspace, and the Configuration section
    # stays about universe configuration. It lives inside the account menu,
    # which is the top bar's only action.
    [ universes_url, universe_url(@universe), universe_story_url(universe_slug: @universe.slug, id: @story) ].each do |path|
      get path

      assert_response :success
      assert_select "nav.navbar .navbar-actions .dropdown a[href=?]", settings_path, text: /Settings/
      assert_select "nav.navbar .navbar-actions .dropdown a[href=?][aria-current=page]", settings_path, count: 0
      assert_select "aside.right-sidebar a[href=?]", settings_path, count: 0
      assert_select "aside.workspace-sidebar a[href=?]", settings_path, count: 0
    end
  end

  test "the account menu is the top bar's only action and holds settings" do
    sign_out
    get universes_url

    # A guest gets the account menu and no bell: there is nothing in a notifications
    # list addressed to somebody with no account, and asking would cost a query.
    # The button says the way in, because that is the state a guest is in.
    assert_select "nav .navbar-actions .dropdown", 1
    assert_select "nav .dropdown .notification-menu", 0
    assert_select "nav .navbar-account .dropdown-toggle", text: "Log in"
    assert_select "nav .navbar-account .navbar-account-name", count: 0
    assert_select "nav .dropdown a[href=?]", settings_path, text: /Settings/
    assert_select "nav .dropdown a[href=?]", new_session_path, text: "Log in"
    assert_select "nav .dropdown button", text: "Log out", count: 0
  end

  test "a signed-in account menu names the reader and holds settings and logout" do
    get universes_url

    # The account menu is one of the navbar's two dropdowns, so this asserts inside
    # it rather than counting the navbar's menus — the bell's own rules are
    # `notifications_controller_test.rb`'s and `review_workflow_test.rb`'s.
    assert_select "nav .navbar-actions .dropdown", 2
    assert_select "nav .navbar-account .navbar-account-name", text: users(:user_one).name
    assert_select "nav .dropdown .navbar-account-label", text: users(:user_one).email_address
    assert_select "nav .dropdown a[href=?]", settings_path, text: /Settings/
    assert_select "nav .dropdown a[href=?]", new_session_path, count: 0
    assert_select "nav .dropdown button", text: "Log out"
  end
end
