import { LightningElement, api,track,wire } from 'lwc';
//import getNewStatusCVADiscount from "@salesforce/apex/GC_CVA_OffersController.getNewStatusCVADiscount";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import { ShowToastEvent } from "lightning/platformShowToastEvent";



//Custom Labels
import GC_CVA_CVA_Discounting from "@salesforce/label/c.GC_CVA_CVA_Discounting";
import GC_CVA_FPD_Discount from "@salesforce/label/c.GC_CVA_FPD_Discount";
import GC_CVA_CFAS_Discount from "@salesforce/label/c.GC_CVA_CFAS_Discount";
import GC_CVA_Dealer_Discount from "@salesforce/label/c.GC_CVA_Dealer_Discount";
import GC_CVA_Selected from "@salesforce/label/c.GC_CVA_Selected";
import GC_CVA_Error_msg_getproductbuydown from "@salesforce/label/c.GC_CVA_Error_msg_getproductbuydown";
import GC_CVA_Downloaded from "@salesforce/label/c.GC_CVA_Downloaded";
import GC_CVA_Program_Code from "@salesforce/label/c.GC_CVA_Program_Code";
import GC_CVA_Amount from "@salesforce/label/c.GC_CVA_Amount";
import GC_CVA_Discounting_Selected from "@salesforce/label/c.GC_CVA_Discounting_Selected";
import GC_CVA_Customer_Deposit from "@salesforce/label/c.GC_CVA_Customer_Deposit";
import Gc_CVA_Limit_Program_Error from "@salesforce/label/c.Gc_CVA_Limit_Program_Error";
import GC_CVA_NoPrograms_Error from "@salesforce/label/c.GC_CVA_NoPrograms_Error";

export default class Gc_CVA_DiscountTable extends LightningElement {
    _product;
	_programsFromApi;
    @track discountlist = [];
    @track cfasCustomerDeposit;
	@track fpdDiscount;
	@track cfasDiscount;
	@track dealerDiscount;
	@track isDealer;
	@api dealerId;
	@track isInternal = false;
	@api isApiActive = false;
	@api hasApiError = false;
	@api apiResponseMessage;
	@api discountsReady = false;

	@api 
	get programsFromApi(){
		return this._programsFromApi;
	}
	set programsFromApi(value){
		if(value && Array.isArray(value)){
			this._programsFromApi = JSON.parse(JSON.stringify(value));
		} else {
			this._programsFromApi = [];
		}
		if(this.isApiActive){
			this.loadDiscounts();
		}
	}

    labels = {
        GC_CVA_CVA_Discounting,
	    GC_CVA_FPD_Discount,
	    GC_CVA_CFAS_Discount,
	    GC_CVA_Dealer_Discount,
		GC_CVA_Selected,
		GC_CVA_Error_msg_getproductbuydown,
		GC_CVA_Downloaded,
		GC_CVA_Program_Code,
		GC_CVA_Amount,
		GC_CVA_Discounting_Selected,
		GC_CVA_Customer_Deposit,
		Gc_CVA_Limit_Program_Error,
		GC_CVA_NoPrograms_Error
    }

	
	programsLoaded = false;
	discountsInitialized = false;
	shouldCompile = true;
	showErrorMsg = false;
	showDiscountErrorMsg = false;


	@api 
	get product(){
		return this._product;
	}
	set product(value){
		this._product = JSON.parse(JSON.stringify(value));
	}
	

	connectedCallback(){
		//this.loadDiscounts();

		getUserInfo().then((result) => {
			this.isDealer = result.isDealer;
			if(this.isDealer){
				this.dealerId = result.dealerId;
				var dealerName = result.dealerName + ', ' + result.dealerCode;
			} else {
				this.isInternal = true;
			}
			if(!this.isApiActive){
				this.loadDiscounts();
			}
        });
		
	}

	renderedCallback(){
		if(this.programsLoaded && !this.discountsInitialized){
			this.compileDiscounts();
			this.discountsInitialized = true;
		}
	}

	loadDiscounts(){
		let existingCodes = [];
		if(this.product && this.product.discounts){
			this.cfasCustomerDeposit = this.product.discounts.cfasCustomerDeposit;
			this.fpdDiscount = this.product.discounts.fpdDiscount;
			this.cfasDiscount = this.product.discounts.cfasDiscount;
			this.dealerDiscount = this.product.discounts.dealerDiscount;
			this.discountlist = this.product.discounts.programs;
			if(!this.discountlist){
				this.discountlist = [];
			}
			this.discountlist.forEach((program)=>{
				program.selected = true;
				existingCodes.push(program.programCode);
			})
		}

		if(this.isApiActive){
			this.showDiscountErrorMsg = false;
			if(this.hasApiError){
				this.showApiErrorToast();
			} else if(!this.programsFromApi || !this.programsFromApi.length){
				if(this.apiResponseMessage && this.apiResponseMessage != "No matching records found"){
					this.showApiErrorToast();
				} else {
					this.showDiscountErrorMsg = true;
				}
			} else {
				this.mergeDiscounts(this.programsFromApi, existingCodes);
			}
		} /*else {
			getNewStatusCVADiscount({model: this.product.modelNumber, dealerid : this.dealerId, modelstatus: this.product.status})
			.then((result)=>{
				if(result.responseStatus.message!= undefined && result.responseStatus.message!= '' && result.responseStatus.message!= undefined && result.responseStatus.message == 'No matching records found'){
					this.showDiscountErrorMsg = true;
				}else if(result && result.responseStatus.message!= undefined && result.responseStatus.message!= '' && !result.programs.length){
					this.showApiErrorToast();
				}
				else if(result && result.programs && result.programs.length){
					this.mergeDiscounts(result.programs, existingCodes);
				}
			})
			.catch((error)=>{
				// console.log(error);
				this.showApiErrorToast();
			});

		}*/
	}

	showApiErrorToast(){
		const evt = new ShowToastEvent({
			message: GC_CVA_Error_msg_getproductbuydown,
			variant: 'error',
		});
		this.dispatchEvent(evt);
	}

	mergeDiscounts(programs, existingCodes){
		const instance = this;
		const resultArray = [];
		programs.forEach((program)=>{
			if(existingCodes.indexOf(program.programCode)===-1){
				let tempProgram = {};
				tempProgram.refId = null; 
				tempProgram.programCode = program.programCode;
				tempProgram.businessUnit = program.businessUnitCode;
				tempProgram.downloaded = false;//program.Downloaded__c;
				tempProgram.amount = program.buydownAmount;
				tempProgram.selected = false;
				tempProgram.saved = false;
				resultArray.push(tempProgram);
			} else {
				let prog, indx;
				instance.discountlist.forEach((disc, inx)=>{
					if(disc.programCode===program.programCode){
						indx = inx;
						prog = JSON.parse(JSON.stringify(disc));
						prog.businessUnit = program.businessUnitCode;
					}
				});
				if(prog){
					instance.discountlist[indx] = prog;
				}
			}
		});
		this.discountlist = [...new Set([...this.discountlist, ...resultArray])];
	}

	compileDiscounts(event){
		if(this.shouldCompile){
			this.shouldCompile = false;
			let name = event.target.name;
			let checkedCount = 0;
			this.template.querySelectorAll('lightning-input.checkbox-input').forEach((input) => {
            if (input.checked) {
                checkedCount++;
            }
        });
		// console.log(checkedCount);
				if (checkedCount > 1) {
					this.showErrorMsg = true;
					this.template.querySelectorAll('lightning-input').forEach((input)=>{
						if(input.dataset.type){
							if(input.dataset.type==="checkbox"){
								if(input.name ==name){
									input.checked = false;
								}
							}
						}
					});
				}else{
					this.showErrorMsg = false;
				/*	this.template.querySelectorAll('lightning-input').forEach((input)=>{
					if(input.dataset.type){
						if(input.dataset.type==="checkbox"){
							if(input.name!==name){
								//input.checked = false;
							}
						}
					}  
				}); */
			}  
			let discounts = {
				cfasCustomerDeposit: this.cfasCustomerDeposit,
				fpdDiscount: this.fpdDiscount,
				cfasDiscount: this.cfasDiscount,
				dealerDiscount: this.dealerDiscount,
				programs: []
			};
			let hasDiscounts = false;
			let discountMap = {};
			this.discountlist.forEach((discount)=>{
				discountMap[discount.programCode] = discount;
			});
			this.template.querySelectorAll('lightning-input').forEach((input)=>{
				if(input.dataset.type){
					if(input.dataset.type==="checkbox"){
						if(input.checked){
							let discount = discountMap[input.dataset.id];
							if(discount){
								discount.selected = true;
								discounts.programs.push(discount);
								hasDiscounts = true;
							}
						}
					} else if(input.dataset.type==="static"){
						let value = parseFloat(input.value);
						if(isNaN(value)){
							value = null;
						}
						discounts[input.name] = value;
						if(value){
							hasDiscounts = true;
						}
					}
				}
			});
			this.dispatchEvent(new CustomEvent('apply', {
				detail: {
					discounts: discounts,
					hasDiscounts: hasDiscounts
				}
			}));
			this.shouldCompile = true;
		}
	}
	

	handleCommit(event){
		this[event.detail.name] = event.detail.value;
		this.compileDiscounts(event);
	}

	handleDiscountChange(event){
		this[event.detail.name] = event.detail.value;
	}

	get trioClass(){
		let baseclass = 'slds-grid slds-grid_vertical-align-end slds-gutters discount-trio ';
		if(!!this.cfasDiscount || !!this.fpdDiscount || !!this.dealerDiscount){
			baseclass += ' has-value';
		}
		return baseclass;
	}
	
}