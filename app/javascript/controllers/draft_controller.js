import { Controller } from "@hotwired/stimulus"

// Keeps unsaved writing in localStorage until it's saved or cancelled. Only the
// fields that differ from the server's are kept, so restoring one can't bring
// back an old version of another.
export default class extends Controller {
  static targets = [ "field", "notice" ]
  static values = { key: String, savedPath: String }

  async connect() {
    // Lexxy defines its elements after the page's scripts have run. A value set
    // on the editor before that never reaches it.
    await customElements.whenDefined("lexxy-editor")

    this.saved = this.#fields
    this.#restore()
    this.keep()
  }

  keep() {
    if (this.saved) {
      const unsaved = this.#unsaved

      if (Object.keys(unsaved).length > 0) {
        localStorage.setItem(this.keyValue, JSON.stringify(unsaved))
        this.noticeTarget.hidden = false
      } else {
        this.discard()
      }
    }
  }

  discard() {
    localStorage.removeItem(this.keyValue)
    this.noticeTarget.hidden = true
  }

  // An expired session redirects to sign-in, which Turbo also reports as success.
  submitted({ detail: { success, fetchResponse } }) {
    if (success && fetchResponse.location.pathname === this.savedPathValue) {
      this.discard()
    }
  }

  // Private

  #restore() {
    const draft = JSON.parse(localStorage.getItem(this.keyValue)) ?? {}

    for (const field of this.fieldTargets) {
      const name = this.#name(field)
      if (name in draft) {
        field.value = draft[name]
        field.dispatchEvent(new Event("input", { bubbles: true }))
      }
    }
  }

  get #fields() {
    return Object.fromEntries(this.fieldTargets.map(field => [ this.#name(field), field.defaultValue ?? field.value ]))
  }

  get #unsaved() {
    const changed = this.fieldTargets.filter(field => field.value !== this.saved[this.#name(field)])
    return Object.fromEntries(changed.map(field => [ this.#name(field), field.value ]))
  }

  #name(field) {
    return field.getAttribute("name")
  }
}
