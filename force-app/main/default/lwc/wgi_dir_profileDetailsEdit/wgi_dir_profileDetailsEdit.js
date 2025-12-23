import { LightningElement, api } from 'lwc';

export default class Wgi_dir_profileDetailsEdit extends LightningElement {
  @api contactId;
  saving = false;

  handleCancel() {
    this.tellParent('cancel');
  }
  
  handleSubmit() {
    this.saving = true;
    this.tellParent('submit');
  }
  
  handleSuccess() {
    this.tellParent('success');
  }
  
  handleError() {
    this.saving = false;
    this.tellParent('error');
  }
  
  tellParent(type, message) {
    debugger;
    const evt = new CustomEvent(type, {
      detail: message
    });
    this.dispatchEvent(evt);
  }
}