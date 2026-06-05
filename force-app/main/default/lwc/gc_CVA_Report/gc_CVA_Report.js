import { LightningElement, api, track } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { filterUtil, openIntervalsUtil, manageContractsUtil } from 'c/gc_CVA_Utilities';
import getOpenIntervals from "@salesforce/apex/GC_CVA_OpenIntervalsController.getOpenIntervals";
import getContracts from "@salesforce/apex/GC_CVA_ManageContractsController.getContracts";
import { NavigationMixin } from 'lightning/navigation';
import GC_CVA_Unable_to_Load_Report from '@salesforce/label/c.GC_CVA_Unable_to_Load_Report';
import GC_CVA_Export_To_Spreadsheet from "@salesforce/label/c.GC_CVA_Export_To_Spreadsheet";
import ExcelDownload from '@salesforce/resourceUrl/ExcelDownload';
import GC_CVA_Contract_Status from "@salesforce/label/c.GC_CVA_Contract_Status";


/* reimbursement reports */
import getReimbursementReport from "@salesforce/apex/GC_CVA_ReportController.getReimbursementReport";
import GC_CVA_Case_Number from "@salesforce/label/c.GC_CVA_Case_Number";
import GC_CVA_Reimbursment_Status from "@salesforce/label/c.GC_CVA_Reimbursment_Status";
import GC_CVA_Reimbursement_Date from "@salesforce/label/c.GC_CVA_Reimbursement_Date";
import GC_CVA_Created_Date from "@salesforce/label/c.GC_CVA_Created_Date";
import GC_CVA_Created_By from "@salesforce/label/c.GC_CVA_Created_By";
import GC_CVA_Sub_Type from "@salesforce/label/c.GC_CVA_Sub_Type";
import GC_CVA_Sub_Type_1 from "@salesforce/label/c.GC_CVA_Sub_Type_1";
import GC_CVA_Interval_Name from "@salesforce/label/c.GC_CVA_Interval_Name";
import GC_CVA_Fulfillment_Ending_Hours from "@salesforce/label/c.GC_CVA_Fulfillment_Ending_Hours";
import GC_CVA_Dealer_Invoice_Number from "@salesforce/label/c.GC_CVA_Dealer_Invoice_Number";
import GC_CVA_Reimbursement_Processed from "@salesforce/label/c.GC_CVA_Reimbursement_Processed";
import GC_CVA_Reimbursement_Amount from "@salesforce/label/c.GC_CVA_Reimbursement_Amount";
import GC_CVA_Completion_Date from "@salesforce/label/c.GC_CVA_Completion_Date";
import GC_CVA_Preventative_Maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import GC_CVA_Interval_Sequence from "@salesforce/label/c.GC_CVA_Interval_Sequence";
import GC_CVA_Dealer_Invoice_Amount from "@salesforce/label/c.GC_CVA_Dealer_Invoice_Amount";
import GC_CVA_PM_Name from "@salesforce/label/c.GC_CVA_PM_Name";


/* machine connectivity reports*/
import getMachineConnectivityReport from "@salesforce/apex/GC_CVA_ReportController.getMachineConnectivityReport";
import GC_CVA_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_Dealer_Code from "@salesforce/label/c.GC_CVA_Dealer_Code";
import GC_CVA_Dealer_Name from "@salesforce/label/c.GC_CVA_Dealer_Name";
import GC_CVA_Contract_Number from "@salesforce/label/c.GC_CVA_Contract_Number";
import GC_CVA_Account_Name from "@salesforce/label/c.GC_CVA_Account_Name";
import GC_CVA_Agreement_Type from "@salesforce/label/c.GC_CVA_Agreement_Type";
import GC_CVA_Connectivity_Device from "@salesforce/label/c.GC_CVA_Connectivity_Device";
import GC_CVA_Machine_Status_TimeStamp from "@salesforce/label/c.GC_CVA_Machine_Status_TimeStamp";
import GC_CVA_Location from "@salesforce/label/c.GC_CVA_Location";

const PENDING_COLUMNS = [
	{label: GC_CVA_Serial_Number, fieldName: 'serialNumber', fieldPath: 'Serial_Number__c', type: 'text'},
	{label: GC_CVA_Dealer_Code, fieldName: 'dealerCode', fieldPath: 'Case_ID__r.Dealer_Code__c', type: 'text'},
	{label: GC_CVA_Dealer_Name, fieldName: 'dealerName', fieldPath: 'Case_ID__r.Dealer_Name__r.Name',  type: 'text'},
	{label: GC_CVA_Case_Number, fieldName: 'caseNumber', fieldPath: 'Case_ID__r.CaseNumber', type: 'text'},
	{label: GC_CVA_Reimbursment_Status, fieldName: 'reimbursementStatus', fieldPath: 'Case_ID__r.CVA_Reimbursement_Status__c', type: 'text'},
	{label: GC_CVA_Created_Date, fieldName: 'createdDate', fieldPath: 'CreatedDate', type: 'text'},
	{label: GC_CVA_Account_Name, fieldName: 'accountName', fieldPath: 'Case_ID__r.Account.Name', type: 'text'},
	{label: GC_CVA_Sub_Type, fieldName: 'subType', fieldPath: 'Case_ID__r.Sub_Type__c', type: 'text'},
	{label: GC_CVA_Interval_Name, fieldName: 'intervalName', fieldPath: 'Interval_Name__c', type: 'text'},
	{label: GC_CVA_Sub_Type_1, fieldName: 'subType1', fieldPath: 'Case_ID__r.Sub_Type_1__c', type: 'text'},
	{label: GC_CVA_Fulfillment_Ending_Hours, fieldName: 'endingHours', fieldPath: 'Fulfillment_Ending_Hours__c', type: 'text'},
	{label: GC_CVA_Dealer_Invoice_Number, fieldName: 'invoiceNumber', fieldPath: 'Dealer_Invoice_Number__c', type: 'text'},
	{label: GC_CVA_Reimbursement_Amount, fieldName: 'reimbursementAmount', fieldPath: 'Reimbursement_Amount__c', type: 'text'},
	{label: GC_CVA_Created_By, fieldName: 'createdBy', fieldPath: 'CreatedBy.Name', type: 'text'},
	{label: GC_CVA_Reimbursement_Processed, fieldName: 'reimbursementProcessed', fieldPath: 'Reimbursement_Processed__c', type: 'boolean'},
];

const REIMBURSEMENT_COLUMNS = [
	{label: GC_CVA_Serial_Number, fieldName: 'serialNumber', fieldPath: 'Asset__r.SerialNumber__c', type: 'text'},
	{label: GC_CVA_Dealer_Code, fieldName: 'dealerCode', fieldPath: 'Cases__r[0].Dealer_Code__c', type: 'text'},
	{label: GC_CVA_Dealer_Name, fieldName: 'dealerName', fieldPath: 'Cases__r[0].Dealer_Name__r.Name', type: 'text'},
	{label: GC_CVA_Dealer_Invoice_Number, fieldName: 'invoiceNumber', fieldPath: 'Dealer_Invoice_Number__c', type: 'text'},
	{label: GC_CVA_Completion_Date, fieldName: 'completionDate', fieldPath: 'Completion_Date__c', type: 'text'},
	{label: GC_CVA_Reimbursement_Date, fieldName: 'reimbursementDate', fieldPath: 'Reimbursement_Date__c', type: 'text'},
	{label: GC_CVA_Contract_Number, fieldName: 'contractNumber', fieldPath: 'Asset__r.Contract_Number_Formula__c', type: 'text'},
	{label: GC_CVA_Account_Name, fieldName: 'accountName', fieldPath: 'Cases__r[0].Account.Name', type: 'text'},
	{label: GC_CVA_Interval_Sequence, fieldName: 'intervalSequence', fieldPath: 'Interval_Sequence__c', type: 'text'},
	{label: GC_CVA_Dealer_Invoice_Amount, fieldName: 'invoiceAmount', fieldPath: 'Dealer_Invoice_Amount__c', type: 'text'},
	{label: GC_CVA_Agreement_Type, fieldName: 'agreementType', fieldPath: 'Asset__r.Agreement_Type__c', type: 'text'},
	{label: GC_CVA_PM_Name, fieldName: 'pmName', fieldPath: 'Name', type: 'text'},
	{label: GC_CVA_Preventative_Maint, fieldName: 'preventMaint', fieldPath: 'Asset__r.Preventative_Maintenance__c', type: 'text'},
];

const CONNECTIVITY_COLUMNS = [
	{label: GC_CVA_Serial_Number, fieldName: 'serialNumber', fieldPath: 'SerialNumber__c', type: 'text'},
	{label: GC_CVA_Dealer_Code, fieldName: 'dealerCode', fieldPath: 'Contract_Number__r.Dealer_Code__c', type: 'text'},
	{label: GC_CVA_Dealer_Name, fieldName: 'dealerName', fieldPath: 'Contract_Number__r.Dealer_Name__r.Name', type: 'text'},
	{label: GC_CVA_Contract_Number, fieldName: 'contractNumber', fieldPath: 'Contract_Number__r.Name', type: 'text'},
	{label: GC_CVA_Account_Name, fieldName: 'accountName', fieldPath: 'Contract_Number__r.Account__r.Name', type: 'text'},
	{label: GC_CVA_Agreement_Type, fieldName: 'agreementType', fieldPath: 'Agreement_Type__c', type: 'text'},
	{label: GC_CVA_Connectivity_Device, fieldName: 'connectivityDevice', fieldPath: 'CVA_Connectivity_Device_Formula__c', type: 'text'},
	{label: GC_CVA_Machine_Status_TimeStamp, fieldName: 'machineStatusTimeStamp', fieldPath: 'PL_Machine_Status_TimeStamp__c', type: 'text'},
	{label: GC_CVA_Location, fieldName: 'location', fieldPath: 'Location__c', type: 'text'}
];

export default class Gc_CVA_Report extends NavigationMixin (LightningElement) {
	_report = {};
	@api isDealer = false;
	overrideIsDealer = false;
	@api dealerName;
	@track pathPrefix;
	@track salesforceReportURL;
	endDate = null;

	labels = {
		GC_CVA_Export_To_Spreadsheet
	}

	@api 
	get report(){
		return this._report;
	}

	set report(data){
		this._report = data;
	}

	@track columns = [];
	@track results = [];
	@track reportLoading = false;
	isReport = true;
	ExcelDownload = ExcelDownload;

	connectedCallback(){
		switch (this.report.type) {
			case 'OpenInterval':
				this.columns = openIntervalsUtil.EXPORT_COLUMNS;
				break;
		
			case 'Contract':
				this.columns = JSON.parse(JSON.stringify(manageContractsUtil.EXPORT_COLUMNS));
				if(this.report.filters.includeTerminatedAndExpired){
					this.columns.push(
						{label: GC_CVA_Contract_Status, fieldName: 'contractStatus', sortable: true},
					);
				}
				break;

			case 'Reimbursement':
				if(this.report.filters.isPending){
					this.columns = PENDING_COLUMNS;
				} else {
					this.columns = REIMBURSEMENT_COLUMNS;
				}
				break;

			case 'MachineConnectivity':
				this.columns = CONNECTIVITY_COLUMNS;
				break;
		}
	}

	get filters(){
		const filters = {};
		if(this.report && this.report.filters){
			for(let key in this.report.filters){
				if(key==='bookingRange'||key==='dateRange'){
					const value = this.report.filters.bookingRange || this.report.filters.dateRange;
					const evnt = {
						target : {
							value : value,
							calendarBased : true
						}
					};
					const result = filterUtil.updateBookingDatesForFilter(evnt);
					filters.startDate = result.startDate;
					filters.endDate = result.endDate;
				} else {
					let val = this.report.filters[key];
					if(val!==null && val!==undefined){
						val = new String(val);
						if(val!=="" && val.toLowerCase()!=="all"){
							filters[key] = this.report.filters[key];
						}
					}
				}
			}
		}
		return filters;
	}

	get linkClass(){
		let classNameString = "slds-m-right_small slds-size_1-of-12 slds-is-relative";
		if(this.reportLoading){
			classNameString += " is-loading";
		}
		return classNameString;
	}

	generateReport(){
		switch (this.report.type) {
			case 'OpenInterval':
				if(this.results && this.results.length){
					this.triggerDownload();
				} else {
					this.reportLoading = true;
					getOpenIntervals({params : this.filters})
					.then((data)=>{
						this.results = openIntervalsUtil.processOpenIntervals(data, this.overrideIsDealer);
						this.triggerDownload();
					})
					.catch((error)=>{
						this.showError(GC_CVA_Unable_to_Load_Report);
					})
					.finally(()=>{
						this.reportLoading = false;
					})
				}
				break;
			
			case 'Contract':
				if(this.results && this.results.length){
					this.triggerDownload();
				} else {
					this.reportLoading = true;
					let data2 = [];
					let firstTime = true;
					let ids = [];
					let records = [];
					this.endDate = null;
					this.getAllContracts(data2, records, ids, firstTime);
				}
				break;
			
			case 'Reimbursement':
				if(this.results && this.results.length){
					this.triggerDownload();
				} else {
					this.reportLoading = true;
					getReimbursementReport({params : this.filters})
					.then((data)=>{
						this.results = this.processReportData(data);
						this.triggerDownload();
					})
					.catch((error)=>{
						this.showError(GC_CVA_Unable_to_Load_Report);
					})
					.finally(()=>{
						this.reportLoading = false;
					})
				}
				break;
			
			case 'MachineConnectivity':
				if(this.results && this.results.length){
					this.triggerDownload();
				} else {
					this.reportLoading = true;
					getMachineConnectivityReport({params : this.filters})
					.then((data)=>{
						this.results = this.processReportData(data);
						this.triggerDownload();
					})
					.catch((error)=>{
						this.showError(GC_CVA_Unable_to_Load_Report);
					})
					.finally(()=>{
						this.reportLoading = false;
					})
				}
				break;
		}
	}
	// Change for US 50767 starts
	getAllContracts(data2, records, ids, firstTime){
		let queryLimit = (this.filters.queryLimit && ! isNaN(this.filters.queryLimit *1)) ? this.filters.queryLimit * 1 : null;
		if(firstTime || (queryLimit != null && data2.length == queryLimit)){
			let filters = JSON.parse(JSON.stringify(this.filters));
			filters.endDate = this.endDate;
			getContracts({params : filters, curtime : Date.now()})
			.then((data)=>{
				data2 = data;
				this.endDate = null;
				data.forEach((row)=>{
					if(!ids.includes(row.Record.Id)){
						ids.push(row.Record.Id);
						records.push(row);
						this.endDate = row.Record.CVA_Booking_Date__c;
					}
				});
				if(queryLimit == null || data.length < queryLimit){
					//this.results = manageContractsUtil.processContracts(records, this.dealerName);
					let processed = manageContractsUtil.processContracts(records, this.dealerName);

					const includeTerminatedAndExpired = !!this.report?.filters?.includeTerminatedAndExpired;
					if (!includeTerminatedAndExpired) {
						processed = processed.filter(r => r.contractStatus && r.contractStatus.toLowerCase() === 'active');
					}

					this.results = processed;
					this.triggerDownload();
					this.reportLoading = false;
					
				} else {
					this.getAllContracts(data2, records, ids, false);
				}
			})
			.catch((error)=>{
				this.showError(GC_CVA_Unable_to_Load_Report);
				this.reportLoading = false;
			})
			.finally(()=>{
				// this.reportLoading = false;
			});
		}
	}
    // Change for US 50767 ends
	triggerDownload(){
		const evt = {
			detail : {
				tableData : this.results
			}
		};
		this.template.querySelector('c-gc-_-c-v-a-_-export').exportReport(evt);
	}

	showError(msg){
		const evt = new ShowToastEvent({
			title: msg,
			variant: 'error',
		});
		this.dispatchEvent(evt);
	}

	get isOpenIntervalReport(){
		return this.report && this.report.type === 'OpenInterval';
	}

	get isContractReport(){
		return this.report && this.report.type === 'Contract';
	}

	get isReimbursementReport(){
		return this.report && this.report.type === 'Reimbursement';
	}

	get isMachineConnectivityReport(){
		return this.report && this.report.type === 'MachineConnectivity';
	}

	processReportData(data){
		const rows = [];
		const fields = this.columns;
		data.forEach((row)=>{
			const rowData = {};
			fields.forEach((field)=>{
				const parts = field.fieldPath.split('.').reverse();
				let valid = true;
				let value = null;
				let data = row;
				while(valid && parts.length){
					let part = parts.pop();
					let isArray = false;
					if(/\[0\]/.test(part)){
						part = part.replace(/\[0\]/,'');
						isArray = true;
					}
					if(data.hasOwnProperty(part)){
						data = data[part];
						if(isArray){
							data = data[0];
						}
						if(!parts.length){
							value = data;
						}
					} else {
						valid = false;
					}
				}
				rowData[field.fieldName] = value;
			});
			rows.push(rowData);
		})
		return rows;
	}
}