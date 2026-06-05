import { LightningElement, track, api } from 'lwc';

import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.GC_CA_Per_Page';
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';
import viewingLbl from '@salesforce/label/c.GC_RR_Viewing';
import showLbl from '@salesforce/label/c.GC_RR_ShowLabel';
import ofLbl from '@salesforce/label/c.of';
import last_month_label from '@salesforce/label/c.GC_CA_Last_Month';
import last_week_label from '@salesforce/label/c.GC_CA_Last_Week';
import last_year_label from '@salesforce/label/c.GC_CA_Last_Year';
import last_quarter_label from '@salesforce/label/c.GC_CA_Last_Quarter';
import this_month_to_date_label from '@salesforce/label/c.GC_CA_This_Month_To_Date';
import last_thirty_days_label from '@salesforce/label/c.GC_CA_Last_Thirty_Days';
import last_seven_days_label from '@salesforce/label/c.GC_CA_Last_Seven_Days';
import previous_month_label from '@salesforce/label/c.GC_CA_Previous_Month';
import custom_range_label from '@salesforce/label/c.GC_CA_CustomRange';
//54145 Added Custom as date filter option
import custom_date_label from '@salesforce/label/c.GC_CA_Custom_Date';
import { loadStyle } from "lightning/platformResourceLoader";
 
import gC_generic_Css from "@salesforce/resourceUrl/GC_Generic_CSS";

import {NavigationMixin} from 'lightning/navigation';

export default class Gc_DataTableGeneric extends NavigationMixin(LightningElement) {
    label = {
        viewLbl,
        perPageLbl,
        noDataAvailable,
        viewingLbl,
        showLbl,
        ofLbl,
        last_month_label
    };
    @track accdata;
    @track prev = "<";
	@api isInvoice;
	data = [];
	@api accdata;
    @api emptymessage = false;
    @track page = 1;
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
    isPageSizeVisible=false;
    @api isPeginationVisible;
    isPeginationVisible=true;
    @track startCount;
    @track endCount;
    @track totalRecords;
    @api hideCheckboxColumn;
    hideCheckboxColumn=true
    @api forWhichRowSelection;
    selectedRowsInTable;
    @api isMobileNumSet // isMobileNumSet is only for  gc_CA_ManagePaymentMandatesEnrolledContracts LWC 
    selection = [];
    @api enableRowNumber=false; // to enable row number
    @api doConvertItintoArray = false; //Level3 this is added for Transaction model pop up only, used for segments
    @api showTitle;
    @api mainTitle;
    @api useCustomEmptyMessage = false;
    @api customEmptyMessageLabel;
    @api useCustomDataTypes = false;
    @api hideDatatableHeader;

    @api showDateFilter = false;
    @api dateFilterEventBubbles = false;
    @api dateFilterEventComposed = false;
    //54145 added selected property to set the default value for date filter based on dateFilterSelectedValue api property set by parent component
    @api dateFilterSelectedValue;
    @api showCustomDateSelection = false;
    @api startDate;
    @api endDate;
    @api isDisplayingTransactions = false;
    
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
        //console.log('this.totalpages>>: '+this.totalpages);
        return this.totalpages;
    }

    connectedCallback() {
        //loadStyle(this, gc_ca_Css + '/CatCard.css');
        loadStyle(this, gC_generic_Css + "/genericdatatable.css");
        this.columns = this.columnList;
        if(this.accdata) {
        this.totalRecords = JSON.stringify(this.accdata.length);
            //START It is only used for Transction Model Pop up Level3 added on 25 NOV 2021 
            if(this.doConvertItintoArray){
                var tempArr =[]; 
                tempArr.push(this.accdata); 
                this.accdata =  tempArr;
                console.log("this.accdata");
                console.log(this.accdata);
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
        this.connectedCallback();
    }

    //public method
    @api resetData() {
        this.accdata = [];
        this.data = [];
        this.loadSpinners = false;
        this.emptymessage = false;
        this.trackSpin = false;
        this.pages = [];
        this.page = 1;
    }

    pageData = () => {
        let page = this.page;
        let perpage = this.perpage;
        let startIndex = (page * perpage) - perpage;
        this.startCount = startIndex + 1;
        let endIndex = (page * perpage);
        this.endCount = endIndex;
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
        this.setPages(this.data); 
        this.trackSpin = this.loadSpinners;
        this.pagesList;
        this.resetSelectedRows(event); //added on 07 OCT 2021
    }

    get dateFilterOptions() {

        if(this.isDisplayingTransactions) {
            return [
                {
                    label: last_seven_days_label,
                    value: 'LAST_SEVEN_DAYS',
                    selected: this.dateFilterSelectedValue == 'LAST_SEVEN_DAYS' ? true : false
                },
                {
                    label: last_thirty_days_label,
                    value: 'LAST_THIRTY_DAYS',
                    selected: this.dateFilterSelectedValue == 'LAST_THIRTY_DAYS' ? true : false
                },
                {
                    label: this_month_to_date_label,
                    value: 'THIS_MONTH_TO_DATE',
                    selected: this.dateFilterSelectedValue == 'THIS_MONTH_TO_DATE' ? true : false
                },
                {
                    label: previous_month_label ,
                    value: 'LAST_MONTH',
                    selected: this.dateFilterSelectedValue == 'LAST_MONTH' ? true : false
                },
                {
                    label: custom_range_label,
                    value: 'custom',
                    selected: this.dateFilterSelectedValue == 'custom' ? true : false
                }
            ];
        } else {
            return [
                {
                    label: last_month_label,
                    value: 'LAST_MONTH',
                    selected: this.dateFilterSelectedValue == 'LAST_MONTH' ? true : false
                },//54145 Ends
                {
                    label: last_quarter_label,
                    value: 'LAST_QUARTER',
                    selected: this.dateFilterSelectedValue == 'LAST_QUARTER' ? true : false
                },
                {
                    label: last_year_label,
                    value: 'LAST_YEAR',
                    selected: this.dateFilterSelectedValue == 'LAST_YEAR' ? true : false
                },//54145 Added Custom as Date Filter Option
                {
                    label: custom_date_label,
                    value: 'custom',
                    selected: this.dateFilterSelectedValue == 'custom' ? true : false
                }
            ];
        }
    }

    // For row action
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

            this[NavigationMixin.GenerateUrl]({
                type: 'standard__webPage',
                attributes: {
                    url: '/apex/GC_CA_GeneratePdf?cardNo=' + cardNumber +"&statementId="+stmtId
                    }
                }).then(vfURL => {
                window.open(vfURL);
            });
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
        if(event.detail.action.value == 'Insurance'){
            event.preventDefault();
            //console.log("In Tranasction Invoice ");
            const selectedEvent = new CustomEvent("insurancerowaction", {
                detail: {
                    rowDetails:event.detail.row
                } 
              });
            this.dispatchEvent(selectedEvent);
        }  
    }
    //To search data from table
    searchData(event){
    this.searchText = event.target.value;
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
                console.log(error);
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
        console.log(el.selectedRows);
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
        this.pagesList;
    }
}