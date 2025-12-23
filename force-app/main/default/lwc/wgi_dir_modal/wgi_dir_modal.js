import { LightningElement, api } from "lwc";
const CSS_CLASS = "slds-hide";

export default class Wgi_dir_modal extends LightningElement {
  showModal = false;

  @api show() {
    this.showModal = true;
  }

  @api hide() {
    this.showModal = false;
  }

  /** Let parent know that dialog is closed (mainly by that cross button) so it can set proper variables if needed */
  handleDialogClose() {
    const closedialog = new CustomEvent("closedialog");
    this.dispatchEvent(closedialog);
    this.hide();
  }
}