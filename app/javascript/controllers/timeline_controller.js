import { Controller } from "@hotwired/stimulus"
import "bootstrap"

// Draws arrows between event nodes on the Timeline view: a solid arrow for
// "happens before/after" relations, and a dashed double-headed line for
// events marked as happening at the same time. Each node also shows a
// Bootstrap popover with event details on hover.
//
// The view sits in one bounded viewport: the layers and their SVG edge layer
// share a single canvas transform, while nodes and layer dots counter-scale to
// keep their built screen size. Panning is clamped to the content and every
// action has a pointer, touch, button, or keyboard path.
const ZOOM_MIN = 0.8
const ZOOM_MAX = 1.6
const ZOOM_STEP = 0.1
const PAN_STEP = 40
const PAN_STEP_LARGE = 120
const DRAG_THRESHOLD = 3

export default class extends Controller {
  static targets = [ "svg", "track", "node", "viewport", "canvas", "zoomReadout" ]
  static values = { edges: Array }

  zoom = 1
  panX = 0
  panY = 0
  pointers = new Map()
  drag = null
  pinch = null
  suppressClick = false

  connect() {
    this.zoom = 1
    this.panX = 0
    this.panY = 0
    this.clearPointers()

    this.layout = this.updateLayout.bind(this)
    window.addEventListener("resize", this.layout)

    if (this.hasTrackTarget && "ResizeObserver" in window) {
      this.resizeObserver = new ResizeObserver(this.layout)
      this.resizeObserver.observe(this.trackTarget)
    }

    if (this.hasViewportTarget) {
      const viewport = this.viewportTarget
      viewport.classList.add("is-ready")

      this.onPointerDown = this.pointerDown.bind(this)
      this.onWheel = this.wheel.bind(this)
      this.onKeyDown = this.keydown.bind(this)
      this.onClickCapture = this.guardClick.bind(this)
      this.onPointerMove = this.pointerMove.bind(this)
      this.onPointerEnd = this.pointerEnd.bind(this)
      this.onWindowBlur = this.clearPointers.bind(this)

      viewport.addEventListener("pointerdown", this.onPointerDown)
      viewport.addEventListener("wheel", this.onWheel, { passive: false })
      viewport.addEventListener("keydown", this.onKeyDown)
      viewport.addEventListener("click", this.onClickCapture, true)
      window.addEventListener("pointermove", this.onPointerMove)
      window.addEventListener("pointerup", this.onPointerEnd)
      window.addEventListener("pointercancel", this.onPointerEnd)
      window.addEventListener("blur", this.onWindowBlur)
    }

    this.popovers = this.nodeTargets.map((node) => new window.bootstrap.Popover(node))
    this.layout()
  }

  disconnect() {
    window.removeEventListener("resize", this.layout)
    this.resizeObserver?.disconnect()
    if (this.suppressClickTimer) window.clearTimeout(this.suppressClickTimer)

    if (this.hasViewportTarget) {
      const viewport = this.viewportTarget
      viewport.removeEventListener("pointerdown", this.onPointerDown)
      viewport.removeEventListener("wheel", this.onWheel)
      viewport.removeEventListener("keydown", this.onKeyDown)
      viewport.removeEventListener("click", this.onClickCapture, true)
      window.removeEventListener("pointermove", this.onPointerMove)
      window.removeEventListener("pointerup", this.onPointerEnd)
      window.removeEventListener("pointercancel", this.onPointerEnd)
      window.removeEventListener("blur", this.onWindowBlur)
    }

    this.popovers?.forEach((popover) => {
      popover.dispose()
    })
  }

  updateLayout() {
    if (!this.hasViewportTarget) {
      this.draw()
      return
    }
    this.sizeViewport()
    this.applyTransform()
    this.draw()
  }

  sizeViewport() {
    if (!this.hasViewportTarget || !this.hasTrackTarget) return
    this.viewportTarget.style.setProperty("--timeline-content-height", `${this.trackTarget.offsetHeight}px`)
  }

  applyTransform() {
    if (!this.hasViewportTarget || !this.hasCanvasTarget) return
    const viewport = this.viewportTarget
    const canvas = this.canvasTarget

    this.zoom = Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, Math.round((this.zoom ?? 1) * 100) / 100))
    const viewportWidth = viewport.clientWidth
    const viewportHeight = viewport.clientHeight
    const contentWidth = canvas.offsetWidth
    const contentHeight = canvas.offsetHeight
    if (!contentWidth || !contentHeight) return

    if (contentWidth * this.zoom <= viewportWidth) {
      this.panX = 0
    } else {
      const minX = viewportWidth - contentWidth * this.zoom
      this.panX = Math.min(0, Math.max(minX, this.panX))
    }

    if (contentHeight * this.zoom <= viewportHeight) {
      this.panY = 0
    } else {
      const minY = viewportHeight - contentHeight * this.zoom
      this.panY = Math.min(0, Math.max(minY, this.panY))
    }

    canvas.style.setProperty("--inv", String(1 / this.zoom))
    canvas.style.setProperty("--zoom", String(this.zoom))
    canvas.style.transform = `translate(${this.panX.toFixed(2)}px, ${this.panY.toFixed(2)}px) scale(${this.zoom})`
    if (this.hasZoomReadoutTarget) {
      this.zoomReadoutTarget.textContent = `${Math.round(this.zoom * 100)}%`
    }
  }

  zoomIn() {
    this.zoomAt(1)
  }

  zoomOut() {
    this.zoomAt(-1)
  }

  resetView() {
    this.zoom = 1
    this.panX = 0
    this.panY = 0
    this.applyTransform()
  }

  zoomAt(direction, anchorX, anchorY) {
    if (!this.hasViewportTarget) return
    const viewport = this.viewportTarget
    if (anchorX === undefined) anchorX = viewport.clientWidth / 2
    if (anchorY === undefined) anchorY = viewport.clientHeight / 2

    const oldZoom = this.zoom
    let nextZoom = Math.round((oldZoom + direction * ZOOM_STEP) * 100) / 100
    nextZoom = Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, nextZoom))
    if (nextZoom === oldZoom) return

    const logicalX = (anchorX - this.panX) / oldZoom
    const logicalY = (anchorY - this.panY) / oldZoom
    this.zoom = nextZoom
    this.panX = anchorX - logicalX * nextZoom
    this.panY = anchorY - logicalY * nextZoom
    this.applyTransform()
  }

  viewportPoint(clientX, clientY) {
    const viewport = this.viewportTarget
    const rect = viewport.getBoundingClientRect()
    return {
      x: clientX - rect.left - (viewport.clientLeft || 0),
      y: clientY - rect.top - (viewport.clientTop || 0)
    }
  }

  pointerDown(event) {
    if (!this.hasViewportTarget) return
    if (event.pointerType === "mouse" && event.button !== 0) return
    this.pointers.set(event.pointerId, { x: event.clientX, y: event.clientY })

    if (this.pointers.size === 1) {
      this.drag = {
        pointerId: event.pointerId,
        x: event.clientX,
        y: event.clientY,
        panX: this.panX,
        panY: this.panY,
        moved: false
      }
      this.pinch = null
    } else if (this.pointers.size === 2) {
      const points = [ ...this.pointers.values() ]
      const point = this.viewportPoint(
        (points[0].x + points[1].x) / 2,
        (points[0].y + points[1].y) / 2
      )
      this.pinch = {
        distance: Math.max(1, Math.hypot(points[1].x - points[0].x, points[1].y - points[0].y)),
        zoom: this.zoom,
        logicalX: (point.x - this.panX) / this.zoom,
        logicalY: (point.y - this.panY) / this.zoom
      }
      this.drag = null
      this.suppressClick = true
    }
  }

  pointerMove(event) {
    if (!this.pointers.has(event.pointerId)) return
    this.pointers.set(event.pointerId, { x: event.clientX, y: event.clientY })
    if (!this.hasViewportTarget) return

    if (this.pointers.size >= 2 && this.pinch) {
      const points = [ ...this.pointers.values() ].slice(0, 2)
      const distance = Math.max(1, Math.hypot(points[1].x - points[0].x, points[1].y - points[0].y))
      const point = this.viewportPoint(
        (points[0].x + points[1].x) / 2,
        (points[0].y + points[1].y) / 2
      )
      let nextZoom = Math.round(this.pinch.zoom * (distance / this.pinch.distance) * 100) / 100
      nextZoom = Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, nextZoom))
      this.zoom = nextZoom
      this.panX = point.x - this.pinch.logicalX * nextZoom
      this.panY = point.y - this.pinch.logicalY * nextZoom
      this.applyTransform()
      event.preventDefault()
      return
    }

    if (this.pointers.size === 1 && this.drag && this.drag.pointerId === event.pointerId) {
      const moveX = event.clientX - this.drag.x
      const moveY = event.clientY - this.drag.y
      if (!this.drag.moved && Math.hypot(moveX, moveY) > DRAG_THRESHOLD) {
        this.drag.moved = true
        this.suppressClick = true
        this.viewportTarget.classList.add("is-panning")
      }
      if (this.drag.moved) {
        this.panX = this.drag.panX + moveX
        this.panY = this.drag.panY + moveY
        this.applyTransform()
        event.preventDefault()
      }
    }
  }

  pointerEnd(event) {
    if (!this.pointers.has(event.pointerId)) return
    this.pointers.delete(event.pointerId)
    if (this.pointers.size === 0) {
      this.drag = null
      this.pinch = null
      if (this.hasViewportTarget) this.viewportTarget.classList.remove("is-panning")
      // Let the click that follows this pointerup be guarded, then clear it.
      this.suppressClickTimer = window.setTimeout(() => {
        this.suppressClick = false
      }, 0)
    } else if (this.pointers.size === 1) {
      const remainingId = [ ...this.pointers.keys() ][0]
      const remaining = this.pointers.get(remainingId)
      this.pinch = null
      this.drag = {
        pointerId: remainingId,
        x: remaining.x,
        y: remaining.y,
        panX: this.panX,
        panY: this.panY,
        moved: true
      }
    }
  }

  clearPointers() {
    if (this.pointers) this.pointers.clear()
    this.drag = null
    this.pinch = null
    if (this.hasViewportTarget) this.viewportTarget.classList.remove("is-panning")
  }

  guardClick(event) {
    if (!this.suppressClick) return
    event.preventDefault()
    event.stopPropagation()
    this.suppressClick = false
  }

  wheel(event) {
    if (!(event.ctrlKey || event.metaKey)) return
    if (!this.hasViewportTarget) return
    event.preventDefault()
    const point = this.viewportPoint(event.clientX, event.clientY)
    this.zoomAt(event.deltaY < 0 ? 1 : -1, point.x, point.y)
  }

  keydown(event) {
    if (!this.hasViewportTarget) return
    const step = event.shiftKey ? PAN_STEP_LARGE : PAN_STEP

    if (event.key === "ArrowLeft") {
      this.panX += step
    } else if (event.key === "ArrowRight") {
      this.panX -= step
    } else if (event.key === "ArrowUp") {
      this.panY += step
    } else if (event.key === "ArrowDown") {
      this.panY -= step
    } else if (event.key === "+" || event.key === "=") {
      event.preventDefault()
      this.zoomAt(1)
      return
    } else if (event.key === "-" || event.key === "_") {
      event.preventDefault()
      this.zoomAt(-1)
      return
    } else if (event.key === "0" || event.key === "Home") {
      this.zoom = 1
      this.panX = 0
      this.panY = 0
    } else {
      return
    }

    event.preventDefault()
    this.applyTransform()
  }

  draw() {
    if (!this.hasSvgTarget || !this.hasTrackTarget) return

    const svg = this.svgTarget
    const trackRect = this.trackTarget.getBoundingClientRect()
    const scale = this.hasViewportTarget ? (this.zoom || 1) : 1

    svg.setAttribute("width", trackRect.width / scale)
    svg.setAttribute("height", trackRect.height / scale)
    svg.innerHTML = this.markerDefs()

    this.edgesValue.forEach((edge) => {
      const fromEl = document.getElementById(`timeline-event-${edge.from}`)
      const toEl = document.getElementById(`timeline-event-${edge.to}`)
      if (!fromEl || !toEl) return

      const fromRect = fromEl.getBoundingClientRect()
      const toRect = toEl.getBoundingClientRect()

      const x1 = (fromRect.left + fromRect.width / 2 - trackRect.left) / scale
      const y1 = (fromRect.top + fromRect.height / 2 - trackRect.top) / scale
      const x2 = (toRect.left + toRect.width / 2 - trackRect.left) / scale
      const y2 = (toRect.top + toRect.height / 2 - trackRect.top) / scale

      svg.appendChild(this.buildLine(x1, y1, x2, y2, edge.kind))
    })
  }

  buildLine(x1, y1, x2, y2, kind) {
    const line = document.createElementNS("http://www.w3.org/2000/svg", "line")
    line.setAttribute("x1", x1)
    line.setAttribute("y1", y1)
    line.setAttribute("x2", x2)
    line.setAttribute("y2", y2)

    if (kind === "simultaneous") {
      line.setAttribute("class", "timeline-edge timeline-edge-simultaneous")
      line.setAttribute("marker-start", "url(#timeline-arrow-simultaneous)")
      line.setAttribute("marker-end", "url(#timeline-arrow-simultaneous)")
    } else {
      line.setAttribute("class", "timeline-edge timeline-edge-sequence")
      line.setAttribute("marker-end", "url(#timeline-arrow-sequence)")
    }

    return line
  }

  markerDefs() {
    return `
      <defs>
        <marker id="timeline-arrow-sequence" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
          <path d="M 0 0 L 10 5 L 0 10 z" class="timeline-arrow-head timeline-arrow-head-sequence"></path>
        </marker>
        <marker id="timeline-arrow-simultaneous" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
          <path d="M 0 0 L 10 5 L 0 10 z" class="timeline-arrow-head timeline-arrow-head-simultaneous"></path>
        </marker>
      </defs>
    `
  }
}
