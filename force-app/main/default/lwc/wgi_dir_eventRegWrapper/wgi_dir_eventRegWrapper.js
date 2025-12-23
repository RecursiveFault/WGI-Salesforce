import { wire, api } from 'lwc';
import Utils from 'c/utils';
import getMyGroups from '@salesforce/apex/WGI_Directors_RegistrationCtrl.getMyGroups';
import getEventRegistrationInfo from '@salesforce/apex/WGI_Directors_RegistrationCtrl.getEventRegistrationInfo';
import isRegistrationClosed from '@salesforce/apex/WGI_Directors_RegistrationCtrl.isRegistrationClosed';
import createFormSubmission from "@salesforce/apex/WGI_Directors_RegistrationCtrl.createFormSubmission";
import chargePaymentMethod from "@salesforce/apex/WGI_Directors_RegistrationCtrl.chargePaymentMethod";

export default class Wgi_dir_eventRegWrapper extends Utils {
  @api testMode;
  @api testMessage;

  isLoading = true;
  isDisabled = false;
  isClosed = true;

  closedMessage;
  groupOptions;
  groupSeasonId;
  eventRegInfo;

  includedOneTimeFee;
  selectedEventsPrice;
  selectedPlusPassPrice;
  selectedDonationAmount = 0;
  totalRegistrationPrice;

  selectedEvents = [];

  get includesLateRegistrationEvent() {
    return this.selectedEvents.some(evt => evt.event_late_registration < Date.now());
  }

  @wire (isRegistrationClosed) isRegistrationClosedResult ({data, error}) {
    if (data != null) {
      this.isClosed = data ? data : false;
      this.closedMessage = this.isClosed
        ? 'Registration is currently closed. Please check again soon!'
        : null;
    } else if (error) {
      console.error('ERROR isRegistrationClosedResult', error)
    }
    this.isLoading = false;
  }

  @wire (getMyGroups) myGroupsResult ({data, error}) {
    if (data) {
      let options = [];
      data.forEach(grp => {
        options.push({
          label: grp.group_name + ' | ' + grp.group_class,
          value: grp.group_season_id
        });
        this.groupOptions = options;
      })
    } else if (error) {
      console.error('ERROR getMyGroups', error)
    }
    this.isLoading = false;
  }

  handleGroupChange(event) {
    this.groupSeasonId = event.target.value;
    if (this.groupSeasonId) {
      this.loadEventRegistrationInfo(this.groupSeasonId);
    }
    this.eventRegInfo = undefined;
  }

  handleSectionChange() {
    this.template.querySelectorAll(`[data-section="section"]`).forEach(section => {
      if (section.classList.contains("hidden")) {
        section.classList.remove("hidden");
      } else {
        section.classList.add("hidden");
      }
    });
    window.scrollTo(0, 300);
  }

  loadEventRegistrationInfo(groupSeasonId) {
    this.isLoading = true;

    getEventRegistrationInfo({groupSeasonId: groupSeasonId})
    .then(res => {
      this.eventRegInfo = res;

      let selectedEvents = [];
      this.eventRegInfo.all_events.forEach(weekend => {
        selectedEvents.push(...weekend.weekend_events.filter(evt => {
          return evt.event_required && !evt.event_disabled;
        }));
      });

      this.selectedEvents = selectedEvents.sort(this.compareValues('event_date', 'asc'));
      this.handleSubtotal();
    })
    .catch(error => {
      console.error('ERROR getEventRegistrationInfo', error);
    })
    .finally(() => {
      this.isLoading = false;
    });
  }

  handleEventsChange(event) {
    let selectedEvents = this.selectedEvents;

    event.detail.forEach(res => {
      let evtId = res.id;
      let action = res.action;
      let pluspass = res.pluspass;
      // Always remove so we never add duplicates
      selectedEvents = selectedEvents.filter(evt => {
        return evt.event_id != evtId;
      });

      // Add event to list when action is selected
      if (action == 'selected') {
        this.eventRegInfo.all_events.forEach(weekend => {
          selectedEvents.push(...weekend.weekend_events.filter(evt => {
            if (evt.event_id == evtId) {
              evt.include_pluspass = pluspass == 'Yes';
              return true;
            }
            return false;
          }));
        });
      }
    });
    // console.log('all events: ', this.eventRegInfo.all_events);
    this.selectedEvents = selectedEvents.sort(this.compareValues('event_date', 'asc'));
    // console.log('selectedevents ', JSON.stringify(this.selectedEvents));

    this.handleSubtotal();
  }

  handleDonationChange(event) {
    this.selectedDonationAmount = event.detail;
    this.handleSubtotal();
  }

  handleSubtotal() {
    this.includedOneTimeFee = this.eventRegInfo.include_one_time_fee ? this.eventRegInfo.one_time_fee : 0;
    this.selectedEventsPrice = this.selectedEvents.reduce((totalPrice, evt) => {
      return totalPrice + evt.event_price;
    }, 0);
    this.selectedPlusPassPrice = this.selectedEvents.reduce((totalPrice, evt) => {
      return evt.include_pluspass ? totalPrice + evt.event_pluspass : totalPrice;
    }, 0);
    this.totalRegistrationPrice = this.includedOneTimeFee + this.selectedEventsPrice + this.selectedPlusPassPrice + this.selectedDonationAmount;
  }

  handleSubmit() {
    this.isDisabled = true;
    this.isLoading = true;

    // HANDLE VALIDATION
    var isValid = this.template
      .querySelector("c-wgi_dir_event-reg-checkout")
      .validateForm();

    var revValid = this.template
      .querySelector("c-wgi_dir_event-reg-review")
      .validateReview();

    // IF VALID | CREATE FORM SUBMISSION RECORD AND CREATE TOKEN
    if (isValid && revValid) {
      var formInfo = this.template
        .querySelector("c-wgi_dir_event-reg-checkout")
        .getSelectedValues();
      formInfo.one_time_fee = this.includedOneTimeFee;
      formInfo.event_price = this.selectedEventsPrice;
      formInfo.plus_pass_price = this.selectedPlusPassPrice;
      formInfo.donation_amount = this.selectedDonationAmount;
      formInfo.total_price = this.totalRegistrationPrice;
      formInfo.group_season_id = this.eventRegInfo.grp.group_season_id;
      formInfo.group_id = this.eventRegInfo.grp.group_id;
      formInfo.events = this.selectedEvents;
      formInfo.test_mode = this.testMode;

      createFormSubmission({
        formJSON: JSON.stringify(formInfo),
        fsRecordId: this.fsRecordId
      })
        .then((result) => {
          this.fsRecordId = result;
          // Create a Cookie to store the fs Id
          this.createCookie("fsRecordId", this.fsRecordId, 1);

          if (formInfo.payment_method === "Credit Card") {
            // Tokenize the Credit Card
            this.template
              .querySelector("c-wgi_dir_event-reg-checkout")
              .tokenizeCreditCard(this.fsRecordId);
          } else if (formInfo.payment_method === "Check") {
            // Bank Account | Go to Thank-You Page
            this.handleCharge();
          } else if (formInfo.payment_method === "Purchase Order") {
            this.handleCharge();
          }
        })
        .catch((error) => {
          this.isDisabled = false;
          this.isLoading = false;
          this.showToast(
            "Oops! Error tokenizing payment method.",
            error.body.message,
            "error",
            "dismissable"
          );
          console.error("ERROR createFormSubmission", error);
        });
    } else {
      this.isDisabled = false;
      this.isLoading = false;
      this.showToast(
        "Oops! Looks like your form is incomplete.",
        "Make sure you complete all fields and agree to the Terms & Conditions.",
        "error",
        "dismissable"
      );
      console.log("Invalid Submission: Form was not able to be validated.");
    }
  }

  handleReceivedToken(event) {
    if (event.detail && event.detail.token) {
      this.handleCharge();
    } else {
      this.isDisabled = false;
      this.isLoading = false;
      console.log("Invalid Submission: " + event.detail.error);
    }
  }

  handleCharge() {
    if (this.fsRecordId) {
      chargePaymentMethod({
        fsRecordId: this.fsRecordId
      })
        .then((result) => {
          this.template.querySelector("c-wgi_dir_event-reg-checkout").stopListening();
          this.navigateToInternalPageWithParams("Thank_You__c", {confirmationCode: result});
        })
        .catch((error) => {
          this.isDisabled = false;
          this.isLoading = false;
          this.showToast(
            "Oops! Error submitting donation form.",
            error.body.message,
            "error",
            "dismissable"
          );
          console.error("ERROR chargePaymentMethod", error);
        });
    }
  }
}