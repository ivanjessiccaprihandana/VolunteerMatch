class EventRegistration < ApplicationRecord
  belongs_to :volunteer,
             class_name: "User",
             inverse_of: :event_registrations
  belongs_to :volunteer_event

  enum :status, {
    pending: 0,
    accepted: 1,
    rejected: 2,
    cancelled: 3
  }

  scope :active, -> { where(status: %i[pending accepted]) }
  scope :attended, -> { where.not(attended_at: nil) }

  # Searches the volunteer's name and email and the event's title.
  def self.matching_text(query)
    return all if query.blank?

    joins(:volunteer, :volunteer_event).where(
      "users.name ILIKE :pattern OR users.email ILIKE :pattern OR volunteer_events.title ILIKE :pattern",
      pattern: "%#{sanitize_sql_like(query.strip)}%"
    )
  end

  # Hours spent in the field, summed over the events of these registrations.
  def self.total_hours
    seconds = joins(:volunteer_event)
              .sum(Arel.sql("EXTRACT(EPOCH FROM volunteer_events.ends_at - volunteer_events.starts_at)"))
    (seconds.to_f / 3600).round(1)
  end

  validates :motivation, presence: true, length: { maximum: 1_000 }
  validates :status, presence: true
  validates :volunteer_id,
            uniqueness: {
              scope: :volunteer_event_id,
              conditions: -> { where.not(status: :cancelled) },
              message: :already_registered
            },
            unless: :cancelled?

  validate :volunteer_account_required
  validate :event_must_accept_registrations, on: :create
  validate :capacity_must_be_available, if: :being_accepted?
  validate :attendance_after_start, if: -> { attended_at.present? && will_save_change_to_attended_at? }

  after_create_commit :notify_organization_of_registration

  # Changes the status while holding a row lock on the event, so two
  # organizers accepting at the same moment cannot overfill the capacity.
  # Returns true on success, false when validation fails.
  def transition_to(new_status)
    changed = volunteer_event.with_lock do
      update(status: new_status)
    end

    notify_status_change if changed
    changed
  end

  def attended?
    attended_at.present?
  end

  def cancellable?
    (pending? || accepted?) && !volunteer_event.cancelled? && !volunteer_event.started?
  end

  private

  def volunteer_account_required
    return if volunteer.nil? || volunteer.volunteer?

    errors.add(:volunteer, :must_be_volunteer)
  end

  def event_must_accept_registrations
    return if volunteer_event.nil? || volunteer_event.registration_open?

    errors.add(:volunteer_event, :not_accepting_registrations)
  end

  # Only someone who was accepted can have shown up, and only once it began.
  def attendance_after_start
    return if accepted? && volunteer_event.started? && !volunteer_event.cancelled?

    errors.add(:attended_at, :not_allowed_yet)
  end

  def capacity_must_be_available
    accepted_count = volunteer_event.event_registrations
                                    .accepted
                                    .where.not(id: id)
                                    .count
    return if accepted_count < volunteer_event.capacity

    errors.add(:status, :capacity_full)
  end

  def being_accepted?
    accepted? && will_save_change_to_status?
  end

  def notify_organization_of_registration
    RegistrationMailer.with(registration: self).new_registration.deliver_later
  end

  def notify_status_change
    mailer = RegistrationMailer.with(registration: self)

    case status
    when "accepted", "rejected"
      mailer.status_changed.deliver_later
    when "cancelled"
      mailer.volunteer_cancelled.deliver_later
    end
  end
end
