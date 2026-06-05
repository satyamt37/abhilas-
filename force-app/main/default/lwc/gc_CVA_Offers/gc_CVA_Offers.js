import { LightningElement, track, api,wire} from 'lwc';
import getCvaOfferModel from "@salesforce/apex/GC_CVA_OffersController.getCvaOfferModel";
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import getRecordToDelete from '@salesforce/apex/GC_CVA_OffersController.getRecordToDelete';
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import searchByDealerName from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchByDealerName";
import searchSerialNoForModelNumber from "@salesforce/apex/GC_CVA_OffersController.searchSerialNoForModelNumber";
import getEligibleModels from "@salesforce/apex/GC_CVA_EligibleModelsCallout.getEligibleModels";
import isFeatureActive from '@salesforce/apex/GC_CVA_Utilities.isFeatureActive';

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
import GC_CVA_Quote_Details_Cancel_Modal_Header from "@salesforce/label/c.GC_CVA_Quote_Details_Cancel_Modal_Header";
import GC_CVA_Cancel from "@salesforce/label/c.GC_CVA_Cancel";
import GC_CVA_DoNotSave from "@salesforce/label/c.GC_CVA_DoNotSave";
import GC_CVA_Equipment_Summary from "@salesforce/label/c.GC_CVA_Equipment_Summary";
import GC_CVA_Add_CVA_Offers_Title from "@salesforce/label/c.GC_CVA_Add_CVA_Offers_Title";
import GC_CVA_Add_CVA_Offers_Message from "@salesforce/label/c.GC_CVA_Add_CVA_Offers_Message";
import GC_CVA_Update from "@salesforce/label/c.GC_CVA_Update";
import GC_CA_DealerNameTransModel from "@salesforce/label/c.GC_CVA_DealerNameOrDealerCode";
import GC_CVA_Next from "@salesforce/label/c.GC_CVA_Next";
import GC_CVA_Quote_Details_Cancel_Modal_Text from "@salesforce/label/c.GC_CVA_Quote_Details_Cancel_Modal_Text";
import GC_CVA_MachineSerialNumber from "@salesforce/label/c.GC_CVA_MachineSerialNumber";
import gc_CVA_EnterSerialNoToFindModel from "@salesforce/label/c.gc_CVA_EnterSerialNoToFindModel";
import GC_CVA_NoSerialNumberFound from "@salesforce/label/c.GC_CVA_NoSerialNumberFound";
import GC_CVA_Model from "@salesforce/label/c.GC_CVA_Model";
import gc_CVA_SerialNumberValidation from "@salesforce/label/c.gc_CVA_SerialNumberValidation";
import gc_CVA_ParticipantOverride from "@salesforce/label/c.gc_CVA_ParticipantOverride";
import GC_CVA_AfterMarket from "@salesforce/label/c.gc_CVA_Aftermarket";
import GC_CVA_AfterMarketInternal from "@salesforce/label/c.gc_CVA_InternalAftermarket";
import GC_CVA_EligibleModelError from "@salesforce/label/c.GC_CVA_EligibleModelError";
import { getObjectInfo,getPicklistValues } from 'lightning/uiObjectInfoApi';
import PICKLIST_FIELD_FIELD from '@salesforce/schema/Quote.Filter_Discount_Code__c';
import QUOTE_OBJECT from "@salesforce/schema/Quote";
import GC_CVA_Labor_Rate_Code_ErrorMsg from "@salesforce/label/c.GC_CVA_Labor_Rate_Code_ErrorMsg";
import GC_CVA_Labor_Rate_Code from "@salesforce/label/c.GC_CVA_Labor_Rate_Code";
import GC_CVA_Discount_Code from "@salesforce/label/c.GC_CVA_Discount_Code";
import GC_CVA_FilterDiscountCode from "@salesforce/label/c.GC_CVA_FilterDiscountCode";

import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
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
	GC_CVA_Quote_Details_Cancel_Modal_Header,
	GC_CVA_Equipment_Summary,
	GC_CVA_Cancel,
	GC_CVA_DoNotSave,
	GC_CVA_Update,
	GC_CA_DealerNameTransModel,
	GC_CVA_Next,
	GC_CVA_Quote_Details_Cancel_Modal_Text,
	GC_CVA_MachineSerialNumber,
	gc_CVA_EnterSerialNoToFindModel,
	GC_CVA_NoSerialNumberFound,
	GC_CVA_Model,
	gc_CVA_SerialNumberValidation,
	gc_CVA_ParticipantOverride,
	GC_CVA_EligibleModelError,
	GC_CVA_AfterMarket,
	GC_CVA_AfterMarketInternal,
	GC_CVA_Labor_Rate_Code_ErrorMsg,
	GC_CVA_Labor_Rate_Code,
	GC_CVA_Discount_Code,GC_CVA_FilterDiscountCode
}
quoteRecordTypeId;
machineSerialNoOptions = [
	{label: 'Yes', value:"Yes"},
	{label: 'No', value:"No"}
];
knowMachineSerialNumber = true;
showEnterSerialNo = false;
showSerialNoSearchResults = false;
showSerialNoLoading = false;
serialNoValue;

_quote;
@track isscrolled = false;
@track showAddEquipmentBox = false;
	
showHeaderButton = "false";
@api dealerId;
@api dealerName;
@api isInternal = false;
@api participantOverride = false;
@track isApiActive = false;
@track defaultFilterSettingName = "CVAOfferFilterDefaults";
@track filtersReady = false;
@api afterMarket;
@api afterMarketInternal;
@track modelNumber = "";
@track status = "";
@track openModal = false;
suggestionData;
@api nextStep;
@track dealerSearchData = [];
@track openModal = false;
modelInputClass = "quoteInfo required-data";
dealerInputClass = "quoteInfo required-data";
setDealerSuggestionField = true;
@track showUpdate = false;
_section;
equipStatus;
isSerialNoValid = false;
isModelsCalloutActive = false;
cvaModels = [];
cvaModelError = false;
@track oppId;
@track discountcode;
loggedinDealer;
selectedDealerCode;
isDealer;
@track laborrate;
@api 
get section(){
	return this._section;
};
set section(value){
	this._section = value;
	if(value){
		this.showUpdate = true;
	}
}

@api
get quote(){
	return this._quote;
}
set quote(value){
	this._quote = JSON.parse(JSON.stringify(value));
	const instance = this;
	if(value && value.products && value.products.length){
		this._quote.products.forEach((product)=>{
			let key = instance.generateUniqueKey();
			product.key = key;
			instance.products.push(product);
			instance.uuidMap[key] = product;
		});
	}
	//console.log('participantOverride'+this._quote.quoteDetail.participantOverride);
	this.participantOverride = false;
	//this.afterMarketInternal= false;this.afterMarket = false;
	if(this._quote.quoteDetail)
		{
			if(this._quote.quoteDetail.participantOverride)
				this.participantOverride = true;
			/*if(this._quote.quoteDetail.afterMarket)
				this.afterMarket = true;
			if(this._quote.quoteDetail.afterMarketInternal)
				this.afterMarketInternal = true;*/
		}
}

get hasProducts(){
	return this.products && this.products.length && this.filtersReady;
}

// base object for each product that will need to be stored in Salesforce
productTemplate = {
	id: '',
	modelNumber: '',
	status: '',
	serialNumber: '',
	laborrate: '',
	discountcode:'',
	afterMarket :false,
	afterMarketInternal:false,
	discounts: {// this data will be populated and handled in the gc_CVA_ProductCard LWC
		fpdDiscount: null,
		cfasDiscount: null,
		dealerDiscount: null,
		programs: []
	}, 
	cvaOffers: [] // this data will be populated and handled in the gc_CVA_ProductCard LWC
}

// an array of product cards
@track products = [];

// a map of unique keys to products (unique keys are used to associate updates from each child gc_CVA_ProductCard LWC element with the right product here)
uuidMap = {};

get options() {
	return [
		{ label: GC_CVA_New, value: 'New' },
		{ label: GC_CVA_Equipment_Status_Used, value: 'Used' },
		{ label: GC_CVA_Equipment_Status_RentalConversion, value: 'Rental Conversion' },
	];
}

@wire(getObjectInfo, { objectApiName: QUOTE_OBJECT })
	getQuoteRecId({ error, data }) {
		if (data) {
			this.quoteRecordTypeId = data.defaultRecordTypeId;
		} 
	}

picklistValues = []
@wire(getPicklistValues, {
	recordTypeId: "$quoteRecordTypeId",
	fieldApiName: PICKLIST_FIELD_FIELD
})
getPicklistValuesForField({ data, error }) {
	if (error) {
		// TODO: Error handling
		//console.error(error)
	} else if (data) {
		this.picklistValues = [...data.values]
	}
	}

	connectedCallback() {
	//loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
	loadStyle(this, GC_CVA_CSS + '/gcCvaForm.css');
	//alert(_FIELDS);
	loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
	isFeatureActive({
			featureName: 'Eligible_Models_Callout'
		})
		.then(result => {
			if (result) {
				this.isModelsCalloutActive = true;
				this.oppId = this.getValue(this.quote.Id) != '' ? this.quote.Id : null;
				getEligibleModels({
						oppId: this.oppId
					}) // retrieve cva eligible models and set them as the data for the suggestion field
					.then((result) => {
						if (result) {
							this.cvaModels = [...result.models];
						} else {
							const evt = new ShowToastEvent({
								message: this.labels.GC_CVA_EligibleModelError,
								variant: 'error',
								mode: 'sticky'
							});
							this.dispatchEvent(evt);
							this.cvaModelError = true;
						}
					}).catch((error) => {
						// console.log(error);
						const evt = new ShowToastEvent({
							message: this.labels.GC_CVA_EligibleModelError,
							variant: 'error',
							mode: 'sticky'
						});
						this.dispatchEvent(evt);
						this.cvaModelError = true;
					});
			}
		})
		.catch(error => {
			this.isModelsCalloutActive = false;
		});

	isFeatureActive({
			featureName: 'Offers_and_Buydowns_API'
		})
		.then(result => {
			if (result) {
				this.isApiActive = true;
				this.defaultFilterSettingName += "Full";
			}
		})
		.catch(error => {
			this.isApiActive = false;
		})
		.finally(() => {
			this.filtersReady = true;
		})
	//console.log('Dealer'+this.dealerName);
	getUserInfo().then((result) => {
			this.isDealer = result.isDealer;
			if (this.isDealer) {
				this.loggedinDealer = result.dealerCode;
				this.laborrate = result.dealerCode;
			} else {
				if (this.dealerName != null) {
					var lastCommaIndex = this.dealerName.lastIndexOf(',');
					this.laborrate = this.dealerName.substring(lastCommaIndex + 1).trim();
					this.selectedDealerCode = this.dealerName.substring(lastCommaIndex + 1).trim();
				}
			}
		})
		.catch((error) => {
			if (error) {
				//console.log('Error:' + error.message);
			}
		});

	this.discountcode = '.00';
	this.laborrate = this.loggedinDealer;
}

handleModelNumber(event) {
	this.modelNumber = event.target.value;
	this.handleLabelChange(event);
}

handleEquipmentStatus(event) {
	this.status = event.target.value;
	this.handleLabelChange(event);
}

handleDiscountCode(event) {
	this.discountcode = event.target.value;
	this.handleLabelChange(event);
}

get disableBtn() {
	return !this.status || !this.modelNumber;
}

_disableNextButon = !this.hasProducts;

get disableNextButton() {
	return this._disableNextButton;
}
set disableNextButton(value) {
	this._disableNextButton = value;
}

get disableEquipFields() {
	//return !this.dealerId || this.cvaModelError;
	//US 48896
	return this.cvaModelError;
}

get modelInputClass() {
	let classes = "required-input input-text-style input-border-bottom margin-bottom-zero suggestion-field modelsearch quoteInfo required-data";
	if (this.disableEquipFields) {
		classes += " is-disabled";
	}
	return classes;
}

/*
get dealerInputClass() {
	let classes = "required-input input-text-style slds-border_bottom slds-p-top_medium suggestion-field dealersearch  quoteInfo required-data";
	return classes;
}*/

handleDealerSearch(event) {
	this.dealerSearchData = [];
	let searchString = event.detail.searchString;
	let instance = this;
	let suggestions = [];
	searchByDealerName({
			searchString: searchString
		})
		.then((result) => {
			if (result && result.length) {
				result.forEach(function(suggestion) {
					let sugg = {};
					sugg.Id = suggestion.Id;
					sugg.Name = suggestion.Name;
					let code = instance.getValue(suggestion.Dealer_Code_del__c);
					if (code) {
						sugg.Name += ", " + code;
					}
					sugg.Lines = [];
					sugg.Lines.push(sugg.Name);
					let city = instance.getValue(suggestion.BillingCity);
					let state = instance.getValue(suggestion.BillingState);
					let postal = instance.getValue(suggestion.BillingPostalCode);
					let phone = instance.getValue(suggestion.Phone);
					let line = city + ", " + state + " " + postal + " " + phone;
					line = line.trim();
					while (/^,/.test(line)) {
						line = line.replace(/^,/, "").trim();
					}
					while (/,$/.test(line)) {
						line = line.replace(/,$/, "").trim();
					}
					if (line !== "") {
						sugg.Lines.push(line);
					}
					suggestions.push(sugg);
				});
				this.dealerSearchData = suggestions;
			}
		})
		.catch((error) => {});
}

handleDealerSuggestion(event) {
	let recordId = event.detail.recordId;
	this.dealerId = recordId;
	this.dealerName = event.detail.fieldValue;
	var lastCommaIndex = this.dealerName.lastIndexOf(',');
	this.laborrate = this.dealerName.substring(lastCommaIndex + 1).trim();
	this.selectedDealerCode = this.dealerName.substring(lastCommaIndex + 1).trim();
	this.handleLabelChange(event);
}

handleDealerClear(event) {
	this.dealerId = null;
	this.dealerName = null;
}

handleSearch(event) {
	this.suggestionData = [];
	let searchString = event.detail.searchString;
	let suggestions = [];
	if (this.isModelsCalloutActive) {
		let filteredModels = this.cvaModels.filter((model) => model.toLowerCase().includes(searchString.toLowerCase()));
		if (filteredModels.length) {
			let models = [];
			filteredModels.forEach(function(suggestion) {
				let model = suggestion;
				if (models.indexOf(model) == -1) {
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
	} else {
		getCvaOfferModel({
				searchString: searchString
			})
			.then((result) => {
				if (result && result.length) {
					let models = [];
					result.forEach(function(suggestion) {
						let model = suggestion.Model__c;
						if (models.indexOf(model) == -1) {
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
				// console.log(error);
			});
	}
}

handleDealerRendered(event) {
	if (this.setDealerSuggestionField) {
		const instance = this;
		if (this.dealerName && this.dealerId) {
			this.template
				.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
				.forEach((child) => {
					if (child.dataset.context === "dealer" && this.dealerId) {
						const evt = {
							detail: {
								value: this.dealerName,
								locked: true
							}
						};
						child.setValue(evt);
						instance.setDealerSuggestionField = false;
					}
				});
		}
	}

}

get suggestionname() {
	if (this.suggestionData != undefined && this.suggestionData != null) {
		return this.handleSuggestion[0].Name;
	}
}
handleSuggestion(event) {
	this.modelNumber = event.detail.recordId;
	this.handleLabelChange(event);
}
handleClear(event) {
	this.modelNumber = null;
}
handleLaborInputChange(event) {
	this.laborrate = event.target.value;
	this.handleLabelChange(event);
}
addProduct(event) {
	let isValid = (this.modelNumber) ? true : false;
	if (isValid) {
		let product = {
			...this.productTemplate
		};
		product.modelNumber = this.modelNumber;
		product.serialNumber = this.serialNo;
		product.laborrate = this.laborrate;
		product.discountcode = this.discountcode;

		this.template.querySelectorAll('lightning-input, lightning-combobox').forEach(element => {
			if (isValid) {
				isValid = element.reportValidity();
				if (isValid) {
					product[element.name] = element.value;
				}
			}
		});
		if (isValid) {
			isValid = this.validateDealer();
		}
		let instance = this;
		if (isValid) {
			this.status = "";
			this.modelNumber = "";
			if (this.isDealer)
				this.laborrate = this.loggedinDealer;
			else {
				var lastCommaIndex = this.dealerName.lastIndexOf(',');
				this.laborrate = this.dealerName.substring(lastCommaIndex + 1).trim();
				this.selectedDealerCode = this.dealerName.substring(lastCommaIndex + 1).trim();
			}
			this.discountcode = ".00";
			this.template.querySelectorAll('c-gc-_-c-v-a-_-generic-suggestion-field').forEach((child) => {
				if (child.dataset.context === "model") {
					child.clearInput();
				}
			});
			this.template.querySelectorAll('lightning-input, lightning-combobox').forEach(element => {
				element.value = "";
			});
			product.afterMarket = this.afterMarket;
			product.afterMarketInternal = this.afterMarketInternal;
			product.key = this.generateUniqueKey();
			this.products.push(product);
			this.uuidMap[product.key] = product;


			this.template.querySelectorAll('lightning-input.business-involved-checkbox').forEach((box) => {
				if (box.checked) {
					instance.businessinvolvedval.push(box.value);
					this.enteredBO[box.value] = true;
				}
			});

			this.template.querySelectorAll('lightning-radio-group.machine-serial-no-radio').forEach((box) => {
				box.value = undefined;
			})

			this.template.querySelectorAll('lightning-input.afterMarket-checkbox').forEach((box) => {
				box.checked = false;
			});
			this.template.querySelectorAll('lightning-input.afterMarketInternal-checkbox').forEach((box) => {
				box.checked = false;
			});


			this.afterMarket = false;
			this.afterMarketInternal = false;
			this.showAddEquipmentBox = false;
			this.showSerialNoSearchResults = false;
			this.showSerialNoLoading = false;
			//this.knowMachineSerialNumber = true;
		}
	}

}

handleLabelChange(event) {
	if(event == 'all') {
		this.template.querySelectorAll("lightning-input").forEach((child) => {
			if(!child.classList.contains("checkbox")) {
				let inputVal = child.value;
				if(inputVal == null || inputVal == "" || inputVal == "undefined") {
					child.classList.add("quoteInfo");
					if(!child.classList.contains("not-required-data")) {
						child.classList.add("required-data");
					}
				} else {
					child.classList.remove("quoteInfo");
					child.classList.remove("required-data");
				}
			}
		});
		this.template.querySelectorAll("lightning-combobox").forEach((child) => {
			let inputVal = child.value;
			if(inputVal == null || inputVal == "" || inputVal == "undefined") {
				child.classList.add("quoteOptionInfo");
				child.classList.add("required-data");
			} else {
				child.classList.remove("quoteOptionInfo");
				child.classList.remove("required-data");
			}
		});
		this.template.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
                .forEach((child) => {
                       if (child.dataset.context === "dealer" && this.dealerName!='' && this.dealerName =="undefined"){
							this.dealerInputClass = " query-box slds-m-bottom_none";
						}
				});
		} else {
		const inputVal = event.currentTarget.value;
		const inputName = event.target.name;
		if(event.target.classList.contains("suggestion-field")) {
			if(event.target.classList.contains("modelsearch")) {
				let inputVal = event.detail;
				if(inputVal == null || !inputVal.hasOwnProperty("recordId") || inputVal == "undefined") {
						this.modelInputClass = "quoteInfo required-data slds-m-bottom_none";
				} else {
					this.modelInputClass = " query-box slds-m-bottom_none";
				}
			}
			else if(event.target.classList.contains("dealersearch")) {
				let inputVal = event.detail;
				console.log(inputVal.hasOwnProperty("recordId")+'####inputVal###'+inputVal);
				if(inputVal == null || !inputVal.hasOwnProperty("recordId") || inputVal == "undefined") {
						this.dealerInputClass = "quoteInfo required-data slds-m-bottom_none";
				} else {
					this.dealerInputClass = " query-box slds-m-bottom_none";
				}
				console.log('####123###'+this.dealerInputClass);
			}
		} else if(inputName == 'status') {
			event.target.classList.remove("quoteOptionInfo");
		} else if(inputName == 'discountcodename') {
			event.target.classList.remove("quoteOptionInfo");
		} else {
			if(inputVal == null || inputVal == "" || inputVal == "undefined") {
				event.target.classList.add("quoteInfo");
				if(!event.target.classList.contains("not-required-data")) {
					event.target.classList.add("required-data");
				}
			} else {
				event.target.classList.remove("quoteInfo");
				event.target.classList.remove("required-data");
			}
		}
	}
}

validateDealer(event) {
	let isValid = true;
	this.template.querySelectorAll('c-gc-_-c-v-a-_-generic-suggestion-field').forEach(child => {
		if (child.dataset && child.dataset.context === "dealer") {
			isValid = child.reportValidity();
			if (!isValid) {
				scrollTo({
					top: child.top - 50,
					behavior: "smooth"
				});
				child.focus();
			}
		}
	});
	return isValid;
}

get canSaveAndContinue() {
	let canSaveAndContinue = false;
	if (this.hasProducts) {
		let hasOffer = [];
		let tempProds = JSON.parse(JSON.stringify(this.products));
		tempProds.forEach((product) => {
			if (product.cvaOffers && product.cvaOffers.length > 0) {
				let prodOffers = false;
				product.cvaOffers.forEach((offer) => {
					if (offer.accepted || offer.selected) {
						hasOffer.push(true);
						prodOffers = true;
					}
				});
				if (!prodOffers) {
					hasOffer.push(false);
				}
			} else {
				hasOffer.push(false);
			}
		});
		if (hasOffer == [] || hasOffer.includes(false)) {
			canSaveAndContinue = false;
		} else {
			canSaveAndContinue = true;
		}
	}
	return canSaveAndContinue;
}

// event handler for handling a product clone
handleProductClone(event) {
	let clonedProduct = {
		...event.detail
	};
	const prevProduct = this.products.find(product => product.key === clonedProduct.key);
	clonedProduct.cvaOffers = JSON.parse(JSON.stringify(clonedProduct.cvaOffers));
	clonedProduct.cvaOffers.forEach((offer) => {
		offer.id = null;
	});
	clonedProduct.discounts = JSON.parse(JSON.stringify(clonedProduct.discounts));
	clonedProduct.key = this.generateUniqueKey();
	clonedProduct.serialNumber = "";
	clonedProduct.discountcode = prevProduct.discountcode;
	clonedProduct.laborrate = prevProduct.laborrate;
	/*if(this.isInternal){
		clonedProduct.laborrate = "";
	}
	else{
		clonedProduct.laborrate =this.loggedinDealer;
	}
	//clonedProduct.laborrate = "";*/
	if (this.isDealer)
		this.laborrate = this.loggedinDealer;
	else
		this.laborrate = this.selectedDealerCode;
	clonedProduct.id = null;
	this.uuidMap[clonedProduct.key] = clonedProduct;
	let products = [];
	this.products.forEach((product) => {
		products.push(product);
	});
	products.push(clonedProduct);
	this.products = products;
	this.enableNextButton();
}


// event handler for handling a product deletion
handleProductDelete(event) {
	let productKey = event.detail.key;
	this.uuidMap[productKey] = null;
	let products = [];
	this.products.forEach((product) => {
		if (product.key === productKey) {
			if (product.id != '') {
				// apex call to delete the product (Quote)
				getRecordToDelete({
						id: product.id
					})
					.then(result => {
						// console.log(result);
					})
					.catch(error => {
						// console.log(error);
						this.error = error;
					});
			}
		} else {
			products.push(product);
		}
	});
	this.products = products;
	if(this.quote.id){
		const refreshProductsEvent = new CustomEvent("productrefresh", {
			detail: {
				products: products,
				id : this.quote.id
			}
		});
		this.dispatchEvent(refreshProductsEvent);
	}
	this.enableNextButton();
}

// event handler for handling a product update
handleProductUpdate(event) {
	let updatedProduct = event.detail;
	let products = [];
	this.products.forEach((product) => {
		if (product.key === updatedProduct.key) {
			products.push(updatedProduct);
		} else {
			products.push(product);
		}
	});
	this.products = products;
	this.uuidMap[updatedProduct.key] = updatedProduct;
	this.enableNextButton();
}


enableNextButton() {
	//console.log('this.isDealer::' + this.isDealer)
	if(this.isDealer){
		this.disableNextButton = false;
	} else {
		const isValid = this.products.every(product => 
			product.discountcode && product.laborrate
		);
		this.disableNextButton = !isValid;
	}
}

handleNextClick() {
	if (!this.canSaveAndContinue) {
		const evt = new ShowToastEvent({
			title: GC_CVA_Add_CVA_Offers_Title,
			message: GC_CVA_Add_CVA_Offers_Message,
			variant: 'error',
		});
		this.dispatchEvent(evt);
	} else {
		// save and continue
		this.saveCvaQuote(this.nextStep);
	}
}

//generate unique keys for each looped item
generateUniqueKey() {
	let key = null;
	while (key === null || this.uuidMap.hasOwnProperty(key)) {
		key = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
			var r = Math.random() * 16 | 0,
				v = c == 'x' ? r : (r & 0x3 | 0x8);
			return v.toString(16);
		});
	}
	this.uuidMap[key] = null;
	return key;
}

cancelConfirm() {
	this.closeCancelQuotePopup();
	this[NavigationMixin.Navigate]({
		type: 'comm__namedPage',
		attributes: {
			name: this.quoteLandingPage
		}
	});
}

saveCvaQuote(next) {
	let products = [];
	this.products.forEach((product) => {
		let offers = [];
		let programs = [];
		product = JSON.parse(JSON.stringify(product)); // copy the product
		debugger;
		product.cvaOffers.forEach((offer) => {
			if (offer.accepted || offer.selected) {
				offers.push(offer);
			}
		});
		product.discounts.programs.forEach((program) => {
			if (program.selected && programs.length === 0) {
				programs.push(program);
			}
		});
		//product.participanafterMarket = this.afterMarket;
		//product.afterMarketInternal = this.afterMarketInternal;
		product.cvaOffers = offers;
		product.discounts.programs = programs;
		products.push(product);
	});
	let quoteDetail = this._quote.quoteDetail;
	if (!quoteDetail || typeof quoteDetail != "object") {
		quoteDetail = {};
	}
	quoteDetail.dealerName = this.dealerName;
	quoteDetail.dealerId = this.dealerId;
	quoteDetail.participantOverride = this.participantOverride;
	// console.log('##########'+products);
	//quoteDetail.participanafterMarket = this.afterMarket;
	//quoteDetail.afterMarketInternal = this.afterMarketInternal;
	const saveQuoteOffers = new CustomEvent("savestep", {
		detail: {
			products: products,
			quoteDetail: quoteDetail,
			dontSave: !this.quote.id,
			nextStep: next
		}
	});
	this.dispatchEvent(saveQuoteOffers);
}
renderedCallback() {
	if (!this.isscrolled) {
		this.isscrolled = true;
		window.scroll(0, 0);
	};
	this.handleLabelChange('all');
}

handleUpdate(event) {
	this.saveAndContinue(event);
}

getValue(value) {
	if (typeof value === "undefined" || value === "" || value === null) {
		return "";
	}
	return value;
}

showModal() {
	this.openModal = true;
}

cancelConfirm() {
	this.closeModal();
	this[NavigationMixin.Navigate]({
		type: "comm__namedPage",
		attributes: {
			name: "GC_CVA_Quote_Landing__c"
		}
	});
}

closeModal() {
	this.openModal = false;
}

handleMachineSerialNumberRadio(event) {
	this.knowMachineSerialNumber = event.target.value == 'No' ? false : true;
	this.showEnterSerialNo = event.target.value == 'Yes' ? true : false;
	this.showSerialNoSearchResults = false;
	this.showSerialNoLoading = false;
	this.serialNoValue = event.target.value;
	this.serialNo = "";
	this.status = "";
	this.modelNumber = "";
	this.showAddEquipmentBox = true;

	//this.laborrate = "";
	this.discountcode = ".00";

}

handleSerialNoChange(event) {
	this.serialNo = event.target.value;
	const serialNoFormat = /^[A-Za-z0-9]*$/;
	let searchCmp = this.template.querySelector(".serial-no");
	if (this.serialNo.length != 8) {
		this.isSerialNoValid = false;
		searchCmp.setCustomValidity(gc_CVA_SerialNumberValidation);
	} else {
		if (serialNoFormat.test(this.serialNo)) {
			this.isSerialNoValid = true;
			searchCmp.setCustomValidity("");
		} else {
			searchCmp.setCustomValidity(gc_CVA_SerialNumberValidation);
		}
	}
	this.handleLabelChange(event);
}

handleSerialNoSearch(event) {
	if (this.isSerialNoValid) {
		this.showSerialNoSearchResults = false;
		this.showSerialNoLoading = true;
		searchSerialNoForModelNumber({
				searchString: this.serialNo
			})
			.then((result) => {
				if (result != 'error') {
					this.modelNumber = result;
					this.showSerialNoSearchResults = true;
					this.showSerialNoLoading = false;
					//this.equipStatus ='New';
					//this.status = 'New';
					//this.template.querySelector('.equip-status').value = 'New';

				} else {
					this.handleSerialNumberError();
				}
			}).catch((error) => {
				//console.log(error);
				this.handleSerialNumberError();
			})
	}
}

handleSerialNumberError() {
	this.knowMachineSerialNumber = false;
	this.serialNoValue = "No";
	this.serialNo = "";
	this.showEnterSerialNo = false;
	const evt = new ShowToastEvent({
		message: GC_CVA_NoSerialNumberFound,
		variant: 'error',
	});
	this.dispatchEvent(evt);
	this.showSerialNoLoading = false;
}

// for Opportunity renewal field
updateCVAparticipantoverride(event) {
	if (event.target.checked)
		this.participantOverride = true;
	else
		this.participantOverride = false;
}

handleAftermarket(event) {
	this[event.target.name] = event.target.checked;
	if (event.target.checked && this.isInternal) {
		if (event.target.name === 'afterMarket') {
			this.afterMarketInternal = false;
			let otherCheckbox = this.template.querySelector(".afterMarketInternal-checkbox");
			otherCheckbox.checked = false;
		}
		if (event.target.name === 'afterMarketInternal') {
			this.afterMarket = false;
			let otherCheckbox = this.template.querySelector(".afterMarket-checkbox");
			otherCheckbox.checked = false;
		}
	}
	this.handleLabelChange(event);
}
}