import { api, wire, track } from "lwc";
import { getRecord } from 'lightning/uiRecordApi';
import Utils from "c/utils";
import getContactFromUser from "@salesforce/apex/WGI_Directors_RegistrationCtrl.getContactFromUser";
import deleteFile from "@salesforce/apex/WGI_Directors_RegistrationCtrl.deleteFile";
import getCheckRegistrationMetadata from "@salesforce/apex/WGI_Directors_RegistrationCtrl.getCheckRegistrationMetadata";

export default class Wgi_dir_eventRegCheckout extends Utils {
  @api testMode;
  @api includesLateRegEvt;
  @api accountId;
  @api eventRegInfo;
  @api groupSeasonId;

  @track lstAllFiles = [];
  @track accountDivisionSubtype;
  @track paymentMethodOptions = [
    { label: 'Credit Card', value: 'Credit Card', checked: true }
  ];

  uploadedFiles = new Map();
  isListening = true;
  isCreditCard = false;
  isPurchaseOrder = false;
  selectedCountry = "United States";
  freeformState = false;
  isUnitedStates = true;
  isCanada = false;
  isFirstTime = true;
  user;
  contactId;

  countryOptions = this.countries();
  provinceOptions = this.provinces();
  stateOptions = this.states();

  get filteredPaymentMethodOptions() {
    if (!this.paymentMethodOptions || !this.paymentMethodOptions.length) return [];

    if (this.accountDivisionSubtype?.includes('Independent')) {
      return this.paymentMethodOptions.filter(option => option.value !== 'Purchase Order');
    }

    return this.paymentMethodOptions;
  }

  get acceptedFormats() {
    return ['.pdf', '.png', '.jpg','.jpeg', '.docx', '.doc', '.heic'];
  }

  get lstFilesBlank() {
    return this.lstAllFiles.length > 0;
  }

  @wire(getContactFromUser) contactIdResults({ data, error }) {
    if (data) {
      this.user = data;
      if (this.user && this.user.Contact) {
        this.contactId = this.user.ContactId;
        this.handleSetDefaults();
      }
    } else if (error) {
      console.error("ERROR getContactFromUser", error);
    }
    this.loading = false;
  }

  connectedCallback() {
    this.boundHandleToken = this.handleToken.bind(this);
    window.addEventListener("message", this.boundHandleToken, false);
    this.handlePaymentMethodOptions();
  }

  disconnectedCallback() {
    window.removeEventListener("message", this.boundHandleToken);
  }

  renderedCallback() {
    if (this.user && this.user.Contact && this.isFirstTime) {
      this.isFirstTime = false;
      this.handleSetDefaults();
    }

    if (this.eventRegInfo?.grp?.group_class && !this.accountDivisionSubtype) {
      this.accountDivisionSubtype = this.eventRegInfo.grp.group_class;
      console.log('Group Class (Division Subtype):', this.accountDivisionSubtype);
    }
  }

  async handlePaymentMethodOptions() {
    try {
      const checkRegMetadata = await getCheckRegistrationMetadata();

      const [startMonth, startDay] = checkRegMetadata.Start_Date__c.split("/");
      const [endMonth, endDay] = checkRegMetadata.End_Date__c.split("/");

      const today = new Date();
      const checkStartDate = new Date(today.getFullYear(), Number(startMonth) - 1, Number(startDay));
      const checkEndDate = new Date(today.getFullYear(), Number(endMonth) - 1, Number(endDay));

      if (today > checkStartDate && today < checkEndDate) {
        this.paymentMethodOptions = [
          { label: 'Credit Card', value: 'Credit Card', checked: false },
          { label: 'Purchase Order', value: 'Purchase Order', checked: false }
        ];
      }
    } catch (error) {
      console.error("ERROR handlePaymentMethodOptions", error);
    }
  }

  handleUploadFinished(event) {
    const lstUploadedFiles = event.detail.files;
    lstUploadedFiles.forEach(fileIterator => {
      this.lstAllFiles.push(fileIterator.name);
      this.uploadedFiles.set(fileIterator.name, fileIterator.documentId);
    });
  }

  handleFileDelete(event) {
    const fileName = event.currentTarget.value;
    const index = this.lstAllFiles.indexOf(fileName);
    if (index > -1) {
      this.lstAllFiles.splice(index, 1);
      deleteFile({ Id: this.uploadedFiles.get(fileName) }).catch((error) => {
        console.error("ERROR deleteFiles: " + fileName, error)
      });
      this.uploadedFiles.delete(fileName);
    }
  }

  get visualforcePageUrl() {
    return '/apex/WGI_Directors_StripePaymentMethod?testMode=' + this.testMode;
  }

  handleToken(message) {
    if (message.origin && this.isListening) {
      const receivedMessage = JSON.parse(JSON.stringify(message.data));
      const receivedTokenEvt = new CustomEvent("receivedtoken", {
        detail: receivedMessage
      });
      this.dispatchEvent(receivedTokenEvt);
      window.removeEventListener("message", this.boundHandleToken);
    }
  }

  handleSetDefaults() {
    [...this.template.querySelectorAll("lightning-input")].forEach((inputCmp) => {
      switch (inputCmp.name) {
        case "first_name": inputCmp.value = this.user.Contact.FirstName; break;
        case "last_name": inputCmp.value = this.user.Contact.LastName; break;
        case "email": inputCmp.value = this.user.Contact.Email; break;
        case "address": inputCmp.value = this.user.Contact.MailingStreet; break;
        case "city": inputCmp.value = this.user.Contact.MailingCity; break;
        case "zip_postal_code": inputCmp.value = this.user.Contact.MailingPostalCode; break;
        case "phone_number": inputCmp.value = this.user.Contact.Phone; break;
        default: break;
      }
    });

    [...this.template.querySelectorAll("lightning-combobox")].forEach((inputCmp) => {
      switch (inputCmp.name) {
        case "country":
          inputCmp.value = this.user.Contact.MailingCountry;
          this.selectedCountry = this.user.Contact.MailingCountry;
          this.isUnitedStates = this.selectedCountry === "United States";
          this.isCanada = this.selectedCountry === "Canada";
          this.freeformState = !this.isUnitedStates && !this.isCanada;
          break;
        case "state_province":
          inputCmp.value = this.user.Contact.MailingState;
          break;
        default: break;
      }
    });
  }

  handlePhoneChange(event) {
    if (!this.freeformState) {
      event.target.value = this.phoneMask(event.target.value);
    }
  }

  handleZipPostalCodeChange(event) {
    if (this.isUnitedStates) {
      event.target.value = this.zipMask(event.target.value);
    }
  }

  handleCountryChange(event) {
    this.selectedCountry = event.target.value;
    this.isUnitedStates = this.selectedCountry === "United States";
    this.isCanada = this.selectedCountry === "Canada";
    this.freeformState = !this.isUnitedStates && !this.isCanada;
  }

  handlePaymentMethodChange(event) {
    this.isCreditCard = event.target.value == 'Credit Card';
    this.isPurchaseOrder = event.target.value == 'Purchase Order';
  }

  @api
  stopListening() {
    this.isListening = false;
  }

  @api
  tokenizeCreditCard(dfsRecordId) {
    this.template.querySelector("iframe").contentWindow.postMessage("tokenize:" + dfsRecordId, this.origin);
  }

  @api
  validateForm() {
    let isValid = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);

    isValid = [...this.template.querySelectorAll("lightning-combobox")].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, isValid);

    if (this.isPurchaseOrder && this.uploadedFiles.size == 0) {
      let poUpload = this.template.querySelector("lightning-file-upload");
      poUpload.setCustomValidity('Payment via Purchase Order requires upload of valid PO document.');
      poUpload.reportValidity();
      isValid = false;
    }

    isValid = [...this.template.querySelectorAll("lightning-radio-group")].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, isValid);

    isValid = [...this.template.querySelectorAll("input")].reduce((validSoFar, inputCmp) => {
      return validSoFar && inputCmp.checked;
    }, isValid);

    return isValid;
  }

  @api
  getSelectedValues() {
    const selectedValues = {};
    [...this.template.querySelectorAll("lightning-input")].forEach((inputCmp) => {
      selectedValues[inputCmp.name] = inputCmp.value;
    });
    [...this.template.querySelectorAll("lightning-combobox")].forEach((inputCmp) => {
      selectedValues[inputCmp.name] = inputCmp.value;
    });
    [...this.template.querySelectorAll("lightning-radio-group")].forEach((inputCmp) => {
      selectedValues[inputCmp.name] = inputCmp.value;
    });

    if (this.contactId) {
      selectedValues.contact_id = this.contactId;
    }

    return selectedValues;
  }
}