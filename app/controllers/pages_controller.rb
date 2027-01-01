class PagesController < ApplicationController
  MAP_EVENTS = 40
  SEARCH_RESULTS = 6

  def home
    # An unknown issue in the address falls back to every event.
    @issue = params[:category].presence_in(VolunteerEvent::ISSUES)
    # Only events still taking sign-ups, so the page never overstates.
    # shortcut: the map shows the nearest 40; group points per province when there are more.
    @events = VolunteerEvent.open_for_signup
                            .in_category(@issue)
                            .where.not(province: nil)
                            .with_accepted_count
                            .with_attached_photo
                            .limit(MAP_EVENTS)
                            .to_a

    attended = EventRegistration.attended
    @attended_volunteer_count = attended.distinct.count(:volunteer_id)
    @field_hours = attended.total_hours
  end

  # Results under the search field in the menu, which loads them in a frame.
  def search
    return redirect_to volunteer_events_path(query: params[:query]) unless turbo_frame_request?

    events = VolunteerEvent.upcoming.matching_text(params[:query])
    @total_count = events.count
    @events = events.with_attached_photo.limit(SEARCH_RESULTS)
  end

  def privacy
  end

  def terms
  end

  def photo_credits
  end
end
