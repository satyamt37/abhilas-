//CPC System Import
import { LightningElement, track, api, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c'

import getProgramInfo from '@salesforce/apex/GC_CPC_ProgramTableController.getProgramInfo';
import isSandboxBool from '@salesforce/apex/GC_CPC_ProgramTableController.isSandbox';
import { loadStyle } from "lightning/platformResourceLoader";
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import perPageLbl from '@salesforce/label/c.gc_CPC_ItemsPerPage';
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import { NavigationMixin } from 'lightning/navigation';

import GC_CPC_ProgramSummaryAmountRemaining from '@salesforce/label/c.GC_CPC_ProgramSummaryAmountRemaining';
import gc_CPC_ProgramNumber from '@salesforce/label/c.gc_CPC_ProgramNumber';
import gc_CPC_ProgramName from '@salesforce/label/c.gc_CPC_ProgramName';
import gc_CPC_AmountIssued from '@salesforce/label/c.gc_CPC_AmountIssued';
import gc_CPC_ViewPrograms from '@salesforce/label/c.GC_CPC_ViewPrograms';
import gc_CPC_DefaultPageSize from '@salesforce/label/c.gc_CPC_DefaultPageSize';
import gc_CPC_ViewDocuments from '@salesforce/label/c.gc_CPC_ViewDocuments';
import gc_CPC_ProgramSummaryURL from '@salesforce/label/c.gc_CPC_ProgramSummaryURL';
import gc_CPC_AttachmentListURL from '@salesforce/label/c.gc_CPC_AttachmentListURL';
import gc_CPC_Country from '@salesforce/label/c.gc_CPC_Country';
import GP_N_A from '@salesforce/label/c.GP_N_A';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';


const columnsNA = [
    { label: gc_CPC_ProgramNumber, fieldName: 'programUrl', type: 'url', typeAttributes: {
        label: { fieldName: 'programNumber' }
    }},
    { label: gc_CPC_ProgramName, fieldName: 'programName', cellAttributes: {
        class: 'slds-truncate',
    },},
    { label: gc_CPC_Country, fieldName: 'country' },
    { label: gc_CPC_AmountIssued, fieldName: 'amountIssued' },
    { label: GC_CPC_ProgramSummaryAmountRemaining, fieldName: 'amountRemaining' },
    { fieldName: 'attachmentsUrl', type: 'url', typeAttributes: {
        label: gc_CPC_ViewDocuments
    }},
];

const columnsIntl = [
    { label: gc_CPC_ProgramNumber, fieldName: 'programUrl', type: 'url', typeAttributes: {
        label: { fieldName: 'programNumber' }
    }},
    { label: gc_CPC_ProgramName, fieldName: 'programName', cellAttributes: {
        class: 'slds-truncate',
    },},
    { label: gc_CPC_Country, fieldName: 'country' },
    { label: gc_CPC_AmountIssued, fieldName: 'amountIssued' },
    { label: GC_CPC_ProgramSummaryAmountRemaining, fieldName: 'amountRemaining' },
    { fieldName: 'attachmentsUrl', type: 'url', typeAttributes: {
        label: gc_CPC_ViewDocuments
    }},
];

export default class Gc_CPC_ProgramListDataTable extends NavigationMixin(LightningElement) {

    label = {
        perPageLbl,
        noDataAvailable,
        gc_CPC_ViewPrograms,
        gc_CPC_DefaultPageSize
    };

    @track columnListNA = columnsNA;
    @track columnListINTL = columnsIntl;
    pagedata = [];
    @track allData;
        data = [];
    @track page = 1;
    @track perpage = 5
    @track totalpages;
    @track pages = [];
        set_size = 5;
    @track defaultPage = 5;
    @track isPeginationVisible = true;
    isBigHeaderRequired = true; 
    @track emptymessage = false;
    isPageSizeVisible = true;
    @track search = search_label;

    @track isSandbox;

    //Internation User Check
    @track userPortalCountry = '';
    @track loadINTPage = false;

    @wire(getRecord, {recordId: USER_ID, fields: [USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
         if (data) {
            const countryFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (countryFromApex != null) {
                this.userPortalCountry = countryFromApex;
            }
        }
    }

    connectedCallback() {
        //this.getOrgInfo();
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        this.getResults();

    }

    paginationStart() {
        if(this.pagedata){
			this.data=this.pagedata;
			this.allData=this.pagedata;
			this.setPages(this.data);
			this.trackSpin = this.loadSpinners;

            if (this.pagedata.length == 0) {
                this.emptymessage = true;
            }else{
                this.emptymessage = false;
            }
	
			this.pagesList;
        }
    }
    removeDuplicates(listData) {
        var jsonObject = listData.map(JSON.stringify);

        var uniqueSet = new Set(jsonObject);
        var uniqueArray = Array.from(uniqueSet).map(JSON.parse);

        return uniqueArray;
    }
    //Search Funtion
    searchData(event) {
        this.searchText = event.target.value;
        if (this.searchText && this.searchText.length >= 1) {
            var filteredRecords = [];
            try{
                for (var index in this.pagedata) {
                    var record = this.pagedata[index];
                    for (var key in record) {
                        if(key === 'programNumber' || key === 'programName'){
                            var value = record[key].toString();
                            if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
                                filteredRecords.push(record);
                            }
                        }
                    }
                }
                //this.filteredRecords = filteredRecords;
                this.filteredRecords = this.removeDuplicates(filteredRecords);    
            }catch(e){
                //console.log(e.message)
            }
        } else {
            this.filteredRecords = this.allData;

        }
        this.filterRecords(0);
    }

    //Update Datatable based on Search
    filterRecords(startingIndex) {
        if (this.filteredRecords && this.filteredRecords.length > 0) {
            this.data = this.filteredRecords;

            // To manage the paggination on search
            this.loadSpinners = false;
            this.emptymessage = false;
            this.trackSpin = false;
            this.pages = [];
            this.page = 1;

            this.accdata = this.data;
            this.loadSpinners = true;
            this.columns = this.columnList;

            this.setPages(this.data);
            this.trackSpin = this.loadSpinners;

            // To manage the paggination on search

        } else {
            this.data = [];
        }

    }

    getOrgInfo(){
        isSandboxBool()
            .then(isSandboxApex => { 
                this.isSandbox = isSandboxApex; 
            })
    }

    getResults() {
        isSandboxBool()
            .then(isSandboxApex => { 
                this.isSandbox = isSandboxApex; 
                getProgramInfo({
                    userPortalCountry : this.userPortalCountry
                })
                    .then(prgmdata => {
                        this.loadINTPage = prgmdata.isInternational;
                        let finalData = [];
                        if(!prgmdata.isInternational){
                            for(var i = 0; i < prgmdata.naPrograms.length; i++){
                                var tempProgramUrl = '#';
                                var tempAttachmentsUrl = '#';
                                if (this.getValue(prgmdata.naPrograms[i].AccountNumber) !== GP_N_A) {
                                    //console.log('Sandbox check');
                                    if(this.isSandbox){
                                        tempProgramUrl = encodeURI(window.location.origin + '/mycatfinancial/s/' +gc_CPC_ProgramSummaryURL + '?id=' + this.getValue(prgmdata.naPrograms[i].Id));
                                        tempAttachmentsUrl = encodeURI(window.location.origin + '/mycatfinancial/s/'  + gc_CPC_AttachmentListURL + '?id='  + this.getValue(prgmdata.naPrograms[i].Id))
                                    } else{
                                        tempProgramUrl = encodeURI(window.location.origin + '/s/' +gc_CPC_ProgramSummaryURL + '?id='+ this.getValue(prgmdata.naPrograms[i].Id));
                                        tempAttachmentsUrl = encodeURI(window.location.origin + '/s/' + gc_CPC_AttachmentListURL + '?id=' + this.getValue(prgmdata.naPrograms[i].Id))
                                    }
                                }
                                finalData.push({
                                    programNumber: this.getValue(prgmdata.naPrograms[i].AccountNumber),
                                    programUrl: tempProgramUrl,
                                    programName: this.getValue(prgmdata.naPrograms[i].Name),
                                    country: this.getValue(prgmdata.naPrograms[i].SOURCE__c),
                                    amountIssued: this.getValue(prgmdata.naPrograms[i].Additional_Services__c),
                                    amountRemaining: this.getValue(prgmdata.naPrograms[i].Technology__c),
                                    attachmentsUrl: tempAttachmentsUrl
                                });
                            }
                        }
                        else{
                            for(var i = 0; i < prgmdata.intPrograms.length; i++){
                                var tempProgramUrl = '#';
                                var tempAttachmentsUrl = '#';
                                var programAmountIssued = 0;
                                var programAmountRemaining = 0;
                                if (this.getValue(prgmdata.intPrograms[i].Program_ID__c) !== GP_N_A) {
                                    //console.log('Sandbox check');
                                    if(this.isSandbox){
                                        tempProgramUrl = encodeURI(window.location.origin + '/mycatfinancial/s/' +gc_CPC_ProgramSummaryURL + '?id=' + this.getValue(prgmdata.intPrograms[i].Id));
                                        tempAttachmentsUrl = encodeURI(window.location.origin + '/mycatfinancial/s/'  + gc_CPC_AttachmentListURL + '?id='  + this.getValue(prgmdata.intPrograms[i].Id))
                                    } else{
                                        tempProgramUrl = encodeURI(window.location.origin + '/s/' +gc_CPC_ProgramSummaryURL + '?id='+ this.getValue(prgmdata.intPrograms[i].Id));
                                        tempAttachmentsUrl = encodeURI(window.location.origin + '/s/' + gc_CPC_AttachmentListURL + '?id=' + this.getValue(prgmdata.intPrograms[i].Id))
                                    }
                                }
                                const issuedAmount = parseFloat(this.getValue(prgmdata.intPrograms[i].CPC_Total_Issued_Program_Amount__c));
                                const remainingAmount = parseFloat(this.getValue(prgmdata.intPrograms[i].CPC_Total_Remaining_Program_Amount__c));

                                if (!isNaN(issuedAmount) || !isNaN(remainingAmount)) {
                                    programAmountIssued = issuedAmount; // Assign only if it's a valid number
                                    programAmountRemaining = remainingAmount; // Assign only if it's a valid number
                                }
                                
                                finalData.push({
                                    programNumber: this.getValue(prgmdata.intPrograms[i].Program_ID__c),
                                    programUrl: tempProgramUrl,
                                    programName: this.getValue(prgmdata.intPrograms[i].Name),
                                    country: this.getValue(prgmdata.intPrograms[i].Source__c),
                                    amountIssued: this.getValue(prgmdata.intPrograms[i].CurrencyIsoCode)+ ' ' +programAmountIssued.toFixed(2),
                                    amountRemaining: this.getValue(prgmdata.intPrograms[i].CurrencyIsoCode)+ ' ' +programAmountRemaining.toFixed(2),
                                    attachmentsUrl: tempAttachmentsUrl
                                });
                            }
                        }
                    
                        this.pagedata = finalData;
                        //console.log()
                        this.paginationStart(this.pagedata);
                    })
                    .catch(error => {
                        this.errors = error;
                        //console.log("Error Apex Call");
                    });
                })
    }

    setPages = (pagedata) => {
        let numberOfPages = Math.ceil(pagedata.length / this.perpage);
        for (let index = 1; index <= numberOfPages; index++) {
            this.pages.push(index);
        }
    }

    getValue(field) {
        return (field) ? field : '';
    }

    pageData = () => {
        let page = this.page;
        let perpage = this.perpage;
        let startIndex = (page * perpage) - perpage;
        let endIndex = (page * perpage);
        return this.data.slice(startIndex, endIndex);
    }

    get pagesList() {
        let mid = Math.floor(this.set_size / 2) + 1;
        if (this.page > mid) {
            this.totalpages = this.pages.slice(this.page - mid, this.page + mid - 1);
            return this.pages.slice(this.page - mid, this.page + mid - 1);
        }
        this.totalpages = this.pages.slice(0, this.set_size);
        return this.totalpages;
    }

    get currentPageData() {
        return this.pageData();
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
        //this.template.querySelector('.paginationbtnbackg').classList.remove('bordered');
        this.page = parseInt(e.target.dataset.id, 10);
        // this.template.querySelector('.bordered').classList.remove('bordered');
    }

    updatePageSize(event) {
        this.pages = [];
        this.page = 1;
        this.perpage = event.target.value;
        this.set_size = event.target.value;
        this.setPages(this.data); 
        this.pagesList;
    }

    get options() {
        return [
            {
                label: '10',
                value: '10'
            },
            {
                label: '25',
                value: '25'
            },
            {
                label: '50',
                value: '50'
            },
            {
                label: '100',
                value: '100'
            },
        ];
    }
}