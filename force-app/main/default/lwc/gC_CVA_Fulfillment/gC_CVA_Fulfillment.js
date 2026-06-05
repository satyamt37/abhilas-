import { LightningElement, wire, api, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import GC_Fulfillment from "@salesforce/label/c.GC_CVA_Fulfillment";
import GC_PreventativeMaint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import getAsset from "@salesforce/apex/GC_CVA_Fulfillment_Controller.getAsset";
import partsCallout from "@salesforce/apex/GC_CVA_Parts_Callout.partsCallout";
import quantity_label from "@salesforce/label/c.GC_CVA_Quantity";
import part_name_label from "@salesforce/label/c.GC_CVA_Part_Name";
import interval_label from "@salesforce/label/c.GC_CVA_Interval";
import cva_label from "@salesforce/label/c.GC_CVA_Customer_Value_Agreement";
import fufillment_Date_label from "@salesforce/label/c.GC_CVA_Fulfillment_Date";
import Future_Fulfillment from "@salesforce/label/c.GC_CVA_Future_Fulfillment"
import Next_Fulfillment from "@salesforce/label/c.GC_CVA_Next_Fulfillment"
import Past_Fulfillment from "@salesforce/label/c.GC_CVA_Past_Fulfillment"
import GC_CVA_Completed from "@salesforce/label/c.GC_CVA_All_Service_Intervals_Completed";
import noDataAvailable from '@salesforce/label/c.GC_CVA_No_Data_Available';
import cva_Model from "@salesforce/label/c.GC_CVA_Model";
import cva_SerialNumber from "@salesforce/label/c.GC_CVA_Serial_Number";
import cva_Status from "@salesforce/label/c.GC_CVA_Status_Label";
import fulFillmentURL from "@salesforce/label/c.GC_CVA_FulFillmentURL";



const partsColumns = [
	{label: quantity_label, fieldName: 'quantity', type: 'number', sortable: true, initialWidth: 90, typeAttributes: {maximumFractionDigits: '1', minimumFractionDigits: '1'}},
	{label: part_name_label, fieldName: 'partName', type: 'text', sortable: true}
 ];
 
const fulfillmentColumns = [
	{label: interval_label, fieldName: 'intervalSequence', type: 'number', sortable: true},
	{label: fufillment_Date_label, fieldName: 'completionDate', type: 'date', sortable: true}
 ];


export default class GC_CVA_Fulfillment extends LightningElement {
    @track assetData;
    loadSpinners = true;
    loadPartsSpinners = true;
    @api isSearch;
    @api isBlankDataFound;
    @api isBlankDataFoundFuture;
    @api isBlankDataFoundPast;
    isLoading = true;
    searchPlaceholderLabel = 'search_value_label';
    urlId = null;
    urlStateParameters = null;
    accountName = null;
    model = null;
    status = null;
    pm = null;
    description = null;
    isSearch = false;
    partsData = [];
    error = [];
    pastPmData = [];
    futurePmData = [];
    serial;
    interval;
    equipmentConfiguration;
    generation;
    preventativeMaintenance;
    productFamily;
    laborRateCode;
	filterDiscountRate;
    isActive = false;
    @api partsTableColumns = partsColumns;
    @api fulfilmentTableColumns = fulfillmentColumns;
    hidePagination = true;
    hidePageSize = true;
    hideFulfillmentPageSize = false;
    futureListSize = 0;
    pastListSize = 0;
    @api activeLink='future';
    @track isFutureTab = true;
    @track isPastTab = false;
    pastPMblankMessage = '';
    futurePMblankMessage = '';
    pastServiceIntervalBlankMessage = '';
    @track isMobileView = false;

    headerlables = {
        GC_Fulfillment,
        GC_PreventativeMaint,
        Future_Fulfillment,
        Next_Fulfillment,
        Past_Fulfillment,
        cva_label
    }

    labels = {
        GC_CVA_Completed,
        noDataAvailable,
        cva_Model,
        cva_SerialNumber,
        cva_Status,
        fulFillmentURL
    };

    connectedCallback() {

        this.checkMobile();
        window.addEventListener('resize', this.checkMobile.bind(this));

        this.partsTableColumns = partsColumns;
        this.fulfilmentTableColumns = fulfillmentColumns;
        getAsset({assetId: this.urlId})
            .then((result) => {
                this.accountName = result.accountName;
                this.pm = result.preventativeMaintenance;
                this.model = result.model;
                this.serial = result.serialNumber;
                this.status = result.cvaStatus;
                this.description = result.description;
                this.interval = result.currentInterval;
                this.equipmentconfiguration = result.config;
                this.productFamily = result.productFamily;
                this.generation = result.generation;
                this.filterDiscountRate = result.filterDiscountRate;
                this.laborRateCode = result.laborRateCode;
                if(result.cvaStatus == 'ACTIVE'){
                    this.isActive = true;
                }
                if(result.pastPmList && result.pastPmList.length > 0) {
                    this.pastPmData = result.pastPmList;                    
                    this.pastListSize = this.pastPmData.length;
                    this.isBlankDataFoundPast = false;
                }else{
                    this.pastPmData = undefined;
                    this.isBlankDataFoundPast = true;
                }
                if(result.futurePmList && result.futurePmList.length > 0) {
                    this.futurePmData = result.futurePmList;
                    this.futureListSize = this.futurePmData.length;
                    this.isBlankDataFoundFuture = false;
                }else{
                    this.futurePmData = undefined;
                    this.isBlankDataFoundFuture = true;
                    this.futurePMBlankMessage =  this.labels.GC_CVA_Completed;
                }
                // Following logic controls the message we display in the table when no data is available
                // either because there is no data or because all fulfillments are complete
                if(this.pastPmData && this.pastPmData.length > 0 && !(result.futurePmList && result.futurePmList.length > 0) ){
                    this.pastPMBlankMessage = this.labels.GC_CVA_Completed;
                }
                else if(!this.pastPmData && (result.futurePmList && result.futurePmList.length > 0)){
                    this.pastServiceIntervalBlankMessage = this.labels.noDataAvailable;
                }

                this.makePartsCallout();
                // Delay rendering of table components, ensure DOM has painted requestAnimationFrame
                // this logic was added by Vicky to fix the issue with the table not rendering on page load
                requestAnimationFrame(() => {
                    setTimeout(() => {
                        const futureTable = this.template.querySelector('[data-id="futureTable"]');
                        const pastTable = this.template.querySelector('[data-id="pastTable"]');
                        if (futureTable) {
                            futureTable.initDataLoad(this.futurePmData, this.loadSpinners);
                        }
                        if (pastTable) {
                            pastTable.initDataLoad(this.pastPmData, this.loadSpinners);
                        }
                        // Toggle active tab to refresh layout
                        this.isFutureTab = false;
                        this.activeLink = "past";
                        setTimeout(() => {
                            this.isFutureTab = true;
                            this.activeLink = "future";
                        }, 0);
                    }, 0);
                });
                
            })
            .catch(error => {
                this.error = error;
                this.partsData = undefined;
                this.isLoading = false;
                this.isBlankDataFound = true;
                this.loadPartsSpinners = false;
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
     makePartsCallout(){
		partsCallout({
			serialNumber : this.serial,
			interval : this.interval,
			equipmentConfiguration : this.equipmentconfiguration,
			generation : this.generation,
			preventativeMaintenance : this.pm,
			laborRateCode : this.laborRateCode,
            filterDiscountRate : this.filterDiscountRate
		})
		.then((result) => {
			let data = [];
			if(result && result.getPartsListResponse && result.getPartsListResponse.partsList) {
				result.getPartsListResponse.partsList.forEach((row) => {
					data.push(row);
				});
			}
			this.partsData = data;
			this.error = undefined;                 
            this.template.querySelector('[data-id="partsTable"]').initDataLoad(this.partsData,this.loadSpinners)
            .then((result) => {
                this.isLoading = false;
                this.loadPartsSpinners = false;
                this.isBlankDataFound = partsData.length===0;
            });
            
		})
		.catch((error) => {
			if(error) {
				this.error = error;
				this.partsData = undefined;       
                this.isLoading = false;
                this.loadPartsSpinners = false; 
                this.template.querySelector('[data-id="partsTable"]').initDataLoad(this.partsData,this.loadSpinners);
				this.isBlankDataFound = true;
			}
		});
	}
    get divClass() {
        return this.activeLink == 'future' ? 'ContractHeader activeLink' : 'ContractHeader';
    }
     get divClass1() {
        return this.activeLink == 'past' ? 'ContractHeader activeLink' : 'ContractHeader';
    }
     handlePastTab() {
        this.isFutureTab = false;
        this.isPastTab = true;
        this.activeLink = 'past';
    }

    handleFutureTab() {
        this.isFutureTab = true;
        this.isPastTab = false;
        this.activeLink = 'future';
    }

    checkMobile() {
        this.isMobileView = window.innerWidth <= 768;
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkMobile.bind(this));
    }


}