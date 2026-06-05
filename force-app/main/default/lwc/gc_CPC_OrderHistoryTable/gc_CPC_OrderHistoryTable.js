//CPC System Import
import { LightningElement, api, track, wire } from 'lwc';
import getHistoryOrdersInfo from '@salesforce/apex/GC_CPC_OrderHistoryTableController.getHistoryOrdersInfo';
import { loadStyle } from "lightning/platformResourceLoader";
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.gc_CPC_ItemsPerPage';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';
import gC_Cpc_Css from "@salesforce/resourceUrl/GC_CPC_CSS";
import isSandboxBool from '@salesforce/apex/GC_CPC_ProgramTableController.isSandbox';
import isUserFromIntCountry from '@salesforce/apex/GC_CPC_OrderHistoryTableController.isUserFromIntCountry'

// Menu Labels
import GC_CPC_Order_History from '@salesforce/label/c.GC_CPC_Order_History';
import gc_CPC_OrderHistoryURL from '@salesforce/label/c.gc_CPC_OrderHistoryURL';
import GC_CPC_Order_Reporting from '@salesforce/label/c.GC_CPC_Order_Reporting';
import GC_CPC_Order_ReportingURL from '@salesforce/label/c.GC_CPC_Order_ReportingURL';

//import column name labels
import gc_CPC_OrderDateColumn from '@salesforce/label/c.gc_CPC_OrderDateColumn';
import gc_CPC_OrderNumberColumn from '@salesforce/label/c.gc_CPC_OrderNumberColumn';
import gc_CPC_TotalAmountIssuedColumn from '@salesforce/label/c.gc_CPC_TotalAmountIssuedColumn';
import gc_CPC_SubmittedByColumn from '@salesforce/label/c.gc_CPC_SubmittedByColumn';
import gc_CPC_StatusColumn from '@salesforce/label/c.gc_CPC_StatusColumn';
import gc_CPC_OrderFieldCreate_programName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_programName';

// URL Labels
import gc_CPC_OrderReportingURL from '@salesforce/label/c.gc_CPC_OrderReportingURL';


const columns = [
    { label: gc_CPC_OrderDateColumn, fieldName: 'orderDate', initialWidth: 200, sortable: "true", type:'date-local' },
    { label: gc_CPC_OrderNumberColumn, fieldName: 'orderUrl', initialWidth: 200, sortable: "true", type: 'url', typeAttributes: {
        label: { fieldName: 'orderNumber' }
    }},
    { label: gc_CPC_OrderFieldCreate_programName, fieldName: 'programName', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_TotalAmountIssuedColumn, fieldName: 'amountIssued', initialWidth: 200, sortable: "true", type: 'currency',
        typeAttributes: {
            currencyCode: {
                fieldName: "currencyIso"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }, cellAttributes: {
        class: 'slds-text-align_right'
        } 
    },
    { label: gc_CPC_SubmittedByColumn, fieldName: 'submittedBy', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_StatusColumn, fieldName: 'orderStatus', initialWidth: 200, sortable: "true" },
];

export default class Gc_CPC_OrderHistoryTable extends LightningElement {

    @api menuData;
    
    label = {
        viewLbl,
        perPageLbl,
        noDataAvailable
    };

    @track columnList = columns;
    initialData = [];
    @track allData;
    data = [];
    @track emptymessage = false;
    @track page = 1;
    @track perpage = 5;
    @track totalpages;
    @track pages = [];
    set_size = 5;
    @track defaultPage = 5;
    @track isPeginationVisible = true;
    @track searchText = '';
    @track filteredRecords;
    @track search = search_label;
    @track sortBy;
    @track sortDirection;
    @track showPageArrows = false;
    @track editFormModal = false;
    @track recordsCount = 0;
    @api selectedRecords = [];
    selection = [];
    isPageSizeVisible = true;
    isBigHeaderRequired = true;
    isSearch = true;
    hideCheckboxColumn = true;
    selectedRowsInTable;

    @track isSandbox;
    @track loadIntPage;

    connectedCallback() {
        //this.getOrgInfo();
        this.menuData = [
            {menuTileLabel: GC_CPC_Order_History, pageToRedirect: gc_CPC_OrderHistoryURL},
            {menuTileLabel: GC_CPC_Order_Reporting, pageToRedirect: GC_CPC_Order_ReportingURL}
        ];
        loadStyle(this, gC_Cpc_Css);
        this.getResults();

        isUserFromIntCountry().then((res)=>{
            this.loadIntPage = res;
        }).catch(()=>{

        })
    }

    getOrgInfo(){
        isSandboxBool()
            .then(isSandboxApex => { 
                this.isSandbox = isSandboxApex; 
            })
    }

    paginationStart() {
        if (this.initialData) {
            this.data = this.initialData;
            this.allData = this.initialData;
            this.setPages(this.data);
            this.trackSpin = this.loadSpinners;

            if (this.initialData.length == 0) {
                this.emptymessage = true;
            } else {
                this.emptymessage = false;
            }

            this.pagesList;
        }
    }

    getResults() {
        this.initialData = [];
        isSandboxBool()
            .then(isSandboxApex => { 
                this.isSandbox = isSandboxApex;
                getHistoryOrdersInfo()
                .then(orddata => {
                    let finalData = [];
                    var tempProgramUrl = '#';
                    
                    for (var i = 0; i < orddata.length; i++) {
                        /*if(this.isSandbox){
                            if(!this.loadIntPage){
                                tempProgramUrl = encodeURI(window.location.origin + '/mycatfinancial/s/' + gc_CPC_OrderReportingURL + '?order=' + this.getValue(orddata[i].Order_Number__c) + '&program=' + this.getValue(orddata[i].Program__r.Id));
                            }
                            else{
                                tempProgramUrl = encodeURI(window.location.origin + '/mycatfinancial/s/' + gc_CPC_OrderReportingURL + '?order=' + this.getValue(orddata[i].Order_Number__c) + '&program=' + this.getValue(orddata[i].Cat_Credit_Program_Name__r.Id));
                            }
                        } else{
                            if(!this.loadIntPage){
                                tempProgramUrl = encodeURI(window.location.origin + '/s/' +gc_CPC_OrderReportingURL + '?order=' + this.getValue(orddata[i].Order_Number__c) + '&program=' + this.getValue(orddata[i].Program__r.Id));
                            }
                            else{
                                 tempProgramUrl = encodeURI(window.location.origin + '/s/' +gc_CPC_OrderReportingURL + '?order=' + this.getValue(orddata[i].Order_Number__c) + '&program=' + this.getValue(orddata[i].Cat_Credit_Program_Name__r.Id));
                            }
                        }*/
                        var baseUrl = window.location.origin + (this.isSandbox ? '/mycatfinancial/s/' : '/s/');
                        var programField = this.loadIntPage ? orddata[i].Cat_Credit_Program_ID__r.Id : orddata[i].Program__r.Id;

                        tempProgramUrl = encodeURI(baseUrl + gc_CPC_OrderReportingURL + '?order=' + this.getValue(orddata[i].Order_Number__c) + '&program=' + this.getValue(programField));
                        let record = {
                        orderUrl: tempProgramUrl,
                        orderNumber: this.getValue(orddata[i].Order_Number__c),
                        orderDate: this.getValue(orddata[i].Dealer_Sales_Rep__c),
                        programName: this.getValue(orddata[i].Dealer_Code__c),
                        amountIssued: this.getValue(orddata[i].Total_Amount_Issued__c),
                        submittedBy: this.getValue(orddata[i].Owner_FullName__c),
                        orderStatus: this.getValue(orddata[i].Order_Status__c),
                        //currencyIso: this.getValue(orddata[i].Program__r.CurrencyIsoCode) || ''
                    };
                    if(this.loadIntPage){
                        record.currencyIso = this.getValue(orddata[i].Cat_Credit_Program_ID__r.CurrencyIsoCode);
                    }
                    else{
                        record.currencyIso = this.getValue(orddata[i].Program__r.CurrencyIsoCode);
                    }
                    finalData.push(record);
                }
                this.initialData = [...finalData];
                this.paginationStart();
            })
            .catch(error => {
                this.errors = error;
            });
        })
    }

    setPages = (initialData) => {
        let numberOfPages = Math.ceil(initialData.length / this.perpage);
        if (numberOfPages > 0)
            this.showPageArrows = true;
        else
            this.showPageArrows = false;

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
        // START This logic is used to maintaim selction of row after page switch in data table
        this.template.querySelector(
            '[data-id="datarow"]'
        ).selectedRows = this.selection;
        // END This logic is used to maintaim selction of row after page switch in data table
    }

    onPrev = () => {
        --this.page;
        this.pagesList;
        // START This logic is used to maintaim selction of row after page switch in data table
        this.template.querySelector(
            '[data-id="datarow"]'
        ).selectedRows = this.selection;
        // END This logic is used to maintaim selction of row after page switch in data table
    }

    onPageClick = (e) => {
        this.page = parseInt(e.target.dataset.id, 10);
        // START This logic is used to maintaim selction of row after page switch in data table
        this.template.querySelector(
            '[data-id="datarow"]'
        ).selectedRows = this.selection;
        // END This logic is used to maintaim selction of row after page switch in data table
    }

    updatePageSize(event) {
        this.pages = [];
        this.page = 1;
        this.perpage = event.target.value;
        this.set_size = event.target.value;

        this.setPages(this.data);
        this.pagesList;
    }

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

    get options() {
        return [{ label: '10', value: '10' },
            { label: '25', value: '25' },
            { label: '50', value: '50' },
            { label: '100', value: '100' },
        ];
    }

    searchData(event) {
        this.searchText = event.target.value;
        if (this.searchText && this.searchText.length >= 1) {
            var filteredRecords = [];
            for (var index in this.initialData) {
                var record = this.initialData[index];
                for (var key in record) {
                    var value = record[key].toString();
                    if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
                        filteredRecords.push(record);
                    }
                }
            }
            this.filteredRecords = this.removeDuplicates(filteredRecords);
        } else {
            this.filteredRecords = this.allData;
        }
        this.filterRecords(0);
    }

    removeDuplicates(listData) {
        var jsonObject = listData.map(JSON.stringify);
        var uniqueSet = new Set(jsonObject);
        var uniqueArray = Array.from(uniqueSet).map(JSON.parse);
        return uniqueArray;
    }
    //Handle Sort
    handleSortdata(event) {
        // field name
        this.sortBy = event.detail.fieldName;
        // sort direction
        this.sortDirection = event.detail.sortDirection;
        // calling sortdata function to sort the data based on direction and selected field
        this.sortData(event.detail.fieldName, event.detail.sortDirection);
    }

    sortData(fieldname, direction) {
        // serialize the data before calling sort function
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return typeof a[fieldname] == 'string' ? a[fieldname].toLowerCase() : a[fieldname];
        };
        // cheking reverse direction 
        let isReverse = direction === 'asc' ? 1 : -1;
        // sorting data 
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        // set the sorted data to data table data
        this.data = parseData;
    }
}