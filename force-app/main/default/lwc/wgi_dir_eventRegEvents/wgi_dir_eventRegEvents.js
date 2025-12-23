import { LightningElement, api } from 'lwc';

export default class Wgi_dir_eventRegEvents extends LightningElement {
  @api group;
  @api eventGroups;

  toggleSelect(event) {
    let toggled = [];
    let evtId = event.target.dataset.evtid;

    this.template.querySelectorAll(`[data-evtcard="` + evtId + `"]`).forEach(evt => {
      if (!evt.classList.contains("evt-required") && !evt.classList.contains("evt-disabled")) {
        if (evt.classList.contains("evt-selected")) {
          evt.classList.remove("evt-selected");
          toggled.push({id: evtId, action: 'removed', pluspass: false});
        } else {
          evt.classList.add("evt-selected");
          toggled.push({id: evtId, action: 'selected', pluspass: false});
        }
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
}