import { LightningElement, api } from 'lwc';
import getGroupRequirements from '@salesforce/apex/WGI_Directors_Controller.getRequirements';
import getJudgeRequirements from '@salesforce/apex/WGI_Judges_Controller.getRequirements';

export default class Wgi_portal_checklistWrapper extends LightningElement {
  @api type;
  @api recordId;
  @api css_class;

  isLoading;
  checklistItems;

  connectedCallback() {
    if (this.type == 'Group') {
      this.loadGroupData();
    } else if (this.type === 'Judge') {
      this.loadJudgeData();
    }
  }

  loadGroupData() {
    this.isLoading = true;

    getGroupRequirements({recordId: this.recordId})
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
  
  loadJudgeData() {
    this.isLoading = true;
    
    getJudgeRequirements()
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