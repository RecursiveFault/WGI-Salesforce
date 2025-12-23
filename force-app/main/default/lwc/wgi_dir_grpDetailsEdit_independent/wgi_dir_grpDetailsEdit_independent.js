import { LightningElement, api } from 'lwc';

export default class Wgi_dir_grpDetailsEdit_independent extends LightningElement {
  @api groupSeason;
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
    const evt = new CustomEvent(type, {
      detail: message
    });
    this.dispatchEvent(evt);
  }
}