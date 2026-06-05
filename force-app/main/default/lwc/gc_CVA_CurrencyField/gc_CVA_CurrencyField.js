import { LightningElement, track, api } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';

export default class Gc_CVA_CurrencyField extends LightningElement {
	@api inputLabel;
	@api inputName;
	@api currencyCode;
	@api labelType = 'toggled'; // options are toggled, visible, and hidden
	@api baseClass = "input-text-style input-border-bottom  remove-border";
	@api inputValue;
	@track isFocused = false;

	connectedCallback(){
		loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
	}

	get isLabelVisible(){
		return this.labelType==='visible' || (this.labelType==='toggled' && !!this.inputValue);
	}

	handleFocus(event){
		this.isFocused = true;
	}

	handleBlur(event){
		this.isFocused = false;
	}

	handleChange(event){
		this.inputValue = event.target.value;
		this.dispatchEvent(new CustomEvent('change', {
			detail: {
				name: this.inputName,
				value: this.inputValue
			}
		}));
	}

	handleCommit(event){
		this.dispatchEvent(new CustomEvent('commit', {
			detail: {
				name: this.inputName,
				value: this.inputValue
			}
		}));
	}

	focusInput(event){
		//console.log('focus input');
		this.template.querySelector('lightning-input').focus();
	}

	handleLabelClick(event){
		if(event.target.classList.contains('is-visible')){
			event.preventDefault();
			event.stopPropagation();
		}
	}

	get lightningInputClass(){
		let baseclass = this.baseClass;
		if(this.labelType!=='hidden'){
			baseclass += ' no-placeholder';
		}
		if(!!this.inputValue && !this.isFocused){
			baseclass += ' render-white-text';
		}
		return baseclass;
	}

	get formattedCurrencyClass(){
		let baseclass = "formatted-currency-value";
		if(!!this.inputValue && !this.isFocused){
			return baseclass;
		} else {
			return baseclass + ' hidden';
		}
	}

	get labelClass(){
		let className = 'formatted-currency slds-is-relative';
		if(this.isLabelVisible){
			className += ' is-visible';
		}
		if(this.labelType!=='hidden'){
			className += ' as-placeholder';
		}
		return className;
	}
}