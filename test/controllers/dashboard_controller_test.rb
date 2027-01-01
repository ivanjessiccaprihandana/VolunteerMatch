require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  setup do
    @organization = create_user(role: :organization)
    @volunteer = create_user
  end

  test "volunteer sees the nearest event that is still on" do
    cancelled = register("Batal", 3.days.from_now)
    register("Terdekat", 5.days.from_now)
    register("Nanti", 9.days.from_now)
    cancelled.update!(status: :cancelled)

    login_as(@volunteer)
    get dashboard_url

    assert_select ".next-up h2", "Terdekat"
    assert_select ".list-item", 3
  end

  test "volunteer without registrations is pointed to the events" do
    login_as(@volunteer)
    get dashboard_url

    assert_select ".next-up", 0
    assert_select ".empty-state a[href=?]", volunteer_events_path
  end

  test "organization sees how many people wait for an answer on its own events" do
    event = register("Tanam Pohon", 5.days.from_now)
    create_user(role: :organization).volunteer_events.create!(default_event_attributes(title: "Milik Lain"))

    login_as(@organization)
    get dashboard_url

    assert_select ".list-item", 1
    assert_select ".list-item a[href=?]", volunteer_event_path(event)
    assert_select ".list-item strong", "1 sign-up waiting for your answer"
  end

  test "admin sees how many organizations wait for verification" do
    create_user(role: :organization, verified: false)
    waiting = User.awaiting_verification.count

    login_as(create_user(role: :admin))
    get dashboard_url

    assert_operator waiting, :>=, 1
    assert_select "h2", "#{waiting} #{"organization".pluralize(waiting)} waiting for verification"
  end

  private

  def register(title, starts_at)
    event = @organization.volunteer_events.create!(
      default_event_attributes(title: title, starts_at: starts_at, ends_at: starts_at + 2.hours,
                               registration_deadline: starts_at - 1.day)
    )
    event.event_registrations.create!(volunteer: @volunteer, motivation: "Ikut")
    event
  end
end
