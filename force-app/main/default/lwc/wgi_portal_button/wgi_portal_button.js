import { LightningElement, api } from 'lwc';

export default class Wgi_portal_button extends LightningElement {
  @api buttonLabel;
  @api buttonDestination;
  @api openNewTab;

  handleClick() {
    if (this.openNewTab) {
      window.open(this.buttonDestination);
    } else {
      window.location.href = this.buttonDestination;
    }
  }
}