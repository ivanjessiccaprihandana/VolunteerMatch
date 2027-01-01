import { Controller } from "@hotwired/stimulus"

// Home: flips the sample poster between what volunteers see and what the
// organization manages.
export default class extends Controller {
  static targets = ["poster", "side", "text"]

  connect() {
    this.show(false)
  }

  front() {
    this.show(false)
  }

  back() {
    this.show(true)
  }

  flip() {
    this.show(this.posterTarget.getAttribute("aria-pressed") !== "true")
  }

  show(back) {
    this.posterTarget.setAttribute("aria-pressed", back)
    this.sideTargets.forEach((side, i) => side.setAttribute("aria-pressed", back === (i === 1)))
    this.textTargets.forEach((text, i) => { text.hidden = back !== (i === 1) })
  }
}
