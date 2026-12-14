module HasManyTags
  extend ActiveSupport::Concern

  class_methods do
    # The inverse side a tag model uses to list the records carrying it, e.g.
    # `:characters` on `CharacterTag`. A content model that only declares
    # `has_many_tags` has no inverse side and returns nil.
    def tagged_records_association
      @tagged_records_association
    end

    # The scope attribute a declared tag association is restricted to, e.g.
    # :universe_id on Character, :story_id on SectionTag.
    def tagged_records_scope_attribute
      @tagged_records_scope_attribute
    end

    # The tag association declared on this model, on either side (:character_tags
    # on Character, :characters on CharacterTag). Distinct from
    # tagged_records_association, which is only set on the tag side.
    def tagged_records_join_association
      @tagged_records_join_association
    end

    # The I18n **key** of the sentence that says a tagged record must share this
    # model's scope, chosen from the scope attribute the declaration passed.
    #
    # It was one interpolated string here, which spliced the scope's own word into
    # a fixed frame — a locale that contracts or genders its determiner with that
    # noun cannot be handed a frame, so the two scopes are two sentences now. The
    # key is resolved per validation rather than frozen here, so a request is
    # answered in its own language; see `features/i18n.md`.
    def tag_scope_error_key(scope)
      case scope.to_s.delete_suffix("_id")
      when "universe" then "shared.errors.same_scope.universe"
      when "story" then "shared.errors.same_scope.story"
      else raise ArgumentError, "no scope sentence for #{scope.inspect}"
      end
    end

    # Declares a many-to-many relationship to a taxonomy "tag" model, e.g.
    # `has_many_tags :character_tag, scope: :universe_id` on Character.
    # Backed by a habtm join table named "<element_table>_<tag_table>".
    # Tags are never required: a record may be saved untagged (a simple story just wants
    # a few characters/locations/sections, no taxonomy needed). The association is
    # always restricted to the same universe (or story for section-scoped records),
    # and the same-scope check is repeated as a model validation for ID writers.
    def has_many_tags(tag_name, scope:)
      association = tag_name.to_s.pluralize.to_sym

      declare_scoped_habtm(
        association,
        scope: scope,
        class_name: tag_name.to_s.camelize,
        join_table: "#{table_name}_#{tag_name.to_s.pluralize}"
      )

      # A form offers only `taggable` tags, so a grouping tag the record already
      # carries is absent from the submitted id list. Preserve those existing
      # assignments server-side instead of letting the collection writer replace
      # the whole association. This is the one merge for every content model's
      # `*_tag_ids=` writer, including the draft applier's later reassignment.
      original_writer = :"#{tag_name}_ids="
      unpreserved_writer = :"assign_#{tag_name}_ids_unpreserved"
      alias_method unpreserved_writer, original_writer
      private unpreserved_writer

      define_method(original_writer) do |ids|
        submitted_ids = Array(ids).filter_map { |id| id.respond_to?(:id) ? id.id : id }
          .compact_blank.map(&:to_s)
        preserved_ids = if persisted?
          public_send(association).reject(&:taggable?).map { |tag| tag.id.to_s }
        else
          []
        end

        send(unpreserved_writer, (submitted_ids + preserved_ids).uniq)
      end
    end

    # Declares the inverse side on a "tag" model, e.g.
    # `has_many_tagged :character, scope: :universe_id` on CharacterTag.
    def has_many_tagged(element_name, scope:)
      association = element_name.to_s.pluralize.to_sym
      @tagged_records_association = association

      declare_scoped_habtm(
        association,
        scope: scope,
        class_name: element_name.to_s.camelize,
        join_table: "#{element_name.to_s.pluralize}_#{table_name}"
      )
    end

    private
      def declare_scoped_habtm(association, scope:, **options)
        @tagged_records_scope_attribute = scope
        @tagged_records_join_association = association

        has_and_belongs_to_many association,
          ->(owner) { where(scope => owner.public_send(scope)) },
          **options

        validate do
          public_send(association).each do |record|
            next if record.public_send(scope) == public_send(scope)

            errors.add(association, I18n.t(self.class.tag_scope_error_key(scope)))
          end
        end

        validate :scope_change_does_not_orphan_join_rows
      end
  end

  # The slug of one tag from this record's tag collection, chosen
  # deterministically, for the composite slug `Relation` and `Ownership` build.
  #
  # Those two records' slugs embed a single tag segment, so which tag is picked
  # decides the address. Reading `tags.first` off an unordered HABTM collection
  # makes that a function of row order: two records created with the same tags
  # supplied in a different order get different slugs, which breaks a symbolic
  # `db/data` reference and a class-level lookup. Ordering by the tag's own slug
  # makes the answer a property of *which* tags are assigned rather than of the
  # order they were assigned in.
  #
  # It reads the collection in Ruby rather than asking the database to order it,
  # because the record being slugged is new and its tags were assigned by the
  # attribute writer: the join rows do not exist yet, so a query would find
  # nothing. Reading the association returns the assigned target for a new record
  # and queries for a persisted one, and `min_by` gives the same answer either
  # way. An empty collection returns nil, which is how the segment is allowed to
  # be missing: tags are optional on every content model.
  def first_tag_slug(association)
    public_send(association).min_by(&:slug)&.slug
  end

  # The records carrying this tag, for the tag's own details page. It is the
  # scoped inverse association, so it can never disclose a record from another
  # universe or story. A content model has no inverse side and returns none.
  def tagged_records
    association = self.class.tagged_records_association
    return self.class.none if association.nil?

    public_send(association).reorder(:name, :id)
  end

  # The records carrying this tag or any of its descendants. Used when the
  # "include child tags" toggle is enabled on the tag details page. Queries
  # the join table directly with all descendant tag IDs to avoid N+1 queries.
  def tagged_records_including_descendants
    association = self.class.tagged_records_association
    return self.class.none if association.nil?

    reflection = self.class.reflect_on_association(association)
    return self.class.none unless reflection

    tag_ids = [ id, *descendant_ids ]
    return self.class.none if tag_ids.empty?

    element_class = reflection.klass
    join_table = reflection.join_table
    element_fk = reflection.association_foreign_key
    tag_fk = reflection.foreign_key
    scope_attr = self.class.tagged_records_scope_attribute
    scope_value = public_send(scope_attr)

    element_class
      .joins(tag_assignments_join(element_class, join_table, element_fk))
      .where(join_table => { tag_fk => tag_ids })
      .where(scope_attr => scope_value)
      .distinct
      .reorder(:name, :id)
  end

  # A tag assignment links this record to another record through a join table.
  # Changing the owning scope (universe, or story for section-scoped records)
  # would leave those join rows pointing across scopes, which violates the
  # graph-wide scope rules, so a scope change is rejected while assignment rows
  # exist. The scoped association read cannot detect them: after the change it
  # only matches records that already share the new scope.
  def scope_change_does_not_orphan_join_rows
    scope = self.class.tagged_records_scope_attribute
    return unless scope && persisted?
    return unless will_save_change_to_attribute?(scope)
    return unless join_rows_exist?

    errors.add(scope, I18n.t("shared.errors.tagged_records.scope_change_with_tags"))
  end

  private

  # The `INNER JOIN` the descendant query needs, assembled by Arel instead of by
  # splicing names into a SQL string.
  #
  # Every part comes out of the association reflection, so nothing here can be a
  # request value — but a string with names interpolated into it reads like one,
  # and Brakeman reports it as a possible SQL injection, which is how this
  # concern turned CI's `scan_ruby` job red. Arel quotes each name as it builds
  # the join, so the statement is made of identifiers rather than of text.
  def tag_assignments_join(element_class, join_table, element_fk)
    elements = element_class.arel_table
    assignments = Arel::Table.new(join_table)

    Arel::Nodes::InnerJoin
      .new(assignments, Arel::Nodes::On.new(assignments[element_fk].eq(elements[element_class.primary_key])))
      .to_sql
  end

  def join_rows_exist?
    association = self.class.tagged_records_join_association
    reflection = association && self.class.reflect_on_association(association)
    return false unless reflection

    count = self.class.connection.select_value(
      "SELECT COUNT(*) FROM #{reflection.join_table} WHERE #{reflection.foreign_key} = #{id}"
    )
    count.to_i > 0
  end
end
