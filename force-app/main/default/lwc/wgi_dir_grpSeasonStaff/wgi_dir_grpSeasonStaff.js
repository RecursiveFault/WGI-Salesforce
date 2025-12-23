import { api } from 'lwc';
import updateStaff from '@salesforce/apex/WGI_Directors_Controller.updateStaff';
import getGroupSeasonStaff from '@salesforce/apex/WGI_Directors_Controller.getGroupSeasonStaff';
import Utils from 'c/utils'

export default class Wgi_dir_grpSeasonStaff extends Utils {
  @api recordId;
  
  staff;
  isLoading = true;

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    getGroupSeasonStaff({recordId: this.recordId})
      .then(res => {
        let staff = [];
        res.forEach(result => {
          staff.push({
            name: result.name ? result.name : null,
            email: result.email ? result.email : null,
            key: this.generateKey()
          });
        })
        this.staff = staff;
      })
      .catch(error => {
        console.error('ERROR getGroupSeasonStaff', error);
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  handleAddRow() {
    let staff = this.staff;
    staff.push({name: null, email: null, key: this.generateKey()});
    
    this.staff = undefined;
    this.staff = JSON.parse(JSON.stringify(staff));
  }

  handleRemoveRow(event) {
    let staff = this.staff;
    staff.splice(event.target.dataset.index, 1);
    
    this.staff = undefined;
    this.staff = JSON.parse(JSON.stringify(staff));
    this.handleStaffUpdate();
  }

  handleBlur(event) {
    let index = event.target.dataset.index;
    let field = event.target.dataset.field;

    this.staff[index][field] = event.target.value;
    this.handleStaffUpdate();
  }

  handleStaffUpdate() {
    updateStaff({recordId: this.recordId, staffJSON: JSON.stringify(this.staff)})
      .then(() => {
        this.showToast('Success!', 'The staff list was updated.', 'success', 'dismissable');
      })
      .catch(error => {
        console.error('ERROR updateStaff', error);
      })
  }

  generateKey() {
    return (Math.random() * 999).toString();
  }
}