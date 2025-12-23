import { api } from 'lwc';
import Utils from 'c/utils';
import getGroupSeason from '@salesforce/apex/WGI_Directors_Controller.getGroupSeason';

export default class Wgi_dir_grpDetails extends Utils {
  @api recordId;
  @api css_class;

  groupSeason;

  loading = true;

  isIndependent = false;
  isScholastic = false;

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    getGroupSeason({recordId: this.recordId})
    .then(res => {
      this.groupSeason = undefined;
      this.groupSeason = res;
      this.isIndependent = res.group_class.includes('Independent');
      if ((res.group_class.includes('Scholastic') || res.group_class.includes('Junior')))
        {
          this.isScholastic = true;
        }
      
    })
    .catch(error => {
      console.error('ERROR getGroupSeason', error);
    })
    .finally(() => {
      this.loading = false;
      console.log(this.groupSeason);
      console.log('end finally');
    });
  }
}