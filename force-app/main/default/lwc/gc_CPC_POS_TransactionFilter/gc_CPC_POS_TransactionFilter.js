import { LightningElement, api, track } from 'lwc';
/* START: Added for 28912 */
import getTransactionTypePicklistValues from "@salesforce/apex/GC_CPC_POS_TransactionFilterController.getTransactionType";
import getTransactionStatusPicklistValues from "@salesforce/apex/GC_CPC_POS_TransactionFilterController.getTransactionStatus";
import getValuesForPicklists from "@salesforce/apex/GC_CPC_POS_TransactionFilterController.getValuesForPicklist";
import getTransactionDetails from "@salesforce/apex/GC_CPC_POS_TransactionFilterController.getTransactionDetails";
import POS_Filter from "@salesforce/label/c.CPC_POS_Filter";
import POS_QuickFiltersMsg from "@salesforce/label/c.CPC_POS_QuickFiltersMsg";
import POS_ModifyVoidCapture from "@salesforce/label/c.CPC_POS_ModifyVoidCapture";
import POS_Return from "@salesforce/label/c.CPC_POS_Return";
import POS_ExpiringAuthorization from "@salesforce/label/c.CPC_POS_ExpiringAuthorization";
import POS_TransactionType from "@salesforce/label/c.CPC_POS_TransactionType";
import POS_TransactionStatus from "@salesforce/label/c.CPC_POS_TransactionStatus";
import POS_DealerName from "@salesforce/label/c.CPC_POS_DealerName";
import POS_DealerLocations from "@salesforce/label/c.CPC_POS_DealerLocations";
import POS_Reset from "@salesforce/label/c.CPC_POS_Reset";
import POS_Apply from "@salesforce/label/c.CPC_POS_Apply";
import POS_ChooseOptions from "@salesforce/label/c.CPC_POS_ChooseOptions";

import POS_SelectTransactionType from "@salesforce/label/c.CPC_POS_SelectTransactionType";
import POS_SelectTransactionStatus from "@salesforce/label/c.CPC_POS_SelectTransactionStatus";
import POS_All from "@salesforce/label/c.CPC_POS_All";
/* END: Added for 28912 */
/* START: Added for 42185 */
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import POS_DateRangeExceedMessage from "@salesforce/label/c.GC_CPC_Date_Range_Exceed_Message";
import POS_InvalidEndDate from "@salesforce/label/c.GC_CPC_Order_Reporting_Invalid_End_Date";
import POS_SelectBothDates from "@salesforce/label/c.GC_CPC_Order_Reporting_Select_Both_Dates";
import TIME_ZONE from '@salesforce/i18n/timeZone';
import LOCALE from '@salesforce/i18n/locale'
/* END: Added for 42185 */
// const date = new Date();
export default class Gc_CPC_POS_TransactionFilter extends LightningElement {
    labels = {
        /* START: Added under 28912 */
        POS_Filter,
        POS_QuickFiltersMsg,
        POS_ModifyVoidCapture,
        POS_Return,
        POS_ExpiringAuthorization,
        POS_TransactionType,
        POS_TransactionStatus,
        POS_DealerName,
        POS_DealerLocations,
        POS_Reset,
        POS_Apply,
        POS_ChooseOptions,
        POS_SelectTransactionType,
        POS_SelectTransactionStatus,
        POS_All,
        /* END: Added for 28912 */
        /* START: Added for 42185 */
        POS_DateRangeExceedMessage,
        POS_InvalidEndDate,
        POS_SelectBothDates
        /* END: Added for 42185 */
    }
     /* START:  Added for 28912 */
     collapsed = true;
     @track transactionTypeComboboxOptions = [];
     @track transactionStatusComboboxOptions = [];
     @track dealerNameComboboxOptions = [];
     @track dealerLocationsComboboxOptions = [];
     
     @track isFunctionTransactionType = false;
     @track isFunctionTransactionStatus = false;
     @track isFunctionDealerName = false;
     @track isFunctionDealerLocations = false;
     @track selectedDealerNames = [];
     @track selectedDealerLocations = [];
 
     @api showDealerNameInfo = false;
     @api showDealerLocationsInfo = false;
 
     transactionTypevalue = this.labels.POS_All;
     transactionStatusvalue = this.labels.POS_All;
     
     @track showFieldDealerLocation = true;
     @api contactId = '';
     /* END: Added for 28912 */

     /* START: Added for 32616 */
     @track filterStartDate;
     @track filterEndDate;
     @track isDisabled = false;
     @track isTransactionTypeDisabled = false;
     @track isTransactionStatusDisabled = false;
     @track selectedTransactionStatus = [];
     @track selectedTransactionType = [];
     @track showFieldTransactionStatus = true;
     @track showFieldTransactionType = true;
     @track isLastReturn = false;
     @track isApplyDisabled = true;
     @api showTransactionStatusInfo = false;
     @api showTransactionTypeInfo = false;
     quickFilterBtn = 'slds-button slds-button_outline-brand';
     quickFilterBtnSelected = 'slds-button slds-button_brand';
     btnVoid = this.quickFilterBtn;
     btnReturn = this.quickFilterBtn;
     btnExpire = this.quickFilterBtn;
     holdType = [];
     timeSpan = 3000;
     timeEvent;
    /* END: Added for 32616 */

    connectedCallback() {
        this.filterEndDate = new Date().toISOString().substring(0,10);
        this.filterStartDate = this.getDefaultStartDate();
        /* START:  Added for 28912 */
        // console.log('datatableFilter');
        // this.getValuesForPicklist();
        this.getTransactionTypePicklist();
        // this.getTransactionStatusPicklist();
        // this.getTransaction();
        /* END:  Added for 28912 */
    }

    /* START: Added for 28912 */
    /* This is in use to get picklist value from Transaction_Type__c field from POS_Transaction__c object */
    async getTransactionTypePicklist() {
        await getTransactionTypePicklistValues({}).then((result) => {
            /* START: Added for 32616 */
            const newTransactionTypeResult = [];
            for(let i = 0; i < result.length; i++){
            const transactionTypeLabel = result[i].label;
            const transactionTypeValue = result[i].value;
            newTransactionTypeResult.push({newTransactionType: transactionTypeValue, newLabel : transactionTypeLabel});
            } //US 50716 : Added 'newLabel' to get Label of Picklist
            /* This is to handle unique value for Transaction Status picklist */
            const uniqueTransactionType = [...new Map(newTransactionTypeResult.map((m) => [m.newTransactionType, m])).values()];
            /* START: Modified under 49787 */
            this.transactionTypeComboboxOptions.push({id: this.labels.POS_All, label: this.labels.POS_All, checked: true});
            /* END: Modified under 49787 */
            /* This loop to handle value for Transaction Type picklist */
            for (let i = 0; i < uniqueTransactionType.length; i++) {
            if(uniqueTransactionType[i].newTransactionType != undefined){
                this.transactionTypeComboboxOptions.push({id: uniqueTransactionType[i].newTransactionType, label: uniqueTransactionType[i].newLabel, checked: true});
            }
        }
        this.showFieldTransactionType = false;
        this.getTransactionStatusPicklist();
        // this.verifyComboboxSelection();
        // this.template.querySelector('.transactionTypeComboboxOptions').reCount(this.transactionTypeComboboxOptions);
        
            /* END: Added for 32616 */
        }).catch((error) => {
          //console.log("Error in getTransactionTypePicklistValues: ", error);
        }); 
    }

    /* This is in use to get picklist value from Transaction_Status__c field from POS_Transaction__c object */
    async getTransactionStatusPicklist() {
        await getTransactionStatusPicklistValues({}).then((result) => {
            
          /* START: Added for 32616 */;
          const newTransactionStatusResult = [];
          for(var i = 0; i < result.length; i++){
            const transactionStatusValue = result[i].value;
            const transactionStatusLabel = result[i].label;
            newTransactionStatusResult.push({newTransactionStatus: transactionStatusValue, newTransactionStatusLabel: transactionStatusLabel });
          } //US 50716 : Added 'newTransactionStatusLabel' to get Label of TransactionStatus Picklist
          /* This is to handle unique value for Transaction Status picklist */
          const uniqueTransactionStatus = [...new Map(newTransactionStatusResult.map((m) => [m.newTransactionStatus, m])).values()];
          /* START: Modified under 49787 */
          this.transactionStatusComboboxOptions.push({id: this.labels.POS_All, label: this.labels.POS_All, checked: true});
          
          /* END: Modified under 49787 */
          /* This loop to handle value for Transaction Status picklist */
          for (let i = 0; i < uniqueTransactionStatus.length; i++) {
            if(uniqueTransactionStatus[i].newTransactionStatus != undefined){
                this.transactionStatusComboboxOptions.push({id: uniqueTransactionStatus[i].newTransactionStatus, label: uniqueTransactionStatus[i].newTransactionStatusLabel, checked: true});
            }
        }
         this.showFieldTransactionStatus = false;
         this.getValuesForPicklist();
          /* END: Added for 32616 */
        }).catch((error) => {
          //console.log("Error in getTransactionStatusPicklistValues: ", error);
        }); 
    }

    /* This is in use to get Dealer Name picklist value POS_Dealer_Locations__c >> Dealer_Locations__c object */
    async getValuesForPicklist() {
        // console.log('[#] contactId: ' + this.contactId);
        await getValuesForPicklists({
            contactid : this.contactId
        }).then((result) => {
            const newDealerNameResult = [];
            const newDealerLocationResult = [];
             /* This loop to handle empty value for Dealer_Name__c and Dealer_Code__c */
            //  newDealerNameResult.push({newDealerName: 'All' });
             for(var i = 0; i < result.length; i++){
                
                if(result[i].Dealer_Name__c != undefined){
                    const dealerNameValue = result[i].Dealer_Name__c;
                    newDealerNameResult.push({newDealerName: dealerNameValue });
                }else{
                    const dealerNameValue = '';
                    newDealerNameResult.push({newDealerName: dealerNameValue });
                }
            }

            /* This loop to handle empty value for Dealer_Location_Name__c and Dealer_Location_Code__c */
            // newDealerLocationResult.push({newDealerLocation: 'All' });
            for(let i = 0; i < result.length; i++){
                const resultId = result[i].Id;
                // New change
                /*if (result[i].Dealer_Location_Code__c != '') {
                    const dealerLocationValue = result[i].Dealer_Location_Code__c;
                    newDealerLocationResult.push({newDealerLocation: dealerLocationValue });
                }*/

                // Exis
                if(result[i].Dealer_Location_Name__c == undefined && result[i].Dealer_Location_Code__c != ''){
                    
                    const dealerLocationValue = result[i].Dealer_Location_Code__c;
                    newDealerLocationResult.push({id: resultId , newDealerLocation: dealerLocationValue});
                }
                else if(result[i].Dealer_Location_Name__c != '' && result[i].Dealer_Location_Code__c == undefined){
                    const dealerLocationValue = result[i].Dealer_Location_Name__c;
                    newDealerLocationResult.push({id: resultId , newDealerLocation: dealerLocationValue});
                }else if(result[i].Dealer_Location_Name__c != undefined && result[i].Dealer_Location_Code__c != undefined){
                    const dealerLocationValue = result[i].Dealer_Location_Name__c + ' - ' + result[i].Dealer_Location_Code__c;
                    newDealerLocationResult.push({id: resultId , newDealerLocation: dealerLocationValue});
                }else{
                    const dealerLocationValue = '';
                    newDealerLocationResult.push({id: resultId , newDealerLocation: dealerLocationValue});
                }
            }

            /* This is to handle unique value for Dealer Name and Dealer Locations picklist */
            // const uniqueDealerName = [...new Map(result.map((m) => [m.Dealer_Name__c, m])).values()];
            const uniqueDealerName = [...new Map(newDealerNameResult.map((m) => [m.newDealerName, m])).values()];
            // const uniqueDealerLocation = [...new Map(newDealerLocationResult.map((m) => [m.newDealerLocation,m])).values()]; //commented out for now, will remove this line later 
            /* START: Modified under 49787 */
            this.dealerNameComboboxOptions.push({id: this.labels.POS_All, label: this.labels.POS_All, checked: true});
            /* END: Modified under 49787 */
            /* This loop to handle value for Dealer Name picklist */
            for (let i = 0; i < uniqueDealerName.length; i++) {
                if(uniqueDealerName[i].newDealerName != undefined){
                    this.dealerNameComboboxOptions.push({id: uniqueDealerName[i].newDealerName, label: uniqueDealerName[i].newDealerName, checked: true});
                }
             }
             /* START: Modified under 49787 */
             this.dealerLocationsComboboxOptions.push({id: this.labels.POS_All, label: this.labels.POS_All, checked: true});
             /* END: Modified under 49787 */
             /* This loop to handle value for Dealer Locations picklist */
             for (let i = 0; i < newDealerLocationResult.length; i++) {
                if(newDealerLocationResult[i].newDealerLocation != undefined){
                    this.dealerLocationsComboboxOptions.push({id: newDealerLocationResult[i].id, label: newDealerLocationResult[i].newDealerLocation, checked: true});
                    // this.dealerLocationsComboboxOptions.push({id: uniqueDealerLocation[i].newDealerLocation, label: uniqueDealerLocation[i].newDealerLocation, checked: true});
                }
             }

             this.showFieldDealerLocation = false;
             this.timeEvent = setTimeout(() => {
                this.verifyComboboxSelection();
                this.getTransaction();
              }, this.timeSpan);
            //  this.handleReset();
            //  this.template.querySelector('.dealerNameCombobox').reCount(this.dealerNameComboboxOptions);
            //  this.template.querySelector('.dealerLocationsCombobox').reCount(this.dealerLocationsComboboxOptions);
        }).catch((error) => {
          //console.log("Error in getValuesForPicklists: ", error);
        }); 
    }

    /* This is to handle Filter accordian */
    handleFilterToggleSection() {
        const expandleSection = this.template.querySelector('.slds-section');
        var className = String(expandleSection.className);

        if (className.includes('slds-is-open')) {
            expandleSection.className = 'slds-section';
            this.collapsed = false;
            //Kevin change to not collapse filter 42188
            // expandleSection.className = 'slds-section slds-is-open';
            // this.collapsed = true;
        } else {
            expandleSection.className = 'slds-section slds-is-open';
            this.collapsed = true;
        }
    }

    /* START: Added for 32616 */
    /* This is to handle Transaction Type event */
    handleTransactionTypeInputSelected(event){
        if(this.isFunctionTransactionType == false){
            this.isFunctionTransactionType = event.detail;
        }else{
            this.isFunctionTransactionType = true;
        }

        // this.template.querySelector('.transactionTypeCombobox').hideResults();
        this.template.querySelector('.transactionStatusCombobox').hideResults();
        this.template.querySelector('.dealerNameCombobox').hideResults();
        this.template.querySelector('.dealerLocationsCombobox').hideResults();
    }
    handleSelectedTransactionType(event) {
        this.isFunctionTransactionType = true;
        this.selectedTransactionType = event.detail;
        /* This is to Set value of 'Transaction Type' Combobox */
        for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
            let ID = this.transactionTypeComboboxOptions[i].id;
            if(this.selectedTransactionType.includes(ID)){
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        /* START: Modified under 49787 */
        this.reCountSelectedComboboxChild();
        this.verifyComboboxSelection();
        /* END: Modified under 49787 */
    }

     /* This is to handle Transaction Status event */
     handleTransactionStatusInputSelected(event){
        if(this.isFunctionTransactionStatus == false){
            this.isFunctionTransactionStatus = event.detail;
        }else{
            this.isFunctionTransactionStatus = true;
        }

        this.template.querySelector('.transactionTypeCombobox').hideResults();
        // this.template.querySelector('.transactionStatusCombobox').hideResults();
        this.template.querySelector('.dealerNameCombobox').hideResults();
        this.template.querySelector('.dealerLocationsCombobox').hideResults();

    }
    handleSelectedTransactionStatus(event) {
        this.isFunctionTransactionStatus = true;
        this.selectedTransactionStatus = event.detail;

        /* This is to Set value of 'Transaction State' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let ID = this.transactionStatusComboboxOptions[i].id;
            if(this.selectedTransactionStatus.includes(ID)){
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        this.verifyComboboxSelection();
    }
    /* END: Added for 32616 */

    /* This is to handle Dealer Name event */
    handleDealerNameInputSelected(event){
        if(this.isFunctionDealerName == false){
            this.isFunctionDealerName = event.detail;
        }else{
            this.isFunctionDealerName = false;
        }

        this.template.querySelector('.transactionTypeCombobox').hideResults();
        this.template.querySelector('.transactionStatusCombobox').hideResults();
        // this.template.querySelector('.dealerNameCombobox').hideResults();
        this.template.querySelector('.dealerLocationsCombobox').hideResults();
    }
    handleSelectedDealerName(event) {
        this.isFunctionDealerName = true;
        this.selectedDealerNames = event.detail;
        
        /* This is to Set value of 'Dealer Name' Combobox */
        for(let i = 0; i < this.dealerNameComboboxOptions.length; i++) {
            let ID = this.dealerNameComboboxOptions[i].id;
            if(this.selectedDealerNames.includes(ID)){
                this.dealerNameComboboxOptions[i] ={
                    'id': this.dealerNameComboboxOptions[i].id,
                    'label': this.dealerNameComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.dealerNameComboboxOptions[i] ={
                    'id': this.dealerNameComboboxOptions[i].id,
                    'label': this.dealerNameComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        this.verifyComboboxSelection();
    }

    /* This is to handle Dealer Locations event */
    handleDealerLocationsInputSelected(event){
        if(this.isFunctionDealerLocations == false){
            this.isFunctionDealerLocations = event.detail;
        }else{
            this.isFunctionDealerLocations = true;
        }

        this.template.querySelector('.transactionTypeCombobox').hideResults();
        this.template.querySelector('.transactionStatusCombobox').hideResults();
        this.template.querySelector('.dealerNameCombobox').hideResults();
    }
    handleSelectedDealerLocations(event) {
        this.isFunctionDealerLocations = true;
        this.selectedDealerLocations = event.detail;
        
        /* This is to Set value of 'Dealer Location' Combobox */
        for(let i = 0; i < this.dealerLocationsComboboxOptions.length; i++) {
            let ID = this.dealerLocationsComboboxOptions[i].id;
            if(this.selectedDealerLocations.includes(ID)){
                this.dealerLocationsComboboxOptions[i] ={
                    'id': this.dealerLocationsComboboxOptions[i].id,
                    'label': this.dealerLocationsComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.dealerLocationsComboboxOptions[i] ={
                    'id': this.dealerLocationsComboboxOptions[i].id,
                    'label': this.dealerLocationsComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        this.verifyComboboxSelection();
    }

    /* This is to handle Transaction Type change event */
    handleTransactionTypeChange(event){
        this.transactionTypevalue = event.detail.value;
    }

    updateStatusToVoid(){
        /* START: Added for 32616 */
        this.btnVoid = this.quickFilterBtnSelected;
        this.btnReturn = this.quickFilterBtn;
        this.btnExpire = this.quickFilterBtn;
        this.isTransactionTypeDisabled = false;
        this.isTransactionStatusDisabled = true;

        // this.handleFilterToggleSection();
        this.closeComboboxResult();
        
        /* check if last is 'Return' quick filter was selected */
        if(this.isLastReturn){
            /* This is to Set value of 'Transaction Type' Combobox */
            for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': true
                }
            }
            this.template.querySelector('.transactionTypeCombobox').setCustomCombobox();
            this.isLastReturn = false;
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let ID = this.transactionStatusComboboxOptions[i].id;
            if(ID == 'Open Auth' || ID == 'Approved'){
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        // this.verifyComboboxSelection();
        this.handleFilter();

        /* END: Added for 32616 */
    }

    updateTypeToReturn(){
        /* START: Added for 32616 */
        this.btnVoid = this.quickFilterBtn;
        this.btnReturn = this.quickFilterBtnSelected;
        this.btnExpire = this.quickFilterBtn;
        this.isTransactionTypeDisabled = true;
        this.isTransactionStatusDisabled = true;
        
        // this.handleFilterToggleSection();
        this.closeComboboxResult();
        
        /* This is to Set value of 'Transaction Type' Combobox */
        for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
            let ID = this.transactionTypeComboboxOptions[i].id;
            if(ID == 'Sale' || ID == 'Financing Offer'){
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': false
                }
            }
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let ID = this.transactionStatusComboboxOptions[i].id;
            if(ID == 'Approved'){
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        this.isLastReturn = true;
        // this.verifyComboboxSelection();
        this.handleFilter();

        /* END: Added for 32616 */
    }

    updateStatusToExpire(){
        /* START: Added for 32616 */
        this.btnVoid = this.quickFilterBtn;
        this.btnReturn = this.quickFilterBtn;
        this.btnExpire = this.quickFilterBtnSelected;
        this.isTransactionTypeDisabled = false;
        this.isTransactionStatusDisabled = true;
        
        // this.handleFilterToggleSection();
        this.closeComboboxResult();

        /* check if last is 'Return' quick filter was selected */
        if(this.isLastReturn == true){
            /* This is to Set value of 'Transaction Type' Combobox */
            for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': true
                }
            }
            this.template.querySelector('.transactionTypeCombobox').setCustomCombobox();
            this.isLastReturn = false;
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let ID = this.transactionStatusComboboxOptions[i].id;
            if(ID == 'Open Auth'){
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': true
                }
            }else{
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': false
                }
            }
        }

        // this.verifyComboboxSelection();
        this.handleFilter();

        /* END: Added for 32616 */
    }

    /* This is to handle Transaction Status change event */
    handleTransactionStatusChange(event){
        this.transactionStatusvalue = event.detail.value;
    }

    /* This is to handle Start Date change event */
    handleFilterStartDate(event){
        this.filterStartDate = event.target.value;
    }

    /* This is to handle End Date change event */
    handleFilterEndDate(event){
        this.filterEndDate = event.target.value;
    }

    handleFilter(){
        this.verifyComboboxSelection();
        this.closeComboboxResult();
        /* START: Added for 42185 */
        let startDate = new Date(this.filterStartDate);
        let enddate = new Date(this.filterEndDate);
        let dateDiff = (enddate.getTime()-startDate.getTime())/1000;
        dateDiff = dateDiff/(60*60*24)+1;

        if(this.filterStartDate == null || this.filterEndDate == null){
            this.showToastMessage(this.labels.POS_SelectBothDates,'{0}','error','dismissable');
        }
        else if(this.filterEndDate < this.filterStartDate){
            this.showToastMessage(this.labels.POS_InvalidEndDate,'{0}','error','dismissable');
        }
        else if(dateDiff > 90){
            this.showToastMessage(this.labels.POS_DateRangeExceedMessage,'{0}','error','dismissable');
        }
        else{
            this.getTransaction();
        }
        /* END: Added for 42185 */
    }
    
    /* This is to get Transaction Details */
    async getTransaction(){
        let paramType = [];
        let paramStatus = [];
        let paramDealerName = [];
        let paramDealerLocation = [];

        /* This is to Set value of 'Transaction Type' Combobox */
        for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
            let CHECKED = this.transactionTypeComboboxOptions[i].checked;
            let ID = this.transactionTypeComboboxOptions[i].id;
            if(CHECKED === true){
                paramType.push(ID);
            }
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let CHECKED = this.transactionStatusComboboxOptions[i].checked;
            let ID = this.transactionStatusComboboxOptions[i].id;
            if(CHECKED === true){
                paramStatus.push(ID);
            }
        }
        
        /* This is to Set value of 'Dealer Name' Combobox */
        for(let i = 0; i < this.dealerNameComboboxOptions.length; i++) {
            let CHECKED = this.dealerNameComboboxOptions[i].checked;
            let ID = this.dealerNameComboboxOptions[i].id;
            if(CHECKED === true){
                paramDealerName.push(ID);
            }
        }
        
        /* This is to Set value of 'Dealer Location' Combobox */
        for(let i = 0; i < this.dealerLocationsComboboxOptions.length; i++) {
            let CHECKED = this.dealerLocationsComboboxOptions[i].checked;
            let ID = this.dealerLocationsComboboxOptions[i].id;
            if(CHECKED === true){
                paramDealerLocation.push(ID);
            }
        }

        this.loadSpinners = true;
        
        await getTransactionDetails({
            type: JSON.parse(JSON.stringify(paramType)),
            status: JSON.parse(JSON.stringify(paramStatus)),
            dealerNames: JSON.parse(JSON.stringify(paramDealerName)),
            dealerLocations: JSON.parse(JSON.stringify(paramDealerLocation)),
            startDate: this.filterStartDate,
            endDate: this.filterEndDate
        }).then((data) => {
            this.loadSpinners = true;
            let tempdata= JSON.parse(JSON.stringify(data));
            tempdata.forEach(trxdata=>{
                let corpAccountNumber = trxdata?.Account__r?.AccountNumber;
                let trxAccountNumber = trxdata?.Transacting_Account_Number__c;
                if(corpAccountNumber == null || corpAccountNumber == undefined) {
                    corpAccountNumber = '';
                }else if (corpAccountNumber.length >= 4) {
                    corpAccountNumber = ' - '+corpAccountNumber.substring(corpAccountNumber.length - 4);
                }else{
                    corpAccountNumber = ' - '+corpAccountNumber;
                }
                if (trxAccountNumber == null || trxAccountNumber == undefined) {
                    trxAccountNumber = '';
                } else if (trxAccountNumber.length >= 4) {
                    trxAccountNumber = ' - ' + trxAccountNumber.substring(trxAccountNumber.length - 4);
                }else{
                    trxAccountNumber = ' - ' + trxAccountNumber;
                }
              //  trxdata['corpAccountName'] = trxdata.Account__r?.Name + corpAccountNumber;
              // Start US 43294
                if(trxdata.Account__r?.Name == null || trxdata.Account__r?.Name == undefined){ 
                    trxdata['corpAccountName'] = '';
                }else{
                    trxdata['corpAccountName'] = trxdata.Account__r?.Name + corpAccountNumber;
                }
                if(trxdata.Transacting_Account_Name__c == null || trxdata.Transacting_Account_Name__c == undefined){
                    trxdata.Transacting_Account_Name__c = '';
                }

                //End US 43294
                trxdata['indivAccountName'] = trxdata.Transacting_Account_Name__c + trxAccountNumber;
                trxdata['financingOfferName'] = trxdata?.Financing_offer__r?.Name;
                trxdata['createdByName'] = trxdata?.CreatedBy?.Name;
                trxdata['posTransactionNumber'] = trxdata.Name; // This line will show POS Transaction Deatil number in datatable
                trxdata['posTransactionDate'] = this.convertDateToUserTimeZone(trxdata.Transaction_Date__c).replace(',', '');

                trxdata['tenderAmountFormatted'] = trxdata?.CurrencyIsoCode + ' ' + trxdata?.Tender_Amount__c.toLocaleString(undefined, {
                    minimumFractionDigits: 2,
                    maximumFractionDigits: 2
                }); // Clay 64723 and 68586
                // formattedDate = this.convertUtcToFormatted(trxdata.Transaction_Date__c);
                // trxdata['posTransactionNumber'] = trxdata.POS_Transaction_Number__r.Name; Commented this line to show POS Transaction Detils at the place of POS Transaction
            })
            
            this.transactionDetails = tempdata;
            this.template.querySelector("c-gc_-c-p-c-_-p-o-s-_-transaction-filter-table").setTransactionDetails(tempdata, true);
        }).catch((error) => {
            this.template.querySelector("c-gc_-c-p-c-_-p-o-s-_-transaction-filter-table").setTransactionDetails([], true);
            this.loadSpinners = true;
            this.transactionDetails = [];
        })
    }

    convertDateToUserTimeZone(utcTimestamp) {
        const date = new Date(utcTimestamp);
        return new Intl.DateTimeFormat(LOCALE, {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit',
            hour12: true, // Use 12-hour format with AM/PM
            timeZone: TIME_ZONE // Convert to user's timezone

        }).format(date).replace(/\s?(am|a\.m\.|a\.m|\bam\b)/gi, ' AM')  // Normalize all "am" variations
        .replace(/\s?(pm|p\.m\.|p\.m|\bpm\b)/gi, ' PM');
    }
    /* This to handle reset filter */
    handleReset(){
        /* START: Added for 32616 */
        this.btnVoid = this.quickFilterBtn;
        this.btnReturn = this.quickFilterBtn;
        this.btnExpire = this.quickFilterBtn;
        this.isTransactionTypeDisabled = false;
        this.isTransactionStatusDisabled = false;
        /* END: Added for 32616 */
        this.transactionTypevalue = this.labels.POS_All;
        this.transactionStatusvalue = this.labels.POS_All;
        /* START: Added for 42185 */
        this.filterStartDate = this.getDefaultStartDate();
        this.filterEndDate = new Date().toISOString().substring(0, 10);
        /* END: Added for 42185 */
        // this.template.querySelectorAll('.startDate').forEach(element => {element.value = this.getDefaultStartDate();});
        // this.template.querySelectorAll('.endDate').forEach(element => {element.value = new Date().toISOString().substring(0, 10)});
        /* START: Added for 32616 */

        /* This is to Set value of 'Transaction Type' Combobox */
        for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
            this.transactionTypeComboboxOptions[i] ={
                'id': this.transactionTypeComboboxOptions[i].id,
                'label': this.transactionTypeComboboxOptions[i].label,
                'checked': true
            }
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            this.transactionStatusComboboxOptions[i] ={
                'id': this.transactionStatusComboboxOptions[i].id,
                'label': this.transactionStatusComboboxOptions[i].label,
                'checked': true
            }
        }
        
        /* This is to Set value of 'Dealer Name' Combobox */
        for(let i = 0; i < this.dealerNameComboboxOptions.length; i++) {
            this.dealerNameComboboxOptions[i] ={
                'id': this.dealerNameComboboxOptions[i].id,
                'label': this.dealerNameComboboxOptions[i].label,
                'checked': true
            }
        }
        
        /* This is to Set value of 'Dealer Location' Combobox */
        for(let i = 0; i < this.dealerLocationsComboboxOptions.length; i++) {
            this.dealerLocationsComboboxOptions[i] ={
                'id': this.dealerLocationsComboboxOptions[i].id,
                'label': this.dealerLocationsComboboxOptions[i].label,
                'checked': true
            }
        }

        this.verifyComboboxSelection();
        this.setCustomComboboxSelection();

        /* END: Added for 32616 */
        this.handleFilter();
    }
    /* END: Added for 28912 */

    /* START: Added for 32616 */
    /* This is to verify combobox selection */
    verifyComboboxSelection(){

        let checkTransactionType = 0;
        let checkTransactionStatus = 0;
        let checkDealerName = 0;
        let checkDealerLocations = 0;

        /* This is to Set value of 'Transaction Type' Combobox */
        for(let i = 0; i < this.transactionTypeComboboxOptions.length; i++) {
            let CHECKED = this.transactionTypeComboboxOptions[i].checked;
            if(CHECKED === true){
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': true
                }
                checkTransactionType = checkTransactionType+1;
            }else{
                this.transactionTypeComboboxOptions[i] ={
                    'id': this.transactionTypeComboboxOptions[i].id,
                    'label': this.transactionTypeComboboxOptions[i].label,
                    'checked': false
                }
            }
        }

        /* This is to Set value of 'Transaction Status' Combobox */
        for(let i = 0; i < this.transactionStatusComboboxOptions.length; i++) {
            let CHECKED = this.transactionStatusComboboxOptions[i].checked;
            if(CHECKED === true){
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': true
                }
                checkTransactionStatus = checkTransactionStatus+1;
            }else{
                this.transactionStatusComboboxOptions[i] ={
                    'id': this.transactionStatusComboboxOptions[i].id,
                    'label': this.transactionStatusComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        
        /* This is to Set value of 'Dealer Name' Combobox */
        for(let i = 0; i < this.dealerNameComboboxOptions.length; i++) {
            let CHECKED = this.dealerNameComboboxOptions[i].checked;
            if(CHECKED === true){
                this.dealerNameComboboxOptions[i] ={
                    'id': this.dealerNameComboboxOptions[i].id,
                    'label': this.dealerNameComboboxOptions[i].label,
                    'checked': true
                }
                checkDealerName = checkDealerName+1;
            }else{
                this.dealerNameComboboxOptions[i] ={
                    'id': this.dealerNameComboboxOptions[i].id,
                    'label': this.dealerNameComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        
        /* This is to Set value of 'Dealer Location' Combobox */
        for(let i = 0; i < this.dealerLocationsComboboxOptions.length; i++) {
            let CHECKED = this.dealerLocationsComboboxOptions[i].checked;
            if(CHECKED === true){
                this.dealerLocationsComboboxOptions[i] ={
                    'id': this.dealerLocationsComboboxOptions[i].id,
                    'label': this.dealerLocationsComboboxOptions[i].label,
                    'checked': true
                }
                checkDealerLocations = checkDealerLocations+1;
            }else{
                this.dealerLocationsComboboxOptions[i] ={
                    'id': this.dealerLocationsComboboxOptions[i].id,
                    'label': this.dealerLocationsComboboxOptions[i].label,
                    'checked': false
                }
            }
        }
        
        if(checkTransactionType != 0 && checkTransactionStatus != 0 && checkDealerName != 0 && checkDealerLocations != 0){
            this.isApplyDisabled = false;
        }else{
            this.isApplyDisabled = true;
        }

        this.reCountSelectedCombobox();
    }

    /* This is to handle hide result if click on drop down options */
    closeComboboxResult(){
        this.template.querySelector('.transactionTypeCombobox').hideResults();
        this.template.querySelector('.transactionStatusCombobox').hideResults();
        this.template.querySelector('.dealerNameCombobox').hideResults();
        this.template.querySelector('.dealerLocationsCombobox').hideResults();
    }

    /* This is to reset combobox selection */
    setCustomComboboxSelection(){
        this.template.querySelector('.transactionTypeCombobox').setCustomCombobox();
        this.template.querySelector('.transactionStatusCombobox').setCustomCombobox();
        this.template.querySelector('.dealerNameCombobox').setCustomCombobox();
        this.template.querySelector('.dealerLocationsCombobox').setCustomCombobox();
        
        this.reCountSelectedCombobox();
    }

    /* This is to re-count combobox selected value */
    reCountSelectedCombobox(){
        this.template.querySelector('.transactionTypeCombobox').reCount(this.transactionTypeComboboxOptions);
        this.template.querySelector('.transactionStatusCombobox').reCount(this.transactionStatusComboboxOptions);
        this.template.querySelector('.dealerNameCombobox').reCount(this.dealerNameComboboxOptions);
        this.template.querySelector('.dealerLocationsCombobox').reCount(this.dealerLocationsComboboxOptions);
        // this.getTransaction();
    }

    /* This is to re-count combobox selected value */
    reCountSelectedComboboxChild(){
        this.template.querySelector('.transactionTypeCombobox').reCountChild();
        this.template.querySelector('.transactionStatusCombobox').reCountChild();
        this.template.querySelector('.dealerNameCombobox').reCountChild();
        this.template.querySelector('.dealerLocationsCombobox').reCountChild();
        // this.getTransaction();
    }

    /* END: Added for 32616 */

    getDefaultStartDate(){
        let startDate = new Date();
        startDate.setDate(startDate.getDate() - 6);
        return startDate.toISOString().substring(0, 10)
    }
    
    /* START: Added under 45078 */
    /* This is to handle POS Action event to reload data in datatable */
    handleReloadData(event){
        this.template.querySelector("c-gc_-c-p-c-_-p-o-s-_-transaction-filter-table").setTransactionDetails([], true);
        if(event.detail.flag == 'true'){
            this.getTransaction();
        }
    }
    /* END: Added under 45078 */

    /* START: Added for 42185 */
    showToastMessage(title, message, variant, mode) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: mode
        });
        this.dispatchEvent(evt);
    }
    /* END: Added for 42185 */
}