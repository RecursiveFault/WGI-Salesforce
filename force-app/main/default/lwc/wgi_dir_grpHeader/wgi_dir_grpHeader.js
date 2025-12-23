import { LightningElement, api } from 'lwc';
import getGroupNameFromGroupSeason from '@salesforce/apex/WGI_Directors_Controller.getGroupNameFromGroupSeason';

export default class Wgi_dir_grpHeader extends LightningElement {
  @api recordId;
  @api css_class;

  groupName;
  groupDivision;

  connectedCallback() {
    getGroupNameFromGroupSeason({recordId: this.recordId})
    .then(res => {
      this.groupName = res.substring(0, res.indexOf(':'));
      this.groupDivision = res.substring(res.indexOf(':') + 1);
    })
  }
}