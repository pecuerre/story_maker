class SceneStatusLabelsController < ApplicationController
  include RequiresJsonMutationFormat
  include DraftMutation

  allow_unauthenticated_access only: %i[ index show ]

  before_action :set_story
  before_action :set_scene_status_label, only: %i[ show update destroy ]
  before_action :require_json_mutation_format, only: %i[ create update destroy ]

  def index
    @scene_status_labels = @story.scene_status_labels.order(:name, :id).to_a
    @scene_counts = SceneStatusLabel.scene_counts_by_story(@story)
  end

  def show
    @scenes = @scene_status_label.scenes.includes(:section).reorder(:position, :id).to_a
    @section_paths = SectionPaths.build(@story.sections.order(:position, :id).to_a)
    @scene_total = @story.scenes.count
  end

  def create
    attributes = scene_status_label_params
    @scene_status_label = @story.scene_status_labels.new(attributes)
    return if remember_draft_create(@scene_status_label, attributes)

    respond_to do |format|
      if @scene_status_label.save
        format.json { render json: scene_status_label_json, status: :created }
      else
        format.json { render json: @scene_status_label.errors, status: :unprocessable_content }
      end
    end
  end

  def update
    attributes = scene_status_label_params
    return if remember_draft_update(@scene_status_label, attributes)

    respond_to do |format|
      if @scene_status_label.update(attributes)
        format.json { render json: scene_status_label_json, status: :ok }
      else
        format.json { render json: @scene_status_label.errors, status: :unprocessable_content }
      end
    end
  end

  def destroy
    return if remember_draft_delete(@scene_status_label)

    @scene_status_label.soft_delete
    head :no_content
  end

  private
    def set_scene_status_label
      @scene_status_label = @story.scene_status_labels.find(params.expect(:id))
    end

    def scene_status_label_params
      params.expect(scene_status_label: [ :name ])
    end

    def scene_status_label_json
      {
        id: @scene_status_label.id,
        name: @scene_status_label.name,
        url: universe_story_scene_status_label_path(story_id: @story, id: @scene_status_label)
      }
    end
end
