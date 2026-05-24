import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { target: Number }

  connect() {
    const end = this.targetValue || 0
    if (end === 0) {
      this.element.textContent = "0"
      return
    }

    const duration = 1200 // 1.2 seconds count duration
    let startTimestamp = null

    const step = (timestamp) => {
      if (!startTimestamp) startTimestamp = timestamp
      const progress = timestamp - startTimestamp
      const percentage = Math.min(progress / duration, 1)
      
      // Use easeOutQuad curve for a premium progressive slow down
      const easePercentage = percentage * (2 - percentage)
      const current = Math.floor(easePercentage * end)
      
      this.element.textContent = current

      if (progress < duration) {
        window.requestAnimationFrame(step)
      } else {
        this.element.textContent = end
      }
    }

    window.requestAnimationFrame(step)
  }
}
