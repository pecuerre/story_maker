require "test_helper"

class SceneTest < ActiveSupport::TestCase
  setup do
    @story = stories(:story_one)
  end

  test "can be found by its normalized fixture slug" do
    scene = scenes(:scene_one)

    assert_equal "scene-one", scene.slug
    assert_equal scene, Scene.scene_one
  end

  test "requires a story" do
    scene = Scene.new(name: "Orphan")

    assert_not scene.valid?
    assert_includes scene.errors[:story], "must exist"
  end

  test "requires a title" do
    scene = Scene.new(story: @story, name: "")

    assert_not scene.valid?
    assert_includes scene.errors[:name], "can't be blank"
  end

  test "a title-only scene is valid" do
    assert Scene.create!(story: @story, name: "Unfinished scene")
  end

  test "a new scene starts as draft and accepts the fixed status vocabulary" do
    scene = Scene.new(story: @story, name: "Status scene")

    assert_equal "draft", scene.status
    Scene::STATUSES.each do |status|
      scene.status = status
      assert scene.valid?, "#{status} must be a valid scene status"
    end
  end

  test "rejects a status outside the fixed vocabulary" do
    scene = Scene.new(story: @story, name: "Unknown status", status: "published")

    assert_not scene.valid?
    assert_includes scene.errors[:status], "is not included in the list"
  end

  test "a new scene is active and can be archived without changing its writing status" do
    scene = Scene.create!(story: @story, name: "Archive probe", status: "final")

    assert_equal false, scene.archived
    scene.update!(archived: true)

    assert scene.reload.archived?
    assert_equal "final", scene.status
  end

  test "accepts a custom status label from the same story and refuses another story's label" do
    scene = Scene.create!(story: @story, name: "Labelled scene",
      scene_status_label: scene_status_labels(:label_one))
    assert_equal scene_status_labels(:label_one), scene.reload.scene_status_label

    scene.scene_status_label = scene_status_labels(:label_alt)
    assert_not scene.valid?
    assert_includes scene.errors[:scene_status_label], I18n.t("scenes.errors.label_must_belong_to_story")

    scene.scene_status_label_id = 0
    assert_not scene.valid?
    assert_includes scene.errors[:scene_status_label], I18n.t("scenes.errors.must_exist")
  end

  test "resolves its universe through its story" do
    assert_equal universes(:universe_one), scenes(:scene_one).universe
    assert_nil Scene.new(name: "Orphan").universe
  end

  test "positions are independent flat integers without an ordering parent" do
    assert_not Scene.column_names.include?("parent_id")
    assert_equal [ 0, 1, 2 ], @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "a story owns and cascades its scenes" do
    assert_includes @story.scenes, scenes(:scene_one)
    assert_not_includes stories(:story_alt).scenes, scenes(:scene_one)

    assert_difference("Scene.count", -1) do
      stories(:story_alt).destroy!
    end
  end

  test "scenes are only reachable through their own universe" do
    assert_equal [ scenes(:scene_one), scenes(:scene_two), scenes(:scene_three) ],
      universes(:universe_one).scenes.where(story: stories(:story_one)).reorder(:position, :id).to_a
    assert_empty universes(:universe_two).scenes
  end

  test "references an optional same-story section" do
    scene = scenes(:scene_one)

    assert_equal sections(:section_one), scene.section
    assert_equal Time.utc(2026, 9, 11, 9), scene.datetime
  end

  test "the event links and the in-world datetime are independent" do
    # An event-only scene and a datetime-only scene are both valid, and setting
    # one never clears the other.
    event_only = @story.scenes.create!(name: "Event only")
    event_only.scene_events.create!(event: events(:event_two))
    time_only = @story.scenes.create!(name: "Time only", datetime: Time.utc(2019, 5, 4, 20, 15))

    assert_nil event_only.datetime
    assert_empty time_only.events

    event_only.update!(datetime: Time.utc(2019, 5, 4, 20, 15))
    assert_equal [ events(:event_two) ], event_only.reload.events.to_a
  end

  test "assigns event links through event_ids and removes the ones left out" do
    scene = scenes(:scene_one)
    assert_equal [ events(:event_one) ], scene.events.to_a

    scene.update!(event_ids: [ events(:event_two).id ])

    assert_equal [ events(:event_two) ], scene.reload.events.to_a
    assert_equal "event-two", scene.events.sole.slug
  end

  test "clearing event_ids removes links without removing the events" do
    scene = scenes(:scene_one)

    assert_no_difference("Event.count") do
      scene.update!(event_ids: [])
    end

    assert_empty scene.reload.events
  end

  test "rejects an event link from another universe" do
    scene = scenes(:scene_one)
    scene.event_ids = [ events(:event_other_universe).id ]

    assert_not scene.valid?
    assert_includes scene.errors[:events], I18n.t("scenes.errors.must_belong_to_universe")
  end

  test "creates and links an event named after the scene when asked" do
    scene = nil

    assert_difference("Event.count", +1) do
      scene = @story.scenes.create!(
        name: "A new event scene",
        datetime: Time.utc(2030, 4, 5, 6, 7),
        create_event: "1"
      )
    end

    event = scene.events.sole
    assert_equal "A new event scene", event.title
    assert_equal Time.utc(2030, 4, 5, 6, 7), event.start_datetime
  end

  test "several scenes may depict the same event" do
    scenes(:scene_three).scene_events.create!(event: events(:event_one))

    assert_equal [ [ events(:event_one) ], [ events(:event_one) ] ],
      [ scenes(:scene_one).events.to_a, scenes(:scene_three).events.to_a ]
  end

  test "a title-only scene stays valid without any reference" do
    scene = @story.scenes.create!(name: "Bare scene")

    assert_nil scene.section
    assert_empty scene.events
    assert_nil scene.datetime
  end

  test "rejects a section from another story" do
    scene = Scene.new(story: @story, name: "Wrong section", section: sections(:section_alt))

    assert_not scene.valid?
    assert_includes scene.errors[:section], "must belong to the same story"
  end

  test "rejects an unknown optional section reference instead of raising a foreign key error" do
    scene = Scene.new(story: @story, name: "Broken reference", section_id: 0)

    assert_not scene.valid?
    assert_includes scene.errors[:section], "must exist"
  end

  test "rejects an unparseable in-world datetime instead of silently dropping it" do
    scene = Scene.new(story: @story, name: "Bad time", datetime: "not-a-datetime")

    assert_not scene.valid?
    assert_includes scene.errors[:datetime], "is not a valid date and time"
  end

  test "names an optional same-universe point-of-view character" do
    scene = @story.scenes.create!(name: "Pov scene", pov_character: characters(:character_one))

    assert_equal characters(:character_one), scene.reload.pov_character
  end

  test "a scene with no point of view is still valid" do
    scene = @story.scenes.create!(name: "No pov")

    assert_nil scene.pov_character
  end

  test "clears the point-of-view character with a blank id" do
    scene = @story.scenes.create!(name: "Pov scene", pov_character: characters(:character_one))

    scene.update!(pov_character_id: "")

    assert_nil scene.reload.pov_character
  end

  test "rejects a point-of-view character from another universe" do
    scene = @story.scenes.build(name: "Wrong pov", pov_character: characters(:character_other_universe))

    assert_not scene.valid?
    assert_includes scene.errors[:pov_character], "must belong to the story's universe"
  end

  test "rejects an unknown point-of-view character instead of raising a foreign key error" do
    scene = @story.scenes.build(name: "Broken pov", pov_character_id: 0)

    assert_not scene.valid?
    assert_includes scene.errors[:pov_character], "must exist"
  end

  test "accepts a minute-precision datetime-local string" do
    scene = Scene.create!(story: @story, name: "Local time", datetime: "2019-11-05T21:00")

    assert_equal Time.utc(2019, 11, 5, 21), scene.datetime
  end

  test "a blank datetime clears the in-world time" do
    scene = scenes(:scene_three)

    assert scene.datetime.present?
    scene.update!(datetime: "")

    assert_nil scene.reload.datetime
  end

  test "deleting a section only ungroups its scenes and keeps their order" do
    scene = scenes(:scene_one)
    original_positions = @story.scenes.reorder(:position, :id).pluck(:position)

    sections(:section_one).destroy!

    assert_nil scene.reload.section
    assert_equal original_positions, @story.scenes.reorder(:position, :id).pluck(:position)
  end

  test "deleting an event removes its scene links and keeps its scenes" do
    scene = scenes(:scene_one)

    assert_difference("Scene.count", 0) do
      events(:event_one).destroy!
    end

    assert_empty scene.reload.events
    assert_equal Time.utc(2026, 9, 11, 9), scene.datetime
  end

  test "deleting a scene removes its event links but not the events" do
    scene = scenes(:scene_one)
    event = events(:event_one)

    assert_difference("Scene.count", -1) do
      assert_difference("SceneEvent.count", -1) do
        scene.destroy!
      end
    end

    assert Event.exists?(event.id)
  end

  test "deleting a scene removes its tag assignments but not the tag definitions" do
    scene = scenes(:scene_one)
    tag_ids = scene.scene_tag_ids

    assert_difference("Scene.count", -1) do
      scene.destroy!
    end

    assert_equal tag_ids.length, SceneTag.where(id: tag_ids).count
    assert_equal 2, SceneTag.where(story_id: @story).count
    assert SceneTag.where(id: tag_ids).all? { |tag| tag.scenes.empty? }
  end

  # The shipped delete is a soft delete, and the two contracts differ for the
  # HABTM join table. A soft delete keeps the assignment rows so a restore is
  # complete, which is the same reason speaker links are kept. ADR 0007's
  # Decision section still states the hard-delete contract, and its dated
  # execution note records the divergence.
  test "soft-deleting a scene keeps its tag assignments so a restore is complete" do
    scene = scenes(:scene_one)
    tag_ids = scene.scene_tag_ids

    scene.soft_delete

    assert scene.reload.deleted?
    assert_equal tag_ids.sort, ActiveRecord::Base.connection.select_values(
      "SELECT scene_tag_id FROM scenes_scene_tags WHERE scene_id = #{scene.id} ORDER BY scene_tag_id"
    ).map(&:to_i).sort

    scene.restore

    assert_equal tag_ids.sort, scene.scene_tag_ids.sort
  end
end
