import { api } from 'lwc';
import updateGroupSeason from '@salesforce/apex/WGI_Directors_Controller.updateGroupSeason';
import Utils from 'c/utils';

export default class Wgi_dir_grpDetails_scholastic extends Utils {
  @api groupSeason;

  isSaving = false;
  circuitsChanged = false;

  handleSave() {
    this.isSaving = true;
    let groupSeasonDetails = this.handleGetFormValues();

    console.log(JSON.stringify(groupSeasonDetails));
    
    updateGroupSeason({groupSeasonJSON: JSON.stringify(groupSeasonDetails), circuitsChanged: this.circuitsChanged})
      .then(() => {
        this.showToast('Success!', 'Your group season has been updated!', 'success', 'dismissable');
        this.notifyParent();
      })
      .catch(error => {
        this.showToast('Oops!', 'Something went wrong while saving your changes. Please try again.', 'error', 'dismissable');
        console.error('ERROR updateGroupSeason', error);
      })
      .finally(() => {
        this.isSaving = false;
      })
  }

  notifyParent() {
    let saveEvt = new CustomEvent("save", {
      detail: 'Group Season Updated.'
    });
    this.dispatchEvent(saveEvt);
  }

  handleCircuitChange() {
    this.circuitsChanged = true;
  }

  handleGetFormValues() {
    let groupSeasonDetails = {};
    [...this.template.querySelectorAll("lightning-input")].forEach((inputCmp) => {
      let value = inputCmp.type != 'checkbox' ? inputCmp.value : inputCmp.checked;
      
      if (inputCmp.dataset.parent === 'group_season') {
        groupSeasonDetails[inputCmp.dataset.field] = value;
      } else {
        if (!groupSeasonDetails[inputCmp.dataset.parent]) {
          groupSeasonDetails[inputCmp.dataset.parent] = {};
        }
        groupSeasonDetails[inputCmp.dataset.parent][inputCmp.dataset.field] = value;
      }
    });
    
    [...this.template.querySelectorAll("lightning-combobox")].forEach((inputCmp) => {
      if (inputCmp.dataset.parent === 'group_season') {
        groupSeasonDetails[inputCmp.dataset.field] = inputCmp.value;
      } else {
        if (!groupSeasonDetails[inputCmp.dataset.parent]) {
          groupSeasonDetails[inputCmp.dataset.parent] = {};
        }
        groupSeasonDetails[inputCmp.dataset.parent][inputCmp.dataset.field] = inputCmp.value;
      }
    });

    return groupSeasonDetails;
  }

  handlePhoneChange(event) {
    event.target.value = this.phoneMask(event.target.value);
  }
}