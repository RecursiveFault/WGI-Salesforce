import { LightningElement, api } from 'lwc';
import updateRequirement from '@salesforce/apex/WGI_Directors_Controller.updateRequirement';
import Utils from 'c/utils';

export default class Wgi_dir_checklistItem extends Utils {
  @api item;

  isLoading = false;
  isExpanded = false;
  statusIcon;

  acceptedFormats = ['.pdf', '.png', '.jpg', '.jpeg', '.doc', '.docx'];

  connectedCallback() {
    this.setStatusIcon(this.item.status);
    this.setActionType(this.item.action);
    this.status = this.item.status;
    this.submittedDate = this.item.submitted_date_formatted;
  }

  setStatusIcon(status) {
    this.status = status;
    this.isComplete = status == 'Submitted' || status == 'Complete';
    this.submittedDate = this.isComplete && this.item.submitted_date_formatted
      ? this.item.submitted_date_formatted
      : 'Just Now';

    switch (status){
      case 'Incomplete':
        this.statusIcon = 'action:close';
        break;
      case 'Submitted':
        this.statusIcon = 'action:check';
        break;
      case 'Returned':
        this.statusIcon = 'action:recall';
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
    this.isDocuSign = false;
    this.isFlow = false;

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
      case 'Launch a Flow':
        this.isFlow = true;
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
    window.open(this.item.docusign_url);
  }
  
  handleDocuSignLink() {
    this.copyTextToClipboard(this.item.docusign_url);
  }
  
  handleFlow(event) {
    // Launch Flow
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