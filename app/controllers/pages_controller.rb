class PagesController < ApplicationController
  HOME_EVENTS = 6

  def home
    upcoming = VolunteerEvent.upcoming

    # An unknown issue in the address falls back to every event.
    @issue = params[:category].presence_in(VolunteerEvent::ISSUES)
    @events = upcoming.in_category(@issue)
                      .with_accepted_count
                      .with_attached_photo
                      .includes(organization: :organization_profile)
                      .limit(HOME_EVENTS)

    @issue_counts = upcoming.reorder(nil).group(:category).count
    # Only events still taking registrations, so the page never overstates.
    @open_event_count = upcoming.where("registration_deadline > ?", Time.current).count

    attended = EventRegistration.attended
    @attended_volunteer_count = attended.distinct.count(:volunteer_id)
    @field_hours = attended.total_hours
  end

  def privacy
  end

  def terms
  end

  def photo_credits
  end
end
