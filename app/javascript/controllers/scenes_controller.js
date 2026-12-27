import { Controller } from "@hotwired/stimulus"

// Home: one issue fills the screen at a time. Tabs, arrows, arrow keys and
// swiping change it. Without JavaScript the stylesheet lists every scene.
export default class extends Controller {
  static targets = ["scene", "tab"]

  connect() {
    this.show(0)
  }

  pick(event) {
    this.show(this.tabTargets.indexOf(event.currentTarget))
  }

  previous() {
    this.show(this.index - 1)
  }

  next() {
    this.show(this.index + 1)
  }

  swipeStart(event) {
    this.startX = event.clientX
  }

  swipeEnd(event) {
    const moved = event.clientX - (this.startX ?? event.clientX)
    this.startX = null
    if (Math.abs(moved) > 50) this.show(this.index + (moved < 0 ? 1 : -1))
  }

  show(index) {
    const total = this.sceneTargets.length
    this.index = (index + total) % total

    // Scenes not reached yet stay out of the layout, so their photos wait.
    const upcoming = (this.index + 1) % total
    this.sceneTargets[this.index].classList.add("is-near")
    this.sceneTargets[upcoming].classList.add("is-near")

    this.sceneTargets.forEach((scene, i) => scene.classList.toggle("is-active", i === this.index))
    this.tabTargets.forEach((tab, i) => tab.setAttribute("aria-pressed", i === this.index))
  }
}
