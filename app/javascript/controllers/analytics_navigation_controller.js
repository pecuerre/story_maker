import { Controller } from "@hotwired/stimulus"
import { t } from "i18n"

// The navigator above the Appearance grid and the Scene matrix.
//
// The page is complete before this controller connects: every row, column, and
// option is server-rendered, and the sticky header row is CSS. What is left is
// what only the browser knows — where a chosen record sits in a table wider and
// taller than the viewport, and how much of it is outside the frame — so this
// controller scrolls, marks the target, and fills the two live regions.
//
// A jump is a read. It never filters, hides, reorders, or writes a URL, because
// the whole Story at once is the page's contract: a narrowed grid or matrix
// would be a different page. `start` is the one option that selects nothing; it
// returns the table and the page to their beginning.
export default class extends Controller {
  static targets = [ "select", "frame", "table", "status", "hint", "shell" ]
  static values = { view: String }

  connect() {
    // One bound function for all three listeners, so disconnect removes exactly
    // what connect added even when Turbo restores the page from its cache.
    this.updateReadout = this.updateReadout.bind(this)

    window.addEventListener("scroll", this.updateReadout, { passive: true })
    window.addEventListener("resize", this.updateReadout)
    // A scroll event does not bubble, so the frame is listened to directly.
    this.frameTarget.addEventListener("scroll", this.updateReadout, { passive: true })

    this.updateReadout()
  }

  disconnect() {
    window.removeEventListener("scroll", this.updateReadout)
    window.removeEventListener("resize", this.updateReadout)
    this.frameTarget?.removeEventListener("scroll", this.updateReadout)
  }

  jump() {
    // The option at `selectedIndex`, not `selectedOptions[0]`: the two agree in
    // a browser, and the index is the one property every DOM implementation
    // updates when a reader chooses an option.
    const option = this.selectTarget.options[this.selectTarget.selectedIndex]
    const kind = option?.dataset.jumpKind
    this.clearTargets()

    if (!kind) {
      this.hideStatus()
      this.frameTarget.scrollLeft = 0
      this.scrollPageTo(this.element)
      this.updateReadout()
      return
    }

    const id = option.dataset.jumpId
    this.markTarget(kind, id)
    this.scrollToTarget(kind, id)
    this.announce(kind, option)
    this.updateReadout()
  }

  // In the grid a Scene is a column and a Character is a row; in the matrix
  // every jump target is a row, because its rows are the Scenes and a Section
  // jumps to its first one. A Section in the grid jumps to its first Scene's
  // column, the same target as that Scene.
  markTarget(kind, id) {
    const column = this.viewValue === "grid" && (kind === "scene" || kind === "section")
    if (column) {
      this.tableTarget.querySelectorAll(`[data-jump-column="${id}"]`).forEach((cell) => {
        cell.classList.add("is-jump-target-column")
      })
      return
    }

    this.tableTarget.querySelector(`tr[data-jump-row="${id}"]`)?.classList.add("is-jump-target")
  }

  scrollToTarget(kind, id) {
    if (this.viewValue === "grid" && (kind === "scene" || kind === "section")) {
      this.scrollToColumn(id)
    } else {
      this.scrollToRow(id)
    }
  }

  // The Scene column is placed beside the sticky Character/Scene column rather
  // than under it, so the reader sees the target and the name it belongs to.
  // Scrolling left is allowed to clamp at zero: the first columns are already
  // in view, and a negative scroll would be no movement at all.
  scrollToColumn(id) {
    const header = this.tableTarget.querySelector(`thead th[data-jump-column="${id}"]`)
    if (!header) return

    const nameColumn = this.tableTarget.querySelector("tbody th")
    const nameWidth = nameColumn ? nameColumn.getBoundingClientRect().width : 0
    const frame = this.frameTarget
    const left = header.getBoundingClientRect().left - frame.getBoundingClientRect().left + frame.scrollLeft

    frame.scrollLeft = Math.max(0, left - nameWidth - 12)
  }

  // The row is placed below the fixed navbar and the sticky header row. Both
  // offsets are measured rather than assumed: the header row is the table's own
  // and the navbar's height is the shell's, and a page rendered at a different
  // text size must still land on the row rather than behind either.
  scrollToRow(id) {
    const row = this.tableTarget.querySelector(`tr[data-jump-row="${id}"]`)
    if (!row) return

    const header = this.tableTarget.querySelector("thead")
    this.scrollPageTo(row, header ? header.getBoundingClientRect().height : 0)
  }

  // `offset` is whatever else covers the page above the table: the sticky header
  // row for a row target, nothing for the card itself.
  scrollPageTo(element, offset = 0) {
    const navbar = document.querySelector(".navbar")
    const top =
      element.getBoundingClientRect().top + window.scrollY -
      (navbar ? navbar.getBoundingClientRect().height : 0) -
      offset -
      12

    window.scrollTo({ top: Math.max(0, top), behavior: this.scrollBehavior })
  }

  announce(kind, option) {
    const name = option.dataset.jumpName
    const position = option.dataset.jumpPosition

    let text
    if (kind === "character") {
      text = t("analytics_navigation.jumped_character", { name })
    } else if (kind === "scene") {
      text = t("analytics_navigation.jumped_scene", { position, name })
    } else {
      text = t("analytics_navigation.jumped_section", {
        section: option.dataset.jumpSection,
        position
      })
    }

    // Set the sentence before revealing the region: a reader who hears it needs
    // the whole sentence, and a region hidden while it changes can be skipped.
    this.statusTarget.textContent = text
    this.statusTarget.hidden = false
  }

  hideStatus() {
    this.statusTarget.hidden = true
    this.statusTarget.textContent = ""
  }

  clearTargets() {
    this.tableTarget.querySelectorAll(".is-jump-target, .is-jump-target-column").forEach((cell) => {
      cell.classList.remove("is-jump-target")
      cell.classList.remove("is-jump-target-column")
    })
  }

  // The readout counts what is outside the frame rather than the table's totals,
  // which the summary line already states. A column is "more" when any part of
  // it is past the right edge: a half-visible Scene still has to be scrolled to.
  // Rows are counted against the viewport's bottom, because the page, not the
  // frame, is what scrolls vertically.
  updateReadout() {
    const frame = this.frameTarget
    const table = this.tableTarget
    if (!frame || !table) return

    const frameRight = frame.getBoundingClientRect().right - 2
    const viewportBottom = window.innerHeight - 2

    const moreColumns = [ ...table.querySelectorAll("thead th") ]
      .filter((header) => header.cellIndex > 0 && header.getBoundingClientRect().right > frameRight)
      .length
    const moreRows = [ ...table.querySelectorAll("tbody tr[data-jump-row]") ]
      .filter((row) => row.getBoundingClientRect().bottom > viewportBottom)
      .length

    const parts = []
    if (moreColumns > 0) {
      parts.push(this.viewValue === "grid"
        ? t("analytics_navigation.more_scenes_right", { count: moreColumns })
        : t("analytics_navigation.more_columns_right", { count: moreColumns }))
    }
    if (moreRows > 0) {
      parts.push(this.viewValue === "grid"
        ? t("analytics_navigation.more_characters_below", { count: moreRows })
        : t("analytics_navigation.more_scenes_below", { count: moreRows }))
    }

    this.hintTarget.textContent = parts.length > 0
      ? parts.join(" · ")
      : t("analytics_navigation.all_in_view")

    this.shellTarget.dataset.edge =
      frame.scrollLeft + frame.clientWidth >= frame.scrollWidth - 1 ? "" : "end"
  }

  get scrollBehavior() {
    const reduced = typeof window.matchMedia === "function" &&
      window.matchMedia("(prefers-reduced-motion: reduce)").matches
    return reduced ? "auto" : "smooth"
  }
}
