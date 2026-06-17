import { api } from 'lwc';
import Utils from 'c/utils';
import addStaffMember from '@salesforce/apex/WGI_Directors_Controller.addStaffMember';
import getAllowAddStaff from '@salesforce/apex/WGI_Directors_Controller.getAllowAddStaff';

export default class Wgi_dir_grpSeasonStaff extends Utils {
  @api recordId;

  newName = '';
  newEmail = '';
  isSubmitting = false;
  addStaffEnabled = false;

  connectedCallback() {
    getAllowAddStaff()
      .then(allowed => { this.addStaffEnabled = allowed; })
      .catch(() => { this.addStaffEnabled = true; });
  }

  handleOpenAdd() {
    this.newName = '';
    this.newEmail = '';
    this.isSubmitting = false;
    this.template.querySelector('c-wgi_dir_modal').show();
  }

  handleCloseAdd() {
    this.template.querySelector('c-wgi_dir_modal').hide();
  }

  handleNameChange(event) {
    this.newName = event.target.value;
  }

  handleEmailChange(event) {
    this.newEmail = event.target.value;
  }

  handleConfirmAdd() {
    if (!this.newName || !this.newEmail) {
      this.showToast('Error', 'Name and email are required.', 'error', 'dismissable');
      return;
    }
    if (this.isSubmitting) return;
    this.isSubmitting = true;
    addStaffMember({ recordId: this.recordId, name: this.newName, email: this.newEmail })
      .then(() => {
        this.handleCloseAdd();
        this.showToast('Success', 'Staff member added.', 'success', 'dismissable');
        this.dispatchEvent(new CustomEvent('staffchange', { bubbles: true }));
      })
      .catch(error => {
        this.isSubmitting = false;
        this.showToast('Error', error.body?.message || 'Failed to add staff member.', 'error', 'dismissable');
      });
  }
}
