import { LightningElement, api, track, wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import getOffersAndBuydowns from '@salesforce/apex/GC_CVA_OfferingsAndBuydownCallout.getOffersAndBuydowns';
import getSetting from '@salesforce/apex/GC_CVA_Utilities.getSetting';
import getUserInfo from '@salesforce/apex/GC_CVA_Utilities.getUserInfo';

// custom labels
import GC_CVA_No_SerialNumber from "@salesforce/label/c.GC_CVA_No_SerialNumber";
import GC_CVA_SerialNumber from "@salesforce/label/c.GC_CVA_SerialNumber";
import GC_CVA_SerialMismatch_Message from "@salesforce/label/c.GC_CVA_SerialMismatch_Message";
import GC_CVA_No_Offers_Info from "@salesforce/label/c.GC_CVA_No_Offers_Info";
import GC_CVA_Discounting_Info from "@salesforce/label/c.GC_CVA_Discounting_Info";	
import GC_CVA_Delete from "@salesforce/label/c.GC_CVA_Delete";
import GC_CVA_Clone from "@salesforce/label/c.GC_CVA_Clone";
import GC_CVA_CVA_Offers from "@salesforce/label/c.GC_CVA_CVA_Offers";
import GC_CVA_Delete_Product_Confirm from "@salesforce/label/c.GC_CVA_Delete_Product_Confirm";
import GC_CVA_Cancel_Confirm from "@salesforce/label/c.GC_CVA_Cancel_Confirm";
import GC_CVA_Add_CVA_Offers_Title from "@salesforce/label/c.GC_CVA_Add_CVA_Offers_Title";
import GC_CVA_Filters from "@salesforce/label/c.GC_CVA_Filters";
import GC_CVA_CVA_Discounting from "@salesforce/label/c.GC_CVA_CVA_Discounting";
import GC_CVA_Discounting_Selected from "@salesforce/label/c.GC_CVA_Discounting_Selected";
import GC_CVA_CVA_Offers_Selected from "@salesforce/label/c.GC_CVA_CVA_Offers_Selected";
import GC_CVA_Customer_Deposit from "@salesforce/label/c.GC_CVA_Customer_Deposit";
import GC_CVA_Model from "@salesforce/label/c.GC_CVA_Model";
import GC_CVA_Equipment_Status from "@salesforce/label/c.GC_CVA_Equipment_Status";
import GC_CVA_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_FilterDiscountCode from "@salesforce/label/c.GC_CVA_FilterDiscountCode";
import GC_CVA_Labor_Rate_Code from "@salesforce/label/c.GC_CVA_Labor_Rate_Code";
import GC_CVA_Clone_Error from "@salesforce/label/c.GC_CVA_Clone_Error";

export default class Gc_CVA_ProductCard extends LightningElement {
	@api dealerid;
	@api oppId;
	@api dealerCode;
	@api participantOverride = false;
	@api isApiActive = false;
	@track hasApiError = false;
	@track apiResponseMessage;
	@track offersFromApi = [];
	@track programsFromApi = [];
	@track currentDealerId;
	@track currentParticipantOverride;
	@track isInternalUser = false;
	
	editSerialNumber = false;
	serialNumber = "";
	addOffersModal = false;
	activeSections = ['filters', 'discounting', 'offers'];
	@track filterDefaults = {};
	@track filters = {};
	@track discounts = {};
	@track cvaOffers = [];
	@track hasOffers = false;
	@track hasDiscounts = false;
	cssLoaded = false;
	cfasCustomerDeposit;
	@track _product;
	@track filtersReady = false;
	@track offersReady = false;
	@track discountsReady = false;
	@api defaultFilterSettingName = "CVAOfferFilterDefaults";
	@track firstRun = true;
	@api filterDiscountPicklist = [];

	labels = {
		GC_CVA_No_SerialNumber,
		GC_CVA_SerialNumber,
		GC_CVA_SerialMismatch_Message,
		GC_CVA_No_Offers_Info,
		GC_CVA_Discounting_Info,
		GC_CVA_Delete,
		GC_CVA_Clone,
		GC_CVA_CVA_Offers,
		GC_CVA_Add_CVA_Offers_Title,
		GC_CVA_Filters,
		GC_CVA_CVA_Discounting,
		GC_CVA_Discounting_Selected,
		GC_CVA_CVA_Offers_Selected,
		GC_CVA_Customer_Deposit,
		GC_CVA_Model,
		GC_CVA_Equipment_Status,
		GC_CVA_Serial_Number,
		GC_CVA_FilterDiscountCode,
		GC_CVA_Labor_Rate_Code
	}
	@wire(getUserInfo)
		wiredUserInfo({ error, data }) {
			if (data) {
				this.isInternalUser = data.isInternal;
				this.checkCVAEnabled();
				//console.log('@@@internal'+this.isInternalUser);
			} else if (error) {
				console.error('Error fetching user info:', error);
			}
	}
	@api 
	get product(){
		//console.log('product '+JSON.stringify(this._product));
		return this._product;
	}
	set product(value){
		this._product = value;
		// this.connectedCallback();
		this.resetDiscounts();
		this.checkCVAEnabled();
		console.log('Called here');
	}
	
	connectedCallback() {
		this.initFilterDefaults();
		if(!this.cssLoaded){
			loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
			this.cssLoaded = true;
		}
	}

	disconnectedCallback(){
		this._product = null;
		this.discounts = {};
		this.cvaOffers = [];
	}

	initFilterDefaults(){
		getSetting({type : "Setting", subType : this.defaultFilterSettingName, apexClass : null})
		.then(result=>{
			if(result){
				const filterSettings = JSON.parse(result);
				if(filterSettings){
					for(var key in filterSettings){
						this.filterDefaults[key] = filterSettings[key];
					}
				}
			}
		})
		.catch(error=>{

		})
		.finally(()=>{
			this.filtersReady = true;
			this.resetFilters();
			this.resetDiscounts();
			this.loadOffers();
		})
	}

	resetFilters(){
		if(this.filtersReady){
			this.filters = {
				termMin: this.filterDefaults.termMin,
				termMax: this.filterDefaults.termMax,
				hoursMin: this.filterDefaults.hoursMin,
				hoursMax: this.filterDefaults.hoursMax,
				digitalServices: this.filterDefaults.digitalServices,
				defaultOfferings: this.filterDefaults.defaultOfferings
			};
			if(this.isApiActive){
				this.loadOffers();
			}
		} else {
			this.initFilterDefaults();
		}
	}

	resetDiscounts(){
		let hasDiscounts = false;
		if(this._product && this._product.discounts){
			this.discounts = JSON.parse(JSON.stringify(this._product.discounts));
			for(let key in this._product.discounts){
				if(key==="programs"){
					if(this._product.discounts.programs){
						this._product.discounts.programs.forEach((program)=>{
							if(program.selected){
								hasDiscounts = true;
							}
							
						});
					}
				} else {
					if(this._product.discounts[key]){
						hasDiscounts = true;
					}
					
				}
			}
		} else {
			this.discounts = {
				cfasCustomerDeposit: null,
				fpdDiscount: null,
				cfasDiscount: null,
				dealerDiscount: null,
				programs: []
			};
		}
		let valueUpdated = this.hasDiscounts != hasDiscounts;
		this.hasDiscounts = hasDiscounts;
		if(valueUpdated){
			this.initDiscounts();
		}
	}
		
	loadOffers(toggle){
		if(this.dealerid){ // only load offers if dealerid is set
			this.offersReady = false;
			if(toggle || this.firstRun || ((!this.programsFromApi || !this.programsFromApi.length) && (this.currentDealerId != this.dealerid || (this.currentParticipantOverride != this.participantOverride && this.participantOverride == true)))){
				this.discountsReady = false;
			}
			let cvaOffers = [];
			let cvaOffersKeys = [];
			let selectedOffers = [];
			let savedOffers = [];
			let hasOffers = false;
			if(this.product && this.product.cvaOffers && this.product.cvaOffers.length){
				JSON.parse(JSON.stringify(this.product.cvaOffers)).forEach((offer)=>{
					if((Object.keys(offer).length)) {
						offer.key = (offer.id) ? offer.id : ((this.isApiActive) ? offer.priceId : offer.refId);
						savedOffers.push(offer);
						cvaOffersKeys.push(offer.key);
						if(offer.selected || offer.accepted) hasOffers = true;
					}
				});
			}
			if(this.cvaOffers && this.cvaOffers.length) {
				JSON.parse(JSON.stringify(this.cvaOffers)).forEach((offer)=>{
					offer.key = (offer.id) ? offer.id : ((this.isApiActive) ? offer.priceId : offer.refId);
					if(offer.selected && !cvaOffersKeys.includes(offer.key)){
						selectedOffers.push(offer);
						cvaOffersKeys.push(offer.key);
						hasOffers = true;
					}
				});
			}
			cvaOffers = [...selectedOffers, ...savedOffers];
			this.hasOffers = hasOffers;
			if(toggle){
				this.toggleOffersModal();
			}
			if(this.isApiActive){
				if(toggle || this.firstRun || this.currentParticipantOverride!==this.participantOverride  || this.currentDealerId!==this.dealerid){
					this.firstRun = false;
					this.currentParticipantOverride = this.participantOverride;
					this.currentDealerId = this.dealerid;
					const params = {
						model : this.product.modelNumber,
						machineStatus : this.product.status,
						dealerId : this.dealerid,
						oppId : this.oppId,
						dealerDefaultOffers : false, // handled on client side
						internalCvaOverride : this.participantOverride,
						filterDiscountCode: this.product.discountcode,
						laborRateCode: this.product.laborrate
					}
					getOffersAndBuydowns({ req : params})
					.then((result)=>{
						if(result && result.offers && result.offers.length){
							this.offersFromApi = result.offers;
						}
						if(!this.discountsReady){
							let hasApiPrograms = false;
							if(result && result.programs && result.programs.length){
								this.programsFromApi = result.programs;
								hasApiPrograms = true;
							}
							if(!hasApiPrograms){
								this.apiResponseMessage = null;
								if(result && result.responseStatus){
									this.apiResponseMessage = result.responseStatus.message;
								}
								if(!this.apiResponseMessage){
									this.apiResponseMessage = "error";
								} else if(this.apiResponseMessage == "Success") {
									this.apiResponseMessage = "No matching records found";
								}
							}
						}
					  

						this.filterAndNormalizeOffersFromApi(cvaOffers);
					 
						
					})
					.catch((error)=>{
						// console.log('error: ', error);
						this.hasApiError = true;
					})
					.finally(()=>{
						this.offersReady = true;
						this.discountsReady = true;
					})
				} else {
					this.filterAndNormalizeOffersFromApi(cvaOffers);
					this.offersReady = true;
				}
			}
		}
	}

	filterAndNormalizeOffersFromApi(cvaOffers){
		const filteredOffers = this.offersFromApi.filter(offer => {
			let term = parseInt(offer.term);
			let hours = parseInt(offer.hours);
			let isVariablePricing =  (this.product.laborrate != this.dealerCode && this.isInternalUser);
			//console.log(isVariablePricing);

			return (
				term >= this.filters.termMin && 
				term <= this.filters.termMax && 
				hours >= this.filters.hoursMin && 
				hours <= this.filters.hoursMax && 
				(!this.filters.digitalServices || this.filters.digitalServices == offer.digitalService) && 
				(isVariablePricing || (!this.filters.defaultOfferings || offer.isDefault))
			);
		});
		const resultArray = [];
		filteredOffers.forEach(offer => {
			let hasOffer = false;
			cvaOffers.forEach(off => {
			if(!hasOffer){
					if(off.priceId===offer.priceId){
						hasOffer = true;
					}
				}
			});
			if(!hasOffer){
				let tempOffer = {
					refId : null, // no longer used
					priceId : offer.priceId,
					key : offer.priceId,
					description : offer.priceDescription,
					totalPrice : offer.totalPrice,
					discount : offer.totalPrice,
					digitalService : offer.digitalService,
					hours : offer.hours,
					pmDescription : offer.preventativeMaintenance,
					term : offer.term,
					filterDiscount: offer.filterDiscount ? offer.filterDiscount : 0,
					productGroup : offer.productGroup,
					selected : false,
					accepted : false
				};
				resultArray.push(tempOffer);
			}
		});
		this.cvaOffers = [...new Set([...cvaOffers, ...resultArray])];
		this.initDiscounts();
	}
	
	handleSerialnumberChange(event){
		this.serialNumber = event.target.value;
	}

	handleSerialNumberEdit(){
		this.editSerialNumber = true;
		const instance = this;
		window.setTimeout(function(){
			instance.template.querySelector('lightning-input').focus();
		},300);
	}
	handleInputFocus(event){
		let eventName = event.target.name;
		console.log('name: ' + eventName);
		let isValid = this.template.querySelector('lightning-input').reportValidity();
		if(isValid){
			let updatedProduct = {...this.product};
			if (eventName === 'serialNumber'){
				updatedProduct.serialNumber = this.serialNumber;
				this.serialNumber = "";
				this.editSerialNumber = false;
			} else if(eventName === 'laborrate'){
				console.log('this.laborrate' + this.laborRate);
				updatedProduct.laborrate = this.laborRate;
				this.laborRate = "";
				this.editLaborRateCode = false;
				
			}
			
			this.updateProduct(updatedProduct);
		}
	}
	
	handleEnter(event){
		if(event.keyCode === 13){
		  	this.handleInputFocus();
		}
	}

	deleteProduct(event){
		if(confirm(GC_CVA_Delete_Product_Confirm)){
			// TODO :: do we want to delete the product from the database immediately or only after "save" button is hit?
			const deleteProductEvent = new CustomEvent("deleteproduct", {
				detail: this.product
			});
			this.dispatchEvent(deleteProductEvent);
		}
	}

	cloneProduct(event){
		let clone = {...this.product};
		if(this.isInternalUser){
		clone.discountcode = '';
		clone.laborrate = '';
		}
		else{
			clone.discountcode = this.product.discountcode;
		}
		const cloneProductEvent = new CustomEvent("cloneproduct", {
			detail: clone
		});
		this.dispatchEvent(cloneProductEvent);
	}

	editProductOffers(event){
		console.log('this.product' + this.product);
		/*if (!this.product.laborrate || !this.product.discountcode){
			this.dispatchEvent(new ShowToastEvent({
				message:"Please select Filter Discount Code and Labor Rate Code to Continue",
				variant: "error"
			}));
			return;
		}*/
		
		if(! this.dealerid){
			const validateDealer = new CustomEvent("validatedealer", {
				detail: this.product
			});
			this.dispatchEvent(validateDealer);
			return;
		}
		
		this.loadOffers(true);
		
	}

	cancelOffers(event) {
		if(confirm(GC_CVA_Cancel_Confirm)){
			this.resetFilters();
			this.resetDiscounts();
			let hasOffers = false;
			let cvaOfferMap = {};
			let tempOffers = [];
			if(this.product && this.product.cvaOffers && this.product.cvaOffers.length){
				this.product.cvaOffers.forEach((offer)=>{
					if(offer.id){
						cvaOfferMap[offer.id] = JSON.parse(JSON.stringify(offer));
						cvaOfferMap[offer.id].key = offer.id;
					}
					if(offer.refId){
						cvaOfferMap[offer.refId] = JSON.parse(JSON.stringify(offer));
					}
					if(offer.selected || offer.accepted){
						hasOffers = true;
					}
					// console.log('offer saved to product: ', JSON.parse(JSON.stringify(offer)));
				});
			}
			this.hasOffers = hasOffers;
			let parseData = JSON.parse(JSON.stringify(this.cvaOffers));
			if(parseData && parseData.length){
				parseData.forEach((offer) => {
					if(offer.id && cvaOfferMap.hasOwnProperty(offer.id)){
						tempOffers.push(cvaOfferMap[offer.id]);
					} else if(offer.refId && cvaOfferMap.hasOwnProperty(offer.refId)){
						tempOffers.push(cvaOfferMap[offer.refId]);
					} else {
						offer.selected = false;
						offer.accepted = false;
						tempOffers.push(offer);
					}
				});
			}
			this.cvaOffers = tempOffers;
			this.toggleOffersModal();
		}
	}

	saveCvaOffers(event) {
		let tempOffers = {};
		this._product = JSON.parse(JSON.stringify(this._product));
		let parseData = JSON.parse(JSON.stringify(this.cvaOffers));
		let hasOffers = false;
		let finalOffers = [];
		if(parseData && parseData.length){
			parseData.forEach((offer) => {
				if(offer.selected || offer.accepted) {
					tempOffers[offer.key] = offer;
					hasOffers = true;
				}
			});
		}
		for(let key in tempOffers){
			finalOffers.push(tempOffers[key]);
		}
		this._product.cvaOffers = finalOffers;
		this._product.discounts = this.discounts;
		this.hasOffers = hasOffers;
		this.toggleOffersModal();
		this.resetFilters();
		this.updateProduct(this._product);
	}

	toggleOffersModal() {
		this.addOffersModal = this.addOffersModal ? false : true;
	}

	updateProduct(updatedProduct){
		const updateProductEvent = new CustomEvent("updateproduct", {
			detail: updatedProduct
		});
		this.dispatchEvent(updateProductEvent);
	}

	applyFilters(event){
		for(let key in event.detail.filters){
			this.filters[key] = event.detail.filters[key];
		}
		// console.log('filters=',JSON.parse(JSON.stringify(this.filters)));
		this.loadOffers();
	}

	applyDiscounts(event){
		this.discounts = JSON.parse(JSON.stringify(event.detail.discounts));
		this.hasDiscounts = event.detail.hasDiscounts;
		this.initDiscounts();

	}

	applyOffers(event) {
		// console.log('Applying Offers');
		for(let key in event.detail.offers) {
			this.cvaOffers[key] = event.detail.offers[key];
		}
		this.hasOffers = event.detail.hasOffers;
	}

	initDiscounts() {
		let totalDiscount = 0 + this.getNumericValue(this.discounts.cfasCustomerDeposit) + this.getNumericValue(this.discounts.cfasDiscount) + this.getNumericValue(this.discounts.dealerDiscount) + this.getNumericValue(this.discounts.fpdDiscount);
		if(this.discounts && this.discounts.programs){
			this.discounts.programs.forEach((program)=>{
				if(program.selected){
					totalDiscount += this.getNumericValue(program.amount);
				}
			});
		}
		this.hasDiscounts = totalDiscount > 0;
		// console.log('totalDiscount='+totalDiscount);
		let offers = [];
		if(this.cvaOffers){
			this.cvaOffers.forEach((offer) => {
				let filterDiscount = 0;
				if(offer.hasOwnProperty("filterDiscount")){
					filterDiscount = this.getNumericValue(offer.filterDiscount);
				}
				offer.discount = Math.max(offer.totalPrice - totalDiscount - filterDiscount, 0);
				offers.push(offer);
			});
		}
		this.cvaOffers = offers;
	}

	getNumericValue(value){
		value = parseFloat(value);
		if(isNaN(value)){
			value = 0;
		}
		return value;
	}
	
	editFilterDiscountCode;
	filterDiscountCode;
	handleDiscountCode(event) {
		this.filterDiscountCode = event.target.value;
		let updatedProduct = {...this.product};
		console.log('this.filterDiscountCode' + this.filterDiscountCode);
		updatedProduct.discountcode = this.filterDiscountCode;
		this.filterDiscountCode = "";
		this.editFilterDiscountCode = false;
		this.updateProduct(updatedProduct);
		
	}

	handleDiscountEdit(event){
		this.editFilterDiscountCode = true;
	}

	editLaborRateCode;
	laborRate;
	handleLaborRateChange(event) {
		this.laborRate = event.target.value;
		
	}

	handleRateEdit(event){
		this.editLaborRateCode = true;
		const instance = this;
		window.setTimeout(function(){
			instance.template.querySelector('lightning-input').focus();
		},300);
	}
	
	isCVAEnabled = false;
	checkCVAEnabled() {
		console.log('im in check');
		if(this.isInternalUser){
			this.isCVAEnabled = this._product.laborrate && this._product.discountcode ? false : true;
			console.log(this.isCVAEnabled);
		}
		else{
			this.isCVAEnabled = false;
		}
	}
}