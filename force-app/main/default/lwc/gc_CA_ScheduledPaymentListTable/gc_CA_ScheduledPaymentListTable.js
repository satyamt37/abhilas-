import { LightningElement,track, api, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import edit_button from '@salesforce/label/c.GC_CA_EditBtn';
import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import yes_button from '@salesforce/label/c.GC_CA_YesBtn';
import no_button from '@salesforce/label/c.GC_CA_NoBtn';
import amount_label from '@salesforce/label/c.GC_CA_AmountLabel';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';
import confirm_label from '@salesforce/label/c.GC_CA_Confirm_Label';
import table_payment_status from "@salesforce/label/c.GC_CA_Status";
import payment_cancel_question from '@salesforce/label/c.GC_CA_CancelPaymentQuestion';
import payment_date from '@salesforce/label/c.GC_CA_PaymentDateLabel';
import total_payment_date from '@salesforce/label/c.GC_CA_TotalPaymentDateLabel';
import total_payment_amount from '@salesforce/label/c.GC_CA_TotalPaymentAmountLabel';
import view_Manage_payment from "@salesforce/label/c.GC_CA_ManageScheduledPayments";
import cancelScheduledPay from "@salesforce/apex/GC_CA_PaymentHistoryController.cancelScheduledPayment";
import updateScheduledPay from "@salesforce/apex/GC_CA_PaymentHistoryController.updateScheduledPayment";
import getDetailsPaymentData from "@salesforce/apex/GC_CA_PaymentHistoryController.getDetailsPaymentData"; //this is where we call webservice

import payment_details_label from '@salesforce/label/c.GC_CA_Payment_Details_Label';
import close_label from '@salesforce/label/c.GC_CA_Close';
import cancel_label from '@salesforce/label/c.cancel';

import { ShowToastEvent } from "lightning/platformShowToastEvent";
import choose_bank_account from "@salesforce/label/c.GC_CA_ChooseBankAccount";  
import selecte_payor from "@salesforce/label/c.GC_CA_PayorIsNotSelected";

import post_Date from "@salesforce/label/c.GC_CA_Post_Date";
import invoice from "@salesforce/label/c.GC_CA_InvoiceColumnName";
import due_Date from "@salesforce/label/c.GC_CA_Due_Date";
import open_Amount from "@salesforce/label/c.GC_CA_Open_Amount";
import payment_Amount from "@salesforce/label/c.GC_CA_Payment_Amount";

import EXPORT_TO_SPREADSHEET from '@salesforce/label/c.GC_CPC_Export_To_Spreadsheet';
import PRINT_VIEW from '@salesforce/label/c.GP_Print_View';

import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c';
import USER_PORTAL_LOCALE from '@salesforce/schema/User.Portal_Locale__c';
//51642 - SV
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

// TODO: Get this from Gc_CA_MakePayment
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

export default class Gc_CA_ScheduledPaymentListTable extends LightningElement {
    @track emptymessage = false;
    @api columnList;
    @api makePaymentData;
    @api loadSpinners=false;
    @api accDetails;
    @api scheduledPaymentData;
    
    @track isEditModalOpen = false;
    @track isCancelModalOpen = false;
    @track isDetailsModalOpen = false;

    @track sortBy;
    @track sortDirection;
    @track data=[];
    loadSpinnersEditModel=true;
    loadSpinnersCancelModel=true;
    loadSpinnersDetailsModel=true;
    selectedAccountValue;
    //51642 - SV
    encryptedData;
    applicationName;
    confirmationNumber;//51642 - SV Changes Ends

    // Fields for Modal popup
    modalColumnList = columns;
    modalPaymentData = [];
    modalPaymentDetails = null;
    userPortalCountry = 'US';  // default to US
    userPortalLocale = 'en-us';  // default to US

    label = {
        noDataAvailable,
        edit_button,
        cancel_button,
        yes_button,
        no_button,
        amount_label,
        confirm_button,
        table_payment_status,
        total_payment_date,
        total_payment_amount,
        payment_cancel_question,
        confirm_label,
        payment_date,
        view_Manage_payment,
        choose_bank_account,
        EXPORT_TO_SPREADSHEET,
        PRINT_VIEW,
        payment_details_label,
        close_label,
        cancel_label
    };

    @track paymentDate;
    @track confirmnumber;
    @track paymentAmount;
    @track paymentAmountValue;
    keyCodeValue;
    @api accountList=[];
    @api selectAccountList=[];
    @api allPayorsData;
    rowData;

    @wire(getRecord, {
      recordId: USER_ID,
      fields: [USER_PORTAL_LOCALE, USER_PORTAL_COUNTRY]
    })
    wiredRecord({ error, data }) {
        if (data) {
            const localeFromApex = getFieldValue(data, USER_PORTAL_LOCALE);
            if (localeFromApex != null) {
                this.userPortalLocale = localeFromApex.replace('_', '-');
               // console.log('[SB] Gc_CA_ScheduledPaymentListTable::wiredRecord userPortalLocale: ', this.userPortalLocale);
                this.userPortalCountry = getFieldValue(data, USER_PORTAL_COUNTRY);
              //  console.log('[SB] Gc_CA_ScheduledPaymentListTable::wiredRecord userPortalCountry: ', this.userPortalCountry);
            }
        }
    }

    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + "/scheduledpayment.css");
        if(this.scheduledPaymentData) {
            this.data = this.scheduledPaymentData;
            this.loadSpinners = true;
            //console.log('this.data ScheduledPayment' +JSON.stringify(this.data));

            if (this.scheduledPaymentData.length == 0) {
                this.emptymessage = true;
            }else{
              this.sortData('datev','asc');//dateev is the fieldname directly used from it's parent
            }
           
        }
        if (this.accountList != null && this.accountList != undefined) {
          if (this.accountList.length > 0) {
    
            if(this.accountList.length ==1){
              this.selectedAccountValue=this.accountList[0].accountNumber;
             }
          }
        }
        var accData = this.accDetails.SOURCE__c;
        //console.log('accData ScheduledPayment' + accData);
        
    }

    get bankAccountOptions() {
      //console.log("this.selectAccountList>"+this.selectAccountList);
      return this.selectAccountList;
    }

    itemsValueChange(event){
      this.selectedAccountValue=event.target.value;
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
        this.scheduledPaymentData=parseData;

    }

    //Edit Model Methods
    openEditModal() {
        // to open modal set isEditModalOpen track value as true
        this.isEditModalOpen = true;
        if(this.accountList.length ==1){
          this.selectedAccountValue=this.accountList[0].accountNumber;
         }
    }
    closeEditModal() {
        // to close modal set isEditModalOpen track value as false
        this.isEditModalOpen = false;
        this.selectedAccountValue="";
    }
    submitEditDetails() {
        // to close modal set isEditModalOpen track value as false
        //Add your code to call apex method or do some processing
        
        var accSourceDb = this.accDetails.SOURCE__c;


        var rowDetails=this.rowData;

            var mapDetails = {
              paymentAmount: this.paymentAmountValue,
              paymentDate: this.paymentDate,
              confirmationNumber: rowDetails.confirmationNumber,
              currency:rowDetails.amount_currencyv
            };
      
            var paramStr = JSON.stringify(mapDetails);
           
            if(this.selectedAccountValue!=undefined && this.selectedAccountValue!=null && this.selectedAccountValue!=""){
              this.loadSpinnersEditModel = false;
              //to update data of scheduled payment
              //51642-RM
              let updateScheduledPaymentReq = btoa(JSON.stringify({ 
                cellData:paramStr,
                accSourceDb: accSourceDb,
                payorData:JSON.stringify(this.allPayorsData.get(this.selectedAccountValue))
              }));
              getsignedEncryption(
                {token: updateScheduledPaymentReq}
              ).then((result) => {
                updateScheduledPay({ 
                  token:result
                })
                .then((result) => {
                  if (result != undefined && result != null) {
                    
                    //console.log("in method calling " + JSON.stringify(result));  
                    // this.isLoaded = false;
        
                    if (!result.isSuccess) {
                      this.showErrorToast(result.message);
                      this.loadSpinnersEditModel = true;
                      
                    } else if (result.isSuccess) {
                      this.showSuccessToast(result.message);
                      this.loadSpinnersEditModel = true;
                      const selectedEvent = new CustomEvent("cancelscheduledpayment", {    
                      });
                        this.dispatchEvent(selectedEvent);
                        this.isEditModalOpen = false;
                    }
                  }
                })
                .catch((error) => {
                  //console.log("In updateScheduledPay ");
                  //console.log(error);
                  this.loadSpinnersEditModel = true;
                  this.isEditModalOpen = false;
                });
                this.selectedAccountValue="";
              }).catch((error) => {
                  //console.log("[SB] Error: " + JSON.stringify(error));//51642-RM
              });
            }
            else{
              this.showErrorToast(selecte_payor);
            }
    }

    //Details Model Methods
    openDetailsModal() {
      //Call the webservice from Apex and parse the output there 
      // to open modal set isDewtailsModalOpen track value as true
      this.isDetailsModalOpen = true;
    }

    closeDetailsModal() {
      // to close modal set isDetailsModalOpen track value as false
      this.isDetailsModalOpen = false;
      this.modalPaymentData = [];
      this.modalPaymentDetails = null;
    }


    //Cancel Model Methods
    openCancelModal() {
        // to open modal set isCancelModalOpen track value as true
        this.isCancelModalOpen = true;
    }

    closeCancelModal() {
        // to close modal set isCancelModalOpen track value as false
        this.isCancelModalOpen = false; 
    }

    submitCancelDetails() {

      var accSourceDb = this.accDetails.SOURCE__c;
      //console.log('accSourceDb submitCancel' + accSourceDb);

        // to close modal set isCancelModalOpen track value as false
        this.loadSpinnersCancelModel=false;
        

        var rowDetails=this.rowData;
        //console.log("rowDetails");
        //console.log(rowDetails + 'rowDetails');
        var mapDetails = {
          //payor: this.payAccountDetails,
          confirmationNumber: rowDetails.confirmationNumber
        };
  
        var paramStr = JSON.stringify(mapDetails);

        //51642-RM
        let cancelScheduledPaymentReq = btoa(JSON.stringify({ 
          conformationData:paramStr,
          accSourceDb: accSourceDb
        }));
        getsignedEncryption(
          {token: cancelScheduledPaymentReq}
        ).then((result) => {
          cancelScheduledPay({ token: result})//51642-RM
          .then((result) => {
            if (result != undefined && result != null) {
              var accountInfoResp = result.resp;
              //console.log("in method calling " + JSON.stringify(result));  
              // this.isLoaded = false;

              if (!result.isSuccess) {
                this.showErrorToast(result.message);
                this.loadSpinnersCancelModel = true;
                this.isCancelModalOpen = false;
                
              } else if (result.isSuccess) {
                this.showSuccessToast(result.message);
                this.loadSpinnersCancelModel = true;
                this.isCancelModalOpen = false;
                const selectedEvent = new CustomEvent("cancelscheduledpayment", {    
                });
                  this.dispatchEvent(selectedEvent);
              }
            }
          })
          .catch((error) => {
            //console.log("In cancelScheduledPay ");
            //console.log(error);
            this.loadSpinnersCancelModel = true;
            this.isCancelModalOpen = false;
          });
        })
        .catch((error) => {
          //console.log("In getsignedEncryption ");
        });
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        this.rowData=row;
        //console.log("In handleRowAction");
        //console.log(actionName);
        switch (actionName) {
            case 'editBtn':
                this.openEditModal();
                break;    
            case 'cancelBtn':
                this.openCancelModal();
                break;
            case 'detailsBtn':
                this.showDetailsModal(row);
                break;                   
            default:
                //console.log("Invalid Selection");
        }
    }

    showDetailsModal(row){
      // [Sean Begna] Keeping currency formatting as is. This could be refactored better with Intl.NumberFormat()
      let paymentAmountFormatted = row.amount_value.toString().trim();
      if (isNaN(paymentAmountFormatted)) {
        paymentAmountFormatted = "0";
      }
      paymentAmountFormatted = parseFloat(paymentAmountFormatted);

      this.modalPaymentDetails = {
        paymentDate: row.datev,
        paymentAmount: paymentAmountFormatted,
        paymentStatus: row.status,
        confirmationNumber: row.confirmationNumber,
        currencyIsoCode : this.accDetails.CurrencyIsoCode
      };
      //console.log('[SB] modalPaymentDetails: ' + JSON.stringify(this.modalPaymentDetails));


      this.confirmnumber = row.confirmationNumber; //test value for confirmation number //1st variable to pass into apex 
      this.status = row.status;
      //51642 - SV Begins
      const paymentDataDetails = {
        confirmationNumber: this.confirmnumber,
        applicationName: this.accDetails.SOURCE__c == 'TSYS_US' ? 'CATATHOME' : 'CATATHOMECA'
      }

      this.paymentDataDetails = btoa(JSON.stringify(paymentDataDetails));



      getsignedEncryption({
      token: this.paymentDataDetails
     // sensitivity: this.sensitivity
    })
    .then((result) => {
      this.encryptedData = result; // Store the result in a variable
      getDetailsPaymentData({ token : this.encryptedData })
      .then((result) => {//51642 - SV Changes Ends
        if (result != undefined && result != null) {
          //console.log("[SB] Result: " + JSON.stringify(result));
          this.modalPaymentData = this.getModalPaymentData(JSON.parse(JSON.stringify(result)));
          if (this.modalPaymentData.length) {
            this.openDetailsModal();
          }
        }
      })
      .catch((error) => {
        //console.log("[SB] Error: " + JSON.stringify(error));//51642 - SV
      });
    })
    .catch((error) => {
        //console.log("[SB] Error: " + JSON.stringify(error));//51642 - SV
    });

      //2nd variable to pass into apex 
      this.paymentDate = row.datev;

      this.paymentAmountValue = row.amount_value;
      // console.log("this.paymentAmountValue > "+this.paymentAmountValue);
      this.paymentAmount = this.accDetails.CurrencyIsoCode + " " + this.currencyFormat(paymentAmountFormatted);
      //console.log("this.paymentAmount > "+this.paymentAmount);
    }

    showEditModal(row){
        //console.log("row");
        //alert(JSON.stringify(row)); //kevin all the details you need is in row
       // console.log(row);
        //set values from row to Payment date and amount, 
        //if JSON change Name of field may need to chnage
        var accData = this.accDetails;

        this.paymentDate= row.datev;

       
        this.paymentAmountValue=row.amount_value;
       // console.log("this.paymentAmountValue > "+this.paymentAmountValue);
        this.paymentAmount=row.amount_value;
        //console.log("this.paymentAmount > "+this.paymentAmount);
        var converted=this.paymentAmount.toString();
        converted=converted.trim();
        var amountValue=accData.CurrencyIsoCode+" "+this.currencyFormat(parseFloat(converted));
    
      // this.paymentAmount =amountValue;
        if (isNaN(converted)) {
            this.paymentAmount =accData.CurrencyIsoCode +" " +this.currencyFormat(parseFloat("0"));
          } else {
            this.paymentAmount = amountValue;
          }
    }

    onPaymentAmountChange(event){
        //this.paymentAmount=event.target.value;
        var accData = this.accDetails;
        this.paymentAmount=this.paymentAmount.trim();
        if (
          this.paymentAmount != undefined &&
          this.paymentAmount != null &&
          this.paymentAmount != ""
        ) {
          this.paymentAmount = this.paymentAmount.replace(/\,/g, "");
          this.paymentAmountValue = this.paymentAmount;
          //console.log("this.paymentAmountValue> > " + this.paymentAmountValue);
          var converted = this.paymentAmount.toString();
          converted = converted.trim();
          var amountValue =
            accData.CurrencyIsoCode +
            " " +
            this.currencyFormat(parseFloat(converted));

          //this.paymentAmount =amountValue;

          if (isNaN(converted)) {
            this.paymentAmount =accData.CurrencyIsoCode +" " +this.currencyFormat(parseFloat("0"));
          } else {
            this.paymentAmount = amountValue;
          }
        }
    }

    onPaymentDateChange(event){
        this.paymentDate=event.target.value;
    }

    //For Amount Input Field Validation and currency formate
    currencyFormat(num) {
        return num.toFixed(2).replace(/(\d)(?=(\d{3})+(?!\d))/g, "$1,");
      }
    
      removeCurrencyCodeFromAmount(event) {
        var accData = this.accDetails;
        this.paymentAmount = event.target.value;
        
        this.paymentAmount = this.paymentAmount.replace(
          accData.CurrencyIsoCode,
          ""
        );
      }
      setKeyCode(event){
        this.keyCodeValue=event.keyCode;
      }
      removeCharFromAmount(event) {
        this.paymentAmount = event.target.value;
        this.paymentAmount=this.paymentAmount.replace(/\,/g,'');
          this.paymentAmountValue = this.paymentAmount;

          let amount = this.paymentAmount;
          let lastChar = amount.slice(-1);
          let checkDot=lastChar.indexOf('.') !== -1?true:false;
          if (!isFinite(lastChar) && !checkDot) {
              this.paymentAmount = amount.slice(0,-1);
              this.template.querySelector("[data-entry]").value = amount.slice(0,-1);
             
    
            } else {
              this.paymentAmount=amount;
            }
}
//to show error message
showErrorToast(message) {
  const evt = new ShowToastEvent({
    message: message,
    variant: "error",
    mode: "pester"
  });
  this.dispatchEvent(evt);
}
//to show success message
showSuccessToast(message) {
  const evt = new ShowToastEvent({
    message: message,
    variant: "success",
    mode: "pester"
  });
  this.dispatchEvent(evt);
}
get selectBankAccount() {
  return "* ".concat(choose_bank_account);
}

  getModalPaymentData(invoiceDetails) {
    const invoiceAmountMap = Object.fromEntries(invoiceDetails.map(e => [e.invoiceNumber, e.amount]));
    let paymentData = JSON.parse(JSON.stringify(this.makePaymentData));
    paymentData.forEach(function (item) {
      item.PaymentAmount = invoiceAmountMap[item.CFCA_Invoice_Number_TSYS__c];
    });
    return paymentData.filter(item => item.PaymentAmount);
  }

}