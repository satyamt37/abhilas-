import { api, LightningElement,track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import EnglishText from '@salesforce/label/c.GC_OCA_CA_EnglishTab';
import FrenchText from '@salesforce/label/c.GC_OCA_CA_CaFrench';

export default class CP_CA_List_CatCard extends NavigationMixin(LightningElement) {
    static delegatesFocus = true;    
    @api activeLink='active';
    @track isEnglishVersion=false;
    @track isFrenchVersion=false;
;     @track loadSpinners = false;
    data = [];
	@track accdata;
   // columnsList = columns; 
    @api isSearch=false;
    @track isFrenchTabClicked=false;

    EngText = EnglishText;
    FreText = FrenchText; 
get divClass() {
    return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
 }
 get divClass1() {
    return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
 }
 
connectedCallback() {
    this.isEnglishVersion=true;
  //console.log("in connected call back111 :");
  //loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
  //refreshApex(this.accdata); 
//this.handleGetTexts();
}
loadEnglishVersion(event){
   // console.log("After key event:");
     this.isEnglishTabClicked = true;
    this.isEnglishVersion=true;
    this.isFrenchVersion = false;
    this.activeLink="active";

    let paramData = {isEnglishTabClicked:this.isEnglishTabClicked};//JSON.parse({Name:this.Name, City:this.City});
    let ev = new CustomEvent('childmethod', 
                          {detail : paramData}
                         );
     this.dispatchEvent(ev);                
   // this.handleSearch(event);
}
loadFrenchVersion(event){
     this.isEnglishVersion=false;
    this.isFrenchVersion = true;
    this.activeLink="InActive";
    this.handleGetTexts();
    
}
handleDisplayText(event){
    if (event.keyCode == 13) {
        this.isEnglishVersion=false;
        this.isFrenchVersion = true;
        this.activeLink="active";
       // this.handleSearch(event);
    }
}
handleEnglishTab(event){
    if (event.keyCode == 13) {
        this.isEnglishVersion=true;
        this.activeLink="InActive";
      //  this.handleSearch(event);
      this.handleGetTexts(event);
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
    //console.log("isInvoice in wire11: " + this.isInvoiceTab);
    this.loadSpinners = false;
  // this.template.querySelector("c-gc-_-c-a-_-data-table-generic").resetData();
  // refreshApex(this.accdata); 
 //  this.handleGetStatements();
}

handleGetTexts(event){
    this.isFrenchTabClicked = true;
    let paramData = {isFrenchTabClicked:this.isFrenchTabClicked};//JSON.parse({Name:this.Name, City:this.City});
    let ev = new CustomEvent('childmethod', 
                          {detail : paramData}
                         );
     this.dispatchEvent(ev);  
   /** getStatement({invoicetab: this.isInvoiceTab})
    .then(result =>{
        console.log("in method calling: " + this.isInvoiceTab);
        console.log("in method calling " + result);
        this.accdata = result;
        this.loadSpinners = true;
        this.loadDatatable();
    })
    .catch(error =>{
        this.errorMsg = error;
    })*/ 
}


@api
refresh() {
    //console.log('calling refresh---');
    return refreshApex(this.accdata); 
}

loadDatatable() {
    //firing an child method
   // this.template.querySelector("c-gc-_-c-a-_-data-table-generic").initDataLoad(this.accdata,this.loadSpinners);
  }


}