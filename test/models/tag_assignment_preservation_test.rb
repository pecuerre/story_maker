require "test_helper"

class TagAssignmentPreservationTest < ActiveSupport::TestCase
  setup do
    @universe = universes(:universe_one)
    @story = stories(:story_one)
    @faction_tag = FactionTag.create!(universe: @universe, name: "Faction grouping", taggable: false)
    @faction_taggable = factions(:faction_one).faction_tags.create!(
      universe: @universe, name: "Faction detail", taggable: true)
  end

  test "saving a content model with only its taggable ids keeps an existing grouping tag" do
    cases = [
      [ characters(:character_one), :character_tag_ids, character_tags(:character_tag_one),
        character_tags(:character_tag_two) ],
      [ factions(:faction_one), :faction_tag_ids, @faction_taggable, @faction_tag ],
      [ items(:item_one), :item_tag_ids, item_tags(:item_tag_one), item_tags(:item_tag_two) ],
      [ events(:event_one), :event_tag_ids, event_tags(:event_tag_one), event_tags(:event_tag_two) ],
      [ locations(:location_one), :location_tag_ids, location_tags(:location_tag_one),
        location_tags(:location_tag_two) ],
      [ sections(:section_one), :section_tag_ids, section_tags(:section_tag_one),
        section_tags(:section_tag_two) ],
      [ scenes(:scene_one), :scene_tag_ids, scene_tags(:scene_tag_one), scene_tags(:scene_tag_two) ]
    ]

    cases.each do |record, writer, taggable, grouping|
      record.update!(writer => [ taggable.id, grouping.id ])
      record.update!(writer => [ taggable.id ])

      assert_equal [ taggable.id, grouping.id ].sort,
        record.reload.public_send(writer.to_s.delete_suffix("_ids").pluralize).map(&:id).sort,
        "#{record.class} must preserve its non-taggable grouping tag"
    end
  end

  test "submitting only the grouping tag still updates the taggable assignment" do
    character = characters(:character_one)
    character.update!(character_tag_ids: [ character_tags(:character_tag_one).id,
      character_tags(:character_tag_two).id ])

    character.update!(character_tag_ids: [ character_tags(:character_tag_two).id ])

    assert_equal [ character_tags(:character_tag_two).id ], character.reload.character_tag_ids
  end
end
