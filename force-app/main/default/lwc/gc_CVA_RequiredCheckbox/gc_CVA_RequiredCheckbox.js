import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import { booleanValue } from 'c/gc_CVA_Utilities';

export default class Gc_CVA_RequiredCheckbox extends LightningElement {
	_rootClass = "slds-form-element";
	_baseClass = "";
	_checked = false;

	@track hiddenInputValue = "";

	@api name = "";
	@api label = "";
	@api value = "";
	
	@api 
	get baseClass(){
		return this._baseClass;
	}
	set baseClass(value){
		this._baseClass = value;
	}

	@api 
	get checked(){
		return this._checked;
	}
	set checked(value){
		this._checked = booleanValue(value);
		if(this._checked){
			this.hiddenInputValue = "checked";
		}
	}

	connectedCallback(){
		loadStyle(this, GC_CVA_CSS + "/gcCvaRequiredCheckbox.css");
	}
	
	get componentClass(){
		let componentClass = "";
		let values = this._baseClass.split(' ');
		let rootInx = values.indexOf(this._rootClass);
		if(rootInx===-1){
			componentClass = this._rootClass + " ";
		}
		componentClass += this._baseClass;
		return componentClass;
	}

	get id(){
		return this.name + '-checkbox';
	}

	get inputName(){
		return this.name + 'Input';
	}

	updateHiddenInput(event){
		let hiddenInput = this.template.querySelector('lightning-input');
		if(event.target.checked){
			this.hiddenInputValue = "checked";
			const instance = this;
			window.setTimeout(function(){
				hiddenInput.reportValidity();
				instance.template.querySelector('[data-name="' + instance.name + '"]').classList.remove('slds-has-error');
			}, 200);
		} else {
			this.hiddenInputValue = "";
		}
		this.dispatchEvent(new CustomEvent('change', {
            detail: {
                name: this.name,
                checked: event.target.checked
            }
        }));
	}

	@api 
	reportValidity(event){
		let isValid = this.template.querySelector('lightning-input').reportValidity();
		if(isValid){
			this.template.querySelector('[data-name="' + this.name + '"]').classList.remove('slds-has-error');
		} else {
			this.template.querySelector('[data-name="' + this.name + '"]').classList.add('slds-has-error');
		}
		return isValid;
	}
}