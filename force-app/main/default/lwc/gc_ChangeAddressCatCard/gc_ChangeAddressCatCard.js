import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import catcard_AutoPay from "@salesforce/label/c.GC_AutoPay_CatCard";
import GP_Change_Address from "@salesforce/label/c.GP_Change_Address";
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import GC_Contracts_Header_AutoPay from "@salesforce/label/c.GC_Contracts_Header_AutoPay";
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
import GP_Phone from "@salesforce/label/c.GP_Phone";
import GC_Address_to_be_affected from "@salesforce/label/c.GC_Address_to_be_affected";
import GP_EquipLocation from "@salesforce/label/c.GP_EquipLocation";
import GP_Business from "@salesforce/label/c.GP_Business";
import GP_Billing from "@salesforce/label/c.GP_Billing";
import Submit_Request from "@salesforce/label/c.Submit_Request";
import GP_Cancel from "@salesforce/label/c.GP_Cancel";
import GC_Request_Change_Address_Catcard from "@salesforce/label/c.GC_Request_Change_Address_Catcard";
import getallAcct from '@salesforce/apex/GC_CA_List_CatCardController.getFullAcctList';
import { refreshApex } from '@salesforce/apex';

import accountNumber from '@salesforce/label/c.GC_CA_Account_Number';
import accName from '@salesforce/label/c.GC_CA_Name';
import accountBalance from '@salesforce/label/c.GC_CA_Account_Balance';
import creditLimit from '@salesforce/label/c.GC_CA_CreditLimit';
import paymentDueDate from '@salesforce/label/c.GC_CA_Payment_Due_Date';
import statementBillTab from '@salesforce/label/c.GC_CA_Statement_Bill';
import invoiceBillTab from '@salesforce/label/c.GC_CA_Invoice_Bill';
import GP_Your_Address_change from "@salesforce/label/c.GP_Your_Address_change";
import GC_CVA_Address_Change_Error from "@salesforce/label/c.GC_CVA_Address_Change_Error";
import init from "@salesforce/apex/GC_ChangeAddressController.init";
import getAccounts from "@salesforce/apex/GC_ChangeAddressController.getAccounts";
//import getContracts from "@salesforce/apex/GC_ChangeAddressController.getContracts";
import changeAddressAccount from "@salesforce/apex/GC_ChangeAddressController.changeAddressAccount";

const columns = [{
    label: accountNumber,
    fieldName: 'accNumber',
    type: "text",
    wrapText: true,
    typeAttributes: {
        label: {
            fieldName: "accNumber"
        },
     value:'cardNumber'
    },
    cellAttributes: {
        alignment: 'left'
    }
},
{
    label: accName,
    fieldName: 'name',
    type: 'text',
    sortable: true,
    cellAttributes: {
        alignment: 'center'
    }
},
{
    label: accountBalance,
    fieldName: 'outAmt',
    type: 'currency',
    sortable: true,
    typeAttributes: {
        currencyCode: {
            fieldName: 'CurrencyIsoCode'
        },
        currencyDisplayAs: "code",
        style: "currency",
        
    },
    cellAttributes: {
        alignment: 'center', 
        
    }
},
{
    label: creditLimit,
    fieldName: 'creditLimit',
    type: 'currency',
    sortable: true,
    typeAttributes: {
        currencyCode: {
            fieldName: 'CurrencyIsoCode'
        },
        currencyDisplayAs: "code"
    } //symbol
    , 
    cellAttributes: {
        alignment: 'center'
    }
},
{
    label: paymentDueDate,
    fieldName: 'paymentDate',
    type: 'date',
    sortable: false,
    wrapText: true,
    initialWidth: 175, //Bug 46431
    typeAttributes: {
        timeZone: "GMT"

    },
    cellAttributes: {
        alignment: 'left'
    }
}
]; 

export default class Gc_ChangeAddressCatCard extends NavigationMixin(LightningElement) {
  @api columnsList = columns;
  @track singleAccount;
  @track accountList=[];
  @track accountName;
  @track accountSelectedId;
  @track isLoaded = true;
  @track accdata;
  @track error;
  @api isBlankDataFound;
  @track isInvoiceTab=false;
  @api activeLink='active';
  @api accStatementBillData; 
  @api  isAccDataEmpty=false; 
  changeAddressModal = false;
  static delegatesFocus = true;
  label = { statementBillTab, invoiceBillTab}
  accountId;
  contactSupportPage = 'contactsupport';
  //Generic DataTable Element
  loadSpinners = true;
  isBlankDataFound = false;
  isSearch=true;
  isPageSizeVisible = true;
  peginationVisibleInDataTable = true;
  hideCheckboxColumn = false;
  perpage = 5;
  rowSelectionForCatCard = "CatCard";
  disablebutton = true;
  disablesubmit = true;
  codeRequired = true;
	phoneRequired = true;
    contactNumber;
    mobileCode;
    isContactNumDisabled = false;
    isContactCodeDisabled = false;

    @track selectedActiveRowIds;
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
        catcard_AutoPay, 
        GP_Change_Address,
        GC_Request_Change_Address_Catcard,
        GP_Phone,
        GP_Your_Address_change,
        GC_CVA_Address_Change_Error, 
         
      }   
      // headercheck= EnrollSubHeader;
    get divClass() {
        return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
     }
     get divClass1() {
        return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
     }
    connectedCallback()
    {
      loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
      loadStyle(this, gC_Ca_Css + "/changeAddress.css");
      //console.log('in callback');
      this.perpage = 5;
      this.handleGetAccounts();
      
    }
    loadStatementData(event){
      this.isInvoiceTab=false;
      this.activeLink="active";
      this.handleSearch(event);
    }
    loadInvoiceData(event){
        console.log("After key event:");
        this.isInvoiceTab=true;
        this.activeLink="InActive";
        this.handleSearch(event);
    }
    handleGetAccounts(){
     // console.log("in get all accounts");
      getallAcct()
      .then(result =>{
          //console.log("result = " + result);
          this.accdata = result;
          this.loadSpinners = true;
          this.loadDatatable();
      })
      .catch(error =>{
          this.errorMsg = error;
      })
    }
    handleInvoiceTab(event){
      if (event.keyCode == 13) {
          this.isInvoiceTab=true;
          this.activeLink="InActive";
          this.handleSearch(event);
      }
    }
    handleSearch(event) {
      //console.log("isInvoice in wire11: " + this.isInvoiceTab);
      this.loadSpinners = false;
      this.template.querySelector("c-gc-_-c-v-a-_-data-table").resetData();
      // refreshApex(this.accdata); 
      this.handleGetStatements();
    }
    loadDatatable() {
      //firing an child method
      this.template.querySelector("c-gc-_-c-v-a-_-data-table").initDataLoad(this.accdata,this.loadSpinners);
    }
    @api
    refresh() {
        //console.log('calling refresh---');
        return refreshApex(this.accdata); 
    }
    getPhoneFlag(event){
      this.contactNumber = event.detail.mobileNumber;
      this.mobileCode = event.detail.mobileCode;
  }
    handleRowSelection(event){
      let selectedRows = event.detail.selectedRowDetails;
      let row= this.rowData;
      let selectedRowIds= selectedRows.map(row => row.id);
      this.selectedActiveRowIds = selectedRows;
      console.log('selectedActiveRowIds--'+this.selectedActiveRowIds);
      if (selectedRowIds.length == 0){
        this.disablebutton = true;
      }else{
        this.disablebutton = false;
      }
      // take action on the selected row
      
    }
    openCAModal(){
      this.changeAddressModal = true;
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
    handleCheckboxChange(event) {
      let checkboxlist = this.template.querySelectorAll('[data-id="checkbox"]');
      var name = event.target.name;
      let len = checkboxlist.length;
      for (let i = 0; i < len; i++){
        if (checkboxlist[i].checked == true){
          this.disablesubmit = false;
          break;
        }else{
          this.disablesubmit = true;
        }
       
      }

      if(event.target.checked){
            this.addressOption.push(name);
        } else{
            this.addressOption = this.addressOption.filter(rowId => rowId !== name);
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
        let sendUpdate = true;
        this.template.querySelectorAll('lightning-input.change-address-form, c-gc-_-c-v-a-_-generic-phone-field').forEach((child)=>{
          if(sendUpdate){
            sendUpdate = child.reportValidity();
            // 28182 Disabled the submit button after one click to avoid multiple case creation
            this.disablesubmit= true;
          }
        });

        if(sendUpdate){
          this.isLoading = true;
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
          console.log('chek address option::>:'+this.addressOption);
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
              // 28182 Code Change starts
              				changeAddressAccount({
                    addressJson : JSON.stringify(address),
                    selectedAccount : JSON.stringify(this.selectedActiveRowIds),
                    accountName :this.selectedActiveRowIds.id
                })
				.then(result => {
					let response = result;
                    console.log('Result of changeAddress : ',{result});
                    window.location.reload();
                    this.showAddressChangeSubmitToast();
				
				}).catch( error => {
					console.log('Error of changeAddress :',{error});
				}).finally(()=>{
					this.changeAddressModal = false;
					this.isLoading = false;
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
            title : this.headerlables.GC_CVA_Address_Change_Error,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
    // 28182 Code Change ends
    navigateToContactSupportPage() {
      this[NavigationMixin.Navigate]({
          type: "comm__namedPage",
          attributes: {
              pageName: this.contactSupportPage
          },
          });
      }
 
}