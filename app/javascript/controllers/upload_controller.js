import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "input", "dropzone", "defaultState", "fileInfoState", "fileName", "fileSize" ]

  connect() {
    this.dropzoneTarget.addEventListener("dragover", this.dragOver.bind(this))
    this.dropzoneTarget.addEventListener("dragleave", this.dragLeave.bind(this))
    this.dropzoneTarget.addEventListener("drop", this.drop.bind(this))
  }

  dragOver(e) {
    e.preventDefault()
    this.dropzoneTarget.classList.add("border-violet-500/50", "bg-violet-500/[0.03]")
  }

  dragLeave(e) {
    e.preventDefault()
    this.dropzoneTarget.classList.remove("border-violet-500/50", "bg-violet-500/[0.03]")
  }

  drop(e) {
    e.preventDefault()
    this.dropzoneTarget.classList.remove("border-violet-500/50", "bg-violet-500/[0.03]")
    
    if (e.dataTransfer.files.length > 0) {
      this.inputTarget.files = e.dataTransfer.files
      this.fileSelected()
    }
  }

  fileSelected() {
    const file = this.inputTarget.files[0]
    if (file) {
      this.fileNameTarget.textContent = file.name
      this.fileSizeTarget.textContent = this.formatBytes(file.size)
      
      this.defaultStateTarget.classList.add("hidden")
      this.fileInfoStateTarget.classList.remove("hidden")
    }
  }

  removeFile(e) {
    e.preventDefault()
    e.stopPropagation()
    
    this.inputTarget.value = ""
    this.defaultStateTarget.classList.remove("hidden")
    this.fileInfoStateTarget.classList.add("hidden")
  }

  formatBytes(bytes, decimals = 2) {
    if (bytes === 0) return '0 Bytes'
    const k = 1024
    const dm = decimals < 0 ? 0 : decimals
    const sizes = ['Bytes', 'KB', 'MB', 'GB']
    const i = Math.floor(Math.log(bytes) / Math.log(k))
    return parseFloat((bytes / Math.pow(k, i)).toFixed(dm)) + ' ' + sizes[i]
  }
}
