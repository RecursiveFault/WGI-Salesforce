import { LightningElement, api } from 'lwc';
import getRequirements from '@salesforce/apex/WGI_Directors_Controller.getRequirements';

export default class Wgi_dir_checklistWrapper extends LightningElement {
  @api recordId;
  @api css_class;

  isLoading;
  checklistItems;

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    this.isLoading = true;

    getRequirements({recordId: this.recordId})
      .then(res => {
        this.checklistItems = res;
      })
      .catch(error => {
        console.error('ERROR getRequirements', error);
      })
      .finally(() => {
        this.isLoading = false;
      });
  }
}