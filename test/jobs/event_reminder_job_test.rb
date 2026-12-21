require "test_helper"

class EventReminderJobTest < ActiveJob::TestCase
  def setup
    @organization = create_user(role: :organization)
    @event = @organization.volunteer_events.create!(default_event_attributes(what_to_bring: "Sarung tangan"))
    @accepted = @event.event_registrations.create!(volunteer: create_user, motivation: "Ikut")
    @accepted.transition_to(:accepted)
    @event.event_registrations.create!(volunteer: create_user, motivation: "Masih menunggu")
    clear_enqueued_jobs
  end

  test "reminds accepted volunteers once, within a day of the event" do
    travel_to @event.starts_at - 2.days do
      assert_no_enqueued_emails { EventReminderJob.perform_now }
    end

    travel_to @event.starts_at - 20.hours do
      assert_enqueued_emails(1) { EventReminderJob.perform_now }
      assert_no_enqueued_emails { EventReminderJob.perform_now }
    end
  end

  test "a new date earns a new reminder" do
    @event.update_column(:reminder_sent_at, Time.current)
    @event.update!(starts_at: @event.starts_at + 1.day, ends_at: @event.ends_at + 1.day)

    assert_nil @event.reload.reminder_sent_at
  end

  test "reminder email says what to bring" do
    mail = RegistrationMailer.with(registration: @accepted).event_reminder

    assert_equal [ @accepted.volunteer.email ], mail.to
    assert_match "Sarung tangan", mail.text_part.body.to_s
  end
end
