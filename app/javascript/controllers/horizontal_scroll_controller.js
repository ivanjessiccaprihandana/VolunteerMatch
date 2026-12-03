import { Controller } from "@hotwired/stimulus"

// Pins a section and turns vertical scrolling into sideways movement of its
// track. On small screens, or with reduced motion, nothing is pinned: the
// track stays a normal swipeable row (see .gallery CSS).
//
// Markup: section[data-controller] > [viewport] (sticky) > [track] (panels),
// plus optional [bar] (progress) and [counter] ("02 / 07").
export default class extends Controller {
  static targets = ["viewport", "track", "bar", "counter", "panel"]

  connect() {
    this.query = window.matchMedia("(min-width: 880px) and (prefers-reduced-motion: no-preference)")
    this.onChange = () => (this.query.matches ? this.enable() : this.disable())
    this.onScroll = this.onScroll.bind(this)
    this.measure = this.measure.bind(this)
    this.onFocus = this.onFocus.bind(this)

    this.query.addEventListener("change", this.onChange)
    this.onChange()
  }

  disconnect() {
    this.query.removeEventListener("change", this.onChange)
    this.disable()
  }

  enable() {
    if (this.enabled) return
    this.enabled = true
    this.element.classList.add("is-pinned")
    window.addEventListener("scroll", this.onScroll, { passive: true })
    window.addEventListener("resize", this.measure)
    this.element.addEventListener("focusin", this.onFocus)
    this.measure()
  }

  disable() {
    if (!this.enabled) return
    this.enabled = false
    this.element.classList.remove("is-pinned")
    window.removeEventListener("scroll", this.onScroll)
    window.removeEventListener("resize", this.measure)
    this.element.removeEventListener("focusin", this.onFocus)
    cancelAnimationFrame(this.frame)
    this.element.style.height = ""
    this.trackTarget.style.transform = ""
    if (this.hasBarTarget) this.barTarget.style.transform = ""
  }

  // The section is as tall as the sideways distance plus one screen, so the
  // pinned part stays put exactly as long as the track needs to slide.
  measure() {
    this.distance = Math.max(this.trackTarget.scrollWidth - this.viewportTarget.clientWidth, 0)
    this.element.style.height = `${this.distance + this.viewportTarget.offsetHeight}px`
    this.onScroll()
  }

  onScroll() {
    cancelAnimationFrame(this.frame)
    this.frame = requestAnimationFrame(() => {
      const headerHeight = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--header-h")) || 0
      const travelled = headerHeight - this.element.getBoundingClientRect().top
      const progress = this.distance ? Math.min(Math.max(travelled / this.distance, 0), 1) : 0

      this.trackTarget.style.transform = `translate3d(${(-progress * this.distance).toFixed(1)}px, 0, 0)`
      if (this.hasBarTarget) this.barTarget.style.transform = `scaleX(${progress.toFixed(4)})`
      if (this.hasCounterTarget && this.panelTargets.length) {
        const current = Math.min(Math.round(progress * (this.panelTargets.length - 1)) + 1, this.panelTargets.length)
        this.counterTarget.textContent = `${String(current).padStart(2, "0")} / ${String(this.panelTargets.length).padStart(2, "0")}`
      }
    })
  }

  // Keyboard users tab into panels that are off to the side: scroll the page
  // to the point where that panel is in view.
  onFocus(event) {
    const panel = event.target.closest("[data-horizontal-scroll-target~='panel']")
    if (!panel || !this.distance) return

    const target = Math.min(panel.offsetLeft - this.viewportTarget.clientWidth * 0.1, this.distance)
    const sectionTop = window.scrollY + this.element.getBoundingClientRect().top
    const headerHeight = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--header-h")) || 0
    window.scrollTo({ top: sectionTop - headerHeight + Math.max(target, 0), behavior: "instant" })
  }
}
