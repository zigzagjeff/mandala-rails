import { Controller } from "@hotwired/stimulus"

// Leaving the field saves the name; Escape and the cancel link put the old one back.
export default class extends Controller {
  static targets = [ "input", "cancel" ]

  #finished = false

  leave({ relatedTarget }) {
    if (this.#finished || this.#switchedWindow || this.element.contains(relatedTarget)) return

    if (this.inputTarget.value !== this.inputTarget.defaultValue) {
      this.inputTarget.form.requestSubmit()
    } else {
      this.cancel()
    }
  }

  // A tap in phone Safari can follow a link without taking the focus off the field.
  release({ target }) {
    if (!this.element.contains(target)) {
      this.inputTarget.blur()
    }
  }

  cancel() {
    this.cancelTarget.click()
  }

  finish() {
    this.#finished = true
  }

  settle({ detail: { success } }) {
    this.#finished = success
  }

  // Safari doesn't focus a clicked link, so the field would seem to have been left.
  holdFocus(event) {
    event.preventDefault()
  }

  // A live refresh would swap the field for the tile it replaced.
  refuseMorph(event) {
    event.preventDefault()
  }

  // Private

  get #switchedWindow() {
    return document.activeElement === this.inputTarget
  }
}
