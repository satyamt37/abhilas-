//CPC System Import
    import {
        api,
        LightningElement,
        track,
        wire
    } from 'lwc';
    import {
        loadStyle
    } from "lightning/platformResourceLoader";
    //Apex Import
    import search from '@salesforce/apex/gc_CPC_LookupController.search';
    //Custom Label Import
    import gc_CPC_OrderField_dealerName from '@salesforce/label/c.gc_CPC_OrderField_dealerName';
    //Static Resource Import
    import contractLinkCss from "@salesforce/resourceUrl/GC_CPC_InputStyling";

    export default class Gc_CPC_Lookup extends LightningElement {

        labels = {
            gc_CPC_OrderField_dealerName
        };

        @api iconName = 'standard:account';
        @api filter = '';
        @api searchPlaceholder = 'Search';
        @api selectedName;
        @track records;
        @api isValueSelected;
        @track blurTimeout;
        searchTerm;
        //css
        @track boxClass = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus';
        @track inputClass = '';
		
		
        connectedCallback() {
            loadStyle(this, contractLinkCss);
        }
        @wire(search, {
            searchTerm: '$searchTerm',
            country: '$filter'
        })
        wiredRecords({
            error,
            data
        }) {
            if (data) {
                this.error = undefined;
                this.records = data;
            } else if (error) {
                this.error = error;
                this.records = undefined;
            }
        }
        handleClick() {
            this.searchTerm = '';
            this.inputClass = 'slds-has-focus';
            this.boxClass = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus slds-is-open';
        }

        onBlur() {
            this.blurTimeout = setTimeout(() => {
                this.boxClass = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus'
            }, 300);
        }

        onSelect(event) {
            let selectedId = event.currentTarget.dataset.id;
            let selectedName = event.currentTarget.dataset.name;
            const valueSelectedEvent = new CustomEvent('lookupselected', {
                detail: selectedId
            });
            this.dispatchEvent(valueSelectedEvent);
            this.isValueSelected = true;
            this.selectedName = selectedName;
            if (this.blurTimeout) {
                clearTimeout(this.blurTimeout);
            }
            this.boxClass = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-has-focus';
            /* this.searchPlaceholder = selectedName;
            this.searchTerm = selectedName; */
        }

        handleRemovePill() {
            this.isValueSelected = false;
        }

        onChange(event) {
            this.searchTerm = event.target.value;
        }

    }