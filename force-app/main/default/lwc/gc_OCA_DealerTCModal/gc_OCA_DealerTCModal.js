import { LightningElement, track, api, wire } from 'lwc';
import { generateUrl } from 'lightning/fileDownload';
import GC_OCA_DealerModal_AcknowledgeNote from '@salesforce/label/c.GC_OCA_DealerModal_AcknowledgeNote';
import GC_OCA_DealerModal_AdditionalInfo from '@salesforce/label/c.GC_OCA_DealerModal_AdditionalInfo';
import GC_OCA_DealerModal_ApplicationInfo from '@salesforce/label/c.GC_OCA_DealerModal_ApplicationInfo';
import GC_OCA_DealerModal_ApplicationInfo2 from '@salesforce/label/c.GC_OCA_DealerModal_ApplicationInfo2';
import GC_OCA_DealerModal_AuthorizeInfo_Part1 from '@salesforce/label/c.GC_OCA_DealerModal_AuthorizeInfo_Part1';
import GC_OCA_DealerModal_AuthorizeInfo_Part2 from '@salesforce/label/c.GC_OCA_DealerModal_AuthorizeInfo_Part2';
import GC_OCA_DealerModal_DisclaimerForNoAuthorize from '@salesforce/label/c.GC_OCA_DealerModal_DisclaimerForNoAuthorize';
import GC_OCA_DealerModal_FirstSection from '@salesforce/label/c.GC_OCA_DealerModal_FirstSection';
import GC_OCA_DealerModal_FirstSection_Sub from '@salesforce/label/c.GC_OCA_DealerModal_FirstSection_Sub';
import GC_OCA_DealerModal_FirstSection_Sub2 from '@salesforce/label/c.GC_OCA_DealerModal_FirstSection_Sub2';
import GC_OCA_DealerModal_Header from '@salesforce/label/c.GC_OCA_DealerModal_Header';
import GC_OCA_DealerModal_SecondSection from '@salesforce/label/c.GC_OCA_DealerModal_SecondSection';
import GC_OCA_DealerModal_SecondSection_Sub from '@salesforce/label/c.GC_OCA_DealerModal_SecondSection_Sub';
import GC_OCA_DealerModal_SubHeader from '@salesforce/label/c.GC_OCA_DealerModal_SubHeader';
import GC_OCA_Required_Fields from '@salesforce/label/c.GC_OCA_Required_Fields';
import GC_OCA_DealerModal_Authorize from '@salesforce/label/c.GC_OCA_DealerModal_Authorize';
import GC_OCA_Label_Signature from '@salesforce/label/c.GC_OCA_Label_Signature';
import GC_OCA_DealerModal_Review from '@salesforce/label/c.GC_OCA_DealerModal_Review';
import GC_OCA_DealerModal_Review2 from '@salesforce/label/c.GC_OCA_DealerModal_Review2';
import GC_OCA_DealerModal_Review3 from '@salesforce/label/c.GC_OCA_DealerModal_Review3';
import GC_OCA_DealerModal_TC_View from '@salesforce/label/c.GC_OCA_DealerModal_TC_View';
import GC_OCA_DealerModal_TC from '@salesforce/label/c.GC_OCA_DealerModal_TC';
import GC_OCA_DealerModal_AuthorizeInfo_selectone from '@salesforce/label/c.GC_OCA_DealerModal_AuthorizeInfo_selectone';
import GC_OCA_DealerModal_FirstSection_Sub3 from '@salesforce/label/c.GC_OCA_DealerModal_FirstSection_Sub3';
import GC_OCA_yessharewithdealer from '@salesforce/label/c.GC_OCA_yessharewithdealer';
import GC_OCA_nokeepwithcatfi from '@salesforce/label/c.GC_OCA_nokeepwithcatfi';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import createPdfNAttach from '@salesforce/apex/GC_OCA_DealerTC_Modal_Controller.createPdfNAttach';
import sendOCAdetail from '@salesforce/apex/GC_OCALandingController.sendOCAdetail';
import getDealerTermsUrl from '@salesforce/apex/GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl';


export default class Gc_OCA_DealerTCModal extends LightningElement {

    @track selectedTermsOption = '';
    @track selectedAuthorizeOption = 'yes'; // US:95692
    @track showTermsSection = false;
    @track showDisclaimerText = false;
    @track dealerTCSignature = '';
    @api ocarec;
    ocarecUpdated;
    @track isLoading = false;
    conDocLink;
    downloadUrl = '';
    openUrl = '';
    dealerTCLinkClicked = false;
    contentDocumentId;
    conVer;

    label = {
        GC_OCA_DealerModal_AcknowledgeNote,
        GC_OCA_DealerModal_AdditionalInfo,
        GC_OCA_DealerModal_ApplicationInfo,
        GC_OCA_DealerModal_ApplicationInfo2,
        GC_OCA_DealerModal_AuthorizeInfo_Part1,
        GC_OCA_DealerModal_AuthorizeInfo_Part2,
        GC_OCA_DealerModal_DisclaimerForNoAuthorize,
        GC_OCA_DealerModal_FirstSection,
        GC_OCA_DealerModal_FirstSection_Sub,
        GC_OCA_DealerModal_FirstSection_Sub2,
        GC_OCA_DealerModal_Header,
        GC_OCA_DealerModal_SecondSection,
        GC_OCA_DealerModal_SecondSection_Sub,
        GC_OCA_DealerModal_SubHeader,
        GC_OCA_Required_Fields,
        GC_OCA_DealerModal_Authorize,
        GC_OCA_Label_Signature,
        GC_OCA_DealerModal_Review,
        GC_OCA_DealerModal_Review2,
        GC_OCA_DealerModal_Review3,
        GC_OCA_DealerModal_TC_View,
        GC_OCA_DealerModal_TC,
        GC_OCA_DealerModal_AuthorizeInfo_selectone,
        GC_OCA_DealerModal_FirstSection_Sub3,
        GC_OCA_yessharewithdealer,
        GC_OCA_nokeepwithcatfi
    };

    get options() {
        return [
            { label: 'Yes', value: 'yes' },
            { label: 'No', value: 'no' },
        ];
    }

    get opts() {
        return [
            { label: 'Yes', value: 'yes' },
            { label: 'No', value: 'no' },
        ];
    }

    get isYesSelected() {
    return this.selectedAuthorizeOption === 'yes';
    }

    get isNoSelected() {
        return this.selectedAuthorizeOption === 'no';
    }

    get isTermsChecked() {
    return this.selectedTermsOption === 'yes';
    }

    handleTermsCheckboxChange(event) {
        this.selectedTermsOption = event.target.checked ? 'yes' : 'no';
    }

    connectedCallback() {
       // console.log('this.ocarec before dealer name ' + JSON.stringify(this.ocarec));

        sendOCAdetail({
            ocaRec: JSON.stringify(this.ocarec.oca)
        })
            .then((result) => {
                this.ocarecUpdated = result;

                //console.log('ocarecUpdated with dealer name' + JSON.stringify(this.ocarecUpdated));
                this.isLoading = true;

            })
            .catch((error) => {
                //console.log('error');
            });
        this.showTermsSection = true; // US:95692
        this.showDisclaimerText = false;
    }

    // handleRadioChange(event) {
    //     this.selectedAuthorizeOption = event.detail.value;
    //     if (this.selectedAuthorizeOption === 'yes') {
    //         this.showTermsSection = true;
    //         this.showDisclaimerText = false;
    //     } else if (this.selectedAuthorizeOption === 'no') {
    //         this.showTermsSection = false;
    //         this.showDisclaimerText = true;
    //     }
    // }

    handleRadioChange(event) {
    this.selectedAuthorizeOption = event.target.value;
    
    if (this.selectedAuthorizeOption === 'yes') {
        this.showTermsSection = true;
        this.showDisclaimerText = false;
    } else if (this.selectedAuthorizeOption === 'no') {
        this.showTermsSection = false;
        this.showDisclaimerText = true;
        // Reset terms to 'no' when authorization is denied
        this.selectedTermsOption = 'no'; 
        this.dealerTCSignature = '';
    }
}

    handleOpenModal(event) {
        this.dealerTCLinkClicked = true;

        getDealerTermsUrl({
            ocaRec: JSON.stringify(this.ocarec.oca),
            dealerTCViewed: this.dealerTCLinkClicked
        })
            .then((result) => {
                
                this.conVer = result;

               // this.contentDocumentId = this.conDocLink.ContentDocumentId;

               // console.log('conDocLink = ' + JSON.stringify(this.conDocLink));
               // console.log('conDocLink ContentDocumentId = ' + JSON.stringify(this.conDocLink.ContentDocumentId));
              //  console.log('conDocLink ContentDocumentId 2 = ' + this.conDocLink.ContentDocumentId);
                // console.log('conDocLink ContentDocumentId data = '+JSON.stringify(this.conDocLink.ContentDocumentId.data.Id));

                //downloadUrl = '/sfc/servlet.shepherd/document/download/'+this.conDocLink.ContentDocumentId ;
              //  this.downloadUrl = '../sfc/servlet.shepherd/document/download/' + this.conDocLink.ContentDocumentId + "?operationContext=S1";
               // console.log('downloadUrl = ' + this.downloadUrl);
                // this.downloadUrl = '..sfc/servlet.shepherd/version/renditionDownload?rendition=JPGZ&versionId='+ ''this.conDocLink.LatestPublishedVersionId'';
               
                this.openUrl = '../sfc/servlet.shepherd/version/download/'+this.conVer.Id;
                //console.log('this.conDocLink.VersionDataUrl = ' + this.conVer.VersionDataUrl); 
               // console.log('openUrl = ' + this.openUrl); 
                window.open(this.conVer.VersionDataUrl, '_blank');
                //window.open(this.openUrl, '_blank');

                // downloadUrl = generateUrl(this.conDocLink.ContentDocumentId); 
                 //window.open(downloadUrl); 

                this.isLoading = true;
                return false;

            })
            .catch((error) => {
                //console.log('error...' + error);
            });
    }

    handleTermsRadioChange(event) {
        this.selectedTermsOption = event.detail.value;
    }

    handleSign(event) {
        this.dealerTCSignature = event.target.value;
    }

    // get isFinishDisabled() {
    //     // Condition 1: If no selection is made for Authorization, disable button
    //     if (!this.selectedAuthorizeOption) {
    //         return true;
    //     }

    //     // Condition 2: If "No" is selected, button is enabled
    //     if (this.selectedAuthorizeOption === 'no') {
    //         return false;
    //     }

    //     // Condition 3: If "Yes" is selected, both Terms & Signature must be filled
    //     return !(this.selectedTermsOption && this.dealerTCSignature &&this.dealerTCLinkClicked);
    // }

    get isFinishDisabled() {
    if (!this.selectedAuthorizeOption) return true;
    if (this.selectedAuthorizeOption === 'no') return false;

    // Requirement: Must be 'yes', must have signature, and must have clicked the T&C link
    return !(this.selectedTermsOption === 'yes' && this.dealerTCSignature && this.dealerTCLinkClicked);
    }

    async handleFinish() {
        this.openModel = false;

        let today = new Date();
        let localDate = today.getFullYear() + '-' + 
                        String(today.getMonth() + 1).padStart(2, '0') + '-' + 
                        String(today.getDate()).padStart(2, '0'); 

        const fields = {
            Id: this.ocarec?.oca?.Id,
            Authorize_Application_Sharing__c: this.selectedAuthorizeOption,
            Dealer_T_Cs_Agreement__c: this.selectedTermsOption,
            Dealer_T_Cs_Signature__c: this.dealerTCSignature,
            Dealer_Sharing_Form_Submitted__c: localDate
        };
        // console.log('fields.Dealer_T_Cs_Agreement__c'+ fields.Dealer_T_Cs_Agreement__c);
        // console.log('fields.Authorize_Application_Sharing__c'+ fields.Authorize_Application_Sharing__c);
        const recordInput = { fields };

        const resultTnCFinish = await updateRecord(recordInput);
       // console.log(resultTnCFinish);
       // console.log('contentDocumentId = ' + this.contentDocumentId);
        createPdfNAttach({ 
            ocaId: this.ocarec?.oca?.Id
        });
        //this.showToast('Success', 'Record updated successfully', 'success');
        //this.navigateToRecord();

        window.open("gc-oca-tab", "_self");
        this.displayDealerTNCModel = false;
    }

/*
    navigateToRecord() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.ocarec?.oca?.Id,
                objectApiName: 'Online_Credit_Application__c',
                actionName: 'view'
            }
        });
    }*/

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

}