class AddPhotoDescriptionToVolunteerEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :volunteer_events, :photo_description, :string
  end
end
