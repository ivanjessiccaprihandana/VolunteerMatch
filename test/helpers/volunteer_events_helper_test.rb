require "test_helper"

class VolunteerEventsHelperTest < ActionView::TestCase
  setup do
    @organization = create_user(role: :organization)
    @event = @organization.volunteer_events.create!(default_event_attributes(capacity: 4))
  end

  test "calendar leaf shows the Indonesian month, day and weekday" do
    sunday = Time.zone.local(2027, 1, 3, 8, 0)

    render plain: calendar_leaf(sunday)

    assert_select "time.calendar-leaf.calendar-leaf--sunday[datetime=?]", sunday.iso8601
    assert_select ".calendar-leaf__month", "Jan 2027"
    assert_select ".calendar-leaf__day", "3"
    assert_select ".calendar-leaf__weekday", "Minggu"
  end

  test "weekdays are not marked as Sunday" do
    render plain: calendar_leaf(Time.zone.local(2027, 1, 4, 8, 0))

    assert_select ".calendar-leaf--sunday", 0
    assert_select ".calendar-leaf__weekday", "Senin"
  end

  test "slot meter shows remaining places" do
    accept_volunteers(1)

    render plain: slot_meter(@event.reload)

    assert_select ".slot-meter__fill--25"
    assert_select ".slot-meter__text", "3 dari 4 tempat masih tersedia"
  end

  test "slot meter shows a full event" do
    accept_volunteers(4)

    render plain: slot_meter(@event.reload)

    assert_select ".slot-meter--full .slot-meter__fill--100"
    assert_select ".slot-meter__text", "Kuota relawan penuh"
  end

  test "a partly filled event never shows an empty bar" do
    @event.update!(capacity: 100)
    accept_volunteers(1)

    render plain: slot_meter(@event.reload)

    assert_select ".slot-meter__fill--5"
  end

  test "deadline note says until when people can register" do
    travel_to Time.zone.local(2027, 1, 10, 9, 0) do
      @event.registration_deadline = Time.zone.local(2027, 1, 12, 8, 0)
      assert_equal "Daftar sampai 12 Jan", registration_deadline_note(@event)

      @event.registration_deadline = Time.zone.local(2027, 1, 10, 20, 0)
      assert_equal "Pendaftaran ditutup hari ini", registration_deadline_note(@event)

      @event.registration_deadline = Time.zone.local(2027, 1, 9, 20, 0)
      assert_equal "Pendaftaran sudah ditutup", registration_deadline_note(@event)
    end
  end

  private

  def accept_volunteers(count)
    count.times do
      @event.event_registrations.create!(volunteer: create_user, motivation: "Ikut")
            .transition_to(:accepted)
    end
  end
end
