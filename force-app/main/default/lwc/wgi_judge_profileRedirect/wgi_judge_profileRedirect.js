import { LightningElement, wire } from "lwc";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import USER_ID from '@salesforce/user/Id';
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import Utils from 'c/utils';

export default class Wgi_judge_profileRedirect extends Utils {
  isLoading = true;

  @wire(getRecord, { recordId: USER_ID, fields: [CONTACT_ID] }) user ({data, results}) {
    if (data) {
      try {
        let contactId = data.fields.ContactId.value;
        if (contactId && !this.isExperienceBuilder()) {
          this.navigateToRecordPage(contactId, 'Contact');
        }
      } catch {
        this.isLoading = false;
      }
    } else {
      this.isLoading = false;
    }
  };
}