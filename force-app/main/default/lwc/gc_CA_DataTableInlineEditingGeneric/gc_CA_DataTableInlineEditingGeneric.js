import { LightningElement,api,track } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import total_Amount_Due from "@salesforce/label/c.GC_CA_Total_Amount_Due";
import total_Amount_To_Be_Paid from "@salesforce/label/c.GC_CA_Total_Amount_To_Be_Paid";
import authorization_financial_service from "@salesforce/label/c.GC_CA_AuthorizeFinancialService";
import submit_payment from "@salesforce/label/c.GC_CA_SubmitPayment";
import additionalInformationOnInvoice from "@salesforce/label/c.GC_CA_AdditionalInformationOnInvoice";
import please_enter_valid_amount from "@salesforce/label/c.GC_CA_PleaseEnterValidAmount";
import warningTitle from "@salesforce/label/c.GC_CA_Warning"; 
import warningMessage from "@salesforce/label/c.GC_CA_WarningMessageOnInvoiceTable";
import {NavigationMixin} from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import makePaymentDateValidationMessage from "@salesforce/label/c.GC_CA_MakePaymentDateValidationMessage";
import errorTitle from "@salesforce/label/c.GC_CA_ErrorTitle"; 
import account_not_selected from "@salesforce/label/c.GC_CA_Account_Not_Selected";
import submitPaymentIB from "@salesforce/apex/GC_CA_MakePayment.makePaymentIB";
export default class Gc_CA_DataTableInlineEditingGeneric extends NavigationMixin(LightningElement) {
    @track emptymessage = false;
    @api columnList;
    @api makePaymentData;
    @api loadSpinners;
    @api showTitle;
    @api showFooter;
    @api showCalculation;
    @api title;
    @api mainTitle;
    @track sortBy;
    @track sortDirection;
    @track data=[];
    @track numbershow=false;
    @track totalAmountDue=0;
    @track totalAmountToBePaid=0;
    @api showTransactionSection;
    saveDraftValues = [];
    //draftValues=[];
    @track preSelectedRows = [];
    @track accNum;
    @track accId;
    @track transactionLabel='GC_CA_Transactions';
    @track transactionPage='gc-ca-transactions';
    @track isEdit=false;
    @track currencyIsocodeValue;
    @track accSourceDb;
    @track accSource;


    @api accountData;
    @api payAccountDetails;
    @api paymentSelectedDate;
    submitPaymentLoader=false;
    label = {noDataAvailable,total_Amount_Due,total_Amount_To_Be_Paid,authorization_financial_service,submit_payment,additionalInformationOnInvoice}

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");        
       // console.log('accountData >>>>1 '+JSON.stringify(this.accountData));
        this.currencyIsocodeValue = this.accountData.CurrencyIsoCode;
       // console.log('currencyIsocodeValue >>>>1 '+ this.currencyIsocodeValue);
        if (this.makePaymentData) {
            this.data = this.makePaymentData;
            this.loadSpinners = true;
            this.calculateTotalAmtDue();
            this.emptymessage = this.makePaymentData.length == 0 ? true : false;
        }
    }

    renderedCallback() {
        this.emptymessage = this.makePaymentData.length == 0 ? true : false;
    }
    
    handleSortdata(event) {
        // field name
        this.sortBy = event.detail.fieldName;

        // sort direction
        this.sortDirection = event.detail.sortDirection;

        // calling sortdata function to sort the data based on direction and selected field
        this.sortData(event.detail.fieldName, event.detail.sortDirection);
    }

    sortData(fieldname, direction) {
        // serialize the data before calling sort function
        let parseData = JSON.parse(JSON.stringify(this.data));

        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };

        // cheking reverse direction 
        let isReverse = direction === 'asc' ? 1 : -1;

        // sorting data 
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';

            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });

        // set the sorted data to data table data
        this.data = parseData;
        this.makePaymentData=parseData;

    }
    calculateTotalAmtDue(){
        var makePaymentDataJSON = JSON.parse(JSON.stringify(this.makePaymentData));
        var total = 0;  
         var i;
         for (i = 0; i < makePaymentDataJSON.length; i++) { 
        total += makePaymentDataJSON[i].Open_Amount_TSYS__c;  
         }

        // console.log("total");
         this.totalAmountDue=total;
    }
    handleRowSelection(event) {
        //console.log('on checkbox');
        try{
            const selectedRows = event.detail.selectedRows;
            //console.log("selectedRows : " + JSON.stringify(selectedRows));
            for (let i = 0; i <this.makePaymentData.length; i++){ 
              if(this.makePaymentData[i].PaymentAmount==0 && JSON.stringify(selectedRows).includes(this.makePaymentData[i].Id)){
                   this.customEventHandal(this.makePaymentData[i].Open_Amount_TSYS__c,this.makePaymentData[i].Id);
                }
                
                else if(this.makePaymentData[i].PaymentAmount!=0 && !JSON.stringify(selectedRows).includes(this.makePaymentData[i].Id)){
                    this.customEventHandal(0,this.makePaymentData[i].Id);
                }
            }
            this.calculateTotalAmountToBePaid();
        }
        catch(e){
           // console.log('in Catch');
            console.log(e);
        }
        
    }
    
@api initDataLoad(passedData) {
    this.makePaymentData = passedData;
    //console.log("in init data 11111: " + JSON.stringify(this.makePaymentData));
    //this.connectedCallback();
  }
  
  handleSave(event) {
    this.saveDraftValues = event.detail.draftValues;
    var my_ids = [];
     for (let i = 0; i < this.makePaymentData.length; i++){
        if(this.makePaymentData[i].PaymentAmount >0){
            my_ids.push(this.makePaymentData[i].Id);
        }
      }

    for (let i = 0; i < this.saveDraftValues.length; i++){
        if(parseFloat(this.saveDraftValues[i].PaymentAmount) ==0 || isNaN(parseFloat(this.saveDraftValues[i].PaymentAmount))){
            if(my_ids.includes(this.saveDraftValues[i].Id)){
                var temp = my_ids.indexOf(this.saveDraftValues[i].Id);
                my_ids.splice(temp, 1);
            }
            
        } else{
        my_ids.push(this.saveDraftValues[i].Id);
    }
    if(isNaN(parseFloat(this.saveDraftValues[i].PaymentAmount))){
        this.customEventHandal(0,this.saveDraftValues[i].Id);
    }else{
        this.customEventHandal(parseFloat(this.saveDraftValues[i].PaymentAmount),this.saveDraftValues[i].Id);
    }
    }
   this.preSelectedRows= my_ids;
   this.calculateTotalAmountToBePaid();
   this.draftValues=[];
   this.isEdit=false;
   this.template.querySelector('.dynamic-margin-cls').classList.remove('custom-margin-cls');
}
   
    handleSubmit(event) {
       // console.log('accountData handle submit '+JSON.stringify(this.accountData.SOURCE__c));
        //console.log('Selected Pay Account details>>>>2 '+JSON.stringify(this.payAccountDetails));
        //console.log('payment Selected Date>>>>3 '+this.paymentSelectedDate);

        //console.log('selected Check Box Value');
        var el = this.template.querySelector('lightning-datatable');
        var selectedCheckBoxValue = el.getSelectedRows();
        //console.log("[SB] handleSubmit() selectedCheckBoxValue: " + JSON.stringify(selectedCheckBoxValue));
        var accData=this.accountData;
        
        this.accSource = JSON.stringify(this.accountData.SOURCE__c);
        var accSourceDb = (this.accSource).replaceAll("\"", "");
         //san USER locale to account source db switch

        var invoiceMap=[];
        for(var k=0; selectedCheckBoxValue.length > k; k++) {
            var temp = {
                SequenceNum:k ,
                InvoiceNumber:selectedCheckBoxValue[k].CFCA_Invoice_Number_TSYS__c ,
                Amount:selectedCheckBoxValue[k].PaymentAmount
              };
              invoiceMap.push(temp);
            
        }
        var invoiceDetails = JSON.stringify(invoiceMap);
        //console.log("[SB] handleSubmit() " + invoiceDetails);
        
        const allInputValid = [
            ...this.template.querySelectorAll("lightning-input")
          ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
          }, true);

         

        const selectedEvent = new CustomEvent("validateselectpayaccountinvoice", {    
        });
          this.dispatchEvent(selectedEvent);

          var today = new Date();
          var date = (today.getFullYear()+'-'+(today.getMonth()+1)+'-'+today.getDate()).replace(/-/g, "/");
          var dateNew = new Date(date);

          var paymentSelectedDateMod = this.paymentSelectedDate;
          paymentSelectedDateMod =  paymentSelectedDateMod.replace(/-/g, '\/');
          var newDate = new Date(paymentSelectedDateMod);
           //console.log("check date newDate--" + newDate ); 

          if(this.isEdit){
            this.showNotification(warningTitle,warningMessage,'warning');
        }
          else if(this.payAccountDetails!=undefined && this.payAccountDetails!=null && this.payAccountDetails!="" && this.paymentSelectedDate!=undefined && this.paymentSelectedDate!=null && this.paymentSelectedDate!="")
        {
          // alert("newDate" + newDate );
          // alert("dateNew" + dateNew );
          // alert("check date compare--" + newDate >= dateNew );
            if(newDate >= dateNew ){
                if(parseFloat(this.totalAmountToBePaid)>0){
                    if(allInputValid){
                this.submitPaymentLoader = true;

                var payDetails = {
                    cardNumber:accData.CCAN__c,
                    paymentDate:this.paymentSelectedDate,
                    totalPaidAmount:this.totalAmountToBePaid
                  };
                  var payStr = JSON.stringify(payDetails);

                  //console.log(payStr + 'payStr 123');

                  //console.log(accSourceDb + 'accSourceDb 123');

                // apex method for submit payment IB
                submitPaymentIB({
                    payorData:JSON.stringify(this.payAccountDetails),
                    invoiceData:invoiceDetails,
                    paymentDetails:payStr,
                    accSourceDb: accSourceDb   //san USER locale to account source db switch
                }).then((result) => {
                    if (result != undefined && result != null) {
                        //console.log("in method calling " + JSON.stringify(result));
                        if (!result.isSuccess) {
                            this.showErrorToast(result.message);
                            this.submitPaymentLoader = false;
                        } else if (result.isSuccess) { 
                            this.showSuccessToast(result.message);
                            // Start added code to refresh the Scheduled Payment section data-7661
                            const scheduledPaymentSectionEvent = new CustomEvent("scheduledpaymentsectiondataevent", {
                                detail: {
                                    selectedRowDetails: selectedCheckBoxValue,
                                    paymentDetails: {
                                        paymentDate: this.paymentSelectedDate,
                                        paymentAmount: this.totalAmountToBePaid,
                                        // TODO: These need a custom label with translations
                                        paymentStatus: (newDate == dateNew) ? 'PENDING' : 'FUTURE',
                                        confirmationNumber: result.resp.ConfirmationNumber,
                                        currencyIsoCode : this.accountData.CurrencyIsoCode
                                    }
                                }
                            });
                            this.dispatchEvent(scheduledPaymentSectionEvent);
                            // End added code to refresh the Scheduled Payment section data-7661
                            this.submitPaymentLoader = false;
                        }
                    }
                }).catch((error) => {
                    //console.log("In submitPaymentIB ");
                    //console.log(error);
                    this.submitPaymentLoader = false;
                });
            }

            }else{
                this.showNotification(errorTitle,please_enter_valid_amount,'error');
            }
            }
            else{
                this.showNotification(errorTitle,makePaymentDateValidationMessage,'error');
            }

        }else{

            if(this.payAccountDetails==undefined)
        {
          //console.log("Account Not Selected");
          this.showErrorToast(account_not_selected);
  
           const selectedEvent = new CustomEvent("validateselectpayaccount", {    
        });
          this.dispatchEvent(selectedEvent);
            
        }
           

        }
}
handleOncellchange(event){
    this.template.querySelector('.dynamic-margin-cls').classList.add('custom-margin-cls');
    this.isEdit=true;
}
handleOncancel(event){
    this.template.querySelector('.dynamic-margin-cls').classList.remove('custom-margin-cls');
    this.isEdit=false;
}
getQueryParameters() {

    var params = {};
    var search = location.search.substring(1);

    if (search) {
        params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
            return key === "" ? value : decodeURIComponent(value)
        });
    }

    return params;
}
handleTransactionSection(){
    this.parameters = this.getQueryParameters();
        if(this.parameters) {
            if (this.parameters.id) {
                this.accId = this.parameters.id;
               }
               if (this.parameters.accNo) {
                 this.accNum = this.parameters.accNo;
               }
          
        }
    this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
            pageName: this.transactionPage
        },
        state: {  
            'id': this.accId,
            'accNo': this.accNum,
            'show': this.transactionLabel
        }
    });
}
calculateTotalAmountToBePaid(){
    var totalAmt=0;
    for (let i = 0; i < this.makePaymentData.length; i++){ 
        totalAmt+=parseFloat(this.makePaymentData[i].PaymentAmount);
    }
    this.totalAmountToBePaid=totalAmt;
}
showNotification(title,message,variant) {
    const evt = new ShowToastEvent({
        title: title,
        message: message,
        variant: variant,
    });
    this.dispatchEvent(evt);
}
customEventHandal(amount,id){
    const selectedEvent = new CustomEvent("progressvaluechange", {
        detail: {
            updatedAmt:amount,
            dataId: id
        } 
      });
        this.dispatchEvent(selectedEvent);
}
//to show error message
showErrorToast(message) {
    //console.log("Error Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "error",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
  //to show success message
  showSuccessToast(message) {
    //console.log("success Message");
    //console.log(message);
    const evt = new ShowToastEvent({
      message: message,
      variant: "success",
      mode: "pester"
    });
    this.dispatchEvent(evt);
  }
}