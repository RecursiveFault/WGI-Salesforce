import { api } from 'lwc';
import Utils from 'c/utils';
import getRemovedStaff from '@salesforce/apex/WGI_Directors_Controller.getRemovedStaff';
import restoreStaffMember from '@salesforce/apex/WGI_Directors_Controller.restoreStaffMember';

export default class Wgi_dir_removedStaff extends Utils {
  @api recordId;

  staff = [];
  isLoading = true;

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
    getRemovedStaff({ recordId: this.recordId })
      .then(res => { this.staff = res; })
      .catch(error => {
        console.error('ERROR getRemovedStaff', error);
        this.showToast('Error', error.body?.message || 'Failed to load removed staff.', 'error', 'dismissable');
      })
      .finally(() => { this.isLoading = false; });
  }

  handleRestore(event) {
    const staffId = event.currentTarget.dataset.id;
    restoreStaffMember({ staffId })
      .then(() => {
        this.showToast('Success', 'Staff member restored.', 'success', 'dismissable');
        this.loadData();
        this.dispatchEvent(new CustomEvent('staffchange', { bubbles: true }));
      })
      .catch(error => {
        this.showToast('Error', error.body?.message || 'Failed to restore.', 'error', 'dismissable');
      });
  }
}
