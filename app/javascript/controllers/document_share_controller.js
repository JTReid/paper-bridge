import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["documentId", "modal", "recipientEmail", "selectedSummary"]

  // Each email shares only the document whose share button was clicked.
  open(event) {
    event.preventDefault()

    this.documentIdTarget.value = event.params.documentId
    this.selectedSummaryTarget.textContent = event.params.documentTitle
    this.modalTarget.classList.remove("hidden")
    this.modalTarget.setAttribute("aria-hidden", "false")
    document.body.classList.add("overflow-hidden")
    this.focusRecipientField()
  }

  close(event) {
    event?.preventDefault()

    this.modalTarget.classList.add("hidden")
    this.modalTarget.setAttribute("aria-hidden", "true")
    document.body.classList.remove("overflow-hidden")
  }

  closeOnBackdrop(event) {
    if (event.target === this.modalTarget || event.target.dataset.documentShareBackdrop === "true") {
      this.close(event)
    }
  }

  keepOpen(event) {
    event.stopPropagation()
  }

  selectRecipient(event) {
    if (event.target.value) {
      this.recipientEmailTarget.value = event.target.value
      this.recipientEmailTarget.focus()
    }
  }

  closeWithKeyboard(event) {
    if (event.key === "Escape" && !this.modalTarget.classList.contains("hidden")) {
      this.close(event)
    }
  }

  disconnect() {
    document.body.classList.remove("overflow-hidden")
  }

  focusRecipientField() {
    this.modalTarget.querySelector("input[type='email']")?.focus()
  }
}
