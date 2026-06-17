import { api } from 'lwc';
import Utils from 'c/utils';
import getLmsStaffForReview from '@salesforce/apex/WGI_Directors_Controller.getLmsStaffForReview';
import getGroupSeasonStaffList from '@salesforce/apex/WGI_Directors_Controller.getGroupSeasonStaffList';
import approveStaffMember from '@salesforce/apex/WGI_Directors_Controller.approveStaffMember';
import removeStaffMember from '@salesforce/apex/WGI_Directors_Controller.removeStaffMember';
import mergeStaffMembers from '@salesforce/apex/WGI_Directors_Controller.mergeStaffMembers';

export default class Wgi_dir_lmsStaffReview extends Utils {
  @api recordId;

  staff = [];
  isLoading = true;

  removeTargetId = null;
  removeTargetName = null;

  mergeSourceId = null;
  mergeSourceName = null;
  mergeSourceEmail = null;
  allStaff = [];
  selectedTargetId = null;
  selectedTargetName = null;
  mergeStep = 1;

  get hasStaff() {
    return this.staff && this.staff.length > 0;
  }

  get isMergeStep1() {
    return this.mergeStep === 1;
  }

  get mergeTargets() {
    return this.allStaff.filter(s => s.Id !== this.mergeSourceId);
  }

  connectedCallback() {
    this.loadData();
  }

  @api refresh() {
    this.loadData();
  }

  loadData() {
    this.isLoading = true;
    getLmsStaffForReview({ recordId: this.recordId })
      .then(res => {
        this.staff = res;
      })
      .catch(error => {
        console.error('ERROR getLmsStaffForReview', error);
        this.showToast('Error', error.body?.message || 'Failed to load staff.', 'error', 'dismissable');
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  handleApprove(event) {
    const staffId = event.currentTarget.dataset.id;
    approveStaffMember({ staffId })
      .then(() => {
        this.showToast('Success', 'Staff member approved.', 'success', 'dismissable');
        this.loadData();
        this.dispatchEvent(new CustomEvent('staffchange', { bubbles: true }));
      })
      .catch(error => {
        this.showToast('Error', error.body?.message || 'Failed to approve.', 'error', 'dismissable');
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
        this.showToast('Error', error.body?.message || 'Failed to remove.', 'error', 'dismissable');
      });
  }

  handleMergeOpen(event) {
    const el = event.currentTarget;
    this.mergeSourceId = el.dataset.id;
    this.mergeSourceName = el.dataset.name;
    this.mergeSourceEmail = el.dataset.email;
    this.selectedTargetId = null;
    this.selectedTargetName = null;
    this.mergeStep = 1;

    getGroupSeasonStaffList({ recordId: this.recordId })
      .then(res => {
        this.allStaff = res;
        this.template.querySelector('[data-modal="merge"]').show();
      })
      .catch(error => {
        console.error('ERROR getGroupSeasonStaffList', error);
        this.showToast('Error', error.body?.message || 'Failed to load staff list.', 'error', 'dismissable');
      });
  }

  handleTargetSelect(event) {
    const targetId = event.currentTarget.dataset.id;
    const target = this.allStaff.find(s => s.Id === targetId);
    this.selectedTargetId = targetId;
    this.selectedTargetName = target?.Name;
    this.mergeStep = 2;
  }

  handleMergeBack() {
    this.selectedTargetId = null;
    this.selectedTargetName = null;
    this.mergeStep = 1;
  }

  handleMergeConfirm() {
    mergeStaffMembers({ sourceId: this.mergeSourceId, targetId: this.selectedTargetId })
      .then(() => {
        this.showToast('Success', 'Staff members merged.', 'success', 'dismissable');
        this.template.querySelector('[data-modal="merge"]').hide();
        this.resetMergeState();
        this.loadData();
        this.dispatchEvent(new CustomEvent('staffchange', { bubbles: true }));
      })
      .catch(error => {
        this.showToast('Error', error.body?.message || 'Failed to merge.', 'error', 'dismissable');
      });
  }

  handleMergeClose() {
    this.resetMergeState();
  }

  resetMergeState() {
    this.mergeSourceId = null;
    this.mergeSourceName = null;
    this.mergeSourceEmail = null;
    this.allStaff = [];
    this.selectedTargetId = null;
    this.selectedTargetName = null;
    this.mergeStep = 1;
  }
}
