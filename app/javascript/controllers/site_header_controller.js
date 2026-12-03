import { Controller } from "@hotwired/stimulus"

// Keeps --header-h in sync with the real header height (other sections pin
// below it) and marks the header once the page scrolls, so an overlay header
// over the hero photo turns solid.
export default class extends Controller {
  connect() {
    this.onScroll = this.onScroll.bind(this)
    this.onResize = this.onResize.bind(this)
    window.addEventListener("scroll", this.onScroll, { passive: true })
    window.addEventListener("resize", this.onResize)
    this.onResize()
    this.onScroll()
  }

  disconnect() {
    window.removeEventListener("scroll", this.onScroll)
    window.removeEventListener("resize", this.onResize)
  }

  onScroll() {
    this.element.classList.toggle("is-scrolled", window.scrollY > 24)
  }

  onResize() {
    document.documentElement.style.setProperty("--header-h", `${this.element.offsetHeight}px`)
  }
}
