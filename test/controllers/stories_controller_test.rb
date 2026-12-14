require "test_helper"

class StoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @universe = universes(:universe_one)
    sign_in_as(users(:user_one))
  end

  test "uses an explicit /s path for stories and their sections" do
    story = stories(:story_one)

    assert_equal "/u/#{@universe.slug}/s", universe_stories_path(universe_slug: @universe.slug)
    assert_equal "/u/#{@universe.slug}/s/#{story.id}", universe_story_path(universe_slug: @universe.slug, id: story)
    assert_equal "/u/#{@universe.slug}/s/#{story.id}/sections",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: story)
  end

  test "does not route the universe-level sections URL" do
    get "/u/#{@universe.slug}/sections"

    assert_response :not_found
  end

  test "should get index listing only this universe's stories" do
    get universe_stories_url(universe_slug: @universe.slug)

    assert_response :success
    assert_includes response.body, "Story One"
    assert_includes response.body, "Spin-off"
    assert_not_includes response.body, "Story Two"
  end

  test "should get story show with workspace context" do
    story = stories(:story_one)

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".page-header h1", text: story.name
    assert_select ".page-eyebrow", text: I18n.t("sidebar.story_workspace")
    assert_select ".page-actions a.btn-primary", count: 1
    assert_select ".page-actions a.btn-primary", text: I18n.t("stories.show.open_scenes")
    assert_select ".page-actions a", text: I18n.t("stories.show.open_sections"), count: 0
    # The structure card is one quiet row per destination, not three equal
    # outline buttons followed by the same facts as a separate list.
    assert_select ".structure-links a.structure-link", count: 3
    assert_select ".structure-links a.btn", count: 0
    assert_select "a.structure-link[href=?]", universe_story_sections_path(universe_slug: @universe.slug, story_id: story),
      text: /#{I18n.t("stories.show.sections")}/
    assert_select "a.structure-link[href=?]", universe_story_plots_path(universe_slug: @universe.slug, story_id: story),
      text: /#{I18n.t("stories.show.plots")}/
    assert_select "a.structure-link[href=?]", universe_story_scenes_path(universe_slug: @universe.slug, story_id: story),
      text: /#{I18n.t("stories.show.scenes")}/
    assert_select "a[href=?]", universe_story_appearances_path(universe_slug: @universe.slug, story_id: story),
      text: I18n.t("stories.show.open_appearances")
    assert_select "a[href=?]", TropeCatalog.find("red-herring").source_url, text: "Red Herring"
    assert_includes response.body, "The clue is introduced fairly and resolved later."
  end

  test "an empty story points its primary action at the starting structure" do
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    # The header and the body recommend the same first step: the card that
    # applies a structure, in the direct universe this fixture is in.
    assert_select "#story-start-structure"
    assert_select ".page-actions a.btn-primary", count: 1
    assert_select ".page-actions a.btn-primary[href=?]", "#story-start-structure",
      text: I18n.t("stories.structures.heading")
    assert_select ".page-actions a", text: I18n.t("stories.show.open_scenes"), count: 0
  end

  test "an empty story without a starting structure still opens sections" do
    story = empty_story
    @universe.update!(collaboration_mode: "wikipedia")

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".page-actions a.btn-primary", count: 1
    assert_select ".page-actions a.btn-primary[href=?]",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: story),
      text: I18n.t("stories.show.open_sections")
  end

  test "should get new story" do
    get new_universe_story_url(universe_slug: @universe.slug)

    assert_response :success
  end

  test "new story form does not leak its unsaved object into the universe association" do
    get new_universe_story_url(universe_slug: @universe.slug)

    story = @controller.instance_variable_get(:@story)
    assert_not story.persisted?
    assert_equal @universe, story.universe

    story.universe.stories.load
    assert_not_includes story.universe.stories.target, story
  end

  test "should create story" do
    assert_difference("Story.count") do
      post universe_stories_url(universe_slug: @universe.slug),
        params: { story: { name: "House of the Dragon", description: "A new story" } }
    end

    story = Story.order(:id).last
    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal @universe, story.universe
    assert_equal "house-of-the-dragon", story.slug
  end

  test "should not create story without a name" do
    assert_no_difference("Story.count") do
      post universe_stories_url(universe_slug: @universe.slug), params: { story: { name: "" } }
    end

    assert_response :unprocessable_content
  end

  test "story editor saves a contextual trope annotation" do
    story = stories(:story_alt)

    assert_difference("StoryTrope.count") do
      patch universe_story_url(universe_slug: @universe.slug, id: story), params: {
        story: {
          story_tropes_attributes: {
            "0" => { trope_slug: "red-herring", selected: "1", context_note: "The false lead is resolved fairly." }
          }
        }
      }
    end

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal "The false lead is resolved fairly.", story.story_tropes.find_by!(trope_slug: "red-herring").context_note
  end

  test "story editor refuses a trope outside the curated catalogue" do
    story = stories(:story_alt)

    assert_no_difference("StoryTrope.count") do
      patch universe_story_url(universe_slug: @universe.slug, id: story), params: {
        story: {
          story_tropes_attributes: {
            "0" => { trope_slug: "unknown", selected: "1", context_note: "No such reference." }
          }
        }
      }
    end

    assert_response :unprocessable_content
  end

  test "unchecking a Story trope removes only that Story annotation" do
    story = stories(:story_one)
    assignment = story_tropes(:story_one_red_herring)

    assert_difference("StoryTrope.count", -1) do
      patch universe_story_url(universe_slug: @universe.slug, id: story), params: {
        story: {
          story_tropes_attributes: {
            "0" => { id: assignment.id, trope_slug: "red-herring", selected: "0", context_note: "" }
          }
        }
      }
    end

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
  end

  test "a trope annotation in draft mode is remembered and applied with its context" do
    @universe.update!(collaboration_mode: "wikipedia")
    story = stories(:story_alt)

    assert_difference("DraftChange.count") do
      patch universe_story_url(universe_slug: @universe.slug, id: story), params: {
        story: {
          story_tropes_attributes: {
            "0" => { trope_slug: "red-herring", selected: "1", context_note: "Remembered context." }
          }
        }
      }
    end

    change = DraftChange.order(:id).last
    assert_equal "Story", change.record_type
    assert change.payload.key?("story_tropes_attributes")

    get universe_draft_path(universe_slug: @universe.slug, id: change.draft)
    assert_response :success
    assert_includes response.body, "Trope annotations"
    assert_includes response.body, "Red Herring: Remembered context."
    assert_not_includes response.body, "story_tropes_attributes"

    DraftApplier.new(change.draft).apply

    assert_equal "Remembered context.", story.story_tropes.find_by!(trope_slug: "red-herring").context_note
  end

  test "Story creation in draft mode is not visible until the draft is applied" do
    @universe.update!(collaboration_mode: "wikipedia")

    assert_no_difference("Story.count") do
      assert_difference("DraftChange.count") do
        post universe_stories_url(universe_slug: @universe.slug), params: {
          story: {
            name: "Remembered story",
            story_tropes_attributes: {
              "0" => { trope_slug: "found-family", selected: "1", context_note: "A draft annotation." }
            }
          }
        }
      end
    end

    change = DraftChange.order(:id).last
    assert_equal "create", change.action
    DraftApplier.new(change.draft).apply

    story = @universe.stories.find_by!(name: "Remembered story")
    assert_equal "A draft annotation.", story.story_tropes.find_by!(trope_slug: "found-family").context_note
  end

  test "Story deletion in draft mode leaves the Story live until the draft is applied" do
    @universe.update!(collaboration_mode: "wikipedia")
    story = stories(:story_alt)

    assert_no_difference("Story.count") do
      assert_difference("DraftChange.count") do
        delete universe_story_url(universe_slug: @universe.slug, id: story)
      end
    end

    change = DraftChange.order(:id).last
    assert_equal "delete", change.action
    assert_nil Story.unscoped.find(story.id).deleted_at
    DraftApplier.new(change.draft).apply
    assert Story.unscoped.find(story.id).deleted_at.present?
  end

  test "should update story" do
    story = stories(:story_alt)

    patch universe_story_url(universe_slug: @universe.slug, id: story),
      params: { story: { name: "Renamed spin-off", description: "Updated" } }

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    story.reload
    assert_equal [ "Renamed spin-off", "Updated" ], [ story.name, story.description ]
  end

  test "story editor saves a word target" do
    story = stories(:story_alt)

    patch universe_story_url(universe_slug: @universe.slug, id: story),
      params: { story: { word_target: 40_000 } }

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal 40_000, story.reload.word_target
  end

  test "story editor refuses a word target that is not a positive whole number" do
    story = stories(:story_alt)

    patch universe_story_url(universe_slug: @universe.slug, id: story),
      params: { story: { word_target: 0 } }

    assert_response :unprocessable_content
    assert_nil story.reload.word_target
  end

  test "should destroy story and its sections" do
    story = stories(:story_one)

    assert_difference("Story.count", -1) do
      assert_difference("Section.count", -2) do
        delete universe_story_url(universe_slug: @universe.slug, id: story)
      end
    end

    assert_redirected_to universe_stories_url(universe_slug: @universe.slug)
  end

  test "cannot reach a story belonging to another universe" do
    get universe_story_url(universe_slug: @universe.slug, id: stories(:story_two))

    assert_response :not_found
  end

  test "story show states the story's whole prose total" do
    get universe_story_url(universe_slug: @universe.slug, id: stories(:story_one))

    assert_response :success
    assert_includes response.body, "38 words"
  end

  test "story show draws progress against its word target" do
    story = stories(:story_one)
    story.update!(word_target: 76)

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".story-word-target [role='progressbar'][aria-valuenow='50']"
    assert_includes response.body, "38 of 76 words"
  end

  test "story show offers a word target to a writer when none is set" do
    get universe_story_url(universe_slug: @universe.slug, id: stories(:story_one))

    assert_response :success
    assert_select ".story-word-target", count: 0
    assert_select "a[href=?]",
      edit_universe_story_path(universe_slug: @universe.slug, id: stories(:story_one)),
      text: I18n.t("stories.show.set_word_target")
  end

  test "a guest sees no word target invitation" do
    story = stories(:story_one)
    sign_out

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select "a[href=?]", edit_universe_story_path(universe_slug: @universe.slug, id: story), count: 0
  end

  test "an empty direct story offers every structure with a preview" do
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select "form[action=?]",
      apply_structure_universe_story_path(universe_slug: @universe.slug, id: story), count: 1
    assert_select "input[name='structure_slug']", count: StoryStructureCatalog.entries.size
    assert_select "details", count: StoryStructureCatalog.entries.size
    assert_select "legend", text: I18n.t("stories.structures.choose")
  end

  test "an empty story opens with a starting guide for a writer" do
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".starting-guide", count: 1
    assert_includes response.body, I18n.t("stories.show.start_guide.heading")
    assert_includes response.body, I18n.t("stories.show.start_guide.structure_step")
    assert_includes response.body, I18n.t("stories.show.start_guide.optional")
    assert_select ".starting-guide a[href=?]",
      universe_story_sections_path(universe_slug: @universe.slug, story_id: story),
      text: I18n.t("stories.show.start_guide.manual_sections_link")
    assert_select ".starting-guide a[href=?]",
      universe_story_scenes_path(universe_slug: @universe.slug, story_id: story),
      text: I18n.t("stories.show.start_guide.manual_scenes_link")
  end

  test "a story with structure shows no starting guide" do
    get universe_story_url(universe_slug: @universe.slug, id: stories(:story_one))

    assert_response :success
    assert_select ".starting-guide", count: 0
  end

  test "a draft-based universe's starting guide points at the manual path" do
    @universe.update!(collaboration_mode: "wikipedia")
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".starting-guide", count: 1
    assert_includes response.body, I18n.t("stories.show.start_guide.draft_step")
    assert_not_includes response.body, I18n.t("stories.show.start_guide.structure_step")
  end

  test "a read-only member sees no starting guide" do
    universe = Universe.create!(owner: users(:user_one), name: "Private guide",
      slug: "private-guide", private: true)
    story = universe.stories.create!(name: "Private empty story")
    UniverseMembership.create!(universe: universe, user: users(:user_two), access_level: :read)
    sign_out
    sign_in_as(users(:user_two))

    get universe_story_url(universe_slug: universe.slug, id: story)

    assert_response :success
    assert_select ".starting-guide", count: 0
  end

  test "a story with sections does not offer a structure" do
    get universe_story_url(universe_slug: @universe.slug, id: stories(:story_one))

    assert_select "form[action=?]",
      apply_structure_universe_story_path(universe_slug: @universe.slug, id: stories(:story_one)), count: 0
  end

  test "a draft-based universe explains why it does not offer a structure" do
    @universe.update!(collaboration_mode: "wikipedia")
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_select "form[action=?]",
      apply_structure_universe_story_path(universe_slug: @universe.slug, id: story), count: 0
    assert_includes response.body, I18n.t("stories.structures.draft_unavailable")
  end

  test "applying a structure creates ordinary sections and scenes" do
    story = empty_story
    entry = StoryStructureCatalog.find("three-act")

    assert_difference -> { story.sections.count }, entry.section_count do
      assert_difference -> { story.scenes.count }, entry.scene_count do
        post apply_structure_universe_story_url(universe_slug: @universe.slug, id: story),
          params: { structure_slug: entry.slug }
      end
    end

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal I18n.t("stories.structures.flash.applied", name: I18n.t(entry.name_key)), flash[:notice]
    assert_equal entry.acts.map { |act| I18n.t(act.name_key) },
      story.sections.order(:position, :id).map(&:name)
    assert_equal (0...entry.scene_count).to_a, story.scenes.order(:position, :id).map(&:position)
  end

  test "a structure is refused for a story that already has a section or a scene" do
    story = stories(:story_one)

    assert_no_difference [ "Section.count", "Scene.count" ] do
      post apply_structure_universe_story_url(universe_slug: @universe.slug, id: story),
        params: { structure_slug: "three-act" }
    end

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal I18n.t("stories.structures.flash.not_empty"), flash[:alert]
  end

  test "an unknown structure is not found" do
    story = empty_story

    assert_no_difference [ "Section.count", "Scene.count" ] do
      post apply_structure_universe_story_url(universe_slug: @universe.slug, id: story),
        params: { structure_slug: "not-a-structure" }
    end

    assert_response :not_found
  end

  test "a structure does not write through a draft-based universe" do
    @universe.update!(collaboration_mode: "wikipedia")
    story = empty_story

    assert_no_difference [ "Section.count", "Scene.count", "DraftChange.count" ] do
      post apply_structure_universe_story_url(universe_slug: @universe.slug, id: story),
        params: { structure_slug: "three-act" }
    end

    assert_redirected_to universe_story_url(universe_slug: @universe.slug, id: story)
    assert_equal I18n.t("stories.structures.flash.draft_based"), flash[:alert]
  end

  test "guests are sent to sign in before applying a structure" do
    story = empty_story
    sign_out

    assert_no_difference [ "Section.count", "Scene.count" ] do
      post apply_structure_universe_story_url(universe_slug: @universe.slug, id: story),
        params: { structure_slug: "three-act" }
    end

    assert_redirected_to new_session_url
  end

  test "a guest sees no structure control on an empty public story" do
    story = empty_story
    sign_out

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select "form[action=?]",
      apply_structure_universe_story_path(universe_slug: @universe.slug, id: story), count: 0
    assert_select ".starting-guide", count: 0
  end

  test "a guest sees the same primary destination as a writer" do
    story = stories(:story_one)
    sign_out

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".page-actions a.btn-primary", count: 1
    assert_select ".page-actions a.btn-primary", text: I18n.t("stories.show.open_scenes")
    assert_select ".page-actions a", text: I18n.t("stories.edit"), count: 0
  end

  test "read-only members cannot apply a structure" do
    universe = Universe.create!(owner: users(:user_one), name: "Private structures",
      slug: "private-structures", private: true)
    story = universe.stories.create!(name: "Private empty story")
    UniverseMembership.create!(universe: universe, user: users(:user_two), access_level: :read)
    sign_out
    sign_in_as(users(:user_two))

    assert_no_difference [ "Section.count", "Scene.count" ] do
      post apply_structure_universe_story_url(universe_slug: universe.slug, id: story),
        params: { structure_slug: "three-act" }
    end

    assert_response :forbidden
  end

  test "story show draws the scenes-per-character chart and its table" do
    story = stories(:story_one)

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_select ".character-scene-chart svg.character-scene-chart-svg a.character-scene-chart-row", count: 3
    assert_select ".character-scene-chart-table tbody tr", count: 3
    assert_select "a[href=?]", universe_character_path(id: characters(:character_one)),
      text: characters(:character_one).name
  end

  test "a story with no scenes shows the chart's empty state" do
    story = empty_story

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_includes response.body, I18n.t("stories.show.cast_none_scenes_title")
    assert_select ".character-scene-chart svg", count: 0
  end

  test "a story whose scenes record no character shows the cast empty state" do
    story = @universe.stories.create!(name: "Bare cast")
    story.scenes.create!(name: "Nobody here", position: 0)

    get universe_story_url(universe_slug: @universe.slug, id: story)

    assert_response :success
    assert_includes response.body, I18n.t("stories.show.cast_none_characters_title", story: story.name)
    assert_select ".character-scene-chart svg", count: 0
  end

  private

  def empty_story
    @universe.stories.create!(name: "Unstructured story")
  end
end
