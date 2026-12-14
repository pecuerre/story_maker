class AddWordTargetToStories < ActiveRecord::Migration[8.1]
  def change
    add_column :stories, :word_target, :integer
  end
end
