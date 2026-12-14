import { beforeEach, describe, expect, test } from "bun:test"
import TimelineController from "../../app/javascript/controllers/timeline_controller"

// The Timeline view draws its edges itself, so the drawn geometry is the only
// thing a client can get wrong here. Every node is found by id in the
// server-rendered view, which is why an edge whose node is missing must be
// skipped instead of throwing.
function build(edges) {
  const host = document.createElement("div")
  host.innerHTML = `
    <svg data-timeline-target="svg"></svg>
    <div data-timeline-target="track">
      <button id="timeline-event-1">one</button>
      <button id="timeline-event-2">two</button>
    </div>
  `
  document.body.append(host)

  const rect = (left, top, width, height) => ({ left, top, width, height, right: left + width, bottom: top + height })
  host.querySelector("[data-timeline-target='track']").getBoundingClientRect = () => rect(0, 0, 800, 200)
  host.querySelector("#timeline-event-1").getBoundingClientRect = () => rect(100, 20, 40, 40)
  host.querySelector("#timeline-event-2").getBoundingClientRect = () => rect(500, 120, 40, 40)

  const controller = new TimelineController()
  controller.element = host
  controller.edgesValue = edges
  controller.hasSvgTarget = true
  controller.svgTarget = host.querySelector("svg")
  controller.hasTrackTarget = true
  controller.trackTarget = host.querySelector("[data-timeline-target='track']")
  return { controller, host, svg: controller.svgTarget }
}

function sized(element, sizes) {
  for (const [ name, value ] of Object.entries(sizes)) {
    Object.defineProperty(element, name, { configurable: true, value })
  }
  return element
}

function buildPanZoom({ contentHeight = 800 } = {}) {
  const host = document.createElement("div")
  host.innerHTML = `
    <div data-timeline-target="viewport" tabindex="0">
      <div data-timeline-target="canvas">
        <div data-timeline-target="track">
          <svg data-timeline-target="svg"></svg>
          <button id="timeline-event-1" data-event-id="1">one</button>
          <button id="timeline-event-2" data-event-id="2">two</button>
        </div>
      </div>
    </div>
    <span data-timeline-target="zoomReadout"></span>
  `
  document.body.append(host)

  const rect = (left, top, width, height) => ({ left, top, width, height, right: left + width, bottom: top + height })
  const viewport = host.querySelector("[data-timeline-target='viewport']")
  const canvas = host.querySelector("[data-timeline-target='canvas']")
  const track = host.querySelector("[data-timeline-target='track']")
  const svg = host.querySelector("[data-timeline-target='svg']")
  const readout = host.querySelector("[data-timeline-target='zoomReadout']")

  sized(viewport, { clientWidth: 800, clientHeight: 400, clientLeft: 0, clientTop: 0 })
  sized(canvas, { offsetWidth: 800, offsetHeight: contentHeight })
  sized(track, { offsetHeight: contentHeight })
  viewport.getBoundingClientRect = () => rect(0, 0, 800, 400)
  readout.textContent = "100%"

  const controller = new TimelineController()
  controller.element = host
  controller.edgesValue = []
  controller.hasSvgTarget = true
  controller.svgTarget = svg
  controller.hasTrackTarget = true
  controller.trackTarget = track
  controller.hasViewportTarget = true
  controller.viewportTarget = viewport
  controller.hasCanvasTarget = true
  controller.canvasTarget = canvas
  controller.hasZoomReadoutTarget = true
  controller.zoomReadoutTarget = readout
  return { controller, host, viewport, canvas, track, svg, readout }
}

function keyboardEvent(key, extra = {}) {
  return {
    key,
    shiftKey: false,
    prevented: false,
    preventDefault() {
      this.prevented = true
    },
    ...extra
  }
}

beforeEach(() => {
  document.body.innerHTML = ""
})

describe("timeline drawing", () => {
  test("a sequence edge is a solid arrow from the first node to the second", () => {
    const { controller, svg } = build([ { from: 1, to: 2, kind: "sequence" } ])

    controller.draw()

    expect(svg.getAttribute("width")).toBe("800")
    expect(svg.getAttribute("height")).toBe("200")
    const line = svg.querySelector("line")
    expect(line.getAttribute("x1")).toBe("120")
    expect(line.getAttribute("y1")).toBe("40")
    expect(line.getAttribute("x2")).toBe("520")
    expect(line.getAttribute("y2")).toBe("140")
    expect(line.getAttribute("class")).toBe("timeline-edge timeline-edge-sequence")
    expect(line.getAttribute("marker-end")).toBe("url(#timeline-arrow-sequence)")
    expect(line.getAttribute("marker-start")).toBeNull()
  })

  test("a simultaneous edge is drawn at both ends", () => {
    const { controller, svg } = build([ { from: 2, to: 1, kind: "simultaneous" } ])

    controller.draw()

    const line = svg.querySelector("line")
    expect(line.getAttribute("class")).toBe("timeline-edge timeline-edge-simultaneous")
    expect(line.getAttribute("marker-start")).toBe("url(#timeline-arrow-simultaneous)")
    expect(line.getAttribute("marker-end")).toBe("url(#timeline-arrow-simultaneous)")
  })

  test("an edge whose node is not on the page is skipped", () => {
    const { controller, svg } = build([
      { from: 1, to: 99, kind: "sequence" },
      { from: 98, to: 2, kind: "sequence" },
      { from: 1, to: 2, kind: "sequence" }
    ])

    controller.draw()

    expect(svg.querySelectorAll("line")).toHaveLength(1)
  })

  test("a redraw replaces the previous edges instead of stacking them", () => {
    const { controller, svg } = build([ { from: 1, to: 2, kind: "sequence" } ])

    controller.draw()
    controller.draw()

    expect(svg.querySelectorAll("line")).toHaveLength(1)
    expect(svg.querySelectorAll("defs")).toHaveLength(1)
  })

  test("the arrow markers are a static string, never interpolated data", () => {
    const { controller } = build([])

    expect(controller.markerDefs()).toContain('<marker id="timeline-arrow-sequence"')
    expect(controller.markerDefs()).toContain('<marker id="timeline-arrow-simultaneous"')
    expect(controller.markerDefs()).not.toContain("${")
  })

  test("a page without the drawn targets draws nothing and does not throw", () => {
    const controller = new TimelineController()
    controller.hasSvgTarget = false
    controller.hasTrackTarget = false

    expect(() => controller.draw()).not.toThrow()
  })
})

describe("timeline pan and zoom", () => {
  test("zoom buttons scale around the viewport centre and update the readout", () => {
    const { controller, canvas, readout } = buildPanZoom()

    controller.zoomIn()

    expect(readout.textContent).toBe("110%")
    expect(canvas.style.getPropertyValue("--inv")).toBe(String(1 / 1.1))
    expect(canvas.style.transform).toBe("translate(-40.00px, -20.00px) scale(1.1)")
  })

  test("zoom is clamped to its range and reset returns to 100% at the top", () => {
    const { controller, canvas, readout } = buildPanZoom()

    for (let index = 0; index < 10; index++) controller.zoomOut()
    expect(readout.textContent).toBe("80%")
    expect(controller.zoom).toBe(0.8)

    for (let index = 0; index < 20; index++) controller.zoomIn()
    expect(readout.textContent).toBe("160%")
    expect(controller.zoom).toBe(1.6)

    controller.resetView()
    expect(readout.textContent).toBe("100%")
    expect(canvas.style.transform).toBe("translate(0.00px, 0.00px) scale(1)")
  })

  test("panning clamps to the content edges", () => {
    const { controller, canvas } = buildPanZoom()

    controller.panY = 500
    controller.applyTransform()
    expect(canvas.style.transform).toBe("translate(0.00px, 0.00px) scale(1)")

    controller.panY = -2000
    controller.applyTransform()
    expect(canvas.style.transform).toBe("translate(0.00px, -400.00px) scale(1)")
  })

  test("keyboard arrows pan, plus and minus zoom, and 0 resets", () => {
    const { controller, canvas, readout } = buildPanZoom()

    const down = keyboardEvent("ArrowDown")
    controller.keydown(down)
    expect(down.prevented).toBe(true)
    expect(controller.panY).toBe(-40)

    controller.keydown(keyboardEvent("ArrowDown", { shiftKey: true }))
    expect(controller.panY).toBe(-160)

    controller.keydown(keyboardEvent("+"))
    expect(readout.textContent).toBe("110%")

    controller.keydown(keyboardEvent("0"))
    expect(readout.textContent).toBe("100%")
    expect(canvas.style.transform).toBe("translate(0.00px, 0.00px) scale(1)")
  })

  test("a pointer drag pans after the threshold and guards the following click", () => {
    const { controller, viewport } = buildPanZoom()

    controller.pointerDown({ pointerType: "mouse", button: 0, pointerId: 1, clientX: 100, clientY: 100 })
    controller.pointerMove({ pointerId: 1, clientX: 100, clientY: 101, preventDefault() {} })
    expect(controller.panY).toBe(0)
    expect(controller.suppressClick).toBe(false)

    controller.pointerMove({ pointerId: 1, clientX: 100, clientY: 40, preventDefault() {} })
    expect(controller.panY).toBe(-60)
    expect(controller.suppressClick).toBe(true)
    expect(viewport.classList.contains("is-panning")).toBe(true)

    controller.pointerEnd({ pointerId: 1 })
    expect(viewport.classList.contains("is-panning")).toBe(false)

    const click = {
      prevented: false,
      stopped: false,
      preventDefault() {
        this.prevented = true
      },
      stopPropagation() {
        this.stopped = true
      }
    }
    controller.guardClick(click)
    expect(click.prevented).toBe(true)
    expect(click.stopped).toBe(true)
    expect(controller.suppressClick).toBe(false)
  })

  test("pinch zoom scales around the midpoint and clamps at the maximum", () => {
    const { controller, readout } = buildPanZoom()

    controller.pointerDown({ pointerType: "touch", pointerId: 1, clientX: 100, clientY: 100 })
    controller.pointerDown({ pointerType: "touch", pointerId: 2, clientX: 200, clientY: 100 })
    controller.pointerMove({ pointerId: 2, clientX: 400, clientY: 100, preventDefault() {} })

    expect(controller.zoom).toBe(1.6)
    expect(readout.textContent).toBe("160%")
  })

  test("ctrl-wheel zooms around the pointer while a plain wheel is left to the page", () => {
    const { controller, readout } = buildPanZoom()
    const plain = { ctrlKey: false, metaKey: false, deltaY: -1, clientX: 200, clientY: 100, prevented: false, preventDefault() { this.prevented = true } }
    controller.wheel(plain)
    expect(plain.prevented).toBe(false)
    expect(readout.textContent).toBe("100%")

    const zoom = { ctrlKey: true, metaKey: false, deltaY: -1, clientX: 200, clientY: 100, prevented: false, preventDefault() { this.prevented = true } }
    controller.wheel(zoom)
    expect(zoom.prevented).toBe(true)
    expect(readout.textContent).toBe("110%")
  })

  test("the viewport height follows the wrapped track height", () => {
    const { controller, viewport } = buildPanZoom({ contentHeight: 600 })

    controller.sizeViewport()

    expect(viewport.style.getPropertyValue("--timeline-content-height")).toBe("600px")
  })

  test("edges are drawn in track coordinates while the canvas is transformed", () => {
    const { controller, track, svg, viewport } = buildPanZoom()
    controller.edgesValue = [ { from: 1, to: 2, kind: "sequence" } ]
    controller.zoom = 1.5
    controller.panX = -30
    controller.panY = -20

    const rect = (left, top, width, height) => ({ left, top, width, height, right: left + width, bottom: top + height })
    // A 1.5x canvas scaled around the top-left, with the 800x200 track
    // appearing at (10, 20) and 1200x300 on screen.
    track.getBoundingClientRect = () => rect(10, 20, 1200, 300)
    document.getElementById("timeline-event-1").getBoundingClientRect = () => rect(170, 60, 40, 40)
    document.getElementById("timeline-event-2").getBoundingClientRect = () => rect(770, 210, 40, 40)
    expect(viewport.classList.contains("is-ready")).toBe(false)

    controller.draw()

    expect(svg.getAttribute("width")).toBe("800")
    expect(svg.getAttribute("height")).toBe("200")
    const line = svg.querySelector("line")
    expect(line.getAttribute("x1")).toBe("120")
    expect(line.getAttribute("y1")).toBe("40")
    expect(line.getAttribute("x2")).toBe("520")
    expect(line.getAttribute("y2")).toBe("140")
  })
})
