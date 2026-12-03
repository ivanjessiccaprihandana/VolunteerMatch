module VolunteerEventsHelper
  # A tear-off calendar leaf for an event's start date. Sundays get a red
  # number, the same way Indonesian wall calendars mark them.
  def calendar_leaf(time, size: nil)
    classes = [ "calendar-leaf" ]
    classes << "calendar-leaf--#{size}" if size
    classes << "calendar-leaf--sunday" if time.sunday?

    tag.time(datetime: time.iso8601, class: classes.join(" ")) do
      safe_join([
        tag.span(l(time, format: "%b %Y"), class: "calendar-leaf__month"),
        tag.span(time.day, class: "calendar-leaf__day"),
        tag.span(l(time, format: "%A"), class: "calendar-leaf__weekday")
      ])
    end
  end

  # Quick date filters for the home agenda. Weeks run Monday to Sunday; every
  # range ends within the agenda's two weeks.
  def agenda_filters(today = Date.current, days: PagesController::AGENDA_DAYS)
    week_end = today.end_of_week
    next_monday = week_end + 1

    [
      { label: "Semua", from: today, to: today + days - 1 },
      { label: "Akhir pekan ini", from: [ today, week_end - 1 ].max, to: week_end },
      { label: "Minggu ini", from: today, to: week_end },
      { label: "Minggu depan", from: next_monday, to: next_monday + 6 }
    ]
  end

  # "Hari ini" / "Besok" next to a date heading, nothing for later days.
  def relative_day(date)
    if date == Date.current
      "Hari ini"
    elsif date == Date.current + 1
      "Besok"
    end
  end

  def places_left(event)
    remaining = event.remaining_capacity
    remaining.zero? ? "Kuota penuh" : "#{remaining} tempat tersisa"
  end

  # Short note on when registration closes, shown at the foot of an event card.
  def registration_deadline_note(event)
    deadline = event.registration_deadline

    if deadline.past?
      "Pendaftaran sudah ditutup"
    elsif deadline.to_date == Date.current
      "Pendaftaran ditutup hari ini"
    else
      "Daftar sampai #{l(deadline, format: "%-d %b")}"
    end
  end

  # How many volunteer places are taken, as a bar and a sentence.
  def slot_meter(event)
    taken = [ event.accepted_count, event.capacity ].min
    remaining = event.capacity - taken
    # The strict CSP blocks inline styles, so the fill width is a class
    # rounded to the nearest 5%. A partly filled event never shows as empty.
    step = event.capacity.positive? ? (taken * 20.0 / event.capacity).round * 5 : 0
    step = 5 if step.zero? && taken.positive?

    summary =
      if remaining.zero?
        "Kuota relawan penuh"
      else
        "#{remaining} dari #{event.capacity} tempat masih tersedia"
      end

    tag.div(class: [ "slot-meter", ("slot-meter--full" if remaining.zero?) ]) do
      safe_join([
        tag.span(class: "slot-meter__track", "aria-hidden": "true") do
          tag.span(class: "slot-meter__fill slot-meter__fill--#{step}")
        end,
        tag.span(summary, class: "slot-meter__text")
      ])
    end
  end
end
