import { afterEach, beforeEach, describe, expect, test } from "bun:test"
import AnalyticsNavigationController from "../../app/javascript/controllers/analytics_navigation_controller"

// The navigator above the Appearance grid and the Scene matrix. The page is
// rendered by the server; this controller only turns a chosen option into a
// scroll, a target mark, and a sentence read aloud. The readout is geometry, so
// every element's box is stubbed here: happy-dom has a DOM but no layout.

function box({ left = 0, right = 0, top = 0, bottom = 0, width, height } = {}) {
  const w = width ?? right - left
  const h = height ?? bottom - top
  return { left, right, top, bottom, width: w, height: h, x: left, y: top, toJSON() {} }
}

// Happy DOM has a window but no layout, and every other controller test shares
// this process: the viewport height is set for these cases and put back after.
const ORIGINAL_INNER_HEIGHT = window.innerHeight

function build(view = "grid") {
  const host = document.createElement("div")
  host.innerHTML = `
    <nav class="navbar"></nav>
    <section data-controller="analytics-navigation" data-analytics-navigation-view-value="${view}">
      <select data-analytics-navigation-target="select">
        <option value="start">Start of the table</option>
        <option value="character-1" data-jump-kind="character" data-jump-id="1" data-jump-name="Mira">Mira</option>
        <option value="scene-2" data-jump-kind="scene" data-jump-id="2" data-jump-name="Scene two" data-jump-position="2">Scene 2</option>
        <option value="section-1" data-jump-kind="section" data-jump-id="3" data-jump-section="Act One" data-jump-position="3">Act One</option>
      </select>
      <p data-analytics-navigation-target="hint"></p>
      <p data-analytics-navigation-target="status" hidden></p>
      <div data-analytics-navigation-target="shell">
        <div data-analytics-navigation-target="frame">
          <table data-analytics-navigation-target="table">
            <thead>
              <tr><th>Character</th><th data-jump-column="1">1</th><th data-jump-column="2">2</th><th data-jump-column="3">3</th></tr>
            </thead>
            <tbody>
              <tr data-jump-row="1">
                <th>Mira</th>
                <td data-jump-column="1"></td><td data-jump-column="2"></td><td data-jump-column="3"></td>
              </tr>
              <tr data-jump-row="2">
                <th>Nico</th>
                <td data-jump-column="1"></td><td data-jump-column="2"></td><td data-jump-column="3"></td>
              </tr>
            </tbody>
          </table>
        </div>
        <span class="analytics-scroll-cue" aria-hidden="true"></span>
      </div>
    </section>
  `
  document.body.append(host)

  const element = host.querySelector("[data-controller]")
  const controller = new AnalyticsNavigationController()
  controller.element = element
  controller.selectTarget = element.querySelector("[data-analytics-navigation-target='select']")
  controller.frameTarget = element.querySelector("[data-analytics-navigation-target='frame']")
  controller.tableTarget = element.querySelector("[data-analytics-navigation-target='table']")
  controller.hintTarget = element.querySelector("[data-analytics-navigation-target='hint']")
  controller.shellTarget = element.querySelector("[data-analytics-navigation-target='shell']")
  controller.statusTarget = element.querySelector("[data-analytics-navigation-target='status']")
  controller.viewValue = view

  const frame = controller.frameTarget
  frame.getBoundingClientRect = () => box({ right: 600, bottom: 800 })
  Object.defineProperty(frame, "clientWidth", { configurable: true, value: 600 })
  Object.defineProperty(frame, "scrollWidth", { configurable: true, value: 900 })
  frame.scrollLeft = 0

  const headers = element.querySelectorAll("thead th[data-jump-column]")
  headers[0].getBoundingClientRect = () => box({ left: 350, right: 500 })
  headers[1].getBoundingClientRect = () => box({ left: 500, right: 650 })
  headers[2].getBoundingClientRect = () => box({ left: 650, right: 800 })

  element.querySelector("tbody th").getBoundingClientRect = () => box({ width: 180 })
  element.querySelector("thead").getBoundingClientRect = () => box({ height: 35 })
  element.querySelectorAll("tbody tr").forEach((row) => {
    row.getBoundingClientRect = () => box({ top: 850, bottom: 910 })
  })
  host.querySelector(".navbar").getBoundingClientRect = () => box({ height: 50 })
  element.getBoundingClientRect = () => box({ top: 200, bottom: 700 })

  controller.connect()
  return { controller, element, host }
}

function choose(controller, value) {
  controller.selectTarget.value = value
  controller.jump()
}

const scrolls = []
beforeEach(() => {
  document.body.innerHTML = ""
  scrolls.length = 0
  window.scrollTo = (options) => scrolls.push(options)
  Object.defineProperty(window, "innerHeight", { configurable: true, value: 800 })
})

afterEach(() => {
  document.body.innerHTML = ""
  Object.defineProperty(window, "innerHeight", { configurable: true, value: ORIGINAL_INNER_HEIGHT })
})

describe("the live readout", () => {
  test("counts what is outside the frame and the viewport, in the grid's nouns", () => {
    const { controller, host } = build("grid")

    expect(controller.hintTarget.textContent).toBe("2 more scenes to the right · 2 more characters below")
    expect(controller.shellTarget.dataset.edge).toBe("end")

    controller.disconnect()
    host.remove()
  })

  test("uses the matrix's nouns, where a column is a fact and a row is a scene", () => {
    const { controller, host } = build("matrix")

    expect(controller.hintTarget.textContent).toBe("2 more columns to the right · 2 more scenes below")

    controller.disconnect()
    host.remove()
  })

  test("says everything is in view when nothing is hidden, and drops the edge cue", () => {
    const { controller, host } = build("grid")
    const frame = controller.frameTarget
    frame.getBoundingClientRect = () => box({ right: 900, bottom: 800 })
    Object.defineProperty(frame, "clientWidth", { configurable: true, value: 900 })
    controller.tableTarget.querySelectorAll("tbody tr").forEach((row) => {
      row.getBoundingClientRect = () => box({ top: 100, bottom: 160 })
    })

    controller.updateReadout()

    expect(controller.hintTarget.textContent).toBe("All of it is in view.")
    expect(controller.shellTarget.dataset.edge).toBe("")

    controller.disconnect()
    host.remove()
  })
})

describe("a jump", () => {
  test("to a Scene column scrolls it beside the name column and marks every cell", () => {
    const { controller, host } = build("grid")

    choose(controller, "scene-2")

    // The column's left edge (500) minus the frozen name column (180) and the
    // breathing room the layout gives it (12).
    expect(controller.frameTarget.scrollLeft).toBe(308)
    expect(controller.tableTarget.querySelectorAll("th.is-jump-target-column").length).toBe(1)
    expect(controller.tableTarget.querySelectorAll("td.is-jump-target-column").length).toBe(2)
    expect(controller.statusTarget.hidden).toBe(false)
    expect(controller.statusTarget.textContent).toBe("Jumped to Scene 2 · Scene two.")

    controller.disconnect()
    host.remove()
  })

  test("to a Character marks its row and scrolls the page below the navbar and header", () => {
    const { controller, host } = build("grid")

    choose(controller, "character-1")

    expect(controller.tableTarget.querySelector("tbody tr").classList.contains("is-jump-target")).toBe(true)
    // 850 (the row) less 50 (the fixed navbar), 35 (the sticky header), and 12.
    expect(scrolls.at(-1).top).toBe(753)
    expect(controller.statusTarget.textContent).toBe("Jumped to Mira.")

    controller.disconnect()
    host.remove()
  })

  test("to a Section marks and announces its first Scene", () => {
    const { controller, host } = build("grid")

    choose(controller, "section-1")

    expect(controller.tableTarget.querySelectorAll(".is-jump-target-column").length).toBe(3)
    expect(controller.frameTarget.scrollLeft).toBe(458)
    expect(controller.statusTarget.textContent).toBe("Jumped to Act One · first scene 3.")

    controller.disconnect()
    host.remove()
  })

  test("to a Scene in the matrix marks the row rather than a column", () => {
    const { controller, host } = build("matrix")

    choose(controller, "scene-2")

    expect(controller.tableTarget.querySelector('tr[data-jump-row="2"]').classList.contains("is-jump-target")).toBe(true)
    expect(controller.tableTarget.querySelectorAll(".is-jump-target-column").length).toBe(0)
    expect(controller.statusTarget.textContent).toBe("Jumped to Scene 2 · Scene two.")

    controller.disconnect()
    host.remove()
  })

  test("to the start clears the mark and the sentence and returns both axes", () => {
    const { controller, host } = build("grid")
    choose(controller, "scene-2")
    expect(controller.frameTarget.scrollLeft).toBe(308)

    choose(controller, "start")

    expect(controller.frameTarget.scrollLeft).toBe(0)
    expect(controller.tableTarget.querySelectorAll(".is-jump-target, .is-jump-target-column").length).toBe(0)
    expect(controller.statusTarget.hidden).toBe(true)
    expect(controller.statusTarget.textContent).toBe("")
    // The card is scrolled below the navbar, without the header row's offset:
    // 200 less 50 (navbar) and 12.
    expect(scrolls.at(-1).top).toBe(138)

    controller.disconnect()
    host.remove()
  })
})
