import { LightningElement, track, api, wire } from 'lwc';
import {NavigationMixin} from "lightning/navigation";
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getSettingList from '@salesforce/apex/GC_CVA_Utilities.getSettingList';
import getUsStates from "@salesforce/apex/GC_CVA_Utilities.getUsStates";
import getContracts from "@salesforce/apex/GC_CVA_ManageContractsController.getContracts";
import getSetting from '@salesforce/apex/GC_CVA_Utilities.getSetting';
import { filterUtil, manageContractsUtil } from 'c/gc_CVA_Utilities';

//custom labels
import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import GC_CVA_Dealer_Name from "@salesforce/label/c.GC_CVA_Dealer_Name";
import customer_name from "@salesforce/label/c.GC_CVA_Customer_Name";
import reset_label from "@salesforce/label/c.GC_CVA_Reset";
import GC_CVA_Return_Results from "@salesforce/label/c.GC_CVA_Return_Results";
import serial_num from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_Manage_Contracts from "@salesforce/label/c.GC_CVA_Manage_Contracts_Tile";
import GC_CVA_Preventative_Maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import effective_date from "@salesforce/label/c.GC_CVA_Effective_Date";
import termination_date from "@salesforce/label/c.GC_CVA_Termination_Date";
import GC_CVA_Apply from "@salesforce/label/c.GC_CVA_Apply";
import GC_CVA_Filters from "@salesforce/label/c.GC_CVA_Filters";
import GC_CVA_Start_Date from "@salesforce/label/c.GC_CVA_Start_Date";
import GC_CVA_End_Date from "@salesforce/label/c.GC_CVA_End_Date";
import GC_CVA_Years from "@salesforce/label/c.GC_CVA_Years";
import GC_CVA_Year from "@salesforce/label/c.GC_CVA_Year";
import GC_CVA_Booking_Date_Range from "@salesforce/label/c.GC_CVA_Booking_Date_Range";
import GC_CVA_Custom_Booking_Range from "@salesforce/label/c.GC_CVA_Custom_Booking_Range";
import GC_CVA_Term from "@salesforce/label/c.GC_CVA_Term";
import GC_CVA_SerialMismatch_Message from "@salesforce/label/c.GC_CVA_SerialMismatch_Message";
import GC_CVA_All_Terms from "@salesforce/label/c.GC_CVA_All_Terms";
import GC_CVA_Current_Hours from "@salesforce/label/c.GC_CVA_Current_Hours";
import GC_CVA_Limit_Exception from "@salesforce/label/c.GC_CVA_Limit_Exception";
import GC_CVA_Dealer_Code from "@salesforce/label/c.GC_CVA_Dealer_Code";
import corporate_accounts from "@salesforce/label/c.GC_CVA_Corporate_Accounts";
import national_accounts from "@salesforce/label/c.GC_CVA_National_Accounts";
import GC_CVA_All_States from "@salesforce/label/c.GC_CVA_All_States";
import GC_CVA_Ship_to_State from "@salesforce/label/c.GC_CVA_Ship_to_State";
import GC_CVA_All_PMs from "@salesforce/label/c.GC_CVA_All_PMs";

export default class Gc_CVA_ManageContracts extends NavigationMixin(LightningElement) {
    @api searchPlaceholderLabel = search_value_label;
    @api isLoaded = false;
    @api loadSpinners = false;
    loadSpinners = true;
    @api isSearch;
    @api isBlankDataFound;
    @api setFlag;
	
    showHeaderButton = 'false';
    showHeaderButton = "false";
    isSearch = false;
    setFlag = true;
    accountName;
	isDealer = false;
    isInternal = false;
	@track hasDefaults = false;
	@track hasUserInfo = false;
	@track isRendered = false;
	@track filtersRendered = false;
	isCustomBooking = false;
    @track columns = manageContractsUtil.COLUMNS;
	@track csvColumns = manageContractsUtil.EXPORT_COLUMNS;
    @track data = [];
	@track stateOptions = [];
	@track StateOptionsLoaded = false;
    error = [];
    exportFilename = 'manageContracts';
	startDate;
	endDate;
	bookingRange = 'week';
    dealerName;
	detailPageApiName = 'GC_CVA_Contract_Details__c';
	serialPattern = '^(\\d|\\D){8}$|^(\\d|\\D){17}$';
	@track state;
	@track devOrgs = [];
	cookieName = 'ManageContractFilters';
	suggestionFields = {
		customerName : null,
		dealerName : null
	}
	
	@track defaults = {
		bookingRange : 'week',
		preventMaint : 'all',
		term : 'all',
		state : 'all'
	};

	@track showFilters = false;

    searchParams = {
		customerName: null,
		dealerName: null,
		serialNumber: null,
		preventMaint: null,
		startDate: null, 
        endDate: null,
        term: null,
		state: null,
		customerdivision: null
	};

	prelimFilters;
	prelimFiltersSet = false;

    // generic search related variables
    customerSearchData = [];
	dealerSearchData = [];
	referenceNumberSearchData = [];
	creatorSearchData = [];
	serialNumberSearchData = [];

    labels = {
        customer_name,
        GC_CVA_Dealer_Name,
        reset_label,
        GC_CVA_Return_Results,
        serial_num,
        GC_CVA_Manage_Contracts,
        GC_CVA_Preventative_Maint,
		GC_CVA_Current_Hours,
        effective_date,
        termination_date,
        GC_CVA_Apply,
		GC_CVA_Filters,
		GC_CVA_Booking_Date_Range,
		GC_CVA_Custom_Booking_Range,
		GC_CVA_Term,
		GC_CVA_Start_Date,
		GC_CVA_End_Date,
		GC_CVA_SerialMismatch_Message,
		GC_CVA_All_Terms,
		GC_CVA_Limit_Exception,
		GC_CVA_All_States,
		GC_CVA_Ship_to_State,
        GC_CVA_All_PMs
    }

	@wire(getSetting, {type : "Setting", subType : "ManageContractsFilterDefaults", apexClass : null})
	defaultFilterSettings({ error, data }) { 
		this.stateOptions = [{label: GC_CVA_All_States, value: 'all'}];
		getUsStates().then((result) => {
			//console.log('result from default filter = ' + result);
			if(result && result.length){
				result.forEach((row) => {
					this.stateOptions.push({label: row, value: row});
				});
				//console.log('show state option? ' + this.StateOptionsLoaded);
				this.StateOptionsLoaded = true;
				if(data){
					const filterSettings = JSON.parse(data);
					if(filterSettings){
						for(var key in filterSettings){
							this.defaults[key] = filterSettings[key];
						}
					}
					this.hasDefaults = true;
					/*if (this.defaults.state == 'all')
						this.defaults.state = null;*/
					this.renderPage();
				} else if(error){
					this.hasDefaults = true;
					this.renderPage();
				}
			}
		});
		
	}

    connectedCallback() {
		/*this.stateOptions = [{label: GC_CVA_All_States, value: 'all'}];
		getUsStates().then((result) => {
			if(result && result.length){
				result.forEach((row) => {
					this.stateOptions.push({label: row, value: row});
				});
				this.StateOptionsLoaded = true;
				}
			});*/
        getUserInfo().then((result) => {
            this.accountName = result.dealerName;
			this.isDealer = result.isDealer;
			if(this.isDealer){
				this.searchParams.dealerName = result.dealerName;
				this.dealerName = result.dealerName;
				let cols = [];
				manageContractsUtil.COLUMNS.forEach((column)=>{
					if(column.fieldName!='dealerName'){
						cols.push(column);
					} else {
						cols.push({
							label: GC_CVA_Dealer_Code, 
							fieldName: 'dealerCode',
							type: 'text', 
							sortable: true,
						});
					}
				});
				this.columns = cols;
			} else {
				this.isInternal = true;
				this.columns = [...manageContractsUtil.COLUMNS];
			}
			this.getDevOrgs();
			//this.getCountryVal();
        });
		
		loadStyle(this, GC_CVA_CSS + '/gcCvaManageContracts.css');
    }

	renderedCallback(){
		this.renderPage();
	}

	renderPage(){
		if(!this.isRendered && this.hasDefaults && this.hasUserInfo){
			this.isRendered = true;
			this.getPrelimSearchParams();
			this.showFilters = true;
		} else if(this.showFilters && !this.filtersRendered){
			this.filtersRendered = this.template.querySelector('.serial-input');
			if(this.filtersRendered){
				this.initSearch();
				this.getResults();
			}
		}
	}

    get bookingOptions() {
		return filterUtil.getBookingOptions();
	}

	get termOptions() {
		return [
			{label: GC_CVA_All_Terms, value: 'all'},
			{label: '1 ' + GC_CVA_Year, value: '12'},
			{label: '2 ' + GC_CVA_Years, value: '24'},
			{label: '3 ' + GC_CVA_Years, value: '36'},
			{label: '4 ' + GC_CVA_Years, value: '48'},
			{label: '5 ' + GC_CVA_Years, value: '60'}
		];
	}
	
	get maintOptions() {
		return filterUtil.getMaintOptions();
	}

	getDevOrgs(){
		getSettingList({type : "Setting", subType : "FilterDevOrg", apexClass : null})
		.then((result)=>{
			if(result){
				this.devOrgs = JSON.parse(JSON.stringify(result));
			}
		})
		.catch((error)=>{
		})
		.finally(()=>{
			this.csvColumns = this.getCsvColumns();
			this.hasUserInfo = true;
			this.renderPage();
		})
	}

	getCsvColumns(){
		let columns = [];
		this.csvColumns.forEach((column)=>{
			let fieldName = column.fieldName;
			/*if(column.typeAttributes && column.typeAttributes.label && column.typeAttributes.label.fieldName){
				fieldName = column.typeAttributes.label.fieldName;
			}*/
			if(fieldName!='dealerName'){
				columns.push(column);
			} else {
				columns.push({
					label: GC_CVA_Dealer_Code, 
					fieldName: 'dealerCode',
					type: 'text', 
					sortable: true,
				});
			}
		})
		return columns;
	}

	setBookingDates(bookingDateRange){
		const evt = {
			target : {
				value: bookingDateRange
			}
		};
		this.updateBookingDates(evt);
	}

	updateValue(event){
		let name = event.target.name;
		let value = event.target.value;
		if(value === "" || value === 'all') value = null;
		this.searchParams[name] = value;
	}

	updateBookingDates(event) {
		const result = filterUtil.updateBookingDatesForFilter(event);
		this.startDate = result.startDate;
		this.endDate = result.endDate;
		this.bookingRange = result.bookingRange;
		this.searchParams.startDate = result.startDate;
		this.searchParams.endDate = result.endDate;
	}

	getPrelimSearchParams(){
		this.prelimFilters = {};
		if(this.shouldSetCookie){
			var cookies = this.str_obj(document.cookie);
			if (this.cookieName in cookies && this.hasValue(cookies[this.cookieName])) {
				this.prelimFilters = JSON.parse(decodeURIComponent(atob(cookies[this.cookieName]))); // base64-decode value
				for(let param in this.prelimFilters){
					if(this.suggestionFields.hasOwnProperty(param) && this.hasValue(this.prelimFilters[param])){ // base64-decode ids
						let suggestion = JSON.parse(atob(this.prelimFilters[param]));
						this.prelimFilters[param] = suggestion;
						this.suggestionFields[param] = suggestion; // triggers an update to the suggestion field
					}
				}
			} else {
				this.prelimFilters = {};
			}
		} else {
			this.setSearchFilterCookie(); // clear our cookie
		}
	}

	initSearch(){
		this.clearSearch();
		for(let param in this.searchParams){
			if(this.hasValue(this.prelimFilters[param])){
				if(this.suggestionFields.hasOwnProperty(param)){
					if(typeof this.suggestionFields[param]==="object"){
						this.searchParams[param] = this.prelimFilters[param].recordId;
					}
				} else {
					this.searchParams[param] = this.prelimFilters[param];
				}
			}
		}
		if(this.prelimFilters.isCustomBooking && this.searchParams.startDate && this.searchParams.endDate){
			this.isCustomBooking = true;
			this.startDate = this.prelimFilters.startDate;
			this.endDate = this.prelimFilters.endDate;
			this.searchParams.startDate = this.startDate;
			this.searchParams.endDate = this.endDate;
		} else if(this.prelimFilters.hasOwnProperty('bookingRange') && this.hasValue(this.prelimFilters.bookingRange)){
			this.setBookingDates(this.prelimFilters.bookingRange);
			this.searchParams.startDate = this.startDate;
			this.searchParams.endDate = this.endDate;
		}
		this.prelimFiltersSet = true;
		this.setSearchValues(this.searchParams);
		this.error = undefined;
		this.isLoaded = true;
		this.isBlankDataFound = true;
	}

	resetSearch(){
		this.clearSearch();
		this.setSearchValues(this.defaults);
		this.setBookingDates(this.defaults.bookingRange);
		this.isCustomBooking = false;
		this.error = undefined;
		this.isLoaded = true;
		this.isBlankDataFound = true;
		//this.defaults.state = 'all';
		this.getResults();
	}

	clearSearch(){
		this.setBookingDates(this.defaults.bookingRange);
		this.searchParams = {
			customerName: null,
            dealerName: null,
            serialNumber: null,
            preventMaint: null,
			startDate: this.startDate, 
			endDate: this.endDate,
            term: null,
			customerdivision: null,
			state: null
		};
	}

	setSearchValues(searchValues){
		if(this.template && this.prelimFiltersSet){
			this.template.querySelectorAll('c-gc-_-c-v-a-_-generic-suggestion-field').forEach((child)=>{
				child.clearInput();
			});
			this.template.querySelectorAll('lightning-input, lightning-combobox, select').forEach((input)=>{
				if(input.name === 'startDate'){
					input.value = this.startDate;
				} else if(input.name === 'endDate'){
					input.value = this.endDate;
				} else if(input.name === 'bookingRange'){
					input.value = this.bookingRange;
				} else if(!searchValues[input.name]){
					input.value = "";
				} else {
					input.value = searchValues[input.name];
				}
			});
	
			this.template.querySelectorAll('lightning-input').forEach(element => {
				if(element.type === 'checkbox'  || element.type === 'checkbox - button'){
					element.checked = false;
				}else{
					element.value = null;
				}
				
			});
		}
	}

    getResults(){
		const isValid = this.template.querySelector('.serial-input').reportValidity();
		if(isValid){
			this.isLoaded = false;
			this.setSearchFilterCookie(); // set the search filter cookie to match current selections
			getContracts({params : this.searchParams })
			.then((data)=>{
				this.data = manageContractsUtil.processContracts(data, this.dealerName);
				this.error = undefined;
				this.isLoaded = true;
				this.isBlankDataFound = false;
				this.StateOptionsLoaded = true;
			})
			.catch((error) => {
				this.error = error;
				this.data = undefined;
				this.isLoaded = true;
				this.isBlankDataFound = true;
				if(error.body.exceptionType==="System.LimitException"){
					this.showError(GC_CVA_Limit_Exception);
				}
			});
		}
	}

	showError(msg){
		const evt = new ShowToastEvent({
			title: msg,
			variant: 'error',
		});
		this.dispatchEvent(evt);
	}

    //get value returned from apex controller and change it to an empty string if it's undefined. 
    getValue(field) {
        return (field) ? field : '';
    }

	// method for handling onrowaction from the gc_CVA_DataTable LWC's datatable component
	handleRowClick(event){
		let action = event.detail.action;
		let rowData = event.detail.rowData;
		this[NavigationMixin.Navigate]({
			type: 'comm__namedPage',
			attributes: {
				name: this.detailPageApiName
		  	},
			state: {
				id: rowData.id
			}
		});
	}
	// method for handling onrowselection from the gc_CVA_DataTable LWC's datatable component
	handleRowSelection(event){
		let selectedRowDetails = event.detail.selectedRowDetails;
		// take action on the selected row
	}

	// functions for handling incoming data from gc_CVA_GenericSuggestionField children
	
	async handleCustomerSearch(event){
		this.customerSearchData = await filterUtil.handleCustomerSearchForFilter(event);
	}

	handleCustomerSuggestion(event){
		let customer = event.detail.recordId;
		this.searchParams.customerName = customer;
		this.suggestionFields.customerName = event.detail;
		this.customerSearchData = [];
	}

	handleCustomerClear(event){
		this.searchParams.customerName = null;
		this.suggestionFields.customerName = null;
		this.customerSearchData = [];
	}

	async handleDealerSearch(event){
		this.dealerSearchData = await filterUtil.handleDealerSearchForFilter(event);
	}

	handleDealerSuggestion(event){
		let dealer = event.detail.recordId;
		if(dealer == corporate_accounts){
			this.searchParams.dealerName = corporate_accounts;
		} else if(dealer == national_accounts) {
			this.searchParams.dealerName = national_accounts;
		}else {
			this.searchParams.dealerName = dealer;
		}
		this.suggestionFields.dealerName = event.detail;
		this.dealerSearchData = [];
	}

	handleDealerClear(event){
		this.searchParams.dealerName = null;
		this.suggestionFields.dealerName = null;
		this.dealerSearchData = [];
	}

	handleSerialNumberSearch(event){
		this.searchParams.serialNumber = event.detail.value;
	}

	handleSerialNumberClear(event){
		this.searchParams.serialNumber = null;
	}

	toggleCustomBooking(event){
		if(event.target.checked) {
			this.isCustomBooking = true;
		} else {
			this.isCustomBooking = false;
			//delay resetting the bookingRange field until the browser has a chance to re-render it
			setTimeout(() => {this.template.querySelectorAll('lightning-input, lightning-combobox, select').forEach((input)=>{
				if(input.name === 'startDate'){
					input.value = this.startDate;
				} else if(input.name === 'endDate'){
					input.value = this.endDate;
				} else if(input.name === 'bookingRange'){
					input.value = this.bookingRange;
				}
			})}, 300);
			this.setBookingDates(this.defaults.bookingRange);
		}
	}

	hasValue(value){
		return value!==undefined && value!==null && value!=="";
	}

	str_obj(str) {
        str = str.split("; ");
        var result = {};
        for (var i = 0; i < str.length; i++) {
            var cur = str[i].split("=");
            result[cur[0]] = cur[1];
        }
        return result;
    }

	setSearchFilterCookie(){
		let encodedValue = "";
		let dt = new Date;
		dt.setMinutes(dt.getMinutes()+20); // set expiration for 20 minutes from now
		let expires = dt.toUTCString();
		let domain = window.location.host;
		let path = "/";
		if(this.shouldSetCookie){
			const cookieValue = {
				bookingRange : this.bookingRange, // include the currently selected booking range
				isCustomBooking : this.isCustomBooking // include the custom booking flag
			};
			for(let param in this.searchParams){
				if(['startDate','endDate'].includes(param) && ! this.isCustomBooking){ 
					// don't store the start/end dates in the cookie unless this is a custom booking
				} else if(this.suggestionFields.hasOwnProperty(param)){
					const suggestion = this.suggestionFields[param];
					if(this.hasValue(suggestion) && typeof suggestion==="object" && this.hasValue(suggestion.recordId) && suggestion.recordId===this.searchParams[param]){
						cookieValue[param] = btoa(JSON.stringify(suggestion)); // base-64 encode ids
					} else {
						cookieValue[param] = null;
					}
				} else {
					cookieValue[param] = this.searchParams[param];
				}
			}
			encodedValue = btoa(JSON.stringify(cookieValue)); // base64-encode the whole cookie value
		} else {
			expires = "Thu, 01 Jan 1970 00:00:01 GMT"; // set expiration in past to clear cookie
		}
		document.cookie = this.cookieName + "=" + encodedValue + "; path=" + path + "; domain= " + domain + "; samesite=strict; expires=" + expires + "; secure";
	}

	handleDealerRendered() {
		if (this.template && this.suggestionFields.dealerName) {
			this.template
				.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
				.forEach((child) => {
					if (child.dataset && child.dataset.context === "dealer") {
						const evt = {
							detail: {
								value: this.suggestionFields.dealerName.fieldValue,
								locked: false
							}
						};
						child.setValue(evt);
					}
				})
			;
		}
	}

	handleCustomerRendered() {
		if (this.template && this.suggestionFields.customerName) {
			this.template
				.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
				.forEach((child) => {
					if (child.dataset && child.dataset.context === "customer") {
						const evt = {
							detail: {
								value: this.suggestionFields.customerName.fieldValue,
								locked: false
							}
						};
						child.setValue(evt);
					}
				})
			;
		}
	}

	get shouldSetCookie(){
		return filterUtil.shouldSetCookie(this.devOrgs);
	}
}