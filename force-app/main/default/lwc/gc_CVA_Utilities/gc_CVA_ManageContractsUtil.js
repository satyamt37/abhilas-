import serial_num from "@salesforce/label/c.GC_CVA_Serial_Number";
import customer_name from "@salesforce/label/c.GC_CVA_Customer_Name";
import GC_CVA_Dealer_Name from "@salesforce/label/c.GC_CVA_Dealer_Name";
import GC_CVA_Preventative_Maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import GC_CVA_Current_Hours from "@salesforce/label/c.GC_CVA_Current_Hours";
import GC_CVA_Booking_Date from "@salesforce/label/c.GC_CVA_Booking_Date";
import Not_Reporting from "@salesforce/label/c.GC_CVA_Not_Reporting";
import GC_CVA_Model from "@salesforce/label/c.GC_CVA_Model";
import GC_CVA_New_or_Used from "@salesforce/label/c.GC_CVA_New_or_Used";
import GC_CVA_Main_CVA_Contact_Name from "@salesforce/label/c.GC_CVA_Main_CVA_Contact_Name";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Ship_To from "@salesforce/label/c.GC_CVA_Ship_To";
import GC_CVA_Machine_Location from "@salesforce/label/c.GC_CVA_Machine_Location";
import GC_CVA_Contract_Start_Date from "@salesforce/label/c.GC_CVA_Contract_Start_Date";
import GC_CVA_Expected_Termination_Date from "@salesforce/label/c.GC_CVA_Expected_Termination_Date";
import GC_CVA_Months from "@salesforce/label/c.GC_CVA_Months";
import GC_CVA_PM_Hours from "@salesforce/label/c.GC_CVA_PM_Hours";
import GC_CVA_Starting_Hours from "@salesforce/label/c.GC_CVA_Starting_Hours";
import GC_CVA_Digital_Services from "@salesforce/label/c.GC_CVA_Digital_Services";
import GC_CVA_Connectivity_Device from "@salesforce/label/c.GC_CVA_Connectivity_Device";
import GC_CVA_Contract_Status from "@salesforce/label/c.GC_CVA_Contract_Status";
import GC_CVA_Not_Available from "@salesforce/label/c.GC_CVA_Not_Available"; 
import GC_CVA_All_Intervals_Completed from "@salesforce/label/c.GC_CVA_All_Intervals_Completed";

export const COLUMNS = [
	{label: serial_num, fieldName: 'id', type: 'button', sortable: true, typeAttributes: {label: { fieldName: 'serialNum' }, variant: 'base'}},
    {label: customer_name, fieldName: 'customerName', type: 'text', sortable: true, cellAttributes: {class: 'slds-large-size'}},
	{label: GC_CVA_Dealer_Name, fieldName: 'dealerName', type: 'text', sortable: true},
    {label: GC_CVA_Preventative_Maint, fieldName: 'preventMaint', type: 'text', sortable: true, cellAttributes: {class: 'slds-large-size'}},
	{label: GC_CVA_Current_Hours, fieldName: 'currentHours', sortable: true},
    {label: GC_CVA_Booking_Date, fieldName: 'bookingDate', type: 'date-local', sortable: true},
	{label: GC_CVA_Contract_Status, fieldName: 'contractStatus', type: 'text', sortable: true},
];

export const EXPORT_COLUMNS = [
	{label: serial_num, fieldName: 'serialNum', type: 'button', sortable: true}, 
	{label: GC_CVA_Model, fieldName: 'Model', sortable: true},
	{label: GC_CVA_New_or_Used, fieldName: 'agreementType', sortable: true},
    {label: customer_name, fieldName: 'customerName', type: 'text', sortable: true, cellAttributes: {class: 'slds-large-size'}},
	{label: GC_CVA_Main_CVA_Contact_Name, fieldName: 'contactName', sortable: true},
	{label: GC_CVA_Phone, fieldName: 'contactPhone', sortable: true},
	{label: GC_CVA_Email, fieldName: 'contactEmail', sortable: true},
	{label: GC_CVA_Ship_To, fieldName: 'shipTo', sortable: true},
	{label: GC_CVA_Machine_Location, fieldName: 'machineLocation', sortable: true},
	{label: GC_CVA_Dealer_Name, fieldName: 'dealerName', type: 'text', sortable: true},
    {label: GC_CVA_Preventative_Maint, fieldName: 'preventMaint', type: 'text', sortable: true, cellAttributes: {class: 'slds-large-size'}},
	{label: GC_CVA_Current_Hours, fieldName: 'currentHours', sortable: true},
    {label: GC_CVA_Booking_Date, fieldName: 'bookingDate', type: 'date-local', sortable: true},
	{label: GC_CVA_Contract_Start_Date, fieldName: 'contractStartDate', type: 'date-local', sortable: true},
	{label: GC_CVA_Expected_Termination_Date, fieldName: 'expectedTerminationDate', type: 'date-local', sortable: true},
	{label: GC_CVA_Months, fieldName: 'cvaMonths', sortable: true},
	{label: GC_CVA_PM_Hours, fieldName: 'cvaPMHours', sortable: true},
	{label: GC_CVA_Starting_Hours, fieldName: 'cvaStartingHours', sortable: true},
	{label: GC_CVA_Digital_Services, fieldName: 'digitalServices', sortable: true},
	{label: GC_CVA_Connectivity_Device, fieldName: 'connectivityDevice', sortable: true},
	{label: GC_CVA_All_Intervals_Completed, fieldName: 'remainingIntervals', sortable: true}

];

export function processContracts(data, dealerName){
	let currentData = [];
	if(data && data.length){
		data.forEach((row) => {
			if(row.Record.Dealer_Name__r){
				dealerName = row.Record.Dealer_Name__r.Name;
			}
			let rowData = {
				id: getValue(row.Record.Id),
				contractNum: getValue(row.Record.Name),
				customerName: getValue(row.Record.Account__r.Name),

				contactName: (getValue(row.FirstName) + " " + getValue(row.LastName)).trim(),
				contactPhone: getValue(row.Phone),
				contactEmail: getValue(row.Email),
				shipTo: (getValue(row.Record.Account__r.Account_Ship_To_Address1__c) + " " + getValue(row.Record.Account__r.Account_Ship_To_City__c) + " " + getValue(row.Record.Account__r.Account_Ship_To_State_Province__c) + " " + getValue(row.Record.Account__r.Account_Ship_To_Zip_Postal_Code__c)).concat(),

				dealerName : dealerName,
				dealerCode : getValue(row.Record.CVA_Dealer_Code__c),
				bookingDate: getValue(row.Record.CVA_Booking_Date__c),
				contractStartDate: getValue(row.Record.CVA_Effective_Date__c),
				expectedTerminationDate: getValue(row.Record.CVA_Expected_Termination_Date__c),
				cvaStartingHours: (row.Assets && row.Assets.length) ? Math.round(getValue(row.Assets[0].CVA_Starting_Hours__c)) : ''
			};
			if(row.Assets && row.Assets.length){
				rowData.serialNum = getValue(row.Assets[0].SerialNumber__c);
				rowData.Model = getValue(row.Assets[0].Model__c);
				rowData.agreementType = getValue(row.Assets[0].Agreement_Type__c);
				rowData.preventMaint = getValue(row.Assets[0].Preventative_Maintenance__c);
				rowData.machineLocation = getValue(row.Assets[0].Location__c);
				rowData.cvaMonths = getValue(row.Assets[0].CVA_Years__c);
				rowData.cvaPMHours = getValue(row.Assets[0].CVA_Hours__c);
				rowData.digitalServices = getValue(row.Assets[0].Digital_Services__c);
				rowData.currentHours = ((row.Assets[0].Current_Hours__c)!= undefined) ? Math.round(row.Assets[0].Current_Hours__c) : Not_Reporting;
				rowData.connectivityDevice = getValue(row.Assets[0].CVA_Connectivity_Device_Formula__c);
				rowData.remainingIntervals = getValue(row.Assets[0].Remaining_Intervals__c);
				if(rowData.remainingIntervals == 0){
					rowData.remainingIntervals = 'Yes'; 
				}else if(rowData.remainingIntervals > 0){
					rowData.remainingIntervals = 'No'; 
				}
			}
				rowData.contractStatus = "";
				rowData.contractStatus = getValue(row.Record.CVA_Status__c);
				if(rowData.contractStatus == 'ACTIVE' || rowData.contractStatus == 'Active'){
					rowData.contractStatus = 'Active';
				}else if(rowData.contractStatus == 'Terminated' || rowData.contractStatus == 'TERMINATED'){
					rowData.contractStatus = 'Terminated';
				}else if(rowData.contractStatus == 'Expired' || rowData.contractStatus == 'EXPIRED'){
						rowData.contractStatus = 'Expired';
				}else if(rowData.contractStatus == "" || rowData.contractStatus == undefined){
					rowData.contractStatus = GC_CVA_Not_Available;
				}
			currentData.push(rowData);
		});
	}
	return currentData;
}

function getValue(field) {
	return (field) ? field : '';
}