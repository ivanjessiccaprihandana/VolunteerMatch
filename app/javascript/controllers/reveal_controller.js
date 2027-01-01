import { Controller } from "@hotwired/stimulus"

// Plays an entrance animation once, when half of the element is on screen.
// Without JavaScript the finished state simply shows.
export default class extends Controller {
  connect() {
    this.element.classList.add("is-waiting")
    this.observer = new IntersectionObserver(([entry]) => {
      if (!entry.isIntersecting) return
      this.element.classList.add("is-seen")
      this.observer.disconnect()
    }, { threshold: 0.5 })
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer.disconnect()
  }
}
