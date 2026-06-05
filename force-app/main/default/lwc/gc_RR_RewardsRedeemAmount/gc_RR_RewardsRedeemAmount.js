import { LightningElement, api, track } from 'lwc';
import redeem_Btn_label from "@salesforce/label/c.GC_CA_Redeem";

import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';
import redemptionConfirmation from '@salesforce/label/c.GC_CA_RedemptionConfirmation';
import redeem_success_message from '@salesforce/label/c.GC_CA_AmountRedeemSuccessMessage';
import DefaultExceptionMsg from '@salesforce/label/c.GC_CA_Web_DefaultExceptionMsg';
import redemptionDisabledMsg from '@salesforce/label/c.GC_RR_RedemptionDisabledMsg';

import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import redeemAmountCss from "@salesforce/resourceUrl/GC_CA_CSS";

import CatVantageRewards from '@salesforce/label/c.GC_RR_CatVantageRewards';
import ContactEmailBlankPopupMessage from '@salesforce/label/c.GC_RR_ContactEmailBlankPopupMessage';
import ContactEmailBlankPopupNote from '@salesforce/label/c.GC_RR_ContactEmailBlankPopupNote';

import RewardsPointsBalance from '@salesforce/label/c.GC_RR_RewardsPointsBalance';
import RewardsPointsBalanceInfo from '@salesforce/label/c.GC_RR_RewardsPointsBalanceInfo';
import RewardsRedeemPlaceholder from '@salesforce/label/c.GC_RR_RewardsRedeemPlaceholder';
import RewardsTemporarilyUnavailable from '@salesforce/label/c.GC_RR_RewardsTemporarilyUnavailable';

import PleaseEnterRedeemAmount from "@salesforce/label/c.GC_RR_PleaseEnterRedeemAmount";
import PleaseEnterMinimumAmount from "@salesforce/label/c.GC_RR_PleaseEnterMinimumAmount";
import RedeemAmountCannotExceed from "@salesforce/label/c.GC_CA_RedeemAmountCannotExceed";

import RewardsPointsToRedeem from "@salesforce/label/c.GC_RR_RewardsPointsToRedeem";
import RewardsCatCardValue from "@salesforce/label/c.GC_RR_RewardsCatCardValue";
import RewardsContactEmail from "@salesforce/label/c.GC_RR_RewardsContactEmail";
import RewardsContactEmailHelp from "@salesforce/label/c.GC_RR_RewardsContactEmailHelp";
import RewardsRedeemErrorMessage from "@salesforce/label/c.GC_RR_RewardsRedeemErrorMessage";
import RewardsPoints from "@salesforce/label/c.GC_RR_Points_Label";

//import createRewardsTransaction from "@salesforce/apex/GC_RR_RewardRedeemController.createRewardsTransaction";
//import createRewardsTransactionMX from "@salesforce/apex/GC_RR_RewardRedeemController.createRewardsTransactionMX";
import updateCatCardRewardsBalance from "@salesforce/apex/GC_RR_RewardRedeemController.updateCatCardRewardsBalance";
import getRedemptionMultiplyingFactor from "@salesforce/apex/GC_RR_RewardRedeemController.getRedemptionMultiplyingFactor";
import getFormattedCustomLabelByName from "@salesforce/apex/GC_RR_RewardRedeemController.getFormattedCustomLabelByName";

//US-51655 security vulnerabilities
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

export default class Gc_RR_RewardsRedeemAmount extends LightningElement {

    labels = {
        CatVantageRewards,
        ContactEmailBlankPopupMessage,
        ContactEmailBlankPopupNote,
        RewardsPointsBalance,
        RewardsPointsBalanceInfo,
        RewardsRedeemPlaceholder,
        RewardsTemporarilyUnavailable,
        RewardsPointsToRedeem,
        RewardsCatCardValue,
        RewardsContactEmail,
        RewardsContactEmailHelp,
        RewardsPoints
    };

    rewards_lable = {
        redeem_Btn_label,
        cancel_button,
        confirm_button,
        redemptionConfirmation
    }

    @api accountData;
    @api contactEmail;
    @api rewardsTemporarilyUnavailable = false;
    @api rewardsBalValue = 0;
    @api isIntPage;
    @api vipRedEnabled;
    @track isSpinner = false;
    @track isRedemptionSpinner = false;
    @track isRedemptionModalOpen = false;
    @track allowRedemptionPopUp = false;
    @api checkPastDue;
    @api disableRedemption;
    encryptedData
    loyaltyAccountData;
    catCardAccountData;
    currencyIsoCode;

    redeemAmount = "";
    redeemAmountValue;
    redeemVariant = "label-hidden";
    keyCodeValue;
    mimAmtRequired = "";
    minAmountForRedeem = 25;
    redeem_amount;
    redeemAmountPopUp;
    enterKeyCodeFlag = false;
    confirmModalSpinner = false;
    @track ShowConfirmModalSpinner = false; //54180 11/23/2024
    redemptionMultiplyingFactor = 1;  // Default to 1
    @track customLabelValidation;

    async connectedCallback() {
         
        // Used to Import external css
        loadStyle(this, redeemAmountCss + "/redeemrewards.css");

        // For Cat Card Value
        if (this.accountData != undefined && this.accountData != null) {
            this.loyaltyAccountData = this.accountData.loyaltyAccountData;
            this.catCardAccountData = this.accountData.catCardAccountData;
            this.currencyIsoCode = this.loyaltyAccountData.CurrencyIsoCode;
            this.getMultiplyingFactor();
        }

        // For Showing the validation toast in the required order
        
        // There's no Cat Card Linked so redemption is allowed
        if (this.catCardAccountData.length == 0) {
            // Check if the loyalty account is linked to a Reward Contact
            if (this.contactEmail === '' || this.contactEmail === null || this.contactEmail === undefined) {
                this.allowRedemptionPopUp = false;
                await this.getValidationCustomLabel('GC_RR_No_Rewards_Contact_Found_Error');
            }
            // Everything is alright, redemption allowed
            else {
                this.allowRedemptionPopUp = true;
            }
        }
        // There are multiple Cat Cards Linked so redemption is not allowed
        else if (this.catCardAccountData.length > 1) {
            this.allowRedemptionPopUp = false;
            await this.getValidationCustomLabel('GC_RR_Multiple_Cat_Cards_Error_Message');
        }

        // There's just one Cat Card Linked so we need to check if redemption is allowed
        else {
            const vipName = this.catCardAccountData[0].VIP_Name_TSYS__c;

            // If VIP_Name_TSYS__c is not blank redemption is not allowed
            if (vipName != undefined && vipName != null && vipName != '') {
                if (this.vipRedEnabled == true) {
                    this.allowRedemptionPopUp = true;
                }
                else {
                    this.allowRedemptionPopUp = false;
                    await this.getValidationCustomLabel('GC_RR_VIP_Cat_Card_Account_Linked');
                }
            }
            //customer Cat Card Past Due is 75+ days
            else if (this.checkPastDue == true) {
                this.allowRedemptionPopUp = false;
                await this.getValidationCustomLabel('GC_RR_CatCardPastDue75Days');
            }
            else {
                // If there's is not contact's email meaning there's no reward contact linked, redemption not allowed
                if (this.contactEmail === '' || this.contactEmail === null || this.contactEmail === undefined) {
                    this.allowRedemptionPopUp = false;
                    await this.getValidationCustomLabel('GC_RR_No_Rewards_Contact_Found_Error');
                }
                // Everything is alright, redemption allowed
                else {
                    this.allowRedemptionPopUp = true;
                }
            }
        }
        this.hideSpinner();
    }

    @api
    reload(loyaltyAccountData, catCardAccountData) {
        this.loyaltyAccountData = loyaltyAccountData;
        this.catCardAccountData = catCardAccountData;
    }

    // renderedCallback(){
    // }

    getMultiplyingFactor() {
        getRedemptionMultiplyingFactor({
            countryCode: this.loyaltyAccountData.Account_Country__c
        })
            .then((result) => {
                this.redemptionMultiplyingFactor = result;
            })
            .catch((error) => {
            });
    }

    // Check whether required data on form is missing or not
    isDataMissing() {
        let missingData = false;
        let customValidity = "";
        // Check for Redeem Amount
        if (this.redeemAmount == "" || this.redeemAmount == null || this.redeemAmount == undefined) {
            missingData = true;
            customValidity = PleaseEnterRedeemAmount;
        }
        const redeemAmountCheck = this.template.querySelector(".checkRedeemAmount");
        redeemAmountCheck.setCustomValidity(customValidity);
        redeemAmountCheck.reportValidity();
        return missingData;
    }

    onRedeemInputFocusIn(event) {
        this.removeCurrencyCodeFromRedeemAmount(event);
        const itemName = event.target.name;
        if (itemName == RewardsRedeemPlaceholder) {
            this.redeemVariant = "";
            this.redeemPlaceholder = "";
            //this.template.querySelector(".redeemrewardsbtnDiv").classList.add("shift-redeem-button");
            this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("initial");
            this.template.querySelector(".redeemrewardsbtnDiv").classList.add("initial-click");
            this.template.querySelector(".addon").classList.remove("addon-before-shift");
            this.template.querySelector(".addon").classList.add("addon-after-shift");
        }
    }

    onRedeemInputFocusout(event) {
        const itemName = event.target.name;
        if (itemName == RewardsRedeemPlaceholder) {
            if (this.redeemAmount == null || this.redeemAmount == "" || this.redeemAmount == "undefined") {
                this.redeemVariant = "label-hidden";
                this.redeemPlaceholder = RewardsRedeemPlaceholder;
                //this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("shift-redeem-button");
                this.template.querySelector(".addon").classList.remove("addon-after-shift");
                this.template.querySelector(".addon").classList.add("addon-before-shift");
            } else {
                this.isDataMissing()
            }
        }
        if (this.keyCodeValue != 13) {
            this.getRedeemAmountValue(event);
        }
        this.handleValidationAfterFocusOut();
    }

    itemsChange(event) {
        this.removeCharFromRedeemAmount(event);
        this.enterKeyCodeFlag = false;
        const itemName = event.target.name;
        if (itemName == RewardsRedeemPlaceholder) {
            const itemValue = event.target.value;
            if (itemValue != null && itemValue != "" && itemValue != "undefined") {
                this.redeemVariant = "";
                this.redeemAmount = itemValue;
                //this.template.querySelector(".redeemrewardsbtnDiv").classList.add("shift-redeem-button");
                this.template.querySelector(".addon").classList.remove("addon-before-shift");
                this.template.querySelector(".addon").classList.add("addon-after-shift");
            } else {
                this.redeemVariant = "label-hidden";
                //this.template.querySelector(".redeemrewardsbtnDiv").classList.remove("shift-redeem-button");
                this.template.querySelector(".addon").classList.remove("addon-after-shift");
                this.template.querySelector(".addon").classList.add("addon-before-shift");
            }
        }
    }

    handleRedeemSubmit() {
        //Check if User Has Permission to Redeem first
        if (!this.disableRedemption) {
            this.showSpinner();
            if (this.isDataMissing()) {
               
            } else if (this.validateRedeemAmount()) {
                this.openRedemptionModal();
            }
            this.hideSpinner();
        } else {
            //User is Internal/Dealer and does not have the custom permission required to redeem
            //Value generated from GC_RR_RewardRedeemController.checkUserPermission();
            this.showToast(redemptionDisabledMsg, 'error');
        }
    }

    showSpinner() {
        this.isSpinner = true;
    }

    hideSpinner() {
        this.isSpinner = false;
    }

    showRedemptionSpinner() {
        this.isRedemptionSpinner = true;
    }

    hideRedemptionSpinner() {
        this.isRedemptionSpinner = false;
    }

    validateRedeemAmount() {
        let validAmount = true;
        let customValidity = "";
        if (this.redeemAmountValue > this.rewardsBalValue) {
            validAmount = false;
            customValidity = RedeemAmountCannotExceed;
        } else if (this.redeemAmountValue < this.minAmountForRedeem) {
            validAmount = false;
            customValidity = PleaseEnterMinimumAmount;
        }
        const redeemAmountCheck = this.template.querySelector(".checkRedeemAmount");
        redeemAmountCheck.setCustomValidity(customValidity);
        redeemAmountCheck.reportValidity();
        return validAmount;
    }

    getRedeemAmountValue(event) {
        this.redeemAmount = event.target.value.trim();
        if (this.redeemAmount != "" && this.redeemAmount != null && this.redeemAmount != undefined) {
            this.redeemAmount = this.redeemAmount.replace(/\,/g, '');
            const converted = this.redeemAmount.toString().trim();
            if (isNaN(converted)) {
                this.redeemAmountPopUp = 0;
                this.redeemAmountValue = 0;
            } else {
                this.redeemAmountPopUp = parseInt(converted * this.redemptionMultiplyingFactor);
                this.redeemAmountValue = parseInt(converted * this.redemptionMultiplyingFactor);
            }
            this.redeemAmount = this.redeemAmountValue;
        }
    }

    currencyFormat(num) {
        return (num.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,")).replace(".00", "");
    }

    removeCurrencyCodeFromRedeemAmount(event) {
        this.redeemAmount = event.target.value.replace(this.loyaltyAccountData.CurrencyIsoCode, "");
        this.redeemAmount = this.redeemAmount.replace(".00", "");
    }

    removeCharFromRedeemAmount(event) {
        this.redeemAmount = event.target.value.replace(/\,/g, '');
        const lastChar = this.redeemAmount.slice(-1);
        if (!isFinite(lastChar)) {
            this.redeemAmount = this.redeemAmount.slice(0, -1);
            this.template.querySelector("[data-entry]").value = this.redeemAmount;
        }
    }

    setKeyCode(event) {
        this.keyCodeValue = event.keyCode;
        if (this.keyCodeValue == 13 && !this.enterKeyCodeFlag) {
            this.enterKeyCodeFlag = true;
            this.onRedeemInputFocusout(event);
            this.getRedeemAmountValue(event)
            this.handleRedeemSubmit();
        }
    }

    handleValidationAfterFocusOut() {
        this.showSpinner();
        if (this.isDataMissing()) {
           
        } else {
            this.validateRedeemAmount()
        }
        this.hideSpinner();
    }

    openRedemptionModal() {
        if (!this.allowRedemptionPopUp) {
            this.showToast(this.customLabelValidation, 'error');
        } else {
            this.isRedemptionModalOpen = true;
        }
    }

    closeEditModal() {
        this.isRedemptionModalOpen = false;
    }

    submitRedeemDetails(cardNumber, redeemAmount, loyaltyAccountId, catCardAccountId, redeemAmountFromLoyalty, redeemAmountFromCatCard, isINT) {
        const linkCatCardData = {
                                cardNum: cardNumber,
                                redeemAmount: redeemAmount,
                                loyaltyAccountId: loyaltyAccountId,
                                catCardAccountId: catCardAccountId,
                                redeemAmountFromLoyalty: redeemAmountFromLoyalty,
                                redeemAmountFromCatCard: redeemAmountFromCatCard,
                                isINT: isINT
                    };
            //US-51655 security vulnerabilities
                    const encLinkCatCardData = btoa(JSON.stringify(linkCatCardData));
                   // Call Apex controller method to link contract
                        getsignedEncryption({
                         token: encLinkCatCardData
                        })
                        .then((result) => {
                            this.encryptedData = result; // Store the result in a variable
                            //Begin new method:
                            updateCatCardRewardsBalance({//String loyaltyAccountId, String catCardAccountId, Decimal redeemAmountFromLoyalty, Decimal redeemAmountFromCatCard, Boolean isINT
                                token:this.encryptedData
                            }).then((result) => {
                                    let message = RewardsRedeemErrorMessage;
                                    let variant = 'error';
                                    if (result != null && result.isSuccess) {
                                        message = redeem_success_message;
                                        variant = 'success';
                                    }
                                    this.showToast(message, variant);

                                    if (result != null) {
                                        // raise redeem event after the apex call completed
                                        const redeemEvent = new CustomEvent('redeem');
                                        // Dispatches the event.
                                        this.dispatchEvent(redeemEvent);
                                    }

                                    // clear value after Redeem
                                    this.redeemAmount = "";
                                    this.redeemVariant = "label-hidden";

                                    let redeemButton = this.template.querySelector(".redeemrewardsbtnDiv");
                                    if (redeemButton != null) {
                                        //redeemButton.classList.remove("shift-redeem-button");
                                    }
                                    let inputField = this.template.querySelector(".addon");
                                    if (inputField != null) {
                                        inputField.classList.remove("addon-after-shift");
                                        inputField.classList.add("addon-before-shift");
                                    }
                                    this.ShowConfirmModalSpinner = false;//54180 11/23/2024
                                    //this.isRedemptionModalOpen = false;//54180 11/23/2024
                                })
                                .catch((error) => {
                                    this.showToast(DefaultExceptionMsg, 'error');
                                    this.ShowConfirmModalSpinner = false;//54180 11/23/2024
                                    //this.isRedemptionModalOpen = false;//54180 11/23/2024
                                    
                                });
                        }).catch(err=>{
                            this.showToast(DefaultExceptionMsg, 'error');
                            this.ShowConfirmModalSpinner = false;//54180 11/23/2024
                            //this.isRedemptionModalOpen = false;//54180 11/23/2024
                            
                        })
        



        /*
        let redeemAmountFromLoyalty = 0;
        const loyaltyTotalRewardsBalance = this.loyaltyAccountData.RR_Total_Cat_Rewards_Balance__c;
        if (loyaltyTotalRewardsBalance != undefined && loyaltyTotalRewardsBalance != null) {
            redeemAmountFromLoyalty = Math.min(this.redeemAmountValue, parseInt(loyaltyTotalRewardsBalance));
        }
        let redeemAmountFromCatCard = Math.max(0, this.redeemAmountValue - redeemAmountFromLoyalty);
        const catCardId = (catCardAccountId == null) ? null : catCardAccountId;
        // TODO: Handle invalid or zero amount properly
        this.showSpinner();
        console.log('[DB] International Page: ', this.isIntPage);
        if(!this.isIntPage){/*
            createRewardsTransaction({
                loyaltyAccountId: this.loyaltyAccountData.Id,
                catCardAccountId: catCardId,
                redeemAmountFromLoyalty: redeemAmountFromLoyalty,
                redeemAmountFromCatCard: redeemAmountFromCatCard
            })
            .then((result) => {
                let message = RewardsRedeemErrorMessage;
                let variant = 'error';
                if (result != null && result.isSuccess) {
                    message = redeem_success_message;
                    variant = 'success';
                }
                this.showToast(message, variant);
                this.hideSpinner();
    
                if (result != null) {
                    // raise redeem event after the apex call completed
                    const redeemEvent = new CustomEvent('redeem');
                    // Dispatches the event.
                    this.dispatchEvent(redeemEvent);
                }
    
                // clear value after Redeem
                this.redeemAmount = "";
                this.redeemVariant = "label-hidden";
    
                let redeemButton = this.template.querySelector(".redeemrewardsbtnDiv");
                if (redeemButton != null) {
                    //redeemButton.classList.remove("shift-redeem-button");
                }
                let inputField = this.template.querySelector(".addon");
                if (inputField != null) {
                    inputField.classList.remove("addon-after-shift");
                    inputField.classList.add("addon-before-shift");
                }
            })
            .catch((error) => {
                console.log("Error in createRewardsTransaction");
                this.showToast(DefaultExceptionMsg, 'error');
                this.hideSpinner();
            });*//*
    }
    else{
        /*
        createRewardsTransactionMX({
            loyaltyAccountId: this.loyaltyAccountData.Id,
            catCardAccountId: catCardId,
            redeemAmountFromLoyalty: redeemAmountFromLoyalty,
            redeemAmountFromCatCard: redeemAmountFromCatCard
        })
        .then((result) => {
            let message = RewardsRedeemErrorMessage;
            let variant = 'error';
            if (result != null && result.isSuccess) {
                message = redeem_success_message;
                variant = 'success';
            }
            this.showToast(message, variant);
            this.hideSpinner();
 
            if (result != null) {
                // raise redeem event after the apex call completed
                const redeemEvent = new CustomEvent('redeem');
                // Dispatches the event.
                this.dispatchEvent(redeemEvent);
            }
 
            // clear value after Redeem
            this.redeemAmount = "";
            this.redeemVariant = "label-hidden";
 
            let redeemButton = this.template.querySelector(".redeemrewardsbtnDiv");
            if (redeemButton != null) {
                //redeemButton.classList.remove("shift-redeem-button");
            }
            let inputField = this.template.querySelector(".addon");
            if (inputField != null) {
                inputField.classList.remove("addon-after-shift");
                inputField.classList.add("addon-before-shift");
            }
        })
        .catch((error) => {
            console.log("Error in createRewardsTransaction International");
            this.showToast(DefaultExceptionMsg, 'error');
            this.hideSpinner();
        });*//*
    }
    */
        //54180 11/23/2024
        this.isRedemptionModalOpen = false;
        // this.hideRedemptionSpinner();
        //this.confirmModalSpinner = false;
        //this.ShowConfirmModalSpinner = false;
    }

    // Update Reward Balance
    updateRewardBalance() {
        //this.confirmModalSpinner = true;
        this.ShowConfirmModalSpinner = true;
        //this.showRedemptionSpinner();
        if (this.catCardAccountData.length == 0) {
            // If there is NO cat card linked, redeem from Cat Rewards balance only
            this.submitRedeemDetails(null, null, this.loyaltyAccountData.Id, null, this.redeemAmountValue, null, this.isIntPage);
        } else if (this.catCardAccountData.length == 1) {
            // If there is only 1 cat card linked, redeem from Cat Card Rewards first
            let redeemAmount = this.redeemAmountValue;
            const loyaltyTotalRewardsBalance = this.loyaltyAccountData.RR_Total_Cat_Rewards_Balance__c;
            if (loyaltyTotalRewardsBalance != undefined && loyaltyTotalRewardsBalance != null) {
                redeemAmount -= parseInt(loyaltyTotalRewardsBalance);
            }
            if (redeemAmount > 0) {
                let cardNumber = '';
                let redeemAmountFromCatCard = 0;
                let redeemAmountFromLoyalty = 0;
                try {
                    const loyaltyTotalRewardsBalance = this.loyaltyAccountData.RR_Total_Cat_Rewards_Balance__c;
                    if (loyaltyTotalRewardsBalance != undefined && loyaltyTotalRewardsBalance != null) {
                        redeemAmountFromLoyalty = Math.min(this.redeemAmountValue, parseInt(loyaltyTotalRewardsBalance));
                    }
                    redeemAmountFromCatCard = Math.max(0, this.redeemAmountValue - redeemAmountFromLoyalty);
                    const catCardId = (this.catCardAccountData[0].Id == null) ? null : this.catCardAccountData[0].Id;
                    cardNumber = this.catCardAccountData[0].CCAN__c;
                    try {
                        this.submitRedeemDetails(cardNumber, redeemAmount, this.loyaltyAccountData.Id, this.catCardAccountData[0].Id, redeemAmountFromLoyalty, redeemAmountFromCatCard, this.isIntPage);
                    } catch (e) {
                        //this.confirmModalSpinner = false;
                        //this.ShowConfirmModalSpinner = false;
                        
                    }
                } catch (e) {
                    //this.confirmModalSpinner = false;
                    //this.ShowConfirmModalSpinner = false;
                }

            } else {

                this.submitRedeemDetails(null, null, this.loyaltyAccountData.Id, null, this.redeemAmountValue, null, this.isIntPage);
            }
        } else {
            //this.confirmModalSpinner = false;
            // If there are multiple cat card linked to the loyalty account, we are not redeeming
          
        }
        /*this.hideRedemptionSpinner();
        this.confirmModalSpinner = false;*/
    }

    async getValidationCustomLabel(labelName) {
        await getFormattedCustomLabelByName({ customLabelName: labelName }).then(result => {
            this.customLabelValidation = result;
        });
    }

    showToast(message, variant) {
        const evt = new ShowToastEvent({
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    }
}