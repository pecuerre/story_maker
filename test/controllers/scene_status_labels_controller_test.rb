require "test_helper"

class SceneStatusLabelsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @universe = universes(:universe_one)
    @story = stories(:story_one)
    @label = scene_status_labels(:label_one)
    sign_in_as(users(:user_one))
  end

  test "index lists this Story's labels with their scene counts" do
    scenes(:scene_one).update!(scene_status_label: @label)

    get universe_story_scene_status_labels_url(universe_slug: @universe.slug, story_id: @story)

    assert_response :success
    assert_select "h1", text: "Scene status labels"
    assert_select "a[href=?]",
      universe_story_scene_status_label_path(universe_slug: @universe.slug, story_id: @story, id: @label),
      text: "Needs polish"
    assert_select ".entity-row .badge", text: "1 scene"
  end

  test "Details lists assigned scenes in narrative order" do
    scenes(:scene_one).update!(scene_status_label: @label)
    scenes(:scene_two).update!(scene_status_label: @label)

    get universe_story_scene_status_label_url(universe_slug: @universe.slug, story_id: @story, id: @label)

    assert_response :success
    assert_select "h1", text: "Needs polish"
    assert_select "button", text: "Edit status label"
    names = css_select(".detail-section .list-group-item a").map { |link| link.text.squish }
    assert_equal [ "Scene one", "Scene two" ], names
  end

  test "create, update, and delete use JSON and soft deletion" do
    assert_difference("SceneStatusLabel.count", 1) do
      post universe_story_scene_status_labels_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene_status_label: { name: "Read aloud" } }, as: :json
    end
    assert_response :created
    assert_equal "Read aloud", response.parsed_body["name"]
    created = @story.scene_status_labels.find(response.parsed_body["id"])

    patch universe_story_scene_status_label_url(universe_slug: @universe.slug, story_id: @story, id: created),
      params: { scene_status_label: { name: "Read to editor" } }, as: :json
    assert_response :success
    assert_equal "Read to editor", created.reload.name

    delete universe_story_scene_status_label_url(universe_slug: @universe.slug, story_id: @story, id: created), as: :json
    assert_response :no_content
    assert_predicate SceneStatusLabel.with_deleted.find(created.id), :deleted?
  end

  test "HTML mutations are refused before writing" do
    assert_no_difference("SceneStatusLabel.count") do
      post universe_story_scene_status_labels_url(universe_slug: @universe.slug, story_id: @story),
        params: { scene_status_label: { name: "HTML mutation" } }
    end
    assert_response :not_acceptable
  end

  test "a label from another Story is not reachable through this Story's URL" do
    patch universe_story_scene_status_label_url(universe_slug: @universe.slug, story_id: stories(:story_alt),
      id: @label), params: { scene_status_label: { name: "Outside scope" } }, as: :json

    assert_response :not_found
    assert_not_equal "Outside scope", @label.reload.name
  end

  test "guests can read label pages but cannot mutate them" do
    sign_out

    get universe_story_scene_status_labels_url(universe_slug: @universe.slug, story_id: @story)
    assert_response :success

    post universe_story_scene_status_labels_url(universe_slug: @universe.slug, story_id: @story),
      params: { scene_status_label: { name: "Guest label" } }, as: :json
    assert_redirected_to new_session_url
  end

  test "deleting a label clears scene assignments without deleting a scene" do
    scene = scenes(:scene_one)
    scene.update!(scene_status_label: @label)

    assert_no_difference("Scene.count") do
      delete universe_story_scene_status_label_url(universe_slug: @universe.slug, story_id: @story, id: @label),
        as: :json
    end

    assert_response :no_content
    assert_nil scene.reload.scene_status_label_id
  end

  test "private-universe label reads and writes follow membership levels" do
    sign_out
    private_universe = Universe.create!(owner: users(:user_one), name: "Private Label universe",
      slug: "private-label-universe", private: true)
    private_story = Story.create!(universe: private_universe, name: "Private Label story")
    private_label = private_story.scene_status_labels.create!(name: "Private label")

    get universe_story_scene_status_labels_url(universe_slug: private_universe.slug, story_id: private_story)
    assert_response :not_found

    sign_in_as(users(:user_two))
    get universe_story_scene_status_label_url(universe_slug: private_universe.slug, story_id: private_story,
      id: private_label)
    assert_response :not_found

    UniverseMembership.create!(universe: private_universe, user: users(:user_two), access_level: :read)
    get universe_story_scene_status_labels_url(universe_slug: private_universe.slug, story_id: private_story)
    assert_response :success
    post universe_story_scene_status_labels_url(universe_slug: private_universe.slug, story_id: private_story),
      params: { scene_status_label: { name: "Read-only attempt" } }, as: :json
    assert_response :forbidden

    UniverseMembership.find_by!(universe: private_universe, user: users(:user_two)).update!(access_level: :write)
    post universe_story_scene_status_labels_url(universe_slug: private_universe.slug, story_id: private_story),
      params: { scene_status_label: { name: "Writer label" } }, as: :json
    assert_response :created
  end
end
