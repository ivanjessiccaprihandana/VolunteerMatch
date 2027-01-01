require "test_helper"

class Admin::RegistrationsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @organization = create_user(name: "Yayasan Hijau", role: :organization)
    @event = @organization.volunteer_events.create!(default_event_attributes(title: "Tanam Mangrove"))
    @volunteer = create_user(name: "Sari Relawan", email: "sari@example.com")
    @registration = sign_up(@volunteer)
  end

  test "only admins can see who signed up" do
    get "/admin/sign-ups"
    assert_redirected_to login_url

    [ @volunteer, @organization ].each do |user|
      login_as(user)
      get "/admin/sign-ups"
      assert_redirected_to root_url
    end
  end

  test "admin sees the volunteer, the event and the status" do
    login_as_admin
    get "/admin/sign-ups"

    assert_response :success
    assert_select ".list-item", 1
    assert_select ".list-item h3", "Sari Relawan"
    assert_select ".list-item a[href=?]", "mailto:sari@example.com"
    assert_select ".list-item a[href=?]", volunteer_event_path(@event), "Tanam Mangrove"
    assert_select ".list-item", /Yayasan Hijau/
    assert_select ".list-item .badge", "Pending"
  end

  test "admin sees who showed up" do
    @registration.update_columns(status: :accepted, attended_at: Time.current)
    login_as_admin
    get "/admin/sign-ups"

    assert_select ".list-item .badge", "✓ Attended"
  end

  test "admin filters by status and an unknown status shows everyone" do
    sign_up(create_user(name: "Bagas")).update_columns(status: :accepted)
    login_as_admin

    get "/admin/sign-ups", params: { status: "accepted" }
    assert_select ".list-item h3", 1
    assert_select ".list-item h3", "Bagas"

    get "/admin/sign-ups", params: { status: "nope" }
    assert_select ".list-item h3", 2
  end

  test "admin searches by volunteer, email or event" do
    other = @organization.volunteer_events.create!(default_event_attributes(title: "Lepas Tukik"))
    sign_up(create_user(name: "Bagas", email: "bagas@example.com"), other)
    login_as_admin

    { "sari r" => "Sari Relawan", "BAGAS@" => "Bagas", "tukik" => "Bagas" }.each do |query, name|
      get "/admin/sign-ups", params: { query: query }
      assert_select ".list-item h3", 1
      assert_select ".list-item h3", name
    end

    get "/admin/sign-ups", params: { query: "%" }
    assert_select ".list-item", 0
    assert_select ".empty-state h3", "No sign-ups found"
  end

  test "long lists are split into pages that keep the filter" do
    25.times { |i| sign_up(create_user(name: "Relawan #{i}")) }
    login_as_admin

    get "/admin/sign-ups", params: { status: "pending" }
    assert_select ".list-item", 25
    assert_select ".pagination a[rel=next][href=?]", "/admin/sign-ups?page=2&status=pending"

    get "/admin/sign-ups", params: { status: "pending", page: 2 }
    assert_select ".list-item h3", 1
    assert_select ".list-item h3", "Sari Relawan"
  end

  test "the admin menu and dashboard link to the sign-ups" do
    login_as_admin
    get dashboard_url

    assert_select ".nav-links a[href='/admin/sign-ups']", "Sign-ups"
    assert_select "#menu-phone a[href='/admin/sign-ups']", "Sign-ups"
    assert_select "main a[href='/admin/sign-ups']", "See all sign-ups"
  end

  private

  def login_as_admin
    login_as(create_user(name: "Admin", role: :admin))
  end

  def sign_up(volunteer, event = @event)
    event.event_registrations.create!(volunteer: volunteer, motivation: "Ingin membantu")
  end
end
