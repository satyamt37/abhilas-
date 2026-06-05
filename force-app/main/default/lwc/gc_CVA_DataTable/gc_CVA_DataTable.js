import {
    LightningElement,
    track,
    api
} from 'lwc';
import viewLbl from '@salesforce/label/c.GC_CVA_View';
import perPageLbl from '@salesforce/label/c.GC_CVA_Per_Page';
import noDataAvailable from '@salesforce/label/c.GC_CVA_No_Data_Available';
import search_label from '@salesforce/label/c.GC_CVA_Search';
import { loadStyle } from "lightning/platformResourceLoader";
 
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

import {
    NavigationMixin
} from 'lightning/navigation';

export default class Gc_CVA_DataTable extends NavigationMixin(LightningElement) {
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
    @track page = 1;
    @api perpage = 5;
    @api defaultPage = 5;
    @track pages = [];
    set_size = 5;
    @track sortBy;
    @track sortDirection;
    @api loadSpinners = false;
    @track trackSpin = false;
    @api
	get columnList() {
		return this.columns;
	}
	set columnList (value) {
		this.columns = value;
	}
    @track columns = this.columnList;
    @track totalpages;
    @track cardSummaryLabel='GC_CA_CardSummary';
    @track makePaymentLabel='GC_CA_MakePayment';
    @track recordId;
    @api isSearch;
    @track searchText='';
    @track filteredRecords;
    @track cardSummaryPage='gc-ca-cardsummary';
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
	@api bypassMobile;
	bypassMobile = false;
    selection = [];
    @api enableRowNumber=false; // to enable row number

    @api doConvertItintoArray = false; //Level3 this is added for Transaction model pop up only, used for segments
    @api noDataCustomMessage='';  // used to show custom message when no data is available

    renderedCallback() { 
		if (this.template.querySelector('[data-id="'+this.page+'"]') != null){	
			this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_neutral');
			this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_brand1');
		}
    }

	get dtClasses() {
		return this.bypassMobile ? '' : 'slds-max-medium-table_stacked-horizontal';
	}

    get pagesList() {
        this.totalpages = [];
        let dots = false;
        const endSize = 1;
        const midSize = 2;
        if(this.perpage && this.page && this.pages) {
            for(var i = 1; i <= this.pages.length; i++) {
                if(this.page === i) {
                    this.totalpages.push(i);
                    dots = true;
                } else if(i <= endSize || (this.page && i >= (this.page - midSize) && i <= (this.page + midSize)) || i > (this.pages.length - endSize)) {
                    this.totalpages.push(i);
                    dots = true;
                } else if(dots) {
                    this.totalpages.push('...');
                    dots = false;
                }
            }
        }
        return this.totalpages;
    }


    connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
		loadStyle(this, GC_CVA_CSS + "/gcCVAdataTable.css");
        this.columns = this.columnList;
        if(this.accdata) {
            if(this.doConvertItintoArray){
                var tempArr =[]; 
                tempArr.push(this.accdata); 
                this.accdata =  tempArr;
            }

            this.data = this.accdata;
            this.allData=this.accdata;
            this.setPages(this.data);
            this.trackSpin = this.loadSpinners;

            if (this.accdata.length == 0) {
                this.emptymessage = true;
            }else{
                this.emptymessage = false;
            }
            this.pagesList;
        }else {
			this.trackSpin = true;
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

	get recordsPerPage(){
		if(this.isPeginationVisible){
			return this.perpage
		} else {
			return this.accdata.length;
		}
	}

	pageData = () => {
		let page = this.page;
		let perpage = this.recordsPerPage;
		let startIndex = (page * perpage) - perpage;
		let endIndex = (page * perpage);
		return this.data.slice(startIndex, endIndex);
	}

	setPages = (data) => {
		let numberOfPages = Math.ceil(data.length / this.recordsPerPage);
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
		this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_brand1');
		this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_neutral');
		++this.page;
		this.pagesList; // added this to solve pagination number issue-7629
		// START This logic is used to maintaim selction of row after page switch in data table
		this.template.querySelector(
			'[data-id="datarow"]'
		).selectedRows = this.selection;
		// END This logic is used to maintaim selction of row after page switch in data table
		this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_brand1');
		this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_neutral');
		
	}

	onPrev = () => {
		this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_brand1');
		this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_neutral');
		--this.page;
		this.pagesList; // added this to solve pagination number issue-7629
		// START This logic is used to maintaim selction of row after page switch in data table
		this.template.querySelector(
			'[data-id="datarow"]'
		).selectedRows = this.selection;		
		// END This logic is used to maintaim selction of row after page switch in data table
		this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_brand1');
		this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_neutral');
		
	}

	onPageClick = (e) => {
		if(e.target.dataset.id != '...'){
			this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_brand1');
			this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_neutral');
			this.page = parseInt(e.target.dataset.id, 10);
			this.template.querySelector('[data-id="'+this.page+'"]').classList.add('slds-button_brand1');
			this.template.querySelector('[data-id="'+this.page+'"]').classList.remove('slds-button_neutral');
			// START This logic is used to maintaim selction of row after page switch in data table
			this.template.querySelector(
				'[data-id="datarow"]'
			).selectedRows = this.selection;
			// END This logic is used to maintaim selction of row after page switch in data table
		}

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
		let options = [];
		let opts = [
			5, 10, 25, 50, 100
		];
		if(opts.indexOf(parseInt(this.defaultPage))==-1){
			opts.push(parseInt(this.defaultPage));
			opts.sort((a,b)=>{
				if(a>b) return 1;
				if(b>a) return -1;
				return 0;
			});
		}
		opts.forEach((opt)=>{
			options.push({
				label: opt,
				value: opt,
				selected: parseInt(this.defaultPage)===opt
			});
		});
		return options;
	}
	updatePageSize(event) {
		this.pages = [];
		this.page = 1; 
		this.perpage = event.target.value;
		this.set_size = event.target.value;
	
		this.setPages(this.data); 
		this.trackSpin = this.loadSpinners;
		this.pagesList;
		this.resetSelectedRows(event);
	}

	onClickRowAction(event) {
		const sendClickEvent = new CustomEvent('rowclick', { 
			detail: {
				action: event.detail.action.value,
				rowData: event.detail.row
			}
		});
		this.dispatchEvent(sendClickEvent);
	}

	searchData(event){
		this.searchText = event.target.value;
		if (this.searchText && this.searchText.length >= 1) {
			var filteredRecords = [];
			for (var index in this.accdata) {
				var record = this.accdata[index];
				for (var key in record) {
					var value = record[key].toString();
					if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
						filteredRecords.push(record);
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
			this.data=this.filteredRecords;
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
		} else {
			this.data=[];
		}
	}
	removeDuplicates(listData) {
		var jsonObject = listData.map(JSON.stringify);
		var uniqueSet = new Set(jsonObject);
		var uniqueArray = Array.from(uniqueSet).map(JSON.parse);
		return uniqueArray;
	}

	handleRowSelection(event){
		this.selectedRowsInTable = event.detail.selectedRows;
		const sendSelectEvent = new CustomEvent("rowselection", { 
			detail: {
				selectedRowDetails: event.detail.selectedRows
			}
		});
		this.dispatchEvent(sendSelectEvent);
	}

	@api
	resetSelectedRows(event){
		var selectedRows=this.selectedRowsInTable;
		var el = this.template.querySelector('lightning-datatable');
		selectedRows=el.selectedRows=el.selectedRows.slice(selectedRows.length);
		event.preventDefault();
		return;
	}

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

    get customEmptyMessage(){
		return this.noDataCustomMessage != '' ? this.noDataCustomMessage : this.label.noDataAvailable;
    }
    
    get showEmptyMessage(){
        return ( (this.noDataCustomMessage != undefined && this.noDataCustomMessage != '') || this.emptymessage == true) ? true : false;
    }

}