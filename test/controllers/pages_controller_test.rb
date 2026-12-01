require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home shows upcoming published events" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai"))

    get root_url

    assert_response :success
    assert_select "a[href=?]", volunteer_event_path(event), text: "Bersih Pantai"
  end

  test "home opens with a credited photo and a search that leads to the event list" do
    get root_url

    assert_select ".hero-photo img.hero-photo__image[alt='']"
    assert_select ".hero-photo__credit a[href=?]", photo_credits_path, text: /ERWINSALEH/
    assert_select "form.hero-search[action=?][method=get]", volunteer_events_path do
      assert_select "input[name=query]"
      assert_select "input[name=location]"
    end
  end

  test "event cards show the category photo, date, place and open places" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai", capacity: 10))

    get root_url

    assert_select "#agenda-panel-all .event-card", 1 do
      assert_select ".event-card__media img[src*=?]", "photos/lingkungan"
      assert_select ".event-card__category", text: "Lingkungan"
      assert_select ".event-card__meta li", 2
      assert_select ".slot-meter__text", "10 dari 10 tempat masih tersedia"
    end
  end

  test "home agenda starts on all events and offers one tab per busy day" do
    organization = create_user(role: :organization)
    soon = 3.days.from_now.change(hour: 8)
    later = 9.days.from_now.change(hour: 8)
    organization.volunteer_events.create!(
      default_event_attributes(title: "Kelas Membaca", starts_at: soon, ends_at: soon + 2.hours,
                               registration_deadline: soon - 1.day)
    )
    organization.volunteer_events.create!(
      default_event_attributes(title: "Tanam Pohon", starts_at: later, ends_at: later + 2.hours,
                               registration_deadline: later - 1.day)
    )
    organization.volunteer_events.create!(default_event_attributes(title: "Terlalu Jauh",
                                                                   starts_at: 30.days.from_now,
                                                                   ends_at: 30.days.from_now + 2.hours,
                                                                   registration_deadline: 28.days.from_now))

    get root_url

    assert_select ".agenda-day:not(.agenda-day--all)", PagesController::AGENDA_DAYS
    assert_select "[role=tab]", 3
    assert_select "[role=tab][aria-selected=true]#agenda-tab-all"
    assert_select "[role=tab][href=?]", volunteer_events_path(date: soon.to_date.iso8601)
    assert_select "#agenda-panel-all:not([hidden])" do
      assert_select "a", text: "Kelas Membaca"
      assert_select "a", text: "Tanam Pohon"
    end
    assert_select "[role=tabpanel][hidden]", 2
    assert_select "[role=tabpanel] a", text: "Terlalu Jauh", count: 0
  end

  test "home shows every category tile with its event count" do
    organization = create_user(role: :organization)
    2.times { organization.volunteer_events.create!(default_event_attributes(category: "Lingkungan")) }
    organization.volunteer_events.create!(default_event_attributes(category: "Kesehatan"))

    get root_url

    assert_select ".category-tile", VolunteerEvent::CATEGORIES.size
    assert_select ".category-tile[href=?]", volunteer_events_path(category: "Lingkungan"), text: /2 kegiatan/
    assert_select ".category-tile[href=?]", volunteer_events_path(category: "Pendidikan"), text: /Belum ada kegiatan/
  end

  test "photo credits page names every photographer and license" do
    get photo_credits_url

    assert_response :success
    assert_select "h1", "Kredit foto"
    assert_select ".credit-list li", MediaHelper::PHOTO_CREDITS.size
    MediaHelper::PHOTO_CREDITS.each_value do |credit|
      assert_select ".credit-list a[href=?]", credit["source_url"]
      assert_select ".credit-list", text: /#{Regexp.escape(credit["author"])}/
    end
  end

  test "organization sign-up link preselects the organization account type" do
    get new_user_url(role: "organization")

    assert_select "select[name=?] option[selected][value=?]", "user[role]", "organization"
  end

  test "privacy and terms pages render" do
    get privacy_url
    assert_response :success
    assert_select "h1", "Kebijakan Privasi"

    get terms_url
    assert_response :success
    assert_select "h1", "Syarat Penggunaan"
  end

  test "health check responds" do
    get rails_health_check_url

    assert_response :success
  end

  test "pages send a content security policy" do
    get root_url

    assert_match "default-src 'self'", response.headers["Content-Security-Policy"]
  end
end
