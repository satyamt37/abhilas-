import {
    LightningElement,
    track,
    api
} from 'lwc';
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.GC_CA_Per_Page';
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';
import { loadStyle } from "lightning/platformResourceLoader";
//81624
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import gC_CA_CSSTable from "@salesforce/resourceUrl/gC_CA_CSSTable";

import {
    NavigationMixin
} from 'lightning/navigation';


export default class Gc_CC_DataTableClientSideLwc extends NavigationMixin(LightningElement) {
    label = {
        viewLbl,
        perPageLbl,
        noDataAvailable
    };
    @track accdata;
    @track prev = "<";
	@api isInvoice;
	 data = [];
	@api accdata;
    @api emptymessage = false;
    @api page = 1;//36989 updated from @track to @api to api as it will be populated by parent component
    @api perpage = 5;
    @api defaultPage = 5;
    @track pages = [];
    set_size = 5;
    @track sortBy;
    @track sortDirection;
    @api loadSpinners = false;
    @track trackSpin = false;
    @api columnList;
    @track columns = this.columnList;
    @track totalpages;
    @track cardSummaryLabel='GC_CA_CCASummary';
    @track makePaymentLabel='GC_CA_MakePayment';
    @api isSearch;
    @track searchText='';
    @track filteredRecords;
    @track cardSummaryPage='gc-ca-ccasummary';
    @track makePaymentPage='gc-ca-makepayment';
    @track allData;
    @api search=search_label;
    @api isBigHeaderRequired;
    isBigHeaderRequired=false;
    @api isPageSizeVisible;
    isPageSizeVisible=true;
    @api isPeginationVisible;
    isPeginationVisible=true;

    @api hideCheckboxColumn;
    hideCheckboxColumn=true
    @api forWhichRowSelection;
    selectedRowsInTable;
    @api isMobileNumSet // isMobileNumSet is only for  gc_CA_ManagePaymentMandatesEnrolledContracts LWC 
  // columns = columns;
    //loadSpinners = true;
    selection = [];
    @api enableRowNumber=false; // to enable row number

    @api doConvertItintoArray = false; //Level3 this is added for Transaction model pop up only, used for segments

    @api showTitle;
    @api mainTitle;

    @api useCustomEmptyMessage = false;
    @api customEmptyMessageLabel;
    @api useCustomDataTypes = false;
    @api skipGutters = false;
    /* START: Added for 33639 */
    @api isfiltercomp = false;
    /* END: Added for 33639 */
    renderedCallback() { 
        this.renderButtons();
    }
    renderButtons = () => {
        this.template.querySelectorAll('button').forEach((but) => {
             but.className = this.page === parseInt(but.dataset.id, 10) ? 'slds-button slds-button_brand1' : 'slds-button slds-button_neutral';
        });
    }

    get pagesList() {
        let mid = Math.floor(this.set_size / 2) + 1;
        if (this.page > mid) {
            this.totalpages=this.pages.slice(this.page - mid, this.page + mid - 1); // added this to solve pagination number issue-7629
            return this.pages.slice(this.page - mid, this.page + mid - 1);
        }
        this.totalpages = this.pages.slice(0, this.set_size);
       // console.log('this.totalpages>>: '+this.totalpages);
        return this.totalpages;
    }


    connectedCallback() {
        //loadStyle(this, gc_ca_Css + '/CatCard.css');
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_CA_CSSTable);
        //console.log("isInvoice 11: " + this.isInvoice);
        //console.log("isInvoice 22: " + this.accdata);
        //console.log("isInvoice 22: " + this.columns);
        this.columns = this.columnList;
        if(this.accdata) {

            //START It is only used for Transction Model Pop up Level3 added on 25 NOV 2021 
            if(this.doConvertItintoArray){
                var tempArr =[]; 
                tempArr.push(this.accdata); 
                this.accdata =  tempArr;
             //   console.log("this.accdata");
             //   console.log(this.accdata);
            }
             //END It is only used for Transction Model Pop up Level3 added on 25 NOV 2021

            this.data = this.accdata;
            this.allData=this.accdata;
            this.setPages(this.data);
            this.trackSpin = this.loadSpinners;
            //for pagination

            if (this.accdata.length == 0) {
                this.emptymessage = true;
            }else{
                this.emptymessage = false;
            }
            //console.log('isAccDataEmpty: ' + this.pagesList);
            this.pagesList;
        }
    
       
    }

    //public method
    @api applySortData(fieldName, sortDirection) {
        this.sortBy = fieldName;
        this.sortDirection = sortDirection;
        if (fieldName != undefined && sortDirection != undefined) {
            this.sortData(fieldName, sortDirection);
        }
    }

  //public method
  @api initDataLoad(passedData,dataLoaded) {
    
    this.accdata = passedData;
    this.loadSpinners = dataLoaded;
    this.columns = this.columnList;
    //console.log("in init data : " + this.accdata);
    this.connectedCallback();
   
  }

  //public method
  @api resetData() {
    //console.log("in reset data 22: " + this.accdata);
    this.accdata = [];
    this.data = [];
    this.loadSpinners = false;
    this.emptymessage = false;
    this.trackSpin = false;
    this.pages = [];
    this.page = 1;
    //console.log("in reset data : " + this.accdata);
   
  }

    pageData = () => {
        //36989 sends the page number to the parent component
        const event = new CustomEvent('notify', {detail:{'message':'currentPageNumber', page:this.page}});
        this.dispatchEvent(event);
        //36989 ends
        let page = this.page;
        let perpage = this.perpage;
        let startIndex = (page * perpage) - perpage;
        let endIndex = (page * perpage);
        return this.data.slice(startIndex, endIndex);
    }

    setPages = (data) => {
        let numberOfPages = Math.ceil(data.length / this.perpage);
        for (let index = 1; index <= numberOfPages; index++) {
            this.pages.push(index);
        }
    }

    get hasPrev() {
        return this.page > 1;
    }

    get hasNext() {
        return this.page < this.pages.length
    }

    onNext = () => {
        ++this.page;
        this.pagesList; // added this to solve pagination number issue-7629
        // START This logic is used to maintaim selction of row after page switch in data table
        this.template.querySelector(
            '[data-id="datarow"]'
          ).selectedRows = this.selection;
          // END This logic is used to maintaim selction of row after page switch in data table
    }

    onPrev = () => {
        --this.page;
        this.pagesList; // added this to solve pagination number issue-7629

         // START This logic is used to maintaim selction of row after page switch in data table
         this.template.querySelector(
            '[data-id="datarow"]'
          ).selectedRows = this.selection;
          // END This logic is used to maintaim selction of row after page switch in data table
    }

    onPageClick = (e) => {

        //this.template.querySelector('.paginationbtnbackg').classList.remove('bordered');
        this.page = parseInt(e.target.dataset.id, 10);
        // this.template.querySelector('.bordered').classList.remove('bordered');
         // START This logic is used to maintaim selction of row after page switch in data table
        this.template.querySelector(
            '[data-id="datarow"]'
          ).selectedRows = this.selection;
          // END This logic is used to maintaim selction of row after page switch in data table

    }

    get currentPageData() {
        return this.pageData();
    }
    // end of pagination

    handleSortdata(event) {
        // field name
        this.sortBy = event.detail.fieldName;

        // sort direction
        this.sortDirection = event.detail.sortDirection;

        // calling sortdata function to sort the data based on direction and selected field
        this.sortData(event.detail.fieldName, event.detail.sortDirection);
    }

    sortData(fieldname, direction) {
        // serialize the data before calling sort function
        let parseData = JSON.parse(JSON.stringify(this.data));

        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };

        // cheking reverse direction 
        let isReverse = direction === 'asc' ? 1 : -1;

        // sorting data 
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';

            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });

        // set the sorted data to data table data
        this.data = parseData;

    }

    get options() {
        return [

            {
                label: '10',
                value: '10'
            },
            {
                label: '25',
                value: '25'
            },
            {
                label: '50',
                value: '50'
            },
            {
                label: '100',
                value: '100'
            },
        ];
    }
    updatePageSize(event) {
        //console.log('page size 22:' + event.target.value);
        this.pages = [];
        this.page = 1; // added this to solve pagination number issue-7629
        this.perpage = event.target.value;
        this.set_size = event.target.value;
        // this.value = event.detail.value;
        //  this.perpage=this.value;
        //   this.set_size=this.value;
      //  this.getpagesList();
     
        this.setPages(this.data); 
        this.trackSpin = this.loadSpinners;
        this.pagesList;
        //this.pagesList = [];
    //    console.log('isAccDataEmpty: ' + this.pagesList);
    this.resetSelectedRows(event); //added on 07 OCT 2021
    }

    // end for combobox
    // for row action
    onClickRowAction(event) {
       // console.log(JSON.stringify(event.detail.row));
        if(event.detail.action.value == 'cardNumber'){
           // console.log(JSON.stringify(event.detail.row.Id));
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                   pageName: this.cardSummaryPage
                   
                },
                state: {
                    'id': event.detail.row.id,
                    'accNo': event.detail.row.accNumber,
                    'show': this.cardSummaryLabel
                }
            });
        }
        if(event.detail.action.value == 'payNowBtn'){
           // console.log(+JSON.stringify(event.detail.row.Id));
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    pageName: this.makePaymentPage
                },
                state: {
                    'id': event.detail.row.id,
                    'accNo': event.detail.row.accNumber,
                    'show': this.makePaymentLabel
                }
            });
        }
        if(event.detail.action.value == 'transInvoice'){
            event.preventDefault();
            //console.log("In Tranasction Invoice ");
            
            const selectedEvent = new CustomEvent("openmodelpopup", {
                detail: {
                    rowDetails:event.detail.row
                } 
              });
                this.dispatchEvent(selectedEvent);

        }
        if(event.detail.action.value == 'transStatement'){
            event.preventDefault();
            //console.log("In Tranasction  Statement ");

            const selectedEvent = new CustomEvent("openmodelpopup", {
                detail: {
                    rowDetails:event.detail.row
                } 
              });
                this.dispatchEvent(selectedEvent);
        }

        
        if(event.detail.action.value == 'statementPdfUrl'){
        var cardNumber=event.detail.row.CardNumber;
        var stmtId=event.detail.row.statementId;
        //81624 Begins
        this.trackSpin = false;
        const catCardData = {
            cardNumber: cardNumber,
            stmtId: stmtId
        };

        let catCardDataBase64Encoded = btoa(JSON.stringify(catCardData));
        getsignedEncryption({
            token: catCardDataBase64Encoded
        })
        .then((result) => {
            let encryptedData = result;
            this.trackSpin = true;
            //BC_900
            const currentURL = window.location.href;
            let generatePdfUrl;
            if(currentURL.includes('sandbox')){
                generatePdfUrl = '/mycatfinancial/apex/GC_CA_GeneratePdf';
            } else {
                generatePdfUrl = '/apex/GC_CA_GeneratePdf';
            }

            this[NavigationMixin.GenerateUrl]({
                type: 'standard__webPage',
                attributes: {
                    url: generatePdfUrl + '?AccountStatement=' + encodeURIComponent(encryptedData) // Encode Base64 special chars (+, /, =) for URL
                }
            }).then(vfURL => {
                window.open(vfURL);
            });
            
        })
        .catch((error) => {
            this.trackSpin = true;
        });
        //81624 Ends

    }
    //71166
    if(event.detail.action.value == 'fisvStatementDate'){
        event.preventDefault();
        const selectedEvent = new CustomEvent("viewfiservstatement", {
            detail: {
                rowDetails:event.detail.row
            } 
        });
        this.dispatchEvent(selectedEvent);
    }   
//Prepaid Credits
if(event.detail.action.value == 'CreditNumberVal'){
    event.preventDefault();

    const selectedEvent = new CustomEvent("openmoreinfomodel", {
        detail: {
            rowDetails:event.detail.row
        } 
      });
        this.dispatchEvent(selectedEvent);

}
if(event.detail.action.value == 'ResendLink'){

    event.preventDefault();

    const selectedEvent = new CustomEvent("openresendmodel", {
        detail: {
            rowDetails:event.detail.row
        } 
      });
        this.dispatchEvent(selectedEvent);

}
    /* START: Added for 33639 */
    if(this.isfiltercomp == true){
        const selectedEvent = new CustomEvent("rowdata", {
            detail: {
                rowDetails:event.detail.row,
                isTrnModalFlag:true
            } 
          });
            this.dispatchEvent(selectedEvent);
    }
    /* END: Added for 33639 */
    }
//    To search data from table
searchData(event){
    
    //console.log('this.accdata:  '+this.accdata);
    this.searchText = event.target.value;
    //console.log(this.searchText);
    if (this.searchText && this.searchText.length >= 1) {
        var filteredRecords = [];
        for (var index in this.accdata) {
            var record = this.accdata[index];
            for (var key in record) {
                if(record[key] != undefined){
                    var value = record[key].toString();
                    if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
                        filteredRecords.push(record);
                    }
                }
            }
        }
        //this.filteredRecords = filteredRecords;

        this.filteredRecords=this.removeDuplicates(filteredRecords);
       
    } else {
        this.filteredRecords =  this.allData;

    }
    this.filterRecords(0);
}

filterRecords(startingIndex) {
    if (this.filteredRecords && this.filteredRecords.length > 0) {
       // console.log('this.filteredRecords: '+this.filteredRecords);
        this.data=this.filteredRecords;

         // To manage the paggination on search
         this.loadSpinners = false;
         this.emptymessage = false;
         this.trackSpin = false;
         this.pages = [];
         this.page = 1;

         this.accdata = this.data;
         this.loadSpinners = true;
         this.columns = this.columnList;

         this.setPages(this.data);
         this.trackSpin = this.loadSpinners;
         //console.log('isAccDataEmpty: ' + this.pagesList);
       
        // To manage the paggination on search

    
    } else {
       // console.log('this.filteredRecords: else ');
        this.data=[];
        
    }
   
}
removeDuplicates(listData) {
    var jsonObject = listData.map(JSON.stringify);

   // console.log(jsonObject);

    var uniqueSet = new Set(jsonObject);
    var uniqueArray = Array.from(uniqueSet).map(JSON.parse);

    //console.log('uniqueArray '+uniqueArray);
    return uniqueArray;
}


/* Added by Amit Behere  */
handleRowSelection(event){
    //console.log('[SB]: handleRowSelection. ForWhichRowSelection: ' + this.forWhichRowSelection);
     /* START Row Selection for Available Prepaid Credits */
    if (this.forWhichRowSelection == "AvailablePrepaidCredits") {
        let selectedRows = event.detail.selectedRows;
        //console.log('[SB]: selectedRows: ' + JSON.stringify(selectedRows));
        this.selectedRowsInTable = selectedRows;

        const selectedEvent = new CustomEvent("rowselection", {
            detail: { selectedRowDetails: selectedRows } 
        });
        this.dispatchEvent(selectedEvent);
    }
     /*END Row Selection for Available Prepaid Credits */
      /* START Row Selection for Not enrolled Cat accounts */
      if (this.forWhichRowSelection == "NotEnrolledCatdata") {
        let selectedRows = event.detail.selectedRows;
        //console.log('[Ss]: 498 selectedRows: ' + JSON.stringify(selectedRows));
        this.selectedRowsInTable = selectedRows;

        const selectedEvent = new CustomEvent("rowselection", {
            detail: { selectedRowDetails: selectedRows } 
        });
        this.dispatchEvent(selectedEvent);
    }
     /*END Row Selection for Not enrolled Cat accounts */
      /* START Row Selection for  enrolled Cat accounts */
      if (this.forWhichRowSelection == "EnrolledCatdata") {
        let selectedRows = event.detail.selectedRows;
        //console.log('[Ss]: 498 selectedRows: ' + JSON.stringify(selectedRows));
        this.selectedRowsInTable = selectedRows;

        const selectedEvent = new CustomEvent("rowselection", {
            detail: { selectedRowDetails: selectedRows } 
        });
        this.dispatchEvent(selectedEvent);
    }
     /*END Row Selection for  enrolled Cat accounts */
 /* START Row Selection for Modification Request Contract */
    if(this.forWhichRowSelection=="EnrolledContacts"){

        var selectedRows=event.detail.selectedRows;
        this.selectedRowsInTable=selectedRows;
        
        if(!this.isMobileNumSet){
            //Do not allowed to select
            this.resetSelectedRows(event);
        }
        
         
    const selectedEvent = new CustomEvent("rowselection", {
            detail: {
                selectedRowDetails:selectedRows
            } 
          });
            this.dispatchEvent(selectedEvent);
             
    
        }
 /*END Row Selection for Manage Mandates Contract */

        /* START Row Selection for Modification Request Contract */
        if(this.forWhichRowSelection=="ModificationRequestContacts"){

            var selectedRows=event.detail.selectedRows;
            this.selectedRowsInTable=selectedRows;


// START This logic is used to maintaim selction of row after page switch in data table
            try {
    
                     // List of selected items from the data table event.
                      let updatedItemsSet = new Set();
                    // List of selected items we maintain.
                      let selectedItemsSet = new Set(this.selection);
                    // List of items currently loaded for the current view.
                        let loadedItemsSet = new Set();


                    this.currentPageData.map((event) => {
                        loadedItemsSet.add(event.Id);
                    });


                    if (event.detail.selectedRows) {
                        event.detail.selectedRows.map((event) => {
                         updatedItemsSet.add(event.Id);
                    });


                    // Add any new items to the selection list
                    updatedItemsSet.forEach((id) => {
                    if (!selectedItemsSet.has(id)) {
                         selectedItemsSet.add(id);
                         }   
                     });        
}


                loadedItemsSet.forEach((id) => {
                  if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                       // Remove any items that were unselected.
                        selectedItemsSet.delete(id);
                         }
                    });


                    this.selection = [...selectedItemsSet];

                    //console.log('---selection---'+JSON.stringify(this.selection));
                    }catch (error) {
                     //   console.log(error);
                        }
//END This logic is used to maintaim selction of row after page switch in data table


        const selectedEvent = new CustomEvent("rowselection", {
                detail: {
                    selectedRowDetails:this.selection //selectedRows
                } 
              });
                this.dispatchEvent(selectedEvent);
                 
        
            }
             /* END Row Selection for Modification Request Contract */
}
/* Added by Amit Behere  to reset the selected rows*/
@api
resetSelectedRows(event){

    
            var selectedRows=this.selectedRowsInTable;
            var el = this.template.querySelector('lightning-datatable');
            //console.log(el.selectedRows);
            selectedRows=el.selectedRows=el.selectedRows.slice(selectedRows.length);
            
            event.preventDefault();
            return;
}

//public method
@api resetPegination() {
    this.loadSpinners = false;
    this.emptymessage = false;
    this.trackSpin = false;
    this.pages = [];
    this.page = 1;

    this.accdata = this.data;
    this.loadSpinners = true;
    this.columns = this.columnList;

    this.setPages(this.data);
    this.trackSpin = this.loadSpinners;
   // console.log('isAccDataEmpty: ' + this.pagesList);
   this.pagesList;
   
  }
}