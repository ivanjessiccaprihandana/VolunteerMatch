import { Controller } from "@hotwired/stimulus"

// Home agenda: quick filters (all, this weekend, this week, next week) that
// show only the date groups inside the chosen range. Without JavaScript the
// filters stay hidden and every date is listed.
export default class extends Controller {
  static targets = ["filters", "filter", "group", "empty", "status"]

  connect() {
    if (this.hasFiltersTarget) this.filtersTarget.hidden = false
  }

  filter(event) {
    const button = event.currentTarget
    const { from, to } = button.dataset

    this.filterTargets.forEach((each) => each.setAttribute("aria-pressed", each === button))

    let events = 0
    this.groupTargets.forEach((group) => {
      const inRange = group.dataset.date >= from && group.dataset.date <= to
      group.hidden = !inRange
      if (inRange) events += group.querySelectorAll(".agenda-row").length
    })

    if (this.hasEmptyTarget) this.emptyTarget.hidden = events > 0
    if (this.hasStatusTarget) this.statusTarget.textContent = `${events} kegiatan ditampilkan`
  }
}
