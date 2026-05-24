import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "btn", "tab" ]
  static classes = [ "activeTab" ]

  connect() {
    // Activate the first tab on load
    this.showTab(0)
  }

  switch(event) {
    event.preventDefault()
    const index = parseInt(event.currentTarget.dataset.index || 0)
    this.showTab(index)
  }

  showTab(selectedIndex) {
    const activeClasses = this.hasActiveTabClass ? this.activeTabClasses : ["border-violet-500", "text-white"]

    this.btnTargets.forEach((btn, index) => {
      if (index === selectedIndex) {
        btn.classList.add(...activeClasses)
      } else {
        btn.classList.remove(...activeClasses)
      }
    })

    this.tabTargets.forEach((tab, index) => {
      if (index === selectedIndex) {
        tab.classList.remove("hidden")
        tab.style.opacity = "0"
        tab.style.transition = "opacity 200ms ease-out"
        // Force reflow
        void tab.offsetWidth
        tab.style.opacity = "1"
      } else {
        tab.classList.add("hidden")
      }
    })
  }
}
