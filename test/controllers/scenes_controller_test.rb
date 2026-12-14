require "test_helper"

class ScenesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @universe = universes(:universe_one)
    @story = stories(:story_one)
    @scene = scenes(:scene_one)
    sign_in_as(users(:user_one))
  end

  # A public universe grants write access to every signed-in user, so the
  # read-only collaborator case needs a private universe with a read membership.
  def private_story
    universe = Universe.create!(owner: users(:user_one), name: "Private scenes", slug: "private-scenes", private: true)
    [ universe, Story.create!(universe: universe, name: "Private story") ]
  end

  def sign_in_read_only_member(universe)
    UniverseMembership.create!(universe: universe, user: users(:user_two), access_level: :read)
    sign_out
    sign_in_as(users(:user_two))
  end

  # The titles in the order the list rendered them, so a filter assertion says
  # which scenes survived it without depending on row markup.
  def listed_scene_titles
    css_select(".entity-list .entity-title").map { |title| title.text.squish }
  end

  test "index lists the story scenes in narrative order with writer controls" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "h1", text: "Scenes"
    assert_select ".entity-list .entity-row", 3
    assert_select ".entity-list .entity-title" do |titles|
      assert_equal [ "Scene one", "Scene two", "Scene three" ], titles.map(&:text)
    end
    assert_select ".entity-list .badge[aria-label^=?]", "Narrative position" do |badges|
      assert_equal [ "1", "2", "3" ], badges.map { |badge| badge.text.strip }
    end
    assert_select "a[href=?]", universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_select "a[href=?]", new_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story)
    assert_select "a[href=?]", edit_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_select "form[action=?][method=?]",
      move_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene), "post"
    assert_select "nav.content-tabs a.active[aria-current=page][href=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)
    assert_select "a.sidebar-link.active[aria-current=page][href=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story) do
      assert_select ".sidebar-link-label", text: "Scenes"
      assert_select ".sidebar-count", text: "3"
    end
  end

  test "index labels each scene with its section path or an ungrouped indicator" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    grouping_badges = css_select(".entity-row .badge").map { |badge| badge.text.squish }
    assert_includes grouping_badges, "Section one"
    assert_includes grouping_badges, "Section one / Section two"
    assert_includes grouping_badges, "Ungrouped"
  end

  test "index badges each scene with its writing status" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    status_badges = css_select(".entity-row .badge").map { |badge| badge.text.squish }
    assert_includes status_badges, "Final"
    assert_includes status_badges, "Revised"
    assert_includes status_badges, "Draft"
  end

  test "index shows scene tag badges for tagged scenes" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select ".entity-row .taxonomy-tag", text: "Scene tag one"
    assert_select ".entity-row .taxonomy-tag", text: "Scene tag two"
  end

  test "index does not confuse section order with narrative order" do
    # A section created later still cannot reorder the sequence.
    stories(:story_one).sections.create!(name: "Later section")

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)
    assert_select ".entity-list .entity-title" do |titles|
      assert_equal [ "Scene one", "Scene two", "Scene three" ], titles.map(&:text)
    end
  end

  test "index disables the move controls at the sequence boundaries" do
    move_url = move_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene)
    last_url = move_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_select "form[action=?] button[data-scene-move=up][disabled]", move_url, 1
    assert_select "form[action=?] button[data-scene-move=down][disabled]", move_url, 0
    assert_select "form[action=?] button[data-scene-move=up][disabled]", last_url, 0
    assert_select "form[action=?] button[data-scene-move=down][disabled]", last_url, 1
  end

  test "index only lists scenes of the current story" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: stories(:story_alt))

    assert_response :success
    assert_select ".entity-list .entity-row", 1
    assert_select ".entity-title", text: "Alt scene"
  end

  test "index renders a search area scoped to the current story" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "form[action=?][method=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story), "get" do
      assert_select "input[type=search][name=q]"
      assert_select "select[name=section_id] option[value='']", text: "All sections"
      assert_select "select[name=section_id] option[value=?]", SceneFilter::UNGROUPED, text: "Ungrouped"
      assert_select "select[name=section_id] option[value=?]", sections(:section_one).id, text: "Section one"
      assert_select "select[name=section_id] option[value=?]", sections(:section_two).id, text: "— Section two"
      assert_select "select[name=scene_tag_id] option[value=?]", scene_tags(:scene_tag_two).id,
        text: "Scene tag one / Scene tag two"
      assert_select "select[name=scene_tag_id] option[value=?]", scene_tags(:scene_tag_three).id, count: 0
      assert_select "select[name=status] option[value='']", text: "All statuses"
      Scene::STATUSES.each do |status|
        assert_select "select[name=status] option[value=?]", status,
          text: I18n.t("scenes.statuses.#{status}")
      end
      assert_select "select[name=scene_status_label_id] option[value='']", text: "All custom status labels"
      assert_select "select[name=scene_status_label_id] option[value=?]",
        scene_status_labels(:label_one).id, text: "Needs polish"
      assert_select "select[name=archived] option[value='']", text: "Active and archived"
      assert_select "select[name=archived] option[value=true]", text: "Archived scenes"
      assert_select "select[name=archived] option[value=false]", text: "Active scenes"
      assert_select "input[type=date][name=from]"
      assert_select "input[type=date][name=to]"
      assert_select "input[type=submit][value=?].btn-outline-secondary", "Filter scenes"
    end
  end

  test "index narrows the list by text over the title and description" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "second")

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select ".scene-filter", text: /Showing 1 scene of 3 scenes/

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "FIRST SCENE")

    assert_equal [ "Scene one" ], listed_scene_titles
  end

  test "index redirects a form submission to the canonical filter query" do
    # Every search field is submitted, including the empty ones.
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      q: "second", section_id: "", scene_tag_id: "", from: "", to: "")

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "second")

    follow_redirect!

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles

    # An all-empty submission is the unfiltered list, and a canonical query never
    # redirects again.
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "")

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)
  end

  test "index filters by section group, including the ungrouped group" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      section_id: sections(:section_two).id)

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select ".scene-filter", text: /Section: Section one \/ Section two/

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, section_id: SceneFilter::UNGROUPED)

    assert_equal [ "Scene three" ], listed_scene_titles
    assert_select ".scene-filter", text: /Section: Ungrouped/
  end

  test "index filters by scene tag" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      scene_tag_id: scene_tags(:scene_tag_one).id)

    assert_response :success
    assert_equal [ "Scene one" ], listed_scene_titles
    assert_select ".scene-filter", text: /Scene tag: Scene tag one/
  end

  test "index filters by writing status" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, status: "revised")

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select ".scene-filter", text: /Status: Revised/
  end

  test "index shows custom status labels and archived scenes" do
    scenes(:scene_two).update!(scene_status_label: scene_status_labels(:label_one), archived: true)

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select ".entity-row .badge", text: "Needs polish"
    assert_select ".entity-row .badge", text: "Archived"
    assert_select ".entity-row .badge[title=?]", I18n.t("scenes.index.archived_title")
  end

  test "index filters by custom status label and archive state" do
    scenes(:scene_two).update!(scene_status_label: scene_status_labels(:label_one), archived: true)

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      scene_status_label_id: scene_status_labels(:label_one).id)

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select ".scene-filter", text: /Custom status label: Needs polish/

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, archived: "true")
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select ".scene-filter", text: /Archive: Archived scenes/

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, archived: "false")
    assert_equal [ "Scene one", "Scene three" ], listed_scene_titles
    assert_select ".scene-filter", text: /Archive: Active scenes/
  end

  test "index reports an unknown status filter instead of showing an empty list" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, status: "published")

    assert_response :success
    assert_equal [ "Scene one", "Scene two", "Scene three" ], listed_scene_titles
    assert_includes flash[:alert], "not a known scene status"
  end

  test "index filters by an inclusive in-world date range and leaves untimed scenes out" do
    url = universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    get url, params: { from: "2026-09-11", to: "2026-09-11" }

    assert_response :success
    assert_equal [ "Scene one", "Scene three" ], listed_scene_titles
    assert_select ".scene-filter", text: /In-world from 2026-09-11/
    assert_select ".scene-filter", text: /In-world to 2026-09-11/

    get url, params: { from: "2026-09-12" }

    assert_equal [], listed_scene_titles
    assert_select ".empty-title", text: "No scenes match these filters"
  end

  test "index combines the filters without changing the story's order" do
    @story.scenes.create!(name: "Another ungrouped secret", position: 3)

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      q: "secret", section_id: SceneFilter::UNGROUPED)

    assert_response :success
    assert_equal [ "Another ungrouped secret" ], listed_scene_titles
  end

  test "index keeps the story totals and the real move boundaries while filtered" do
    url = universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "three")

    get url

    assert_response :success
    # The last scene of the story is the last visible row, so its position and
    # its boundary state come from the whole sequence, not from the filter.
    assert_select ".entity-row .badge[aria-label=?]", "Narrative position 3 of 3"
    assert_select "form[action^=?] button[data-scene-move=up][disabled]",
      "#{universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)}/", count: 0
    assert_select "form[action^=?] button[data-scene-move=down][disabled]",
      "#{universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)}/", count: 1
    # The list-embedded mutations carry the filter, so the author stays here.
    assert_select "form[action=?]", move_universe_story_scene_path(
      universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three), q: "three"
    )
  end

  test "a move and a delete inside a filtered list return to the same filter" do
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { direction: "down", q: "second" }

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "second")

    delete universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene,
      section_id: SceneFilter::UNGROUPED)

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      section_id: SceneFilter::UNGROUPED)
  end

  test "index reports a filter value it could not use instead of showing an empty list" do
    url = universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    get url, params: { section_id: sections(:section_alt).id }
    assert_response :success
    assert_equal [ "Scene one", "Scene two", "Scene three" ], listed_scene_titles
    assert_select ".alert-danger", text: /section filter was ignored because it is not a section of this story/

    get url, params: { scene_tag_id: scene_tags(:scene_tag_three).id }
    assert_response :success
    assert_equal [ "Scene one", "Scene two", "Scene three" ], listed_scene_titles
    assert_select ".alert-danger", text: /scene tag filter was ignored because it is not a scene tag of this story/

    get url, params: { from: "yesterday" }
    assert_response :success
    assert_equal [ "Scene one", "Scene two", "Scene three" ], listed_scene_titles
    assert_select ".alert-danger", text: /in-world start date .yesterday. could not be read/
  end

  test "index does not redirect a filter value it had to drop" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story,
      section_id: sections(:section_alt).id, from: "nonsense")

    # The unusable values are reported on the page itself instead of bouncing the
    # author through a redirect to a query they never asked for.
    assert_response :success
    assert_select ".alert-danger", text: /section filter was ignored/
    assert_select ".alert-danger", text: /could not be read/
  end

  test "index separates a filtered empty result from a story without scenes" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "no such scene")

    assert_response :success
    assert_select ".empty-title", text: "No scenes match these filters"
    assert_select ".empty-description", text: /has 3 scenes, but none of them match/
    assert_select ".empty-state .badge", text: /Search: .no such scene./
    assert_select "a[href=?]", universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story),
      text: "Clear filters"
    # The empty result is the only way back, so the search area does not repeat it.
    assert_select ".scene-filter a", text: "Clear filters", count: 0

    stories(:story_alt).scenes.destroy_all

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: stories(:story_alt))

    assert_response :success
    assert_select ".empty-title", text: "No scenes yet"
  end

  test "read-only members and guests can filter and see no mutation control" do
    universe, story = private_story
    story.scenes.create!(name: "Private scene", description: "Only members see this")
    sign_in_read_only_member(universe)

    get universe_story_scenes_url(universe_slug: universe.slug, story_id: story, q: "private")

    assert_response :success
    assert_equal [ "Private scene" ], listed_scene_titles
    # Filtering is reading, so the search area is there for every access level
    # and no mutation control is.
    assert_select "form[action=?][method=get]", universe_story_scenes_path(
      universe_slug: universe.slug, story_id: story
    )
    assert_select "form[action^=?]",
      "#{universe_story_scenes_path(universe_slug: universe.slug, story_id: story)}/", count: 0

    sign_out

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story, q: "second")

    assert_response :success
    assert_equal [ "Scene two" ], listed_scene_titles
    assert_select "form[action=?][method=get]", universe_story_scenes_path(
      universe_slug: @universe.slug, story_id: @story
    )
    assert_select "form[action^=?]",
      "#{universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)}/", count: 0
  end

  test "index shows a writer empty state without mutation instructions for read-only users" do
    @story.scenes.destroy_all

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)
    assert_response :success
    assert_select ".empty-title", text: "No scenes yet"
    assert_select ".empty-description", text: /Add the first one/
    assert_select "a[href=?]", new_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story)

    universe, story = private_story
    sign_in_read_only_member(universe)

    get universe_story_scenes_url(universe_slug: universe.slug, story_id: story)
    assert_response :success
    assert_select ".empty-title", text: "No scenes yet"
    assert_select ".empty-description", text: /no scenes to show yet/i
    assert_select "a[href=?]", new_universe_story_scene_path(universe_slug: universe.slug, story_id: story), count: 0
    assert_select "form[action^=?]",
      "#{universe_story_scenes_path(universe_slug: universe.slug, story_id: story)}/", count: 0
  end

  test "index is readable by a public-universe guest and hides every mutation control" do
    sign_out

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select ".entity-list .entity-row", 3
    assert_select "a[href=?]", new_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story), count: 0
    assert_select "a[href^=?]",
      edit_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene), count: 0
    assert_select "form[action^=?]",
      move_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene), count: 0
  end

  test "guests are sent to sign in before mutating a public universe" do
    sign_out

    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Guest scene" } }
    end

    assert_redirected_to new_session_url
  end

  test "read-only members cannot create, update, move, or destroy scenes" do
    universe, story = private_story
    scene = story.scenes.create!(name: "Private scene", description: "Only members see this")
    read_only = users(:user_two)
    UniverseMembership.create!(universe: universe, user: read_only, access_level: :read)
    sign_out
    sign_in_as(read_only)

    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: universe.slug, story_id: story),
        params: { scene: { name: "Read-only scene" } }
    end
    assert_response :forbidden

    patch universe_story_scene_url(universe_slug: universe.slug, story_id: story, id: scene),
      params: { scene: { name: "Renamed" } }
    assert_response :forbidden

    patch move_universe_story_scene_url(universe_slug: universe.slug, story_id: story, id: scene),
      params: { direction: "down" }
    assert_response :forbidden

    assert_no_difference("Scene.count") do
      delete universe_story_scene_url(universe_slug: universe.slug, story_id: story, id: scene)
    end
    assert_response :forbidden

    assert_equal "Private scene", scene.reload.name
  end

  test "private universe scenes stay hidden from non-members and guests" do
    universe, story = private_story
    story.scenes.create!(name: "Private scene")

    sign_in_as(users(:user_two))

    get universe_story_scenes_url(universe_slug: universe.slug, story_id: story)
    assert_response :not_found

    sign_out
    get universe_story_scenes_url(universe_slug: universe.slug, story_id: story)
    assert_response :not_found

    sign_in_as(users(:user_one))
    get universe_story_scenes_url(universe_slug: universe.slug, story_id: story)
    assert_response :success
  end

  test "a story from another universe is not found" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: stories(:story_two))

    assert_response :not_found
  end

  test "should show the canonical scene details page" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "h1", text: "Scene one"
    # The short description stays on the record and in the editor, but Scene
    # Details no longer prints it.
    refute_includes response.body, "The first scene of the story"
    assert_includes response.body, "Scene 1 of 3 in the order Story One is told"
    assert_select ".page-eyebrow", text: "Status"
    assert_select ".badge", text: "Final"
    assert_select "a[href=?]", universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)
    assert_select "a[href=?]", edit_universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_select "form[action=?]", universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene), count: 0
  end

  test "scene details links the adjacent scenes in narrative order" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))

    assert_response :success
    # A middle Scene has both neighbours, and each link names the record it opens
    # rather than only "previous" or "next".
    assert_select ".scene-rail--top a.scene-step--prev[href=?][rel=prev]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_one)) do
      assert_select ".scene-step-kicker", text: /Previous scene/
      assert_select ".scene-step-title", text: "Scene one"
      assert_select ".scene-step-meta", text: "Scene 1 of 3 · Section one"
      assert_select "[aria-label=?]", "Previous scene, 1 of 3: Scene one"
    end
    assert_select ".scene-rail--top a.scene-step--next[href=?][rel=next]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three)) do
      assert_select ".scene-step-kicker", text: /Next scene/
      assert_select ".scene-step-title", text: "Scene three"
      assert_select ".scene-step-meta", text: "Scene 3 of 3 · Ungrouped"
      assert_select "[aria-label=?]", "Next scene, 3 of 3: Scene three"
    end
    assert_select ".scene-rail--top .scene-rail-center", text: "Scene 2 of 3"
    # The same pair closes the page after the drafting contract.
    assert_select ".scene-rail--bottom a.scene-step--prev",
      text: /Previous scene.*Scene one/m
    assert_select ".scene-rail--bottom a.scene-step--next",
      text: /Next scene.*Scene three/m
  end

  test "scene details states the story boundaries instead of drawing dead links" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_one))

    assert_response :success
    assert_select ".scene-rail--top a.scene-step--prev", count: 0
    assert_select ".scene-rail--top .scene-step--prev.scene-step--boundary .scene-step-title",
      text: "Start of the story"
    assert_select ".scene-rail--top .scene-step--prev.scene-step--boundary .scene-step-meta",
      text: "This is scene 1 of 3."
    assert_select ".scene-rail--top a.scene-step--next[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_response :success
    assert_select ".scene-rail--top a.scene-step--next", count: 0
    assert_select ".scene-rail--top .scene-step--next.scene-step--boundary .scene-step-title",
      text: "End of the story"
    assert_select ".scene-rail--top .scene-step--next.scene-step--boundary .scene-step-meta",
      text: "This is scene 3 of 3."
    assert_select ".scene-rail--top a.scene-step--prev[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))
  end

  test "a one-scene story says so once and omits the bottom rail" do
    story = stories(:story_alt)
    scene = scenes(:scene_alt)

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: story, id: scene)

    assert_response :success
    assert_select ".scene-rail--top .scene-rail-only .scene-step-title",
      text: "This is the only scene in Spin-off."
    assert_select ".scene-rail--top a.scene-step", count: 0
    assert_select ".scene-rail--bottom", count: 0
  end

  test "a soft-deleted neighbour is not offered" do
    scenes(:scene_two).soft_delete

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_one))

    assert_response :success
    assert_select ".scene-rail--top a.scene-step--next[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))
    assert_select ".scene-rail--top a.scene-step--next[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two)), count: 0
  end

  test "adjacent scenes keep the canonical position and id order when positions tie" do
    tied = @story.scenes.create!(name: "Tied scene", position: 1)

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))

    assert_response :success
    assert_select ".scene-rail--top a.scene-step--next[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: tied)

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: tied)

    assert_response :success
    assert_select ".scene-rail--top a.scene-step--prev[href=?]",
      universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))
  end

  test "scene details separates narrative order from in-world time" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".page-eyebrow", text: "Narrative position"
    assert_select ".page-eyebrow", text: "In-world time"
    assert_select ".page-eyebrow", text: "In-world events"
    assert_includes response.body, "2026-09-11 09:00"
    assert_includes response.body, events(:event_one).display_label
    assert_includes response.body, "Narrative order is not in-world chronology"
    assert_includes response.body, "independent values"
  end

  test "scene details states when a scene has no event or in-world time" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_response :success
    assert_includes response.body, "No events linked yet."
    assert_select ".page-eyebrow", text: "In-world time"
  end

  test "scene details shows optional scene tags and an empty state" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".page-eyebrow", text: "Scene tags"
    assert_select ".taxonomy-tag", text: "Scene tag one"
    assert_select ".taxonomy-tag", text: "Scene tag two"

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_includes response.body, "No scene tags assigned yet."
  end

  test "scene details shows its contextual trope detection and source attribution" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "h3 a[href=?]", TropeCatalog.find("red-herring").source_url, text: "Red Herring"
    assert_includes response.body, "This scene plants the misleading clue."
    assert_includes response.body, "CC BY-NC-SA 3.0"
  end

  test "scene details links a grouped scene to its section and marks an ungrouped scene" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_two))

    assert_select "a[href=?]", universe_story_sections_path(universe_slug: @universe.slug, story_id: @story),
      text: "Section one / Section two"

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_includes response.body, "Ungrouped."
  end

  test "scene details renders the url-backed workspace tab shell" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select "nav.content-tabs[aria-label=?]", "Scene workspace" do
      assert_select "a.active[aria-current=page][href=?]",
        universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene),
        text: "Scene Details"
      # All five workspace tabs have real destinations now, so none is an
      # aria-disabled placeholder and none is a dead link.
      {
        "Characters" => universe_story_scene_scene_characters_path(
          universe_slug: @universe.slug, story_id: @story, scene_id: @scene
        ),
        "Items" => universe_story_scene_scene_items_path(
          universe_slug: @universe.slug, story_id: @story, scene_id: @scene
        ),
        "Locations" => universe_story_scene_scene_locations_path(
          universe_slug: @universe.slug, story_id: @story, scene_id: @scene
        ),
        "Tropes" => universe_story_scene_scene_tropes_path(
          universe_slug: @universe.slug, story_id: @story, scene_id: @scene
        )
      }.each do |label, path|
        assert_select "a[href=?]", path, text: label
      end
      assert_select "span.nav-link.disabled[aria-disabled=true]", count: 0
    end
  end

  test "scene details lists the ordered elements with their kind and measure" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".scene-elements .badge[aria-label=?]", "4 elements"
    assert_select ".scene-elements .entity-row", 4
    assert_select ".scene-elements .entity-title" do |titles|
      assert_equal [ "The hollow tree", "Michael teaches the waltz", "The adults argue", "Interlude" ],
        titles.map { |title| title.text.squish }
    end
    assert_select ".scene-elements .badge", text: /Narration/
    assert_select ".scene-elements .badge", text: /Dialogue/
    # A Narration reports its stored word count and a Dialogue the number of
    # spoken lines it holds.
    assert_select ".scene-elements .entity-row", text: /The hollow tree.*Narration.*16 words/m
    assert_select ".scene-elements .entity-row", text: /Michael teaches the waltz.*Dialogue.*2 lines/m
    # A content-free element says so rather than showing an empty box.
    assert_includes response.body, "No content yet"
  end

  test "scene details gives writers the element modal and no guest any control" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "button[data-action='modal-form#open'][data-modal-form-url=?]",
      universe_story_scene_scene_elements_path(universe_slug: @universe.slug, story_id: @story, scene_id: @scene),
      text: "Add element"
    assert_select "select[name='scene_element[kind]'] option", 2
    assert_select "select[name='scene_element[kind]'] option[value=?]", "dialogue", text: "Dialogue"
    assert_select "input[name='scene_element[name]'][required]"
    assert_select "textarea[name='scene_element[body]']"
    assert_select "[data-modal-form-target='errors']", 1

    sign_out

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".scene-elements .entity-row", 4
    assert_select "button[data-action='modal-form#open']", count: 0
    assert_select "button[data-action='modal-form#move']", count: 0
    assert_select "button[data-action='modal-form#destroy']", count: 0
    assert_select "[data-controller='scene-element-form']", count: 0
    # Following the Story is reading, so a guest keeps the rail and its boundary.
    assert_select ".scene-rail--top a.scene-step--next", count: 1
    assert_select ".scene-rail--top .scene-step--prev.scene-step--boundary .scene-step-title",
      text: "Start of the story"
  end

  test "the element list is the page's writing surface, above the identity facts" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    # A writer arriving at Scene Details reaches the prose before the reference
    # facts, and the drafting contract still closes the page after both.
    assert_match(/in reading order/, response.body)
    assert_operator response.body.index("scene-elements"), :<, response.body.index("scene-identity")
    assert_operator response.body.index("scene-identity"), :<, response.body.index("scene-drafting-contract")
    # Every editable row offers its editor as a visible control with its own
    # accessible name, rather than only through the row menu.
    assert_select ".scene-elements .entity-row button[data-action='modal-form#open']", 4
    assert_select ".scene-elements .entity-row button[aria-label=?]",
      "Edit #{scene_elements(:narration_one).name}", text: "Edit"
  end

  test "the element editor is sized for prose and guarded against silent dismissal" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "textarea[name='scene_element[body]'][rows='10'].scene-element-body"
    assert_select ".modal-dialog.modal-lg.modal-dialog-scrollable.modal-fullscreen-sm-down"
    assert_select "[data-controller~='modal-form'][data-modal-form-guard-unsaved-value='true']", 1
    # Delete stays in the row menu; Edit has left it.
    assert_select ".scene-elements .entity-row .dropdown-item", text: /Delete/
    assert_select ".scene-elements .entity-row .dropdown-item", text: /Edit/, count: 0
  end

  test "scene details disables the element move controls at the sequence boundaries" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select ".scene-elements button[data-action='modal-form#move'][data-modal-form-direction=up][disabled]", count: 1
    assert_select ".scene-elements button[data-action='modal-form#move'][data-modal-form-direction=down][disabled]", count: 1
    assert_select ".scene-elements button[data-action='modal-form#move'][data-modal-form-url=?]",
      move_universe_story_scene_scene_element_path(universe_slug: @universe.slug, story_id: @story,
        scene_id: @scene, id: scene_elements(:narration_three), direction: "up")
  end

  test "scene details tells a read-only member about an empty element list" do
    universe, story = private_story
    scene = story.scenes.create!(name: "Private scene")
    sign_in_read_only_member(universe)

    get universe_story_scene_url(universe_slug: universe.slug, story_id: story, id: scene)

    assert_response :success
    assert_select ".scene-elements .empty-title", text: "No elements yet"
    assert_select "button[data-action='modal-form#open']", count: 0
  end

  test "index shows an element count and a participant count on every row" do
    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    # Scene one has four elements and three participants: two are both linked and
    # turn speakers, while a third is attributed by a turn. The other
    # two scenes have neither, and still say so on their own row.
    assert_select ".entity-row .badge[aria-label=?]", "4 elements", count: 1
    assert_select ".entity-row .badge[aria-label=?]", "3 characters taking part", count: 1
    assert_select ".entity-row .badge[aria-label=?]", "0 elements", count: 2
    assert_select ".entity-row .badge[aria-label=?]", "0 characters taking part", count: 2
  end

  test "index counts a character who both participates and speaks once" do
    scene_characters(:scene_character_one).destroy!

    get universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    # Removing Character one's stored link does not remove its turn; the turns
    # still name characters one and three, and character_two remains linked.
    assert_select ".entity-row .badge[aria-label=?]", "3 characters taking part", count: 1
  end

  test "the scene editor also renders the workspace tab shell" do
    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "nav.content-tabs[aria-label=?] a.active[aria-current=page]", "Scene workspace",
      text: "Scene Details"
  end

  test "Scene Details states a custom status label and archived state as facts" do
    @scene.update!(scene_status_label: scene_status_labels(:label_one), archived: true)

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".scene-facts .badge", text: "Needs polish"
    assert_select ".scene-facts .badge", text: /Archived/
    assert_select ".scene-facts .form-text", text: I18n.t("scenes.show.facts.archived_hint")
  end

  test "the scene header leads with its primary edit action" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".page-actions > a.btn-primary", count: 1
    assert_select ".page-actions > .btn-primary:first-child",
      text: I18n.t("scenes.edit_title")
  end

  test "show renders an inspectable page for read-only users without controls" do
    universe, story = private_story
    scene = story.scenes.create!(name: "Private scene", description: "Only members see this")
    sign_in_read_only_member(universe)

    get universe_story_scene_url(universe_slug: universe.slug, story_id: story, id: scene)

    assert_response :success
    assert_select "h1", text: "Private scene"
    # The description stays on the record but is not printed on Details.
    refute_includes response.body, "Only members see this"
    assert_select "form[action=?]", universe_story_scene_path(universe_slug: universe.slug, story_id: story, id: scene), count: 0
    assert_select "a[href=?]", edit_universe_story_scene_path(universe_slug: universe.slug, story_id: story, id: scene), count: 0
  end

  test "the scene editor no longer renders the trope catalogue" do
    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "h1", text: "New scene"
    assert_select "form[action=?]", universe_story_scenes_path(universe_slug: @universe.slug, story_id: @story)
    # Trope references are recorded on the Scene's own Tropes tab, one saved
    # assignment at a time, so the form carries no catalogue of checkboxes.
    assert_select "input[type=checkbox][name*='scene_tropes_attributes']", 0
    assert_select "legend", text: "Trope references", count: 0
  end

  test "should create scene and redirect to the canonical destination" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "A new scene", description: "Appended to the narrative order" } }
    end

    created = @story.scenes.find_by!(name: "A new scene")
    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created)
    assert_equal 3, created.position
    assert_equal [ 0, 1, 2, 3 ], @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "should create a title-only scene" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Unfinished scene", description: "" } }
    end

    assert_response :redirect
    created = @story.scenes.find_by!(name: "Unfinished scene")
    assert_nil created.section
    assert_empty created.events
    assert_nil created.datetime
    assert_predicate created.description, :blank?
    assert_equal "draft", created.status
  end

  test "should create a scene with an explicit writing status" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Finished scene", status: "final" } }
    end

    assert_equal "final", @story.scenes.find_by!(name: "Finished scene").status
  end

  test "should create and update a scene's archive flag and custom status label" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Archived scene", archived: "1",
          scene_status_label_id: scene_status_labels(:label_one).id } }
    end

    created = @story.scenes.find_by!(name: "Archived scene")
    assert created.archived?
    assert_equal scene_status_labels(:label_one), created.scene_status_label

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created),
      params: { scene: { archived: "0", scene_status_label_id: "" } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created)
    assert_not created.reload.archived?
    assert_nil created.scene_status_label_id
  end

  test "rejects a custom status label from another story without saving" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { scene_status_label_id: scene_status_labels(:label_alt).id } }

    assert_response :unprocessable_content
    assert_nil @scene.reload.scene_status_label_id
    assert_select ".alert-danger", text: /Custom status label must belong to the same story/
  end

  test "should create a scene with a section and an in-world time" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: {
          scene: {
            name: "Reference scene",
            section_id: sections(:section_two).id,
            datetime: "2019-11-05T21:00"
          }
        }
    end

    created = @story.scenes.find_by!(name: "Reference scene")
    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created)
    assert_equal sections(:section_two), created.section
    assert_empty created.events
    assert_equal Time.utc(2019, 11, 5, 21), created.datetime
  end

  test "creates a scene linked to selected events" do
    assert_difference [ "Scene.count", "SceneEvent.count" ], 1 do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Linked scene", event_ids: [ events(:event_two).id ] } }
    end

    created = @story.scenes.find_by!(name: "Linked scene")
    assert_equal [ events(:event_two) ], created.events.to_a
    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created)
  end

  test "creates a scene and an event from it in one save" do
    assert_difference("Scene.count", 1) do
      assert_difference("Event.count", 1) do
        assert_difference("SceneEvent.count", 2) do
          post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
            params: {
              scene: {
                name: "Event source scene",
                datetime: "2031-02-03T04:05",
                create_event: "1",
                event_ids: [ events(:event_two).id ]
              }
            }
        end
      end
    end

    created = @story.scenes.find_by!(name: "Event source scene")
    event = created.events.find_by!(title: "Event source scene")
    assert_equal Time.utc(2031, 2, 3, 4, 5), event.start_datetime
    # The checkbox is one more link: the chosen existing event is kept too.
    assert_equal [ events(:event_two), event ].sort_by(&:id), created.events.to_a.sort_by(&:id)
  end

  test "updates the event links and clears them with a blank choice" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { event_ids: [ events(:event_two).id ] } }

    assert_equal [ events(:event_two) ], @scene.reload.events.to_a

    assert_no_difference("Event.count") do
      patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
        params: { scene: { event_ids: [ "" ] } }
    end

    assert_empty @scene.reload.events
  end

  test "rejects an event from another universe without changing the scene" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { event_ids: [ events(:event_other_universe).id ] } }

    assert_response :unprocessable_content
    assert_equal [ events(:event_one) ], @scene.reload.events.to_a
  end

  test "the new and edit forms expose a scoped section selector" do
    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "select[name='scene[status]']"
    assert_select "select[name='scene[scene_status_label_id]'] option[value='']", text: "No custom label"
    assert_select "select[name='scene[scene_status_label_id]'] option[value=?]",
      scene_status_labels(:label_one).id, text: "Needs polish"
    assert_select "input[type=checkbox][name='scene[archived]']", count: 1
    assert_select "a[href=?]", universe_story_scene_status_labels_path(story_id: @story),
      text: "Manage status labels"
    assert_select "select[name='scene[section_id]'] option[value='']", text: "Ungrouped"
    assert_select "select[name='scene[section_id]'] option[value=?]", sections(:section_one).id,
      text: "Section one"
    assert_select "select[name='scene[section_id]'] option[value=?]", sections(:section_two).id,
      text: "— Section two"
    assert_select "select[name='scene[event_ids][]'][multiple][data-controller=tom-select]"
    assert_select "select[name='scene[event_ids][]'] option[value=?]", events(:event_one).id
    assert_select "input[type=checkbox][name='scene[create_event]']", count: 1
    assert_select "input[type=datetime-local][name='scene[datetime]']"

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    # The create-only checkbox is not offered once the scene exists, but the
    # stored link is selected in the searchable field.
    assert_select "input[type=checkbox][name='scene[create_event]']", count: 0
    assert_select "select[name='scene[event_ids][]'] option[selected=selected][value=?]", events(:event_one).id

    assert_select "select[name='scene[section_id]'] option[selected=selected][value=?]",
      sections(:section_one).id
    assert_select "input[type=datetime-local][name='scene[datetime]'][value=?]", "2026-09-11T09:00:00"
    # The stored second has to survive the form, so the control is stepped for
    # seconds rather than for whole minutes.
    assert_select "input[type=datetime-local][name='scene[datetime]'][step='1']"
  end

  test "the editor keeps optional fields in disclosures that state what is stored" do
    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    # The title, description, status, and Section are the only choices visible
    # before a group is opened; every remaining answer is one summary away.
    assert_select "details.form-disclosure", count: 6
    assert_select "details.form-disclosure[open]", count: 0
    assert_select "details.form-disclosure summary", text: "Drafting contract (empty)"
    assert_select "details.form-disclosure summary", text: "Scene tags (none assigned)"
    assert_select "details.form-disclosure summary", text: "Plot arcs (none assigned)"
    assert_select "details.form-disclosure summary", text: "In-world time (not set)"
    assert_select "details.form-disclosure summary", text: "Events (none linked)"
    assert_select "details.form-disclosure summary", text: "Point of view (none)"
    # Tags and plots use the same searchable picker as Events rather than the
    # browser's native multiple list.
    assert_select "select[name='scene[scene_tag_ids][]'][multiple][data-controller=tom-select]"
    assert_select "select[name='scene[plot_ids][]'][multiple][data-controller=tom-select]"

    @scene.update!(datetime: Time.utc(2019, 11, 5, 21))
    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select "details.form-disclosure summary", text: "Scene tags (2 assigned)"
    assert_select "details.form-disclosure summary", text: "Plot arcs (1 assigned)"
    assert_select "details.form-disclosure summary", text: "In-world time (2019-11-05 21:00)"
    assert_select "details.form-disclosure summary", text: "Events (1 linked)"
    assert_select "details.form-disclosure summary", text: "Point of view (none)"
  end

  test "a rejected optional field opens its disclosure group" do
    post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene: { name: "Bad hidden time", datetime: "not-a-datetime" } }

    assert_response :unprocessable_content
    assert_select "details.form-disclosure[open]", count: 1
    assert_select "details.form-disclosure[open] summary", text: "In-world time (not set)"
  end

  test "a stored second survives an open-and-save round trip through the form" do
    @scene.update!(datetime: Time.utc(2026, 9, 11, 9, 30, 45))

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select "input[type=datetime-local][name='scene[datetime]'][value=?]", "2026-09-11T09:30:45"

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene), params: {
      scene: { datetime: "2026-09-11T09:30:45" }
    }

    assert_equal Time.utc(2026, 9, 11, 9, 30, 45), @scene.reload.datetime
  end

  test "the scene forms expose only current-story scene tags and preserve assignments" do
    other_tag = scene_tags(:scene_tag_three)

    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "select[name='scene[scene_tag_ids][]'] option[value=?]", scene_tags(:scene_tag_one).id,
      text: "Scene tag one"
    assert_select "select[name='scene[scene_tag_ids][]'] option[value=?]", scene_tags(:scene_tag_two).id,
      text: "Scene tag one / Scene tag two"
    assert_select "select[name='scene[scene_tag_ids][]'] option[value=?]", other_tag.id, count: 0

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select "select[name='scene[scene_tag_ids][]'] option[selected=selected][value=?]",
      scene_tags(:scene_tag_one).id
    assert_select "select[name='scene[scene_tag_ids][]'] option[selected=selected][value=?]",
      scene_tags(:scene_tag_two).id
  end

  test "creates a scene with optional scene tag assignments" do
    tag_ids = [ scene_tags(:scene_tag_one).id, scene_tags(:scene_tag_two).id ]

    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Tagged scene", scene_tag_ids: tag_ids } }
    end
    created = @story.scenes.find_by!(name: "Tagged scene")
    assert_equal tag_ids.sort, created.scene_tag_ids.sort
  end

  test "updates and clears scene tag assignments without changing narrative position" do
    scene = @story.scenes.create!(name: "Tag clear probe", position: 3,
      section: @scene.section, scene_tags: [ scene_tags(:scene_tag_one) ])
    original_position = scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scene),
      params: { scene: { scene_tag_ids: [ scene_tags(:scene_tag_one).id ] } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scene)
    assert_equal [ scene_tags(:scene_tag_one).id ], scene.reload.scene_tag_ids
    assert_equal original_position, scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scene),
      params: { scene: { scene_tag_ids: [] } }

    assert_empty scene.reload.scene_tag_ids
    assert_equal original_position, scene.position
  end

  test "saving the scene form preserves a non-taggable tag the scene already carries" do
    @scene.update!(scene_tags: [ scene_tags(:scene_tag_one), scene_tags(:scene_tag_two) ])

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { scene_tag_ids: [ scene_tags(:scene_tag_one).id ] } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_equal [ scene_tags(:scene_tag_one).id, scene_tags(:scene_tag_two).id ].sort,
      @scene.reload.scene_tag_ids.sort
  end

  test "rejects a scene tag from another story without changing the scene" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: "Cross-story tag", scene_tag_ids: [ scene_tags(:scene_tag_three).id ] } }

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Scene tags must belong to the same story/
    assert_equal "Scene one", @scene.reload.name

    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Cross-story create", scene_tag_ids: [ scene_tags(:scene_tag_three).id ] } }
    end
    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Scene tags must belong to the same story/
  end

  test "reports unknown and duplicate scene tag ids as validation errors" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { scene_tag_ids: [ "0" ] } }
    assert_response :unprocessable_content

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { scene_tag_ids: [ scene_tags(:scene_tag_one).id, scene_tags(:scene_tag_one).id ] } }
    assert_response :unprocessable_content
  end

  test "the section selector only offers sections of the current story" do
    Section.create!(story: stories(:story_alt), name: "Other story section")

    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_includes response.body, "Section one"
    assert_not_includes response.body, "Other story section"
  end

  test "should re-render new with errors when the title is missing" do
    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "" } }
    end

    assert_response :unprocessable_content
    # The attribute is named from `activerecord.attributes.scene.name`, which says
    # **Title** because that is what the field above it is labelled — the form label
    # and the error message are two keys that are expected to agree.
    assert_select ".alert-danger", text: /Title can't be blank/
  end

  test "a malformed optional section id is a 422 field error, not a 500" do
    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Broken references", section_id: "0" } }
    end

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Section must exist/
  end

  test "a section from another story is a 422 field error" do
    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Cross-story section", section_id: sections(:section_alt).id } }
    end

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Section must belong to the same story/
  end

  test "an unparseable in-world time is a 422 field error instead of being dropped" do
    post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene: { name: "Bad time", datetime: "not-a-datetime" } }

    assert_response :unprocessable_content
    # The field is labelled **In-world time** above, so the error names it that way
    # rather than as a raw column name.
    assert_select ".alert-danger", text: /In-world time is not a valid date and time/
    assert_select "input[type=datetime-local][name='scene[datetime]'][value=?]", "not-a-datetime"
  end

  test "scene details and editor carry the drafting contract" do
    @scene.update!(drafting_contract: "- one place.\n- one beat of time.")

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".scene-drafting-contract h2", text: "Drafting contract"
    assert_includes response.body, "one beat of time"
    # It closes the page, after the ordered Elements.
    assert_operator response.body.index("scene-drafting-contract"), :>, response.body.index("scene-elements")

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "textarea[name='scene[drafting_contract]']", text: /one beat of time/
  end

  test "scene details states when a scene has no drafting contract" do
    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_response :success
    assert_includes response.body, "No drafting contract recorded yet."
  end

  test "scene details renders the drafting contract as Markdown rather than its source" do
    @scene.update!(drafting_contract: "- one place, one beat of time: can the lantern cross?\n" \
      "- exit question: who opened the gate?")

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".drafting-contract-body ul li", 2
    assert_select ".drafting-contract-body li", text: /can the lantern cross\?/
    assert_select ".drafting-contract-body li", text: /who opened the gate\?/
    css_select(".drafting-contract-body").each do |body|
      assert_not_includes body.text, "- one place",
        "the source bullet marker is rendered by the list, not printed as text"
    end
  end

  test "the drafting contract preference hides it from details and the editor" do
    @scene.update!(drafting_contract: "- one place.\n- one beat of time.")
    hide_drafting_contract

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select ".scene-drafting-contract", 0
    assert_not_includes response.body, "one beat of time"

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "textarea[name='scene[drafting_contract]']", 0
    assert_not_includes response.body, "one beat of time"
  end

  test "hiding the drafting contract also hides the empty state" do
    hide_drafting_contract

    get universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three))

    assert_response :success
    assert_select ".scene-drafting-contract", 0
    assert_not_includes response.body, "No drafting contract recorded yet."
  end

  test "an update made while the contract is hidden leaves the stored note alone" do
    @scene.update!(drafting_contract: "- one place.")
    hide_drafting_contract

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: "Renamed while hidden" } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_equal [ "Renamed while hidden", "- one place." ],
      [ @scene.reload.name, @scene.drafting_contract ]
  end

  test "should get edit" do
    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_response :success
    assert_select "h1", text: "Edit scene"
    assert_select "form[action=?]", universe_story_scene_path(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_select "input[name='scene[name]'][value=?]", "Scene one"
    Scene::STATUSES.each do |status|
      assert_select "select[name='scene[status]'] option[value=?]", status,
        text: I18n.t("scenes.statuses.#{status}")
    end
    assert_select "select[name='scene[status]'] option[selected][value=?]", "final"
  end

  test "should update scene and redirect" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: "Renamed scene", description: "Updated summary", drafting_contract: "- one place.",
        status: "revised" } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    @scene.reload
    assert_equal [ "Renamed scene", "Updated summary", "- one place.", "revised" ],
      [ @scene.name, @scene.description, @scene.drafting_contract, @scene.status ]
  end

  test "update cannot move a scene and re-renders errors instead" do
    original_position = @scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: "", position: 2 } }

    assert_response :unprocessable_content
    assert_equal original_position, @scene.reload.position
  end

  test "update changes references without touching the narrative position" do
    original_position = @scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: {
        scene: {
          name: "Renamed scene",
          section_id: sections(:section_two).id,
          datetime: "2020-02-02T08:30"
        }
      }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    @scene.reload
    assert_equal "Renamed scene", @scene.name
    assert_equal sections(:section_two), @scene.section
    assert_equal Time.utc(2020, 2, 2, 8, 30), @scene.datetime
    assert_equal original_position, @scene.position
  end

  test "the editor exposes a point-of-view selector for this story's universe" do
    get new_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story)

    assert_select "select[name='scene[pov_character_id]'] option[value='']", text: "None"
    assert_select "select[name='scene[pov_character_id]'] option[value=?]", characters(:character_one).id,
      text: "Character one"
    # Characters of another universe are not on offer.
    assert_select "select[name='scene[pov_character_id]'] option[value=?]", characters(:character_other_universe).id, count: 0

    @scene.update!(pov_character: characters(:character_one))

    get edit_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)

    assert_select "select[name='scene[pov_character_id]'] option[selected=selected][value=?]",
      characters(:character_one).id
  end

  test "creates a scene with a point-of-view character" do
    assert_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Pov scene", pov_character_id: characters(:character_two).id } }
    end

    created = @story.scenes.find_by!(name: "Pov scene")
    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: created)
    assert_equal characters(:character_two), created.pov_character
  end

  test "updates and clears the point-of-view character without changing narrative position" do
    original_position = @scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: @scene.name, pov_character_id: characters(:character_two).id } }

    assert_redirected_to universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    assert_equal characters(:character_two), @scene.reload.pov_character
    assert_equal original_position, @scene.position

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { pov_character_id: "" } }

    assert_nil @scene.reload.pov_character
    assert_equal original_position, @scene.position
  end

  test "rejects a point-of-view character from another universe" do
    assert_no_difference("Scene.count") do
      post universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene: { name: "Wrong pov", pov_character_id: characters(:character_other_universe).id } }
    end

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Point of view must belong to the story's universe/
  end

  test "rejects an unknown point-of-view character instead of raising a foreign key error" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { pov_character_id: 0 } }

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Point of view must exist/
    assert_equal "Scene one", @scene.reload.name
    assert_nil @scene.reload.pov_character
  end

  test "update can move a scene between sections and back to ungrouped" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: @scene.name, section_id: sections(:section_two).id } }
    assert_equal sections(:section_two), @scene.reload.section

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: @scene.name, section_id: "" } }
    assert_nil @scene.reload.section
  end

  test "update rejects a cross-scope section without changing the record" do
    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { scene: { name: "Hijacked by section", section_id: sections(:section_alt).id } }

    assert_response :unprocessable_content
    assert_select ".alert-danger", text: /Section must belong to the same story/
    assert_equal "Scene one", @scene.reload.name
    assert_equal sections(:section_one), @scene.section
  end

  test "the section grouping form moves a scene and reports the new group" do
    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: @scene.id, section_id: sections(:section_two).id }

    assert_redirected_to universe_story_sections_url(universe_slug: @universe.slug, story_id: @story)
    assert_equal sections(:section_two), @scene.reload.section
    assert_match(/now grouped under Section one \/ Section two/, flash[:notice])
    assert_match(/narrative position did not change/, flash[:notice])
  end

  test "the section grouping form ungroups a scene" do
    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: @scene.id, section_id: "" }

    assert_nil @scene.reload.section
    assert_match(/now ungrouped/, flash[:notice])
  end

  test "grouping never changes the narrative order" do
    original_positions = @story.scenes.reorder(:position, :id).pluck(:position)

    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: scenes(:scene_three).id, section_id: sections(:section_one).id }

    assert_equal original_positions, @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "grouping rejects a section from another story or universe" do
    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: @scene.id, section_id: sections(:section_alt).id }
    assert_response :not_found

    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: @scene.id, section_id: "0" }
    assert_response :not_found

    assert_equal sections(:section_one), @scene.reload.section
  end

  test "grouping rejects a scene from another story" do
    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: scenes(:scene_alt).id, section_id: "" }

    assert_response :not_found
  end

  test "grouping requires both a scene and a group" do
    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_id: @scene.id }
    assert_response :bad_request

    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story),
      params: { section_id: sections(:section_one).id }
    assert_response :bad_request
  end

  test "read-only members and guests cannot group scenes" do
    universe, story = private_story
    scene = story.scenes.create!(name: "Private scene")
    target = story.sections.create!(name: "Private section")
    sign_in_read_only_member(universe)

    patch group_universe_story_scenes_url(universe_slug: universe.slug, story_id: story),
      params: { scene_id: scene.id, section_id: target.id }
    assert_response :forbidden

    sign_out
    patch group_universe_story_scenes_url(universe_slug: universe.slug, story_id: story),
      params: { scene_id: scene.id, section_id: target.id }
    assert_redirected_to new_session_url

    assert_nil scene.reload.section
  end

  test "should destroy scene and close the position gap" do
    assert_difference("Scene.count", -1) do
      delete universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene)
    end

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)
    assert_equal [ 0, 1 ], @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "move down reorders the narrative sequence" do
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { direction: "down" }

    assert_redirected_to universe_story_scenes_url(universe_slug: @universe.slug, story_id: @story)
    assert_equal 1, @scene.reload.position
    assert_equal [ scenes(:scene_two), @scene, scenes(:scene_three) ], @story.scenes.reorder(:position, :id).to_a
    assert_equal [ 0, 1, 2 ], @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "move up reorders the narrative sequence" do
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: scenes(:scene_three)),
      params: { direction: "up" }

    assert_response :redirect
    assert_equal 1, scenes(:scene_three).reload.position
    assert_equal [ 0, 1, 2 ], @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "moving past a sequence boundary keeps the scene in place" do
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { direction: "up" }

    assert_equal 0, @scene.reload.position
    assert_match(/already first/, flash[:alert])

    last_scene = scenes(:scene_three)
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: last_scene),
      params: { direction: "down" }

    assert_equal 2, last_scene.reload.position
    assert_match(/already last/, flash[:alert])
  end

  test "move requires a known direction" do
    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: @story, id: @scene),
      params: { direction: "sideways" }

    assert_response :bad_request
    assert_equal 0, @scene.reload.position
  end

  test "cannot manage a scene through a different story or universe" do
    other_story = stories(:story_alt)

    patch universe_story_scene_url(universe_slug: @universe.slug, story_id: other_story, id: @scene),
      params: { scene: { name: "Hijacked" } }
    assert_response :not_found

    delete universe_story_scene_url(universe_slug: @universe.slug, story_id: other_story, id: @scene)
    assert_response :not_found

    patch move_universe_story_scene_url(universe_slug: @universe.slug, story_id: other_story, id: @scene),
      params: { direction: "down" }
    assert_response :not_found

    patch group_universe_story_scenes_url(universe_slug: @universe.slug, story_id: other_story),
      params: { scene_id: @scene.id, section_id: stories(:story_alt).sections.first&.id }
    assert_response :not_found

    assert_equal "Scene one", @scene.reload.name
  end

  private
    # The signed cookie the browser would present next, written the way the
    # application writes it. Using the preference's own writer keeps the cookie
    # name and its signing out of the test.
    def hide_drafting_contract
      jar = ActionDispatch::TestRequest.create.cookie_jar
      AppDraftingContract.write(jar, "hide")
      cookies[AppDraftingContract::COOKIE_NAME.to_s] = jar[AppDraftingContract::COOKIE_NAME]
    end
end
