import { api } from 'lwc';
import Utils from 'c/utils';
import getStaffRoster from '@salesforce/apex/WGI_Directors_Controller.getStaffRoster';

export default class Wgi_dir_staffRoster extends Utils {
  @api recordId;

  staff = [];
  isLoading = true;

  get hasStaff() {
    return this.staff && this.staff.length > 0;
  }

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    this.isLoading = true;
    getStaffRoster({ recordId: this.recordId })
      .then(res => {
        this.staff = res.map(sm => ({
          ...sm,
          notPassed: sm.Learning_Status__c !== 'passed',
          learningStatusLabel: sm.Learning_Status__c
            ? sm.Learning_Status__c.replace(/-/g, ' ').replace(/\b\w/g, c => c.toUpperCase())
            : ''
        }));
      })
      .catch(error => {
        console.error('ERROR getStaffRoster', error);
        this.showToast('Error', error.body?.message || 'Failed to load staff.', 'error', 'dismissable');
      })
      .finally(() => {
        this.isLoading = false;
      });
  }
}