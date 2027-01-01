require "test_helper"

class EventRegistrationsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @organization = create_user(
      name: "Organisasi Kegiatan",
      email: "controller-registration-organization@example.com",
      role: :organization
    )
    @other_organization = create_user(
      name: "Organisasi Lain",
      email: "controller-registration-other-org@example.com",
      role: :organization
    )
    @volunteer = create_user(
      name: "Relawan Utama",
      email: "controller-registration-volunteer@example.com",
      role: :volunteer
    )
    @other_volunteer = create_user(
      name: "Relawan Lain",
      email: "controller-registration-other-volunteer@example.com",
      role: :volunteer
    )
    @event = @organization.volunteer_events.create!(event_attributes)
  end

  test "guest must log in before registering" do
    assert_no_difference("EventRegistration.count") do
      post volunteer_event_event_registrations_url(@event), params: {
        event_registration: { motivation: "Saya ingin membantu." }
      }
    end

    assert_redirected_to login_url
  end

  test "volunteer can register for an event" do
    login_as(@volunteer)

    assert_difference("EventRegistration.count", 1) do
      post volunteer_event_event_registrations_url(@event), params: {
        event_registration: {
          motivation: "Saya memiliki pengalaman mengajar anak-anak."
        }
      }
    end

    registration = EventRegistration.order(:created_at).last
    assert_redirected_to volunteer_event_url(@event)
    assert_equal @volunteer, registration.volunteer
    assert registration.pending?
  end

  test "organization cannot register as a volunteer" do
    login_as(@organization)

    assert_no_difference("EventRegistration.count") do
      post volunteer_event_event_registrations_url(@event), params: {
        event_registration: { motivation: "Tidak boleh diterima." }
      }
    end

    assert_redirected_to dashboard_url
  end

  test "volunteer cannot register twice" do
    create_registration(@volunteer)
    login_as(@volunteer)

    assert_no_difference("EventRegistration.count") do
      post volunteer_event_event_registrations_url(@event), params: {
        event_registration: { motivation: "Pendaftaran kedua." }
      }
    end

    assert_redirected_to volunteer_event_url(@event)
  end

  test "event owner can accept and reject registrations" do
    first = create_registration(@volunteer)
    second = create_registration(@other_volunteer)
    login_as(@organization)

    patch accept_volunteer_event_event_registration_url(@event, first)
    assert first.reload.accepted?

    patch reject_volunteer_event_event_registration_url(@event, second)
    assert second.reload.rejected?
  end

  test "another organization cannot manage registrations" do
    registration = create_registration(@volunteer)
    login_as(@other_organization)

    patch accept_volunteer_event_event_registration_url(@event, registration)

    assert_redirected_to volunteer_event_url(@event)
    assert registration.reload.pending?
  end

  test "volunteer can cancel their own registration" do
    registration = create_registration(@volunteer)
    login_as(@volunteer)

    patch cancel_volunteer_event_event_registration_url(@event, registration)

    assert_redirected_to volunteer_event_url(@event)
    assert registration.reload.cancelled?
  end

  test "volunteer cannot cancel another volunteers registration" do
    registration = create_registration(@other_volunteer)
    login_as(@volunteer)

    patch cancel_volunteer_event_event_registration_url(@event, registration)

    assert_redirected_to volunteer_event_url(@event)
    assert registration.reload.pending?
  end

  test "organizer cannot accept applicants of a cancelled event" do
    registration = create_registration(@volunteer)
    @event.update!(status: :cancelled)
    login_as(@organization)
    clear_enqueued_jobs

    assert_no_enqueued_emails do
      patch accept_volunteer_event_event_registration_url(@event, registration)
    end

    assert_redirected_to volunteer_event_url(@event)
    assert registration.reload.pending?
  end

  test "organizer cannot accept applicants once the event started" do
    registration = create_registration(@volunteer)
    login_as(@organization)

    travel_to @event.starts_at + 1.hour do
      patch accept_volunteer_event_event_registration_url(@event, registration)
    end

    assert_redirected_to volunteer_event_url(@event)
    assert registration.reload.pending?
  end

  test "organizer marks an accepted volunteer as present after the event started" do
    registration = create_registration(@volunteer)
    registration.transition_to(:accepted)

    travel_to @event.starts_at + 1.hour do
      login_as(@other_organization)
      patch attendance_volunteer_event_event_registration_url(@event, registration), params: { attended: true }
      assert_nil registration.reload.attended_at, "only the owner may mark attendance"

      login_as(@organization)
      patch attendance_volunteer_event_event_registration_url(@event, registration), params: { attended: true }
      assert registration.reload.attended?

      login_as(@volunteer)
      get dashboard_url
      assert_select "dd", text: "3"
    end
  end

  test "event owner can see the applicants" do
    registration = create_registration(@volunteer)
    login_as(@organization)

    get volunteer_event_url(@event)

    assert_response :success
    assert_select "h2", "Sign-ups"
    assert_select "h3", registration.volunteer.name
    # Contact details stay hidden until the organizer accepts the volunteer.
    assert_select "p", text: /#{registration.volunteer.email}/, count: 0

    registration.update!(status: :accepted)
    get volunteer_event_url(@event)

    assert_select "p", text: /#{registration.volunteer.email}/
  end

  test "volunteer can see registration status on dashboard" do
    registration = create_registration(@volunteer)
    registration.update!(status: :accepted)
    login_as(@volunteer)

    get dashboard_url

    assert_response :success
    assert_select "h2", "Your sign-ups"
    assert_select "a[href=?]", volunteer_event_path(@event), text: @event.title
    assert_select "li", text: /Approved/
  end

  private

  def create_registration(volunteer)
    @event.event_registrations.create!(
      volunteer: volunteer,
      motivation: "Saya ingin memberikan kontribusi terbaik."
    )
  end


  def event_attributes
    {
      title: "Mengajar Bersama",
      description: "Kegiatan mengajar anak-anak selama sehari.",
      category: "Gunung",
      location: "Bandung",
      province: "West Java",
      starts_at: 10.days.from_now.change(usec: 0),
      ends_at: 10.days.from_now.change(usec: 0) + 3.hours,
      registration_deadline: 8.days.from_now.change(usec: 0),
      capacity: 20,
      status: :published
    }
  end
end
