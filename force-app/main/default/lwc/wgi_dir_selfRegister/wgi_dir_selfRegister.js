import { api } from "lwc";
import loadGroups from '@salesforce/apex/WGI_Directors_SelfRegistrationCtrl.loadGroups';
import createAccessRequestRecord from "@salesforce/apex/WGI_Directors_SelfRegistrationCtrl.createAccessRequestRecord";
import Utils from "c/utils";

export default class Wgi_dir_selfRegister extends Utils {
  @api emailHelpText;
  @api roleHelpText;
  @api groupNameHelpText;
  @api commonEmailTlds;
  @api emailAlertText;
  
  isLoading = false;
  showError = false;
  errorMessage;

  contact;
  firstName;
  lastName;
  email;
  username;
  zipcode;

  isColorguard;
  isPercussion;
  isWinds;
  isScholastic = false;

  createNewGroup = false;

  // Picklist Options
  contactTypeOptions = this.contactType();
  yesOrNoOptions = this.yesOrNo();
  divisionTypeOptions = this.divisionType();
  colorguardClassOptions = this.colorguardClass();
  percussionClassOptions = this.percussionClass();
  windsClassOptions = this.windsClass();
  countryOptions = this.countries();
  provinceOptions = this.provinces();
  stateOptions = this.states();
  groupOptions;

  // Contact Address
  con_selectedCountry = "United States";
  con_freeformState = false;
  con_isUnitedStates = true;
  con_isCanada = false;
  
  // Group Address
  grp_selectedCountry = "United States";
  grp_freeformState = false;
  grp_isUnitedStates = true;
  grp_isCanada = false;

  address = {}

  // Update State/Province Options
  handleCountryChange(event) {
    if (event.target.name == 'con_country') {
      this.con_selectedCountry = event.target.value;
      this.con_isUnitedStates = this.con_selectedCountry === "United States";
      this.con_isCanada = this.con_selectedCountry === "Canada";
      this.con_freeformState = !this.con_isUnitedStates && !this.con_isCanada;
    } else {
      this.grp_selectedCountry = event.target.value;
      this.grp_isUnitedStates = this.grp_selectedCountry === "United States";
      this.grp_isCanada = this.grp_selectedCountry === "Canada";
      this.grp_freeformState = !this.grp_isUnitedStates && !this.grp_isCanada;
    }
  }

  handleAddressChange(event) {
    this.address.country = event.target.country;
    this.address.street = event.target.street;
    this.address.subpremise = event.target.subpremise;
    this.address.city = event.target.city;
    this.address.province = event.target.province;
    this.address.postalCode = event.target.postalCode;

    const address =
            this.template.querySelector('lightning-input-address');
    address.setCustomValidityForField("", 'country');
    address.setCustomValidityForField("", 'province'); 
    address.setCustomValidityForField("", 'street');
    address.setCustomValidityForField("", 'city');

    address.reportValidity();
    
  }

  handleDivisionChange(event) {
    this.isColorguard = event.target.value === 'Color Guard';
    this.isPercussion = event.target.value === 'Percussion';
    this.isWinds = event.target.value === 'Winds';
    this.divisionType = event.target.value;
    this.divisionClass = event.target.value != 'Exhibition' ? null : event.target.value;
    this.getGroupOptions();
  }
  
  handleClassChange(event) {
    this.divisionClass = event.target.value;
    this.isScholastic = this.divisionClass?.includes('Scholastic');
    if (this.isScholastic == false)
    {
      this.isScholastic = this.selectedDivisionClass?.includes('Junior');
    }
    this.getGroupOptions();
  }

  handleEmailBlur(event) {
    if (event.target.validity.valid) {
      const emailValue = event.target.value;
      
      if (emailValue) {
          const tldArray = this.commonEmailTlds.split(',');
          const isCommonTld = tldArray.some(tld => 
              emailValue.toLowerCase().endsWith('.' + tld.toLowerCase())
          );
          if (!isCommonTld) {
              event.target.parentNode.classList.add('show-email-alert');
              
          } else {
              event.target.parentNode.classList.remove('show-email-alert');
          }
      }
    } else {
      event.target.parentNode.classList.remove('show-email-alert');
    }
}
  
  getGroupOptions() {
    this.groupOptions = null;
    this.createNewGroup = false;
    if (this.divisionClass) {
      loadGroups({division_type: this.divisionType, division_class: this.divisionClass})
      .then(res => {
        console.log(res);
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

    const address =
            this.template.querySelector('lightning-input-address');


      var country = address.country;
      if (!country) {
          address.setCustomValidityForField('Complete this field.', 'country');
      } else {
          address.setCustomValidityForField("", 'country');
      }

      var province = address.province;
      if (!province && (!country || country == 'United States' || country == 'US' || country == 'USA' || country == 'Canada')) {
        console.log('not valid');  
        address.setCustomValidityForField('Complete this field.', 'province');
      } else {
        console.log('valid');
          address.setCustomValidityForField("", 'province'); 
      }

      var street = address.street;
      if (!street) {
          address.setCustomValidityForField('Complete this field.', 'street');
      } else {
          address.setCustomValidityForField("", 'street');
      }

      var city = address.city;
      if (!city) {
          address.setCustomValidityForField('Complete this field.', 'city');
      } else {
          address.setCustomValidityForField("", 'city');
      }

      address.reportValidity();
      validSoFar &= address.checkValidity();

    return validSoFar;
  }

  handleSubmit() {
    this.isLoading = true;
    let regForm = this.handleGetFormValues();

    regForm.con_street1 = this.address.street;
    regForm.con_street2 = this.address.subpremise;
    regForm.con_city = this.address.city;
    regForm.con_postal_code = this.address.postalCode;
    regForm.con_country = this.address.country;
    regForm.con_state_province = this.address.province;

    if (!this.isValidForm()) {
      this.errorMessage =
        "A required field is missing or completed incorrectly. Please make sure all fields marked with a red astrik are complete.";
      this.showError = true;
      this.isLoading = false;
    } else {
      this.showError = false;
      this.errorMessage = null;
      
      createAccessRequestRecord({
        regFormJSON: JSON.stringify(regForm), origin: 'Self Registration'
      })
        .then((result) => {
          if (result) {
            this.errorMessage = result;
            this.showError = true;
          } else {
            this.navigateToInternalPage("Sign_Up_Next_Steps__c");
          }
        })
        .catch((error) => {
          if (error && error.body && error.body.fieldErrors && error.body.fieldErrors.Username) {
            this.errorMessage = error.body.fieldErrors.Username[0].message;
          } else if (error && error.body && error.body.message.includes("Duplicate Username")) {
            this.errorMessage =
              "Error: This username is already in use. Please enter a unique username.";
          } else if (error && error.body && error.body.pageErrors && error.body.pageErrors.length) {
            this.errorMessage = "Error: " + error.body.pageErrors[0].message;
          } else if (error && error.body && error.body.message) {
            this.errorMessage = "Error: " + error.body.message;
          } else {
            this.errorMessage =
              "Oops! Something went wrong. Please contact MAF for additional support.";
          }
          this.showError = true;
          console.error("ERROR createAccessRequestRecord", error);
        })
        .finally(() => {
          this.isLoading = false;
        }); 
    }
  }
}