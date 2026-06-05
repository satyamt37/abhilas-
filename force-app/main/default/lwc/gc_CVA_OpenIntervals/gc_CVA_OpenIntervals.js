import { LightningElement, api, track } from 'lwc';
import {NavigationMixin} from "lightning/navigation";
import getOpenIntervals from "@salesforce/apex/GC_CVA_OpenIntervalsController.getOpenIntervals";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getSettingList from '@salesforce/apex/GC_CVA_Utilities.getSettingList';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import { filterUtil } from 'c/gc_CVA_Utilities';

import GC_CVA_Search_Dealer_By_Name from "@salesforce/label/c.GC_CVA_Search_Dealer_By_Name";
import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import status_label from "@salesforce/label/c.GC_CVA_Status_Label";
import cust_name_label from "@salesforce/label/c.GC_CVA_Customer_Name";
import dealer_name_label from "@salesforce/label/c.GC_CVA_Dealer_Name";
import model_label from "@salesforce/label/c.GC_CVA_Model";
import GC_CVA_Type from "@salesforce/label/c.GC_CVA_Type";
import serial_num_label from "@salesforce/label/c.GC_CVA_Serial_Number";
import interval_label from "@salesforce/label/c.GC_CVA_Interval";
import open_label from "@salesforce/label/c.GC_CVA_Open";
import new_label from "@salesforce/label/et4ae5.new";
import past_due_label from "@salesforce/label/c.GC_CVA_Past_Due";
import extended_label from "@salesforce/label/c.GC_CVA_Extended";
import expires_soon_label from "@salesforce/label/c.GC_CVA_Expires_Soon";
import open_intervals_label from "@salesforce/label/c.GC_CVA_Open_Service_Intervals_Tile";
import digital_services_label from "@salesforce/label/c.GC_CVA_Digital_Services";
import dealer_labor_label from "@salesforce/label/c.GC_CVA_Dealer_Labor";
import current_hours_label from "@salesforce/label/c.GC_CVA_Current_Hours";
import batch_reimbursement_label from "@salesforce/label/c.GC_CVA_BatchReimbursement";
import fulfilled_label from '@salesforce/label/c.GC_CVA_Fulfilled';
import GC_CVA_Dealer_Code from '@salesforce/label/c.GC_CVA_Dealer_Code';
import GC_CVA_Days_Open from '@salesforce/label/c.GC_CVA_Days_Open';
import GC_CVA_New_or_Used from "@salesforce/label/c.GC_CVA_New_or_Used";
import GC_CVA_Main_CVA_Contact_Name from "@salesforce/label/c.GC_CVA_Main_CVA_Contact_Name";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Ship_To from "@salesforce/label/c.GC_CVA_Ship_To";
import GC_CVA_PM_Type from "@salesforce/label/c.GC_CVA_PM_Type";
import GC_CVA_Standard_Reimbursement_Amount_for_Interval from "@salesforce/label/c.GC_CVA_Standard_Reimbursement_Amount_for_Interval";
import Not_Reporting from "@salesforce/label/c.GC_CVA_Not_Reporting";
import pm_label from "@salesforce/label/c.GC_CVA_Preventative_Maint";

const COLUMNS = [
	{label: serial_num_label, fieldName: 'serialNumber', type: 'button', sortable: true, initialWidth: 110, typeAttributes: {label: { fieldName: 'serialNumber' }, variant: 'base'}},
	{label: model_label, fieldName: 'model', type: 'text', initialWidth: 80, sortable: true},
	{label: interval_label, fieldName: 'interval', type: 'text', sortable: true, initialWidth: 80, cellAttributes: { alignment: 'right' }},
	{label: pm_label, fieldName: 'pmtype', type:'text', initialWidth: 110, sortable: true},
	{label: GC_CVA_Type, fieldName: 'type', type:'text', initialWidth: 80, sortable: true},
	// {label: status_label, fieldName: 'caseStatus', type: 'text', initialWidth: 110, sortable: true},
	{label: GC_CVA_Days_Open, fieldName: 'daysOpen', type:'text', sortable: true, cellAttributes: { alignment: 'right' }},
	{label: fulfilled_label, fieldName: 'fulfilled', type: 'text', sortable: true},
	{label: cust_name_label, fieldName: 'customerName', type: 'text', sortable: true, initialWidth: 150, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
	{label: dealer_name_label, fieldName: 'dealerName', type: 'text', sortable: true, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
	//{label: digital_services_label, fieldName: 'digitalServices', type: 'text', sortable: true, cellAttributes: {class: 'slds-large-size'}},
    {label: dealer_labor_label, fieldName: 'dealerLabor', type: 'text', sortable: true },
	{label: current_hours_label, fieldName: 'currentHours',  sortable: true , cellAttributes: { alignment: 'right' }}
 ];

 const EXPORT_COLUMNS = [
	{label: serial_num_label, fieldName: 'serialNumber', type: 'button', sortable: true, initialWidth: 110, typeAttributes: {label: { fieldName: 'serialNumber' }, variant: 'base'}},
	{label: model_label, fieldName: 'model', type: 'text', initialWidth: 80, sortable: true},
	{label: GC_CVA_New_or_Used, fieldName: 'agreementType', type: 'text', initialWidth: 80, sortable: true},
	{label: interval_label, fieldName: 'interval', type: 'text', sortable: true, initialWidth: 80, cellAttributes: { alignment: 'right' }},
	{label: GC_CVA_Type, fieldName: 'type', type:'text', initialWidth: 80, sortable: true},
	{label: GC_CVA_PM_Type, fieldName: 'pmtype', type:'text', initialWidth: 80, sortable: true},
	{label: GC_CVA_Standard_Reimbursement_Amount_for_Interval, fieldName: 'reimbursementAmount', type:'text', initialWidth: 80, sortable: true},
	{label: digital_services_label, fieldName: 'digitalServices', type:'text', initialWidth: 80, sortable: true},
	{label: GC_CVA_Days_Open, fieldName: 'daysOpen', type:'text', sortable: true, cellAttributes: { alignment: 'right' }},
	{label: fulfilled_label, fieldName: 'fulfilled', type: 'text', sortable: true},
	{label: cust_name_label, fieldName: 'customerName', type: 'text', sortable: true, initialWidth: 150, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
	{label: GC_CVA_Main_CVA_Contact_Name, fieldName: 'contactName', type:'text', initialWidth: 80, sortable: true},
	
	{label: GC_CVA_Phone, fieldName: 'contactPhone', type:'text', sortable: true},
	{label: GC_CVA_Email, fieldName: 'contactEmail', type:'text', sortable: true},
	{label: GC_CVA_Ship_To, fieldName: 'shipTo', type:'text', sortable: true},

	{label: dealer_name_label, fieldName: 'dealerName', type: 'text', sortable: true, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
    {label: dealer_labor_label, fieldName: 'dealerLabor', type: 'text', sortable: true },
	{label: current_hours_label, fieldName: 'currentHours',  sortable: true , cellAttributes: { alignment: 'right' }}
 ];

export default class Gc_CVA_OpenIntervals extends NavigationMixin(LightningElement) {
    placeholder = GC_CVA_Search_Dealer_By_Name;
    @api searchPlaceholderLabel = search_value_label;
	batchReimbursement = batch_reimbursement_label;
    @api isLoaded = false;
    @api loadSpinners = false;
    loadSpinners = true;
    @api isSearch;
    @api isBlankDataFound;
    @api setFlag;
	@api openIntervalsLabel = open_intervals_label;
    showHeaderButton = "false";
    isSearch = true;
    setFlag = true;
    dealerName;
	showIntervals = false;
    //columns = COLUMNS;
	@track columns = COLUMNS;
	@track csvColumns = EXPORT_COLUMNS;
    data = [];
    error = [];
    exportFilename = "openIntervals";
    dealerId = null;
	selectedcaseId = null;
	isDealer = false;
	isInternal = false;
	detailPageApiName = 'GC_CVA_OpenInterval_Detail__c';
	caseId;
	showBatchReimbursementModal = false;
    itemsToDisplayPerPage = 25;

	cookieName = 'OpenIntervalFilters';
	suggestionFields = {
		customerId : null,
		dealerId : null,
		interval : null
	}
	
	prelimFilters;
	prelimFiltersSet = false;

	@track devOrgs = [];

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
			}
		} else {
			this.setSearchFilterCookie(); // clear our cookie
		}
		this.prelimFiltersSet = true;
	}

    connectedCallback(){
        getUserInfo().then((result) => {
			this.isDealer = result.isDealer;
			this.isInternal = result.isInternal;
			if(this.isDealer){
                this.dealerName = result.dealerName;
                let columns = [];
               
                this.columns.filter(column => column.fieldName !== 'dealerName').forEach((column)=> columns.push(column));
                    /*if(column.fieldName!='dealerName'){
                        columns.push(column);
                    } else {
                        columns.push({
                            label: GC_CVA_Dealer_Code,
                            fieldName: 'dealerCode',
                            type: 'text',
                            sortable: true,
                            wrapText: true,
                            cellAttributes: {class: 'slds-large-size'}
                        })
                    }
                });*/
                this.columns = columns;
            }
			let csvColumns = [];
			this.csvColumns.forEach((column)=>{
				if(column.fieldName!='dealerName'){
					csvColumns.push(column);
				} else {
					csvColumns.push({
						label: GC_CVA_Dealer_Code, 
						fieldName: 'dealerCode', 
						type: 'text', 
						sortable: true, 
						wrapText: true, 
						cellAttributes: {class: 'slds-large-size'}
					})
				}
			});
			this.csvColumns = csvColumns;
			this.showIntervals = true;
        });
		getSettingList({type : "Setting", subType : "FilterDevOrg", apexClass : null})
		.then((result)=>{
			if(result){
				this.devOrgs = JSON.parse(JSON.stringify(result));
			}
		})
		.catch((error)=>{

		})
		.finally(()=>{
			this.getPrelimSearchParams();
		})
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
    }

	loadIntervals(event){
		this.isLoaded = false;
		const searchParams = this.setSearchFilterCookie(event.detail.filters); // set the search filter cookie to match current selections
		getOpenIntervals({params : searchParams})
		.then((data) =>{
			let currentData = [];
			if(data && data.length){
				data.forEach((row) => {
					let daysOpen = parseFloat(this.getValue(row.Record.Case_Age_Days__c));
					if(isNaN(daysOpen)){
						daysOpen = 0;
					}
					daysOpen = Math.floor(daysOpen);
					let rowData = {
						id: row.Record.Id,
						customerName: this.getValue(row.Record.Account.Name),
						daysOpen: daysOpen
					};
					
					if(! this.isDealer && row.Record.Dealer_Name__r){
						rowData.dealerName = this.getValue(row.Record.Dealer_Name__r.Name);	
					}

					if(this.isDealer){
						rowData.dealerCode = this.getValue(row.Record.CVA_Dealer_Code__c);
					}

					rowData.caseId = rowData.id;
					
					rowData.contactName = (this.getValue(row.FirstName) + " " + this.getValue(row.LastName)).trim();
					rowData.contactPhone = this.getValue(row.Phone);
					rowData.contactEmail = this.getValue(row.Email);
					rowData.shipTo = (this.getValue(row.Record.Account.Account_Ship_To_Address1__c) + " " + this.getValue(row.Record.Account.Account_Ship_To_City__c) + " " + this.getValue(row.Record.Account.Account_Ship_To_State_Province__c) + " " + this.getValue(row.Record.Account.Account_Ship_To_Zip_Postal_Code__c)).concat();
					
					if(row.Record.Fulfilled__c){
						rowData.fulfilled = this.getValue(row.Record.Fulfilled__c);
						if(rowData.fulfilled == true){
							rowData.fulfilled = 'Yes';
						}
						else{
							rowData.fulfilled = ' ';
						}

					}
					if(row.Record.CVA_Interval__c){
						rowData.type = this.getValue(row.Record.CVA_Interval__c);
					}
				
					if(row.Record.CaseContracts__r){
						rowData.dealerLabor = this.getValue(row.Record.CaseContracts__r[0].Contract__r.Dealer_Labor__c);
						if(rowData.dealerLabor == true){
							rowData.dealerLabor = 'Yes';
						}
						else{
							rowData.dealerLabor = '';
						}		
					}
					if(row.Record.Preventative_Maintenance__r){
						rowData.reimbursementAmount = this.getValue(row.Record.Preventative_Maintenance__r.Cost__c);
					}
					
					
					//If no assests associated with the case, put empty strings in those columns
					if(row.Record.CaseAssets__r) {	
						rowData.model = this.getValue(row.Record.CaseAssets__r[0].Asset__r.Model__c);	
						rowData.serialNumber = this.getValue(row.Record.CaseAssets__r[0].Asset__r.SerialNumber__c);
						rowData.digitalServices = this.getValue(row.Record.CaseAssets__r[0].Asset__r.Digital_Services__c);
						let currenthrs = this.getValue(row.Record.CaseAssets__r[0].Asset__r.Current_Hours__c);
						if(currenthrs){
							rowData.currentHours = Math.round(currenthrs);
						}else{
							rowData.currentHours = Not_Reporting;
						}
						
						rowData.agreementType = this.getValue(row.Record.CaseAssets__r[0].Asset__r.Agreement_Type__c);
						rowData.pmtype = this.getValue(row.Record.CaseAssets__r[0].Asset__r.Preventative_Maintenance__c);
						
					} else {
						rowData.model = '';
						rowData.serialNumber = '';
						//rowData.currentHours = '';
						rowData.digitalServices = '';
						rowData.pmType = '';
					}
	
					//check whether or not the interval is a number for sorting purposes
					if(Number.isFinite(Number(this.getValue(row.Record.Sub_Type_1__c)))) {
						if(Number(this.getValue(row.Record.Sub_Type_1__c)) == 0) {
							rowData.interval = '';
						} else {
							rowData.interval = Number(this.getValue(row.Record.Sub_Type_1__c));
						}
					} else {
						rowData.interval = this.getValue(row.Record.Sub_Type_1__c);
					}

					//set status column using labels so they can be translated
					switch (row.Record.CVA_Case_Status__c) {
						case 'Open':
							rowData.caseStatus = open_label;
							break;
						case 'Extended':
							rowData.caseStatus = extended_label;
							break;
						case 'Expires Soon':
								rowData.caseStatus = expires_soon_label;
								break;
						case 'Past Due':
							rowData.caseStatus = past_due_label;
							break;
						case 'New':
							rowData.caseStatus = new_label;
							break;
						default:
							rowData.caseStatus = '';
					}

					currentData.push(rowData);
				});
			}
			// console.log('currentData', currentData);
			// console.log('columns', this.columns);
			this.data = currentData;
			this.error = undefined;
			this.isLoaded = true;
			this.isBlankDataFound = false;
		 })
		
		.catch((error) => {
		  if(error) {
				this.error = error;
				this.data = undefined;
				this.isLoaded = true;
				this.isBlankDataFound = true;
				//console.log(error);
			}
		});
		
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

	openBatchReimbursement(){
		this.showBatchReimbursementModal = true;
	}

	closeBatchReimbursement(){
		this.showBatchReimbursementModal = false;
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

	setSearchFilterCookie(searchParams){
		let encodedValue = "";
		let dt = new Date;
		dt.setMinutes(dt.getMinutes()+20); // set expiration for 20 minutes from now
		let expires = dt.toUTCString();
		let domain = window.location.host;
		let path = "/";
		const skippedParams = [
			'bookingRange',
			'isCustomBooking',
			// 'dealerId'
		];
		const updatedCriteria = {
			// dealerId : this.dealerId
		};
		const cookieValue = {};
		if(searchParams){
			cookieValue.bookingRange = searchParams.bookingRange; // include the currently selected booking range
			cookieValue.isCustomBooking = searchParams.isCustomBooking; // include the custom booking flag
			for(let param in searchParams){
				if(['startDate','endDate'].includes(param) && ! searchParams.isCustomBooking){ 
					// don't store the start/end dates in the cookie unless this is a custom booking
				} else if(!skippedParams.includes(param)) {
					cookieValue[param] = searchParams[param];
				}
				if(!skippedParams.includes(param)){
					if(this.suggestionFields.hasOwnProperty(param)){
						const suggestion = JSON.parse(JSON.stringify(searchParams[param]));
						if(this.hasValue(suggestion) && typeof suggestion==="object" && this.hasValue(suggestion.recordId)){
							cookieValue[param] = btoa(JSON.stringify(suggestion)); // base-64 encode ids
							updatedCriteria[param] = suggestion.recordId;
						} else {
							cookieValue[param] = null;
							updatedCriteria[param] = null;
						}
					} else {
						updatedCriteria[param] = searchParams[param];
					}
				}
			}
		}
		
		if(this.shouldSetCookie){
			/*const dealerIdObject = {
				recordId : this.dealerId,
				fieldValue : this.dealerName
			};
			cookieValue.dealerId = btoa(JSON.stringify(dealerIdObject)); // base-64 encode ids*/
			encodedValue = btoa(JSON.stringify(cookieValue)); // base64-encode the whole cookie value
		} else {
			expires = "Thu, 01 Jan 1970 00:00:01 GMT"; // set expiration in past to clear cookie
		}
		document.cookie = this.cookieName + "=" + encodedValue + "; path=" + path + "; domain= " + domain + "; samesite=strict; expires=" + expires + "; secure";
		return updatedCriteria;
	}

	get shouldSetCookie(){
		return filterUtil.shouldSetCookie(this.devOrgs);
	}
}