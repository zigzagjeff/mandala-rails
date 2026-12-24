import { Controller } from "@hotwired/stimulus"

// Shows itself when this browser holds writing draft_controller.js kept.
export default class extends Controller {
  static values = { key: String }

  connect() {
    this.element.hidden = localStorage.getItem(this.keyValue) === null
  }
}
