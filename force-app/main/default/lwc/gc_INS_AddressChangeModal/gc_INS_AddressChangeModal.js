import { LightningElement, api, wire, track } from 'lwc';
import getCountryList from '@salesforce/apex/GC_INS_AddressController.getCountryList';
import getStateList from '@salesforce/apex/GC_INS_AddressController.getStateList';
import createCaseForAddressChangeRequest from "@salesforce/apex/GC_INS_AddressController.createCaseForAddressChangeRequest";

import GC_INS_BillingasPhysicalAdresss from '@salesforce/label/c.GC_INS_BillingasPhysicalAdresss';
import GC_INS_PhysicalAdresss from '@salesforce/label/c.GC_INS_PhysicalAdresss';
import GC_INS_BillingAdresss from '@salesforce/label/c.GC_INS_BillingAdresss';
import GC_INS_Country from '@salesforce/label/c.GC_INS_Country';
import GC_INS_Zipcode from '@salesforce/label/c.GC_INS_Zipcode';
import GC_INS_City from '@salesforce/label/c.GC_INS_City';
import GC_INS_StreetAddress from '@salesforce/label/c.GC_INS_StreetAddress';
import GC_INS_State from '@salesforce/label/c.GC_INS_State';
import GC_INS_ZipcodeValidation from '@salesforce/label/c.GC_INS_ZipcodeValidation';
import gc_INS_RequestAddressChange from '@salesforce/label/c.gc_INS_RequestAddressChange';
import gc_INS_SendRequest from '@salesforce/label/c.gc_INS_SendRequest';
import gc_INS_DiscardChanges from '@salesforce/label/c.GC_INS_DiscardChanges';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
export default class Gc_INS_AddressChangeModal extends LightningElement {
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
        gc_INS_RequestAddressChange,
        gc_INS_SendRequest,
        gc_INS_DiscardChanges
    };
    disableSendRequest = true;
    showSpinner = false;
    @api showRequestAddressLink;
    @api reqId; //Request ID
    enteredAddress = {
        'paCountry':'US','paCity':'', 'paStAddr':'','paState':'','paZipcode':'', 'baCountry':'US','baStAddr':'','baCity':'','baState':'', 'baZipcode':''
    };
    
    @track paCountryOption = [];
    @track baCountryOption = [];
    @track paStateOption = [];
    @track baStateOption = [];

    @api baStAddr;
    @api baCity;
    @api baZipcode;

    @api paStAddr;
    @api paCity;
    @api paZipcode;

    @api paCountrySelectedValue;
    @api baCountrySelectedValue;
    @api paStateSelectedValue;
    @api baStateSelectedValue;
    @api accId;

    @api lockFields = false;
    disableShippingAddress = false;
    disableBillingAddress = false;
    paValuesChanged = false; //set default values
    baValuesChanged = false;
    paStates = [];
    baStates = [];

    @track enteredAddressError;
  

    @wire(getCountryList, {}) countryList({error,data}) {
        if (data) {
            this.paCountryOption = data.map(item => ({
                label: item.label,value: item.value
            }));
            this.baCountryOption = data.map(item => ({
                label: item.label, value: item.value
            }));
        }  else{
            //console.log(error);
        }
    }
    @wire(getStateList, {countryName: '$paCountrySelectedValue'})
    pa_statelist({error,data}) {
        if (data) {
            this.paStateOption = data.map(item => ({
                label: item.label,value: item.label
            }));
            this.paStates = data.map(item=> (item.label));
        } else{
            //console.log(error);
        }
    }
    @wire(getStateList, {countryName: '$baCountrySelectedValue'}) ba_statelist({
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
     

    connectedCallback()
    {
        loadStyle(this, gC_Ins_Css + "/CustomerForm.css");
        this.paCountrySelectedValue = this.isEmpty(this.paCountrySelectedValue) ? 'US' : this.paCountrySelectedValue;
        this.enteredAddress['paCountry'] = this.isEmpty(this.enteredAddress['paCountry']) ? 'US' : this.enteredAddress['paCountry'];

        //Edit or Back Button
        if(this.paStAddr || this.paCity || this.paStateSelectedValue || this.paZipcode || this.paCountrySelectedValue ||
        this.baStAddr || this.baCity || this.baStateSelectedValue || this.baZipcode || this.baCountrySelectedValue)
        {
            this.enteredAddress['baCountry'] =this.baCountrySelectedValue;
            this.enteredAddress['baState'] =this.baStateSelectedValue;
            this.enteredAddress['baStAddr'] = this.baStAddr;
            this.enteredAddress['baCity'] = this.baCity;
            this.enteredAddress['baZipcode'] = this.baZipcode;
            
            this.enteredAddress['paCountry'] =this.paCountrySelectedValue;
            this.enteredAddress['paState'] =this.paStateSelectedValue;
            this.enteredAddress['paStAddr'] = this.paStAddr;
            this.enteredAddress['paCity'] = this.paCity;
            this.enteredAddress['paZipcode'] = this.paZipcode;
        }
    }

    renderedCallback() {
        this.handleLabelChange('all');
        this.updateStatus();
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

    handleInputChange(event) {
        this.handleLabelChange(event);
        this.validateValues();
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
            });
            this.updateStatus();
        } else {
            const inputVal = event.currentTarget.value;
            const inputName = event.target.name;

            this.enteredAddress[inputName] = inputVal;
            if (inputName == 'paCountry') {
                event.target.classList.remove("addressOptionInfo");
                this.paCountrySelectedValue = inputVal ;
                this.paValuesChanged = true;
            }
            else if (inputName == 'paState') {
                event.target.classList.remove("addressOptionInfo");
                this.paStateSelectedValue = inputVal ;
                this.paValuesChanged = true;
            }
            else if (inputName == 'baCountry') {
                event.target.classList.remove("addressOptionInfo");
                this.baCountrySelectedValue = inputVal ;
                this.baValuesChanged = true;
            }
            else if (inputName == 'baState') {
                event.target.classList.remove("addressOptionInfo");
                this.baStateSelectedValue = inputVal ;
                this.baValuesChanged = true;
            }
            else
            {
                if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                    event.target.classList.add("addressInfo");
                    event.target.classList.add("required-data");
                    this.paValuesChanged = inputName.startsWith('pa') ? true : this.paValuesChanged; //assignvalues
                    this.baValuesChanged = inputName.startsWith('ba') ? true : this.baValuesChanged;
                } else {
                    event.target.classList.remove("addressInfo");
                    event.target.classList.remove("required-data");
                    this.paValuesChanged = inputName.startsWith('pa') ? true : this.paValuesChanged;//assignvalues
                    this.baValuesChanged = inputName.startsWith('ba') ? true : this.baValuesChanged;
                    
                }
            } 
            //check the validation before updating the customer main component
            this.updateStatus(inputName);
        }
        // this.validateValues();
    }
     
  updateStatus(inputName)
  {
     this.enteredAddressError = false;
     
     for (const key in this.enteredAddress) {
         const value = this.enteredAddress[key];
         if (value == null || value == "" || value == "undefined") {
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
            this.disableSendRequest = true; // hence the address fields are emptied
        }
    }

    copyPhysicalToBilling() {
        this.baCountrySelectedValue = this.paCountrySelectedValue;
        this.baStateSelectedValue = this.paStateSelectedValue;
        this.baStAddr = this.enteredAddress['paStAddr'];
        this.baCity =this.enteredAddress['paCity'];
        this.baZipcode = this.enteredAddress['paZipcode'];
        this.baCountrySelectedValue = this.paCountrySelectedValue;
        this.enteredAddress['baCountry'] =this.paCountrySelectedValue;
        this.enteredAddress['baState'] =this.paStateSelectedValue;
        this.enteredAddress['baStAddr'] = this.enteredAddress['paStAddr'];
        this.enteredAddress['baCity'] = this.enteredAddress['paCity'];
        this.enteredAddress['baZipcode'] = this.enteredAddress['paZipcode'];
        for(var i = 0;i<this.template.querySelectorAll(".bainputclass").length;i++) {
            this.template.querySelectorAll(".bainputclass")[i].disabled = true;
         }
         this.updateStatus();
         this.validateValues();
         this.baValuesChanged = true;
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

    closeModal() {
        this.dispatchEvent(new CustomEvent('close', {}));
    }

    sendRequest() {
        this.showSpinner = true;
        let addresses = '';
        //changes start - form string
        if(this.paValuesChanged) {
            addresses+= 'Physical Address: '+this.enteredAddress['paStAddr']+','+this.enteredAddress['paCountry']+','+this.enteredAddress['paCity'];
            addresses+= ','+this.enteredAddress['paState'] +',' +this.enteredAddress['paZipcode'] + '  ';
        }
        if(this.baValuesChanged) {
            addresses+= 'Billing Address: '+this.enteredAddress['baStAddr']+',';
            addresses+= this.enteredAddress['baCountry']+','+this.enteredAddress['baCity']+','+this.enteredAddress['baState']+','+this.enteredAddress['baZipcode'];
        }
        let reqId = this.reqId != null || typeof(this.reqId!= 'undefined') ? this.reqId : '';
        //changes end - form string
        createCaseForAddressChangeRequest({ Id: this.accId, caseDesc: addresses, reqID: reqId })
        .then((result) => {
            this.dispatchEvent(new CustomEvent('requestsent', {}));
        this.showSpinner = false;
            this.closeModal();
            }).catch((error)=> {
                //console.log(error);
            this.closeModal();
            })
    }

    validateValues() {
        if(!this.isEmpty(this.enteredAddress['paStAddr']) && 
        !this.isEmpty(this.enteredAddress['paCountry']) &&
        !this.isEmpty(this.enteredAddress['paCity']) &&
        !this.isEmpty(this.enteredAddress['paState']) &&
        !this.isEmpty(this.enteredAddress['paZipcode']) &&
        !this.isEmpty(this.enteredAddress['baCountry']) &&
        !this.isEmpty(this.enteredAddress['baState']) &&
          !this.isEmpty(this.enteredAddress['baStAddr']) && 
        !this.isEmpty(this.enteredAddress['baCity']) &&
        !this.isEmpty(this.enteredAddress['baZipcode']) &&
    this.paStates.includes(this.enteredAddress['paState']) &&
    this.baStates.includes(this.enteredAddress['baState'])) {
            this.disableSendRequest = false;
        } else {
            this.disableSendRequest = true;
        }
    }
}