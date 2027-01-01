import { Controller } from "@hotwired/stimulus"

// Tells the stylesheet where the mouse is inside the element, from -0.5 to
// 0.5, so a photo or poster can lean along with it.
export default class extends Controller {
  move(event) {
    if (event.pointerType === "touch") return

    const box = this.element.getBoundingClientRect()
    this.element.style.setProperty("--tilt-x", (event.clientX - box.left) / box.width - 0.5)
    this.element.style.setProperty("--tilt-y", (event.clientY - box.top) / box.height - 0.5)
  }

  rest() {
    this.element.style.removeProperty("--tilt-x")
    this.element.style.removeProperty("--tilt-y")
  }
}
