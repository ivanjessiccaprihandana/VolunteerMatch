require "application_system_test_case"

# Full journey through the real pages: an organization publishes an event,
# a volunteer signs up, confirms their email, registers, and gets accepted.
class VolunteerJourneyTest < ApplicationSystemTestCase
  test "organization publishes and volunteer gets accepted" do
    organization = create_user(name: "Yayasan Pantai", email: "pantai@example.com", role: :organization)

    # Organization creates an event through the form.
    log_in(organization.email)
    visit new_volunteer_event_path
    start = 14.days.from_now.change(hour: 8, min: 0)
    fill_in "Event name", with: "Bersih Pantai Ancol"
    fill_in "Description", with: "Memungut sampah di sepanjang pantai."
    select "Coast and sea", from: "Cause"
    select "Jakarta", from: "Province"
    fill_in "City or place", with: "Jakarta Utara"
    fill_in "Start time", with: start.strftime("%Y-%m-%dT%H:%M")
    fill_in "End time", with: (start + 4.hours).strftime("%Y-%m-%dT%H:%M")
    fill_in "Sign-up deadline", with: (start - 2.days).strftime("%Y-%m-%dT%H:%M")
    fill_in "Volunteer spots", with: "10"
    select "Published", from: "Status"
    click_button "Create event"
    assert_text "Event created."
    log_out

    # Volunteer signs up and must confirm their email first.
    visit new_user_path
    fill_in "Full name", with: "Sari Relawan"
    fill_in "Email", with: "sari@example.com"
    fill_in "Password", with: "password123"
    fill_in "Confirm password", with: "password123"
    click_on "Create account"
    assert_text "confirmation link"

    log_in("sari@example.com")
    assert_text "isn't confirmed yet"

    volunteer = User.find_by!(email: "sari@example.com")
    visit email_confirmation_path(token: volunteer.generate_token_for(:email_confirmation))
    assert_text "Email confirmed"

    # Volunteer finds the event and registers.
    log_in("sari@example.com")
    visit volunteer_events_path
    fill_in "Search events", with: "pantai"
    click_on "Apply filters"
    click_on "Bersih Pantai Ancol"
    fill_in "Why do you want to join?", with: "Saya ingin pantai bersih."
    click_on "Sign up as a volunteer"
    assert_text "Sign-up sent."
    assert_text "Pending"
    log_out

    # Organization accepts; the volunteer's contact details become visible.
    log_in(organization.email)
    visit volunteer_event_path(VolunteerEvent.find_by!(title: "Bersih Pantai Ancol"))
    assert_no_text "sari@example.com"
    click_on "Approve"
    assert_text "Volunteer approved."
    assert_text "sari@example.com"
  end

  private

  def log_in(email)
    visit login_path
    fill_in "Email", with: email
    fill_in "Password", with: TestDataHelpers::PASSWORD
    click_button "Log in"
  end

  def log_out
    within(".nav-links") { click_on "Log out" }
  end
end
