# A Scene is one narrative unit inside a Story. Stories own the ordered scene
# sequence; universe-level world records stay shared and are linked to a scene
# in later slices. The sequence is flat: `position` expresses narrative order,
# not in-world chronology, and is maintained by PositionedResourceOrder.
class Scene < ApplicationRecord
  # The one fixed writing-state vocabulary. A Scene is not a manuscript state
  # machine: these are author-chosen labels, and the export may narrow to final
  # ones without changing the Scene sequence. `status` stores the value, so a
  # label is never translated into the database.
  STATUSES = %w[ draft revised final ].freeze
  DEFAULT_STATUS = "draft"
  FINAL_STATUS = "final"

  include HasManyTags
  include HasSlug
  include HasPhoto
  include SoftDeletable
  include OrderedSequence
  include InvalidatesMenuCounts
  include Searchable
  include HasDiscussion

  searchable kind: "scene", title: :name, body: :description, route: "scene", scope: :story
  soft_deletes :scene_elements, :scene_characters, :scene_items, :scene_locations, :scene_events
  invalidates_menu_counts_for :story, cache_scope: Story::SCENE_MENU_COUNT_SCOPE
  # The Story's one flat sequence. `ScenesController` maintains it through
  # `PositionedResourceOrder`; this is what keeps a direct destroy, soft delete, or
  # restore from leaving a hole in it.
  ordered_sequence_within :story
  # A rename changes this scene's slug. Its own document is rewritten by the save
  # itself, but an Element's hit opens its Scene, so every Element below it stores
  # that slug too and needs the repair.
  after_update_commit :queue_search_reindex, if: :saved_change_to_slug?

  belongs_to :story
  has_many_tags :scene_tag, scope: :story_id
  # Elements, explicit presence links, and Event links belong to this Scene.
  # Deleting a Scene removes them, and a shared universe record it referred to
  # always survives.
  has_many :scene_elements, dependent: :destroy
  has_many :scene_characters, dependent: :destroy
  has_many :scene_items, dependent: :destroy
  has_many :scene_locations, dependent: :destroy
  # The Events this Scene depicts. The link is its own record because a Scene may
  # depict several Events, each with the author's free-text role and an order that
  # is independent of the Scene's narrative position.
  has_many :scene_events, dependent: :destroy
  # The Events in the Scene's own link order. A consumer that needs the role as
  # well reads `scene_events`; this association is the convenient Event list.
  has_many :events, -> { order("scene_events.position") }, through: :scene_events, source: :event
  has_many :scene_tropes, dependent: :destroy
  # The Tropes tab edits one assignment per request. The nested writer remains
  # only so a Scene change remembered before that tab existed can still be
  # applied: an older draft carries `scene_tropes_attributes` in its payload, and
  # the applier writes it through this same model validation.
  accepts_nested_attributes_for :scene_tropes, allow_destroy: true,
    reject_if: ->(attributes) { attributes["id"].blank? && !ActiveModel::Type::Boolean.new.cast(attributes["selected"]) }
  before_validation :mark_unselected_scene_tropes_for_destruction
  # A Scene can contribute to several story-level through-lines. These are an
  # independent grouping axis from its optional Section and narrative position.
  has_and_belongs_to_many :plots,
    ->(scene) { where(story_id: scene.story_id) },
    join_table: :plots_scenes,
    foreign_key: :scene_id,
    association_foreign_key: :plot_id
  # Section is optional organizational grouping only. A nested Section also
  # places the Scene inside that Section's ancestor path; it is not a second
  # stored membership, and it never changes the narrative position.
  belongs_to :section, optional: true
  # An optional Story-scoped custom status label beside the fixed writing status.
  belongs_to :scene_status_label, optional: true
  # The one character whose perspective presents this scene, separate from who
  # takes part in it and from its linked events. Same universe as the story only.
  belongs_to :pov_character, class_name: "Character", optional: true

  validates :name, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :archived, inclusion: { in: [ true, false ] }
  validate :optional_references_exist
  validate :scene_status_label_belongs_to_story
  validate :pov_character_belongs_to_scene_universe
  validate :section_belongs_to_story
  validate :datetime_is_a_valid_point
  validate :scene_tag_assignments_are_valid
  validate :plot_assignments_are_valid
  validate :event_assignments_are_valid
  # The form's Event field and its create-an-Event checkbox are one decision,
  # written after the Scene itself so a new Scene has an id to link from. A
  # draft-based universe remembers the same payload and the applier builds the
  # Scene through this model, so the callback runs there too.
  after_save :sync_assigned_events, if: -> { @requested_event_ids || create_event? }

  # Active Record's generated collection-id writer raises when an optional tag id
  # is unknown. Scene Details accepts optional tag assignments, so turn that
  # input into ordinary validation errors instead of a global 404/500. Existing
  # ids outside this Story are reported with the same shared-scope message as
  # the HasManyTags validation; duplicate ids are rejected before the database
  # uniqueness index can turn them into a driver error.
  def scene_tag_ids=(ids)
    submitted_ids = Array(ids).filter_map { |id| id.respond_to?(:id) ? id.id : id }
      .compact_blank.map(&:to_s)
    # A form offers only taggable tags, so a grouping tag the Scene already
    # carries is absent from the submitted list. Preserve it server-side rather
    # than letting the collection writer replace the whole assignment.
    preserved_ids = persisted? ? scene_tags.reject(&:taggable?).map { |tag| tag.id.to_s } : []
    requested_ids = (submitted_ids + (preserved_ids - submitted_ids)).uniq
    normalized_ids = submitted_ids.uniq
    existing_ids = SceneTag.where(id: requested_ids).pluck(:id).map(&:to_s)
    scope_story_id = story_id || story&.id
    scoped_ids = if scope_story_id.present?
      SceneTag.where(id: requested_ids, story_id: scope_story_id).pluck(:id).map(&:to_s)
    else
      # An association-built record may receive its Story immediately after
      # mass assignment. Defer the cross-scope check to HasManyTags once that
      # owner is known instead of treating every existing tag as foreign here.
      existing_ids
    end

    @scene_tag_assignment_errors = []
    @scene_tag_assignment_errors << I18n.t("scenes.errors.must_exist") if (requested_ids - existing_ids).any?
    @scene_tag_assignment_errors << I18n.t("scenes.errors.must_belong_to_story") if (existing_ids - scoped_ids).any?
    @scene_tag_assignment_errors << I18n.t("scenes.errors.must_be_unique") if normalized_ids.length != submitted_ids.length

    self.scene_tags = SceneTag.where(id: scoped_ids).to_a
  end

  # Model boundary for Scene form and development-manifest assignments. Unknown,
  # cross-story, and duplicate values are ordinary field errors rather than
  # foreign-key or unique-index exceptions.
  def plot_ids=(ids)
    requested_ids = Array(ids).filter_map { |id| id.respond_to?(:id) ? id.id : id }
      .compact_blank.map(&:to_s)
    unique_ids = requested_ids.uniq
    existing = Plot.where(id: requested_ids).to_a
    existing_ids = existing.map { |plot| plot.id.to_s }
    scope_story_id = story_id || story&.id
    scoped = scope_story_id.present? ? existing.select { |plot| plot.story_id == scope_story_id } : []
    scoped_ids = scoped.map { |plot| plot.id.to_s }

    @plot_assignment_errors = []
    @plot_assignment_errors << I18n.t("scenes.errors.must_exist") if (requested_ids - existing_ids).any?
    @plot_assignment_errors << I18n.t("scenes.errors.plot_must_belong_to_story") if (existing_ids - scoped_ids).any?
    @plot_assignment_errors << I18n.t("scenes.errors.must_be_unique") if unique_ids.length != requested_ids.length

    association(:plots).writer(scoped)
  end

  def plots=(records)
    self.plot_ids = Array(records).map(&:id)
  end

  # The form's searchable Event field. It is a plain setter rather than the
  # through association's generated writer because the link rows carry their own
  # order and the Events tab's role, and a removed link must be soft-deleted like
  # every other Scene-owned record. The requested ids are reconciled after save;
  # until then `event_ids` answers what the form submitted so a refused save
  # re-renders with the author's choices still selected.
  def event_ids=(ids)
    requested_ids = Array(ids).filter_map { |id| id.respond_to?(:id) ? id.id : id }
      .compact_blank.map(&:to_s)
    unique_ids = requested_ids.uniq
    existing = Event.where(id: requested_ids).to_a
    existing_ids = existing.map { |event| event.id.to_s }

    @event_assignment_errors = []
    @event_assignment_errors << I18n.t("scenes.errors.must_exist") if (requested_ids - existing_ids).any?
    @event_assignment_errors << I18n.t("scenes.errors.must_be_unique") if unique_ids.length != requested_ids.length

    # A collection build assigns the submitted attributes before it sets the
    # owning Story, so the same-Universe check cannot run here; the validation
    # below reads the Story once it is known.
    @requested_event_ids = existing.map(&:id)
    @event_ids_for_form = existing.map(&:id)
  end

  def event_ids
    @event_ids_for_form || super
  end

  # The form's create-only checkbox. It is a virtual attribute so the same
  # payload works in a direct universe and in a remembered draft, where the
  # applier builds the Scene through this model.
  attr_writer :create_event

  def create_event?
    ActiveModel::Type::Boolean.new.cast(@create_event)
  end

  def universe
    story&.universe
  end

  private
    # Creates an Event named after this Scene when the create form asked for
    # one, then reconciles every requested link. A blank Event field removes the
    # Scene's links; it never removes the Events themselves.
    def sync_assigned_events
      created_event = create_event_from_scene if previously_new_record? && create_event?
      requested = @requested_event_ids

      return if requested.nil? && created_event.nil?

      requested = (requested || scene_events.map(&:event_id))
      requested = requested + [ created_event.id ] if created_event

      reconcile_scene_events(requested)
    end

    def create_event_from_scene
      Event.create!(universe: story.universe, title: name, start_datetime: datetime)
    end

    def reconcile_scene_events(requested_ids)
      live = scene_events.reload.to_a
      requested_ids = Event.where(id: requested_ids.uniq, universe_id: story.universe_id).pluck(:id)

      live.each do |link|
        link.soft_delete unless requested_ids.include?(link.event_id)
      end

      remaining = scene_events.reload.to_a
      existing_ids = remaining.map(&:event_id)
      next_position = (remaining.map(&:position).max || -1) + 1

      (requested_ids - existing_ids).each do |event_id|
        SceneEvent.create!(scene: self, event_id: event_id, position: next_position)
        next_position += 1
      end
    end

    def mark_unselected_scene_tropes_for_destruction
      scene_tropes.each do |assignment|
        assignment.mark_for_destruction if assignment.persisted? && !assignment.selected
      end
    end

    def scene_tag_assignments_are_valid
      Array(@scene_tag_assignment_errors).each do |message|
        errors.add(:scene_tags, message)
      end
    end

    def plot_assignments_are_valid
      Array(@plot_assignment_errors).each { |message| errors.add(:plots, message) }
    end

    def event_assignments_are_valid
      Array(@event_assignment_errors).each { |message| errors.add(:events, message) }
      return if story.nil? || @requested_event_ids.blank?

      foreign = Event.where(id: @requested_event_ids).where.not(universe_id: story.universe_id)
      errors.add(:events, I18n.t("scenes.errors.must_belong_to_universe")) if foreign.exists?
    end

    # Shared scopes are application-level rules: a real foreign key cannot prove
    # that a Section belongs to this Scene's Story.
    #
    # Every `errors.add` below resolves its message through `I18n.t` rather than
    # holding an English literal, for the reason `Event` does: the message is read
    # by the Scene editor's error summary, and a literal would render English on a
    # page whose chrome is in the reader's language. Each message starts lowercase
    # because it is the tail of `errors.format` ("%{attribute} %{message}").
    def section_belongs_to_story
      return if section.nil? || story.nil?
      return if section.story_id == story_id

      errors.add(:section, I18n.t("scenes.errors.must_belong_to_story"))
    end

    # An unknown optional ID would otherwise raise a foreign-key exception (a
    # 500) instead of rendering a field error. A Scene's Event links are their own
    # records, so each one proves its Event exists and shares this Universe.
    def optional_references_exist
      errors.add(:section, I18n.t("scenes.errors.must_exist")) if section_id.present? && section.nil?
      errors.add(:pov_character, I18n.t("scenes.errors.must_exist")) if pov_character_id.present? && pov_character.nil?
      if scene_status_label_id.present? && SceneStatusLabel.with_deleted.where(id: scene_status_label_id).none?
        errors.add(:scene_status_label, I18n.t("scenes.errors.must_exist"))
      end
    end

    def scene_status_label_belongs_to_story
      return if scene_status_label.nil? || story.nil?
      return if scene_status_label.story_id == story_id

      errors.add(:scene_status_label, I18n.t("scenes.errors.label_must_belong_to_story"))
    end

    def pov_character_belongs_to_scene_universe
      return if pov_character.nil? || story.nil?
      return if pov_character.universe_id == story.universe_id

      errors.add(:pov_character, I18n.t("scenes.errors.must_belong_to_universe"))
    end

    # Active Record casts an unparseable datetime to nil, which would silently
    # discard the author's input. Reject it as an ordinary validation error so
    # the value is never dropped without an explanation.
    def datetime_is_a_valid_point
      return unless new_record? || will_save_change_to_datetime?

      submitted = read_attribute_before_type_cast(:datetime)
      return if submitted.blank? || datetime.present?

      errors.add(:datetime, I18n.t("scenes.errors.invalid_datetime"))
    end

    def queue_search_reindex
      Search::ReindexSceneJob.perform_later(id)
    end
end
