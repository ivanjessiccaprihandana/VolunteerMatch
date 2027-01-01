class RegistrationMailer < ApplicationMailer
  before_action :set_registration

  # To the organization: a volunteer applied.
  def new_registration
    mail to: @event.organization.email,
         subject: "New sign-up: #{@event.title}"
  end

  # To the volunteer: accepted or rejected.
  def status_changed
    mail to: @volunteer.email,
         subject: "Your sign-up: #{@event.title}"
  end

  # To the organization: a volunteer withdrew.
  def volunteer_cancelled
    mail to: @event.organization.email,
         subject: "Volunteer cancelled: #{@event.title}"
  end

  # To the volunteer: the organization cancelled the event.
  def event_cancelled
    mail to: @volunteer.email,
         subject: "Event cancelled: #{@event.title}"
  end

  # To the volunteer: the event moved to another time or place.
  def event_changed
    mail to: @volunteer.email,
         subject: "New time or place: #{@event.title}"
  end

  # To the volunteer: the event is within a day.
  def event_reminder
    mail to: @volunteer.email,
         subject: "Event reminder: #{@event.title}"
  end

  private

  def set_registration
    @registration = params[:registration]
    @event = @registration.volunteer_event
    @volunteer = @registration.volunteer
    @event_url = volunteer_event_url(@event)
  end
end
