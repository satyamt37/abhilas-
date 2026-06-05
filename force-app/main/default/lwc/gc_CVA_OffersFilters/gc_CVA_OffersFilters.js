import { LightningElement, track, api } from 'lwc';

//custom labels
import GC_CVA_Filters from "@salesforce/label/c.GC_CVA_Filters";
import GC_CVA_Term from "@salesforce/label/c.GC_CVA_Term";
import GC_CVA_Yr from "@salesforce/label/c.GC_CVA_Yr";
import GC_CVA_Hours from "@salesforce/label/c.GC_CVA_Hours";
import GC_CVA_Hrs from "@salesforce/label/c.GC_CVA_Hrs";
import GC_CVA_Digital from "@salesforce/label/c.GC_CVA_Digital";
import GC_CVA_Default_Offerings from "@salesforce/label/c.GC_CVA_Default_Offerings";
import GC_CVA_Default_Offerings_Note from "@salesforce/label/c.GC_CVA_Default_Offerings_Note";
import GC_CVA_Reset from "@salesforce/label/c.GC_CVA_Reset";
import GC_CVA_Apply from "@salesforce/label/c.GC_CVA_Apply";
import GC_CVA_Select_a_Service from "@salesforce/label/c.GC_CVA_Select_a_Service";
import GC_CVA_Connect from "@salesforce/label/c.GC_CVA_Connect";
import GC_CVA_ConnectPro from "@salesforce/label/c.GC_CVA_ConnectPro";
import GC_CVA_Performance from "@salesforce/label/c.GC_CVA_Performance";


export default class Gc_CVA_OffersFilters extends LightningElement {
	// filters are controlled via custom metadata -- update defaults in GC_CVA_Settings__mdt.CVAOfferFilterDefaults
	_defaults = {
		termMin: 2,
		termMax: 5,
		termStep: 1,
		hoursMin: 1000,
		hoursMax: 5000,
		hoursStep: 500,
		defaultOfferings: true
	};
	@api filtersReady = false;
	@track filtersRendered = false;
	@track defaultOfferingsChecked = true;
	boolTrue = true;
	boolFalse = false;
	hoursRangeUnits = " " + GC_CVA_Hrs;
	@track disableFilters = false;
	@api dealerCode;
	@api laborRateCode;
	@track filters = {};
	@api isInternalUser = false;

	get defaults(){
		this._defaults.defaultOfferings = !this.isVariablePriced;
		return this._defaults;
	}
	get isVariablePriced(){
		// console.log('@@@DealerId::'+this.dealerCode+'@@@@Laborrate::'+this.laborRateCode);
		return this.dealerCode !== this.laborRateCode && this.isInternalUser;
	}
	
	@api set defaults(value){
		if(value){
			this._defaults = JSON.parse(JSON.stringify(value));
			this._defaults.defaultOfferings = !this.isVariablePriced;
			// console.log('@@@@Default'+this._defaults.defaultOfferings);
			this.defaultOfferingsChecked = this._defaults.defaultOfferings;
		}
	}

	labels = {
		GC_CVA_Filters,
		GC_CVA_Term,
		GC_CVA_Yr,
		GC_CVA_Hours,
		GC_CVA_Hrs,
		GC_CVA_Digital,
		GC_CVA_Default_Offerings,
		GC_CVA_Default_Offerings_Note,
		GC_CVA_Reset,
		GC_CVA_Apply,
	};

	renderedCallback(){
		if(this.filtersReady && ! this.filtersRendered){
			this._defaults.defaultOfferings = !this.isVariablePriced;
			this.defaultOfferingsChecked = this._defaults.defaultOfferings;
			this.filters = {
				termMin: this.defaults.termMin,
				termMax: this.defaults.termMax,
				hoursMin: this.defaults.hoursMin,
				hoursMax: this.defaults.hoursMax,
				digitalServices: "",
				defaultOfferings: this.defaults.defaultOfferings
			};
			this.filtersRendered = true;
			if(this.defaultOfferingsChecked){
				// console.log('@@@@Default'+this.defaultOfferingsChecked);
				const instance = this;
				setTimeout(function(){
					instance._defaults.defaultOfferings = true;
					instance.filters.defaultOfferings = true;
					instance.disableFilters = true;
				}, 200);
			}
		}
	}
	
	get digitalOptions(){
		return [
			{
				label: GC_CVA_Select_a_Service,
				value: ""
			},
			{
				label: GC_CVA_Connect,
				value: "Connect"
			},
			{
				label: GC_CVA_ConnectPro,
				value: "ConnectPro"
			},
			{
				label: GC_CVA_Performance,
				value: "Performance"
			}
		];
	}

	resetFilters(event){
		this.filters = {
			termMin: this.defaults.termMin,
			termMax: this.defaults.termMax,
			hoursMin: this.defaults.hoursMin,
			hoursMax: this.defaults.hoursMax,
			digitalServices: "",
			defaultOfferings: this.defaults.defaultOfferings
		};
		this.template.querySelectorAll('c-gc_-c-v-a-_-generic-slider').forEach((child)=>{
			child.reset();
		});
		this.template.querySelectorAll('select').forEach((child)=>{
			child.value = "";
		});
		if(this.filters.defaultOfferings || (event && event.target && event.target.checked)){
			this.filters.defaultOfferings = true;
			this.disableFilters = true;
		} else {
			this.template.querySelectorAll('lightning-input.default-offering-checkbox').forEach((checkbox)=>{
				checkbox.checked = false;
			});
			this.disableFilters = false;
		}
	}

	toggleDefault(event){
		if(event.target.checked){
			this.resetFilters(event);
		} else {
			this.filters.defaultOfferings = false;
			this.disableFilters = false;
		}
	}

	updateHours(event){
		this.filters.hoursMin = event.detail.start;
		this.filters.hoursMax = event.detail.end;
	}

	updateTerm(event){
		this.filters.termMin = event.detail.start;
		this.filters.termMax = event.detail.end;
	}

	updateDigitalOffering(event){
		this.filters.digitalServices = event.target.value;
	}

	applyFilters(event){
		this.dispatchEvent(new CustomEvent('apply', {
            detail: {
                filters: this.filters
            }
        }));
	}
}