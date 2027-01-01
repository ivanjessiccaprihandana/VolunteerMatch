class VolunteerEvent < ApplicationRecord
  # The environmental issues an organization can pick. Older events keep the
  # category they were saved with (Lingkungan, Pendidikan and so on).
  ISSUES = [ "Gunung", "Pantai dan laut", "Hutan", "Satwa", "Sampah" ].freeze
  # Province name => [longitude, latitude] of its point on the home page map.
  PROVINCES = YAML.load_file(Rails.root.join("config/provinces.yml")).freeze
  PER_PAGE = 12
  PHOTO_TYPES = %w[image/jpeg image/png image/webp].freeze
  PHOTO_MAX_BYTES = 2.megabytes

  belongs_to :organization, class_name: "User", inverse_of: :volunteer_events
  has_many :event_registrations, dependent: :destroy
  has_many :registered_volunteers,
           through: :event_registrations,
           source: :volunteer
  has_one_attached :photo

  enum :status, {
    draft: 0,
    published: 1,
    closed: 2,
    cancelled: 3
  }

  normalizes :title, :location, with: ->(value) { value.to_s.squish }
  # Blank becomes nil, so saving the form untouched is not seen as a change.
  normalizes :meeting_point, :photo_description, with: ->(value) { value.to_s.squish.presence }

  # A new date needs a new reminder.
  before_save -> { self.reminder_sent_at = nil }, if: :will_save_change_to_starts_at?

  scope :upcoming, -> {
    published.where("starts_at >= ?", Time.current).order(:starts_at)
  }

  # Upcoming events people can still sign up for.
  scope :open_for_signup, -> { upcoming.where("registration_deadline > ?", Time.current) }

  # Loads each event's accepted volunteer count in the same query, so a list
  # of event cards can show how full each event is without one query per card.
  scope :with_accepted_count, -> {
    select(
      "volunteer_events.*",
      sanitize_sql_array([
        "(SELECT COUNT(*) FROM event_registrations " \
        "WHERE event_registrations.volunteer_event_id = volunteer_events.id " \
        "AND event_registrations.status = ?) AS accepted_registrations_count",
        EventRegistration.statuses[:accepted]
      ])
    )
  }

  def self.matching_text(query)
    return all if query.blank?

    pattern = "%#{sanitize_sql_like(query.strip)}%"
    where(
      "title ILIKE :pattern OR description ILIKE :pattern OR location ILIKE :pattern OR province ILIKE :pattern",
      pattern: pattern
    )
  end

  def self.in_category(category)
    category.present? ? where(category: category) : all
  end

  def self.in_location(location)
    return all if location.blank?

    pattern = "%#{sanitize_sql_like(location.strip)}%"
    where("location ILIKE :pattern OR province ILIKE :pattern", pattern: pattern)
  end

  def self.starting_on(date)
    date.present? ? where(starts_at: date.all_day) : all
  end

  # The next event of each issue, with how many are coming up (issue_count).
  def self.next_by_issue
    upcoming.where(category: ISSUES)
            .select("DISTINCT ON (category) volunteer_events.*, COUNT(*) OVER (PARTITION BY category) AS issue_count")
            .reorder(:category, :starts_at)
            .index_by(&:category)
  end

  def self.page(number)
    number = number.to_i.clamp(1, 10_000)
    limit(PER_PAGE).offset((number - 1) * PER_PAGE)
  end

  validates :title, presence: true, length: { maximum: 150 }
  validates :description, presence: true, length: { maximum: 10_000 }
  validates :category, presence: true
  validates :category, inclusion: { in: ISSUES }, allow_blank: true, if: :will_save_change_to_category?
  validates :province, inclusion: { in: PROVINCES.keys }, if: -> { new_record? || will_save_change_to_province? }
  validates :location, presence: true, length: { maximum: 255 }
  validates :meeting_point, length: { maximum: 255 }
  validates :what_to_bring, length: { maximum: 2_000 }
  validates :photo_description, length: { maximum: 200 }
  validates :starts_at, presence: true
  validates :ends_at, presence: true
  validates :registration_deadline, presence: true
  validates :status, presence: true
  validates :capacity,
            numericality: {
              only_integer: true,
              greater_than: 0,
              less_than_or_equal_to: 10_000
            }

  validate :photo_is_a_small_image, if: -> { attachment_changes["photo"].respond_to?(:attachable) }
  validate :organization_account_required
  validate :organization_verified_to_publish
  validate :cancellation_is_final
  validate :stays_visible_to_registrants
  validate :starts_in_future, if: -> { new_record? || will_save_change_to_starts_at? }
  validate :ends_after_start
  validate :registration_closes_before_start
  validate :capacity_covers_accepted_volunteers, if: -> { persisted? && will_save_change_to_capacity? }

  after_update_commit :notify_volunteers_of_cancellation,
                      if: -> { saved_change_to_status?(to: "cancelled") }
  after_update_commit :notify_volunteers_of_change, if: :time_or_place_changed?

  # A photo picked in a form that failed validation is attached but not stored.
  def photo_stored?
    photo.attached? && photo.blob.persisted?
  end

  # The five issues, plus the older category this event was saved with, so
  # editing it does not force a new choice.
  def category_choices
    ISSUES | [ category_in_database ].compact
  end

  def registration_open?
    published? &&
      registration_deadline.present? &&
      registration_deadline.future? &&
      starts_at.present? &&
      starts_at.future? &&
      capacity.present? &&
      accepted_count < capacity
  end

  def remaining_capacity
    [ capacity - accepted_count, 0 ].max
  end

  def accepted_count
    if has_attribute?(:accepted_registrations_count)
      accepted_registrations_count
    else
      event_registrations.accepted.count
    end
  end

  def started?
    starts_at.present? && starts_at <= Time.current
  end

  # Events that real volunteers signed up for are cancelled instead of
  # deleted, so everyone keeps a record and gets notified.
  def deletable?
    event_registrations.none?
  end

  private

  # Reads the file itself: Rails would trust the name of a renamed file.
  def photo_is_a_small_image
    file = attachment_changes["photo"].attachable
    file = file[:io] if file.is_a?(Hash)
    type = Marcel::MimeType.for(file)
    file.rewind

    errors.add(:photo, :not_an_image) unless type.in?(PHOTO_TYPES)
    errors.add(:photo, :too_big) if photo.blob.byte_size > PHOTO_MAX_BYTES
  end

  def organization_account_required
    return if organization.nil? || organization.organization?

    errors.add(:organization, :must_be_organization)
  end

  def organization_verified_to_publish
    return unless published? && will_save_change_to_status?
    return if organization.nil? || organization.verified_organization?

    errors.add(:status, :organization_not_verified)
  end

  # Volunteers were already emailed that the event is off, so it stays off.
  def cancellation_is_final
    return unless will_save_change_to_status? && status_in_database == "cancelled"

    errors.add(:status, :cancellation_final)
  end

  # Drafts are hidden from everyone but the owner, so volunteers who signed
  # up would lose sight of the event.
  def stays_visible_to_registrants
    return unless draft? && will_save_change_to_status? && persisted?
    return unless event_registrations.exists?

    errors.add(:status, :draft_with_registrations)
  end

  def starts_in_future
    return if starts_at.blank? || starts_at.future?

    errors.add(:starts_at, :must_be_in_future)
  end

  def ends_after_start
    return if starts_at.blank? || ends_at.blank?
    return if ends_at > starts_at

    errors.add(:ends_at, :must_be_after_start)
  end

  def registration_closes_before_start
    return if registration_deadline.blank? || starts_at.blank?
    return if registration_deadline < starts_at

    errors.add(:registration_deadline, :must_be_before_start)
  end

  def capacity_covers_accepted_volunteers
    return if capacity.blank? || capacity >= accepted_count

    errors.add(:capacity, :below_accepted, count: accepted_count)
  end

  def notify_volunteers_of_cancellation
    email_active_volunteers(:event_cancelled)
  end

  # Cancelled events have their own email; finished ones need none.
  def time_or_place_changed?
    return false if cancelled? || started?

    saved_change_to_starts_at? || saved_change_to_ends_at? ||
      saved_change_to_location? || saved_change_to_meeting_point?
  end

  def notify_volunteers_of_change
    email_active_volunteers(:event_changed)
  end

  def email_active_volunteers(email)
    event_registrations.active.find_each do |registration|
      RegistrationMailer.with(registration: registration).public_send(email).deliver_later
    end
  end
end
