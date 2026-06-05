import { LightningElement, api} from 'lwc';
import CorpAccount from "@salesforce/label/c.GC_POS_CorpAccount";
import SubAccount from "@salesforce/label/c.GC_POS_SubAccount";
import Address from "@salesforce/label/c.GC_POS_Address";
import AccountStatus from "@salesforce/label/c.GC_POS_AccountStatus";
import CreditLimit from "@salesforce/label/c.GC_POS_CreditLimit";
import CreditAvail from "@salesforce/label/c.GC_POS_CreditAvail";
/* START : Added under 49538 */
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCreditAvailable from "@salesforce/apex/GC_CPC_SearchController.getCreditAvailable";
import POS_UnexpectedErrorRefreshPage from "@salesforce/label/c.gc_CPC_POS_UnexpectedErrorRefreshPage";
import gc_CPC_POS_CreditAmountError from "@salesforce/label/c.gc_CPC_POS_CreditAmountError";
/* END : Added under 49538 */
export default class Gc_CPC_POS_AccountInfo extends LightningElement {
    labels = {
        CorpAccount,
        SubAccount,
        Address,
        AccountStatus,
        CreditLimit,
        CreditAvail,
        /* START : Added under 49538 */
        POS_UnexpectedErrorRefreshPage,
        /* END : Added under 49538 */
        gc_CPC_POS_CreditAmountError
    };

    corpAcc = '';
    subAcc = '';
    address = '';
    creditlimit = '';
    creditavail = '';
    accountstatus = '';
    /* START : Added under 49538 */
    corpAccNum = '';
    corpAccCurrCode = '';
    /* END : Added under 49538 */
    // Start US 47296
    subAccAvailable = false;
    statusAvailable = false;
    // end US 47296
    isCreditAvailable = false;
    @api
    reload(details) {
       //console.log('details>>' + JSON.stringify(details));
        if (details != undefined) {   
            if (details.corpAcc != undefined) {
                this.corpAcc = details.corpAcc;
                /* START: Added under 49538 */
                this.corpAccNum = details.corpAccNum;
                this.corpAccCurrCode = details.corpAccCurrCode;
                if(this.corpAccNum != ""){
                    this.creditAvailable();
                }else{
                    this.creditavail = '';
                }
                /* END: Added under 49538 */
            }
            if (details.subAcc != undefined && details.subAcc != '') {
                this.subAcc = details.subAcc;
                this.subAccAvailable = true; //US 47296
            }
            else{ //US 47296
                this.subAcc = '';
                this.subAccAvailable = false; 
            }
            if (details.address != undefined) {
                this.address = details.address; 
            }
            if (details.creditlimit != undefined) {
                this.creditlimit = details.creditlimit;
            }
            /* Commenting out under 49538...
            if (details.creditavail != undefined) {
                this.creditavail = details.creditavail;
            }*/
            if (details.accountstatus != undefined && details.accountstatus != '') {
                this.accountstatus = details.accountstatus;
                this.statusAvailable = true; //US 47296
            }
            else{ //US 47296
                this.accountstatus = '';
                this.statusAvailable = false; 
            }
        }
    }

    /* START : Added under 49538 */
    /* This is to get the Credit Available from TSYS api */
    creditAvailable(){
        this.isLoading = true;
        getCreditAvailable({corpAccNum: this.corpAccNum}).then((result) => {
            //console.log('getCreditAvailable Result', result);
            const creditAvailable = result.creditAvailable;
            if(creditAvailable === null || creditAvailable === undefined){
                this.creditavail = '--';
                this.showToastMessage(this.labels.gc_CPC_POS_CreditAmountError,'{0}','error','dismissable');
                this.isCreditAvailable = false;
                this.isLoading = false;
            } else{
                this.creditavail = creditAvailable;
                this.isCreditAvailable = true;
                this.isLoading = false;
            }
            this.sendEnablePOSTransactionsEvent(result.enablePOSTransactions, result.blockCodeMessageLabel);
        }).catch((error) => {
            this.creditavail = '--';
            this.showToastMessage(this.labels.gc_CPC_POS_CreditAmountError,'{0}','error','dismissable');
            this.isCreditAvailable = false;
            this.isLoading = false;
            //console.log(error);
        });
    }

    // US 31814 Start
    sendEnablePOSTransactionsEvent(enablePOSTransactions, blockCodeMessageLabel){
        const enablePOSTransactionsEvent = new CustomEvent('enablepostransactionsevent', {
            detail: {
                enablePOSTransactions,
                blockCodeMessageLabel
            }
        });
       this.dispatchEvent(enablePOSTransactionsEvent);
    }
    // US 31814 End
    
    showToastMessage(title, message, variant, mode) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: mode
        });
        this.dispatchEvent(evt);
    }
    /* END: Added for 49538 */

    /* START: Added for 43293 */
    /**
     * Updated the data recived from TSYS call and to display the data in screen
     * @param {*} details, recived from gc_CPC_POS_TransactionsTab parent component
     */
    @api
    getDataFromSDS(details){
        this.corpAcc = details.corpAcc;
        this.subAcc = details.subAcc;
        this.address = details.address;
        this.creditlimit = details.creditlimit;

        const creditAvailable = details.creditavail;
        if(creditAvailable === null || creditAvailable === undefined){
            this.creditavail = '--';
            this.showToastMessage(this.labels.gc_CPC_POS_CreditAmountError,'{0}','error','dismissable');
            this.isCreditAvailable = false;
        } else{
            this.creditavail = creditAvailable;
            this.isCreditAvailable = true;
        }
        
        this.corpAccNum = details.corpAccNum;
        this.corpAccCurrCode = details.accCurrCode;
    }
    /* END: Added for 43293 */
}