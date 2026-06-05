import { LightningElement, api, wire} from 'lwc';
import DMA_TITLE from '@salesforce/label/c.GC_Delete_My_Account_Title';
import DMA_INFO from '@salesforce/label/c.GC_Delete_My_Account_Information';
import DMA_YES_DELETE from '@salesforce/label/c.GC_Delete_My_Account_Yes_Delete';
import DMA_NO_CANCEL from '@salesforce/label/c.GC_Delete_My_Account_No_Cancel';
import DMA_NOTE from '@salesforce/label/c.GC_Delete_My_Account_Note';

import { updateRecord } from "lightning/uiRecordApi";
import USER_ID from '@salesforce/schema/User.Id';
import USER_REQUESTED_DELETE_DATE_FIELD from '@salesforce/schema/User.GC_Requested_Delete_MyAccount_Date__c';
import getLogoutUrl from '@salesforce/apex/GC_DeleteMyAccountController.getLogoutUrl';

export default class GC_DeleteMyAccount extends LightningElement {
    @wire(getLogoutUrl) gcLogoutUrl;
    @api UserData;
    isLoaded = false;
    currentDate = new Date().toISOString();

    label={
        DMA_TITLE,
        DMA_INFO,
        DMA_YES_DELETE,
        DMA_NO_CANCEL,
        DMA_NOTE,
    }
    cancelRequest(event){
        eval("$A.get('e.force:refreshView').fire();");
    }
    handleDeleteMyAccount(event){
        this.isLoaded = true;
        const fields = {};

        fields[USER_ID.fieldApiName] = this.UserData;
        fields[USER_REQUESTED_DELETE_DATE_FIELD.fieldApiName] = this.currentDate;

        const recordInput = {
            fields: fields
          };
          
          updateRecord(recordInput).then((record) => {
            this.isLoaded = false;
            this.handleLogout();
          });
    }
    handleLogout(){
        window.open(this.gcLogoutUrl.data,"_self");
    }
}