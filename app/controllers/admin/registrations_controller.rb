module Admin
  # Lets admins see who signed up for which event. Read only: deciding about
  # sign-ups stays with the organization.
  class RegistrationsController < BaseController
    PER_PAGE = 25

    def index
      @status = params[:status].presence_in(EventRegistration.statuses.keys)
      registrations = EventRegistration.matching_text(params[:query])
      registrations = registrations.where(status: @status) if @status

      @total_count = registrations.count
      @total_pages = [ (@total_count / PER_PAGE.to_f).ceil, 1 ].max
      @page = params[:page].to_i.clamp(1, @total_pages)
      @registrations = registrations.includes(:volunteer, volunteer_event: { organization: :organization_profile })
                                    .order(created_at: :desc, id: :desc)
                                    .limit(PER_PAGE)
                                    .offset((@page - 1) * PER_PAGE)
    end
  end
end
