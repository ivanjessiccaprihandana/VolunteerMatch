class DashboardController < ApplicationController
  before_action :require_login

  def show
    return unless current_user.volunteer?

    @event_registrations = current_user.event_registrations
                                       .includes(:volunteer_event)
                                       .order(created_at: :desc)
    attended = current_user.event_registrations.attended
    @attended_count = attended.count
    @contribution_hours = attended.total_hours
  end
end
