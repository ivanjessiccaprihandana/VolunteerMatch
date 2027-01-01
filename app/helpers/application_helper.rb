module ApplicationHelper
  # Translated label for an enum value, e.g. status_label(event) => "Published".
  def enum_label(record, attribute = :status)
    value = record.public_send(attribute)
    return "" if value.blank?

    I18n.t(
      "activerecord.enums.#{record.model_name.i18n_key}.#{attribute}.#{value}",
      default: value.to_s.humanize
    )
  end
  alias status_label enum_label

  def status_badge(record)
    tag.span(status_label(record), class: "badge badge--#{record.status}")
  end

  def status_options_for(model_class)
    model_class.statuses.keys.map do |status|
      [ I18n.t("activerecord.enums.#{model_class.model_name.i18n_key}.status.#{status}"), status ]
    end
  end

  # 12.5 -> "12.5", 3.0 -> "3"
  def format_hours(hours)
    number_with_precision(hours, precision: 1, strip_insignificant_zeros: true)
  end

  # Each word in its own box, so the stylesheet can let them rise one by one.
  def rising_words(text)
    safe_join(text.split.map { |word| tag.span(tag.span(word)) }, " ")
  end

  def role_label(user)
    I18n.t("activerecord.enums.user.role.#{user.role}")
  end
end
