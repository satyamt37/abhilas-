import { LightningElement, api, track } from "lwc";

import no_scheduled_payment from "@salesforce/label/c.GC_CA_NoScheduledPayments";
import next_payment_scheduled_lableOne from "@salesforce/label/c.GC_CA_NextScheduledPaymentsLableOne";
import next_payment_scheduled_lableTwo from "@salesforce/label/c.GC_CA_NextScheduledPaymentsLableTwo";
import view_Manage_payment from "@salesforce/label/c.GC_CA_ManageScheduledPayments";
import view_Manage_payment_footer from "@salesforce/label/c.GC_CA_ViewManagePaymentFooter";
import manage_auto_pay from "@salesforce/label/c.GC_CA_Manage_Auto_Pay";

//for Table Columns
import table_payment_date from "@salesforce/label/c.GC_CA_PaymentDateLabel";
import table_payment_amount from "@salesforce/label/c.GC_CA_PaymentAmount";
import table_payment_confirmation from "@salesforce/label/c.GC_CA_Confirmation";
import table_payment_source from "@salesforce/label/c.GC_CA_Source";
import table_payment_status from "@salesforce/label/c.GC_CA_Status";
import table_edit_button from "@salesforce/label/c.GC_CA_EditBtn";
import table_cancel_button from "@salesforce/label/c.GC_CA_CancelBtn";
import details_button from '@salesforce/label/c.GC_CA_DetailsBtn';
import getScheduledPayments from "@salesforce/apex/GC_CA_PaymentHistoryController.getScheduledPaymentRecords";

// Start, Added for Auto Pay Enrolled Flag indicator - 17209
import CATCARD from "@salesforce/resourceUrl/GC_CA_CatCardPromotionalImage";
import auto_pay_enrolled from "@salesforce/label/c.GC_CA_Auto_Pay_Enrolled";
import next_payment_scheduled_message from "@salesforce/label/c.GC_CA_NextPaymentScheduledMessage";
import { NavigationMixin } from "lightning/navigation";
// End, Added for Auto Pay Enrolled Flag indicator - 17209

// Start, added for 70893 - Kevin 
import Money_Send_Image from "@salesforce/resourceUrl/Money_Send_Image";
import success_check_green from "@salesforce/resourceUrl/success_check_green";
import EnhancePayment from "@salesforce/label/c.GC_CA_EnhancePayment";
import EnhancePayment2 from "@salesforce/label/c.GC_CA_EnhancePayment2";
import YoureEnrolled from "@salesforce/label/c.GC_CA_YoureEnrolled";
import YoureEnrolled2 from "@salesforce/label/c.GC_CA_YoureEnrolled2";
import gc_ca_manage from "@salesforce/label/c.GC_CA_Manage";

// end 70893

// START: Added for 20393
import automatic_payment_schedule from "@salesforce/label/c.GC_CA_AutomaticPaymentSchedule";
import setup_automatic_payment from "@salesforce/label/c.GC_CA_SetupAutomaticPayment";
import auto_pay from "@salesforce/label/c.GC_CA_AutoPay";
import can_paid_automatically_part_one from "@salesforce/label/c.GC_CA_CanPaidAutomaticallyPartOne";
import can_paid_automatically_part_two from "@salesforce/label/c.GC_CA_CanPaidAutomaticallyPartTwo";
import can_paid_automatically_part_three from "@salesforce/label/c.GC_CA_CanPaidAutomaticallyPartThree";
import enroll_manage_auto_pay from "@salesforce/label/c.GC_CA_EnrollManageAutoPay";
// END: Added for 20393

//Note
//"datev" is the fieldname directly used from it's child cmpin connectedcallback for sorting
const statmentColumns = [
  {
    label: table_payment_date,
    fieldName: "datev",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: table_payment_amount,
    fieldName: "amount_value",
    type: "currency",
    sortable: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "amount_currencyv"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: table_payment_confirmation,
    fieldName: "confirmationNumber",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  // {
  //   label: table_payment_source,
  //   fieldName: "Source",
  //   type: "text",
  //   sortable: true,
  //   cellAttributes: {
  //     alignment: "center",
  //     class: "cellWrapClass"
  //   }
  // },
  {
    label: table_payment_status,
    fieldName: "status",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: "",
    type: "button",
    typeAttributes: {
      label: table_edit_button,
      name: "editBtn",
      title: { table_edit_button },
      disabled: false,
      value: "editBtn",
      iconPosition: "center",
      position: "center",

      class: "edit-button_Class"
    },
    cellAttributes: {
      alignment: "center"
    }
  },
  {
    label: "",
    type: "button",
    typeAttributes: {
      label: table_cancel_button,
      name: "cancelBtn",
      title: { table_cancel_button },
      disabled: false,
      value: "cancelBtn",
      iconPosition: "center",
      position: "center",
      variant: "brand-outline",

      class: "cancel-button_Class"
    },
    cellAttributes: {
      alignment: "center"
    }
  }
];
const invoiceColumns = [
  {
    label: table_payment_date,
    fieldName: "datev",
    type: "date",
    sortable: true,
    wrapText: true,
    typeAttributes: {
      timeZone: "GMT"
    },
    cellAttributes: {
      alignment: "left"
    }
  },
  {
    label: table_payment_amount,
    fieldName: "amount_value",
    type: "currency",
    sortable: true,
    typeAttributes: {
      currencyCode: {
        fieldName: "amount_currencyv"
      },
      currencyDisplayAs: "code",
      style: "currency"
    },
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  {
    label: table_payment_confirmation,
    fieldName: "confirmationNumber",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },
  // {
  //   label: table_payment_source,
  //   fieldName: "Source",
  //   type: "text",
  //   sortable: true,
  //   cellAttributes: {
  //     alignment: "center",
  //     class: "cellWrapClass"
  //   }
  // },
  {
    label: table_payment_status,
    fieldName: "status",
    type: "text",
    sortable: true,
    cellAttributes: {
      alignment: "center",
      class: "cellWrapClass"
    }
  },

  {
    label: "",
    type: "button",
    typeAttributes: {
      label: table_cancel_button,
      name: "cancelBtn",
      title: { table_cancel_button },
      disabled: false,
      value: "cancelBtn",
      iconPosition: "center",
      position: "center",
      variant: "brand-outline",

      class: "cancel-button_Class"
    },
    cellAttributes: {
      alignment: "center"
   }
  },

    {
      label: "",
      type: "button",
      typeAttributes: {
        label: details_button,
        name: "detailsBtn",
        title: { details_button },
        disabled: false,
        value: "detialsBtn",
        iconPosition: "center",
        position: "center",
        variant: "neutral",  
        class: "details-button_Class"
      },
      cellAttributes: {
        alignment: "center"
      }
    }
];
export default class Gc_CA_ScheduledPayment extends NavigationMixin(LightningElement) {
  @api accountDetails;
  @track isPaymentScheduled = false;
  @track parameters;
  Money_Send_Image_Url= Money_Send_Image;
  success_check_green_URL = success_check_green;
  scheduled_payment_lables = {
    no_scheduled_payment,
    next_payment_scheduled_lableOne,
    next_payment_scheduled_lableTwo,
    view_Manage_payment,
    view_Manage_payment_footer,
    manage_auto_pay,
    auto_pay_enrolled, // Added for Auto Pay Enrolled Flag indicator - 17209
    next_payment_scheduled_message, // Added for Auto Pay Enrolled Flag indicator - 17209
    // START: Added for 20393
    automatic_payment_schedule,
    setup_automatic_payment,
    auto_pay,
    can_paid_automatically_part_one,
    can_paid_automatically_part_two,
    can_paid_automatically_part_three,
    enroll_manage_auto_pay,
    // END: Added for 20393
    EnhancePayment,
    EnhancePayment2,
    YoureEnrolled,
    YoureEnrolled2,
    gc_ca_manage,
  };
  @track showHideTable = false;
  @track scheduledPayDate = "";
  @track scheduledPayAmount = "";
  @track scheduledCurrencyIsoCode = ""; // created this one for 11661
  @api scheduledPaymentData = [];

  @api makePaymentData = [];
  @api isInvoice = [];
  @api columnsList;
  @api loadSpinners = false;
  @api isInvoiceAccount = false;

  @api accountList=[];
  @api selectAccountList=[];
  @api allPayorsData;

  // Start, added for Auto Pay Enrolled Flag indicator - 17209
  nextPaymentScheduled = false;
  showAutoPayEnrolledFlag = false;
  formatDirectDebitTextBox = '';
  isDirectDebit;
  minimumPaymentDate;
  manageAutoPayPage = "gc-autopay-ccasummary";
  autoPayicon=CATCARD + "/autopayIconImage.png";
  // End, added for Auto Pay Enrolled Flag indicator - 17209

  // START: Added for 20393
  setupAutomaticPayments = false;
  enrollAutoPayPage = "gc-autopay-ccasummary";
  showAutoPaySection = false;
  // END: Added for 20393

  connectedCallback() {
    this.parameters = this.getQueryParameters();
    // console.log("check param--" + JSON.stringify(this.parameters));

    // Start code for Auto Pay Enrolled Flag indicator - 17209
    this.minimumPaymentDate = this.accountDetails.Minimum_Payment_Date__c;
    // console.log(
    //   '[#] Account Details: ' + '\n'
    //   + 'Source: ' + this.accountDetails.SOURCE__c + '\n'
    //   + 'Invoice: ' + this.isInvoiceAccount + '\n'
    //   + 'Direct Debit: ' + this.accountDetails.Direct_Debit__c + '\n'
    //   + 'Minimum Payment Due: ' + this.accountDetails.Minimum_Payment_Due__c + '\n'
    //   + 'Minimum Payment Date: ' + this.accountDetails.Minimum_Payment_Date__c + '\n'
    //  );

    /*  START: Comment Out for 20393
     if(!this.isInvoiceAccount && this.accountDetails.Direct_Debit__c){
      this.showAutoPayEnrolledFlag = true;
      this.formatDirectDebitTextBox = 'text-align: left;';
     }else{
      this.showAutoPayEnrolledFlag = false;
      this.formatDirectDebitTextBox = ''
     }

     if(!this.isInvoiceAccount && this.accountDetails.Minimum_Payment_Due__c > 0){
      this.nextPaymentScheduled = true;
     }
     END: Comment Out for 20393 */
     
    // End code for Auto Pay Enrolled Flag indicator - 17209

    //to vary table column on basis of Statement and Invoice
    if (this.isInvoiceAccount) {
      this.showAutoPaySection = false; // Added under 20393
      this.columnsList = invoiceColumns;
    } else {
      this.showAutoPaySection = true; // Added under 20393
      this.columnsList = statmentColumns;
    }

    this.getScheduledPayments();
  }

  // Created this to handle Auto Pay / Manual Pay separately under 20393
  enrolledFlagIndicator(){
    // console.log(
    //   '[#] Account Details: ' + '\n'
    //   // + 'Source: ' + this.accountDetails.SOURCE__c + '\n'
    //   + 'Invoice: ' + this.isInvoiceAccount + '\n'
    //   + 'Direct Debit: ' + this.accountDetails.Direct_Debit__c + '\n'
    //   + 'Minimum Payment Due: ' + this.accountDetails.Minimum_Payment_Due__c + '\n'
    //   + 'Minimum Payment Date: ' + this.accountDetails.Minimum_Payment_Date__c + '\n'
    //   + 'Schedule Payment Date: ' + this.scheduledPayDate + '\n'
    //  );

     if(!this.isInvoiceAccount){
      if(this.accountDetails.Direct_Debit__c){
        this.showAutoPayEnrolledFlag = true;
        this.nextPaymentScheduled = true;
        this.formatDirectDebitTextBox = 'text-align: left;';

        if(this.accountDetails.Minimum_Payment_Due__c == 0){
          this.formatDirectDebitTextBox = 'text-align: left;';
          this.showAutoPayEnrolledFlag = true;
          this.nextPaymentScheduled = false;
          this.setupAutomaticPayments = true;
        }
        if (this.scheduledPaymentData.length > 0){
          if(this.accountDetails.Minimum_Payment_Due__c > 0 && this.accountDetails.Minimum_Payment_Date__c < this.scheduledPayDate){
            this.formatDirectDebitTextBox = 'text-align: left;';
            this.showAutoPayEnrolledFlag = true;
            this.nextPaymentScheduled = true;
            this.setupAutomaticPayments = false;
          }
        }
      }else{
        this.showAutoPayEnrolledFlag = false;
        this.nextPaymentScheduled = false;
      }
     }
    //  END: Updates for 20393
  }

  @api initDataLoad(passedData) {
    this.makePaymentData = passedData;
  }

  getQueryParameters() {
    var params = {};
    var search = location.search.substring(1);

    if (search) {
      params = JSON.parse(
        '{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}',
        (key, value) => {
          return key === "" ? value : decodeURIComponent(value);
        }
      );
    }

    return params;
  }

  showHideMangePayments(event) {
    event.preventDefault();
    if (this.showHideTable) {
      this.showHideTable = false;
    } else {
      this.showHideTable = true;
    }
  }

  getScheduledPayments() {
    this.loadSpinners=false;
    // console.log("this.accountDetails.SOURCE__c " + this.accountDetails.SOURCE__c);
    var accSourceDb  = this.accountDetails.SOURCE__c;
    // console.log("accSourceDb " + accSourceDb);

    var mapDetails = {
      cardNumber: this.accountDetails.CCAN__c
    };

    var paramStr = JSON.stringify(mapDetails);
    getScheduledPayments({
      paymentData: paramStr,
      accSourceDb: accSourceDb
    })
      .then((result) => {
       // console.log("Calling GC_CA_PaymentHistoryController Controller");
        //console.log(JSON.stringify(result));

        var scheduledPaymentResponse = result.resp.paymentHistory;
        if (
          scheduledPaymentResponse != undefined &&
          scheduledPaymentResponse != null
        ) {
          var scheduledPaymentRecords = scheduledPaymentResponse;
          if (scheduledPaymentRecords) {
            //this is the final array into which the flattened response will be pushed.
            let paymentSchduledResp = [];
            for (let row of scheduledPaymentRecords) {
              const flattenedRow = {};
              let rowKeys = Object.keys(row);
              //iterate
              rowKeys.forEach((rowKey) => {
                const singleNodeValue = row[rowKey];
                if (singleNodeValue.constructor === Object) {
                  this._flatten(singleNodeValue, flattenedRow, rowKey);
                } else {
                  flattenedRow[rowKey] = singleNodeValue;
                }
              });
              paymentSchduledResp.push(flattenedRow);
            }

            this.scheduledPaymentData = paymentSchduledResp;
            
            if (this.scheduledPaymentData.length > 0) {
              //this code is used to set true false to show and hide View/Manage Payment link
              this.isPaymentScheduled = true;
              const ascSortData = paymentSchduledResp.sort(
                (a, b) => b.datev - a.datev
              );
              this.scheduledPayDate = ascSortData[ascSortData.length - 1].datev;
              /* Comment Out for 11661: Start
              this.scheduledPayAmount =
                this.accountDetails.CurrencyIsoCode +
                " " +
                ascSortData[ascSortData.length - 1].amount_value;
                Comment Out for 11661: End */
                
                // Added new Code for 11661: Start
                this.scheduledCurrencyIsoCode = this.accountDetails.CurrencyIsoCode;
                this.scheduledPayAmount = ascSortData[ascSortData.length - 1].amount_value;
                // Added new Code for 11661: End
            }
            // added to show no schedule message when last payment cancel
            else{
              this.isPaymentScheduled=false;
              this.showHideTable=false;
            }
          } else if (error) {
           // console.log("error> " + error);
          }
          this.loadSpinners=true;
        } else {
          //set no payment schduled
          this.isPaymentScheduled = false;
          this.loadSpinners=true;
        }
      })
      .catch((error) => {
        //console.log("Error in getScheduledPayments");
       // console.log(error);
        this.loadSpinners=true;
      });
      this.enrolledFlagIndicator();  // Added under 20393
  }

  _flatten = (nodeValue, flattenedRow, nodeName) => {
    let rowKeys = Object.keys(nodeValue);
    rowKeys.forEach((key) => {
      let finalKey = nodeName + "_" + key;
      flattenedRow[finalKey] = nodeValue[key];
    });
  };

  // Start added code to refresh the Scheduled Payment section data-7661
  @api refreshScheduledPayment(){
    this.getScheduledPayments();
  }
  // End added code to refresh the Scheduled Payment section data-7661

    // Start added code to navigate Mange Auto Pay Page - 17209
    redirectToManageAutoPayPage(event) {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          pageName: this.manageAutoPayPage
        },
         state: { show: 'GC_AutoPay_CCASummary' }
      });
    }
    // End added code to navigate Mange Auto Pay Page - 17209

    // START: 20393
    redirectToAutoPayPage(event) {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          pageName: this.enrollAutoPayPage
        },
         state: { show: 'GC_AutoPay_CCASummary' }
      });
    }
    // END: 20393
}