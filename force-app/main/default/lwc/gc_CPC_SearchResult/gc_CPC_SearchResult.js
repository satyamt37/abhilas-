import { api, LightningElement} from 'lwc';

import gc_CPC_POS_Cat_Credit_Account_Name from "@salesforce/label/c.gc_CPC_POS_Cat_Credit_Account_Name";
import gc_CPC_POS_Cat_Credit_Account_Number from "@salesforce/label/c.gc_CPC_POS_Cat_Credit_Account_Number";
import gc_CPC_POS_Cat_Credit_Account_Balance from "@salesforce/label/c.gc_CPC_POS_Cat_Credit_Account_Balance";
import gc_CPC_POS_Cat_Card_Individual_Account from "@salesforce/label/c.gc_CPC_POS_Cat_Card_Individual_Account";
import gc_CPC_POS_Cat_Card_Corporate_Account from "@salesforce/label/c.gc_CPC_POS_Cat_Card_Corporate_Account";
import gc_CPC_POS_Cat_Card_Sub_Account from "@salesforce/label/c.gc_CPC_POS_Cat_Card_Sub_Account";
import gc_CPC_POS_Cat_Card_Address from "@salesforce/label/c.gc_CPC_POS_Cat_Card_Address";


export default class Gc_CPC_SearchResult extends LightningElement {
    @api result;
    @api variant;

    searchPOSLabels = {
        gc_CPC_POS_Cat_Credit_Account_Name,
        gc_CPC_POS_Cat_Credit_Account_Number,
        gc_CPC_POS_Cat_Credit_Account_Balance,
        gc_CPC_POS_Cat_Card_Individual_Account,
        gc_CPC_POS_Cat_Card_Corporate_Account,
        gc_CPC_POS_Cat_Card_Sub_Account,
        gc_CPC_POS_Cat_Card_Address
    };

    handleClick() {
        const event = new CustomEvent('resultclick', { detail: this.result});
        this.dispatchEvent(event);
    }

    get withSubAccount() {
        // console.log('[SB] variant: ', this.variant);
        return this.variant === 'WithSubAccount' ? true : false;
    }

    get hasSubAccount() {
        return (
            this.result.SubAccountName != null &&
            this.result.SubAccountName != undefined &&
            this.result.SubAccountName != ''
        ) ? true : false;
    }
}