import { LightningElement, api } from 'lwc';

export default class Wgi_dir_eventRegReview extends LightningElement {
  @api selectedEvents;
  @api eventRegInfo;
  @api group;

  donationOptions = [
    {label: '$10.00', value: 10},
    {label: '$25.00', value: 25},
    {label: '$50.00', value: 50},
  ];

  get plusPassOptions() {
    return [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' },
    ];
  }

  get selectedEventsWithFlags() {
  return (this.selectedEvents || []).map(evt => ({
    ...evt,
    isVirtual: evt.division_type === 'Virtual'
  }));
}

connectedCallback() {
  if (this.selectedEvents?.some(evt => evt.division_type === 'Virtual')) {
    const toggled = this.selectedEvents
      .filter(evt => evt.division_type === 'Virtual')
      .map(evt => ({
        id: evt.event_id,
        action: 'selected',
        pluspass: 'No'
      }));
    if (toggled.length > 0) {
      this.tellParent(toggled);
    }
  }
}


handlePlusPass(event) {
    let toggled = [];
    let evtId = event.target.dataset.evtid;
    let value = event.target.value;

    toggled.push({id: evtId, action: 'selected', pluspass: value});

    if (toggled.length > 0) {
      this.tellParent(toggled);
    }
  }
  
  handleRemoveEvent(event) {
    let toggled = [];
    let evtId = event.target.dataset.evtid;

    this.template.querySelectorAll(`[data-evtcard="` + evtId + `"]`).forEach(evt => {
      if (!evt.classList.contains("evt-required") && !evt.classList.contains("evt-disabled")) {
        toggled.push({id: evtId, action: 'removed', pluspass: 'Yes'});
      }
    });

    if (toggled.length > 0) {
      this.tellParent(toggled);
    }
  }

  tellParent(toggled) {
    const evt = new CustomEvent("eventschange", {
      detail: toggled
    });
    this.dispatchEvent(evt);
  }

  @api
  validateReview() {
    
    let isValid = [...this.template.querySelectorAll("lightning-radio-group")].reduce(
      (validSoFar, inputCmp) => {
        inputCmp.reportValidity();
        return validSoFar && inputCmp.checkValidity();
      },
      true
    );

    return isValid;
  }
}