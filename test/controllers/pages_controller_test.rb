require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home shows upcoming published events" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai"))

    get root_url

    assert_response :success
    assert_select "a[href=?]", volunteer_event_path(event), text: "Bersih Pantai"
  end

  test "home opens with one photo, a silent video and the five issues" do
    get root_url

    assert_select ".hero img.hero__photo[alt=''][srcset]", 1
    assert_select "video[muted][loop][preload=none][poster]", 1
    assert_select ".scenes .scene", 5
    VolunteerEvent::ISSUES.each do |issue|
      assert_select ".scene a[href=?]", volunteer_events_path(category: issue)
    end
  end

  test "home narrows events to one issue" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes(title: "Tanam Pohon", category: "Hutan"))
    organization.volunteer_events.create!(default_event_attributes(title: "Lepas Tukik", category: "Satwa"))

    get root_url(category: "Satwa")

    assert_select "turbo-frame#home-events .event-card__title", 1
    assert_select ".event-card__title", "Lepas Tukik"
    assert_select ".chip[aria-current=true]", "Satwa"
  end

  test "home shows every event when the issue is unknown" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes)

    get root_url(category: "ngawur")

    assert_response :success
    assert_select ".event-card", 1
    assert_select ".chip[aria-current=true]", "Semua isu"
  end

  test "home without events says so and shows no zero counts" do
    get root_url

    assert_select ".announcement", 0
    assert_select ".trace__total", 0
    assert_select ".event-card", 0
    assert_select ".empty-state h3", /Belum ada kegiatan\s+saat ini/

    get root_url(category: "Gunung")
    assert_select ".empty-state h3", "Belum ada kegiatan gunung saat ini"
  end

  test "event cards show the issue photo, date, place and open places" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai", capacity: 10))

    get volunteer_events_url

    assert_select ".event-card", 1 do
      assert_select ".leaf img[src*=?]", "photos/hutan"
      assert_select "time[datetime=?] .event-card__day", event.starts_at.to_date.iso8601, event.starts_at.day.to_s
      assert_select ".event-card__places strong", "10 tempat tersisa"
    end
  end

  test "a closed event says so instead of showing places left" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(capacity: 25))
    event.update_column(:registration_deadline, 1.hour.ago)

    get root_url

    assert_select ".event-card__places", /Pendaftaran sudah ditutup/
    assert_select ".event-card__places", text: /tempat tersisa/, count: 0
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

  test "pages carry the VolunteerHub logo and favicon" do
    get root_url

    assert_select "title", /VolunteerHub/
    assert_select "link[rel=icon][type='image/svg+xml'][href*=?]", "volunteerhub-mark"
    assert_select "header .brand svg.logo[aria-label=VolunteerHub]"
    assert_select "footer svg.logo"
  end

  test "pages offer a skip link and link previews" do
    get root_url

    assert_select "a.skip-link[href='#main']"
    assert_select "main#main"
    assert_select "meta[property='og:title'][content*=?]", "VolunteerHub"
    assert_select "meta[property='og:image'][content^=?]", "http"
  end

  test "home states real counts instead of slogans" do
    organization = create_user(role: :organization)
    2.times { organization.volunteer_events.create!(default_event_attributes) }
    closed = organization.volunteer_events.create!(default_event_attributes)
    closed.update_column(:registration_deadline, 1.hour.ago)

    get root_url

    assert_select ".announcement", text: /2 aksi lingkungan sedang mencari relawan/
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

  test "home counts volunteers who showed up in the field" do
    get root_url
    assert_no_match "turun langsung", response.body

    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes)
    registration = event.event_registrations.create!(volunteer: create_user, motivation: "Ikut")
    registration.transition_to(:accepted)
    travel_to(event.starts_at + 1.hour) { registration.update!(attended_at: Time.current) }

    get root_url
    assert_match "1 relawan sudah turun langsung ke lapangan", response.body
  end
end
