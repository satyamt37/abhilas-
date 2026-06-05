import { LightningElement, api, wire, track } from 'lwc';
import GC_OCA_LandingGuest_Dual_Header from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header';
import GC_OCA_LandingGuest_Dual_Subheader from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Subheader';
import GC_OCA_LandingGuest_Dual_Header1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header1';
import GC_OCA_LandingGuest_Dual_Text1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text1';
import GC_OCA_LandingGuest_Dual_Header2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header2';
import GC_OCA_LandingGuest_Dual_Text2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text2';
import GC_OCA_LandingGuest_Dual_Header3 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Header3';
import GC_OCA_LandingGuest_Dual_Text3 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text3';
import GC_OCA_LandingGuest_Dual_AccountText from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_AccountText';
import GC_OCA_Landing_Section4_Button1 from '@salesforce/label/c.GC_OCA_Landing_Section4_Button1';
import GC_OCA_Landing_Section4_Button2 from '@salesforce/label/c.GC_OCA_Landing_Section4_Button2';
import GC_OCA_LandingGuest_Dual_SectionHeader from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_SectionHeader';
import GC_OCA_LandingGuest_Dual_SectionSubheader1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_SectionSubheader1';
import GC_OCA_LandingGuest_Dual_SectionText1 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_SectionText1';
import GC_OCA_LandingGuest_Dual_SectionSubheader2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_SectionSubheader2';
import GC_OCA_LandingGuest_Dual_SectionText2 from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_SectionText2';
import GC_OCA_LandingGuest_Dual_LearnMore_CC from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_LearnMore_CC';
import GC_OCA_LandingGuest_Dual_LearnMore_EF from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_LearnMore_EF';
import GC_OCA_One from '@salesforce/label/c.GC_OCA_One';
import GC_OCA_Two from '@salesforce/label/c.GC_OCA_Two';
import GC_OCA_Three from '@salesforce/label/c.GC_OCA_Three';
import GC_OCA_Learn_More from '@salesforce/label/c.GC_OCA_Learn_More';
import SERVICE_IMAGES from "@salesforce/resourceUrl/GC_OCA_Images";
import fetchB2CLoginURL from '@salesforce/apex/GC_OCALandingController.fetchB2CLoginURL'
import fetchB2CopenregisterURL from '@salesforce/apex/GC_OCALandingController.fetchB2CopenregisterURL'
import FORM_FACTOR from '@salesforce/client/formFactor';
import getCurrentUserCountryData from '@salesforce/apex/GC_OCALandingController.getCurrentUserCountryData';
import GC_OCA_IDv_Verification_Banner from '@salesforce/label/c.GC_OCA_PilotpageIDtext';
import GC_OCA_LandingGuest_Dual_Text1idv from '@salesforce/label/c.GC_OCA_LandingGuest_Dual_Text1idv';

export default class GC_OCALandingGuest_Dual extends LightningElement {
    label = {
        GC_OCA_LandingGuest_Dual_Header,
        GC_OCA_LandingGuest_Dual_Subheader,
        GC_OCA_LandingGuest_Dual_Header1,
        GC_OCA_LandingGuest_Dual_Text1,
        GC_OCA_LandingGuest_Dual_Header2,
        GC_OCA_LandingGuest_Dual_Text2,
        GC_OCA_LandingGuest_Dual_Header3,
        GC_OCA_LandingGuest_Dual_Text3,
        GC_OCA_LandingGuest_Dual_AccountText,
        GC_OCA_Landing_Section4_Button1,
        GC_OCA_Landing_Section4_Button2,
        GC_OCA_LandingGuest_Dual_SectionHeader,
        GC_OCA_LandingGuest_Dual_SectionSubheader1,
        GC_OCA_LandingGuest_Dual_SectionText1,
        GC_OCA_LandingGuest_Dual_SectionSubheader2,
        GC_OCA_LandingGuest_Dual_SectionText2,
        GC_OCA_LandingGuest_Dual_LearnMore_CC,
        GC_OCA_LandingGuest_Dual_LearnMore_EF,
        GC_OCA_One,
        GC_OCA_Two,
        GC_OCA_Three,
        GC_OCA_Learn_More,
        GC_OCA_IDv_Verification_Banner,
        GC_OCA_LandingGuest_Dual_Text1idv
    };

    serviceImageResourceTile1 = SERVICE_IMAGES+ '/images/credit-card.png';
    serviceImageResourceTile2 = SERVICE_IMAGES+ '/images/machine-tractor.png';

    @track getloginurl;
    @track errorMsg;
    @track getregisterurl;
    isMobile = false;
    showIdvVerificationBanner = false;

    handleLogin(){  // button click event 
        //console.log("Login clicked");
        fetchB2CLoginURL() // Apex class method
        .then(result =>{ 
            this.getloginurl = result;
            //console.log('getloginurl link = ' + this.getloginurl); 
            window.open(this.getloginurl, '_self');
        })
        .catch(error =>{
            this.errorMsg = error;
            //console.log('Error: ' + this.errorMsg);
        })
    }

    handleRegister(){  // button click event 
        //console.log("Register clicked");
        fetchB2CopenregisterURL() // Apex class method
        .then(result =>{
            this.getregisterurl = result;
            //console.log('getregisterurl link = ' + this.getregisterurl); 
            window.open(this.getregisterurl, '_self');
            createCookie({cookieType: 'createaccount'});
        })
        .catch(error =>{
            this.errorMsg = error;
            //console.log('Error: ' + this.errorMsg);
        })
    }

    //Added by navaneeth 66658 to display idv text
            @wire(getCurrentUserCountryData)
            getCountryData({error,data}){
                if(data){
                    //console.log = ('data is>>'+ JSON.stringify(data));
                    this.showIdvVerificationBanner = data.Enable_IDV_ID_Verification__c;
                    } else if(error){
                    //console.log = ('error is>>'+ JSON.stringify(error.body));
              } 
            }
    

    connectedCallback(){
        // Added by AK - US 41617 - to handle mobile view alignment
        if (FORM_FACTOR == 'Small'||FORM_FACTOR == 'Medium'){
            this.isMobile = true;
        }
    }

    // Added by AK - US 41617 - to handle mobile view alignment
    get sldsSizeDivClass1() {
        return this.isMobile ? 'slds-size_1-of-1' : 'slds-size_1-of-3';
    }
    
    get sldsSizeDivClass2() {
        return this.isMobile ? 'slds-size_1-of-1' : 'slds-size_1-of-2';
    }

    get sldsPaddingDivClass(){
        return this.isMobile ? '' :'';
    }

    get sldsTopPadding(){
        return this.isMobile ?'':'slds-p-top_x-large';
    }

    get sldsSectionMargin(){
        return this.isMobile ?'':'slds-m-horizontal_large slds-m-bottom_large';
    }

    get sldsSectionMargin2(){
        return this.isMobile ?'slds-m-top_large':'slds-m-around_large';
    }
   
    get sldsSectionMargin3(){
        return this.isMobile ?'slds-p-top_medium':'slds-p-around_medium';
    }

    get sldsSectionMargin4(){
        return this.isMobile ?'slds-p-top_small':'slds-p-around_small';
    }

    get sldsSectionMargin5(){
        return this.isMobile ?'slds-text-title_bold slds-text-heading_small slds-p-vertical_medium slds-m-top_medium':'slds-text-title_bold slds-text-heading_small slds-p-around_medium slds-m-top_medium';
    }

    get sldsSectionMargin6(){
        return this.isMobile ?'slds-m-top_x-small':'slds-m-around_x-small';
    }

    get sldsColumnMargin(){
        return this.isMobile ?'':'slds-m-around_x-small';
    }

    get sldsColumnMargin2(){
        return this.isMobile ?'slds-col slds-p-horizontal_x-small slds-p-top_large':'slds-col slds-m-around_x-small slds-p-top_x-large';
    }

    get sldsHeaderSpacing(){
        return this.isMobile ?'':'slds-m-horizontal_large slds-p-around_medium';
    }

    get numberFormat(){
        return this.isMobile ?'large-number-mobile':'large-number';
    }

    get buttonSpacing(){
        return this.isMobile ?'':'slds-m-left_x-small';
    }

    get sldsGridFormat(){
        return this.isMobile ?'slds-grid slds-grid_vertical section slds-m-top_small':'slds-grid slds-gutters slds-grid_vertical section slds-m-around_small';
    }
}