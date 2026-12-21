class AddAttendedAtToEventRegistrations < ActiveRecord::Migration[8.1]
  def change
    add_column :event_registrations, :attended_at, :datetime
  end
end
