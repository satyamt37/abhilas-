import { LightningElement, api,track,wire } from 'lwc';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';
import getNewStatusCVADiscount from "@salesforce/apex/GC_CVA_OffersController.getNewStatusCVADiscount";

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
import GC_CVA_CVA_Discounting from "@salesforce/label/c.GC_CVA_CVA_Discounting";
import GC_CVA_FPD_Discount from "@salesforce/label/c.GC_CVA_FPD_Discount";
import GC_CVA_CFAS_Discount from "@salesforce/label/c.GC_CVA_CFAS_Discount";
import GC_CVA_Dealer_Discount from "@salesforce/label/c.GC_CVA_Dealer_Discount";
import GC_CVA_Selected from "@salesforce/label/c.GC_CVA_Selected";
import GC_CVA_Downloaded from "@salesforce/label/c.GC_CVA_Downloaded";
import GC_CVA_Program_Code from "@salesforce/label/c.GC_CVA_Program_Code";
import GC_CVA_Amount from "@salesforce/label/c.GC_CVA_Amount";
import GC_CVA_Discounting_Selected from "@salesforce/label/c.GC_CVA_Discounting_Selected";


export default class Gc_CVA_ProductCard extends LightningElement {
	@api product;
    @track discountlist;
	editSerialNumber = false;
	serialNumber = "";
	checkBoxFieldValue;
	selectedcheckbox;
	showSummaryCard = false;
	isDownloaded;

	labels = {
		GC_CVA_No_SerialNumber,
		GC_CVA_SerialNumber,
		GC_CVA_SerialMismatch_Message,
		GC_CVA_No_Offers_Info,
		GC_CVA_Discounting_Info,
		GC_CVA_Delete,
		GC_CVA_Clone,
		GC_CVA_CVA_Offers,
        GC_CVA_CVA_Discounting,
	    GC_CVA_FPD_Discount,
	    GC_CVA_CFAS_Discount,
	    GC_CVA_Dealer_Discount,
		GC_CVA_Selected,
		GC_CVA_Downloaded,
		GC_CVA_Program_Code,
		GC_CVA_Amount,
		GC_CVA_Discounting_Selected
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
	handleInputFocus(){
		let isValid = this.template.querySelector('lightning-input').reportValidity();
		if(isValid){
			let updatedProduct = {...this.product};
			updatedProduct.serialNumber = this.serialNumber;
			this.serialNumber = "";
			this.editSerialNumber = false;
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
		const cloneProductEvent = new CustomEvent("cloneproduct", {
			detail: this.product
		});
		this.dispatchEvent(cloneProductEvent);
	}

	editProductOffers(event){
		// TODO :: Open CVA Offers modal
	}

	updateProduct(updatedProduct){
		const updateProductEvent = new CustomEvent("updateproduct", {
			detail: updatedProduct
		});
		this.dispatchEvent(updateProductEvent);
	}

        //Get CVA Discounting Records
    @wire(getNewStatusCVADiscount,{model:'$product.modelNumber', modelstatus:'$product.status'})
    wiredDiscount({error,data}){
	if(data){
		console.log('data', JSON.parse(JSON.stringify(data)));
		this.discountlist = data;	
	}
	
 	}

	 handleCheckBoxChange(event){
		this.showSummaryCard = true
	 }
	handleChange(e){
		this.template.querySelectorAll('[data-id="checkbox"]').forEach((ele) =>{
			ele.checked = discountlist.Downloaded__c;
		});
	 }
}