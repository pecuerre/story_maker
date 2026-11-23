import { describe, expect, test } from "bun:test"
import ScopeSwitcherController from "../../app/javascript/controllers/scope_switcher_controller"

// Bootstrap already owns the dialog's focus trap, Escape key, and backdrop; this
// controller only claims focus for the current row after the modal has shown.
function build() {
  const host = document.createElement("div")
  host.innerHTML = `
    <div data-controller="scope-switcher">
      <a href="#" data-scope-switcher-target="current">Universe one</a>
      <a href="#">Universe two</a>
      <a href="#">Story one</a>
    </div>
  `
  document.body.append(host)

  const element = host.querySelector("[data-controller=scope-switcher]")
  const controller = new ScopeSwitcherController()
  controller.element = element
  controller.currentTarget = element.querySelector("[data-scope-switcher-target=current]")
  controller.connect()
  return { controller, element, host }
}

describe("scope switcher focus", () => {
  test("a shown dialog focuses the current universe", () => {
    const { element, host } = build()

    element.dispatchEvent(new Event("shown.bs.modal"))

    expect(document.activeElement).toBe(element.querySelector("[data-scope-switcher-target=current]"))
    host.remove()
  })

  test("a disconnected controller stops claiming focus", () => {
    const { controller, element, host } = build()
    const current = element.querySelector("[data-scope-switcher-target=current]")

    controller.disconnect()
    element.dispatchEvent(new Event("shown.bs.modal"))

    expect(document.activeElement).not.toBe(current)
    host.remove()
  })
})
