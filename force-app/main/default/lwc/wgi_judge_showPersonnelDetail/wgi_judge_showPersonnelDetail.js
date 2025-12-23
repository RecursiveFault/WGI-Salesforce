import { api } from 'lwc';
import Utils from 'c/utils';
import getMyPersonnelRecord from '@salesforce/apex/WGI_Judges_Controller.getMyPersonnelRecord';
import updateShowPersonnelRecord from '@salesforce/apex/WGI_Judges_Controller.updateShowPersonnelRecord';

export default class Wgi_judge_showPersonnelDetail extends Utils {
  @api recordId;
  
  isLoading = true;
  isActive = false;
  judge;
  contractParams;
  

  connectedCallback() {
    this.loadData();
  }

  loadData() {
    getMyPersonnelRecord({ showId: this.recordId })
      .then(res => {
        this.judge = res;
        //Set Contract URL Parameters
        this.contractParams = '&Signer_RequirementId=' + this.judge.id + '&Signer_JudgeName=' + this.judge.full_name.replace(' ', '+') + '&Signer_EventTitle=' + this.judge.event_name.replace(" ", '+') + '&Signer_EventDate=' + this.judge.event_date + '&Signer_Role=' + this.judge.type + '&Signer_NumberOfDays=' + this.judge.numDays;
        //Set active
        this.isActive = this.judge.is_active;
      })
      .catch(error => {
        console.error('ERROR getMyPersonnelRecord', error);
      })
      .finally(() => {
        this.isLoading = false;
        console.log('Loading false');
      });
  }

  handleSignContract() {
    if (this.judge.type == ('TP Judge')) {
      window.open(
        this.judge.tp_contract + this.contractParams
      );
    } else if (this.judge.type == ('Judge Personnel')) {
      window.open(
        this.judge.caption_contract + this.contractParams
      );
    } else if (this.judge.type == ('Site Manager')) {
      window.open(
        this.judge.siteManager_contract + this.contractParams
      );
    } else if (this.judge.type == ('Assistant Site Manager')) {
      window.open(
        this.judge.asstSiteManager_contract + this.contractParams
      );
    } else if (this.judge.type == ('Announcer')) {
      window.open(
        this.judge.announcer_contract + this.contractParams
      );
    } else if (this.judge.type == ('Commentator')) {
      window.open(
        this.judge.commentator_contract + this.contractParams
      );
    } else if (this.judge.type == ('Sound Technician')) {
      window.open(
        this.judge.sound_contract + this.contractParams
      );
    } else if (this.judge.type == ('Regional Social')) {
      window.open(
        this.judge.regionalSocial_contract + this.contractParams
      );
    } else if (this.judge.type == ('Other')) {
      window.open(
        this.judge.other_contract + this.contractParams
      );
    } else if (this.judge.type == ('Photographer')) {
      window.open(
        this.judge.photo_contract + this.contractParams
      );
    } else if (this.judge.type == ('Contest Administrator')) {
      window.open(
        this.judge.contestAdmin_contract + this.contractParams
      );
    } else if (this.judge.type == ('Tabulator')) {
      window.open(
        this.judge.tabulator_contract + this.contractParams
      );
    } else if (this.judge.type == ('Front of House Manager')) {
      window.open(
        this.judge.foh_contract + this.contractParams
      );
    } else if (this.judge.type == ('Back of House Manager')) {
      window.open(
        this.judge.boh_contract + this.contractParams
      );
    }
  }

  handleAccept() {
    this.updateShowPersonnel('Active');
  }
  handleDeny() {
    this.updateShowPersonnel('Inactive');
  }

  updateShowPersonnel(status) {
    updateShowPersonnelRecord({recordId: this.judge.id, status: status})
    .then(() => {
      if (status === 'Active') {
        this.isActive = true;
        this.showToast('Hooray!', 'Thanks for accepting this position.', 'success', 'dismissable');
      } else {
        this.navigateToInternalPage('Home');
      }
    })
    .catch(error => {
      console.error('ERROR updateShowPersonnelRecord', error);
    })
  }
}