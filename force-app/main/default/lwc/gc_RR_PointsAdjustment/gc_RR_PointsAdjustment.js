//System Imports
import { LightningElement, track, wire, api} from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions'
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
//Schema Imports
import TRANSACTION_OBJECT from '@salesforce/schema/RR_Rewards_Transaction__c';
import RR_Adjust_Reason_Category__c from '@salesforce/schema/RR_Rewards_Transaction__c.RR_Adjust_Reason_Category__c'
import YTD_AMOUNT_FIELD from '@salesforce/schema/Account.RR_Year_to_Date_Cat_Rewards_Earned__c' 
import LIFETIME_AMOUNT_FIELD from '@salesforce/schema/Account.RR_Lifetime_Cat_Rewards_Earned__c'
import TOTAL_AMOUNT_FIELD from '@salesforce/schema/Account.RR_Total_Cat_Rewards_Balance__c'
import SOURCE from '@salesforce/schema/Account.SOURCE__c'
import CCID from '@salesforce/schema/Account.RR_CCID__c'
import CURRENCY from '@salesforce/schema/Account.CurrencyIsoCode'
//Apex Imports
import insertTransactionRecord from '@salesforce/apex/GC_RR_PointsAdjustmentController.insertTransactionRecord'
import getMaxAmount from '@salesforce/apex/GC_RR_PointsAdjustmentController.getMaxAmount'
//import metadata value getter
//Custom Label Imports
import GC_RR_PointsAdjustment from "@salesforce/label/c.GC_RR_PointsAdjustment";
import GC_RR_Value from "@salesforce/label/c.GC_RR_Value";
import GC_RR_Category from "@salesforce/label/c.GC_RR_Category";
import GC_RR_Comments from "@salesforce/label/c.GC_RR_Comments";
import GC_RR_Cancel from "@salesforce/label/c.gc_CPC_CancelLabel";
import GC_RR_Adjust from "@salesforce/label/c.GC_RR_Adjust";
import GC_RR_ValuePlaceholder from "@salesforce/label/c.GC_RR_ValuePlaceholder";
import GC_RR_CategoryPlaceholder from "@salesforce/label/c.GC_RR_CategoryPlaceholder";
import GC_RR_CommentsPlaceholder from "@salesforce/label/c.GC_RR_CommentsPlaceholder";
import GC_RR_ManualAdjustMaxFirst from "@salesforce/label/c.GC_RR_ManualAdjustMaxFirst";
import GC_RR_ManualAdjustMaxSecond from "@salesforce/label/c.GC_RR_ManualAdjustMaxSecond";
import GC_RR_ManualAdjustMinumumFirst from "@salesforce/label/c.GC_RR_ManualAdjustMinumumFirst";
import GC_RR_TransactionErrorZeroValue from "@salesforce/label/c.GC_RR_TransactionErrorZeroValue";

export default class gc_RR_PointsAdjustment extends LightningElement {
    //Record Variable Definition
    @api recordId;
    @track ytdAmount;
    @track source;
    @track ccid;
    @track currency;
    @track maxAmount = 0;
    @track lifetimeAmountField;
    @track totalAmountField;
    //UI Variable Definition
    @track fieldValueValue ="";
    @track fieldCategoryValue ="";
    @track fieldCommentsValue ="";
    @track isLoading = false;
    //Transaction Record
    @track recordTransaction;

    //Grabbing Object info for picklist value call
    @wire(getObjectInfo, { objectApiName: TRANSACTION_OBJECT }) transactionInfo;
    //Grabbing picklist values based on object info
    @wire(getPicklistValues,{recordTypeId: '$transactionInfo.data.defaultRecordTypeId', fieldApiName: RR_Adjust_Reason_Category__c}) categoryValues;
    //Grabbing record information for validation and transaction creation
    @wire(getRecord, {recordId: '$recordId', fields: [YTD_AMOUNT_FIELD, LIFETIME_AMOUNT_FIELD, TOTAL_AMOUNT_FIELD, SOURCE, CCID, CURRENCY]}) 
    wiredRecord({ error, data }) {
        if (data) {
            this.ytdAmount = getFieldValue(data, YTD_AMOUNT_FIELD);
            this.source = getFieldValue(data, SOURCE);
            this.ccid = getFieldValue(data, CCID);
            this.currency = getFieldValue(data, CURRENCY);
            this.lifetimeAmountField = getFieldValue(data, LIFETIME_AMOUNT_FIELD)
            this.totalAmountField = getFieldValue(data, TOTAL_AMOUNT_FIELD)
            if(this.source)
                this.getMaximumAmountByCountry(this.source)
        }
    }

    getMaximumAmountByCountry(sourceValue){
        getMaxAmount({accSource: sourceValue})
        .then(results => {
            this.maxAmount = results;
        })
        .catch(error => {
            this.errors = error;
        });
    }

    //Label Definition
    label = {
        GC_RR_Cancel,
        GC_RR_Adjust,
        GC_RR_PointsAdjustment,
        GC_RR_Value,
        GC_RR_Category,
        GC_RR_Comments,
        GC_RR_ValuePlaceholder,
        GC_RR_CategoryPlaceholder,
        GC_RR_CommentsPlaceholder
    };

    //Value Methods
    handleFieldChanges(event) {
        let itemName = event.target.name;
        let itemValue = event.target.value;
        if (itemValue != "undefined") {
            if(itemName == GC_RR_Value){
                this.fieldValueValue = itemValue;
            } else if(itemName == GC_RR_Category){
                this.fieldCategoryValue = itemValue;
            } else if(itemName == GC_RR_Comments){
                this.fieldCommentsValue = itemValue;
            }
        }
    }
    //Validate Method
    isInputValid() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.validate');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }
    //UI Methods
    handleClickCancel(){
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handleClickAdjust(){
        //check value
        if(this.isInputValid()){
            //Convert field value to number
            let numberFieldValue = parseInt(this.fieldValueValue);
            
            // Get the current date/time in UTC
            let rightNow = new Date();
            rightNow.setMinutes(new Date().getMinutes());
            let dateToday = rightNow.toISOString();

            if(numberFieldValue > 0 && (this.ytdAmount + numberFieldValue > this.maxAmount)){//positive User entered value plus the current amount would exceed the yearly allotment
                numberFieldValue = this.maxAmount - this.ytdAmount;  //Set the transaction amount to the diff such that the transaction amount caps out at the yearly allotment
                let errorMessage = GC_RR_ManualAdjustMaxFirst + ' ' + this.maxAmount + GC_RR_ManualAdjustMaxSecond +  ' ' + numberFieldValue;
                this.handleDisplayToast( 'Error!', errorMessage, 'error');
            } else if(numberFieldValue < 0 && (numberFieldValue + this.ytdAmount < 0)) {//negative User entered value plus the current amount would go lower than 0
                numberFieldValue = -this.ytdAmount;  //Set the field (transaction) value equal to the amount that would cause the YTD amount to be 0
                let errorMessage = GC_RR_ManualAdjustMinumumFirst +  ' ' + numberFieldValue;
                this.handleDisplayToast( 'Error!', errorMessage, 'error');
            } else if(this.fieldValueValue != 0){//Assign values to Transaction record for apex insert
                let recordTransaction = {
                    RR_Loyalty_Account_ID__c: this.recordId,
                    Source__c: this.source,
                    RR_Transaction_EXT_ID__c: null,
                    RR_CCID__c: this.ccid,
                    RR_Transaction_Reference_Number__c: null,
                    RR_Transaction_Date__c: dateToday,
                    RR_Reward_Transaction_Type__c: 'Manual Adjustment',
                    RR_Reward_Units_Earned__c: numberFieldValue,
                    RR_Processing_Status__c: 'Processed',
                    RR_Processing_Date__c: dateToday,
                    CurrencyIsoCode: this.currency,
                    RR_Adjust_Reason_Category__c: this.fieldCategoryValue,
                    RR_Adjust_Reason__c: this.fieldCommentsValue
                }
        
                let recordAccount = {
                    Id: this.recordId,
                    RR_Year_to_Date_Cat_Rewards_Earned__c: numberFieldValue + this.ytdAmount,
                    RR_Total_Cat_Rewards_Balance__c: numberFieldValue +this.totalAmountField ,
                    RR_Lifetime_Cat_Rewards_Earned__c: numberFieldValue + this.lifetimeAmountField
                }
                this.isLoading = true;
                insertTransactionRecord({recordTransaction: recordTransaction, recordAccount: recordAccount})
                .then(() => {
                    this.isLoading = false;
                    this.handleDisplayToast( 'Success!', 'Success!', 'success');
                    this.dispatchEvent(new CloseActionScreenEvent());
                })
                .catch(error => {
                    this.isLoading = false;
                    this.handleDisplayToast( 'Error!', error, 'error');
                });
            }   else {
                let errorMessage = GC_RR_TransactionErrorZeroValue;
                this.handleDisplayToast( 'Error!', errorMessage, 'error');
            }
        }
    }
    //Toast Message
    handleDisplayToast(title, message, variant){
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message:  message,
                variant: variant,
            }),
        );
    }
}