import { LightningElement,api,wire,track } from 'lwc';
import getCountryList from '@salesforce/apex/GC_INS_AddressController.getCountryList';
import getStateList from '@salesforce/apex/GC_INS_AddressController.getStateList';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import GC_INS_BillingasPhysicalAdresss from '@salesforce/label/c.GC_INS_BillingasPhysicalAdresss';
import GC_INS_PhysicalAdresss from '@salesforce/label/c.GC_INS_PhysicalAdresss';
import GC_INS_BillingAdresss from '@salesforce/label/c.GC_INS_BillingAdresss';
import GC_INS_Country from '@salesforce/label/c.GC_INS_Country';
import GC_INS_Zipcode from '@salesforce/label/c.GC_INS_Zipcode';
import GC_INS_City from '@salesforce/label/c.GC_INS_City';
import GC_INS_StreetAddress from '@salesforce/label/c.GC_INS_StreetAddress';
import GC_INS_State from '@salesforce/label/c.GC_INS_State';
import GC_Ins_Addresses from '@salesforce/label/c.GC_Ins_Addresses';
import GC_INS_ZipcodeValidation from '@salesforce/label/c.GC_INS_ZipcodeValidation';
import gc_INS_RequestAddressUpdateSent from '@salesforce/label/c.gc_INS_RequestAddressUpdateSent';
import gc_INS_RequestAddressUpdateLink from '@salesforce/label/c.gc_INS_RequestAddressUpdateLink';
import gc_INS_RequestAddressChange from '@salesforce/label/c.gc_INS_RequestAddressChange';

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
export default class Gc_INS_CustomerAddress extends LightningElement {
    @track enteredAddress = {
        'paCountry':'US','paCity':'', 'paStAddr':'','paState':'','paZipcode':'', 'baCountry':'US','baStAddr':'','baCity':'','baState':'', 'baZipcode':''
    };
    openAddressChangeModal = false;
    showRequestAddressLink = false;
    @api isInsuranceAccSelected = false;
    @api reqId;
    @api requestDetail = {};
    @track paCountryOption = [];
    @track baCountryOption = [];
    @track paStateOption = [];
    @track baStateOption = [];
    paStates = [];
    baStates = [];

    @api baStAddr;
    @api baCity;
    @api baZipcode;

    @api paStAddr;
    @api paCity;
    @api paZipcode;

    @api paCountrySelectedValue = 'US'; //As per US 52424 country will always be US for now
    @api baCountrySelectedValue = 'US'; //As per US 52424 country will always be US for now
    @api paStateSelectedValue;
    @api baStateSelectedValue;

    @api lockFields = false;
    get disableShippingAddress() {
        let shippingComplete = (!this.isEmpty(this.paStAddr) && 
                                !this.isEmpty(this.paStateSelectedValue) &&
                                !this.isEmpty(this.paCity) &&
                                !this.isEmpty(this.paZipcode) &&
                                !this.isZipCodeError(this.paZipcode) &&
                                this.requestDetail.accountInfo?.accountId != null &&
                                this.requestDetail.accountInfo?.accountId != undefined &&
                                this.requestDetail.accountInfo?.accountId != '' &&
                                !this.isEmpty(this.paCountrySelectedValue));
        if(shippingComplete) {
            return true;
        }
        return false;
    }
    get disableBillingAddress() {
        let billingComplete = (!this.isEmpty(this.baStAddr) && 
                                !this.isEmpty(this.baStateSelectedValue) &&
                                !this.isEmpty(this.baCity) &&
                                !this.isEmpty(this.baZipcode) &&
                                !this.isZipCodeError(this.baZipcode) &&
                                this.requestDetail.accountInfo?.accountId != null &&
                                this.requestDetail.accountInfo?.accountId != undefined &&
                                this.requestDetail.accountInfo?.accountId != '' &&
                                !this.isEmpty(this.baCountrySelectedValue));
        if(billingComplete) {
            return true;
        }
        return false;
    }

    @track enteredAddressError;
    label = {
        GC_INS_BillingasPhysicalAdresss,
        GC_INS_PhysicalAdresss,
        GC_INS_BillingAdresss,
        GC_INS_Country,
        GC_INS_Zipcode,
        GC_INS_City,
        GC_INS_StreetAddress,
        GC_INS_State,
        GC_INS_ZipcodeValidation,
        GC_Ins_Addresses,
        gc_INS_RequestAddressUpdateLink,
        gc_INS_RequestAddressUpdateSent,
        gc_INS_RequestAddressChange
    };

    @wire(getCountryList, {}) countryList({error,data}) {
        if (data) {
            this.paCountryOption = data.map(item => ({
                label: item.label,value: item.value
            }));
            this.baCountryOption = data.map(item => ({
                label: item.label,value: item.value
            }));
        }  else{
            // console.log(error);
        }
    }
    @wire(getStateList, {countryName: 'US'})//$paCountrySelectedValue
    pa_statelist({error,data}) {
        if (data) {
            this.paStateOption = data.map(item => ({
                label: item.label,value: item.label
            }));
            this.paStates = data.map(item=> (item.label));
            
        } else{
            // console.log(error);
        }
    }
    @wire(getStateList, {countryName: 'US'}) //'$baCountrySelectedValue'
    ba_statelist({
        error,data}) {
        if (data) {
            this.baStateOption = data.map(item => ({
                label: item.label,value: item.label
            }));
            this.baStates = data.map(item=> (item.label));
        } else{
            // console.log(error);
        }
    }
     
    @api getAddressDetails() {
        return this.enteredAddress; 
    }

    connectedCallback()
    {
        loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
        this.paCountrySelectedValue = this.isEmpty(this.paCountrySelectedValue) ? 'US' : this.paCountrySelectedValue;
        this.enteredAddress['paCountry'] = this.isEmpty(this.enteredAddress['paCountry']) ? 'US' : this.enteredAddress['paCountry'];
        this.checkAPIFieldValues();
    }

    renderedCallback() {
        this.checkAPIFieldValues();
        this.handleLabelChange('all');
        this.updateStatus();
        this.displayAddressChange();
    }

    checkAPIFieldValues()
    {
       /* if(this.paStAddr || this.paCity || this.paStateSelectedValue || this.paZipcode || this.paCountrySelectedValue)
            {
                this.enteredAddress['paCountry'] =this.paCountrySelectedValue;
                this.enteredAddress['paState'] = this.paStateSelectedValue;
                this.enteredAddress['paStAddr'] = this.paStAddr;
                this.enteredAddress['paCity'] = this.paCity;
                this.enteredAddress['paZipcode'] = this.paZipcode;
            }
            if(this.baStAddr || this.baCity || this.baStateSelectedValue || this.baZipcode || this.baCountrySelectedValue)
                {
                this.enteredAddress['baCountry'] = this.baCountrySelectedValue;
                this.enteredAddress['baState'] = this.baStateSelectedValue;
                this.enteredAddress['baStAddr'] = this.baStAddr;
                this.enteredAddress['baCity'] = this.baCity;
                this.enteredAddress['baZipcode'] = this.baZipcode;
            }*/

                this.enteredAddress['paCountry'] =!this.isEmpty(this.paCountrySelectedValue)?this.paCountrySelectedValue:this.enteredAddress['paCountry'];
                this.enteredAddress['paState'] = !this.isEmpty(this.paStateSelectedValue)?this.paStateSelectedValue:this.enteredAddress['paState'];
                this.enteredAddress['paStAddr'] = !this.isEmpty(this.paStAddr)?this.paStAddr:this.enteredAddress['paStAddr'];
                this.enteredAddress['paCity'] = !this.isEmpty(this.paCity)?this.paCity:this.enteredAddress['paCity'];
                this.enteredAddress['paZipcode'] =!this.isEmpty(this.paZipcode)?this.paZipcode: this.enteredAddress['paZipcode'];
            
                this.enteredAddress['baCountry'] = !this.isEmpty(this.baCountrySelectedValue)?this.baCountrySelectedValue:this.enteredAddress['baCountry'];
                this.enteredAddress['baState'] = !this.isEmpty(this.baStateSelectedValue)?this.baStateSelectedValue:this.enteredAddress['baState'];
                this.enteredAddress['baStAddr'] = !this.isEmpty(this.baStAddr)?this.baStAddr: this.enteredAddress['baStAddr']; 
                this.enteredAddress['baCity'] = !this.isEmpty(this.baCity)?this.baCity:this.enteredAddress['baCity']; 
                this.enteredAddress['baZipcode'] = !this.isEmpty(this.baZipcode)?this.baZipcode:this.enteredAddress['baZipcode']; 

    }

    validateZipCode(inputName) {
      
    let missingField='';
    for (const key in this.enteredAddress) {
        const value = this.enteredAddress[key];
            if(key == 'paZipcode' && inputName == 'paZipcode'  )
            {
                const inputElement= this.template.querySelector('[data-id="paZipcode"]');
                if( this.isZipCodeError( value))
                    {
                        inputElement.setCustomValidity(this.label.GC_INS_ZipcodeValidation);
                        inputElement.reportValidity();
                        return 'err';
                    }
                    else{
                        inputElement.setCustomValidity('');
                        inputElement.reportValidity();
                        return '';
                    }
            }
            else if(key == 'baZipcode' && inputName == 'baZipcode'  )
            {
                const inputElement= this.template.querySelector('[data-id="baZipcode"]');
                if( this.isZipCodeError( value))
                    {
                        inputElement.setCustomValidity(this.label.GC_INS_ZipcodeValidation);
                        inputElement.reportValidity();
                        return 'err';
                    }
                    else{
                        inputElement.setCustomValidity('');
                        inputElement.reportValidity();
                        return '';
                    }
            }
        }
        return missingField;
    }
     
    isZipCodeError( inputVal) {
        let regex = /^\d{5}(-\d{4})?$/;
        return !regex.test(inputVal);
    }
 
    handleLabelChange(event) {
        if(event == 'all') {
            this.template.querySelectorAll("lightning-input").forEach((child) => {
                let inputVal = child.value;
                if ((inputVal == null || inputVal == "" || inputVal == "undefined") && child.name != 'billingCheckbox') {
                    child.classList.add("addressInfo");
                    if (!child.classList.contains("not-required-data")) {
                        child.classList.add("required-data");
                    }
                } else {
                    child.classList.remove("addressInfo");
                    child.classList.remove("required-data");
                }
                this.enteredAddress[child.name] = child.value;
            });
            this.template.querySelectorAll("lightning-combobox").forEach((child) => {
                let inputVal = child.value;
                if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                    child.classList.add("addressOptionInfo");
                    child.classList.add("required-data");
                } else {
                    child.classList.remove("addressOptionInfo");
                    child.classList.remove("required-data");
                }
                this.enteredAddress[child.name] = child.value;
                // this.updateRelatedAddressVariable(child.name, child.value); // apparently causes an endless loop
            });
            this.updateStatus();
        } else {
            const inputVal = event.currentTarget.value;
            const inputName = event.target.name;

            this.enteredAddress[inputName] = inputVal;
            this.updateRelatedAddressVariable(inputName, inputVal);
            if (inputName == 'paCountry') {
                event.target.classList.remove("addressOptionInfo");
            }
            else if (inputName == 'paState') {
                event.target.classList.remove("addressOptionInfo");
            }
            else if (inputName == 'baCountry') {
                event.target.classList.remove("addressOptionInfo");
            }
            else if (inputName == 'baState') {
                event.target.classList.remove("addressOptionInfo");
            }
            else
            {
                if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                    event.target.classList.add("addressInfo");
                    event.target.classList.add("required-data");
        
                } else {
                    event.target.classList.remove("addressInfo");
                    event.target.classList.remove("required-data");
                }
            } 
            //check the validation before updating the customer main component
            this.updateStatus(inputName);
        }
    }

    updateRelatedAddressVariable(inputName, inputVal){
        if (inputName == 'paCountry') {
            this.paCountrySelectedValue = inputVal ;
        }
        else if (inputName == 'paState') {
            this.paStateSelectedValue = inputVal ;
        }
        else if (inputName == 'baCountry') {
            this.baCountrySelectedValue = inputVal ;
        }
        else if (inputName == 'baState') {
            this.baStateSelectedValue = inputVal ;
        } else if (this.enteredAddress.hasOwnProperty(inputName)){
            this[inputName] = inputVal;
        }
    }
     
  updateStatus(inputName)
  {
     // validate all fields are entered
     this.enteredAddressError = false;
     
     for (const key in this.enteredAddress) {
         const value = this.enteredAddress[key];
         if (key!=="billingCheckbox" && (value == null || value == "" || value == "undefined")) {
             this.enteredAddressError = true;
         }
     }
     if(inputName == 'paZipcode' || inputName == 'baZipcode'){
        if (this.validateZipCode(inputName) != '') {
            this.enteredAddressError = true;
        }
    }
    
     const selectEvent = new CustomEvent('addressevent',{
     detail: {
            //enteredAddress:this.enteredAddress,
            enteredAddressError: this.enteredAddressError
        } 
     });
     this.dispatchEvent(selectEvent);
   }

    handleCheckChange(event) {
        if (event.target.type === 'checkbox' && event.target.checked) {
            this.copyPhysicalToBilling();
        } else {
            this.clearBillingAddress();
        }
    }

    copyPhysicalToBilling() {
        this.baCountrySelectedValue = this.paCountrySelectedValue.valueOf();
        this.baStateSelectedValue = this.paStateSelectedValue.valueOf();
        this.baStAddr = this.enteredAddress['paStAddr'].valueOf();
        this.baCity =this.enteredAddress['paCity'].valueOf();
        this.baZipcode = this.enteredAddress['paZipcode'].valueOf();
        this.enteredAddress['baCountry'] = this.baCountrySelectedValue;
        this.enteredAddress['baState'] = this.baStateSelectedValue;
        this.enteredAddress['baStAddr'] = this.baStAddr;
        this.enteredAddress['baCity'] = this.baCity;
        this.enteredAddress['baZipcode'] = this.baZipcode;
        for(var i = 0;i<this.template.querySelectorAll(".bainputclass").length;i++) {
            this.template.querySelectorAll(".bainputclass")[i].disabled = true;
         }
         this.updateStatus();
    }

    clearBillingAddress() {
        this.enteredAddress['baStAddr'] = '';
        this.enteredAddress['baState'] ='';
        this.enteredAddress['baCity'] ='';
        this.enteredAddress['baZipcode'] ='';
        this.enteredAddress['baCountry'] ='US';
        this.baCountrySelectedValue = 'US';
        this.baStateSelectedValue = '';
        this.baStAddr = '';
        this.baCity = '';
        this.baZipcode = '';
        for(var i = 0;i<this.template.querySelectorAll(".bainputclass").length;i++) {
            this.template.querySelectorAll(".bainputclass")[i].disabled = false;
         }
         this.updateStatus();
    }

    isEmpty(value) {
        return (value == null || value == "" || value == "undefined");
    }

    requestAddressChange() {
        this.openAddressChangeModal = true;
    }

    closeAddressModal() {
        this.openAddressChangeModal = false;
    }
    @api
    checkRequiedFields() {
         this.template.querySelectorAll("lightning-input").forEach((child) => {
              child.reportValidity();
         });
         this.template.querySelectorAll("lightning-combobox").forEach((child) => {
            child.reportValidity();
        });
    }

    // unchecks the Billing Address Same as Shipping checkbox when a new account is selected in the Details component. Also clears existing billing address data.
    @api
    uncheckBilling() {
        this.template.querySelectorAll(".billing-checkbox").forEach((child) => {
            child.checked = false;
        });
        
        this.baCountrySelectedValue = 'US';
        this.baStateSelectedValue = '';
        this.baStAddr = '';
        this.baCity = '';
        this.baZipcode = '';

        this.enteredAddress['baCountry'] = this.baCountrySelectedValue;
        this.enteredAddress['baState'] = this.baStateSelectedValue;
        this.enteredAddress['baStAddr'] = this.baStAddr;
        this.enteredAddress['baCity'] = this.baCity;
        this.enteredAddress['baZipcode'] = this.baZipcode;
    }

    displayAddressChange() {
        if(!this.isEmpty(this.paStAddr) && 
        !this.isEmpty(this.paStateSelectedValue) &&
        !this.isEmpty(this.paCity) &&
        !this.isEmpty(this.paZipcode) &&
        !this.isEmpty(this.paCountrySelectedValue) && !this.isEmpty(this.baStAddr) && 
        !this.isEmpty(this.baStateSelectedValue) &&
        !this.isEmpty(this.baCity) &&
        !this.isEmpty(this.baZipcode) &&
        !this.isEmpty(this.baCountrySelectedValue)) {
            this.showRequestAddressLink = this.isInsuranceAccSelected && this.paStates.includes(this.paStateSelectedValue)
            && this.baStates.includes(this.baStateSelectedValue) ? true : false;
        } else {
            this.showRequestAddressLink = false;
        }
    }

    showRequestSentToast() {
        const evt = new ShowToastEvent({
            title: 'Success',
            message: gc_INS_RequestAddressUpdateSent,
            variant: 'success'
          });
          this.dispatchEvent(evt);
    }
}