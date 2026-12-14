class AddArchiveAndStatusLabelToScenes < ActiveRecord::Migration[8.1]
  def change
    add_column :scenes, :archived, :boolean, default: false, null: false
    add_reference :scenes, :scene_status_label, null: true, foreign_key: true
    add_index :scenes, [ :story_id, :archived ]
  end
end
