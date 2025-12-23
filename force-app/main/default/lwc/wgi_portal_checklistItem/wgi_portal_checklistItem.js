import { LightningElement, api } from 'lwc';
import updateRequirement from '@salesforce/apex/WGI_Directors_Controller.updateRequirement';
import Utils from 'c/utils';

export default class Wgi_portal_checklistItem extends Utils {
  @api item;

  isLoading = false;
  isExpanded = false;
  isPerformerRelease = false;
  allowSubmission;
  statusIcon;

  acceptedFormats = ['.pdf', '.png', '.jpg', '.jpeg', '.doc', '.docx'];

  get flowInputVariables() {
    return [
      {
        name: 'RequirementId',
        type: 'String',
        value: this.item.requirement_id
      }
    ];
  }

  connectedCallback() {
    this.setStatusIcon(this.item.status);
    this.setActionType(this.item.action);
    this.status = this.item.status;
    this.submittedDate = this.item.submitted_date_formatted;
  }

  setStatusIcon(status) {
    this.status = status;
    this.isComplete = status == 'Submitted' || status == 'Complete';
    this.allowSubmission = !this.isComplete || this.item.allow_multiple_submissions;
    this.submittedDate = this.isComplete && this.item.submitted_date_formatted
      ? this.item.submitted_date_formatted
      : 'Just Now';

    switch (status){
      case 'Incomplete':
        this.statusIcon = this.item.action === 'DocuSign (Share Link)' 
          ? 'action:add_file' : 'action:close';
        break;
      case 'Submitted':
        this.statusIcon = this.item.action === 'DocuSign (Share Link)' 
          ? 'action:add_file' : 'action:submit_for_approval';
        break;
      case 'Returned':
        this.statusIcon = this.item.action === 'DocuSign (Share Link)' 
          ? 'action:add_file' : 'action:recall';
        break;
      case 'Complete':
        this.statusIcon = 'action:approval';
        break;
      default:
        break;
    }    
  }
  
  setActionType(action) {
    this.isFileUpload = false;
    this.isDocuSignContract = false;
    this.isDocuSignLink = false;
    this.isFlow = false;
    this.isNoAction = false;

    switch (action){
      case 'Upload a File':
        this.isFileUpload = true;
        break;
      case 'DocuSign (Contract)':
        this.isDocuSignContract = true;
        break;
      case 'DocuSign (Share Link)':
        this.isDocuSignLink = true;
        break;
      case 'Lightning Flow':
        this.isFlow = true;
        break;
      case 'None':
        this.isNoAction = true;
        break;
      case 'Share Performer Release Links':
        this.isPerformerRelease = true;
        break;
      default:
        break;
    }
  }

  toggleExpanded() {
    this.isExpanded = !this.isExpanded;
  }

  handleFileUpload(event) {
    // Update Requirement Record with Content Document Id
    this.contentDocumentId = event?.detail?.files[0]?.documentId;
    console.log(this.contentDocumentId);
    this.markRequirementComplete();
  }
  
  handleDocuSignContract(event) {
    let paramName = this.item.object_api_name === 'Group_Season__c' ? '&Signer_GroupName=' : '&Signer_JudgeName=';
    window.open(
      this.item.docusign_url + '&Signer_RequirementId=' + this.item.requirement_id + paramName + this.item.related_to_name.replaceAll(' ', '+')
    );
  }
  
  handleDocuSignLink() {
    let docParamName = this.item.object_api_name === 'Group_Season__c' 
      ? '&Signer_GroupName=' 
      : '&Signer_JudgeName=';
    let envParamName = this.item.object_api_name === 'Group_Season__c' 
      ? '&EnvelopeField_Group=' 
      : '&EnvelopeField_Judge=';

    let groupName = this.item.related_to_name.substring(0, this.item.related_to_name.indexOf(' | '));
    groupName = this.makeURLSafe(groupName);

    let fullName = this.makeURLSafe(this.item.related_to_name);

    this.copyTextToClipboard(
      this.item.docusign_url + '&Signer_RequirementId=' + this.item.requirement_id + docParamName + fullName.replaceAll(' ', '+') + envParamName + groupName.replaceAll(' ', '+')
    );
    this.showToast('Link copied!', null, 'success', 'dismissable');
  }

  handlePerformerReleaseLink(event) {
    let docParamName = this.item.object_api_name === 'Group_Season__c' 
      ? '&Signer_GroupName=' 
      : '&Signer_JudgeName=';
    let envParamName = this.item.object_api_name === 'Group_Season__c' 
      ? '&EnvelopeField_Group=' 
      : '&EnvelopeField_Judge=';

    let groupName = this.item.related_to_name.substring(0, this.item.related_to_name.indexOf(' | '));
    groupName = this.makeURLSafe(groupName);

    let fullName = this.makeURLSafe(this.item.related_to_name);
    let releaseUrl = '';
    switch(event.target.dataset.type) {
      case 'minor-en':
        releaseUrl = this.item.performer_release_minor_en;
        break;
      case 'minor-es':
        releaseUrl = this.item.performer_release_minor_es;
        break;
      case '18-en':
        releaseUrl = this.item.performer_release_18_en;
        break;
      case '18-es':
        releaseUrl = this.item.performer_release_18_es;
        break;
    }

    this.copyTextToClipboard(releaseUrl + '&Signer_RequirementId=' + this.item.requirement_id + docParamName + fullName.replaceAll(' ', '+') + envParamName + groupName.replaceAll(' ', '+'));
    this.showToast('Link copied!', null, 'success', 'dismissable');
  }
  
  handleStatusChange(event) {
    if (event.detail.status === 'FINISHED' || event.detail.status === 'FINISHED_SCREEN')  {
      this.isComplete = true;
      this.setStatusIcon('Submitted');
    }
  }

  markRequirementComplete() {
    this.isLoading = true;
    updateRequirement({
      recordId: this.item.requirement_id,
      status: 'Submitted',
      contentDocumentId: this.contentDocumentId
    })
    .then(res => {
      this.isComplete = true;
      this.setStatusIcon('Submitted');
    })
    .catch(error => {
      console.error('ERROR updateRequirement', error);
    })
    .finally(() => {
      this.isLoading = false;
    })
  }
}