/**
 * @author  CAT FI Perficient
 * @date    27 JUNE 2024
 * @area    Customer Portal View
 * @group
 *
 * @description This Component is used for Cat Credits Datatable, Transaction History and Resend
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date             Developer                           Description
 * -----------------------------------------------------------------------------
 * 27 JUNE 2024     CAT FI Perficient(Sakshi Sayre)     Initial Creation
 */
import { LightningElement,track,api } from 'lwc';
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import credit_number from '@salesforce/label/c.GC_CA_CreditNumber';
import credit_amount from '@salesforce/label/c.GC_CA_CreditAmount';
import availabel_balance from '@salesforce/label/c.GC_CA_AvailableBalance';
import expiration_date from '@salesforce/label/c.GC_CA_ExpirationDate';
import date_label from '@salesforce/label/c.GC_CA_Authorization_Date';
import dealer_label from '@salesforce/label/c.GC_CA_Authorization_Dealer';
import amount_label from '@salesforce/label/c.GC_CA_AmountLabel';
import cat_car_detail_label from '@salesforce/label/c.GC_CA_CATCardDetailLabel';

import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import gC_generic_Css from "@salesforce/resourceUrl/GC_Generic_CSS";

import getCatCreditTransactionsData from "@salesforce/apex/GC_RR_RewardRedeemController.getCatCreditTransactionsData";
import getRewardTransactionsData from "@salesforce/apex/GC_RR_RewardRedeemController.getRewardTransactionsModelData";
import getCPCAccountContactDetails from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getCPCAccountContactDetails";
import createSMCData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.createSMC";
import getFormattedCustomLabelByName from "@salesforce/apex/GC_RR_RewardRedeemController.getFormattedCustomLabelByName";

import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';
import rewardModelCreditNumber from '@salesforce/label/c.GC_CA_RewardModelCreditNumber';
import rewardModelContact from '@salesforce/label/c.Contact';
import rewardModelEmail from '@salesforce/label/c.GC_CA_RewardModelEmail';
import rewardModelAmountIssued from '@salesforce/label/c.GC_CA_RewardModelAmountIssued';
import rewardModelAmountAvailable from '@salesforce/label/c.GC_CA_RewardModelAmountAvailable';
import rewardModalResendCatCredit from '@salesforce/label/c.GC_RR_ResendCatCredit'; 
import catCreditsTransactions from '@salesforce/label/c.GC_RR_CatCreditsTransactions'; 
import transactionDate from '@salesforce/label/c.GC_RR_TransactionDate'; 
import dealerInvNumber from '@salesforce/label/c.GC_RR_DealerInvoiceNumber';
import resendConfirmationPopupMessage  from '@salesforce/label/c.GC_RR_ResendConfirmationPopupMessage';

import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// Commented for US-51655 security vulnerabilities--> start

const transColumns=[
  {
     label: transactionDate,
     fieldName: "transactionDate",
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
     label: dealer_label,
     fieldName: "dealer",
     type: "text",
     sortable: true,
     wrapText: true,
     cellAttributes: {
       alignment: "left"
     }
   },
   {
     label: dealerInvNumber,
     fieldName: "dealerInvNumber",
     type: "text",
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
     label: amount_label,
     fieldName: "amount",
     type: "currency",
     sortable: true,
     typeAttributes: {
       currencyCode: {
         fieldName: "CurrencyIsoCode"
       },
       currencyDisplayAs: "code",
       style: "currency"
     },
     cellAttributes: {
       alignment: "left",
       class: "cellWrapClass"
     }
   }
];

export default class Gc_CP_CatCreditsDataTable extends LightningElement {
    @track emptymessage = false;
    @api columnList;
    @api prepaidCatCreditsData;
    @api loadSpinners = false;
    @track sortBy;
    @track sortDirection;
    @track columns = this.columnList;
    @track isInternalUser = false;
    @track contactDetails = [];
    @track selectedEmail = '';
    @track selectedRecordId;
    
    isMoreInfoModalOpen=false;
    loadSpinnersMoreInfoModal=false;
    isResendModalOpen=false;
    rowData;
    contEmail;
    @api prepaidAccountId;

    label = {
      noDataAvailable,
      credit_number,
      credit_amount,
      availabel_balance,
      expiration_date,
      date_label,
      dealer_label,
      amount_label,
      cat_car_detail_label,
      cancel_button,
      confirm_button,
      rewardModelCreditNumber,
      rewardModelContact,
      rewardModelEmail,
      rewardModelAmountIssued,
      rewardModelAmountAvailable,
      rewardModalResendCatCredit,
      catCreditsTransactions
    }

     isSpinner = false;
     searchPlaceholderLabel = "";
     isSearch = false;
     showTitle = false
     isBlankDataFound = false;
     @api setFlag;
     setFlag = true;
     @track email;
     CurrencyIsoCode;
     @track accountId;

    /* Popup Changes : Start */
    @track modalHeader = catCreditsTransactions;
    transColumnList = transColumns;
    pageSizeVisible=false;
    peginationVisible=false;
    accountDetails=[];
    @track details;
    model_creditNum;
    model_CreditAmt;
    model_AvailBal;
    model_ExpDate;
    @api transResponse=[];
    /* Popup Changes : End*/

    //Data for Generic main table
    modelTransRecrodLen; //after implementing web service calculate it dynamically
    setBigHeaderFlag = false;
    pageSizeVisibleInDataTable = true;
    peginationVisibleInDataTable = true;
    hideDatatableHeader = false;
    styleLoaded = false;
    @api isNAPage;
    @api isSMCEnabled;
    @track customLabelValidation;
     
    connectedCallback(){
      loadStyle(this, gC_generic_Css + "/prepaidcredittransactions.css");
      
      if(this.prepaidCatCreditsData.length == 0) {
          this.emptymessage = true;
      }else{
          this.emptymessage = false;
      }
      this.loadSpinners=true;

      //this.getCPCContactDetails();
      this.getValidationCustomLabel('GC_RR_No_Rewards_Contact_Found_Error');
    }
    
    handleRowAction(event) {
        const row = event.detail.row;
        this.rowData = row;
									
        if (event.detail.action.value == 'CreditNumberVal') {
            this.isMoreInfoModalOpen = true;
            this.loadSpinnersMoreInfoModal = true;
            this.model_creditNum = row.CreditNumber;
            this.model_CreditAmt = row.Amount;
            this.model_AvailBal = row.Balance;
            this.model_ExpDate = row.ExpirationDate;
        }
        if (event.detail.action.value == 'ResendLink') {
          this.accountId = row.Id;
          this.isResendModalOpen = true;
          this.model_creditNum = row.CreditNumber;
          this.email = this.contEmail;
          this.model_CreditAmt = row.Amount;
          this.model_AvailBal = row.Balance;
      }
    }

    openMoreInfoModel(event){
      this.loadSpinnersMoreInfoModal=false;
      var rowdata=event.detail.rowDetails;
      this.isMoreInfoModalOpen=true;
      // passing the row details (cat credit details) to the popup
      this.accountDetails = [
        {
          label: credit_number,
          value: rowdata.CreditNumber,
          text: true // Define datatype attribute to be true for conditional rendering of field tags on popup
        },
        {
          label: credit_amount,
          value: rowdata.Amount,
          currency: true,
          currencyIsoCode: rowdata.AccountCurrency
        },
        {
          label: availabel_balance,
          value: rowdata.Balance,
          currency: true,
          currencyIsoCode: rowdata.AccountCurrency

        },
        {
          label: expiration_date,
          value: rowdata.ExpirationDate,
          datetime: true
        }
      ];

      var rowMapDetails = {
        vanNumber: rowdata.CreditNumber,
        panNumber: rowdata.PanNumber,
        id: rowdata.Id // Added Id parameter for querying the cat credit details based on it
      };

      const rowMapDetailsdata = btoa(JSON.stringify(rowMapDetails));
      //this.showSpinner();

    // Call Apex controller method to link contract
      getsignedEncryption({
        token: rowMapDetailsdata
        }).then((result)=>{
          if(this.isNAPage){
            this.getNARewardsTransData(result);
          }
          else{
            this.getINTRewardsTransData(result);
          }
        }).catch(()=>{
        })
    }

    openResendModel(event) {
      let rowdata = event.detail.rowDetails;
      this.accountId = rowdata.Id;
      this.model_creditNum = rowdata.CreditNumber;
      this.model_CreditAmt = rowdata.Amount;
      this.model_AvailBal = rowdata.Balance;
      this.CurrencyIsoCode = rowdata.AccountCurrency;
      //this.isResendModalOpen = true;
      this.getCPCContactDetails(this.accountId);
    }

    closeMoreInfoModal(event) {
        this.isMoreInfoModalOpen=event.detail;
        this.transResponse=[];
    }

    closeResendModal(event) {
      this.isResendModalOpen=false;
      this.selectedEmail = '';
    }

    showSuccessToast(message) {
      const evt = new ShowToastEvent({
          message: message,
          variant: "success",
          mode: 'dismissable'
      });
      this.dispatchEvent(evt);
    }

    submitConfirmDetails() {
      this.isResendModalOpen = false;
      this.loadSpinners =false;
      createSMCData({
        catCreditId : this.accountId,
        contactId : this.selectedRecordId,
        isSMCEnabled : this.isSMCEnabled,
        isNA : this.isNAPage
      })
      .then((result) => {
        this.showToast(resendConfirmationPopupMessage, 'success'); 
        this.loadSpinners=true;
      })
      .catch((error) => {
        this.loadSpinners=true;
      });
    }

    //To get Transaction Data from Cat Credit Transactions Object
    getINTRewardsTransData(rowDetails) {
      getCatCreditTransactionsData({
        token:rowDetails
      })
      .then((result) => {
        if (result != undefined && result != null) {
          let catCreditTransactions = [];
          for(let i=0; i <result.length; i++){
            catCreditTransactions.push({
              transactionDate: result[i].CPC_Transaction_Date__c,
              dealer: result[i].CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c,
              dealerInvNumber: result[i].CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c,
              amount: result[i].CPC_Transaction_Amount__c
            });
          }
          // sorting data
          catCreditTransactions.sort((x, y) => {
            x = x['transactionDate'] ? x['transactionDate'] : ''; // handling null values
            y = y['transactionDate'] ? y['transactionDate'] : '';
 
            // sorting values based on direction
            return -1 * ((x > y) - (y > x));
          });
          this.transResponse = catCreditTransactions;
        }
        this.loadSpinnersMoreInfoModal=true;
      })
      .catch((error) => {
        this.loadSpinnersMoreInfoModal=true;
      });
    }

    //To get Transaction Data from Rewards Transaction Object Transactions Object
    getNARewardsTransData(rowDetails) {
      getRewardTransactionsData({
        token:rowDetails
      })
      .then((result) => {
        if (result != undefined && result != null) {
          let rewardsTransactions = [];
          for(let i=0; i <result.length; i++){
            rewardsTransactions.push({
              transactionDate: result[i].Transaction_Date__c,
              dealer: result[i].Transacting_Dealer_Name_TSYS__c,
              dealerInvNumber: result[i].Dealer_Inv_Number_TSYS__c,
              amount: result[i].Original_Amount_TSYS__c
            });
          }
          // sorting data
          rewardsTransactions.sort((x, y) => {
            x = x['transactionDate'] ? x['transactionDate'] : ''; // handling null values
            y = y['transactionDate'] ? y['transactionDate'] : '';
 
            // sorting values based on direction
            return -1 * ((x > y) - (y > x));
          });
          this.transResponse = rewardsTransactions;
        }
        this.loadSpinnersMoreInfoModal=true;
      })
      .catch((error) => {
        this.loadSpinnersMoreInfoModal=true;
      });
    }

    getCPCContactDetails(accountId){
      getCPCAccountContactDetails({
        prepaidAccountID : this.prepaidAccountId,
        catCreditRowId: accountId // Row Id i.e. Cat Credit Id
      })
      .then((result) => {
        this.isInternalUser = result.isInternal;
        if(this.isInternalUser && !this.isNAPage){
          if (result && Array.isArray(result.contacts)) {
            this.contactDetails = result.contacts.map(contact => {
              return {
                label : contact.Name,
                value : contact.Id,
                email : contact.Email
              }
            });
            // Set the first contact as the default selected value
            if (this.contactDetails.length > 0) {
              this.selectedRecordId = this.contactDetails[0].value; // Default to the first contact
              this.selectedEmail = this.contactDetails[0].email; // Default to the first contact's email
            }
          }
          this.isResendModalOpen = true; 
        }
        else{
          if (Array.isArray(result.contacts) && result.contacts.length > 0) {
            let contact = result.contacts; // assuming contacts is the correct path
            if (contact && contact[0].Email) { 
              this.email = contact[0].Email;
              this.selectedRecordId = contact[0].Id;
            }
            this.isResendModalOpen = true; 
          }
          else if(this.isNAPage && (!Array.isArray(result.contacts) || result.contacts.length === 0)){
            this.isResendModalOpen = false;
            this.showToast(this.customLabelValidation, 'error'); 
          }
        } 
      })
      .catch((error) => {
      })
    }

    handleContactChange(event) {
      this.selectedRecordId = event.detail.value;
      const selectedContact = this.contactDetails.find(contact => contact.value === this.selectedRecordId);
        if(selectedContact) {
          this.selectedEmail = selectedContact.email;
        }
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