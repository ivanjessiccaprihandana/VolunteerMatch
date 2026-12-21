# Runs every hour. Emails accepted volunteers once, within a day of their
# event: when to come, where to meet and what to bring.
class EventReminderJob < ApplicationJob
  queue_as :default

  def perform
    due = VolunteerEvent.where(status: %i[published closed], reminder_sent_at: nil)
                        .where(starts_at: Time.current..24.hours.from_now)

    due.find_each do |event|
      # Claim the event first, so an overlapping run cannot send it twice.
      claimed = VolunteerEvent.where(id: event.id, reminder_sent_at: nil)
                              .update_all(reminder_sent_at: Time.current)
      next unless claimed == 1

      event.event_registrations.accepted.find_each do |registration|
        RegistrationMailer.with(registration: registration).event_reminder.deliver_later
      end
    end
  end
end
