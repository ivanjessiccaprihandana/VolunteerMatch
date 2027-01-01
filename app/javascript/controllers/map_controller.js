import { Controller } from "@hotwired/stimulus"

// Corner of the drawing in app/views/pages/_land, and its size in degrees.
const WEST = 95
const NORTH = 6
const WIDTH = 46
const HEIGHT = 15

// Home: events as points on a map of Indonesia. Index -1 is the whole
// country; any other index zooms in on that event.
export default class extends Controller {
  static targets = ["land", "pin", "caption", "title", "detail", "link"]

  connect() {
    this.select(this.pinTargets.length === 1 ? 0 : -1)
  }

  // First press zooms in, the next one follows the link to the event.
  pick(event) {
    const index = this.pinTargets.findIndex((pin) => pin.contains(event.currentTarget))
    if (index === this.index) return this.growPhoto()

    event.preventDefault()
    this.select(index)
  }

  open(event) {
    if (this.index >= 0) return this.growPhoto()

    event.preventDefault()
    this.select(0)
  }

  previous() {
    this.select(this.index < 0 ? this.pinTargets.length - 1 : this.index - 1)
  }

  next() {
    this.select(this.index + 1 === this.pinTargets.length ? -1 : this.index + 1)
  }

  select(index) {
    this.index = index
    const pin = this.pinTargets[index]

    this.write(pin ? pin.dataset.title : this.titleTarget.dataset.overview)
    this.detailTarget.textContent = pin ? pin.dataset.detail : this.detailTarget.dataset.overview
    this.linkTarget.textContent = pin ? "View event" : "Start with the next one"
    this.linkTarget.href = (pin || this.pinTargets[0]).querySelector("a").href
    this.captionTarget.classList.toggle("is-wide", !pin)
    this.arrange()
  }

  // Each word in its own box, like the rising_words helper.
  write(text) {
    if (this.titleTarget.textContent === text) return

    this.titleTarget.replaceChildren(...text.split(" ").flatMap((word) => {
      const box = document.createElement("span")
      const inner = document.createElement("span")
      inner.textContent = word
      box.append(inner)
      return [box, " "]
    }))
  }

  arrange() {
    const width = this.element.clientWidth
    const height = this.element.clientHeight
    const phone = width < 760
    const selected = this.pinTargets[this.index]
    let scale, left, top

    if (selected) {
      scale = phone ? width / 12 : width / 23
      left = (phone ? 0.5 : 0.68) * width - (selected.dataset.longitude - WEST) * scale
      top = (phone ? 0.3 : 0.47) * height - (NORTH - selected.dataset.latitude) * scale
    } else {
      // On phones the map is wider than the screen and starts at Sumatra and Java.
      scale = phone ? width / 25 : Math.min((width * 0.92) / WIDTH, (height * 0.66) / HEIGHT)
      left = phone ? -3 * scale : (width - WIDTH * scale) / 2
      top = phone ? 30 : height * 0.05
    }
    this.landTarget.style.transform = `translate(${left}px, ${top}px) scale(${scale})`

    const seen = {}
    const spots = this.pinTargets.map((pin) => {
      const { longitude, latitude } = pin.dataset
      const turn = seen[[longitude, latitude]] = (seen[[longitude, latitude]] ?? -1) + 1
      // Events in the same province fan out around its point.
      const away = turn && pin !== selected ? 26 + turn * 2 : 0
      return {
        x: left + (longitude - WEST) * scale + away * Math.cos(turn * 1.1),
        y: top + (NORTH - latitude) * scale + away * Math.sin(turn * 1.1)
      }
    })

    this.pinTargets.forEach((pin, i) => {
      const { x, y } = spots[i]
      pin.style.transform = `translate(${x}px, ${y}px)`
      pin.classList.toggle("is-active", pin === selected)
      // The date hides where it would touch a neighbouring point or the open photo.
      pin.classList.toggle("is-crowded", spots.some((spot, j) => {
        const reach = j === this.index ? 95 : 0
        return j !== i && spot.x > x - 6 - reach && spot.x < x + 88 + reach && Math.abs(spot.y - y) < 26 + reach
      }))
    })
  }

  // The browser lets this photo grow into the event page's photo.
  growPhoto() {
    this.pinTargets[this.index].querySelector("img").style.viewTransitionName = "event-photo"
  }
}
