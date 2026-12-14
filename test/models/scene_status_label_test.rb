require "test_helper"

class SceneStatusLabelTest < ActiveSupport::TestCase
  setup do
    @story = stories(:story_one)
    @label = scene_status_labels(:label_one)
  end

  test "requires a name and a story" do
    label = SceneStatusLabel.new(story: @story, name: "")

    assert_not label.valid?
    assert_includes label.errors[:name], "can't be blank"

    orphan = SceneStatusLabel.new(name: "Orphan")
    assert_not orphan.valid?
    assert_includes orphan.errors[:story], "must exist"
  end

  test "names and slugs are unique among live labels in a story" do
    duplicate_name = @story.scene_status_labels.new(name: @label.name)
    assert_not duplicate_name.valid?
    assert_includes duplicate_name.errors[:name], "has already been taken"

    duplicate_slug = @story.scene_status_labels.new(name: "Different", slug: @label.slug)
    assert_not duplicate_slug.valid?
    assert_includes duplicate_slug.errors[:slug], "has already been taken"

    other_story = stories(:story_alt).scene_status_labels.new(name: @label.name, slug: @label.slug)
    assert other_story.valid?
  end

  test "soft deleting clears the label from its scenes and keeps their status" do
    scene = scenes(:scene_one)
    scene.update!(scene_status_label: @label, status: "final")

    @label.soft_delete

    assert @label.deleted?
    assert_nil scene.reload.scene_status_label_id
    assert_equal "final", scene.status
    assert_empty @story.scene_status_labels.where(id: @label.id)
  end

  test "scene counts are grouped by live story scenes" do
    scenes(:scene_one).update!(scene_status_label: @label)
    scenes(:scene_two).update!(scene_status_label: @label)
    scenes(:scene_three).update!(scene_status_label: @label)
    scenes(:scene_three).soft_delete

    assert_equal({ @label.id => 2 }, SceneStatusLabel.scene_counts_by_story(@story))
  end

  test "resolves its universe through its story" do
    assert_equal universes(:universe_one), @label.universe
    assert_nil SceneStatusLabel.new(name: "Orphan").universe
  end
end
