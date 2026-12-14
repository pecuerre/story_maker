class CreateSceneStatusLabels < ActiveRecord::Migration[8.1]
  def change
    create_table :scene_status_labels do |t|
      t.references :story, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :scene_status_labels, [ :story_id, :name ],
      unique: true, where: "deleted_at IS NULL", name: "index_scene_status_labels_on_live_story_and_name"
    add_index :scene_status_labels, [ :story_id, :slug ],
      unique: true, where: "deleted_at IS NULL", name: "index_scene_status_labels_on_live_story_and_slug"
    add_index :scene_status_labels, :deleted_at
  end
end
