import { LightningElement, track, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import TRACTORICON from "@salesforce/resourceUrl/tractoricon";
import getRequestHistory from '@salesforce/apex/gc_InsuranceController.getRequestHistory';
import isInsFeatureActive from "@salesforce/apex/GC_INS_Utility.isFeatureActive";
import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import GC_CVA_Generate_Quote_Letter from "@salesforce/label/c.GC_CVA_Generate_Quote_Letter";
import getRequestLetter from "@salesforce/apex/gc_InsuranceController.getRequestLetter";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import GC_INS_Reference  from '@salesforce/label/c.GC_INS_Reference';
import GC_INS_PolicyholderName  from '@salesforce/label/c.GC_INS_PolicyholderName';
import	GC_INS_InsuredValueTotal	from '@salesforce/label/c.GC_INS_InsuredValueTotal';
import	GC_INS_DateCreated	from '@salesforce/label/c.GC_INS_DateCreated';
import	GC_INS_Status	from '@salesforce/label/c.GC_INS_Status';
import GC_INS_InProgressDisplayRequestStatus from '@salesforce/label/c.GC_INS_InProgressDisplayRequestStatus';
import GC_INS_PendingUnderwritingRequestDisplayStatus from '@salesforce/label/c.GC_INS_PendingUnderwritingRequestDisplayStatus';
import GC_INS_QuoteDeliveredRequestDisplayStatus from '@salesforce/label/c.GC_INS_QuoteDeliveredRequestDisplayStatus';
import GC_INS_CICDeclinedRequestDisplayStatus from '@salesforce/label/c.GC_INS_CICDeclinedRequestDisplayStatus';
import GC_INS_CustomerSignedRequestDisplayStatus from '@salesforce/label/c.GC_INS_CustomerSignedRequestDisplayStatus';
import GC_INS_CustomerDeclinedRequestDisplayStatus from '@salesforce/label/c.GC_INS_CustomerDeclinedRequestDisplayStatus';
import GC_INS_NewPolicyIssuedRequestDisplayStatus from '@salesforce/label/c.GC_INS_NewPolicyIssuedRequestDisplayStatus';
import GC_INS_AddedtoExistingPolicyRequestDisplayStatus from '@salesforce/label/c.GC_INS_AddedtoExistingPolicyRequestDisplayStatus';
import GC_INS_QuoteExpiredRequestDisplayStatus from '@salesforce/label/c.GC_INS_QuoteExpiredRequestDisplayStatus';
import GC_INS_DocuSignSubmittedRequestDisplayStatus from '@salesforce/label/c.GC_INS_DocuSignSubmittedRequestDisplayStatus';
import GC_INS_DocuSignPendingRequestDisplayStatus from '@salesforce/label/c.GC_INS_DocuSignPendingRequestDisplayStatus';

const actions = [
{ label: GC_CVA_Generate_Quote_Letter, name: "Generate Quote Letter" }
];

const COLUMNS = [
{
label: GC_INS_Reference,
fieldName: "quoteName",
type: "text",
sortable: true,
initialWidth: 120,
wrapText: true,
cellAttributes: {
  alignment: "left"
}

},
{
label: GC_INS_PolicyholderName,
fieldName: "policyHolderName",
type: "text",
sortable: true,
initialWidth: 180,
wrapText: true,
cellAttributes: {
  alignment: "left"
}
}, 
{
label: GC_INS_DateCreated,
fieldName: "createdDate",
type: "text",
initialWidth: 140,
sortable: true,
wrapText: true,
cellAttributes: {
  alignment: "left"
}
},
{
label: GC_INS_InsuredValueTotal,
fieldName: "Amount",
type: "currency",
sortable: true,
initialWidth: 160,
typeAttributes: {
  
currencyDisplayAs: "code",
style: "currency"
},
cellAttributes: {
  alignment: "right" ,
  
  
},
},
{
label:GC_INS_Status,
fieldName: "reqStatus",
type: "text",
sortable: true,
initialWidth: 120,
wrapText: true,
cellAttributes: {
  alignment: "left"
}
}, 
{
fieldName: "Insurance",
type: "button-icon",
fixedWidth: 50,
typeAttributes: {
iconName: { fieldName: 'dynamicIcon' },
name: "Insurance",
value: "Insurance",
title: "Insurance",
variant: "bare",
size:"medium",
alternativeText: "Insurance",
disabled: false
}
} 
]; 
export default class Gc_INS_RequestHistory extends NavigationMixin(LightningElement) {
	// custom labels
	labels = {
		GC_INS_PolicyholderName,
		GC_INS_DateCreated,
		GC_INS_InsuredValueTotal,
		GC_INS_Status
	};
	isPageSizeVisible = true;
	isDirectCEPhase2Active = false;
	peginationVisibleInDataTable = true;
	perpage = 5;
	@api searchPlaceholderLabel = search_value_label;
	@api isLoaded = false;
	@api loadSpinners = false;
	loadSpinners = true;
	@api isSearch;
	@api isBlankDataFound;
	@api setFlag;
	showHeaderButton = "false";
	isSearch = false;
	setFlag = true;
	reqId;
	iconUrl = TRACTORICON;
	@api columns = COLUMNS;
	//mobileColumns = MOBILE_COLUMNS;
	@track exportColumns = COLUMNS;
	@track data = [];

	// data=[ {"id":"","quoteName":"INS-00025","policyHolderName":"Test CVA Customer 1","createdDate":"07-MAR-2024","Amount":"","reqStatus":"Pending Underwriting","dynamicIcon":"utility:download"}];
	error = [];


	connectedCallback() {
		this.checkActiveFeatures();
	}
	
	checkActiveFeatures(){
    isInsFeatureActive({
      featureName : 'Direct_CE_Phase2_Active'
    })
    .then (result =>{
      if(result){
        // console.log('activating flag');
        this.isDirectCEPhase2Active = true;
      }
    })
    .catch (error =>{
      // console.log('error getting flag value');
      this.isDirectCEPhase2Active = false;
    })
		.finally(()=>{
			this.getResults();
		})
  }

	handleRowSelection(event) {
		let selectedRows = event.detail.selectedRowDetails;
		let row = this.rowData;
		let selectedRowIds = selectedRows.map(row => row.id);
	}

	handleRowClick(event) {
		let rowData = event.detail.rowDetails;
		let inProgressStatus = (this.isDirectCEPhase2Active) ? GC_INS_InProgressDisplayRequestStatus : 'In Progress';
		if (rowData.reqStatus == inProgressStatus) {
			this[NavigationMixin.Navigate]({
				type: 'comm__namedPage',
				attributes: {
					pageName: 'gc-insurance'
				},
				state: {
					reqid: rowData.id
				}
			});
		} else {
			this.reqId = rowData.id;
			this.handleViewRequest();
		}
		this.isLoaded = true;
	}

	handleViewRequest() {
		this.isSpinner = true;
		getRequestLetter({
				reqId: this.reqId
			})
			.then((result) => {
				this.isSpinner = false;
				//console.log("--result--" + JSON.stringify(result));
				if (result != undefined && result != null && result != '') {
					this.docId = result;
					//console.log('this.docId' + this.docId);
					this.handleGenerateQuote(this.docId);
				} else {
					this.dispatchEvent(
						new ShowToastEvent({
							title: 'Error',
							message: 'We are experiencing technical difficulties and are unable to generate your PDF document. For urgent requests, please contact PhysicalDamage@cat.com.',
							variant: 'Error',
							mode: 'dismissable'
						})
					);
				}
			})
			.catch((error) => {
				this.isSpinner = true;
        this.dispatchEvent(
          new ShowToastEvent({
            title: 'Error',
            message: 'We are experiencing technical difficulties and are unable to generate your PDF document. For urgent requests, please contact PhysicalDamage@cat.com.',
							variant: 'Error',
							mode: 'dismissable'
          })
        );
				//console.log('--error--' + JSON.stringify(error));
			});

	}

	handleGenerateQuote(docId) {
		let parmString = '';
		let linkUrl = '/apex/GC_INS_RequestPDF?id=';
		if (window.location.hostname.includes('sandbox')) {
			linkUrl = '/mycatfinancial/apex/GC_INS_RequestPDF?id=';
		}
		if (this.reqId != null) {
			parmString = docId;
			let url = linkUrl + parmString;
			this[NavigationMixin.GenerateUrl]({
				type: 'standard__webPage',
				attributes: {
					url: linkUrl + parmString
				}
			}).then(vfURL => {
				//console.log('***vfURL**' + vfURL);
				this.newWin = window.open(vfURL);
				if (!this.newWin || this.newWin.closed || typeof this.newWin.closed === "undefined") {
					this.vfURL = vfURL;
				}
			});
		}
	}

	getResults() {
		this.isLoaded = false;
		let currentData = [];
		let timestamp = new Date().toISOString();
		getRequestHistory({
				timestamp: timestamp
			})
			.then(result => {
				if (result != undefined && result != null) {
					const statusMap = {
						'In Progress': GC_INS_InProgressDisplayRequestStatus,
						'Pending Underwriting': GC_INS_PendingUnderwritingRequestDisplayStatus,
						'Quote Delivered': GC_INS_QuoteDeliveredRequestDisplayStatus,
						'CIC Declined': GC_INS_CICDeclinedRequestDisplayStatus,
						'Customer Signed': GC_INS_CustomerSignedRequestDisplayStatus,
						'Customer Declined': GC_INS_CustomerDeclinedRequestDisplayStatus,
						'New Policy Issued': GC_INS_NewPolicyIssuedRequestDisplayStatus,
						'Added to Existing Policy': GC_INS_AddedtoExistingPolicyRequestDisplayStatus,
						'Quote Expired': GC_INS_QuoteExpiredRequestDisplayStatus,
						'DocuSign Submitted': GC_INS_DocuSignSubmittedRequestDisplayStatus,
						'DocuSign Pending': GC_INS_DocuSignPendingRequestDisplayStatus
					};
					result.forEach((row) => {
						let reqStatus = this.getValue(row.requestStatus);
						if(this.isDirectCEPhase2Active){
							reqStatus = statusMap[reqStatus];
						}
						let rowData = {
							id: this.getValue(row.id),
							quoteName: this.getValue(row.name),
							policyHolderName: this.getValue(row.policyHolderName),
							createdDate: this.getValue(row.createdDate),
							Amount: this.getValue(row.astAmt),
							reqStatus: reqStatus,
							dynamicIcon: this.getValue(row.requestStatus) == 'In Progress' ? "utility:forward" : "doctype:pdf",
						};

						currentData.push(rowData);
					});

					this.data = currentData;
					this.template.querySelector("c-gc-_-data-table-generic").initDataLoad(this.data, this.loadSpinners);
					this.error = undefined;
					this.isLoaded = true;
					this.isBlankDataFound = false;

				} else if (error) {
					this.error = result.error;
					this.data = undefined;
					this.isLoaded = true;
					this.isBlankDataFound = true;
				}
			})
	}

	getValue(field) {
		return (field) ? field : '';
	}

}