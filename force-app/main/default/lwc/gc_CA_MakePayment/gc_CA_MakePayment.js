import { LightningElement,api,track, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
 import { loadStyle } from "lightning/platformResourceLoader";
 import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
 import make_payment from "@salesforce/label/c.GC_CA_MakePayment";
 import btnLabel from '@salesforce/label/c.GC_CA_AllCard';
 import getAccountData from "@salesforce/apex/GC_CA_MakePayment.getAccountData";

 import payment_Amount_Main_Title from "@salesforce/label/c.GC_CA_PaymentAmount";

 import post_Date from "@salesforce/label/c.GC_CA_Post_Date";
 import invoice from "@salesforce/label/c.GC_CA_InvoiceColumnName";
 import due_Date from "@salesforce/label/c.GC_CA_Due_Date";
 import open_Amount from "@salesforce/label/c.GC_CA_Open_Amount";
 import payment_Amount from "@salesforce/label/c.GC_CA_Payment_Amount";
 import showAccounts from "@salesforce/apex/GC_CA_BankInfoController.showBankAccounts";
 import Open_Invoice_Details_sub_Title from "@salesforce/label/c.GC_CA_Open_Invoice_Details";
 import getInvoicePaymnets from "@salesforce/apex/GC_CA_MakePayment.getInvoicePaymentData";
 import makePaymentmessage from "@salesforce/label/c.GC_CA_MakePaymentMessage";
 import addtlPaymentOptions from "@salesforce/label/c.GC_CA_Additional_Pment_Options";
 import getAccountCountrySettings from "@salesforce/apex/GC_CA_MakePayment.getAccountCountrySettings";
 import getCatCardWireInstructions from "@salesforce/apex/GC_CA_MakePayment.getCatCardWireInstructions";

 import USER_ID from '@salesforce/user/Id';
 import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c';
 import USER_PORTAL_LOCALE from '@salesforce/schema/User.Portal_Locale__c';

 const columns = [
    {
        label: post_Date,
        fieldName: 'Invoice_Date_TSYS__c',
        type: 'date',
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: invoice,
        fieldName: 'Dealer_Inv_Number_TSYS__c',
        type: 'text',
        sortable: true,
        cellAttributes: {
            alignment: 'center',
            class:'cellWrapClass'
        }
    },
    {
        label: due_Date,
        fieldName: 'Invoice_Due_Date__c',
        type: 'date',
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: 'left',
            class:'cellWrapClass'
            
        }
    },
{
    label: open_Amount,
    fieldName: 'Open_Amount_TSYS__c',
    type: 'currency',
    sortable: true,
    typeAttributes: {
        currencyCode: {
            fieldName: 'CurrencyIsoCode'
        },
        currencyDisplayAs: "code",
        style: "currency",
    },
    cellAttributes: {
        alignment: 'center',
        class:'cellWrapClass'
    }
},

{
    label: payment_Amount,
    fieldName: 'PaymentAmount',
    type: "currency",
    sortable: true,
    editable: true,
    initialWidth: 200,
    fixedWidth: 200,
   typeAttributes: {
    currencyCode: {
        fieldName: 'CurrencyIsoCode'
    },
    
    currencyDisplayAs: "code",
    style: "currency",
},
   cellAttributes: {
       alignment: 'center',
       class:'cellWrapClass'
    
    }
}
]; 
 
export default class Gc_CA_MakePayment extends LightningElement {
    @track pageTitle = make_payment;
    @track btnLabel = btnLabel;
    @api catCardListUrl = "gc-ca-list-cca";
    @api accNumber;
    @track accName;
    @track currencyIsocodeValue;
    @api makePaymentData=[];
   /* makePaymentData =[{'Id': '1000A1' ,'PostDate': '12/11/2020','InvoiceBill': 'D1234454546464','DealerInvoice': 'MNPP3445646445','DueDate': '12/7/2020','OpenAmount':10000,'PaymentAmount':0},
    {'Id':'1000A2','PostDate': '12/1/2020','InvoiceBill': 'D12467425','DealerInvoice': 'MNPP367','DueDate': '12/8/2020','OpenAmount':2000,'PaymentAmount':0},
    {'Id':'1000A3','PostDate': '12/11/2020','InvoiceBill': 'D12467005','DealerInvoice': '','DueDate': '12/18/2020','OpenAmount':4000,'PaymentAmount':0},
    {'Id':'1000A4','PostDate': '12/14/2020','InvoiceBill': 'D12467555','DealerInvoice': '','DueDate': '12/28/2020','OpenAmount':6000,'PaymentAmount':0}];
    */
    @api columnsList = columns; 
    @api loadSpinners = false;
    @api showTitle;
    showTitle=true;
    @api showFooter;
    showFooter=true;
    @api showCalculation;
    showCalculation=true;
    parameters = {};
    @track accountId;
    @track isInvoice;
    @track showAdditionalPaymentOptions;
    @track accountDetails;
    @api isSpinner = false;
    @api showTransactionSection;
    showTransactionSection=true;
    showFooter=true;
    @api payFormSelectedAccountNum;
    @api payFormSelectedAccountDetails;
    @api payFormSelectedpaymentDate;
    clickedAdditionalOptions = false;  
    @track showAdditionalPaymentMethodValues;
    arePaymentOptionsVisible = false;
    @track AdditionalPaymentOptionsDetails;
    @track optionsvalueClicked = false;
    @track paymentOptionsEnabled;
    label = {payment_Amount_Main_Title,Open_Invoice_Details_sub_Title,makePaymentmessage,addtlPaymentOptions};
    allPayorsData;
    selectAccountList=[];
    accountList;
    catCardWireInstructions;

    // APIs for Modal popup
    @api isModalPopUpOpen = false;
    modalPaymentData = [];
    modalPaymentDetails = null;
    userPortalCountry = 'US';  // default to US
    userPortalLocale = 'en-us';  // default to US

    @wire(getRecord, {
      recordId: USER_ID,
      fields: [USER_PORTAL_LOCALE, USER_PORTAL_COUNTRY]
    })
    wiredRecord({ error, data }) {
        if (data) {
            const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
            if (localeFromApex != null) {
                this.userPortalLocale = localeFromApex.replace('_', '-');
                //console.log('[SB] Gc_CA_MakePayment::wiredRecord userPortalLocale: ', this.userPortalLocale);
                this.userPortalCountry = getFieldValue(data, USER_PORTAL_COUNTRY);
                //console.log('[SB] Gc_CA_MakePayment::wiredRecord userPortalCountry: ', this.userPortalCountry);
            }
        }
    }

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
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
          this.getAllPayorData();
        }
        if (this.parameters.accNo) {
            this.accNumber = this.parameters.accNo;
          }
        //   to check Dealer Invoice value is blank or not
        if(this.makePaymentData){
            for (let i = 0; i <this.makePaymentData.length; i++){ 
                if(this.makePaymentData[i].DealerInvoice =='' || this.makePaymentData[i].DealerInvoice == null || this.makePaymentData[i].DealerInvoice ==undefined){
                    this.makePaymentData[i].DealerInvoice=this.makePaymentData[i].InvoiceBill;
                }

           }
        }

        //this.getCountrySettingsData();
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

//Added for US 11168 and 11239
getAccCountrySettingsData(){
  var accSourceDb = this.accountDetails.SOURCE__c;
  var accCountry;
  if(accSourceDb != null && typeof accSourceDb != 'undefined'){
    accCountry = accSourceDb.slice(-2);
  }
  getAccountCountrySettings({countryName: accCountry}).then(result => {
    // result contains all details of country record;
    this.paymentOptionsEnabled=result.GC_Enable_CatCard_Wire_Instructions__c;
    //console.log("countrySettings: " + this.paymentOptionsEnabled);
    this.getWireInstructions();
  }).catch(error => {
    //console.log("Error in getAccountCountrySettings");
   // console.log(error);
  });


} 

//Added for US 11168 and 11239
getWireInstructions(){
  var accSourceDb = this.accountDetails.SOURCE__c;
  getCatCardWireInstructions({accSourceDb: accSourceDb,accId :this.accountId }).then(result => {
    // result contains wire instructions;
    //console.log("Instructions: " + result);
    this.catCardWireInstructions = result;
  }).catch(error => {
    //console.log("Error in getCatCardWireInstructions");
    //console.log(error);
  });

}

getAccData() {
    getAccountData({
      accId: this.accountId
    })
      .then((result) => {
        //console.log("Calling GC_CA_MakePayment Controller");
        //console.log("result"+JSON.stringify(result));

        if (result != undefined && result != null) {
            this.accountDetails=result[0];

            //check for invoice or statement
           this.isInvoice= result[0].SIC_Code__c == 'IBU' || result[0].SIC_Code__c == 'IBC'? true:false;
           //console.log("this.isInvoice>>"+this.isInvoice);
           this.accName=result[0].Name;
           this.currencyIsocodeValue = result[0].CurrencyIsoCode;            
           this.getInvoicePaymentData();
           this.getAccCountrySettingsData();


        }
        
        this.isSpinner = true;
      })
      .catch((error) => {
        //console.log("Error in getAccountData");
        //console.log(error);
        this.isSpinner = true;
      });
  }

//to get Invoice Payments Data for table
getInvoicePaymentData(){
  this.isSpinner = false;
  var mapDetails = {
    //payor: this.payAccountDetails,
    cardNumber: this.accountDetails.CCAN__c
  };

  var paramStr = JSON.stringify(mapDetails);
  
  getInvoicePaymnets({
    accountData:paramStr
  })
    .then((result) => {
      //console.log("Calling GC_CA_MakePayment Controller");
      //console.log(result);
      if (result != undefined && result != null) {
         if (result.resp.invoices != undefined && result.resp.invoices != null) {
          var allInvoicesData = result.resp.invoices;
          for (let i = 0; allInvoicesData.length > i; i++) {
            allInvoicesData[i].PaymentAmount = 0;
            // If Dealer_Inv_Number_TSYS__c field is blank, update it with the value of CFCA_Invoice_Number_TSYS__c field
            if (allInvoicesData[i].Dealer_Inv_Number_TSYS__c == null || allInvoicesData[i].Dealer_Inv_Number_TSYS__c.trim() === '') {
              allInvoicesData[i].Dealer_Inv_Number_TSYS__c = allInvoicesData[i].CFCA_Invoice_Number_TSYS__c;
            }
          } 
          this.makePaymentData = allInvoicesData;
         } 
      }
      
      this.isSpinner = true;
    })
    .catch((error) => {
      //console.log("Error in getInvoicePaymentData");
      //console.log(error);
      this.isSpinner = true;
    });
}
  getAllPayorData(){

    var accid = this.accountId;  //san USER locale to account source db switch
    //console.log('accid: getAllPayorData'+ accid);

     //to get all accounts from web service/////
    //to get account from web service
  showAccounts({accid: this.accountId}).then(result => {
  //showAccounts({}).then(result => {


   console.log("Calling GC_CA_BankInfoController Controller");

   var managAccResp = result.resp;
  //console.log("managAccResp  " + JSON.stringify(managAccResp));

   if (managAccResp != null && managAccResp != undefined) {
     if (managAccResp.payors.length > 0) {
       this.accountList=managAccResp.payors;
       var manageAccountRecords = managAccResp.payors;
      //console.log("manageAccountRecords");
      //console.log(manageAccountRecords + 'manageAccountRecords 322');
      let payorsData = new Map();
    
       for (var j = 0; j < manageAccountRecords.length; j++) {
      var accNum=manageAccountRecords[j].accountNumber;
      //console.log("accNum" + accNum);
      payorsData.set(accNum, manageAccountRecords[j]);
        const option = {
          label: manageAccountRecords[j].name+" - "+accNum.substr(accNum.length -4),
          value: accNum
      };
      // this.selectOptions.push(option);
      this.selectAccountList = [ ...this.selectAccountList, option ];
      //console.log(JSON.stringify(this.selectAccountList) + 'this.selectAccountList 322');
      this.allPayorsData=payorsData;
      //console.log(JSON.stringify(this.allPayorsData) + 'this.allPayorsData 322');
      
       }

       this.isSpinner=true;
     } else {
       this.isSpinner=true;
     }
   } else {
     this.isSpinner=true;
   }
 })
 .catch((error) => {
   //console.log("Error in GC_CA_BankInfoController Controller");
   //console.log(error);
   this.isSpinner=true;
 });
  }
  hanldeProgressValueChange(event) {
    for (var i = 0; i < this.makePaymentData.length; i++){    
        if(this.makePaymentData[i].Id === event.detail.dataId){
          this.makePaymentData[i].PaymentAmount = event.detail.updatedAmt;
        }
    }
    // this method to pass the updated makePaymentData in child cmp
    this.loadDatatable();
  }
  

  loadDatatable() {
    //console.log('in loadDatatable');
    const paymentData = JSON.parse(JSON.stringify(this.makePaymentData));
    this.template.querySelector("c-gc-_-c-a-_-data-table-inline-editing-generic").initDataLoad(paymentData);
    this.template.querySelector("c-gc-_-c-a-_-scheduled-payment").initDataLoad(paymentData);
  }
  setPayAccountValue(event){
      this.payFormSelectedAccountNum=event.detail.accNum;
      this.payFormSelectedAccountDetails=event.detail.accDetails;
      
  }
  validateAccountSelectedFromPayForm(){
    this.template.querySelector("c-gc-_-c-a-_-make-payment-pay-form").validateAccountSelected();

  }
  setSelectedPaymentDate(event){
    this.payFormSelectedpaymentDate=event.detail.selectedDate;
  }
  showOptions(event){
    //console.log('SourceDb -->'+this.accountDetails.SOURCE__c);
    if(event.target.dataset.value === 'false'){
      this.arePaymentOptionsVisible = true;
      this.AdditionalPaymentOptionsDetails = this.catCardWireInstructions;
      this.optionsvalueClicked = true;
    }else{
      this.arePaymentOptionsVisible = false;
      this.optionsvalueClicked = false;
    }
  }

  // Start added code to refresh the Scheduled Payment section data-7661
  refreshScheduledPaymentData(event) {
    this.template.querySelector("c-gc-_-c-a-_-scheduled-payment").refreshScheduledPayment();
    // Open Modal popup if there is an event detail
    const eventDetail = event.detail;
    if (eventDetail != undefined) {
      //console.log("[SB] refreshScheduledPaymentData(): " + JSON.stringify(eventDetail));
      this.modalPaymentData = eventDetail.selectedRowDetails;
      this.modalPaymentDetails = eventDetail.paymentDetails;
      this.isModalPopUpOpen = true;
    }
  }
  // End added code to refresh the Scheduled Payment section data-7661

  closeModalPopUp(event) {
    this.isModalPopUpOpen = false;
    this.modalPaymentData = [];
    this.modalPaymentDetails = null;
  }

}