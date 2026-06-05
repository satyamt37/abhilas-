import { LightningElement ,track, wire} from 'lwc';
import getRecentRequest from '@salesforce/apex/gc_InsuranceController.getRecentRequest';
import getRequestLetter from "@salesforce/apex/gc_InsuranceController.getRequestLetter";
import isInsFeatureActive from "@salesforce/apex/GC_INS_Utility.isFeatureActive";
import { NavigationMixin } from 'lightning/navigation';
import gc_INS_MostRecentHeader from '@salesforce/label/c.gc_INS_MostRecentHeader';
import GC_INS_Reference from '@salesforce/label/c.GC_INS_Reference';
import GC_INS_PolicyholderName from '@salesforce/label/c.GC_INS_PolicyholderName';
import GC_INS_Status from '@salesforce/label/c.GC_INS_Status';
import GC_INS_DateCreated from '@salesforce/label/c.GC_INS_DateCreated';
import GC_INS_ResumeRequest from '@salesforce/label/c.GC_INS_ResumeRequest';
import GC_INS_ProgressTCLabel from '@salesforce/label/c.GC_INS_ProgressTCLabel';
import GC_INS_CompletedTCLabel from '@salesforce/label/c.GC_INS_CompletedTCLabel';
import GC_INS_START_NEW_REQUEST from '@salesforce/label/c.GC_INS_START_NEW_REQUEST';
import GC_INS_VIEW_YOUR_REQUEST from '@salesforce/label/c.GC_INS_VIEW_YOUR_REQUEST';
import GC_INS_PDFError from '@salesforce/label/c.GC_INS_PDFError';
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
import TRACTORICON from "@salesforce/resourceUrl/tractoricon";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Gc_INS_RecentRequest extends NavigationMixin(LightningElement) {
	insuranceLinkPageUrl = 'gc-insurance';
	reqId;
	reqStatus;
	anyError = false;
	isSpinner = false;
	isDirectCEPhase2Active = false;
	reqName;
	reqPolicyHolderName;
	reqCreatedDate;
	isProgressRequest = false;
	isCompletedRequest = false;
	iconUrl = TRACTORICON;
	label = {
		gc_INS_MostRecentHeader,
		GC_INS_Reference,
		GC_INS_PolicyholderName,
		GC_INS_Status,
		GC_INS_DateCreated,
		GC_INS_ResumeRequest,
		GC_INS_ProgressTCLabel,
		GC_INS_CompletedTCLabel,
		GC_INS_START_NEW_REQUEST,
		GC_INS_VIEW_YOUR_REQUEST
	}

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
			this.getRequest();
		})
  }
 
	getRequest() {
		let timestamp = new Date().toISOString();
		getRecentRequest({
				timestamp: timestamp
			})
			.then((data) => {
				if (data != undefined && data != null) {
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
					this.reqName = data.name;
					this.reqId = data.id;
					this.reqPolicyHolderName = data.policyHolderName;
					this.reqCreatedDate = data.createdDate;
					const dateObj = new Date(this.reqCreatedDate);
					var formattedDate = dateObj.toLocaleDateString('en-US', {
						day: '2-digit',
						month: 'short',
						year: 'numeric'
					}).toUpperCase();
					var dateParts = formattedDate.split(' ');
					//console.log('#### this.dateParts######' + dateParts);
					this.reqCreatedDate = dateParts[1].replace(',', '') + '-' + dateParts[0].toUpperCase() + '-' + dateParts[2];
					if(this.isDirectCEPhase2Active){
						this.reqStatus = statusMap[data.requestStatus];
					} else {
						this.reqStatus = data.requestStatus;
					}
					if (data.requestStatus == 'In Progress')
						this.isProgressRequest = true;
					else
						this.isCompletedRequest = true;
					this.error = undefined;
				} else if (error) {
					this.anyError = true;
					// console.log(error);
				}
			})
	}


	handleViewRequest() {
		this.isSpinner = true;
		getRequestLetter({
				reqId: this.reqId
			})
			.then((result) => {
				this.isSpinner = false;
				//console.log("--result--" + JSON.stringify(result));
				if (result != undefined && result != null) {
					this.docId = result;
					this.handleGenerateQuote(this.docId);
				} else {
					this.dispatchEvent(
						new ShowToastEvent({
							title: 'Error',
							message: GC_INS_PDFError,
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
						message: GC_INS_PDFError,
						variant: 'Error',
						mode: 'dismissable'
					})
				);
			});

	}
	handleRequestNavigation() {
		this[NavigationMixin.Navigate]({
			type: 'comm__namedPage',
			attributes: {
				pageName: this.insuranceLinkPageUrl
			},
			state: {
				reqid: this.reqId
			}
		});
	}

	handleNewRequest() {
		this[NavigationMixin.Navigate]({
			type: 'comm__namedPage',
			attributes: {
				pageName: this.insuranceLinkPageUrl
			},
			state: {
				reqid: 'new'
			}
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
}