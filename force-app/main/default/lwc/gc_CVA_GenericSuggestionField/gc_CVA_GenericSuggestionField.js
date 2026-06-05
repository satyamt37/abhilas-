import { LightningElement, api, wire, track } from 'lwc';
import search_placeholder from "@salesforce/label/c.GC_CVA_Search";
import { booleanValue } from 'c/gc_CVA_Utilities';
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import getSetting from '@salesforce/apex/GC_CVA_Utilities.getSetting';

export default class Gc_CVA_GenericSuggestion_Field extends LightningElement {
	_suggestions;

	/* default values for the input */
	_placeholder = search_placeholder;
	_label;
	_labelVariant = "label-hidden";
	_inputClass = "query-box slds-m-bottom_none";
	_lockedClass = "disable-clear";
	_isNumeric = false; // limit input to numeric values only
	_isRequired = false;
	_handler;
	
	isLocked = false;
	suggestionMap = {};
	hasResult = false;
	isRendered = false;
	isLoading = false;
	closeMenuProcessing = false;
	closeTimer;
	searchString = "";
	_fieldType = "search";
	searchTimer;
	@track searchSettings = {
		timerDuration : 400, // duration of timeout in milliseconds
		minCharCount : 3 // minimu number of characters before initiating a search
	};
	disableSearch = false;
	triggered = false;

	// set searchSettings based on custom metadata
	// uses @wire to minimize callouts to 1 if more than one generic suggestion field is present
	@wire(getSetting, {type : "Setting", subType : "GenericSuggestion", apexClass : null})
	genericSuggestionSettings({ error, data }) { 
		if(data){
			const searchSettings = JSON.parse(data);
			if(searchSettings && searchSettings.timerDuration && searchSettings.minCharCount){
				this.searchSettings = searchSettings;
			}
		}
	}

	get fieldType(){
		if(this.isLocked){
			// return "text";
			return this._fieldType;
		} else {
			return this._fieldType;
		}
	}

	@api 
	get label(){
		return this._label;
	}
	set label(value){
		this._label = value;
	}

	@api 
	get labelVariant(){
		return this._labelVariant;
	}

	set labelVariant(value){
		this._labelVariant = value;
	}

	@api 
	get inputClass(){
		if(this.isLocked){
			return this._lockedClass + " " + this._inputClass;
		}
		return this._inputClass;
	}

	set inputClass(value){
		this._inputClass = value;
	}

	@api 
	get suggestions(){
		return this._suggestions;
	}
	set suggestions(data){
		if(this.triggered){
			this.triggered = false;
			const instance = this;
			window.setTimeout(function(){
				if(instance.isLoading && !instance.triggered && !instance.searchTimer){
					instance.isLoading = false;
				}
			}, instance.searchSettings.timerDuration*2);
		} else {
			this.isLoading = false;
		}
		this._suggestions = [];
		this.suggestionMap = {};
		if(data && data.length){
			let map = {};
			this._suggestions = [...data].sort(this.rankResults(this.searchString));
			data.forEach(item => {
				map[item.Id] = item;
			});
			this.suggestionMap = map;
		}
	}

	@api 
	get placeholder(){
		return this._placeholder;
	}
	set placeholder(value){
		this._placeholder = value;
	}

	@api 
	get isNumeric(){
		return this._isNumeric;
	}
	set isNumeric(value){
		this._isNumeric = booleanValue(value);
	}

	@api
	get isRequired(){
		return this._isRequired;
	}
	set isRequired(value){
		this._isRequired = booleanValue(value);
	}

	@api 
	clearInput(){
		this.template.querySelector('lightning-input').value = "";
		this.searchString = "";
		this.hasResult = false;
		this.isLoading = false;
		this.triggered = false;
		let evt = {
			detail : {
				value : ""
			}
		};
		this.doSearch(evt);
	}

	@api
	setValue(event){
		let value = event.detail.value;
		let locked = event.detail.locked;
		this.template.querySelector('lightning-input').value = value;
		this.searchString = value;
		this.hasResult = true;
		this.suggestionMap = {}; // clear our suggestion map
		this._suggestions = []; // clear our suggestions
		if(locked){
			this.isLocked = true;
		} else {
			this.isLocked = false;
		}
	}

	get hasSuggestions(){
		return this._suggestions && this._suggestions.length;
	}

	get isVisible(){
		return this.template.querySelector('.gc-cva-generic-suggestion-field').offsetParent!==null;
	}

	connectedCallback(){
		this.addListener();
		loadStyle(this, GC_CVA_CSS + '/gcCvaGenericSuggestionField.css');
	}
	
	disconnectedCallback(){
		this.removeListener();
	}
	
	renderedCallback(){
		if(this.isVisible){
			if(!this.isRendered){
				this.isRendered = true;
				this.sendRenderedEvent();
			}
		}
	}

	addListener(){
		this.removeListener();
		document.addEventListener("click", this._handler = (e) => {this.closeSuggestionMenu(e)});
	}
	
	removeListener(){
		if(this._handler){
			document.removeEventListener("click", this._handler);
		}
	}
	
	sendRenderedEvent(){
		const renderedEvent = new CustomEvent("rendered", {
			detail: {}
		});
		this.dispatchEvent(renderedEvent);
	}

	scheduleSearch(event){
		if(this.isVisible){
			this.isLoading = true;
			if(this.searchTimer){
				window.clearTimeout(this.searchTimer);
			}
			const searchString = event.detail.value;
			if(searchString!=null && (searchString.length==0 || searchString.length >= this.searchSettings.minCharCount)){
				const instance = this;
				instance.searchTimer = window.setTimeout(function(){
					instance.doSearch(event);
				}, instance.searchSettings.timerDuration);
			} else {
				this.hasResult = false;
				this.clearSuggestions();
			}
		}
	}

	clearSuggestions(){
		if(this.isVisible){
			this.isLoading = false;
			this.triggered = false;
			this.searchTimer = null;
			this.suggestionMap = {}; // clear our suggestion map
			this._suggestions = []; // clear our suggestions
		}
	}

	doSearch(event) {
		if(this.isVisible){
			this.clearSuggestions();
			this.isLoading = true;
			this.searchString = event.detail.value;
			if(this.searchString==="" || this.searchString===null){
				const sendClearEvent = new CustomEvent("clear", {
					detail: {}
				});
				this.dispatchEvent(sendClearEvent);
				this.hasResult = false;
				this.isLoading = false;
			} else {
				const sendSearchString = new CustomEvent("search", { 
					detail: {
						searchString: this.searchString
					}
				});
				this.triggered = true;
				this.dispatchEvent(sendSearchString);
			}
		}
    }
	
    handleSuggestionClick(event) {
		event.stopPropagation();
		if(this.isVisible){
			let recordId = event.currentTarget.dataset.id;
			this.searchString = this.suggestionMap[recordId].Name;
			this.template.querySelector('lightning-input').value = this.searchString;
			const sendSuggestedRow = new CustomEvent("suggestionclick", { 
				detail: {
					recordId : recordId,
					fieldValue : this.searchString
				}
			});
			this.dispatchEvent(sendSuggestedRow);
			this.hasResult = true;
			this.suggestionMap = {}; // clear our suggestion map
			this._suggestions = []; // clear our suggestions
		}
    }

	handleKeyDown(event){
		if(this.isVisible){
			if(this.isNumeric){
				let exceptions = [
					'backspace',
					'enter',
					'tab'
				];
				if(isNaN(event.key) && ! exceptions.includes(event.key.toLowerCase())){
					event.preventDefault();
				}
			}
			if(this.hasResult){
				event.preventDefault();
			}
		} else {
			event.preventDefault();
		}
	}

	closeSuggestionMenu = (event) => {
		if(this.isVisible){
			if(this.hasSuggestions){
				this.suggestionMap = {};
				this._suggestions = [];
				if(!this.hasResult){
					this.clearInput();
				}
			}
		}
	}

	rankResults(searchString){
		return function(a, b){
			searchString = (searchString!==null && searchString!==undefined) ? searchString.toLowerCase() : " ";
			let maxIndex = Math.max(a.Lines.length, b.Lines.length);
			for(let i = 0; i < maxIndex; i++){
				let lineA = (a.Lines.length > i) ? a.Lines[i].toLowerCase() : "";
				let lineB = (b.Lines.length > i) ? b.Lines[i].toLowerCase() : "";
				let aEqualsSearch = lineA===searchString;
				let bEqualsSearch = lineB===searchString;
				let aStartsWithSearch = lineA.startsWith(searchString);
				let bStartsWithSearch = lineB.startsWith(searchString);
				if(aEqualsSearch && !bEqualsSearch){
					return -1;
				} else if(bEqualsSearch && !aEqualsSearch){
					return 1;
				} else if(aStartsWithSearch && !bStartsWithSearch){
					return -1;
				} else if(bStartsWithSearch && !aStartsWithSearch){
					return 1;
				} else {
					let lineAWords = lineA.split(' ');
					let lineBWords = lineB.split(' ');
					let aWordsEqualSearch = false;
					let bWordsEqualSearch = false;
					let aWordsStartWithSearch = false;
					let bWordsStartWithSearch = false;
					lineAWords.forEach((word)=>{
						if(word===searchString){
							aWordsEqualSearch = true;
						} else if(word.startsWith(searchString)){
							aWordsStartWithSearch = true;
						}
					});
					lineBWords.forEach((word)=>{
						if(word===searchString){
							bWordsEqualSearch = true;
						} else if(word.startsWith(searchString)){
							bWordsStartWithSearch = true;
						}
					});
					if(aWordsEqualSearch && !bWordsEqualSearch){
						return -1;
					} else if(bWordsEqualSearch && !aWordsEqualSearch){
						return 1;
					} else if(aWordsStartWithSearch && !bWordsStartWithSearch){
						return -1;
					} else if(bWordsStartWithSearch && !aWordsStartWithSearch){
						return 1;
					}
				}
			}
			return 0;
		}
	}

	bypassClick(event){
		event.stopPropagation();
	}

	@api
	reportValidity(){
		if(this.isRequired && !this.hasResult){
			this.template.querySelector("lightning-input").reportValidity();
		}
		return !this.isRequired || this.hasResult;
	}

	@api
	focus(){
		this.template.querySelector("lightning-input").focus();
	}
}