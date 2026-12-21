class AddFieldDetailsToVolunteerEvents < ActiveRecord::Migration[8.1]
  def change
    add_column :volunteer_events, :meeting_point, :string
    add_column :volunteer_events, :what_to_bring, :text
    add_column :volunteer_events, :reminder_sent_at, :datetime
  end
end
