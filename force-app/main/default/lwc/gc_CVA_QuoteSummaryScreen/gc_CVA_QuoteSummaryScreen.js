import { LightningElement,track,api } from 'lwc';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import { toNorthAmericanPhoneNumber } from 'c/gc_CVA_Utilities';
import isFeatureActive from '@salesforce/apex/GC_CVA_Utilities.isFeatureActive';
import sitePath from '@salesforce/community/basePath';

//Custome Labels
import GC_CVA_Quote_Letter from "@salesforce/label/c.GC_CVA_Quote_Letter";
import GC_CVA_Quote_Summary from "@salesforce/label/c.GC_CVA_Quote_Summary";
import GC_CVA_Quote_Customer_Details from "@salesforce/label/c.GC_CVA_Quote_Customer_Details";
import GC_CVA_Account from "@salesforce/label/c.GC_CVA_Account";
import GC_CVA_Name from "@salesforce/label/c.GC_CVA_Name";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Contact_Details_1 from "@salesforce/label/c.GC_CVA_Contact_Details_1";
import GC_CVA_Customer_Details from "@salesforce/label/c.GC_CVA_Customer_Details";
// import GC_CVA_Quote_Details from "@salesforce/label/c.GC_CVA_Quote_Details";
import GC_CVA_Asset_Details from "@salesforce/label/c.GC_CVA_Asset_Details";
import GC_CVA_Billing_Address from "@salesforce/label/c.GC_CVA_Billing_Address";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";
import GC_CVA_Equipment_Location from "@salesforce/label/c.GC_CVA_Equipment_Location";
import GC_CVA_Ship_To_Address from "@salesforce/label/c.GC_CVA_Ship_To_Address";
import GC_CVA_Generate_Quote_Letter from "@salesforce/label/c.GC_CVA_Generate_Quote_Letter";
import GC_CVA_Previous from "@salesforce/label/c.GC_CVA_Previous";
import GC_CVA_Next from "@salesforce/label/c.GC_CVA_Next";
import GC_CVA_Expiration from "@salesforce/label/c.GC_CVA_Expiration";
import GC_CVA_Edit from "@salesforce/label/c.GC_CVA_Edit";
import GC_CVA_Address_Details_Button from "@salesforce/label/c.GC_CVA_Address_Details_Button";
import GC_CVA_Optional from "@salesforce/label/c.GC_CVA_Optional";
import GC_CVA_Send_Via_Docusign from "@salesforce/label/c.GC_CVA_Send_Via_Docusign";
import gc_CVA_QuoteDetails from "@salesforce/label/c.gc_CVA_QuoteDetails";
import GC_CVA_QuoteContactDetails from "@salesforce/label/c.GC_CVA_QuoteContactDetails";
import GC_CVA_PopupBlockedQuoteLetterBody from "@salesforce/label/c.GC_CVA_PopupBlockedQuoteLetterBody";
import GC_CVA_Exit from "@salesforce/label/c.GC_CVA_Exit";
import gc_CVA_EnvelopeSentDateMessage from "@salesforce/label/c.gc_CVA_EnvelopeSentDateMessage";


export default class Gc_CVA_QuoteSummaryScreen extends NavigationMixin (LightningElement) {
    labels = {
        GC_CVA_Quote_Letter,
        GC_CVA_Quote_Summary,
        GC_CVA_Quote_Customer_Details,
        // GC_CVA_Quote_Details,
        GC_CVA_Account,
        GC_CVA_Name,
        GC_CVA_Contact_Details_1,
        GC_CVA_Asset_Details,
        GC_CVA_Billing_Address,
        GC_CVA_SaveExit,
        GC_CVA_Equipment_Location,
        GC_CVA_Ship_To_Address,
        GC_CVA_Generate_Quote_Letter,
        GC_CVA_Customer_Details,
        GC_CVA_Previous,
        GC_CVA_Next,
        GC_CVA_Expiration,
		GC_CVA_Edit,
		GC_CVA_Address_Details_Button,
		GC_CVA_Optional,
		GC_CVA_Send_Via_Docusign,
		GC_CVA_Email,
		GC_CVA_Phone,
		gc_CVA_QuoteDetails,
		GC_CVA_QuoteContactDetails,
		GC_CVA_PopupBlockedQuoteLetterBody,
		GC_CVA_Exit,
		gc_CVA_EnvelopeSentDateMessage
    }
	_quote
	_isExpired;
	showEnvSentDate = false;
	@api isInternal = false;
	@api
	get quote(){
		return this._quote;
	}
	set quote(value){
		this._quote = JSON.parse(JSON.stringify(value));
		this.setCvaQuoteDetails();
	}

	@api
	get isExpired() {
		return this._isExpired;
	}
	set isExpired(value) {
		this._isExpired = value;
	}
     
    @track cvaProducts;
	@track isscrolled = false;
	@track hasSelected = false;
	isSendQuoteLetterViaDocusignActive = false;
	@api nextStep;
	@api previousStep;
	quoteId;
    account;
    contactFirstName;
    contactLastName;
    contactEmail;
    contactMobile;
	FirstName;
	LastName;
	Email;
	Mobile;
	signorIndex = 0;
    billToAddress_street1;
    billToAddress_street2;
    billToAddress_city;
    billToAddress_state;
    billToAddress_postalCode;
    equipmentAddress_street1;
    equipmentAddress_street2;
    equipmentAddress_city;
    equipmentAddress_state;
    equipmentAddress_postalCode;
    shipToAddress_street1;
    shipToAddress_street2;
    shipToAddress_city;
    shipToAddress_state;
    shipToAddress_postalCode;
    modelNumber;
    serialNumber;
    status;
    parseData;
    cfasDiscount;
    fpdDiscount;
    dealerDiscount;
    description;
    quoteExpiration;
	quoteExpirationMobile;
    quoteName;
	optionalContact = this.labels.GC_CVA_Optional;
    @track showError = false;
	@track showEqipmentAddress;
	@track showbilltoAddress;
	@track showShiptoAddress;

	showHeaderButton = "false";
	@track vfURL;
	newWin;
	showPopupBlocked = false;


    connectedCallback() {
        loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
		isFeatureActive({
			featureName : 'Send_Quote_Letter_Via_Docusign'
		})
		.then (result =>{
				if(result){
					this.isSendQuoteLetterViaDocusignActive = true;
				}
		})
		.catch (error =>{
					this.isSendQuoteLetterViaDocusignActive = false;
		});	
	}
	renderedCallback(){
		if(!this.isscrolled){
			this.isscrolled = true;
			window.scroll(0,0);
		}

		if(this._quote.quoteDetail.envelopeSentDate != null) {
			this.showEnvSentDate = true;
		}
	}
    setCvaQuoteDetails(){
		if(this.quote){
			this.quoteId = this.quote.id;
            this.account = this.quote.quoteDetail.accountInfo.acctName;
            this.quoteName = this.quote.quoteDetail.quoteName;
            this.quoteExpiration = this.quote.quoteDetail.expirationDate;
			this.quoteExpirationMobile = this.changeDateFormat(this.quoteExpiration);

			if(this.quote.quoteDetail.contactDetails) {
				let signorSelected = false
				while(this.signorIndex < this.quote.quoteDetail.contactDetails.length) {
					if(this.quote.quoteDetail.contactDetails[this.signorIndex].signor) {
						signorSelected = true;
						break;
					}
					this.signorIndex = this.signorIndex + 1;
				}
				if(!signorSelected){
					this.quote.quoteDetail.contactDetails[0].signor = true;
					this.signorIndex = 0;
				}
			}

			this.contactMobile = toNorthAmericanPhoneNumber(this.quote.quoteDetail.contactDetails[this.signorIndex].mobile);
			if(this.quote.quoteDetail.contactDetails[this.signorIndex].firstName != null){
				this.contactFirstName = this.quote.quoteDetail.contactDetails[this.signorIndex].firstName;
			}else{
				this.contactFirstName = this.optionalContact;
			}
			if(this.quote.quoteDetail.contactDetails[this.signorIndex].lastName != null){
				this.contactLastName = this.quote.quoteDetail.contactDetails[this.signorIndex].lastName;;
			}else{
				this.contactLastName = this.optionalContact;
			}
			if(this.quote.quoteDetail.contactDetails[this.signorIndex].email != null){
				this.contactEmail = this.quote.quoteDetail.contactDetails[this.signorIndex].email;
			}else{
				this.contactEmail = this.optionalContact;
			}
			if(this.contactMobile != ''){
				this.Mobile = this.contactMobile;
			}else{
				this.Mobile = this.optionalContact;
			}
           
			if(this.quote.quoteDetail.billToAddress.street1!=null ||
				this.quote.quoteDetail.billToAddress.city!= null || this.quote.quoteDetail.billToAddress.state !=null || 
				this.quote.quoteDetail.billToAddress.postalCode !=null){
					this.billToAddress_street1 = this.quote.quoteDetail.billToAddress.street1;
					this.billToAddress_street2 = this.quote.quoteDetail.billToAddress.street2;
					this.billToAddress_city = this.quote.quoteDetail.billToAddress.city+',';
					if(this.billToAddress_city == 'undefined,')
					{
						this.billToAddress_city = ' ';
					}
					this.billToAddress_state = this.quote.quoteDetail.billToAddress.state+' ';
					if(this.billToAddress_state == 'undefined,')
					{
						this.billToAddress_state = ' ';
					}
					this.billToAddress_postalCode = this.quote.quoteDetail.billToAddress.postalCode;
					this.showbilltoAddress = true;
				}else{
					this.showbilltoAddress = false;
				}
            

           if(this.quote.quoteDetail.equipmentAddress.street1!=null || 
			  this.quote.quoteDetail.equipmentAddress.city!=null ||
			this.quote.quoteDetail.equipmentAddress.state || this.quote.quoteDetail.equipmentAddress.postalCode!=null){
				this.equipmentAddress_street1 = this.quote.quoteDetail.equipmentAddress.street1;
            	this.equipmentAddress_street2 = this.quote.quoteDetail.equipmentAddress.street2;
				this.equipmentAddress_city = this.quote.quoteDetail.equipmentAddress.city +',';
				if(this.equipmentAddress_city == 'undefined,')
				{
				this.equipmentAddress_city = ' ';
				}
				this.equipmentAddress_state = this.quote.quoteDetail.equipmentAddress.state+' ';
				if(this.equipmentAddress_state == 'undefined,')
				{
				this.equipmentAddress_state = ' ';
				}
				this.equipmentAddress_postalCode =this.quote.quoteDetail.equipmentAddress.postalCode ;
				this.showEqipmentAddress = true;
		   }else{
				this.showEqipmentAddress = false;
		   }
			if(this.quote.quoteDetail.shipToAddress.street1!=null || this.quote.quoteDetail.shipToAddress.city !=null ||
				this.quote.quoteDetail.shipToAddress.state!=null || this.quote.quoteDetail.shipToAddress.postalCode !=null){
					this.shipToAddress_street1 = this.quote.quoteDetail.shipToAddress.street1;
					this.shipToAddress_street2 = this.quote.quoteDetail.shipToAddress.street2;
					this.shipToAddress_city = this.quote.quoteDetail.shipToAddress.city+',';
					if(this.shipToAddress_city == 'undefined,')
					{
					this.shipToAddress_city = ' ';
					}
					this.shipToAddress_state = this.quote.quoteDetail.shipToAddress.state+' ';
					if(this.shipToAddress_state == 'undefined,')
					{
					this.shipToAddress_state = ' ';
					}
					this.shipToAddress_postalCode = this.quote.quoteDetail.shipToAddress.postalCode;
					this.showShiptoAddress = true;
				}else{
					this.showShiptoAddress = false;
				}
            

            this.cvaProducts = this.quote.products;
		}
    }

    handleNext(event){
		let canContinue = true;
		this.template.querySelectorAll('c-gc_-c-v-a_-quote-summary-card').forEach(child =>{
			let valid = child.reportValidity();
			if(!valid){
				canContinue = false;
			}
		});
        if(canContinue){
			const detail = {
				quoteDetail : this._quote.quoteDetail,
				products : this.cvaProducts,
				nextStep : this.nextStep
			};
			this.sendSaveStep(detail);
		} else {
			this.showError = true;
		}
    }

    handlePrevious(){
		const detail = {
			nextStep : this.previousStep
		};
		this.sendSaveStep(detail);
    }
    handleSaveExit(){
		const detail = {
			nextStep : 'GC_CVA_Quote_Landing__c'
		};
		this.sendSaveStep(detail);
    }
	handleExit(){
		const detail = {
			nextStep : 'GC_CVA_Existing_Quotes__c'
		};
		this.sendSaveStep(detail);
    }
	editQuoteDetails(){
		const detail = {
			nextStep : 'details',
			section : 'contact',
			returnTo : 'summary'
		};
		this.sendSaveStep(detail);
	}
	editAddressDetails(){
		const detail = {
			nextStep : 'details',
			section : 'address',
			returnTo : 'summary'
		};
		this.sendSaveStep(detail);
	}
	editAssetDetails(){
		const detail = {
			nextStep : 'offers',
			section : 'update',
			returnTo : 'summary'
		};
		this.sendSaveStep(detail);
	}
	sendSaveStep(detail){
		const saveStepEvent = new CustomEvent("savestep", {
			detail : detail
		});
		this.dispatchEvent(saveStepEvent);
	}

	handleGenerateQuote(event){
		let parmString = '';
		let linkUrl = '/apex/GC_CVA_GeneratePdf';
		if (window.location.hostname.includes('sandbox')){
 			linkUrl = '/mycatfinancial/apex/GC_CVA_GeneratePdf';
		}
		if(this.quote.id != null){
			/*this.template.querySelectorAll('c-gc_-c-v-a_-quote-summary-card').forEach(card=>{
				card.clearSelection(event);
			});*/ 
			parmString = '?id='+this.quote.id+'&type=CVA_Quote_Letter';
			this[NavigationMixin.GenerateUrl]({
				type: 'standard__webPage',
				attributes: {
					url: linkUrl+parmString
				}
			}).then(vfURL => {
				this.newWin = window.open(vfURL);
				if(!this.newWin || this.newWin.closed || typeof this.newWin.closed === "undefined"){
					this.vfURL = vfURL;
					this.showPopupBlocked = true;
				}
			});
		}
	
	}

	hidePopupBlocked(){
		this.showPopupBlocked = false;
	}

	handleAcceptedOffer(event){
		if(event && event.detail && event.detail.id){
			let offerId;
			event.detail.cvaOffers.forEach((offer)=>{
				if(offer.accepted){
					offerId = offer.id;
				}
			});
			let products = [];
			this.cvaProducts.forEach(product => {
				if(product.id==event.detail.id){
					products.push(event.detail);
				} else {
					products.push(product);
				}
			});
			this.cvaProducts = products;
			this._quote.products = products;
			//console.log('onAccept',products);
			const detail = {
				id : this._quote.id,
				offerId : offerId
			};
			this.isscrolled = true;
			const acceptOfferEvent = new CustomEvent("acceptoffer", {
				detail : detail
			});
			this.dispatchEvent(acceptOfferEvent);
		}
	}
	
	changeDateFormat(date) {
		let dateArray = date.split('-');
		let year = dateArray.shift();
		dateArray.push(year);
		date = dateArray.join('-');
		return date;
	}
}