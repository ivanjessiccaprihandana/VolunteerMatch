require "test_helper"

class EventAttendanceTest < ActiveSupport::TestCase
  def setup
    @organization = create_user(role: :organization)
    # default event: starts in 10 days, lasts 3 hours
    @event = @organization.volunteer_events.create!(default_event_attributes)
    @registration = @event.event_registrations.create!(volunteer: create_user, motivation: "Ikut")
  end

  test "attendance needs an accepted volunteer and a started event" do
    assert_not @registration.update(attended_at: Time.current), "pending"

    @registration.transition_to(:accepted)
    assert_not @registration.update(attended_at: Time.current), "not started yet"

    travel_to @event.starts_at + 1.hour do
      assert @registration.update(attended_at: Time.current)
    end
    assert @registration.attended?
  end

  test "total hours sums the length of attended events" do
    @registration.transition_to(:accepted)
    second = @organization.volunteer_events.create!(
      default_event_attributes(starts_at: 11.days.from_now, ends_at: 11.days.from_now + 90.minutes)
    )
    other = second.event_registrations.create!(volunteer: @registration.volunteer, motivation: "Lagi")
    other.transition_to(:accepted)

    travel_to 12.days.from_now do
      @registration.update!(attended_at: Time.current)
      other.update!(attended_at: Time.current)
    end

    assert_equal 4.5, EventRegistration.attended.total_hours
    assert_equal 0.0, EventRegistration.none.total_hours
  end
end
