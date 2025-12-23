import { wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/Contact.Name';
import Utils from 'c/utils';
import getContactId from '@salesforce/apex/WGI_Portal_Utils.getContactId';

export default class Wgi_dir_profileDetails extends Utils {
  contactId;
  loading = true;
  editing = false;

  @wire(getContactId) contactIdResults ({data, error}) {
    if (data) {
      this.contactId = data;
    } else if (error) {
      console.error('ERROR getContactId', error);
    }
    this.loading = false;
  }

  @wire (getRecord, {recordId: '$contactId', fields: [NAME_FIELD]}) user_contact;
  
  get contactName() {
    return getFieldValue(this.user_contact.data, NAME_FIELD);
  }


  toggleEdit() {
    this.editing = !this.editing;
  }

  handleSubmit() {
    // TODO: Add a toast when save action is started. 
  }

  handleError() {
    // TODO: Add a toast when save action fails.
  }

  handleSuccess() {
    this.editing = false;
    this.showToast('Success!', 'Your contact information has been updated.', 'success', 'dismissable')
    this.dispatchEvent(evt);
  }
}