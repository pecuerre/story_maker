require "test_helper"

class StoryTest < ActiveSupport::TestCase
  setup do
    @universe = universes(:universe_one)
  end

  test "requires a name" do
    story = Story.new(universe: @universe)

    assert_not story.valid?
    assert_includes story.errors[:name], "can't be blank"
  end

  test "derives its slug from the name" do
    story = Story.create!(universe: @universe, name: "A Song of Ice and Fire")

    assert_equal "a-song-of-ice-and-fire", story.slug
  end

  test "rejects a duplicate name within the same universe" do
    story = Story.new(universe: @universe, name: stories(:story_one).name)

    assert_not story.valid?
    assert_includes story.errors[:name], "has already been taken"
  end

  test "allows the same name in another universe" do
    story = Story.new(universe: universes(:universe_two), name: stories(:story_one).name)

    assert story.valid?
  end

  test "requires a positive whole word target when one is set" do
    story = Story.new(universe: @universe, name: "Goal")

    assert story.valid?
    assert_nil story.word_target

    story.word_target = 0
    assert_not story.valid?

    story.word_target = 1.5
    assert_not story.valid?

    story.word_target = 40_000
    assert story.valid?
  end

  test "reports word-target progress as a whole percent capped at 100" do
    story = Story.create!(universe: @universe, name: "Goal", word_target: 400)

    assert_equal 0, story.word_target_progress_percent(0)
    assert_equal 50, story.word_target_progress_percent(200)
    assert_equal 100, story.word_target_progress_percent(400)
    assert_equal 100, story.word_target_progress_percent(900)

    story.update!(word_target: nil)
    assert_nil story.word_target_progress_percent(200)
  end

  test "keeps stories of one universe apart from stories of another" do
    assert_equal [ "spin-off", "story-one" ],
      @universe.stories.pluck(:slug).sort
    assert_includes universes(:universe_two).stories.pluck(:slug), "story-two"
  end

  test "destroying a story destroys its sections" do
    story = stories(:story_one)

    assert_difference("Section.count", -2) do
      story.destroy!
    end
  end

  test "destroying a story destroys its section tags" do
    story = stories(:story_one)

    assert_difference("SectionTag.count", -2) do
      story.destroy!
    end
  end

  test "destroying a story destroys its scene tags" do
    story = stories(:story_one)

    assert_difference("SceneTag.count", -2) do
      story.destroy!
    end
  end
end
