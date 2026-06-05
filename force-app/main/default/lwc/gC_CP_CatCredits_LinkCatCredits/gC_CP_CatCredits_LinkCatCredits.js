import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// Labels
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import catCreditsSuccessHeader from "@salesforce/label/c.GC_CP_CatCredits_SuccessHeader";
import catCreditsSuccessDescription from "@salesforce/label/c.GC_CP_CatCredits_SuccessDescription";
import showCatCreditLabelButton from "@salesforce/label/c.GC_CP_CatCredits_ShowCatCreditButton";
import catCreditsHeader from "@salesforce/label/c.GC_CA_CatCreditsHeader";
import catCreditsAccNumberLabel from "@salesforce/label/c.GC_CA_CatCreditsAccNumberImputPlaceholder";
import catCreditsAccNameLabel from "@salesforce/label/c.GC_CA_CatCreditsAccNamePlaceholder";
import catCreditLinkSuccess from "@salesforce/label/c.GC_CP_CatCredits_SuccessLink";

// Apex
import linkCatCredit from '@salesforce/apex/GC_CP_CatCredits_ManageCatCredits.linkCatCredit';
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

export default class GC_CP_CatCredits_LinkCatCredits extends NavigationMixin(LightningElement) {

    encryptedData;

    @track account_number_label_placeholder = '*'.concat(catCreditsAccNumberLabel);
    @track account_name_label_placeholder = '*'.concat(catCreditsAccNameLabel);
    @track catCreditsHeading = catCreditsHeader.toUpperCase();
    @track isLinkCreditSuccess = false;
    @track isSpinner = false;
    @track catCreditsAccountNumber = '';
    @track catCreditsAccountName = '';

    labelsArr = {
        catCreditLinkSuccess,
        catCreditsAccNumberLabel,
        catCreditsAccNameLabel,
        catCreditsSuccessHeader,
        catCreditsSuccessDescription,
        showCatCreditLabelButton,
        submitButtonLabel
    };

    // To capture the values that the user input for the CPC Account Number and Name
    catCreditsItemChange(event) {
        var itemName = event.target.name;
        var itemValue = event.target.value;

        if (itemValue !== null && itemValue !== "" && itemValue !== undefined) {
            if (itemName === catCreditsAccNumberLabel) {
                this.catCreditsAccountNumber = itemValue;
            }
            else {
                this.catCreditsAccountName = itemValue;
            }
        }
    }

    /*
        Calls the Apex Method "linkCatCredit", which check if the Account Number and Name that the User inputted
        are valids for the Cat Credits linking process and returned it's result as a toast message.
    */
    handleCatCreditsSubmit() {

        const linkCatCreditData = {
            'cpcAccNumber': this.catCreditsAccountNumber,
            'cpcAccName': this.catCreditsAccountName
        };

        this.linkCatCreditData = btoa(JSON.stringify(linkCatCreditData));

        this.isSpinner = true;

        // Call Apex controller method to link contract
        getsignedEncryption({
            token: this.linkCatCreditData
        })
        .then((result) => {
            this.encryptedData = result; // Store the result in a variable
            //this.showSpinner();
            linkCatCredit({
            token: this.encryptedData
            }).then((result) => {
            if (!result.isSuccess) {
                this.showErrorToast(result.message);
            } else {
                this.isLinkCreditSuccess = true;
                //this.showCatCreditsSection = false;
                this.showSuccessToast(this.labelsArr.catCreditLinkSuccess);
            }
            this.isSpinner = false;
        }).catch((error) => {
            this.showErrorToast(error.message);
            this.isSpinner = false;
        }); 
        }).catch((error) => {
            this.showErrorToast(error.message);
                this.isSpinner = false;
            }); 
    }

    /*
        Redirects the User to the Cat Credits Summary page when the "Show Cat Credit Button" is clicked.
    */
    showCatCreditList(event) {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: 'gc-cp-catcreditssummary'
            }
        });

    }

    /*
        Displays any error massage that gets as a parameter
    */
    showErrorToast(message) {
        const evt = new ShowToastEvent({
            message: message,
            variant: "error",
            mode: "sticky"
        });
        this.dispatchEvent(evt);
    }

    /*
        Displays any success massage that gets as a parameter
    */
    showSuccessToast(message) {
        const evt = new ShowToastEvent({
            message: message,
            variant: "success",
            duration: '3000'
        });
        this.dispatchEvent(evt);
    }
}