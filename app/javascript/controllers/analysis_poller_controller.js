import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  connect() {
    this.startPolling()
  }

  disconnect() {
    this.stopPolling()
  }

  startPolling() {
    this.timer = setInterval(() => {
      this.checkStatus()
    }, 2500) // Poll every 2.5 seconds
  }

  stopPolling() {
    if (this.timer) {
      clearInterval(this.timer)
    }
  }

  checkStatus() {
    fetch(this.urlValue, {
      headers: {
        "Accept": "application/json"
      }
    })
    .then(response => {
      if (!response.ok) throw new Error("HTTP error " + response.status)
      return response.json()
    })
    .then(data => {
      if (data.analyzed === true) {
        this.stopPolling()
        
        // Refresh with Turbo or window location
        if (window.Turbo) {
          window.Turbo.visit(window.location.href, { action: "replace" })
        } else {
          window.location.reload()
        }
      }
    })
    .catch(error => {
      console.warn("Polling error (might be database locking or network load):", error)
    })
  }
}
