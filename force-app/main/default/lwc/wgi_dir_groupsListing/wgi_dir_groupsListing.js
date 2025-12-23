import getMyGroupsUncache from '@salesforce/apex/WGI_Directors_Controller.getMyGroupsUncache';
import Utils from 'c/utils';

export default class Wgi_dir_groupsListing extends Utils {
    isLoading = true;
    isEmpty;
    groups;

    //refresh groups every time component is connected to DOM
    connectedCallback() {
        this.refreshGroups();
    }

    //method that loads groups from Apex
    async refreshGroups() {
        this.isLoading = true;
        try {
            const data = await getMyGroupsUncache();
            this.groups = data;
            this.isEmpty = !data?.length;
        } catch(error) {
            console.error('ERROR getMyGroups', error);
            this.groups = [];
            this.isEmpty = true;
        } finally {
            this.isLoading = false;
        }
    }
    
    //event handler 
    //runs a custom utility method: navigateToRecordPage, when a group card is clicked
    openGroupPage(event) {
      let gsId = event.target.dataset.gsid;
      this.navigateToRecordPage(gsId, 'Group_Season__c');
    }
}