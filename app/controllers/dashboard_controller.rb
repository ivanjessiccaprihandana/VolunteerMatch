class DashboardController < ApplicationController
  before_action :require_login

  def show
    if current_user.volunteer?
      load_volunteer
    elsif current_user.organization?
      load_organization
    else
      @pending_organization_count = User.awaiting_verification.count
    end
  end

  private

  def load_volunteer
    registrations = current_user.event_registrations
    @event_registrations = registrations.includes(:volunteer_event).order(created_at: :desc)
    # Still cancellable means active, not cancelled by the organizer and not started.
    @next_registration = @event_registrations.select(&:cancellable?)
                                             .min_by { |registration| registration.volunteer_event.starts_at }

    attended = registrations.attended
    @attended_count = attended.count
    @contribution_hours = attended.total_hours
  end

  def load_organization
    @owned_events = current_user.volunteer_events.order(starts_at: :desc).limit(50)
    @pending_counts = EventRegistration.pending
                                       .where(volunteer_event_id: @owned_events.map(&:id))
                                       .group(:volunteer_event_id)
                                       .count
  end
end
