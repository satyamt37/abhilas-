import { LightningElement, track, api, wire } from 'lwc';

import isFeatureActive from "@salesforce/apex/GC_CVA_Utilities.isFeatureActive";
import GC_CVA_Model from "@salesforce/label/c.GC_CVA_Model";
import GC_CVA_Status_Label from "@salesforce/label/c.GC_CVA_Status_Label";
import GC_CVA_Customer_Deposit from "@salesforce/label/c.GC_CVA_Customer_Deposit";
import GC_CVA_Model_SN from "@salesforce/label/c.GC_CVA_Model_SN";
import GC_CVA_Program_Code from "@salesforce/label/c.GC_CVA_Program_Code";
import GC_CVA_Amount from "@salesforce/label/c.GC_CVA_Amount";
import GC_CVA_CFAS_Discount from "@salesforce/label/c.GC_CVA_CFAS_Discount";
import GC_CVA_Dealer_Discount from "@salesforce/label/c.GC_CVA_Dealer_Discount";
import GC_CVA_FPD_Discount from "@salesforce/label/c.GC_CVA_FPD_Discount";
import GC_CVA_Accept from "@salesforce/label/c.GC_CVA_Accept";
import GC_CVA_Description from "@salesforce/label/c.GC_CVA_Description";
import GC_CVA_CVA_Cost from "@salesforce/label/c.GC_CVA_CVA_Cost";
import GC_CVA_Discounted_Cost from "@salesforce/label/c.GC_CVA_Discounted_Cost";
import GC_CVA_Tax from "@salesforce/label/c.GC_CVA_Tax";
import GC_CVA_Net_Cost from "@salesforce/label/c.GC_CVA_Net_Cost";
import GC_CVA_Edit from "@salesforce/label/c.GC_CVA_Edit";
import GC_CVA_QuoteSummary_Error_Msg from "@salesforce/label/c.GC_CVA_QuoteSummary_Error_Msg";
import GC_CVA_FilterDiscount from "@salesforce/label/c.GC_CVA_FilterDiscount";

export default class Gc_CVA_QuoteSummaryCard extends LightningElement {
	labels = {
		GC_CVA_Model,
        GC_CVA_Status_Label,
        GC_CVA_Model_SN,
        GC_CVA_Program_Code,
        GC_CVA_Amount,
        GC_CVA_CFAS_Discount,
        GC_CVA_Dealer_Discount,
        GC_CVA_FPD_Discount,
        GC_CVA_Accept,
        GC_CVA_Description,
        GC_CVA_CVA_Cost,
        GC_CVA_Discounted_Cost,
        GC_CVA_Tax,
        GC_CVA_Net_Cost,
		GC_CVA_Customer_Deposit,
		GC_CVA_Edit,
		GC_CVA_QuoteSummary_Error_Msg,
		GC_CVA_FilterDiscount
	};
	_cvaProduct;
	_isExpired;
	@track showError = false;
	@track hasAccepted;
	@track acceptedId;
	@track activeSections = ["Model"];
    cvaOfferId;
	haschecked;
	isActive = true;
	displayFilterDiscount = false;
	@api isInternal = false;
	@api
	get cvaProduct(){
		return this._cvaProduct;
	}
	set cvaProduct(value){
		//console.log('Child Product List ===> ' + JSON.stringify(value));
		//this.cvaOfferId = value.id;
		//console.log('this.cvaOfferId '+this.cvaOfferId);
		this._cvaProduct = JSON.parse(JSON.stringify(value));
		//console.log('this.cvaProduct.cvaOffers****',this._cvaProduct.cvaOffers);
		if(value && value.cvaOffers && value.cvaOffers.length){
			value.cvaOffers.forEach(offer => {
				//console.log('Offer =>' +JSON.stringify(offer))
				if(offer.accepted){
					this.hasAccepted = true;
					this.showError = false;
					this.acceptedId = offer.id;
				}
			});
		}
	}

	@api
	get isExpired() {
		return this._isExpired;
	}
	set isExpired(value) {
		this._isExpired = value
	}

	handleRadio(event) {
		if(event.target.checked){
			const acceptedId = event.target.dataset.name;
			let isChanged = acceptedId!==this.acceptedId;
			let hasAccepted = false;
			this._cvaProduct.cvaOffers.forEach(offer => {
				//console.log(offer.id);
				if(offer.id === acceptedId){
					offer.accepted = isChanged; // toggle the value
					hasAccepted = offer.accepted;
				} else {
					offer.accepted = false;
				}
			});
			this.hasAccepted = hasAccepted;
			if(this.hasAccepted){
				this.acceptedId = acceptedId;
				this.showError = false;
			} else {
				this.acceptedId = null;
				event.target.checked = false;
			}
			const acceptedEvent = new CustomEvent("accept", {
				detail : this._cvaProduct
			});
			this.dispatchEvent(acceptedEvent);
		}
	}

	/*@api 
	clearSelection(event){
		this._cvaProduct.cvaOffers.forEach(offer => {
			offer.accepted = false;
		}); 

		this.hasAccepted = false; 
		
		const acceptedEvent = new CustomEvent("accept", {
			detail : this._cvaProduct
		});
		this.dispatchEvent(acceptedEvent);
	} */

		connectedCallback() {
			isFeatureActive({featureName : 'showFilterDiscount'}).then((result) => {
					this.isActive = result;
					//console.log(result);
					this.displayFilterDiscount = result && this.isInternal ? true : false;
			}).catch((error) => {
				//console.log(error);
			})
			//}
		}
	
	
	
	editAssetDetails(event){
		this.dispatchEvent(new CustomEvent("pencilclick"));
	}

	@api reportValidity(){
		if(!this.hasAccepted){
			this.showError = true;
			this.activeSections = ["Model"];
		} else {
			this.showError = false;
		}
		return this.hasAccepted;
	}

}