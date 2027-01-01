import { Controller } from "@hotwired/stimulus"

// The header turns solid once the page scrolls or a drawer opens, keeps
// --header-h in sync with its real height, and opens its drawers one at a time.
export default class extends Controller {
  static targets = ["links", "smile", "trigger", "drawer", "issue", "preview"]

  connect() {
    this.update = this.update.bind(this)
    this.measure = this.measure.bind(this)
    window.addEventListener("scroll", this.update, { passive: true })
    window.addEventListener("resize", this.measure)
    this.measure()
    this.update()
  }

  disconnect() {
    window.removeEventListener("scroll", this.update)
    window.removeEventListener("resize", this.measure)
  }

  toggle(event) {
    // Opening the event list in a new tab still works.
    if (event.ctrlKey || event.metaKey || event.shiftKey) return

    event.preventDefault()
    this.open(event.currentTarget === this.current ? null : event.currentTarget)
  }

  open(trigger) {
    this.current = trigger
    this.triggerTargets.forEach((other) => other.setAttribute("aria-expanded", other === trigger))
    this.drawerTargets.forEach((drawer) => {
      const opened = drawer.id === trigger?.getAttribute("aria-controls")
      drawer.classList.toggle("is-open", opened)
      if (!opened) return

      drawer.classList.add("was-opened")
      const field = drawer.querySelector("input")
      if (!field) return
      field.focus()
      if (!drawer.querySelector("turbo-frame").childElementCount) field.form.requestSubmit()
    })
    this.update()
    this.restSmile()
  }

  close() {
    this.open(null)
  }

  closeOutside(event) {
    if (this.current && !this.element.contains(event.target)) this.close()
  }

  escape() {
    if (!this.current) return

    this.current.focus()
    this.close()
  }

  preview(event) {
    const index = this.issueTargets.indexOf(event.currentTarget)
    this.previewTargets.forEach((preview, i) => preview.classList.toggle("is-active", i === index))
  }

  // The smile from the logo slides under the link being pointed at.
  smile(event) {
    const link = event.target.closest(".nav-link")
    if (link) this.moveSmile(link)
  }

  restSmile() {
    this.moveSmile(this.linksTarget.contains(this.current) ? this.current : null)
  }

  moveSmile(link) {
    this.smileTarget.classList.toggle("is-visible", Boolean(link))
    if (!link) return

    const left = link.getBoundingClientRect().left - this.linksTarget.getBoundingClientRect().left
    this.smileTarget.style.width = `${link.offsetWidth - 28}px`
    this.smileTarget.style.transform = `translateX(${left + 14}px)`
  }

  update() {
    this.element.classList.toggle("is-solid", window.scrollY > 24 || Boolean(this.current))
  }

  measure() {
    document.documentElement.style.setProperty("--header-h", `${this.element.offsetHeight}px`)
  }
}
