import { api } from 'lwc';
import Utils from 'c/utils';
import getStaffRoster from '@salesforce/apex/WGI_Directors_Controller.getStaffRoster';
import removeStaffMember from '@salesforce/apex/WGI_Directors_Controller.removeStaffMember';

export default class Wgi_dir_staffRoster extends Utils {
  @api recordId;

  staff = [];
  isLoading = true;
  removeTargetId = null;
  removeTargetName = null;

  get hasStaff() {
    return this.staff && this.staff.length > 0;
  }

  connectedCallback() {
    this.loadData();
  }

  @api refresh() {
    this.loadData();
  }

  loadData() {
    this.isLoading = true;
    getStaffRoster({ recordId: this.recordId })
      .then(res => {
        this.staff = res.map(sm => ({
          ...sm,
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

  handleRemoveClick(event) {
    this.removeTargetId = event.currentTarget.dataset.id;
    this.removeTargetName = event.currentTarget.dataset.name;
    this.template.querySelector('[data-modal="remove"]').show();
  }

  handleRemoveCancel() {
    this.removeTargetId = null;
    this.removeTargetName = null;
    this.template.querySelector('[data-modal="remove"]').hide();
  }

  handleRemoveConfirm() {
    removeStaffMember({ staffId: this.removeTargetId })
      .then(() => {
        this.showToast('Success', 'Staff member removed.', 'success', 'dismissable');
        this.template.querySelector('[data-modal="remove"]').hide();
        this.removeTargetId = null;
        this.removeTargetName = null;
        this.loadData();
        this.dispatchEvent(new CustomEvent('staffchange', { bubbles: true }));
      })
      .catch(error => {
        this.showToast('Error', error.body?.message || 'Failed to remove staff member.', 'error', 'dismissable');
      });
  }
}
