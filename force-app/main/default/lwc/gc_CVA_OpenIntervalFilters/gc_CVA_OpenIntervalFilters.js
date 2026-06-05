import { LightningElement, track, api, wire } from 'lwc';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import CASE_OBJECT from '@salesforce/schema/Case';
import CVA_INTERVAL_FIELD from '@salesforce/schema/Case.CVA_Interval__c';
import SUB_TYPE_1_FIELD from '@salesforce/schema/Case.Sub_Type_1__c';
import { filterUtil } from 'c/gc_CVA_Utilities';

import getSetting from '@salesforce/apex/GC_CVA_Utilities.getSetting';
import getUsStates from "@salesforce/apex/GC_CVA_Utilities.getUsStates";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";

//custom labels
import GC_CVA_Filters from "@salesforce/label/c.GC_CVA_Filters";
import GC_CVA_Customer_Name from "@salesforce/label/c.GC_CVA_Customer_Name";
import GC_CVA_Preventative_Maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import GC_CVA_Dealer_Labor from "@salesforce/label/c.GC_CVA_Dealer_Labor";
import GC_CVA_All_Dealer_Labor_Options from "@salesforce/label/c.GC_CVA_All_Dealer_Labor_Options";
import GC_CVA_Dealer_Labor_Included from "@salesforce/label/c.GC_CVA_Dealer_Labor_Included";
import GC_CVA_Dealer_Labor_Not_Included from "@salesforce/label/c.GC_CVA_Dealer_Labor_Not_Included";
import GC_CVA_Created_Date from "@salesforce/label/c.GC_CVA_Created_Date";
import GC_CVA_Start_Date from "@salesforce/label/c.GC_CVA_Start_Date";
import GC_CVA_End_Date from "@salesforce/label/c.GC_CVA_End_Date";
import GC_CVA_Custom_Created_Date_Range from "@salesforce/label/c.GC_CVA_Custom_Created_Date_Range";
import GC_CVA_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_SerialMismatch_Message from "@salesforce/label/c.GC_CVA_SerialMismatch_Message";
import GC_CVA_Type from "@salesforce/label/c.GC_CVA_Type";
import GC_CVA_Apply from "@salesforce/label/c.GC_CVA_Apply";
import GC_CVA_Reset from "@salesforce/label/c.GC_CVA_Reset";
import GC_CVA_Interval from "@salesforce/label/c.GC_CVA_Interval";
import GC_CVA_All_Types from "@salesforce/label/c.GC_CVA_All_Types";
import GC_CVA_All_States from "@salesforce/label/c.GC_CVA_All_States";
import GC_CVA_Ship_to_State from "@salesforce/label/c.GC_CVA_Ship_to_State";
import GC_CVA_Search_Dealer_By_Name from "@salesforce/label/c.GC_CVA_Search_Dealer_By_Name";
import corporate_accounts from "@salesforce/label/c.GC_CVA_Corporate_Accounts";


export default class Gc_CVA_OpenIntervalFilters extends LightningElement {
	@api dealerId;

	@track defaults = {
		bookingRange : 'week',
		preventMaint : 'all',
		type : null,
		dealerLabor : null,
		state: 'all'
	};
	
	suggestionFields = {
		interval: null,
		customerId : null,
		dealerId : null
	}

	@api prelimFilters;
	prelimFiltersSet = false;
	showIntervals = true;

	@track StateOptionsLoaded = false;
	@track startDate;
	@track endDate;
	@track bookingRange;
	@track isCustomBooking = false;
	@track state;
	@track stateOptions = [];
	@track dealerSearchData = [];
	@api isDealer = false;
	@api isInternal = false;

	@track searchParams = {
		dealerId : null,
		customerId : null,
		serialNumber : null,
		preventMaint : null,
		type : null,
		dealerLabor : null,
		interval : null,
		startDate : null,
		endDate : null,
		bookingRange : null,
		isCustomBooking : false,
		state : null
	};

	labels = {
		GC_CVA_Filters,
		GC_CVA_Customer_Name,
		GC_CVA_Preventative_Maint,
		GC_CVA_Dealer_Labor,
		GC_CVA_All_Dealer_Labor_Options,
		GC_CVA_Dealer_Labor_Included,
		GC_CVA_Dealer_Labor_Not_Included,
		GC_CVA_Created_Date,
		GC_CVA_Start_Date,
		GC_CVA_End_Date,
		GC_CVA_Custom_Created_Date_Range,
		GC_CVA_Serial_Number,
		GC_CVA_SerialMismatch_Message,
		GC_CVA_Type,
		GC_CVA_Apply,
		GC_CVA_Reset,
		GC_CVA_Interval,
		GC_CVA_All_Types,
		GC_CVA_All_States,
		GC_CVA_Ship_to_State,
		GC_CVA_Search_Dealer_By_Name
	};

	@track recordTypeId;
	@track typeOptions;
	@track baseIntervalOptions;
	@track intervalSearchData = [];
	@track customerSearchData = [];

	@track hasDefaults = false;
	@track isRendered = false;
	@track hasStates = false;
	@track isCustomBooking = false;

	serialPattern = '^(\\d|\\D){8}$|^(\\d|\\D){17}$';

	@wire(getObjectInfo, { objectApiName: CASE_OBJECT })
    setRecordTypeId({ error, data }){
		if(data){
			const rtis = data.recordTypeInfos;
        	this.recordTypeId = Object.keys(rtis).find(rti => rtis[rti].name === 'Customer Services');
		}
	}

	@wire(getPicklistValues, { recordTypeId: "$recordTypeId", fieldApiName: CVA_INTERVAL_FIELD })
    setTypeOptions({error, data}){
		const typeOptions = [];
		if(data && data.values){
			data.values.forEach((option)=>{
				typeOptions.push({
					label: option.label,
					value: option.value
				});
			});
		}
		typeOptions.sort((a, b)=>{
			if(a.label < b.label) {
				return -1;
			} else if(a.label > b.label) {
				return 1;
			}
			return 0;
		});
		typeOptions.unshift({label: GC_CVA_All_Types, value: 'all'});
		if(data||error){
			this.typeOptions = typeOptions;
			this.renderPage();
		}
	}

	@wire(getPicklistValues, { recordTypeId: "$recordTypeId", fieldApiName: SUB_TYPE_1_FIELD })
	baseIntervalOptions; // store interval values from Sub_Type_1__c picklist

	@wire(getSetting, {type : "Setting", subType : "OpenIntervalFilterDefaults", apexClass : null})
	defaultFilterSettings({ error, data }) { 
		if(data){
			const filterSettings = JSON.parse(data);
			if(filterSettings){
				for(var key in filterSettings){
					this.defaults[key] = filterSettings[key];
				}
			}
			this.hasDefaults = true;
			this.renderPage();
		} else if(error){
			this.hasDefaults = true;
			this.renderPage();
		}
	}
	
    get bookingOptions() {
		return filterUtil.getBookingOptions();
	}

	get maintOptions() {
		return filterUtil.getMaintOptions();
	}

	get dealerLaborOptions() {
		return [
			{label: GC_CVA_All_Dealer_Labor_Options, value: 'all'},
			{label: GC_CVA_Dealer_Labor_Included, value: 'included'},
			{label: GC_CVA_Dealer_Labor_Not_Included, value: 'not included'}
		];
	}
	/*get stateOptions() {
		console.log('inside get state options ' + this.stateOptionsInit);
		return this.stateOptionsInit;
		
	}*/
	connectedCallback(){
		this.stateOptions = [{label: GC_CVA_All_States, value: 'all'}];
		getUsStates().then((result) => {
			if(result && result.length){
				result.forEach((row) => {
					this.stateOptions.push({label: row, value: row});
				});
				this.StateOptionsLoaded = true;
			}
        })
		.catch((error)=>{

		})
		.finally(() => {
			this.hasStates = true;
			this.renderPage();
		});
		loadStyle(this, GC_CVA_CSS + '/gcCvaManageContracts.css');
	}

	renderedCallback(){
		this.renderPage();
	}
	
	renderPage(){
		if(!this.isRendered && this.hasDefaults && this.baseIntervalOptions && this.typeOptions && this.hasStates){
			this.isRendered = true;
			this.initSearch();
            this.getResults();
		}
	}
	
	updateValue(event){
		let name = event.target.name;
		let value = event.target.value;
		if(value === "" || value === 'all') value = null;
		this.searchParams[name] = value;
	}
	

	// start date range functions

	setBookingDates(bookingDateRange){
		const evt = {
			target : {
				value: bookingDateRange
			}
		};
		this.updateBookingDates(evt);
	}

	updateBookingDates(event) {
		const result = filterUtil.updateBookingDatesForFilter(event);
		this.startDate = result.startDate;
		this.endDate = result.endDate;
		this.bookingRange = result.bookingRange;
		this.searchParams.startDate = result.startDate;
		this.searchParams.endDate = result.endDate;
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

	// end date range functions

	// start interval search functions

	handleIntervalSearch(event){
		const intervalOptions = [];
		const searchString = event.detail.searchString;
		const { error, data } = this.baseIntervalOptions;
		if(searchString!==null && searchString!=undefined && searchString!=""){
			if(data && data.values){
				data.values.forEach((option)=>{
					let containsValue = false;
					if(option.label.startsWith(searchString) || option.value.startsWith(searchString)){
						containsValue = true;
					}
					if(!containsValue){
						option.label.split(" ").forEach((opt)=>{
							if(opt!==undefined && opt!==null){
								opt = opt.trim();
								if(opt.trim().startsWith(searchString)){
									containsValue = true;
								}
							}
						});
						option.value.split(" ").forEach((opt)=>{
							if(opt!==undefined && opt!==null){
								opt = opt.trim();
								if(opt.trim().startsWith(searchString)){
									containsValue = true;
								}
							}
						})
					}
					if(containsValue){
						intervalOptions.push({
							Id: option.value,
							Name: option.value,
							Lines: [option.label]
						});
					}
				});
			}
		}
		this.intervalSearchData = intervalOptions;
	}

	handleIntervalSuggestion(event){
		let interval = event.detail.recordId;
		this.searchParams.interval = interval;
		this.suggestionFields.interval = event.detail;
		this.intervalSearchData = [];
	}

	handleIntervalClear(event){
		this.searchParams.interval = null;
		this.suggestionFields.interval = null;
		this.intervalSearchData = [];
	}

	// end interval search functions

	// start serial number search functions

	handleSerialNumberSearch(event){
		let serialNumber = event.detail.value;
		this.searchParams.serialNumber = serialNumber;
	}

	handleSerialNumberClear(event){
		this.searchParams.serialNumber = null;
	}

	// end serial number search functions

	// start customer search functions

	async handleCustomerSearch(event){
		this.customerSearchData = await filterUtil.handleCustomerSearchForFilter(event);
	}

	handleCustomerSuggestion(event){
		let customer = event.detail.recordId;
		this.searchParams.customerId = customer;
		this.suggestionFields.customerId = event.detail;
		this.customerSearchData = [];
	}

	handleCustomerClear(event){
		this.searchParams.customerId = null;
		this.suggestionFields.customerId = null;
		this.customerSearchData = [];
	}

	// end customer search functions

	initSearch(){
		const prelimFilters = JSON.parse(JSON.stringify(this.prelimFilters));
		this.clearSearch();
		for(let param in this.searchParams){
			if(this.hasValue(prelimFilters[param])){
				if(this.suggestionFields.hasOwnProperty(param)){
					if(typeof prelimFilters[param]==="object"){
						this.searchParams[param] = prelimFilters[param].recordId;
						this.suggestionFields[param] = JSON.parse(JSON.stringify(prelimFilters[param]));
					}
				} else {
					this.searchParams[param] = prelimFilters[param];
				}
			}
		}
		if(prelimFilters.isCustomBooking && this.searchParams.startDate && this.searchParams.endDate){
			this.isCustomBooking = true;
			this.startDate = prelimFilters.startDate;
			this.endDate = prelimFilters.endDate;
			this.searchParams.startDate = this.startDate;
			this.searchParams.endDate = this.endDate;
		} else if(prelimFilters.hasOwnProperty('bookingRange') && this.hasValue(prelimFilters.bookingRange)){
			this.isCustomBooking = false;
			this.setBookingDates(prelimFilters.bookingRange);
			this.searchParams.startDate = this.startDate;
			this.searchParams.endDate = this.endDate;
		}
		this.prelimFiltersSet = true;
		this.setSearchValues(this.searchParams, false);
		this.error = undefined;
		this.isLoaded = true;
		this.isBlankDataFound = true;
		this.handleCustomerRendered();
		this.handleIntervalRendered();
		this.handleDealerRendered();
	}


	// start button functions
	
	resetSearch(){
		this.clearSearch();
		this.setSearchValues(this.defaults, true);
		this.setBookingDates(this.defaults.bookingRange);
		this.isCustomBooking = false;
		this.error = undefined;
		this.isLoaded = true;
		this.isBlankDataFound = true;
		this.getResults();
	}

	clearSearch(){
		this.setBookingDates(this.defaults.bookingRange);
		this.searchParams = {
			dealerId : (this.isDealer) ? this.dealerId : null,
			customerId : null,
			serialNumber : null,
			preventMaint : this.defaults.preventMaint,
			type : this.defaults.type,
			dealerLabor : this.defaults.dealerLabor,
			interval : null,
			startDate : this.startDate,
			endDate : this.endDate,
			state : this.defaults.state
		};
	}

	setSearchValues(searchValues, clearSelections){
		if(this.template && this.prelimFiltersSet){
			if(clearSelections){
				this.template.querySelectorAll('c-gc-_-c-v-a-_-generic-suggestion-field').forEach((child)=>{
					child.clearInput();
				});
				
				this.template.querySelectorAll('lightning-input').forEach(element => {
					if(element.type === 'checkbox'  || element.type === 'checkbox - button'){
						element.checked = false;
					}else{
						element.value = null;
					}
					
				});
		
			}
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
					if(input.name === 'serialNumber'){
						this.serialNumber = searchValues[input.name];
					}
				}
			});
		}
	}

    getResults(){
		const serialInput = this.template.querySelector('.serial-input');
		if(serialInput!==undefined && serialInput!==null){
			const isValid = this.template.querySelector('.serial-input').reportValidity();
			if(isValid){
				const params = {};
				for(let param in this.searchParams){
					params[param] = this.searchParams[param];
				}
				params.customerId = this.suggestionFields.customerId;
				params.interval = this.suggestionFields.interval;
				params.dealerId = this.suggestionFields.dealerId;
				params.bookingRange = this.bookingRange;
				params.isCustomBooking = this.isCustomBooking;
				params.timestamp = new Date().toISOString(); // force a reload
				const sendFilters = new CustomEvent("update", { 
					detail: {
						filters : params
					}
				});
				this.dispatchEvent(sendFilters);
			}
		}
	}

	handleCustomerRendered() {
		if (this.template && this.suggestionFields.customerId) {
			this.template
				.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
				.forEach((child) => {
					if (child.dataset && child.dataset.context === "customer") {
						const evt = {
							detail: {
								value: this.suggestionFields.customerId.fieldValue,
								locked: false
							}
						};
						child.setValue(evt);
					}
				})
			;
		}
	}
	
	handleIntervalRendered() {
		if (this.template && this.suggestionFields.interval) {
			this.template
				.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
				.forEach((child) => {
					if (child.dataset && child.dataset.context === "interval") {
						const evt = {
							detail: {
								value: this.suggestionFields.interval.fieldValue,
								locked: false
							}
						};
						child.setValue(evt);
					}
				})
			;
		}
	}
	
	hasValue(value){
		return value!==undefined && value!==null && value!=="";
	}
	//Start--Added for the new dealer search box functinality
	async handleDealerSearch(event){
		this.dealerSearchData = await filterUtil.handleDealerSearchForFilter(event);
	}
    handleDealerSuggestion(event){
		let recordId = event.detail.recordId;
		let fieldValue = event.detail.fieldValue;
		this.dealerId = recordId;
		this.searchParams.dealerId = recordId;
		this.suggestionFields.dealerId = event.detail;
		this.dealerSearchData = [];
    }
    handleDealerClear(event){
		this.dealerId = null;
		this.searchParams.dealerId = null;
		this.suggestionFields.dealerId = null;
		this.dealerSearchData = [];
	}

	/* get showIntervals(){
		return this.prelimFiltersSet && (this.isDealer || this.dealerId!=null);
	} */
		handleDealerRendered() {
			if (this.template && this.suggestionFields.dealerId && this.suggestionFields.dealerId.recordId) {
				this.template
					.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
					.forEach((child) => {
						if (child.dataset && child.dataset.context === "dealer") {
							const evt = {
								detail: {
									value: this.suggestionFields.dealerId.fieldValue,
									locked: false
								}
							};
							child.setValue(evt);
						}
					})
				;
			}
		}
	//END---Added for the new dealer search box functinality
	// end button functions

	get customBookingCheckboxClass(){
		let className = "slds-col filter-checkbox";
		if(this.isInternal){
			className += " for-internal";
		}
		return className;
	}
}