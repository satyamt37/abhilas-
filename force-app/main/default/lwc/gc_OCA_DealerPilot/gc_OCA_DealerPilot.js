import { LightningElement, wire } from 'lwc';

import GC_NewCreditApplication from '@salesforce/label/c.GC_NewCreditApplication';
import GC_OCA_PilotDealer from '@salesforce/label/c.GC_OCA_PilotDealer';
import GC_OCA_PilotDealerInterest from '@salesforce/label/c.GC_OCA_PilotDealerInterest';
import GC_OCA_One from '@salesforce/label/c.GC_OCA_One';
import GC_OCA_Two from '@salesforce/label/c.GC_OCA_Two';
import GC_OCA_Three from '@salesforce/label/c.GC_OCA_Three';
import GC_OCA_LandingGuest_Dual_Header1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header1';
import GC_OCA_LandingGuest_Dual_Text1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text1';
import GC_OCA_LandingGuest_Dual_Header2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header2';
import GC_OCA_LandingGuest_Dual_Text2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text2';
import GC_OCA_LandingGuest_Dual_Header3 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header3';
import GC_OCA_LandingGuest_Dual_Text3 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text3';
import GC_OCA_IDv_Verification_Banner from '@salesforce/label/c.GC_OCA_PilotpageIDtext';
import GC_OCA_LandingGuest_Dual_Text1idv from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text1idv';
import GC_OCA_Dealer_Info from '@salesforce/label/c.GC_OCA_Dealer_Info';
import FORM_FACTOR from '@salesforce/client/formFactor';
import getCurrentUserCountryData from '@salesforce/apex/GC_OCA_ApplicantInformationController.getCurrentUserCountryData';

//
export default class Gc_OCA_DealerPilot extends LightningElement {

    label = {
        GC_NewCreditApplication,
        GC_OCA_PilotDealer,
        GC_OCA_PilotDealerInterest,
        GC_OCA_One,
        GC_OCA_Two,
        GC_OCA_Three,
        GC_OCA_LandingGuest_Dual_Header1,
        GC_OCA_LandingGuest_Dual_Text1,
        GC_OCA_LandingGuest_Dual_Header2,
        GC_OCA_LandingGuest_Dual_Text2,
        GC_OCA_LandingGuest_Dual_Header3,
        GC_OCA_LandingGuest_Dual_Text3,
        GC_OCA_Dealer_Info,
        GC_OCA_LandingGuest_Dual_Text1idv,
        GC_OCA_IDv_Verification_Banner
    };
    dealerPilotConfirmation = null;
    selectedDealer = null;
    pilotDealers;
    isMobile = false;
    showIdvVerificationBanner = false;
    /* get dealerOptions() {
         return [
             { label: 'Yes, I am currently working with one of those dealers', value: true },
             { label: 'No, I am not working with any of those dealers', value: false },
         ];
     }*/

    /*@wire(getPilotDealerName)
    getPilotDealers({error,data}){
        if(data){
           // console.log(`Dealer Data ~~~ ${JSON.stringify(data)}`);
            this.pilotDealers = data;
        }
        if(error){
           // console.error(error);
        }
    }*/ 
   //Added by navaneeth 66658 to display idv text
    @wire(getCurrentUserCountryData)
    getCountryData({error,data}){
        if(data){
            this.showIdvVerificationBanner = data.Enable_IDV_ID_Verification__c;
            } else if(error){
      } 
    }

    connectedCallback() {
         console.log("OT123?",  window.OnetrustActiveGroups);
        // Added by AK - US 41617 - to handle mobile view alignment
        if (FORM_FACTOR == 'Small' || FORM_FACTOR == 'Medium') {
            this.isMobile = true;
        }

    }

    continuePilotDealer() {
        let dealerInput;
        this.template.querySelectorAll('lightning-input, c-gc_oca_dealer-search').forEach((dealerChild) => {
           // console.log('check dealer reportValidity --' + dealerChild.reportValidity());
            dealerInput = dealerChild.reportValidity();
        });
        //console.log(`~~~ report vlai: ${dealerInput}`);
        //60774-- Dealer selection from pilot page
        // This return boolean value 
        const isOneTrustActive = typeof window !== 'undefined' && typeof window.OneTrust === 'object';
        console.log("OT?",  window.OnetrustActiveGroups);
        console.log("isOneTrustActive?", isOneTrustActive);
          if(isOneTrustActive){
            if (window.OnetrustActiveGroups.includes("C0003")) {
                let cookieAttributes = "path=/; Secure; SameSite=Strict";
                let cookievalue = { id: this.selectedDealer.id, dealerName: this.selectedDealer.dealerName };
                let cookieValueText = JSON.stringify(cookievalue);
                const date = new Date();

                date.setTime(date.getTime() + (24 * 60 * 60 * 1000)); // 1 day
                cookieAttributes += "; expires=" + date.toUTCString();

                document.cookie = `selectedDealer=${cookieValueText}; ${cookieAttributes}`;
                //console.log('Cookie stored');
            }
        }
        
        //End -- 60774-- Dealer selection from pilotpage 

        if (dealerInput && this.selectedDealer) {
            let dealerPilotConfirmation = this.dealerPilotConfirmation;
            const sendDealerInfo = new CustomEvent('DealerPilot', {
                detail: { dealerPilotConfirmation }
            });
            this.dispatchEvent(sendDealerInfo);
        }
        //Store cookie of select a dealer on dosument.cookie
    }
    handleDealerConfirmation(event) {
        this.dealerPilotConfirmation = event.detail.value;
    }
    handleDealerSelected(event) {
        //console.log(`Dearler Selected~~~`);
        let dealer = event.detail.selectedDealer;
        //console.log(`~~~~~~~~~~~~~`);
        //console.log(`~~~~~ asdf ${JSON.stringify(dealer)}`);
        this.dealerPilotConfirmation = dealer.enrolledPilot;
        this.selectedDealer = dealer;
         console.log('windowselection', window);
    }
    handleChange(event) {
        //console.log(`~~~ handle Change ${event.detail.value}`);
        if (this.selectedDealer)
            this.selectedDealer = null;
    }
    get sldsSizeDivClass1() {
        return this.isMobile ? 'slds-size_1-of-1' : 'slds-size_1-of-3';
    }

    get sldsSizeDivClass2() {
        return this.isMobile ? 'slds-size_1-of-1' : 'slds-size_1-of-2';
    }

    get sldsPaddingDivClass() {
        return this.isMobile ? '' : '';
    }

    get sldsTopPadding() {
        return this.isMobile ? '' : 'slds-p-top_x-large';
    }

    get sldsSectionMargin() {
        return this.isMobile ? '' : 'slds-m-horizontal_large slds-m-bottom_large';
    }

    get sldsSectionMargin2() {
        return this.isMobile ? 'slds-m-top_large' : 'slds-m-around_large';
    }

    get sldsSectionMargin3() {
        return this.isMobile ? 'slds-p-top_medium' : 'slds-p-around_medium';
    }

    get sldsSectionMargin4() {
        return this.isMobile ? 'slds-p-top_small' : 'slds-p-around_small';
    }

    get sldsSectionMargin5() {
        return this.isMobile ? 'slds-text-title_bold slds-text-heading_small slds-p-vertical_medium slds-m-top_medium' : 'slds-text-title_bold slds-text-heading_small slds-p-around_medium slds-m-top_medium';
    }

    get sldsSectionMargin6() {
        return this.isMobile ? 'slds-m-top_x-small' : 'slds-m-around_x-small';
    }

    get sldsColumnMargin() {
        return this.isMobile ? '' : 'slds-m-around_x-small';
    }

    get sldsColumnMargin2() {
        return this.isMobile ? 'slds-col slds-p-horizontal_x-small slds-p-top_large' : 'slds-col slds-m-around_x-small slds-p-top_x-large';
    }

    get sldsHeaderSpacing() {
        return this.isMobile ? '' : 'slds-m-horizontal_large slds-p-around_medium';
    }

    get numberFormat() {
        return this.isMobile ? 'large-number-mobile' : 'large-number';
    }

    get buttonSpacing() {
        return this.isMobile ? '' : 'slds-m-left_x-small';
    }

    get sldsGridFormat() {
        return this.isMobile ? 'slds-grid slds-grid_vertical section slds-m-top_small' : 'slds-grid slds-gutters slds-grid_vertical section slds-m-around_small';
    }

    get sldsSizeFormat() {
        return this.isMobile ? 'slds-size_11-of-12' : 'slds-size_9-of-12';
    }
}