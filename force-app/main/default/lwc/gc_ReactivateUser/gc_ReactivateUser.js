import {LightningElement, track, api, wire} from 'lwc';
import RMA_TITLE from '@salesforce/label/c.GC_Reactivate_User_Title';
import RMA_TEXT1 from '@salesforce/label/c.GC_Reactivate_User_Text1';
import RMA_TEXT2 from '@salesforce/label/c.GC_Reactivate_User_Text2';
import RMA_TEXT3 from '@salesforce/label/c.GC_Reactivate_User_Text3';
import RMA_BTN_YES from '@salesforce/label/c.GC_Reactivate_User_Button_Yes';
import RMA_BTN_NO from '@salesforce/label/c.GC_Reactivate_User_Button_No';

import User_OBJECT from '@salesforce/schema/Contact';
import { updateRecord, getRecord, getFieldValue } from "lightning/uiRecordApi";
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import USER_ID from '@salesforce/schema/User.Id';
import USER_Name from '@salesforce/schema/User.Name';
import USER_REQUESTED_DELETE_DATE_FIELD from '@salesforce/schema/User.GC_Requested_Delete_MyAccount_Date__c';
import DELETE_DAYS from '@salesforce/schema/User.GC_Delete_Account_Days_Difference__c';
import getLogoutUrl from '@salesforce/apex/GC_DeleteMyAccountController.getLogoutUrl';
import Id from '@salesforce/user/Id';

import { NavigationMixin } from 'lightning/navigation';
import UserRoleId from '@salesforce/schema/User.UserRoleId';

const fields = [USER_REQUESTED_DELETE_DATE_FIELD];

export default class Gc_ReactivateUser extends NavigationMixin(LightningElement) {
  @api recordId; 
  @wire(getLogoutUrl) gcLogoutUrl;
  @api UserData = Id;
  currentDate = new Date().toISOString();
  
   @wire(getRecord, { recordId: Id, fields:[DELETE_DAYS]})
   user;
  
   get daysLeft() {
    return getFieldValue(this.user.data,DELETE_DAYS);
  }

  Date
  label={
      RMA_TITLE,
      RMA_TEXT1,
      RMA_TEXT2,
      RMA_TEXT3,
      RMA_BTN_YES,
      RMA_BTN_NO,
  }


  handleReactivateMyAccount(event){
    const fields = {};
    fields[USER_ID.fieldApiName] = this.UserData;
        fields[USER_REQUESTED_DELETE_DATE_FIELD.fieldApiName] = null;
        
      const recordInput = {
        fields: fields
      };
      
      updateRecord(recordInput).then((record) => {
       
      });

     this.refreshView();

}


refreshView(event){
    location.reload();
  return false;
}

cancelRequest(event){
    window.open(this.gcLogoutUrl.data,"_self");
}



}