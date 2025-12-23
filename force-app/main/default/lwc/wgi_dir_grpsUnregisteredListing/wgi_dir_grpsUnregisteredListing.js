import { wire, api } from 'lwc';
import loadGroups from '@salesforce/apex/WGI_Directors_SelfRegistrationCtrl.loadGroups';
import getMyUnregisteredGroups from '@salesforce/apex/WGI_Directors_Controller.getMyUnregisteredGroups';
import createAccessRequestRecord from '@salesforce/apex/WGI_Directors_SelfRegistrationCtrl.createAccessRequestRecord';
import createAccessRequestToRegisterGroup from '@salesforce/apex/WGI_Directors_Controller.createAccessRequestToRegisterGroup';
import getContactId from '@salesforce/apex/WGI_Portal_Utils.getContactId';
import Utils from "c/utils";

export default class Wgi_dir_grpsUnregisteredListing extends Utils {
  isLoading = true;
  isSaving = true;

  @api newGroupLabel;
  @api newGroupDescription;
  @api newGroupButtonLabel;

  groups;

  isColorguard;
  isPercussion;
  isWinds;
  isScholastic = false;

  createNewGroup = false;

  // Picklist Options
  contactTypeOptions = this.contactType();
  divisionTypeOptions = this.divisionType();
  colorguardClassOptions = this.colorguardClass();
  percussionClassOptions = this.percussionClass();
  windsClassOptions = this.windsClass();
  countryOptions = this.countries();
  provinceOptions = this.provinces();
  stateOptions = this.states();
  yesOrNoOptions = this.yesOrNo();
  groupOptions;

  selectedDivisionType;
  selectedDivisionClass;

  // Group Address
  grp_selectedCountry = "United States";
  grp_freeformState = false;
  grp_isUnitedStates = true;
  grp_isCanada = false;

  @wire(getContactId) contactIdResults ({data, error}) {
    if (data) {
      this.contactId = data;
    } else if (error) {
      console.error('ERROR getContactId', error);
    }
    this.loading = false;
  }

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    this.isLoading = true;
    this.groups = undefined;

    getMyUnregisteredGroups()
    .then(res => {
      this.groups = res;
      this.isEmpty = this.groups.length < 1;
    })
    .catch(error => {
      console.error('ERROR getMyUnregisteredGroups', error);
    })
    .finally(() => {
      this.isLoading = false;
    });
  }

  openModal() {
    this.template.querySelector('c-wgi_dir_modal').show();
  }
  closeModal() {
    this.template.querySelector('c-wgi_dir_modal').hide();
  }

  handleRegisterGroup(event) {
    this.isLoading = true;
    let gsId = event.target.dataset.gsid;
    createAccessRequestToRegisterGroup({groupSeasonId: gsId})
      .then(() => {
        this.showToast('Success!', 'Thanks for registering your group! We will review your registration shortly.', 'success', 'dismissable');
        this.loadData();
      })
      .catch(error => {
        console.error('ERROR createAccessRequestToRegisterGroup', error);
      })
      .finally(() => {
        this.isLoading = false;
      });
  }


  // New Group Form Methods
  handleCountryChange(event) {
    this.grp_selectedCountry = event.target.value;
    this.grp_isUnitedStates = this.grp_selectedCountry === "United States";
    this.grp_isCanada = this.grp_selectedCountry === "Canada";
    this.grp_freeformState = !this.grp_isUnitedStates && !this.grp_isCanada;
  }

  handleDivisionChange(event) {
    this.isColorguard = event.target.value === 'Color Guard';
    this.isPercussion = event.target.value === 'Percussion';
    this.isWinds = event.target.value === 'Winds';
    this.selectedDivisionType = event.target.value;
    this.selectedDivisionClass = null;
    this.getGroupOptions();
  }
  
  handleClassChange(event) {
    this.selectedDivisionClass = event.target.value;
    this.isScholastic = this.selectedDivisionClass?.includes('Scholastic');
    if (this.isScholastic == false)
    {
      this.isScholastic = this.selectedDivisionClass?.includes('Junior');
    }
    this.getGroupOptions();
  }
  
  getGroupOptions() {
    this.groupOptions = null;
    this.createNewGroup = false;
    
    if (this.selectedDivisionClass) {
      loadGroups({division_type: this.selectedDivisionType, division_class: this.selectedDivisionClass})
      .then(res => {
        this.groupOptions = res;
      })
      .catch(error => {
        console.error('ERROR loadGroups', error);
      });
    }
  }

  handleGroupChange(event) {
    this.createNewGroup = event.target.value == 'new_group';
  }

  // Handle Regex
  handlePhoneChange(event) {
    if (!this.con_freeformState) {
      event.target.value = this.phoneMask(event.target.value);
    }
  }
  handleZipPostalCodeChange(event) {
    if (this.con_isUnitedStates) {
      event.target.value = this.zipMask(event.target.value);
    }
  }

  handleGetFormValues() {
    let registrationForm = {};
    [...this.template.querySelectorAll("lightning-input")].forEach((inputCmp) => {
      registrationForm[inputCmp.name] = inputCmp.value;
    });
    
    [...this.template.querySelectorAll("lightning-combobox")].forEach((inputCmp) => {
      registrationForm[inputCmp.name] = inputCmp.value;
    });

    return registrationForm;
  }

  isValidForm() {
    var validSoFar = true;
    validSoFar = [...this.template.querySelectorAll("lightning-input")].reduce(
      (validSoFar, inputCmp) => {
        inputCmp.reportValidity();
        return validSoFar && inputCmp.checkValidity();
      },
      true
    );
    
    validSoFar = [...this.template.querySelectorAll("lightning-combobox")].reduce(
      (validSoFar, inputCmp) => {
        inputCmp.reportValidity();
        return validSoFar && inputCmp.checkValidity();
      },
      validSoFar
    );

    return validSoFar;
  }

  handleSave() {
    this.isSaving = true;
    let regForm = this.handleGetFormValues();

    if (!this.isValidForm()) {
      this.isSaving = false;
    } else {      
      regForm.contact_id = this.contactId;

      createAccessRequestRecord({
        regFormJSON: JSON.stringify(regForm), origin: 'Director Portal'
      })
        .then((result) => {
          this.closeModal();
          this.showToast('Success!', 'Thanks for registering your group! We will review your submission shortly.', 'success', 'dismissable');
          this.loadData();
        })
        .catch((error) => {
          console.error("ERROR createAccessRequestRecord", error);
        })
        .finally(() => {
          this.isSaving = false;
        });
    }
  }
}