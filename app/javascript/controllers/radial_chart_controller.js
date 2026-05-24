import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "ring" ]
  static values = { percentage: Number }

  connect() {
    // Delay slightly to allow transition animation to trigger after rendering
    setTimeout(() => {
      const pct = this.percentageValue || 0
      this.ringTarget.setAttribute("stroke-dasharray", `${pct}, 100`)
    }, 150)
  }
}
