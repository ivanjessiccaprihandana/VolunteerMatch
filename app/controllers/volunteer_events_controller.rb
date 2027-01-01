class VolunteerEventsController < ApplicationController
  before_action :require_login, except: %i[index show]
  before_action :require_organization, only: %i[new create edit update destroy]
  before_action :set_visible_event, only: :show
  before_action :set_owned_event, only: %i[edit update destroy]

  def index
    @filter_date = parsed_filter_date
    events = VolunteerEvent.upcoming
                           .matching_text(params[:query])
                           .in_category(params[:category])
                           .in_location(params[:location])
                           .starting_on(@filter_date)

    @total_count = events.count
    @page = params[:page].to_i.clamp(1, 10_000)
    @total_pages = [ (@total_count / VolunteerEvent::PER_PAGE.to_f).ceil, 1 ].max
    @events = events.with_accepted_count.with_attached_photo.includes(organization: :organization_profile).page(@page)
  end

  def show
    if logged_in? && current_user.volunteer?
      # The newest registration wins, so a volunteer who cancelled and
      # registered again sees the current one.
      @event_registration = @event.event_registrations
                                  .where(volunteer: current_user)
                                  .order(created_at: :desc)
                                  .first
      @event_registration = @event.event_registrations.build if @event_registration.nil? || @event_registration.cancelled?
    elsif logged_in? && @event.organization == current_user
      @event_registrations = @event.event_registrations
                                   .includes(volunteer: :volunteer_profile)
                                   .order(created_at: :asc)
    end
  end

  def new
    @event = current_user.volunteer_events.build(status: :draft)
  end

  def create
    @event = current_user.volunteer_events.build(event_params)

    if @event.save
      redirect_to @event, notice: "Event created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      @event.photo.purge_later if params[:remove_photo] == "1" && !event_params.key?(:photo)
      notice =
        if @event.saved_change_to_status?(to: "cancelled")
          "Event cancelled. Everyone who signed up will be told by email."
        else
          "Event updated."
        end
      redirect_to @event, notice: notice
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless @event.deletable?
      redirect_to @event,
                  alert: "An event people have signed up for can't be deleted. Change its status to Cancelled so volunteers are told."
      return
    end

    @event.destroy!
    redirect_to volunteer_events_path, notice: "Event deleted."
  end

  private

  def parsed_filter_date
    return if params[:date].blank?

    Date.iso8601(params[:date])
  rescue Date::Error
    nil
  end

  def set_visible_event
    @event = VolunteerEvent.find(params[:id])
    return unless @event.draft?
    return if logged_in? && @event.organization == current_user

    redirect_to volunteer_events_path, alert: "This event isn't available."
  end

  def set_owned_event
    @event = current_user.volunteer_events.find(params[:id])
  end

  def event_params
    permitted = params.require(:volunteer_event).permit(
      :title,
      :description,
      :category,
      :location,
      :province,
      :meeting_point,
      :what_to_bring,
      :starts_at,
      :ends_at,
      :registration_deadline,
      :capacity,
      :status,
      :photo,
      :photo_description
    )
    # Only real files: a text value could attach another organization's photo.
    permitted.delete(:photo) unless permitted[:photo].is_a?(ActionDispatch::Http::UploadedFile)
    permitted
  end
end
