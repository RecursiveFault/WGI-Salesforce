import { LightningElement, api } from 'lwc';

export default class Wgi_dir_staffContainer extends LightningElement {
  @api recordId;

  handleStaffChange() {
    this.template.querySelector('c-wgi_dir_staff-roster')?.refresh();
    this.template.querySelector('c-wgi_dir_lms-staff-review')?.refresh();
    this.template.querySelector('c-wgi_dir_removed-staff')?.refresh();
  }
}
