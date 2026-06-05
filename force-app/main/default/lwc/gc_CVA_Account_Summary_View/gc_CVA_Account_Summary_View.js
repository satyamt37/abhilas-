import { LightningElement,api, track, wire } from 'lwc';
import accountSummaryIcons from '@salesforce/resourceUrl/AccountSummaryIcons';
import activeContracts from '@salesforce/label/c.GP_Active_Contracts';
import inActiveContracts from '@salesforce/label/c.GP_Inactive_Contracts';
import hours from '@salesforce/label/c.GC_CVA_Hours';
import terms from '@salesforce/label/c.GC_CVA_Terms';
import months from '@salesforce/label/c.GC_CVA_Month';
import nextFulfillment from '@salesforce/label/c.GC_CVA_NextFulfillment';
import current from '@salesforce/label/c.GC_CVA_Current';
import hour from '@salesforce/label/c.GC_CVA_Hour';
import NA from '@salesforce/label/c.GP_N_A';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import getAssets from "@salesforce/apex/GC_CVA_Account_ViewController.getContractAssetInfo";
import getCountryDetails from "@salesforce/apex/GC_CVA_Account_ViewController.getCountryDetails";
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.GC_CA_Per_Page';
import contactsButton from '@salesforce/label/c.GC_CVA_ContactsButton';
import machineButton from '@salesforce/label/c.GC_CVA_MachineButton';
import fulfillmentsButton from '@salesforce/label/c.GC_CVA_FulfillmentsButton';
import paymentDueButton from '@salesforce/label/c.GC_CVA_PaymentDueButton';
import paymentHistoryButton from '@salesforce/label/c.GC_CVA_PaymentHistoryButton';
import viewButton from '@salesforce/label/c.GC_CVA_ViewButton';
import CVALabel from '@salesforce/label/c.GC_CVA_Customer_Value_Agreement';
import {
    NavigationMixin
} from 'lightning/navigation';
export default class Gc_CVA_Account_Summary_View extends NavigationMixin(LightningElement) {
    @track prev = "<";
    @track page = 1;
    @api perpage = 5;
    @track pages = [];
    @api isPageSizeVisible;
    isPageSizeVisible=true;
    @api isPaginationVisible;
    isPaginationVisible=true;
    @track totalPages;

    accountId;
    @api get account() {
        return this.accountId;
    }
    set account(value) {
        this.setAttribute('account', value);
        this.accountId = value;
        this.handleValueChange(value);
    }

    handleValueChange(value) {
        this.actContractsDisplay=true;
        this.inactContractsDisplay = false;
        this.pages = [];
         this.page = 1; 
         this.totalpages = [];
        this.getActiveAssetsInfo();
        this.getInActiveAssetsInfo();
        this.filterRecords(0);
    }

    label = {
        viewLbl,
        perPageLbl,
        activeContracts,
        inActiveContracts,
        hours,
        terms,
        months,
        nextFulfillment,
        current,
        hour,
        NA,
        contactsButton,
        machineButton,
        fulfillmentsButton,
        paymentDueButton,
        paymentHistoryButton,
        viewButton,
        CVALabel

    };
    actContractsDisplay = true;
    inactContractsDisplay = false;
    activeTab = accountSummaryIcons+'/activeTab.png';
    inActiveTab = accountSummaryIcons + '/InActiveTab.png';
    actContractList = [];
    inActContractList = [];
    data = [];
    accdata =[];
    actContractsCount = '';
    inactContractsCount = '';

    enableCVAContactsButton = false;
    enableCVAFulfillmentsButton = false;
    enableCVAMachineButton = false;
    enableCVAViewButton = false;
    enableCVAPaymentDueButton = false;
    enableCVAPaymentHistoryButton = false;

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
	filterRecords(startingIndex) {
		if (this.filteredRecords && this.filteredRecords.length > 0) {
			this.data=this.filteredRecords;
			this.pages = [];
			this.page = 1;
			this.accdata = this.data;
			this.columns = this.columnList;
			this.setPages(this.data);
		} else {
			this.data=[];
		}
	}

connectedCallback() {
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        this.getActiveAssetsInfo();
        this.getInActiveAssetsInfo();
        this.getAccountSummaryDetails();
        this.filterRecords(0);
}
get activeTabClass() {
        return this.actContractsDisplay ? "slds-col slds-size_1-of-2 activeTab" : "slds-col slds-size_1-of-2 inactiveTab";
    }
get inactiveTabClass() {
        return this.inactContractsDisplay ? "slds-col slds-size_1-of-2 activeTab" : "slds-col slds-size_1-of-2 inactiveTab";
    }

get activeTabClass2() {
        return this.actContractsDisplay ? "slds-col slds-size_2-of-6 activeTab" : "slds-col slds-size_2-of-6 inactiveTab";
    }
get inactiveTabClass2() {
        return this.inactContractsDisplay ? "slds-col slds-size_2-of-6 activeTab" : "slds-col slds-size_2-of-6 inactiveTab";
    }
loadActive() {
        //console.log('loadActive##')
        this.isPaginationVisible = true;
        this.inactContractsDisplay = false;
        this.actContractsDisplay = true;
        this.data = this.actContractList;
             this.pages = [];
             this.page = 1; 
             this.totalpages = [];
         if(this.actContractList!= undefined && this.actContractList!= null && this.actContractList.length > 0){
            this.setPages(this.data);
             this.pagesList;
         }
        else{
           
            this.isPaginationVisible = false;
         }
        
    }
loadInActive() {
        //console.log('loadInActive##');
        this.isPaginationVisible = true;
        this.actContractsDisplay = false;
        this.inactContractsDisplay = true;
         this.data = this.inActContractList;
         this.pages = [];
         this.page = 1; 
         this.totalpages = [];
         if(this.inActContractList!= undefined && this.inActContractList!= null && this.inActContractList.length > 0){
            this.setPages(this.data);
             this.pagesList;
         }
        else{
            this.isPaginationVisible = false;
         }
    }

    getActiveAssetsInfo() {
		getAssets({
			isActive: true, 
            accountId: this.accountId
		})
		.then((result) => {
			this.actContractList = result.contractAssets;
            this.data = this.actContractList;
            this.pages = [];
             this.page = 1; 
             this.totalpages = [];
             this.isPaginationVisible = true;
         if(this.actContractList!= undefined && this.actContractList!= null && this.actContractList.length > 0 ) {
            this.setPages(this.data);
            this.pagesList;
            this.actContractsCount = "    "+this.actContractList.length+"   ";
         }
         else{ 
                this.isPaginationVisible = false;
                this.actContractList = [];
                this.actContractsCount = "0";
            }
		}).catch((error) => {
			//console.log("Error in finiding the Active Asset:::"+error);
		});
	}
    getInActiveAssetsInfo() {
		getAssets({
			isActive: false, 
            accountId: this.accountId
		})
		.then((result) => {
			this.inActContractList   = result.contractAssets;
            if(this.inActContractList!= undefined && this.inActContractList!= null) {
                this.inactContractsCount = "    "+this.inActContractList.length+"   ";
            }
            else{
                this.inActContractList = [];
                this.inactContractsCount = "0";
            }
            
		}).catch((error) => {
			//console.log("Error while finiding inactive contracts::");
		});
	}
	get recordsPerPage(){
		if(this.isPaginationVisible){
			return this.perpage
		} else 
        {if(this.data!=undefined && this.data!=null && this.data.length!=null && this.data.length != undefined && this.data.length >0){
                return this.data.length;
            }
            else{
                return 0;
            }
		}
	}

    getAccountSummaryDetails(){
		getCountryDetails()
		.then((result) => {
            console.log("result::"+JSON.stringify(result));
            this.enableCVAContactsButton = result.Enable_CVA_Contacts_Button__c;
            this.enableCVAFulfillmentsButton = result.Enable_CVA_Fulfillments_Button__c;
            this.enableCVAMachineButton = result.Enable_CVA_Machine_Button__c;
            this.enableCVAViewButton = result.Enable_CVA_View_Button__c; 
            this.enableCVAPaymentDueButton = result.Enable_CVA_Payment_Due_Button__c;
            this.enableCVAPaymentHistoryButton = result.Enable_CVA_Payment_History_Button__c;
		}).catch((error) => {
			//console.log('error in geting the country details::::'+error);
		});
	}

	pageData = () => {
        if(this.data){
            let page = this.page;
            let perpage = this.recordsPerPage;
            let startIndex = (page * perpage) - perpage;
            let endIndex = (page * perpage);
            return this.data.slice(startIndex, endIndex);
        }
        else{
            return null;
        }
	}

	setPages = (data) => {
        if(data!=undefined && data!=null && this.recordsPerPage!=null && this.recordsPerPage >0){
		let numberOfPages = Math.ceil(data.length / this.recordsPerPage);
		for (let index = 1; index <= numberOfPages; index++) {
			this.pages.push(index);
		}}
	}

	get hasPrev() {
		return this.page > 1;
	}

	get hasNext() {
		return this.page < this.pages.length
	}

	onNext = () => {
		++this.page;
		this.pagesList;
	}

	onPrev = () => {
		--this.page;
		this.pagesList;
	}

	onPageClick = (e) => {
		if(e.target.dataset.id != '...'){
			this.page = parseInt(e.target.dataset.id, 10);
		}

	}

	get currentPageData() {
		return this.pageData();
	}

    onView =(event) =>{
        let assetId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: 'gc_cva_summary__c',
                url: '/gc-cva-summary?show=gc-cva-summary&Id=' + assetId
            }
        });
    }
    handleFulfillmentClick(event){
        let assetId = event.currentTarget.dataset.id;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/gc-cva-fulfillment?show=gc-cva-fulfillment&Id=' + assetId
                }
            })
        }

    handleMachineClick(event){
        let assetId = event.currentTarget.dataset.id;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/gc-cva-machine-information?show=gc-cva-machine-information&Id=' + assetId
                }
            })
        }
    handleContactClick(event){
        let assetId = event.currentTarget.dataset.id;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/gc-cva-manage-contacts?show=gc-cva-manage-contacts&Id=' + assetId     
                }
            })
    }
    handlePaymentDueClick(event){
        let assetId = event.currentTarget.dataset.id;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/gc-cva-payment-due?show=gc-cva-payment-due&Id=' + assetId     
                }
            })
    }
    handlePaymentHistoryClick(event){
        let assetId = event.currentTarget.dataset.id;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/gc-cva-payment-history?show=gc-cva-payment-history&Id=' + assetId     
                }
            })
    }
	// end of pagination
    }