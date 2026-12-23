require "test_helper"

class EventChangeNoticeTest < ActionDispatch::IntegrationTest
  def setup
    organization = create_user(role: :organization)
    start = 10.days.from_now.change(hour: 8)
    @event = organization.volunteer_events.create!(
      default_event_attributes(starts_at: start, ends_at: start + 3.hours, registration_deadline: start - 2.days)
    )
    @event.event_registrations.create!(volunteer: create_user, motivation: "Menunggu")
    @event.event_registrations.create!(volunteer: create_user, motivation: "Diterima").transition_to(:accepted)
    @event.event_registrations.create!(volunteer: create_user, motivation: "Batal").transition_to(:cancelled)
    login_as(organization)
    clear_enqueued_jobs
  end

  test "a new time or place is emailed to active volunteers only" do
    assert_enqueued_emails(2) { save_form(starts_at: form_time(@event.starts_at - 1.hour)) }
    assert_enqueued_emails(2) { save_form(location: "Bogor") }
    assert_enqueued_emails(2) { save_form(meeting_point: "Gerbang utama") }

    perform_enqueued_jobs
    assert_match "Gerbang utama", ActionMailer::Base.deliveries.last.text_part.body.to_s
  end

  test "saving the form without moving the event emails nobody" do
    assert_no_enqueued_emails { save_form(title: "Judul baru") }
    assert_equal "Judul baru", @event.reload.title
  end

  test "moving and cancelling at once only sends the cancellation" do
    assert_enqueued_emails(2) { save_form(location: "Bogor", status: "cancelled") }
  end

  private

  # Sends every field, like the real form does.
  def save_form(changes)
    @event.reload
    fields = @event.slice(:title, :description, :category, :location, :capacity, :status)
                   .merge(meeting_point: @event.meeting_point.to_s, what_to_bring: "")
    times = %i[starts_at ends_at registration_deadline].index_with { |name| form_time(@event[name]) }

    patch volunteer_event_url(@event), params: { volunteer_event: fields.merge(times).merge(changes) }
    assert_redirected_to volunteer_event_url(@event)
  end

  def form_time(time)
    time.strftime("%Y-%m-%dT%H:%M")
  end
end
