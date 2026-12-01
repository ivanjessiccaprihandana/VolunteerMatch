import { Controller } from "@hotwired/stimulus"

// Submits the event filter as people type or pick, so results update in
// place (the form targets a Turbo Frame). Typing waits for a short pause.
export default class extends Controller {
  static values = { delay: { type: Number, default: 350 } }

  submit() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.element.requestSubmit(), this.delayValue)
  }

  submitNow() {
    clearTimeout(this.timer)
    this.element.requestSubmit()
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
