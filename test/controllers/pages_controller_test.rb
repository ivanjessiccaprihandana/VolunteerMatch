require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home shows upcoming published events" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai"))

    get root_url

    assert_response :success
    assert_select ".map__pin[data-title=?] a[href=?]", "Bersih Pantai", volunteer_event_path(event)
  end

  test "home opens with one photo, a silent video and a menu of the five causes" do
    get root_url

    assert_select ".hero img.hero__photo[alt=''][srcset]", 1
    assert_select "video[muted][loop][preload=none][poster]", 1
    assert_select "#menu-events figure", 5
    VolunteerEvent::ISSUES.each do |issue|
      assert_select "#menu-events a[href=?]", volunteer_events_path(category: issue)
    end
  end

  test "home narrows events to one issue" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes(title: "Tanam Pohon", category: "Hutan"))
    organization.volunteer_events.create!(default_event_attributes(title: "Lepas Tukik", category: "Satwa"))

    get root_url(category: "Satwa")

    assert_select "turbo-frame#home-events .map__title", 1
    assert_select ".map__title", "Lepas Tukik"
    assert_select ".chip[aria-current=true]", "Wildlife"
  end

  test "home shows every event when the issue is unknown" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes)

    get root_url(category: "ngawur")

    assert_response :success
    assert_select ".map__pin", 1
    assert_select ".chip[aria-current=true]", "All causes"
  end

  test "home without events says so and shows no zero counts" do
    get root_url

    assert_select ".trace__total", 0
    assert_select ".map", 0
    assert_select ".empty-state h3", "No events on the map right now"

    get root_url(category: "Gunung")
    assert_select ".empty-state h3", "No mountains events on the map right now"
  end

  test "event cards show the issue photo, date, place and open places" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Bersih Pantai", capacity: 10))

    get volunteer_events_url

    assert_select ".event-card", 1 do
      assert_select ".photo-frame img[src*=?]", "photos/hutan"
      assert_select "time[datetime=?] .event-card__day", event.starts_at.to_date.iso8601, event.starts_at.day.to_s
      assert_select ".event-card__places strong", "10 spots left"
    end
  end

  test "a closed event says so instead of showing places left" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(capacity: 25))
    event.update_column(:registration_deadline, 1.hour.ago)

    get volunteer_events_url

    assert_select ".event-card__places", /Sign-ups have closed/
    assert_select ".event-card__places", text: /spots left/, count: 0
  end

  test "photo credits page names every photographer and license" do
    get photo_credits_url

    assert_response :success
    assert_select "h1", "Photo credits"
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

  test "pages carry the VolunteerMatch logo and favicon" do
    get root_url

    assert_select "title", /VolunteerMatch/
    assert_select "link[rel=icon][type='image/svg+xml'][href*=?]", "volunteermatch-mark"
    assert_select "header .brand", /VolunteerMatch/
    assert_select "footer svg.logo"
  end

  test "pages offer a skip link and link previews" do
    get root_url

    assert_select "a.skip-link[href='#main']"
    assert_select "main#main"
    assert_select "meta[property='og:title'][content*=?]", "VolunteerMatch"
    assert_select "meta[property='og:image'][content^=?]", "http"
  end

  test "the map only counts events people can still sign up for" do
    organization = create_user(role: :organization)
    2.times { organization.volunteer_events.create!(default_event_attributes) }
    closed = organization.volunteer_events.create!(default_event_attributes)
    closed.update_column(:registration_deadline, 1.hour.ago)

    get root_url

    assert_select ".map__pin", 2
    assert_select ".map__caption h3", "2 events are waiting for you"
  end

  test "privacy and terms pages render" do
    get privacy_url
    assert_response :success
    assert_select "h1", "Privacy policy"

    get terms_url
    assert_response :success
    assert_select "h1", "Terms of use"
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
    assert_no_match "showed up so far", response.body

    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes)
    registration = event.event_registrations.create!(volunteer: create_user, motivation: "Ikut")
    registration.transition_to(:accepted)
    travel_to(event.starts_at + 1.hour) { registration.update!(attended_at: Time.current) }

    get root_url
    assert_match "1 volunteer showed up so far", response.body
  end

  test "events without a province stay off the map but in the list" do
    event = create_user(role: :organization).volunteer_events.create!(default_event_attributes)
    event.update_column(:province, nil)

    get root_url
    assert_select ".map", 0

    get volunteer_events_url
    assert_select ".event-card", 1
  end

  test "map points carry the coordinates of their province" do
    create_user(role: :organization).volunteer_events.create!(default_event_attributes(province: "Bali", capacity: 1))

    get root_url

    assert_select ".map__pin[data-longitude='115.1'][data-latitude='-8.4'][data-detail$=?]", ", 1 spot left"
  end

  test "the menu shows the next event and the number of events per cause" do
    organization = create_user(role: :organization)
    organization.volunteer_events.create!(default_event_attributes(title: "Later", starts_at: 12.days.from_now, ends_at: 13.days.from_now))
    organization.volunteer_events.create!(default_event_attributes(title: "Sooner"))
    organization.volunteer_events.create!(default_event_attributes(title: "Draft", status: :draft))

    get login_url

    assert_select "#menu-events a[href=?] small", volunteer_events_path(category: "Hutan"), "2 upcoming"
    assert_select "#menu-events a[href=?] small", volunteer_events_path(category: "Satwa"), "None yet"
    assert_select "#menu-events figcaption strong", 1
    assert_select "#menu-events figcaption strong", "Sooner"
  end

  test "menu search finds published events by name or place" do
    organization = create_user(role: :organization)
    event = organization.volunteer_events.create!(default_event_attributes(title: "Lepas Tukik", location: "Ubud", province: "Bali"))
    organization.volunteer_events.create!(default_event_attributes(title: "Rahasia Bali", status: :draft))

    get search_url(query: "bali"), headers: { "Turbo-Frame" => "search-results" }
    assert_select "turbo-frame#search-results li", 1
    assert_select "li a[href=?]", volunteer_event_path(event), /Lepas Tukik/

    get search_url(query: "xyz"), headers: { "Turbo-Frame" => "search-results" }
    assert_select "turbo-frame#search-results p", /No matching events/

    get search_url(query: "bali")
    assert_redirected_to volunteer_events_path(query: "bali")
  end
end
