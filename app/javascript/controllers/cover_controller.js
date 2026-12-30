import { Controller } from "@hotwired/stimulus"

// Catalogs sometimes link to covers that don't exist. Hiding the broken image
// reveals the plain cover drawn underneath it.
export default class extends Controller {
  static targets = [ "image" ]

  imageTargetConnected(image) {
    if (image.complete && image.naturalWidth === 0) this.hide({ currentTarget: image })
  }

  hide({ currentTarget }) {
    currentTarget.hidden = true
  }
}
