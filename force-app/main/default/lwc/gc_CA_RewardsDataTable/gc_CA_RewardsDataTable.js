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
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import { ShowToastEvent } from "lightning/platformShowToastEvent";
import updateCertificateEmailStatus from "@salesforce/apex/GC_CA_RewardRedeemController.updateEmailCertificateStatus";
import getRewardsTransactionData from "@salesforce/apex/GC_CA_RewardRedeemController.getRewardTransactionsModelData";
import resendConfirmationPopupMessage  from '@salesforce/label/c.GC_CA_ResendConfirmationPopupMessage';
import cancel_button from '@salesforce/label/c.GC_CA_CancelBtn';
import confirm_button from '@salesforce/label/c.GC_CA_ConfirmBtn';

import rewardModelCreditNumber    from '@salesforce/label/c.GC_CA_RewardModelCreditNumber';
import rewardModelEmail   from '@salesforce/label/c.GC_CA_RewardModelEmail';
import rewardModelAmountIssued from '@salesforce/label/c.GC_CA_RewardModelAmountIssued';
import rewardModelAmountAvailable from '@salesforce/label/c.GC_CA_RewardModelAmountAvailable';
import rewardModelCatPrepaidCredit from '@salesforce/label/c.GC_CA_RewardModelCatPrepaidCredit'; 

const transColumn=[
    
     {
        label: date_label,
        fieldName: "Transaction_Date__c",
        type: "date",
        sortable: false,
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
        fieldName: "Transacting_Dealer_Name_TSYS__c",
        type: "text",
        sortable: false,
        wrapText: true,
        cellAttributes: {
          alignment: "left"
        }
      },
      {
        label: amount_label,
        fieldName: "Original_Amount_TSYS__c",
        type: "currency",
        sortable: false,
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
export default class Gc_CA_RewardsDataTable extends LightningElement {
    @track emptymessage = false;
    @api columnList;
    @api rewardsPrepaidCreditsData;
    @api loadSpinners=false;
    @track sortBy;
    @track sortDirection;
    @track columns = this.columnList;
    isMoreInfoModalOpen=false;
    loadSpinnersMoreInfoModal=false;
    isResendModalOpen=false;
    rowData;
    
    @api contEmail; 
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
      rewardModelEmail,
      rewardModelAmountIssued,
      rewardModelAmountAvailable,
      rewardModelCatPrepaidCredit
    }

     isSpinner = false;
     loadSpinners = false;
     searchPlaceholderLabel = "";
     isBlankDataFound
     transColumnList=transColumn;
     isSearch=false;
     isBlankDataFound=false;
     @api setFlag;
     setFlag=true;
     transResponse=[];
    // transResponse=[{ "Transaction_Date__c": "03/12/2021", "Transacting_Dealer_Name_TSYS__c": "Thompson Tractor", "Original_Amount_TSYS__c": 1000 },{ "Transaction_Date__c": "08/10/2021", "Transacting_Dealer_Name_TSYS__c": "Thompson Tractor", "Original_Amount_TSYS__c": 200 }];
     pageSizeVisible=false;
     peginationVisible=false;
     model_creditNum;
     model_CreditAmt;
     model_AvailBal;
     model_ExpDate;
     @track accountId;

     modelTransRecrodLen;// //after implementing web service calculate it dynamically
     //Generic main table
     setBigHeaderFlag=false;
     pageSizeVisibleInDataTable=true;
     peginationVisibleInDataTable=true;
     
    connectedCallback(){
        //console.log('rewardsPrepaidCreditsData: ');
        loadStyle(this, gC_Ca_Css + "/prepaidcredittrans.css");
        
        if (this.rewardsPrepaidCreditsData.length == 0) {
            this.emptymessage = true;
        }else{
            this.emptymessage = false;
        }
        this.loadSpinners=true;
    }
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        this.rowData=row;
        // console.log("this.rowData");
        // console.log(this.rowData);
        if(event.detail.action.value == 'CreditNumberVal'){
           this.isMoreInfoModalOpen=true;
           this.loadSpinnersMoreInfoModal=true;

           this.model_creditNum=row.CreditNumber;
           this.model_CreditAmt=row.Amount;
           this.model_AvailBal=row.Balance;
           this.model_ExpDate=row.ExpirationDate;
         }
         if(event.detail.action.value == 'ResendLink'){
          this.accountId=row.Id;
          this.isResendModalOpen=true;
          this.model_creditNum=row.CreditNumber;
          this.email=this.contEmail;
          this.model_CreditAmt=row.Amount;
          this.model_AvailBal=row.Balance;
         
          
        }
         

    }

    openMoreInfoModel(event){
      this.loadSpinnersMoreInfoModal=false;
      var rowdata=event.detail.rowDetails;
      this.isMoreInfoModalOpen=true;

      this.model_creditNum=rowdata.CreditNumber;
      this.model_CreditAmt=rowdata.Amount;
      this.model_AvailBal=rowdata.Balance;
      this.model_ExpDate=rowdata.ExpirationDate;


      var rowMapDetails = {
        vanNumber: rowdata.VanNumber,
        panNumber: rowdata.PanNumber
      };

      var rowDetails = JSON.stringify(rowMapDetails);
      
      this.getRewardsTransData(rowDetails);
    }

    openResendModel(event){
      var rowdata=event.detail.rowDetails;
      this.accountId=rowdata.Id;
      this.isResendModalOpen=true;
      this.model_creditNum=rowdata.CreditNumber;
      this.email=this.contEmail;
      this.model_CreditAmt=rowdata.Amount;
      this.model_AvailBal=rowdata.Balance;
    }

    closeModal(){
        this.isMoreInfoModalOpen=false;
        this.isResendModalOpen=false;
        this.transResponse=[];
    }
 

      showSuccessToast(message) {
        //console.log("success Message");
        //console.log(message);
        const evt = new ShowToastEvent({
          message: message,
          variant: "success",
          mode: 'dismissable'
        });
        this.dispatchEvent(evt);
      }

      submitConfirmDetails(){
            this.isResendModalOpen=false;
            this.loadSpinners=false;
           
            updateCertificateEmailStatus({
              accId : this.accountId  })
           .then((result) => {
              this.showSuccessToast(resendConfirmationPopupMessage);
              this.loadSpinners=true;
            })
           .catch((error) => {
           console.log("In Resend Link button click ");
           console.log(error);
           this.loadSpinners=true;
       });
      }

      //to get Rewards Transaction Data from Transaction History Object
      getRewardsTransData(rowDetails) {

        getRewardsTransactionData({
          virtualAccountData:rowDetails
        })
        .then((result) => {
        //console.log("Calling Apex Controller Method getRewardTransactionsModelData");
        //console.log(result);
        if (result != undefined && result != null) {
          // sorting data
          result.sort((x, y) => {
            x = x['Transaction_Date__c'] ? x['Transaction_Date__c'] : ''; // handling null values
            y = y['Transaction_Date__c'] ? y['Transaction_Date__c'] : '';

            // sorting values based on direction
            return -1 * ((x > y) - (y > x));
          });

          this.transResponse=[...result];

          this.modelTransRecrodLen=this.transResponse.length;
        }
        

      this.loadSpinnersMoreInfoModal=true;

        })
        .catch((error) => {
        console.log("Error in getTransactionsData");
        console.log(error);
        
       this.loadSpinnersMoreInfoModal=true;
        });
        }

}