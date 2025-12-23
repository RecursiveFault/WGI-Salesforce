import { LightningElement, api } from 'lwc';

export default class Wgi_dir_eventRegSummary extends LightningElement {
  @api group_css;
  @api includedOneTimeFee;
  @api selectedEventsPrice;
  @api selectedPlusPassPrice;
  @api selectedDonationAmount;
  @api totalRegistrationPrice;

  defaultCSS;
  donationAmounts = [10, 20, 30, 40, 50];

  connectedCallback() {
    this.defaultCSS = 'amount-card ' + this.group_css;
  }

  renderedCallback() {
    this.updateCSS();
  }

  openModal() {
    this.template.querySelector('c-wgi_dir_modal').show();
    this.updateCSS();
  }
  closeModal() {
    this.template.querySelector('c-wgi_dir_modal').hide();
  }
  toggleSelect(event) {
    this.newDonationAmount = event.target.dataset.amt;
    this.updateCSS();
  }
  
  updateCSS() {
    this.newDonationAmount = this.newDonationAmount ? this.newDonationAmount : this.selectedDonationAmount;
    this.template.querySelectorAll('div.amount-card').forEach(ele => {
      if (ele.dataset.amt == this.newDonationAmount) {
        ele.classList.add('amount-selected');
      } else {
        ele.classList.remove('amount-selected');
      }
    });
  }

  handleSave() {
    const evt = new CustomEvent("donationchange", {
      detail: this.newDonationAmount ? Number(this.newDonationAmount) : 0
    });
    this.dispatchEvent(evt);

    this.closeModal();
  }
}