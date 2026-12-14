require "pathname"

module Development
  class UniverseDataRegistry
    ModelDefinition = Struct.new(
      :model_name,
      :file_name,
      :scope,
      :scope_owner,
      :positioned,
      :position_mode,
      :identifier_field,
      :manifest_identifier_field,
      keyword_init: true
    ) do
      def model
        model_name.constantize
      end

      def positioned?
        positioned
      end

      def hierarchical_position?
        position_mode.to_s != "flat"
      end

      # The field a manifest reference is keyed on, when `slug` is not the model's
      # own answer. An Event is titled rather than named; a discussion thread is
      # titled because the record it is about is its subject. Declared here rather
      # than inferred from the model's columns, because the loader resolves
      # references in a preflight that deliberately runs before the schema exists.
      def identifier_field
        self[:identifier_field]&.to_s
      end

      # A manifest-only key for a component without a public slug. It identifies
      # the row for references in other YAML files but is never written to a table.
      def manifest_identifier_field
        self[:manifest_identifier_field]&.to_s
      end

      # The immediate owner is normally implied by the scope. A component nested
      # below another Scene-owned component can name its narrower owner here.
      def scope_owner
        self[:scope_owner]&.to_sym || { universe: :universe, story: :story, scene: :scene }[scope]
      end
    end

    DEFINITIONS = [
      ModelDefinition.new(model_name: "User", file_name: "users", scope: :none),
      ModelDefinition.new(model_name: "Universe", file_name: "universes", scope: :universe),
      ModelDefinition.new(model_name: "UniverseMembership", file_name: "universe_memberships", scope: :universe),
      # Loaded after the Universe and before every model that can point at one,
      # including Story: a photo belongs to a universe and any of them may name
      # one. `source_file` is a path under `db/photos/` rather than inline bytes,
      # so a manifest stays readable and the checked-in asset is the one a reader
      # can open.
      ModelDefinition.new(model_name: "Photo", file_name: "photos", scope: :universe),
      ModelDefinition.new(model_name: "Story", file_name: "stories", scope: :universe),
      # Canon rules are universe-owned with an optional story owner, so they load
      # after Story and before every model that could cite one. A manifest names
      # `universe:` always and `story:` only when one story owns the rule.
      ModelDefinition.new(model_name: "CanonRule", file_name: "canon_rules", scope: :universe),
      ModelDefinition.new(model_name: "SectionTag", file_name: "section_tags", scope: :story, positioned: true),
      ModelDefinition.new(model_name: "SceneTag", file_name: "scene_tags", scope: :story, positioned: true),
      ModelDefinition.new(model_name: "Section", file_name: "sections", scope: :story, positioned: true),
      ModelDefinition.new(model_name: "LocationTag", file_name: "location_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Location", file_name: "locations", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Route", file_name: "routes", scope: :universe),
      ModelDefinition.new(model_name: "CharacterTag", file_name: "character_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "FactionTag", file_name: "faction_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Faction", file_name: "factions", scope: :universe),
      ModelDefinition.new(model_name: "Character", file_name: "characters", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "FactionRelationship", file_name: "faction_relationships", scope: :universe),
      ModelDefinition.new(model_name: "RelationTag", file_name: "relation_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Relation", file_name: "relations", scope: :universe),
      ModelDefinition.new(model_name: "ItemTag", file_name: "item_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Item", file_name: "items", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "OwnershipTag", file_name: "ownership_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Ownership", file_name: "ownerships", scope: :universe),
      ModelDefinition.new(model_name: "EventTag", file_name: "event_tags", scope: :universe, positioned: true),
      ModelDefinition.new(model_name: "Event", file_name: "events", scope: :universe, positioned: true,
        identifier_field: "title"),
      # Plot precedes Scene because a Scene may be assigned to multiple story-level
      # through-lines; symbolic references may not point at a later model file.
      # Event is also loaded first because it is a shared in-world reference.
      ModelDefinition.new(model_name: "Plot", file_name: "plots", scope: :story),
      # A Scene's optional custom status label is Story-owned and must load
      # before the Scene that may reference it.
      ModelDefinition.new(model_name: "SceneStatusLabel", file_name: "scene_status_labels", scope: :story),
      ModelDefinition.new(model_name: "StoryTrope", file_name: "story_tropes", scope: :story),
      ModelDefinition.new(model_name: "Scene", file_name: "scenes", scope: :story, positioned: true, position_mode: :flat),
      ModelDefinition.new(model_name: "SceneTrope", file_name: "scene_tropes", scope: :scene),
      # A Scene's own components. They belong to a Scene rather than to the Story
      # or the Universe, so they load after Scene and reach the Universe through
      # it. Element positions are flat and contiguous inside their own Scene.
      ModelDefinition.new(model_name: "SceneElement", file_name: "scene_elements", scope: :scene, positioned: true,
        position_mode: :flat, manifest_identifier_field: "manifest_key"),
      # A Dialogue's turns cascade with their Element: they reach the Universe
      # through `scene_element -> scene -> story -> universe`, declare no
      # universe of their own, and are positioned within that Element.
      ModelDefinition.new(model_name: "SceneDialogueTurn", file_name: "scene_dialogue_turns", scope: :scene,
        scope_owner: :scene_element, positioned: true, position_mode: :flat),
      # The Events a Scene depicts. A link is scene-owned, reaches the Universe
      # through its Scene, and its position orders only that Scene's own links.
      ModelDefinition.new(model_name: "SceneEvent", file_name: "scene_events", scope: :scene,
        positioned: true, position_mode: :flat),
      ModelDefinition.new(model_name: "SceneCharacter", file_name: "scene_characters", scope: :scene),
      # The remaining two world-presence links. Same shape as SceneCharacter: a
      # Scene owns them and they reach the Universe through it.
      ModelDefinition.new(model_name: "SceneItem", file_name: "scene_items", scope: :scene),
      ModelDefinition.new(model_name: "SceneLocation", file_name: "scene_locations", scope: :scene),
      # A thread and its messages, loaded after every model they can be about: a
      # manifest names the record with a `Model.slug` reference, and a symbolic
      # reference may not point at a later model file. They are the first entries
      # that carry a polymorphic `record` reference, which the loader resolves
      # against the content registry — the same gate `RecordTarget` applies at
      # runtime, so a manifest cannot name a `User` or a `Session`.
      ModelDefinition.new(model_name: "Discussion", file_name: "discussions", scope: :universe,
        identifier_field: "title"),
      # A message reaches its universe through its thread, which is the record it
      # was loaded with, so it declares no universe of its own — exactly as a User
      # declares none. `scope: :none` is what says so.
      ModelDefinition.new(model_name: "DiscussionMessage", file_name: "discussion_messages", scope: :none),
      # Drafts and their changes are development data too. They follow every
      # content model because a remembered change may point at any one of them.
      ModelDefinition.new(model_name: "Draft", file_name: "drafts", scope: :none,
        manifest_identifier_field: "manifest_key"),
      ModelDefinition.new(model_name: "DraftChange", file_name: "draft_changes", scope: :none)
    ].freeze
    UNIVERSES = {
      "dark" => "dark",
      "lotr" => "lotr"
    }.freeze

    class << self
      def definitions
        DEFINITIONS
      end

      def model_names
        definitions.map(&:model_name)
      end

      def file_names
        definitions.map(&:file_name)
      end

      def definition_for_model(model_name)
        definitions.find { |definition| definition.model_name == model_name }
      end

      def normalize_universe(value)
        value.to_s.strip.downcase
      end

      def registered_universe?(value)
        UNIVERSES.key?(normalize_universe(value))
      end

      def directory_name_for(value)
        normalized = normalize_universe(value)
        UNIVERSES.fetch(normalized) do
          raise KeyError, "Unknown development universe #{normalized.presence || "(blank)"}. Registered universes: #{UNIVERSES.keys.join(', ')}"
        end
      end

      def validate_directories!(root)
        data_root = Pathname(root).join("db/data")
        entries = data_root.children
        symlinked_directories = entries.select(&:symlink?).map { |path| path.basename.to_s }
        raise KeyError, "Development data directories must not be symlinks: #{symlinked_directories.join(', ')}" if symlinked_directories.any?

        discovered = entries.select(&:directory?).map { |path| path.basename.to_s }.sort
        missing = UNIVERSES.keys - discovered
        unregistered = discovered - UNIVERSES.keys

        return if missing.empty? && unregistered.empty?

        details = []
        details << "missing registered directories: #{missing.join(', ')}" if missing.any?
        details << "unregistered directories: #{unregistered.join(', ')}" if unregistered.any?
        raise KeyError, "Development data catalog mismatch (#{details.join('; ')})"
      end
    end
  end
end
