import { api } from 'lwc';
import getShows from '@salesforce/apex/WGI_Judges_Controller.getShows';
import Utils from 'c/utils';

export default class Wgi_judge_showListing extends Utils {
  @api limit;
  
  isLoading = true;
  shows;

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    getShows({ maxResults: this.limit })
      .then(res => {
        this.shows = res;
      })
      .catch(error => {
        console.error('ERROR getShows', error);
      })
      .finally(() => {
        this.isLoading = false;
      })
  }

  openRecordPage(event) {
    let recordId = event.target.dataset.id;
    this.navigateToRecordPage(recordId, 'Show__c')
  }
}