import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.element.addEventListener("mousemove", this.handleMouseMove.bind(this))
  }

  disconnect() {
    this.element.removeEventListener("mousemove", this.handleMouseMove.bind(this))
  }

  handleMouseMove(event) {
    const cards = this.element.querySelectorAll(".glass-card")
    cards.forEach(card => {
      const rect = card.getBoundingClientRect()
      const x = event.clientX - rect.left
      const y = event.clientY - rect.top
      
      card.style.setProperty("--mouse-x", `${x}px`)
      card.style.setProperty("--mouse-y", `${y}px`)
    })
  }
}
