import { LightningElement,api,track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import btnLabel from '@salesforce/label/c.GC_CA_AllCard';
import tax_info from "@salesforce/label/c.GC_CA_TaxInformation";
import getAccountData from "@salesforce/apex/GC_CA_TaxInformation.getAccountData";
import getTaxLetter from "@salesforce/apex/GC_CA_TaxInformation.getTaxLetter";
import GC_CA_TaxInfo_Text from "@salesforce/label/c.GC_CA_TaxInfo_Text";
import GC_CA_TaxInfo_InterestPaid from "@salesforce/label/c.GC_CA_TaxInfo_Head";
import GC_CA_TaxInfo_ReqAssistance from "@salesforce/label/c.GC_CA_TaxInfo_ReqAssistance";
import GC_CA_TaxInfo_CatCard from "@salesforce/label/c.GC_CA_TaxInfo_CatCard";
import GC_CA_TaxInfo_GenerateLetter from "@salesforce/label/c.GC_CA_TaxInfo_GenerateLetter";
import GC_CA_TaxInfo_Questions from "@salesforce/label/c.GC_CA_TaxInfo_Questions";
import DefaultExceptionMsg from '@salesforce/label/c.GC_CA_Web_DefaultExceptionMsg';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
//46044 - Fix for showing Tax Information in Mobile
import FORM_FACTOR from '@salesforce/client/formFactor';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

export default class GC_CA_TaxInformation extends NavigationMixin(LightningElement) {
    @api catCardListUrl = "gc-ca-list-cca";
    @track btnLabel = btnLabel;
    @track pageTitle = tax_info;
    @track accountId;
    @track docId;
     @api accNumber;
    @track accName;
    @track vfURL;
    @track isSpinner = false;
    contactSupportPage = 'contactsupport';
    exceptionPage = 'error';
    parameters = {};
    taxinfo_lables = {
    GC_CA_TaxInfo_Text,
    GC_CA_TaxInfo_InterestPaid,
    GC_CA_TaxInfo_Questions,
    GC_CA_TaxInfo_GenerateLetter,
    GC_CA_TaxInfo_ReqAssistance,
    GC_CA_TaxInfo_CatCard
    }
    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/accountsummarycatcard.css");
         this.parameters = this.getQueryParameters();
        //console.log('check param--'+JSON.stringify(this.parameters));
        if(this.parameters) {
          if(this.parameters.id) {
            this.accountId = this.parameters.id;
            //console.log('check param 22--'+this.parameters.id);
          } 
        }       
        if (this.accountId != undefined) {
          this.getAccData(); 
        }
         if (this.parameters.accNo) {
            this.accNumber = this.parameters.accNo;
          }
        
    }

    getAccData() {
    this.isSpinner = true;
    getAccountData({
      accId: this.accountId
    })
      .then((result) => {
        //console.log("Calling GC_CA_MakePayment Controller");
        //console.log("result"+JSON.stringify(result));

        if (result != undefined && result != null) {
            this.accountDetails=result[0];
           this.accName=result[0].Name;
           this.currencyIsocodeValue = result[0].CurrencyIsoCode;
        }
        
        this.isSpinner = false;
      })
      .catch((error) => {
        //console.log("Error in getAccountData");
        //console.log(error);
        this.isSpinner = false;
      });
  }

   getQueryParameters() {

    var params = {};
    var search = encodeURI(location.search.substring(1));

    if (search) {
        params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
            return key === "" ? value : decodeURIComponent(value)
        });
    }

    return params;
}
navigateToContactSupportPage() {
    this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
            pageName: this.contactSupportPage
        },
        });
    }
handleSubmit(){
  
  
  this.isSpinner = true;
  getTaxLetter({
    accId: this.accountId
  })
  .then((result) => {
    this.isSpinner = false;
  //  console.log("--result--"+JSON.stringify(result));
    if (result != undefined && result != null) {
      let docCheck = result.length > 3 ? result.substring(0, 3) : 'error';
      if(docCheck == '015'){
        // console.log('here:: doCheck'+docCheck);
        this.docId = result;
        this.handleGenerateQuote();
      }else{
        this.showToast(DefaultExceptionMsg, 'error');
      }
    }else{
      this.showToast(DefaultExceptionMsg, 'error');
      //console.log('***Error result**'+result);
    }
  })
  .catch((error) => {
    this.isSpinner = true;
    this.showToast(DefaultExceptionMsg, 'error');
    //console.log('--error--'+JSON.stringify(error));
  });
  
}
handleGenerateQuote(event){
  // console.log('here:: 2');
  let parmString = '';
  let linkUrl = '/apex/GC_CA_TaxInformation';
  if (window.location.hostname.includes('sandbox')){
    linkUrl = '/mycatfinancial/apex/GC_CA_TaxInformation';
  }
  if(this.accountId != null){
    //46044 - Added new parameter type=pdf in url parameters to fix issue of Tax Letter not opening in android or IOS
    // parmString = '?id='+this.docId + '&type=pdf';
    parmString = '?id='+this.docId;
    let url = linkUrl+parmString;
    // console.log('url:: '+url);
    this[NavigationMixin.GenerateUrl]({
      type: 'standard__webPage',
      attributes: {
        url: linkUrl+parmString
      }
    }).then(vfURL => {
    //  console.log('***vfURL**'+vfURL);
      //46044 - Fix for showing Tax Information in Mobile (Android, ios)
      if(FORM_FACTOR == 'Small'){
        this.newWin = window.open(vfURL, '_self');
      } else {
        this.newWin = window.open(vfURL);
      }
      
      if(!this.newWin || this.newWin.closed || typeof this.newWin.closed === "undefined"){
        this.vfURL = vfURL;
      }
    });
  }

}
showToast(message, variant) {
  //console.log('**show toast**');
  const evt = new ShowToastEvent({
      message: message,
      variant: variant,
      mode: 'dismissable'
  });
  this.dispatchEvent(evt);
}
}