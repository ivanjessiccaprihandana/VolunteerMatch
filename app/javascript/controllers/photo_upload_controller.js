import { Controller } from "@hotwired/stimulus"

const LONGEST_SIDE = 1600

// Shrinks the chosen photo before it is sent. Redrawing it also drops the
// GPS location that phones store inside photos.
export default class extends Controller {
  static targets = ["input", "preview", "status"]

  connect() {
    this.savedPhoto = this.previewTarget.hidden ? null : this.previewTarget.src
  }

  async shrink() {
    const file = this.inputTarget.files[0]
    if (!file) return this.show(this.savedPhoto, "")

    const submit = this.inputTarget.form.querySelector("[type=submit]")
    submit.disabled = true
    this.statusTarget.textContent = "Menyiapkan foto..."

    try {
      const canvas = await this.draw(file)
      const blob = await new Promise((resolve) => canvas.toBlob(resolve, "image/jpeg", 0.82))
      if (!blob) throw new Error("The photo could not be converted")
      // Another photo was chosen in the meantime.
      if (this.inputTarget.files[0] !== file) return

      const files = new DataTransfer()
      files.items.add(new File([blob], "foto-kegiatan.jpg", { type: "image/jpeg" }))
      this.inputTarget.files = files.files
      this.show(canvas.toDataURL("image/jpeg", 0.6), "Foto siap. Simpan kegiatan untuk memasangnya.")
    } catch {
      if (this.inputTarget.files[0] !== file) return
      this.inputTarget.value = ""
      this.show(this.savedPhoto, "Foto ini tidak bisa dibaca. Pilih file JPG, PNG, atau WebP lain.")
    } finally {
      submit.disabled = false
    }
  }

  async draw(file) {
    const photo = await createImageBitmap(file)
    const scale = Math.min(1, LONGEST_SIDE / Math.max(photo.width, photo.height))
    const canvas = document.createElement("canvas")
    canvas.width = Math.round(photo.width * scale)
    canvas.height = Math.round(photo.height * scale)

    const context = canvas.getContext("2d")
    // JPG has no transparency; without this, clear areas turn black.
    context.fillStyle = "#fff"
    context.fillRect(0, 0, canvas.width, canvas.height)
    context.drawImage(photo, 0, 0, canvas.width, canvas.height)
    photo.close()
    return canvas
  }

  show(source, message) {
    this.previewTarget.hidden = !source
    if (source) this.previewTarget.src = source
    this.statusTarget.textContent = message
  }
}
