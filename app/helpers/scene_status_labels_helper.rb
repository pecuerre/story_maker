module SceneStatusLabelsHelper
  # The values the label modal prefills for an edit.
  def scene_status_label_fields_json(label)
    { name: label.name }.to_json
  end
end
