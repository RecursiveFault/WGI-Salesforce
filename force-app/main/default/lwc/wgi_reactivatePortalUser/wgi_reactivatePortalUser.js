import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { refreshApex } from '@salesforce/apex';
import getLinkedUser from '@salesforce/apex/ReactivatePortalUserController.getLinkedUser';
import reactivatePortalUser from '@salesforce/apex/ReactivatePortalUserController.reactivatePortalUser';

export default class Wgi_reactivatePortalUser extends LightningElement {
    @api recordId;

    _wiredUserResult;
    user = undefined;
    isLoading = true;

    @wire(getLinkedUser, { contactId: '$recordId' })
    wiredUser(result) {
        this._wiredUserResult = result;
        this.isLoading = false;
        if (result.data !== undefined) {
            this.user = result.data;
        }
    }

    get hasNoUser() {
        return !this.isLoading && this.user === null;
    }

    get isAlreadyActive() {
        return !this.isLoading && this.user && this.user.IsActive;
    }

    get isInactive() {
        return !this.isLoading && this.user && !this.user.IsActive;
    }

    get userName() {
        return this.user ? this.user.Name : '';
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleReactivate() {
        this.isLoading = true;
        reactivatePortalUser({ contactId: this.recordId })
            .then(() => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Portal user has been reactivated.',
                    variant: 'success'
                }));
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch(error => {
                this.isLoading = false;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || 'An error occurred while reactivating the user.',
                    variant: 'error'
                }));
            });
    }
}
