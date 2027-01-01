module Admin
  # Admins review organization accounts and verify the genuine ones.
  # Only verified organizations can publish events.
  class OrganizationsController < BaseController
    FILTERS = %w[pending verified all].freeze

    def index
      @filter = params[:filter].presence_in(FILTERS) || "pending"

      organizations = User.organization
                          .includes(:organization_profile)
                          .left_joins(:organization_profile)
                          .order(created_at: :desc)

      @organizations =
        case @filter
        when "pending" then organizations.merge(User.awaiting_verification)
        when "verified" then organizations.where(organization_profiles: { verified: true })
        else organizations
        end
    end

    def update
      organization = User.organization.find(params[:id])
      profile = organization.organization_profile

      if profile.nil?
        redirect_to admin_organizations_path,
                    alert: "#{organization.name} hasn't completed its organization profile yet."
        return
      end

      verified = ActiveModel::Type::Boolean.new.cast(params[:verified])
      profile.update!(verified: verified)

      message =
        if verified
          "#{profile.organization_name} is now verified."
        else
          "#{profile.organization_name} is no longer verified."
        end
      redirect_to admin_organizations_path(filter: params[:filter].presence_in(FILTERS)), notice: message
    end
  end
end
