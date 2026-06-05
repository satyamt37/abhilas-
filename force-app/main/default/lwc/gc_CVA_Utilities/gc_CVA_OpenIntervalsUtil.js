import serial_num_label from "@salesforce/label/c.GC_CVA_Serial_Number";
import model_label from "@salesforce/label/c.GC_CVA_Model";
import interval_label from "@salesforce/label/c.GC_CVA_Interval";
import GC_CVA_Type from "@salesforce/label/c.GC_CVA_Type";
import GC_CVA_Days_Open from '@salesforce/label/c.GC_CVA_Days_Open';
import fulfilled_label from '@salesforce/label/c.GC_CVA_Fulfilled';
import cust_name_label from "@salesforce/label/c.GC_CVA_Customer_Name";
import dealer_name_label from "@salesforce/label/c.GC_CVA_Dealer_Name";
import dealer_labor_label from "@salesforce/label/c.GC_CVA_Dealer_Labor";
import current_hours_label from "@salesforce/label/c.GC_CVA_Current_Hours";
import Dealer_Comments_label from "@salesforce/label/c.GC_CVA_Dealer_Comments";
import GC_CVA_New_or_Used from "@salesforce/label/c.GC_CVA_New_or_Used";
import GC_CVA_PM_Type from "@salesforce/label/c.GC_CVA_PM_Type";
import GC_CVA_Standard_Reimbursement_Amount_for_Interval from "@salesforce/label/c.GC_CVA_Standard_Reimbursement_Amount_for_Interval";
import digital_services_label from "@salesforce/label/c.GC_CVA_Digital_Services";
import GC_CVA_Main_CVA_Contact_Name from "@salesforce/label/c.GC_CVA_Main_CVA_Contact_Name";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Ship_To from "@salesforce/label/c.GC_CVA_Ship_To";

import open_label from "@salesforce/label/c.GC_CVA_Open";
import new_label from "@salesforce/label/et4ae5.new";
import past_due_label from "@salesforce/label/c.GC_CVA_Past_Due";
import extended_label from "@salesforce/label/c.GC_CVA_Extended";
import expires_soon_label from "@salesforce/label/c.GC_CVA_Expires_Soon";
import Not_Reporting from "@salesforce/label/c.GC_CVA_Not_Reporting";

export const COLUMNS = [
	{label: serial_num_label, fieldName: 'serialNumber', type: 'button', sortable: true, initialWidth: 110, typeAttributes: {label: { fieldName: 'serialNumber' }, variant: 'base'}},
	{label: model_label, fieldName: 'model', type: 'text', initialWidth: 80, sortable: true},
	{label: interval_label, fieldName: 'interval', type: 'text', sortable: true, initialWidth: 80, cellAttributes: { alignment: 'right' }},
	{label: GC_CVA_Type, fieldName: 'type', type:'text', initialWidth: 80, sortable: true},
	{label: GC_CVA_Days_Open, fieldName: 'daysOpen', type:'text', sortable: true, cellAttributes: { alignment: 'right' }},
	{label: fulfilled_label, fieldName: 'fulfilled', type: 'text', sortable: true},
	{label: cust_name_label, fieldName: 'customerName', type: 'text', sortable: true, initialWidth: 150, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
	{label: dealer_name_label, fieldName: 'dealerName', type: 'text', sortable: true, wrapText: true, cellAttributes: {class: 'slds-large-size'}},
    {label: dealer_labor_label, fieldName: 'dealerLabor', type: 'text', sortable: true },
	{label: current_hours_label, fieldName: 'currentHours',  sortable: true , cellAttributes: { alignment: 'right' }}
];

export const EXPORT_COLUMNS = [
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
	{label: current_hours_label, fieldName: 'currentHours',  sortable: true , cellAttributes: { alignment: 'right' }},
	{label: Dealer_Comments_label, fieldName: 'delearComments', type:'text'}
];


export function processOpenIntervals(data, isDealer){
	let currentData = [];
	if(data && data.length){
		data.forEach((row) => {
			let daysOpen = parseFloat(getValue(row.Record.Case_Age_Days__c));
			if(isNaN(daysOpen)){
				daysOpen = 0;
			}
			daysOpen = Math.floor(daysOpen);
			let rowData = {
				id: row.Record.Id,
				customerName: getValue(row.Record.Account.Name),
				daysOpen: daysOpen
			};
			
			if(! isDealer && row.Record.Dealer_Name__r){
				rowData.dealerName = getValue(row.Record.Dealer_Name__r.Name);	
			}

			if(isDealer){
				rowData.dealerCode = getValue(row.Record.CVA_Dealer_Code__c);
			}

			rowData.caseId = rowData.id;
			
			rowData.contactName = (getValue(row.FirstName) + " " + getValue(row.LastName)).trim();
			rowData.contactPhone = getValue(row.Phone);
			rowData.contactEmail = getValue(row.Email);
			rowData.shipTo = (getValue(row.Record.Account.Account_Ship_To_Address1__c) + " " + getValue(row.Record.Account.Account_Ship_To_City__c) + " " + getValue(row.Record.Account.Account_Ship_To_State_Province__c) + " " + getValue(row.Record.Account.Account_Ship_To_Zip_Postal_Code__c)).concat();
			
			if(row.Record.Public_Notes__r){
				let comments = '';
				for(var key in row.Record.Public_Notes__r) {
					comments += getValue(row.Record.Public_Notes__r[key].Comments__c) + '||';
				}
				comments = comments.slice(0,-2);
				rowData.delearComments = comments;
			}
			
			if(row.Record.Fulfilled__c){
				rowData.fulfilled = getValue(row.Record.Fulfilled__c);
				if(rowData.fulfilled == true){
					rowData.fulfilled = 'Yes';
				}
				else{
					rowData.fulfilled = ' ';
				}

			}
			if(row.Record.CVA_Interval__c){
				rowData.type = getValue(row.Record.CVA_Interval__c);
			}
		
			if(row.Record.CaseContracts__r){
				rowData.dealerLabor = getValue(row.Record.CaseContracts__r[0].Contract__r.Dealer_Labor__c);
				if(rowData.dealerLabor == true){
					rowData.dealerLabor = 'Yes';
				}
				else{
					rowData.dealerLabor = '';
				}		
			}
			if(row.Record.Preventative_Maintenance__r){
				rowData.reimbursementAmount = getValue(row.Record.Preventative_Maintenance__r.Cost__c);
			}
			
			
			//If no assests associated with the case, put empty strings in those columns
			if(row.Record.CaseAssets__r) {	
				rowData.model = getValue(row.Record.CaseAssets__r[0].Asset__r.Model__c);	
				rowData.serialNumber = getValue(row.Record.CaseAssets__r[0].Asset__r.SerialNumber__c);
				rowData.digitalServices = getValue(row.Record.CaseAssets__r[0].Asset__r.Digital_Services__c);
				let currenthrs = getValue(row.Record.CaseAssets__r[0].Asset__r.Current_Hours__c);
				if(currenthrs){
					rowData.currentHours = Math.round(currenthrs);
				}else{
					rowData.currentHours = Not_Reporting;
				}
				
				rowData.agreementType = getValue(row.Record.CaseAssets__r[0].Asset__r.Agreement_Type__c);
				rowData.pmtype = getValue(row.Record.CaseAssets__r[0].Asset__r.Preventative_Maintenance__c);
				
			} else {
				rowData.model = '';
				rowData.serialNumber = '';
				//rowData.currentHours = '';
				rowData.digitalServices = '';
				rowData.pmType = '';
			}

			//check whether or not the interval is a number for sorting purposes
			if(Number.isFinite(Number(getValue(row.Record.Sub_Type_1__c)))) {
				if(Number(getValue(row.Record.Sub_Type_1__c)) == 0) {
					rowData.interval = '';
				} else {
					rowData.interval = Number(getValue(row.Record.Sub_Type_1__c));
				}
			} else {
				rowData.interval = getValue(row.Record.Sub_Type_1__c);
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

	return currentData;
}

function getValue(field) {
	return (field) ? field : '';
}