class User < ApplicationRecord
  EMAIL_CONFIRMATION_TTL = 2.days
  PASSWORD_RESET_TTL = 30.minutes

  has_secure_password

  has_one :volunteer_profile, dependent: :destroy
  has_one :organization_profile, dependent: :destroy
  has_many :volunteer_events,
           foreign_key: :organization_id,
           inverse_of: :organization,
           dependent: :destroy
  has_many :event_registrations,
           foreign_key: :volunteer_id,
           inverse_of: :volunteer,
           dependent: :destroy
  has_many :registered_volunteer_events,
           through: :event_registrations,
           source: :volunteer_event

  enum :role, {
    volunteer: 0,
    organization: 1,
    admin: 2
  }

  # Tokens are signed and self-expiring, so nothing is stored in the database.
  # Changing the email invalidates a confirmation link; changing the password
  # invalidates every outstanding reset link.
  generates_token_for :email_confirmation, expires_in: EMAIL_CONFIRMATION_TTL do
    email
  end

  generates_token_for :password_reset, expires_in: PASSWORD_RESET_TTL do
    password_fingerprint
  end

  # Changes whenever the password changes. Stored in the session at login so
  # a new password signs out every other device too.
  def password_fingerprint
    password_salt.last(10)
  end

  normalizes :email, with: ->(email) { email.to_s.strip.downcase }
  normalizes :name, with: ->(name) { name.to_s.squish }

  validates :name, presence: true, length: { maximum: 100 }
  validates :role, presence: true

  validates :email,
            presence: true,
            length: { maximum: 255 },
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :password,
            length: { minimum: 8, maximum: 72 },
            if: -> { password.present? }

  def email_confirmed?
    email_confirmed_at.present?
  end

  def confirm_email!
    update!(email_confirmed_at: Time.current) unless email_confirmed?
  end

  # Organizations may only publish events once an admin verified them.
  def verified_organization?
    organization? && organization_profile&.verified?
  end

  # The name people see: the organization's registered name when it has one.
  def self.awaiting_verification
    organization.left_joins(:organization_profile)
                .where(organization_profiles: { verified: [ false, nil ] })
  end

  def display_name
    organization_profile&.organization_name.presence || name
  end

  # Upcoming events, in any status but cancelled, that still have people
  # waiting on them. Closed and draft events count too: deleting the account
  # would remove them without telling anyone.
  def events_with_active_volunteers
    volunteer_events.where.not(status: :cancelled)
                    .where("starts_at > ?", Time.current)
                    .joins(:event_registrations)
                    .merge(EventRegistration.active)
                    .distinct
  end

  # Nobody may vanish while others still count on them: organizations with
  # active volunteers, or volunteers still signed up for an upcoming event.
  def deletable?
    if organization?
      events_with_active_volunteers.none?
    else
      event_registrations.active
                         .joins(:volunteer_event)
                         .where("volunteer_events.starts_at > ?", Time.current)
                         .none?
    end
  end
end
