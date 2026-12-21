import { Controller } from "@hotwired/stimulus"

// Moves each layer at its own speed while its section scrolls past, e.g.
//   <img data-parallax-target="layer" data-speed="0.3">
// A speed of 0.3 means the layer travels 30% slower than the page.
// origin "top" (default) measures from the top of the page, right for a
// hero; "center" is neutral when the section sits mid-screen, right for
// sections further down. Skipped entirely with reduced motion.
export default class extends Controller {
  static targets = ["layer"]
  static values = { origin: { type: String, default: "top" } }

  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.onScroll = this.onScroll.bind(this)
    window.addEventListener("scroll", this.onScroll, { passive: true })
    this.onScroll()
  }

  disconnect() {
    if (this.onScroll) window.removeEventListener("scroll", this.onScroll)
    cancelAnimationFrame(this.frame)
  }

  onScroll() {
    cancelAnimationFrame(this.frame)
    this.frame = requestAnimationFrame(() => {
      const rect = this.element.getBoundingClientRect()
      if (rect.bottom < 0 || rect.top > window.innerHeight) return

      const scrolled = this.originValue === "center"
        ? window.innerHeight / 2 - (rect.top + rect.height / 2)
        : -rect.top
      this.layerTargets.forEach((layer) => {
        const speed = parseFloat(layer.dataset.speed || "0.3")
        layer.style.transform = `translate3d(0, ${(scrolled * speed).toFixed(1)}px, 0)`
      })
    })
  }
}
