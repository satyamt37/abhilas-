import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { loadStyle } from "lightning/platformResourceLoader";
import getPayments from "@salesforce/apex/GC_CVA_PaymentInfoController.getPayments";
import generatePaymentDuePDF from "@salesforce/apex/GC_CVA_PaymentInfoController.generatePaymentDuePDF";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

//import labels
import search_value from "@salesforce/label/c.GC_CA_SearchValue";
import cva from "@salesforce/label/c.GC_CVA_Customer_Value_Agreement";
import preventative_maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import GC_CVA_Start_Date from "@salesforce/label/c.GC_CVA_Start_Date";
import GC_CVA_End_Date from "@salesforce/label/c.GC_CVA_End_Date";
import GC_CVA_Apply from "@salesforce/label/c.GC_CVA_Apply";
import GC_CVA_Reset from "@salesforce/label/c.GC_CVA_Reset";
import GC_CVA_PaymentDue_Title from "@salesforce/label/c.GC_CVA_PaymentsDue_Title";
import GC_CVA_PaymentDue_DateRange from "@salesforce/label/c.GC_CVA_PaymentsDue_DateRange";
import GC_CVA_Print_View from "@salesforce/label/c.GC_CVA_Print_View";
import GC_CVA_PaymentDueButton from "@salesforce/label/c.GC_CVA_PaymentDueButton";
import StartDate_EndDate_validation_message from "@salesforce/label/c.GC_CA_ErrorMessageForStartAndEndDateValidation";
import StartDate_EndDate_blank_value_validation_message from "@salesforce/label/c.GC_CA_PleaseEnterBothStartDateAndEndDate";
import cva_Model from "@salesforce/label/c.GC_CVA_Model";
import cva_SerialNumber from "@salesforce/label/c.GC_CVA_Serial_Number";
import cva_Status from "@salesforce/label/c.GC_CVA_Status_Label";

export default class gc_CVA_Payment_Due extends LightningElement {
    //datatable variables
    isLoaded = false;
    isLoading = false;
    isSearch = true;
    isBlankDataFound = false;
    setFlag = false;
    loadSpinners = true;
    bypassMobile = true;
    isMobile = false;
    itemsToDisplayPerPage = 10;
    data = [];
    @track filteredData = [];
    currencyCode = 'USD';

    standardColumns = [
        {label: 'Due Date', fieldName: 'dueDate', type: 'date-local', sortable: true},
        {label: 'Payment Amount', fieldName: 'paymentAmount', type: 'currency', sortable: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Tax Amount', fieldName: 'taxAmount', type: 'currency', sortable: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Total Due', fieldName: 'totalDue', type: 'currency', sortable: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Applied', fieldName: 'appliedAmount', type: 'currency', sortable: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Remaining', fieldName: 'remainingAmount', type: 'currency', sortable: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
    ];
    mobileColumns = [
        {label: 'Due Date', fieldName: 'dueDate', type: 'date-local', sortable: true, initialWidth: 125, wrapText: true},
        {label: 'Payment Amount', fieldName: 'paymentAmount', type: 'currency', sortable: true, initialWidth: 140, wrapText: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Tax Amount', fieldName: 'taxAmount', type: 'currency', sortable: true, initialWidth: 140, wrapText: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Total Due', fieldName: 'totalDue', type: 'currency', sortable: true, initialWidth: 140, wrapText: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Applied', fieldName: 'appliedAmount', type: 'currency', sortable: true, initialWidth: 140, wrapText: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
        {label: 'Remaining', fieldName: 'remainingAmount', type: 'currency', sortable: true, initialWidth: 140, wrapText: true, typeAttributes: { currencyCode: this.currencyCode, currencyDisplayAs: 'code'}},
    ];
    get columns() {
        return this.isMobile ? this.mobileColumns : this.standardColumns;
    }

    hrefdata;
    startDate = null;
    endDate = null;

    //dynamic labels for header
    accountName = null;
    model = null;
    status = null;
    pm = null;
    urlId = null;
    isActive = false;

    //custom labels
    labels = {
        search_value,
        cva,
        preventative_maint,
        GC_CVA_Start_Date,
        GC_CVA_End_Date,
        GC_CVA_Apply,
        GC_CVA_Reset,
        GC_CVA_PaymentDue_Title,
        GC_CVA_PaymentDue_DateRange,
        GC_CVA_Print_View,
        GC_CVA_PaymentDueButton,
        cva_Model,
        cva_SerialNumber,
        cva_Status
    };

    connectedCallback() {
        loadStyle(this, GC_CVA_CSS + "/gcCvaPaymentInfo.css");
        this.isLoading = true;
        this.checkMobile();
        window.addEventListener('resize', this.checkMobile.bind(this));
        getPayments({assetId: this.urlId})
            .then((result) => {
                this.accountName = result.accountName;
                this.pm = result.preventativeMaintenance;
                this.model = result.model;
                this.serial = result.serialNumber;
                this.status = result.cvaStatus;
                if(result.cvaStatus == 'ACTIVE'){
                    this.isActive = true;
                }
                this.data = result.paymentList;
                if(this.data.length != 0){
                    this.getResults();
                }

                this.isLoading = false;
                this.isLoaded = true;
            })
            .catch(error => {
                this.error = error;
                this.isLoading = false;
                this.isBlankDataFound = true;
            });
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.setParametersBasedOnUrl();
        }
    }
    
    setParametersBasedOnUrl() {
        this.urlId = this.urlStateParameters.Id || null;
    }

    async exportData(event) {
        //TODO - implement Print View functionality
        event.preventDefault();
        try{
            const pdfBase64 = await generatePaymentDuePDF({assetId: this.urlId});
            const blob = this.base64ToBlob(pdfBase64, 'application/pdf');
            const link = document.createElement('a');
            link.href = URL.createObjectURL(blob);
            link.target = '_blank';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(link.href);
        }catch(error){
            this.showErrorToast('Error Generating PDF');
            
        }
    }
    base64ToBlob(base64){
        const byteCharacters = atob(base64);
        const byteLength = byteCharacters.length;
        const byteArray = new Uint8Array(byteLength);
        for(let i=0; i<byteLength; i++){
            byteArray[i] = byteCharacters.charCodeAt(i);
        }
        return new Blob([byteArray], {type: 'application/pdf'});
    }

    resetSearch() {
        this.startDate = null;
        this.endDate = null;
        this.filteredData = this.data;
        const dataTable = this.template.querySelector('[data-id="paymentsDueTable"]');
        if(dataTable) {
                dataTable.initDataLoad(this.filteredData, this.loadSpinners);
                dataTable.resetPegination();
            }
    }

    getResults() {
        this.isLoaded = false;
        let filter = [];
        const dataTable = this.template.querySelector('[data-id="paymentsDueTable"]');
        if((!this.endDate && this.startDate) || (this.endDate && !this.startDate)) {
            this.showErrorToast(StartDate_EndDate_blank_value_validation_message);
            this.isLoaded = true;
        } else if(Date.parse(this.endDate) <= Date.parse(this.startDate)) {
            this.showErrorToast(StartDate_EndDate_validation_message);
            this.isLoaded = true;
        } else {
            this.data.forEach(row => {
                let dueDate = Date.parse(row.dueDate);
                if((this.startDate === null && this.endDate === null) || (dueDate >= Date.parse(this.startDate) && dueDate <= Date.parse(this.endDate))) {
                    filter.push(row);
                }
            });
            this.filteredData = filter;
            if(this.filteredData.length === 0) {
                this.isBlankDataFound = true;
                if(dataTable) {
                    dataTable.initDataLoad(this.filteredData, this.loadSpinners);
                    dataTable.resetPegination();
                }
            } else {
                this.isBlankDataFound = false;
                if(dataTable) {
                    dataTable.initDataLoad(this.filteredData, this.loadSpinners);
                    dataTable.resetPegination();
                }
            }
            this.isLoaded = true;
        }
    }

    updateValue(event) {
        let name = event.target.name;
        let value = event.target.value;
        if(value === "") value = null;
        this[name] = value;
    }

    showErrorToast(message) {
        const evt = new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: "error",
            mode: "pester"
        });
        this.dispatchEvent(evt);
    }

    checkMobile() {
        if(window.innerWidth <= 768) {
            this.isMobile = true;825
        } else {
            this.isMobile = false;
        }
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkMobile.bind(this));
    }
}