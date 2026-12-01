import { Controller } from "@hotwired/stimulus"

// Home page agenda: picking a day shows that day's events in place.
// Follows the ARIA tabs pattern, so arrow keys, Home and End move between
// days. Without JavaScript each day is a plain link to the filtered list.
export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    event.preventDefault()
    this.show(event.currentTarget)
  }

  navigate(event) {
    const tabs = this.tabTargets
    const index = tabs.indexOf(event.currentTarget)
    const moves = {
      ArrowRight: index + 1,
      ArrowLeft: index - 1,
      Home: 0,
      End: tabs.length - 1
    }
    if (!(event.key in moves)) return

    event.preventDefault()
    const next = tabs[(moves[event.key] + tabs.length) % tabs.length]
    this.show(next)
    next.focus()
  }

  show(tab) {
    this.tabTargets.forEach((each) => {
      const selected = each === tab
      each.setAttribute("aria-selected", selected)
      each.tabIndex = selected ? 0 : -1
    })

    const panelId = tab.getAttribute("aria-controls")
    this.panelTargets.forEach((panel) => {
      const visible = panel.id === panelId
      panel.hidden = !visible
      if (visible) {
        // Restart the short entrance so the change of day is visible.
        panel.classList.remove("is-entering")
        void panel.offsetWidth
        panel.classList.add("is-entering")
      }
    })
  }
}
