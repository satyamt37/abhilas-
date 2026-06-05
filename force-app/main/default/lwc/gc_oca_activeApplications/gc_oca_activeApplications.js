import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

import assets from '@salesforce/resourceUrl/GC_OCA_Images';

import deleteOCAApplication from '@salesforce/apex/GC_OCALandingController.deleteApplication';
import getFieldAccountChange from '@salesforce/apex/GC_OCALandingController.getFieldAccountChange';
import resendCoApEmail from '@salesforce/apex/GC_OCALandingController.resendCoApEmail'; 
import saveCoApEmail from '@salesforce/apex/GC_OCALandingController.saveCoApEmail'; 

import GC_INS_Reference from "@salesforce/label/c.GC_INS_Reference";
import GC_OCA_Land_Continue from "@salesforce/label/c.GC_OCA_Land_Continue";
import GC_OCA_Application_Type from "@salesforce/label/c.GC_OCA_Application_Type";
import GC_OCA_CA_Edit_Email from "@salesforce/label/c.GC_OCA_CA_Edit_Email";
import GC_OCALand_ResendEmail from "@salesforce/label/c.GC_OCALand_ResendEmail";
import GC_OCA_Coapp_Header from "@salesforce/label/c.GC_OCA_Coapp_Header";
import GC_OCA_ActiveApplication from "@salesforce/label/c.GC_OCA_ActiveApplication";
import GC_CA_LastSavedLabel from "@salesforce/label/c.GC_CA_LastSavedLabel";
import GC_OCA_PaperApp_Next_Step from "@salesforce/label/c.GC_OCA_PaperApp_Next_Step";
import GC_OCA_CoApplicantNotExistHeader from "@salesforce/label/c.GC_OCA_CoApplicantNotExistHeader";
import GC_OCA_CoApplicantExistHeader from "@salesforce/label/c.GC_OCA_CoApplicantExistHeader";
import GC_OCA_CurrentProgress from "@salesforce/label/c.GC_OCA_CurrentProgress";
import GC_OCA_CA_Save_Email from "@salesforce/label/c.GC_OCA_CA_Save_Email";
import GC_OCA_Button_Label_Cancel from "@salesforce/label/c.GC_OCA_Button_Label_Cancel";
import GC_OCA_DeleteApplication from "@salesforce/label/c.GC_OCA_DeleteApplication";
import GP_Yes from '@salesforce/label/c.GP_Yes';
import GP_No from '@salesforce/label/c.GP_No';
import GC_OCALand_ConfirmResendEmail from '@salesforce/label/c.GC_OCALand_ConfirmResendEmail';

export default class Gc_oca_activeApplications extends NavigationMixin(LightningElement) {
    label = {
        GC_INS_Reference,
        GC_OCA_Land_Continue,
        GC_OCA_Application_Type,
        GC_OCA_CA_Edit_Email,
        GC_OCALand_ResendEmail,
        GC_OCA_Coapp_Header,
        GC_OCA_ActiveApplication,
        GC_CA_LastSavedLabel,
        GC_OCA_PaperApp_Next_Step,
        GC_OCA_CoApplicantNotExistHeader,
        GC_OCA_CoApplicantExistHeader,
        GC_OCA_CurrentProgress,
        GC_OCA_CA_Save_Email,
        GC_OCA_Button_Label_Cancel,
        GC_OCA_DeleteApplication,
        GP_Yes,
        GP_No,
        GC_OCALand_ConfirmResendEmail
    }
    avatarUrl = `${assets}/images/avatar.png`;
    @api oca;
    @api owners;
    @api user;
    isTilePage;
    @track localOwners = [];
    showModal = false;
    selectedOwnerRecord;

    connectedCallback() {
        // console.log('Active applictaion Component - OCA ',  JSON.parse(JSON.stringify(this.oca)));
        // console.log('Active applictaion Component - owners ',  JSON.parse(JSON.stringify(this.owners)));
        // console.log('Active applictaion Component - user ',  JSON.parse(JSON.stringify(this.user)));
        this.checkUrlParameter();
        this.updateOwnerArray();
    }

    updateOwnerArray() {
        const visibleOwners = this.owners.filter(o => Boolean(!o?.Is_Primary__c));
        if (Array.isArray(visibleOwners) && visibleOwners.length > 0) {
            // clone array + clone each object, then add isEditMode
            this.localOwners = visibleOwners.map(o => ({
                ...o,
                isEditMode: false
            }));
        } else {
            this.localOwners = [];
        }
    }

    get dateLastModifiedFormat() {
        let date = new Date(this.oca.LastModifiedDate); 
        let shortMonth = String(date.getUTCMonth()+1).padStart(2,'0');
        let dated = String(date.getUTCDate()).padStart(2,'0');
        let year = date.getUTCFullYear();
        let lastDate = year + "-" + shortMonth + "-" + dated;
        return lastDate;
    }

    get isLoading() {
        if(this.oca == undefined) {
            return true;
        } 
        if(this.isTilePage == true && this.oca.Status__c != 'Waiting on Co-Applicants') return true;
        return false;
    }

    get currentProgress() {
        let progress;
        if(this.oca.Status__c == 'Waiting on Co-Applicants' && this.oca.Last_Saved_Step__c == 'Sign and Submit') {
            progress = 'Application Submitted';
        }  else {
            progress = this.oca.Last_Saved_Step__c;
        }
        return progress
    }

    get nextStep() {
        let step = '';
        if(this.oca.Last_Saved_Step__c == 'Preliminary Questions' && this.oca.Status__c == 'Primary Application') {
            step = 'Applicant Information';
        }
        if(this.oca.Last_Saved_Step__c == 'Business Information' && this.oca.Status__c == 'Primary Application') {
            step = 'Applicant Information';
        }
        if(this.oca.Last_Saved_Step__c == 'Applicant Information' && this.oca.Status__c == 'Primary Application') {
            step =  'Financing';
        }
        if(this.oca.Last_Saved_Step__c == 'Financing Documents' && this.oca.Status__c == 'Primary Application') {
            step =  'Sign & Submit';
        }
        if(this.oca.Last_Saved_Step__c == 'Financing' && this.oca.Status__c == 'Primary Application') {
            step =  'Sign & Submit';
        }
        if(this.oca.Last_Saved_Step__c == 'Sign and Submit' && this.oca.Status__c == 'Primary Application') {
            step = 'Submit Application';
        }
        if(this.oca.Last_Saved_Step__c == 'Sign and Submit' && this.oca.Status__c == 'Waiting on Co-Applicants') {
            step = 'Waiting on Co-Applicant(s)';
        }
        return step;
    }

    get continueBtnExist() {
        return this.oca.Status__c == 'Primary Application'
    }

    get applicationType() {
        let e = (this.oca.Equipment__c == true);
        let other = (this.oca.Parts_Sevices__c == true) || (this.oca.Work_Tools__c == true) || (this.oca.Rental__c == true);
        // Rule 1: Equipment Financing (only Equipment selected)
        if (e && !other) {
            return 'Equipment Financing';
        }
        // Rule 2: Cat Commercial Account (only one/all of the other tiles)
        if (!e && other) {
            return 'Cat Commercial Account';
        }
        // Rule 3: Both (Equipment + any other)
        if (e && other) {
            return 'Equipment Financing & Cat Commercial Account';
        }
        // Nothing selected (or no data) - return blank or "—" per your UX preference
        return '';   
    }

    get isCoApplicantExist() {
        if(this.localOwners.length > 0 && this.oca.Status__c == 'Waiting on Co-Applicants') return true;
    }

    get modalClass() {
        return this.showModal ? 'slds-modal slds-fade-in-open' : 'slds-modal';
    }

    get backdropClass() {
        return this.showModal ? 'slds-backdrop slds-backdrop_open' : 'slds-backdrop';
    }

    async continueApplication() {
        try {
            const currentOca = this.oca;
            if (!currentOca?.Id) {
                this.showToast('Missing Data','OCA Id is not available.', 'error','sticky');
                return;
            }
            const responseData = await getFieldAccountChange({ ocaId: currentOca.Id });
            let targetUrl;
            const dualEnabled = responseData?.dualEnabled === true;
            const startedAsDual = responseData?.ocaStartedAsDual === true;
            if (dualEnabled && startedAsDual) {
                if (this.hasOCADual) {
                    targetUrl = responseData.dualUrl;
                } else if (this.hasCatCard) {
                    targetUrl = responseData.dualCatCardUrl;
                } else {
                    targetUrl = responseData.dualRetailUrl;
                }
            } else {
                if (this.hasOCADual) {
                    targetUrl = responseData.nonDualUrl;
                } else if (this.hasCatCard) {
                    targetUrl = responseData.nonDualCatCardUrl;
                } else {
                    targetUrl = responseData.nonDualRetailUrl;
                }
            }
            if (!targetUrl) {
                this.showToast('Navigation Error','No URL was returned from Apex.', 'error', 'sticky');
                return;
            }
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: targetUrl
                }
            });
        } catch (error) {
            const message =
                error?.body?.message ||
                error?.message ||
                'Unexpected error occurred while continuing the application.';

            this.showToast('Continue Application',message, 'error','sticky');
        }
    }

    editEmail(event) {
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        this.localOwners.forEach(function(o) {
            if(selectedOwnerId == o.Id) {
                o.isEditMode = true;
            }
        })
    }

    saveEmail(event) {
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        let selectedOwner = null;
        let validUniqueEmail = true;
        // let selectedOwnerEmail = this.template.querySelector('input').value;
        let searchT = 'input[name=' + selectedOwnerId + ']';
        // console.log('searchT ' +searchT);
        let selectedOwnerEmail = this.template.querySelector(searchT).value;
        // console.log('selectedOwnerEmail',selectedOwnerEmail);

        this.localOwners.forEach(function(o) {
            if(selectedOwnerId == o.Id) {
                selectedOwner = o;
            }
        }) 
        if(selectedOwner == null) return;
        const primaryApplicatEmail = this.oca.Primary_Applicant_Email__c;
        if (!this.isValidEmail(selectedOwnerEmail)) { 
            this.showToast('Email Validation','Please enter a valid email.', 'error','sticky');
            validUniqueEmail = false;
        }
        if(primaryApplicatEmail == selectedOwnerEmail) {
            this.showToast('Email Validation','Co-applicant email must be different.', 'error', 'sticky');
            validUniqueEmail = false;
        }
        this.localOwners.forEach(coOwner => {
            if ((selectedOwnerEmail === coOwner.Business_Email__c && selectedOwner.Id !== coOwner.Id) ||
                (primaryApplicatEmail === coOwner.Business_Email__c)) {
                    this.showToast('Error', 'Co-applicant email must be different.', 'error','sticky');
                    validUniqueEmail = false;
            }
        });
     
        if(validUniqueEmail) {
            const owner1 = { 
                Id: selectedOwnerId, 
                Business_Email__c: selectedOwnerEmail,
                Online_Credit_Application__c: this.oca.Id
            }; 
            // console.log('Check Owner', owner1);
            saveCoApEmail({ owner : owner1}) 
                .then(() => { 
                    this.localOwners.forEach(function(o) {
                        if(selectedOwnerId == o.Id) {
                            o.isEditMode = false;
                            o.Business_Email__c = selectedOwnerEmail;
                            // selectedOwner = o;
                        }
                    })
                }) 
                .catch(error => { 
                    this.showToast('Operation un-successful',error.body.message, 'error', 'sticky'); 
                }); 
        }
        
    }

    cancelEmailUpdate(event) {
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        this.localOwners.forEach(function(o) {
            if(selectedOwnerId == o.Id) {
                o.isEditMode = false;
            }
        })
    }

    handleResendEmail(event) {
        this.showModal = true;
        const selectedOwnerId = event.currentTarget.dataset.ownerid;
        const selectedOwnerName = event.currentTarget.dataset.ownername;
        const selectedOwnerEmail = event.currentTarget.dataset.owneremail;
        this.selectedOwnerRecord = {
            Id: selectedOwnerId,
            name: selectedOwnerName,
            Business_Email__c: selectedOwnerEmail
        };
        // console.log('Selected Owner Record',this.selectedOwnerRecord);
    }

    closeResendModal() {
        this.showModal = false;
    }

    resendEmail(event) {
        // console.log('row is:' + JSON.stringify(row));
        resendCoApEmail({ owner: this.selectedOwnerRecord}) 
            .then((result) => { 
                // console.log('Email successfully resent', result); 
            }) 
            .catch((error) => { 
                // console.error('Error in resending email', error.body.message); 
            }); 
        this.closeResendModal();
    } 

    async deleteApplication() {
        // console.log('Inside Delete Application functionality');
        const ocaId = this.oca?.Id;
        if (!ocaId) {
            this.showToast('Missing Data','Online Credit App Id not found.', 'error', 'sticky');
            return;
        }
        try {
            const detailedResponse = await deleteOCAApplication({ ocaId });
            if (detailedResponse?.isSuccess) {
                this.showToast('Delete Application',detailedResponse?.message || 'Delete Successful', 'success', 'dismissable');
                // Navigate to /gc-oca-tab (same as Aura navigateToURL)
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/gc-oca-tab'
                    }
                });
            } else {
                this.showToast('Delete Application',detailedResponse?.message || 'Delete failed.', 'error', 'sticky');
            }
        } catch (error) {
            // Handle unexpected Apex/runtime errors
            this.showToast('Unexpected Error',this.reduceError(error), 'error', 'sticky');
        }
       
    }

    checkUrlParameter() {
        const query = window.location.search || "";
	    const match = query.match(/[?&]displayTilePage=([^&]*)/);
	    const raw = match ? decodeURIComponent(match[1]) : null;
	    const val = raw === "true" || raw === true;
        this.isTilePage = val;
    }

    isValidEmail(email) {
        const regExpEmailformat = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return regExpEmailformat.test(email);
    }

    showToast(title, message, variant = 'info', mode = 'dismissable') {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant,
                mode
            })
        );
    }

    reduceError(error) {
        // Common Salesforce error shapes
        if (Array.isArray(error?.body)) {
            return error.body.map(e => e.message).join(', ');
        }
        return error?.body?.message || error?.message || 'Unknown error';
    }
}