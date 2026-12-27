import { Controller } from "@hotwired/stimulus"

// Plays a silent background video only while it is on screen. Phones keep
// the poster photo and never download the video; people who prefer reduced
// motion get it paused until they press play.
export default class extends Controller {
  static targets = ["video", "button"]
  static values = { src: String }

  connect() {
    if (window.matchMedia("(max-width: 600px)").matches) return

    this.stopped = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    this.buttonTarget.hidden = false
    this.updateButton()

    this.observer = new IntersectionObserver(([entry]) => {
      if (entry.isIntersecting && !this.stopped) this.play()
      else this.videoTarget.pause()
    })
    this.observer.observe(this.videoTarget)
  }

  disconnect() {
    this.observer?.disconnect()
    this.videoTarget.pause()
  }

  toggle() {
    this.stopped = !this.videoTarget.paused
    if (this.stopped) this.videoTarget.pause()
    else this.play()
  }

  play() {
    if (!this.videoTarget.hasAttribute("src")) this.videoTarget.src = this.srcValue
    // A browser may refuse to start it; the poster and the button stay.
    this.videoTarget.play().catch(() => this.updateButton())
  }

  updateButton() {
    this.buttonTarget.textContent = this.videoTarget.paused ? "Putar video" : "Jeda video"
  }
}
