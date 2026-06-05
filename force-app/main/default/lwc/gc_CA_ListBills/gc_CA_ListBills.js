import { api, LightningElement,track, wire } from 'lwc';
import statementBillTab from '@salesforce/label/c.GC_CA_Statement_Bill';
import invoiceBillTab from '@salesforce/label/c.GC_CA_Invoice_Bill';
import getStatement from '@salesforce/apex/GC_CA_List_CatCardController.getAcctList';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin } from 'lightning/navigation';
import accountNumber from '@salesforce/label/c.GC_CA_Account_Number';
import accName from '@salesforce/label/c.GC_CA_Name';
import accountBalance from '@salesforce/label/c.GC_CA_Account_Balance';
import creditLimit from '@salesforce/label/c.GC_CA_CreditLimit';
import paymentDueDate from '@salesforce/label/c.GC_CA_Payment_Due_Date';
import payNowBtn from '@salesforce/label/c.GC_CA_Pay_Now';

import getLoginUserPortalCountry from '@salesforce/apex/GC_CA_List_CatCardController.getLoginUserPortalCountry';
 
const columns = [{
    label: accountNumber,
    fieldName: 'accNumber',
    //  type: 'formula',
    sortable: true,
    type: "button",
    wrapText: true,
    typeAttributes: {
        label: {
            fieldName: "accNumber"
        },
     variant: 'base',
     disabled:false,
     value:'cardNumber',
     class: 'buttAccNumber'
    },
    cellAttributes: {
        alignment: 'left',
        class:'table-column-class'
    }
},
{
    label: accName,
    fieldName: 'name',
    type: 'text',
    sortable: true,
    cellAttributes: {
        alignment: 'center',
        class:'table-column-class'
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
        class:'table-column-class'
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
        alignment: 'center',
        class:'table-column-class'
    }
},
{
    label: paymentDueDate,
    fieldName: 'paymentDate',
    type: 'date',
    sortable: false,
    // wrapText: true,
    typeAttributes: {
        timeZone: "GMT"

    },
    cellAttributes: {
        alignment: 'left',
        class:'table-column-class'
    }
},
{
    label: '',
    type: "button",
    typeAttributes: {
        label: payNowBtn,
        name: "payNowBtn",
        title: payNowBtn,
        disabled: false,
        value: 'payNowBtn',
        iconPosition: 'center',
        position: 'center',
        variant: "brand",

        class: 'buttonNewClass pay-now slds-button'
            
        
    },
    cellAttributes: {
        alignment: 'center'
    }
}
]; 
export default class CP_CA_List_CatCard extends NavigationMixin(LightningElement) {
    static delegatesFocus = true;
    label = { statementBillTab, invoiceBillTab}
    
    @api activeLink='active';
    @track isInvoiceTab=false;
    @api accStatementBillData; 
    @api  isAccDataEmpty=false; 
    @track loadSpinners = false;
    data = [];
	@track accdata;
    columnsList = columns; 
    @api isSearch=false;
    //Kevin change 47948
    @track cmp_visibility=false;
    @track disableData=false;

get divClass() {
    return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
 }
 get divClass1() {
    return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
 }
 
connectedCallback() {

  //console.log("in connected call back111 :");
  //refreshApex(this.accdata); 
  this.handleGetStatements();
  this.getLoginUserDetails();
  
  
}
loadStatementData(event){
    this.isInvoiceTab=false;
    this.activeLink="active";
    this.handleSearch(event);
}
loadInvoiceData(event){
    //console.log("After key event:");
    this.isInvoiceTab=true;
    this.activeLink="InActive";
    this.handleSearch(event);
}
handleStatementTab(event){
    if (event.keyCode == 13) {
        this.isInvoiceTab=false;
        this.activeLink="active";
        this.handleSearch(event);
    }
}
handleInvoiceTab(event){
    if (event.keyCode == 13) {
        this.isInvoiceTab=true;
        this.activeLink="InActive";
        this.handleSearch(event);
    }
}

/** @wire(getStatement, {invoicetab: '$isInvoiceTab'})
    wiredAccounts({ error, data }) {
        console.log("isInvoice77: " + this.isInvoiceTab);
        console.log("isInvoice88: " + data);
        if (data) {
            console.log("check data: " + JSON.stringify(data));
            this.accdata = data;
            this.loadSpinners = true;
            this.loadDatatable();
            
        } else if (error) {
            console.log('>>>>>>Error in getAccountInvoice>>>:' + error);
            this.accdata = undefined;
            this.loadSpinners = true;
        }
    }*/

handleSearch(event) {
   // console.log("isInvoice in wire11: " + this.isInvoiceTab);
    this.loadSpinners = false;
   this.template.querySelector("c-gc-_-c-a-_-data-table-generic").resetData();
  // refreshApex(this.accdata); 
   this.handleGetStatements();
}

handleGetStatements(){
    getStatement({invoicetab: this.isInvoiceTab})
    .then(result =>{      
        this.accdata = result;
        this.loadSpinners = true;
        this.loadDatatable();
    })
    .catch(error =>{
        this.errorMsg = error;
    })
}


@api
refresh() {
    //console.log('calling refresh---');
    return refreshApex(this.accdata); 
}

loadDatatable() {
    //firing an child method
    this.template.querySelector("c-gc-_-c-a-_-data-table-generic").initDataLoad(this.accdata,this.loadSpinners);
  }
    /* START: under story 25088 */
  getLoginUserDetails()
  {
     getLoginUserPortalCountry({})
          .then((result)=>{
            this.cmp_visibility=true;
                if(result== true)
                {
                    this.disableData=true;
                    this.slicedColumns = this.columnsList.slice(0,-1);

                }
                else{
                    this.disableData=false;
                }
  
          })
  }
  /* END: under story 25088 */
  

}