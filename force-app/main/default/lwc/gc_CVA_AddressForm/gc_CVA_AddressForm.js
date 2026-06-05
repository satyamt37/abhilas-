import { api,track, wire, LightningElement } from 'lwc';
import { booleanValue } from 'c/gc_CVA_Utilities';
import MQA_State from "@salesforce/label/c.GC_CVA_State";
import MQA_City from "@salesforce/label/c.GC_CVA_City";
import gc_CPC_OrderField_streetAddress from "@salesforce/label/c.GC_CVA_Street_Address";
import GC_CA_Zip_Postal_Code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import GC_CVA_Address_Line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import GC_CVA_Address_Line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2";
import getUSStateValues from '@salesforce/apex/GC_CVA_ContractDetailsController.getUSStateValues';
import Zip_Postal_Code_ErrMsg from "@salesforce/label/c.GC_CVA_Zip_Postal_Code_ErrMsg";

export default class Gc_CVA_AddressForm extends LightningElement {
    stateLabel = MQA_State;
	cityLabel = MQA_City;
	streetAddressLabel = gc_CPC_OrderField_streetAddress;
	postalCodeLabel = GC_CA_Zip_Postal_Code;
	streetAddressOneLabel = GC_CVA_Address_Line_1;
	streetAddressTwoLabel = GC_CVA_Address_Line_2;
	_address = {};
	stateValues;


	_isexistingaccount = false;
	
	label = {
		GC_CA_Zip_Postal_Code,
		Zip_Postal_Code_ErrMsg
	}

	renderedCallback() {
		this.handleLabelChange('all');
	}

	@wire(getUSStateValues)
    wiredAccount({ error, data }) {
        if (data) {
			try {
				//console.log('29');
				let options = [];
                for (var key in data) {
                    options.push({ label: data[key], value: data[key]  });
                }
				this.stateValues = options;
                 //console.log(this.stateValues);
            } catch (error) {
                //console.error('check error here', error);
            }
        } else if (error) {
			//console.log('error');
        }
    }

    @api 
	get address(){
		return this._address;
	}
	set address(value){
		this._address = JSON.parse(JSON.stringify(value));
	}

	@api context;

	@api
	get isexistingaccount(){
		return this._isexistingaccount;
	}
	set isexistingaccount(value){
		this._isexistingaccount = booleanValue(value);
	}

	get isReadOnly(){
		return this.isexistingaccount===true;
	}
    
	handleInput(event){
		let name = event.target.name;
		let value = event.detail.value;
		this._address[name] = value;
		this.handleLabelChange(event);
	}

	@api
	retrieveAddressDetails(){
		const sendAddressDetails = new CustomEvent("sendaddress", {
			detail: {
				address : JSON.parse(JSON.stringify(this.address)),
				context : this.context
			}
		});
		this.dispatchEvent(sendAddressDetails);
	}

	handleLabelChange(event) {
		if(event == 'all') {
			this.template.querySelectorAll("lightning-input").forEach((child) => {
				let inputVal = child.value;
				if(inputVal == null || inputVal == "" || inputVal == "undefined") {
					child.classList.add("quoteInfo");
				} else {
					child.classList.remove("quoteInfo");
					child.classList.remove("required-data");
				}
			});
			this.template.querySelectorAll("lightning-combobox").forEach((child) => {
				let inputVal = child.value;
				if(inputVal == null || inputVal == "" || inputVal == "undefined") {
					child.classList.add("quoteOptionInfo");
				} else {
					child.classList.remove("quoteOptionInfo");
				}
			});
		} else {
			const inputVal = event.currentTarget.value;
			if(inputVal == null || inputVal == "" || inputVal == "undefined") {
				event.target.classList.add("quoteInfo");
			} else {
				event.target.classList.remove("quoteInfo");
				event.target.classList.remove("quoteOptionInfo");
			}
		}
	}
}