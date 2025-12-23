import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';

export default class LwcConfirmationCode extends LightningElement {
    confirmationCode;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        this.confirmationCode = currentPageReference?.state?.confirmationCode;
    }
}