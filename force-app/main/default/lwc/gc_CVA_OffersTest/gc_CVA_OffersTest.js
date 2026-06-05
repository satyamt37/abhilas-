import { LightningElement, track, api} from 'lwc';
import getCvaOfferModel from "@salesforce/apex/GC_CVA_OffersController.getCvaOfferModel";
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

//custom labels
import GC_CVA_CVA_Offers from "@salesforce/label/c.GC_CVA_CVA_Offers";
import GC_CVA_Add_Equipment from "@salesforce/label/c.GC_CVA_Add_Equipment";
import GC_CVA_Model_Search from "@salesforce/label/c.GC_CVA_Model_Search";
import GC_CVA_Equipment_Status from "@salesforce/label/c.GC_CVA_Equipment_Status";
import GC_CVA_New from "@salesforce/label/c.GC_CVA_New";
import GC_CVA_Equipment_Status_Used from "@salesforce/label/c.GC_CVA_Equipment_Status_Used";
import GC_CVA_Equipment_Status_RentalConversion from "@salesforce/label/c.GC_CVA_Equipment_Status_RentalConversion";
import GC_CVA_SerialNumber from "@salesforce/label/c.GC_CVA_SerialNumber";
import GC_CVA_AddEquipment from "@salesforce/label/c.GC_CVA_AddEquipment";
import GC_CVA_SerialMismatch_Message from "@salesforce/label/c.GC_CVA_SerialMismatch_Message";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";
import GC_CVA_SaveContinue from "@salesforce/label/c.GC_CVA_SaveContinue";
import GC_CVA_Quote_Details_Cancel_Modal_Header from "@salesforce/label/c.GC_CVA_Quote_Details_Cancel_Modal_Header";
import GC_CVA_Exit_Quote_Info from "@salesforce/label/c.GC_CVA_Exit_Quote_Info";
import GC_CVA_Cancel from "@salesforce/label/c.GC_CVA_Cancel";
import GC_CVA_DoNotSave from "@salesforce/label/c.GC_CVA_DoNotSave";
import GC_CVA_Equipment_Summary from "@salesforce/label/c.GC_CVA_Equipment_Summary";
import GC_CVA_Add_CVA_Offers_Title from "@salesforce/label/c.GC_CVA_Add_CVA_Offers_Title";
import GC_CVA_Add_CVA_Offers_Message from "@salesforce/label/c.GC_CVA_Add_CVA_Offers_Message";


export default class Gc_CVA_Offers extends NavigationMixin(LightningElement) {
	// custom labels 
	labels = {
		GC_CVA_CVA_Offers,
		GC_CVA_Add_Equipment,
		GC_CVA_Model_Search,
		GC_CVA_Equipment_Status,
		GC_CVA_New,
		GC_CVA_Equipment_Status_Used,
		GC_CVA_Equipment_Status_RentalConversion,
		GC_CVA_SerialNumber,
		GC_CVA_AddEquipment,
		GC_CVA_SerialMismatch_Message,
		GC_CVA_SaveExit,
		GC_CVA_SaveContinue,
		GC_CVA_Quote_Details_Cancel_Modal_Header,
		GC_CVA_Exit_Quote_Info,
		GC_CVA_Equipment_Summary,
		GC_CVA_Cancel,
		GC_CVA_DoNotSave
	}
		
	showHeaderButton = "false";
	@track modelNumber = "";
	@track status = "";
	@track openModal = false;
	@track openCancelQuotePopup = false;
	@track hasProducts = false;
	suggestionData;

	// base object for each product that will need to be stored in Salesforce
	productTemplate = {
		modelNumber: '',
		status: '',
		serialNumber: '',
		cvaOffers: [] // this data will be populated and handled in the gc_CVA_ProductCard LWC
	}

	// an array of product cards
	products = [];

	// a map of unique keys to products (unique keys are used to associate updates from each child gc_CVA_ProductCard LWC element with the right product here)
	uuidMap = {};

	get options() {
		return [
			{ label: GC_CVA_New, value: 'New' },
			{ label: GC_CVA_Equipment_Status_Used, value: 'Used' },
			{ label: GC_CVA_Equipment_Status_RentalConversion, value: 'Rental Conversion' },
		];
	}
	
	handleModelNumber(event){
		this.modelNumber = event.target.value;
	}

	handleEquipmentStatus(event){
		this.status = event.target.value;
	}

	get disableBtn(){
		return !this.status || !this.modelNumber;
	}

	get disableSaveBtn(){
		return !this.hasProducts;
	}

	handleSearch(event){
		this.suggestionData = [];
		let searchString = event.detail.searchString;
		console.log('searchString***',searchString);
		let suggestions = [];
		getCvaOfferModel({
			searchString : searchString
		})
		.then((result) => {
			if(result && result.length){
				let models = [];
				result.forEach(function(suggestion){
					let model = suggestion.Model__c;
					if(models.indexOf(model)==-1){
						let sugg = {};
						sugg.Id = model;
						sugg.Name = model;
						sugg.Lines = [];
						sugg.Lines.push(model);
						models.push(model);
						suggestions.push(sugg);
					}
				});
				this.suggestionData = suggestions;
			}
		})
		.catch((error) => {
			console.log(error);
		});
	}
	get suggestionname(){
		console.log('Suggestions = '+this.suggestionData);
		if(this.suggestionData != undefined && this.suggestionData != null){
		return this.suggestionData[0].Name;
		}
	}
	handleSuggestion(event){
		this.modelNumber = event.detail.recordId;
	}
	handleClear(event){
		this.modelNumber = null;
	}
	addProduct(event){
		let isValid = (this.modelNumber) ? true : false;
		if(isValid){
			let product = {... this.productTemplate};
			product.modelNumber = this.modelNumber;
			this.template.querySelectorAll('lightning-input, lightning-combobox').forEach(element => {
				if(isValid){
					isValid = element.reportValidity();
					if(isValid){
						product[element.name] = element.value;
					}
				}
			});
			if(isValid){
				this.status = "";
				this.modelNumber = "";
				this.template.querySelectorAll('c-gc-_-c-v-a-_-generic-suggestion-field').forEach((child)=>{
					child.clearInput();
				});
				this.template.querySelectorAll('lightning-input, lightning-combobox').forEach(element => {
					element.value = "";
				});
				product.key = this.generateUniqueKey();
				this.products.push(product);
				this.uuidMap[product.key] = product;
				this.hasProducts = true;
			}
		}
	}

	get canSaveAndContinue(){
		let canSaveAndContinue = false;
		if(this.hasProducts){
			this.products.forEach((product)=>{
				if(product.cvaOffers && product.cvaOffers.length>0){
					canSaveAndContinue = true;
				}
			});
		}
		return canSaveAndContinue;
	}

	// event handler for handling a product clone
	handleProductClone(event){
		let clonedProduct = {... event.detail};
		clonedProduct.key = this.generateUniqueKey();
		this.uuidMap[clonedProduct.key] = clonedProduct;
		let products = [];
		this.products.forEach((product)=>{
			products.push(product);
		});
		products.push(clonedProduct);
		this.products = products;
		this.hasProducts = true;
	}

	// event handler for handling a product deletion
	handleProductDelete(event){
		let productKey = event.detail.key;
		this.uuidMap[productKey] = null;
		let products = [];
		this.products.forEach((product)=>{
			if(product.key!==productKey){
				products.push(product);
			}
		});
		this.products = products;
		this.hasProducts = this.products.length > 0;
	}

	// event handler for handling a product update
	handleProductUpdate(event){
		let updatedProduct = event.detail;
		let products = [];
		this.products.forEach((product)=>{
			if(product.key===updatedProduct.key){
				products.push(updatedProduct);
			} else {
				products.push(product);
			}
		});
		this.products = products;
		this.uuidMap[updatedProduct.key] = updatedProduct;
	}

	saveAndContinue(){
		if(! this.canSaveAndContinue){
			const evt = new ShowToastEvent({
				title: GC_CVA_Add_CVA_Offers_Title,
				message: GC_CVA_Add_CVA_Offers_Message,
				variant: 'error',
			});
			this.dispatchEvent(evt);
		} else {
			// save and continue
		}
	}
	saveAndExit(){
		if(this.products.length===0){
			this.openCancelQuotePopup = true;
		} else {
			// save and exit
		}
	}
	closeCancelQuotePopup(){
		this.openCancelQuotePopup = false;
	}

	//generate unique keys for each looped item
	generateUniqueKey(){
		let key = null;
		while(key===null || this.uuidMap.hasOwnProperty(key)){
			key = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
				var r = Math.random() * 16 | 0, v = c == 'x' ? r : (r & 0x3 | 0x8);
				return v.toString(16);
			});
		}
		this.uuidMap[key] = null; 
		return key;
	}
	
	cancelConfirm(){
		this.closeCancelQuotePopup();
		this[NavigationMixin.Navigate]({
			type: 'comm__namedPage',
			attributes: {
				name: 'GC_CVA_Quote_Landing__c'
			}
		});
	}
}