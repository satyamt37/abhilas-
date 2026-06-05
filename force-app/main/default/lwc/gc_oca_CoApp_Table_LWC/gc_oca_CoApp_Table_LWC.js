import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveCoApEmail from '@salesforce/apex/GC_OCALandingController.saveCoApEmail'; 
import resendCoApEmail from '@salesforce/apex/GC_OCALandingController.resendCoApEmail'; 
import CO_APP_LABEL from '@salesforce/label/c.GC_OCA_CoApp_Table_CoApp';
import CO_APP_LABEL_AU  from '@salesforce/label/c.GC_OCA_CoApp_Table_CoApp_AU'; //US 71577
import EMAIL_LABEL from '@salesforce/label/c.GC_OCA_CoApp_Table_Email';
import STATUS_LABEL from '@salesforce/label/c.GC_OCA_CoApp_Table_Status';
import ACTION_LABEL from '@salesforce/label/c.GC_OCA_CoApp_Table_Action';
import GC_OCA_CA_Resend_Email from '@salesforce/label/c.GC_OCA_CA_Resend_Email';
import modalHeading from '@salesforce/label/c.GC_OCALand_ResendEmail';
import modalContent from '@salesforce/label/c.GC_OCALand_ConfirmResendEmail';
import noButtonLabel from '@salesforce/label/c.GP_No';
import yesButtonLabel from '@salesforce/label/c.GP_Yes';
import gcOcaCaEditEmail from '@salesforce/label/c.GC_OCA_CA_Edit_Email';
import GC_OCA_CA_Save_Email from '@salesforce/label/c.GC_OCA_CA_Save_Email';



export default class GcOcaLanding extends LightningElement {
    @api coOwners;
    @api variOnlineCreditApp;
    @track isPhone = false; // Assuming you will get the device type from some service
    @track showModal = false;
    @track resendEmailOwner; // This will store the selected owner's data

    gcOcaCoAppTableCoApp = CO_APP_LABEL;
    gcOcaCoAppTableCoAppAU = CO_APP_LABEL_AU; // US 71577
    gcOcaCoAppTableEmail = EMAIL_LABEL;
    gcOcaCoAppTableStatus = STATUS_LABEL;
    gcOcaCoAppTableAction = ACTION_LABEL;
    gcOcaCaResendEmail =GC_OCA_CA_Resend_Email;
    gcOcaCaEditEmail = gcOcaCaEditEmail;
    saveEmail =GC_OCA_CA_Save_Email;
    GC_OCALand_ResendEmail= modalHeading;
    GC_OCALand_ConfirmResendEmail = modalContent;
    GP_No = noButtonLabel;
    GP_Yes= yesButtonLabel;

    handleEditEmail(event) { 
      
        const selectedOwnerId = event.currentTarget.dataset.ownerid; 
        const selectedEmail = event.currentTarget.dataset.value; 
        //console.log('im here edit'+ selectedEmail); 
        this.coOwners = this.coOwners.map(coOwner => { 
            return coOwner.Id === selectedOwnerId ? { ...coOwner, iseditemailmode: true } : coOwner; 
        }); 
       // console.log('35: ' +  JSON.stringify(this.coOwners)); 
    } 

    handleCancelEmail(event) {
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        this.coOwners = this.coOwners.map(coOwner => {
            return coOwner.Id === selectedOwnerId ? 
                { ...coOwner, iseditemailmode: false, Business_Email__c: coOwner.actualBusinessEmail } : coOwner;
        });
    }

    handleSaveEmail(event) {
        //console.log('handleSaveEmail --> ' )
        const selectedOwnerId = event.target.title;
        let selectedOwnerEmail = '';
        let selectedOCAId = '';
        let validUnique = true;

        // Validate email and uniqueness
        this.coOwners.forEach(coOwner => {
            if (coOwner.Id === selectedOwnerId) {
                selectedOwnerEmail = event.target.closest('tr').querySelector('lightning-input').value; // Added for US: 58372
                selectedOCAId = this.variOnlineCreditApp.Id; // US: 58372
            }
        });

        if (!selectedOwnerEmail) {
            this.showToast('Error', 'Please enter value.', 'error');
            validUnique = false;
        } else if (!this.isValidEmail(selectedOwnerEmail)) {
            this.showToast('Error', 'Please enter a valid email.', 'error');
            validUnique = false;
        }

        const primaryApplicatEmail = this.variOnlineCreditApp.Primary_Applicant_Email__c;
        this.coOwners.forEach(coOwner => {
            if ((selectedOwnerEmail === coOwner.Business_Email__c && selectedOwnerId !== coOwner.Id) ||
                (primaryApplicatEmail === coOwner.Business_Email__c)) {
                this.showToast('Error', 'Co-applicant email must be different.', 'error');
                validUnique = false;
            }
        });
 //console.log('validUnique --> '  +validUnique)
        if (validUnique) { 
            // US: 58372 Added by Harshdeep 
            // Passed the oca Id as in controller method as it is requred to check the access to object after security changes added to method. 
            const owner1 = { Id: selectedOwnerId, Business_Email__c: selectedOwnerEmail ,Online_Credit_Application__c: selectedOCAId}; 
            saveCoApEmail({ owner : owner1}) 
                .then(() => { 
                    // console.log('success --> '  ) 
                    this.coOwners = this.coOwners.map(coOwner => { 
                    return coOwner.Id === selectedOwnerId ? 
                            { ...coOwner, iseditemailmode: false, Business_Email__c: selectedOwnerEmail,actualBusinessEmail: selectedOwnerEmail } : coOwner; 
                    }); 
                }) 
                //console.log('after upadte:' + this.coOwners) 
                .catch(error => { 
                    this.showToast('Error', error.body.message, 'error'); 
                }); 
        } 
    }

    isValidEmail(email) {
        const regExpEmailformat = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return regExpEmailformat.test(email);
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant,
        });
        this.dispatchEvent(event);
    }

    // Added for US: 58372 by Harshdeep
 // Getter for modal class, adds 'slds-fade-in-open' when modal is visible
    get modalClass() {
        return this.showModal ? 'slds-modal slds-fade-in-open' : 'slds-modal';
    }

      // Show the email model after sending Email
    openEmailModalNew(event) {
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        const selectedOwnerName = event.currentTarget.dataset.ownername;
        const selectedOwnerEmail = event.currentTarget.dataset.owneremail;

        // Create the row object 
        const row = {
            Id: selectedOwnerId,
            name: selectedOwnerName,
            Business_Email__c: selectedOwnerEmail
        };
       //console.log('row is:' + JSON.stringify(row));

        // Set the owner data and open the modal
        this.resendEmailOwner = row;
        this.showModal = true;
    }

    // Close modal
    closeResendModal() {
        this.showModal = false;
    }

// Getter for backdrop class, which adds 'slds-backdrop_open' when modal is shown
    get backdropClass() {
        return this.showModal ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
    }

    resendEmail() { 
        resendCoApEmail({ owner: this.resendEmailOwner }) 
            .then((result) => { 
               // console.log('Email successfully resent'); 
                this.closeResendModal(); // Close the modal upon success 
            }) 
            .catch((error) => { 
                //console.error('Error in resending email', error.body.message); 
            }); 
    } 
    // end US: 58372
}