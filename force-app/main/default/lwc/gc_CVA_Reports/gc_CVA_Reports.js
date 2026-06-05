import { LightningElement, api, track, wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getReportList from "@salesforce/apex/GC_CVA_ReportController.getReportList";
import GC_CVA_Unable_to_Load_Reports from '@salesforce/label/c.GC_CVA_Unable_to_Load_Reports';
import GC_CVA_Reports from '@salesforce/label/c.GC_CVA_Reports';

export default class Gc_CVA_Reports extends LightningElement {
	@track isDealer;
	@track dealerName;
	@track reports = [];
	@track isLoaded = false;
    showHeaderButton = "false";

	labels = {
		GC_CVA_Reports
	}

	connectedCallback(){
        getUserInfo().then((result) => {
            this.dealerName = result.dealerName;
			this.isDealer = result.isDealer;
			this.loadReports();
        });
    }

	loadReports(){
		getReportList()
		.then((result)=>{
			this.reports = JSON.parse(JSON.stringify(result));
		})
		.catch((error)=>{
			this.showError(GC_CVA_Unable_to_Load_Reports);
		})

		.finally(()=>{
			this.isLoaded = true;
		});
	}

	get reportsReady(){
		return this.isLoaded && this.reports && this.reports.length;
	}

	showError(msg){
		const evt = new ShowToastEvent({
			title: msg,
			variant: 'error',
		});
		this.dispatchEvent(evt);
	}
}