import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import GC_Contracts_Header_AutoPay from "@salesforce/label/c.GC_Contracts_Header_AutoPay";
import GP_Change_Address from "@salesforce/label/c.GP_Change_Address";
import GC_Autopay_AccountName from "@salesforce/label/c.GC_Autopay_AccountName";
import cp_Contract from "@salesforce/label/c.cp_Contract";
import Assets from "@salesforce/label/c.Assets";
import GC_Payment_Due_Date from "@salesforce/label/c.GC_Payment_Due_Date";
import GC_Commencement_Date from "@salesforce/label/c.GC_Commencement_Date";
import GP_Active_Contracts from "@salesforce/label/c.GP_Active_Contracts";
import GP_Inactive_Contracts from "@salesforce/label/c.GP_Inactive_Contracts";
import GC_Needtodo from "@salesforce/label/c.GC_Needtodo";
import GP_ContactUS from "@salesforce/label/c.GP_ContactUS";
import GP_Term_in_Months from "@salesforce/label/c.GP_Term_in_Months";
import GC_Request_Change_Address from "@salesforce/label/c.GC_Request_Change_Address";
import GC_Street_Address_1 from "@salesforce/label/c.GC_Street_Address_1";
import GC_Street_Address_2 from "@salesforce/label/c.GC_Street_Address_2";
import GP_City from "@salesforce/label/c.GP_City";
import State from "@salesforce/label/c.State";
import GP_Zip from "@salesforce/label/c.GP_Zip";
import GC_Code from "@salesforce/label/c.GC_Code";
import GC_Address_to_be_affected from "@salesforce/label/c.GC_Address_to_be_affected";
import GP_EquipLocation from "@salesforce/label/c.GP_EquipLocation";
import GP_Business from "@salesforce/label/c.GP_Business";
import GP_Billing from "@salesforce/label/c.GP_Billing";
import Submit_Request from "@salesforce/label/c.Submit_Request";
import GP_Cancel from "@salesforce/label/c.GP_Cancel";
import GP_Phone from "@salesforce/label/c.GP_Phone";
import GP_Your_Address_change from "@salesforce/label/c.GP_Your_Address_change";
import Address_Type_Required from "@salesforce/label/c.Address_Type_Required";
import GC_AutoPay_Duplicate_PrimaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_PrimaryMessage";
import GC_AutoPay_Duplicate_SecondaryMessage from "@salesforce/label/c.GC_AutoPay_Duplicate_SecondaryMessage";
import init from "@salesforce/apex/GC_ChangeAddressController.init";
import getAccounts from "@salesforce/apex/GC_ChangeAddressController.getAccounts";
import changeAddress from "@salesforce/apex/GC_ChangeAddressController.changeAddress";
import findExistingCaseForContract from "@salesforce/apex/GC_ChangeAddressController.findExistingCaseForContract";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
const CHANGE_ADDRESS_CASE_SUBJECT = 'Customer Portal Address Change';
let columns = [
    {label: cp_Contract, fieldName: 'Name', type: 'text', sortable: true, cellAttributes: {class: 'slds-columnwidth'}},
    {label: Assets, fieldName: 'Active_Assets__c', type: 'number', sortable: false, cellAttributes: {class: 'slds-columnwidth'}},
    {label: GC_Payment_Due_Date, fieldName: 'dueDateField', type: 'date', wrapText: true, sortable: false, cellAttributes: {class: 'slds-columnwidth'}},
    {label: GC_Commencement_Date, fieldName: 'Commencement_Date__c', type: 'date', wrapText: true, sortable: true, cellAttributes: {class: 'slds-columnwidth'}},
    {label: GP_Term_in_Months, fieldName: 'Term__c', type: 'number', sortable: false,},
]

export default class Gc_ChangeAddressContract extends NavigationMixin(LightningElement) {
    @api columnsList = columns;
    @track singleAccount;
    @track accountList=[];
    @track accountName;
    @track accountSelectedId;
    @track isLoaded = true;

    @api defaultcountry = '';

    inactiveContractList = [];
    activeContractList = [];
    disablebutton = true;
    disablesubmit = true;
    codeRequired = true;
	phoneRequired = true;
    contactNumber;
    mobileCode;
    isContactNumDisabled = false;
    isContactCodeDisabled = false;
    @track error;
    @api isBlankDataFound;
    changeAddressModal = false;
    accountId;
    contactSupportPage = 'contactsupport';
    //Generic DataTable Element
    loadSpinners = true;
    isBlankDataFound = false;
    isSearch=true;
    isPageSizeVisible = true;
    peginationVisibleInDataTable = true;
    hideCheckboxColumn = false;
    perpageActiveContracts = 5;
    perpageInactiveContracts = 5;
    rowSelectionForActiveContracts = "ActiveContracts";
    rowSelectionForInactiveContracts = "InactiveContracts";

    @track selectedActiveRowIds;
    @track selectedActiveContracts;
    @track selectedInActiveRowIds;
    @track selectedInActiveContracts;
    @track addressOption = [];
    
    headerlables = {
        GC_Contracts_Header_AutoPay, 
        GP_Change_Address, 
        GC_Autopay_AccountName, 
        GP_Active_Contracts, 
        GP_Inactive_Contracts,
        GC_Needtodo,
        GP_ContactUS,
        GC_Request_Change_Address,
        GC_Street_Address_1,
        GC_Street_Address_2,
        GP_City,
        State,
        GP_Zip,
        GC_Code,
        GC_Address_to_be_affected,
        GP_EquipLocation,
        GP_Business,
        GP_Billing,
        Submit_Request,
        GP_Cancel,
        GP_Phone,
        GP_Your_Address_change,
        Address_Type_Required,
        GC_AutoPay_Duplicate_PrimaryMessage,
        GC_AutoPay_Duplicate_SecondaryMessage
      }
    connectedCallback()
    {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + "/changeAddress.css");

        //loadStyle(this, gC_Cva_Css + "/gcCvaFormFieldStyles.css");
        getAccounts().then((result)=>{
            if(result !=null && result !== undefined && result !=''){
                if (result.length != 1) {
                    this.singleAccount = false;
                }
                else {
                    this.singleAccount = true;
                }
                this.accountList = result;

                if(result.length < 1){
                    return; 
                }   
                this.accountName = result[0].Account__r.Name;
                this.accountSelectedId = result[0].Account__c;
                this.accountId = result[0].Account__c;
                this.perpageActiveContracts=5;
                this.perpageInactiveContracts=5; 
                this.getActiveInactiveContracts();
            }  
            }); 
    }
    getActiveInactiveContracts(){
        init({accId : this.accountSelectedId}).then((result) => {
            let country = result.country;
            let dueDateField = country == 'US' ? 'Next_Due_Date__c' : 'Oldest_Reportable_Open_Billable_Date__c';
            let updatedColumns = [];
	        this.columnsList.forEach((column)=>{
	                if(column.label==GC_Payment_Due_Date){
		                column.fieldName = dueDateField;
	                    }
	                updatedColumns.push(column);
                    });
            this.columnsList = updatedColumns;
                if(result!=undefined && result!=null){ 
                    this.activeContractList = result.activeContracts;
                    this.perpageActiveContracts=5;
                    this.inactiveContractList = result.inactiveContracts;
                    this.perpageInactiveContracts=5; 
                    this.reloadDataTableGeneric(this.headerlables.GP_Active_Contracts, this.activeContractList);
                    this.reloadDataTableGeneric(this.headerlables.GP_Inactive_Contracts, this.inactiveContractList);
                    this.error = undefined; 
                }
                else if (error) {
                    this.error = result.error;
                }
            })
    } 
    reloadDataTableGeneric(title, data) {
        const dataTableGeneric = this.template.querySelector('[data-title="' + title + '"]');
        dataTableGeneric.resetData();
        dataTableGeneric.initDataLoad(data, true);
    }
    onSelectAccount(event){
        var selection = event.target.value;
        this.accountSelectedId = selection;
        let acclen = this.accountList.length;
        for (let i = 0; i < acclen; i++){
            if(this.accountList[i].Account__c == this.accountSelectedId){
                this.accountName = this.accountList[i].Account__r.Name;
            }
        }
        this.getActiveInactiveContracts();     
    }
    handleRowSelectionActive(event){
        let selectedRows = event.detail.selectedRowDetails;
        let selectedRowIds= selectedRows.map(row => row.Id);
        this.selectedActiveRowIds = selectedRows;
        this.selectedActiveContracts = selectedRows.map(row => row.Name);
        if ((this.selectedInActiveRowIds=='undefined' || this.selectedInActiveRowIds==null || this.selectedInActiveRowIds.length == 0)  && this.selectedActiveRowIds.length == 0){
          this.disablebutton = true;
        }else{
          this.disablebutton = false;
        }
        // take action on the selected row
    }
    handleRowSelectionInactive(event){
        let selectedRows = event.detail.selectedRowDetails;
        let row= this.rowData;
        let selectedRowIds= selectedRows.map(row => row.Id);
        this.selectedInActiveRowIds = selectedRows;
        this.selectedInActiveContracts = selectedRows.map(row => row.Name);
        //if (selectedRowIds.length == 0){
        if ((this.selectedActiveRowIds=='undefined' || this.selectedActiveRowIds==null || this.selectedActiveRowIds.length == 0)  && this.selectedInActiveRowIds.length == 0){
        this.disablebutton = true;
        }else{
          this.disablebutton = false;
        }
        
        // take action on the selected row
    }
    getPhoneFlag(event){
        this.contactNumber = event.detail.mobileNumber;
        this.mobileCode = event.detail.mobileCode;
    }
    navigateToContactSupportPage() {
    this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
            pageName: this.contactSupportPage
        },
        });
    }
    handleCheckboxChange(event) {
        let checkboxlist = this.template.querySelectorAll('[data-id="checkbox"]');
        let len = checkboxlist.length;
        var name = event.target.name;
        console.log('chek name ::>:'+name);
        for (let i = 0; i < len; i++){
          if (checkboxlist[i].checked == true){
            this.disablesubmit = false;
            break;
          }else{
            this.disablesubmit = true;
          }
        } 
        if(event.target.checked){
            console.log('checkeLL');
            this.addressOption.push(name);
            console.log('option::>:'+JSON.stringify(this.addressOption));
        } else{
            this.addressOption = this.addressOption.filter(rowId => rowId !== name);
            console.log('address option::>:'+JSON.stringify(this.addressOption));
        }
      }
      isInputValid() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.inputfield');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }
      SaveChangeAddress(){
        if(this.isInputValid()) {
			let Description = "";
			let sendUpdate = true;
			this.template.querySelectorAll('lightning-input.change-address-form, c-gc-_-c-v-a-_-generic-phone-field').forEach((child)=>{
				if(sendUpdate){
					sendUpdate = child.reportValidity();
				}
			});

			if(sendUpdate){
				this.isLoaded = false;
				let addressLine1Change, addressLine2Change, cityChange, stateChange, zipCodeChange;
				const fieldArray = this.template.querySelectorAll(".change-address-form");
				fieldArray.forEach(getFieldValues);
				function getFieldValues(item , index){
					if(item.name == "addressLine1Change") {
						addressLine1Change = String(item.value);
					}else if(item.name == "addressLine2Change") {
						addressLine2Change = String(item.value);
					} else if(item.name == "cityChange") {
						cityChange = String(item.value);
					} else if(item.name == "stateChange") {
						stateChange = String(item.value);
					} else if(item.name == "zipCodeChange") {
						zipCodeChange = String(item.value);
					}
				}
                let address = {
                    addressOption : this.addressOption,
                    street1 : addressLine1Change,
                    street2 : addressLine2Change,
                    city : cityChange,
                    state : stateChange,
                    postalCode : zipCodeChange,
                    code : this.mobileCode,
                    phone : this.contactNumber
                };
                console.log('Address JSON---->',address);
                console.log('selected contract---->',this.selectedActiveRowIds);
				changeAddress({
                    allContracts : false,
                    addressJson : JSON.stringify(address),
                    activeContracts : this.selectedActiveRowIds,
                    inactiveContracts : this.selectedInActiveRowIds
                })
				.then(result => {
					let response = result;
                    console.log('Result of changeAddress : ',{result});
                    this.isLoaded = true;
                    this.showAddressChangeSubmitToast();
                    window.location.reload();
				
				}).catch( error => {
					console.log('Error of changeAddress :',{error});
				}).finally(()=>{
					this.changeAddressModal = false;
					this.isLoaded = true;
				}) 
			}
		}
        
      }
      showAddressChangeSubmitToast(){
        const event = new ShowToastEvent({
            title : this.headerlables.GP_Your_Address_change,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }
    showAddressChangeErrorToast(){
        const event = new ShowToastEvent({
            title : this.headerlables.Address_Type_Required,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
      openCAModal(){
          this.selectedActiveContracts = this.selectedActiveContracts || [];
          this.selectedInActiveContracts = this.selectedInActiveContracts || [];
          let combinedContractList = this.selectedActiveContracts.concat(this.selectedInActiveContracts);
        findExistingCaseForContract({
                    contractNames : combinedContractList,
                    caseSubject : CHANGE_ADDRESS_CASE_SUBJECT
                })
				.then(result => {
					let response = result;
                    if(response!=true){this.changeAddressModal = true;}
                    else{
                        this.showCaseExistErrorToast();
                    }
				
				}).catch( error => {
					console.log('Error of changeAddress :',{error});
				})

    }
    showCaseExistErrorToast(){
        const event = new ShowToastEvent({
            title :this.headerlables.GC_AutoPay_Duplicate_PrimaryMessage,
            message :this.headerlables.GC_AutoPay_Duplicate_SecondaryMessage,
            mode : 'pester',
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
    hideChangeAddressModal(){
        this.changeAddressModal = false;
    }
    handleLabel(event){
        const inputVal = event.target.value;
        const inputId = event.target.dataset.id;
        if (inputId == "forminput") {
          if (!inputVal || inputVal==='' || inputVal === 'undefined') {
              event.target.classList.add("addressInfo");
              event.target.classList.add("required-data");
          } else {
              event.target.classList.remove("addressInfo");
              event.target.classList.remove("required-data");
          }
      }
      if (inputId == "optionalinput") {
        if (!inputVal || inputVal==='' || inputVal === 'undefined') {
          event.target.classList.add("addressInfo");
        } else {
          event.target.classList.remove("addressInfo");
        }
      }   
  }
}