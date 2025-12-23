import { wire, api } from 'lwc';
import Utils from 'c/utils';
import getGroupSeasonEvents from '@salesforce/apex/WGI_Directors_Controller.getGroupSeasonEvents';

export default class Wgi_dir_grpSeasonEventListing extends Utils {
  @api recordId;
  @api css_class;
  events;

  @wire(getGroupSeasonEvents, {recordId: '$recordId'}) groupSeasonEventResults ({data, error}) {
    if (data) {
      this.events = data;
      console.log(this.events);
    } else if (error) {
      console.error('ERROR getGroupSeasonEvents', error);
    }
    this.isLoading = false;
  }
}