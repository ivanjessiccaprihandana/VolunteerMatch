class PagesController < ApplicationController
  AGENDA_DAYS = 14

  def home
    upcoming = VolunteerEvent.upcoming
    with_details = ->(scope) { scope.with_accepted_count.includes(organization: :organization_profile) }

    @upcoming_events = with_details.call(upcoming).limit(6)

    @agenda_days = (Date.current...(Date.current + AGENDA_DAYS)).to_a
    @agenda_events = with_details.call(upcoming)
                                 .where(starts_at: ...(Date.current + AGENDA_DAYS).beginning_of_day)
                                 .limit(60)
                                 .group_by { |event| event.starts_at.to_date }

    @category_counts = upcoming.reorder(nil).group(:category).count
    # Only events still taking registrations, so the hero never overstates.
    @open_event_count = upcoming.where("registration_deadline > ?", Time.current).count
    @verified_organization_count = OrganizationProfile.verified.count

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
