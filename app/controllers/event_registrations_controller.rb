class EventRegistrationsController < ApplicationController
  before_action :require_login
  before_action :set_event
  before_action :require_volunteer, only: %i[create cancel]
  before_action :require_event_owner, only: %i[accept reject attendance]
  before_action :set_registration, only: %i[accept reject cancel attendance]
  before_action :require_registration_owner, only: :cancel

  def create
    registration = @event.event_registrations.build(registration_params)
    registration.volunteer = current_user

    if registration.save
      redirect_to @event, notice: "Sign-up sent. The organizer will review it."
    else
      redirect_to @event, alert: registration.errors.full_messages.to_sentence
    end
  rescue ActiveRecord::RecordNotUnique
    # Two submits raced past the validation; the unique index caught it.
    redirect_to @event, alert: "You have already signed up for this event."
  end

  def accept
    decide(:accepted, "Volunteer approved.")
  end

  def reject
    decide(:rejected, "Volunteer declined.")
  end

  def cancel
    unless @registration.cancellable?
      redirect_to @event, alert: "This sign-up can't be cancelled."
      return
    end

    update_status(:cancelled, "Sign-up cancelled.")
  end

  # The organizer marks who actually showed up, after the event started.
  def attendance
    attended = ActiveModel::Type::Boolean.new.cast(params[:attended])

    if @registration.update(attended_at: (Time.current if attended))
      redirect_to @event, notice: attended ? "Attendance recorded for #{@registration.volunteer.name}." : "Attendance removed."
    else
      redirect_to @event, alert: @registration.errors.full_messages.to_sentence
    end
  end

  private

  def set_event
    @event = VolunteerEvent.find(params[:volunteer_event_id])
  end

  def set_registration
    @registration = @event.event_registrations.find(params[:id])
  end

  def require_event_owner
    return if @event.organization == current_user

    redirect_to @event, alert: "You can't manage sign-ups for this event."
  end

  def require_registration_owner
    return if @registration.volunteer == current_user

    redirect_to @event, alert: "You can't cancel this sign-up."
  end

  def registration_params
    params.require(:event_registration).permit(:motivation)
  end

  def decide(status, success_message)
    if @event.cancelled? || @event.started?
      redirect_to @event, alert: "This event was cancelled or has already started."
      return
    end

    unless @registration.pending?
      redirect_to @event, alert: "This sign-up has already been handled."
      return
    end

    update_status(status, success_message)
  end

  def update_status(status, success_message)
    if @registration.transition_to(status)
      redirect_to @event, notice: success_message
    else
      redirect_to @event, alert: @registration.errors.full_messages.to_sentence
    end
  end
end
