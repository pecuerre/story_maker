# A Story-owned custom status label that sits beside a Scene's fixed writing
# status. It is a vocabulary a writer manages for the Story, never a replacement
# for `Scene::STATUSES`: the fixed status still decides what the final-only
# export prints.
class SceneStatusLabel < ApplicationRecord
  include HasSlug
  include SoftDeletable
  include HasDiscussion

  belongs_to :story
  has_many :scenes, dependent: :nullify

  validates :name, presence: true,
    uniqueness: { scope: :story_id, conditions: -> { where(deleted_at: nil) } }
  validates :slug, uniqueness: { scope: :story_id, conditions: -> { where(deleted_at: nil) } }

  # The shared Markdown helpers reach a record's Universe through this method
  # like every other content record's.
  def universe
    story&.universe
  end

  # One grouped query supplies the Scene count badge for every label row without
  # eager loading each label's Scenes.
  def self.scene_counts_by_story(story)
    joins("INNER JOIN scenes ON scenes.scene_status_label_id = scene_status_labels.id")
      .where(story_id: story.id, scenes: { story_id: story.id, deleted_at: nil })
      .group("scene_status_labels.id").count
  end

  private
    # Deleting the vocabulary entry unassigns it from its live Scenes. A label
    # is a classification rather than the Scene's content, so no Scene loses its
    # own fixed status or prose.
    def soft_delete_dependencies
      scenes.with_deleted.where(scene_status_label_id: id).update_all(scene_status_label_id: nil)
    end
end
