import { LightningElement, api,track} from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import CANCEL from "@salesforce/label/c.gc_CPC_CancelLabel";
import RETURN from "@salesforce/label/c.GC_CPC_Return_Button";

import ORDER_LABEL from '@salesforce/label/c.GC_CPC_Order_Label';
import ORDER_NUMBER from '@salesforce/label/c.GC_CPC_Order_Number';
import ORDER_TOTAL from '@salesforce/label/c.GC_CPC_Order_Total';
import TRANSACTING_ACCT_NAME from '@salesforce/label/c.GC_CPC_Transacting_Acct_Name';

import ORDER_RETURN_LABEL from '@salesforce/label/c.GC_CPC_Order_Return';
import RETURN_TOTAL from '@salesforce/label/c.GC_CPC_Return_Total';
import RETURN_CONFIRM_MSG from '@salesforce/label/c.GC_CPC_Return_Confirm_Msg';

import ORDER_TOTAL_ZERO_MSG from '@salesforce/label/c.GC_CPC_Order_Total_Zero_Msg';
import RETURN_FAILED_MSG_TITLE from '@salesforce/label/c.GC_CPC_Return_Failed_Msg_Title';
import RETURN_FAILED_MSG_BODY from '@salesforce/label/c.GC_CPC_Return_Failed_Msg_Body';
import RETURN_SUCCESS_MSG_TITLE from '@salesforce/label/c.GC_CPC_Return_Success_Msg_Title';
import RETURN_SUCCESS_MSG_BODY from '@salesforce/label/c.GC_CPC_Return_Success_Msg_Body';

import returnTransactions from '@salesforce/apex/GC_CPC_TransactionsController.returnTransactions';

const ORDER_RETURN = ORDER_RETURN_LABEL.toUpperCase();

export default class Gc_CPC_TransactionsReturnModal extends LightningElement {
    // Labels
    modalLabels = {
        ORDER_TOTAL,
        ORDER_NUMBER,
        TRANSACTING_ACCT_NAME,
        ORDER_RETURN,
        RETURN_TOTAL,
        RETURN_CONFIRM_MSG,
        CANCEL,
        RETURN
    };

    // APIs
    @api transactionsData = [];

    // Fields
    accountName = '';
    orderId = '';
    orderNumber = '';
    orderTotal = '';
    returnTotal = '';
    spentAmount = 0;

    //spinner
     @track isspinner=false;

    connectedCallback() {
        if (this.transactionsData) {
            const currencyFormatter = new Intl.NumberFormat(
                this.userPortalLocale,
                {
                    style: 'currency',
                    currency: this.transactionsData[0].CurrencyIsoCode,
                    currencyDisplay: "code",
                }
            );
            this.accountName = this.transactionsData[0].CPC_Transacting_Account_Name__c;
            const posOrder = this.transactionsData[0].CPC_Prepaid_Credit_POS_Order__r;
            if (posOrder != undefined) {
                this.orderId = posOrder.Id;
                this.orderNumber = posOrder.Name;
                this.spentAmount = posOrder.CPC_POS_Order_Spent_Amount__c;
                this.orderTotal = currencyFormatter.format(this.spentAmount);
                this.returnTotal = currencyFormatter.format(-1 * this.spentAmount);
            }
        }
    }

    cancelReturn() {
        const evt = new CustomEvent("cancelreturn", {});
        this.dispatchEvent(evt);
    }
   

    returnOrder() {
        //console.log("[SB] returnOrder spentAmount = ", this.spentAmount);
        this.isspinner=true;
        if (this.spentAmount == 0) {
            this.showToastMessage(
                RETURN_FAILED_MSG_TITLE,
                ORDER_TOTAL_ZERO_MSG,
                'error'
            );
            this.cancelReturn();  // Confirmation Modal needs to be closed regardless
        } else {
            returnTransactions({
                orderId : this.orderId
            }).then((result) => {
                //console.log("[SB] Return Successful");
                this.showToastMessage(
                    RETURN_SUCCESS_MSG_TITLE,
                    ORDER_LABEL + ' ' + this.orderNumber + ' ' + RETURN_SUCCESS_MSG_BODY,
                    'success'
                );
                // Need to reload the main transaction table to avoid duplicate returns
                const evt = new CustomEvent("reloadtransactions", {});
                this.dispatchEvent(evt);
            }).catch((error) => {
                //console.log("[SB] Return Failed: ", error);
                this.showToastMessage(
                    RETURN_FAILED_MSG_TITLE,
                    ORDER_LABEL + ' ' + this.orderNumber + ' ' + RETURN_FAILED_MSG_BODY,
                    'error'
                );
                this.cancelReturn();  // Confirmation Modal needs to be closed regardless
            }); 
        }
    }

    showToastMessage(title, message, variant){
        const msg = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(msg);
    }
}