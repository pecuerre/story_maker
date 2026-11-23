import { Controller } from "@hotwired/stimulus"

// The scope switcher is a Bootstrap modal opened from two triggers — the top
// bar's control and, below `lg`, the workspace bar's Switch button — so its
// open/close, focus trap, Escape, and backdrop are the library's. This controller
// only improves where focus lands once the dialog has finished opening: the
// current universe row, which is the one thing the reader already knows and can
// compare the rest against.
//
// The instance itself is not built here. Bootstrap's data API owns it because the
// triggers are `data-bs-toggle` buttons, and a second `new Modal()` for the same
// element would be a second wrapper around one dialog.
export default class extends Controller {
  static targets = [ "current" ]

  connect() {
    this.handleShown = () => this.currentTarget?.focus()
    this.element.addEventListener("shown.bs.modal", this.handleShown)
  }

  disconnect() {
    this.element.removeEventListener("shown.bs.modal", this.handleShown)
  }
}
