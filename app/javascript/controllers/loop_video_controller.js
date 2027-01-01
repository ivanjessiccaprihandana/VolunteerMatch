import { Controller } from "@hotwired/stimulus"

// Plays a silent background video only while it is on screen. Phones and
// people who prefer reduced motion keep the poster photo and never download it.
export default class extends Controller {
  static targets = ["video"]
  static values = { src: String }

  connect() {
    if (window.matchMedia("(max-width: 600px), (prefers-reduced-motion: reduce)").matches) return

    this.observer = new IntersectionObserver(([entry]) => {
      if (entry.isIntersecting) this.play()
      else this.videoTarget.pause()
    })
    this.observer.observe(this.videoTarget)
  }

  disconnect() {
    this.observer?.disconnect()
    this.videoTarget.pause()
  }

  play() {
    if (!this.videoTarget.hasAttribute("src")) this.videoTarget.src = this.srcValue
    // A browser may refuse to start it; the poster photo stays.
    this.videoTarget.play().catch(() => {})
  }
}
