/**
 * @description       :This is a custom lwc to handle equipments related to a quick quote. 
 * @author            : Pablo Carmona
 * @group             : Perficient
 * @last modified on  : 13-02-2026
 * @last modified by  : Pablo Carmona
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   22-01-2026   Pablo Carmona                        Initial Version
 * 1.1   10-02-2026   Pablo Carmona                        Adding summary cards, collapse/expand functionality, and Other improvements
 * 1.2   13-02-2026   Pablo Carmona                        Adding T&A sections, T&A collapse/expand functionality, T&A management and Other improvements
 * 1.3   24-02-2026   Pablo Carmona                        Adding fuzzy logic on equipment description fields and conditional title
 * 1.4   25-03-2026   Pablo Carmona                        Replace comboboxes for autocomplete and adding CBs
**/

import { LightningElement, track, wire, api  } from 'lwc';
import { OmniscriptBaseMixin } from 'c/omniscriptBaseMixin';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import MANUFACTURER_FIELD from '@salesforce/schema/QuoteLineItem.Manufacturer__c';
import YEAR_FIELD from '@salesforce/schema/QuoteLineItem.Year__c';
import EQUIPMENT_TYPE_FIELD from '@salesforce/schema/QuoteLineItem.EquipmentType__c';
import MODEL_FIELD from '@salesforce/schema/QuoteLineItem.Model__c';
import ATTACHMENT_MANUFACTURER_FIELD from '@salesforce/schema/QuoteLineItem.AttachmentManufacturer__c';
import ATTACHMENT_TYPE_FIELD from '@salesforce/schema/QuoteLineItem.Attachment_Types__c';
import TRASH_ICON from '@salesforce/resourceUrl/omniTrashIcon';
import TRAILER_ICON from '@salesforce/resourceUrl/omniTrailerIcon';
import ATTACHMENT_ICON from '@salesforce/resourceUrl/omniAttachmentIcon';

export default class INS_PD_AddEquipment extends OmniscriptBaseMixin(LightningElement) {

    newLWCInstance = false;
    industry;
    isCustomer;
    eqKeywords = ['cycle', 'crane', 'boat', 'barge', 'vessel', 'craft', 'yacht', 'ferry', 'plane', 'tunnel', 'boring', 'underground'];

    @track equipmentList = [{
        id: Date.now() + Math.random(), //for UI management only
        serialNumber: '',
        manufacturer: '',
        freeManufacturer: '',
        catModel: '',
        catFreeModel: '',
        catYear: '',
        catEquipmentType: '',
        catEquipmentDescription: '',
        model: '',
        year: '',
        equipmentType: '',
        description: '',
        insuredValue: '',
        deductible: '',
        hasTrailer: false,
        errorClass: '',
        hasCatCustomDescError: false,
        hasCustomDescError: false,
        hasSNError: false,
        hasAttachment: false,
        imageUrl: '',
        hasManufacturer: false,
        isCat: false,
        showFreeManufacturer: false,
        showFreeModel: false,
        showCatEqDescription: false,
        showDropdown: false,
        showModelDropdown: false,
        showCatEqTypeDropdown: false,
        showEqTypeDropdown: false,
        showOtherType: false,
        showInsFields: false,
        showTandA: false,
        isCollapsed: false,
        trailers: [],
        attachments: []
    }];

    manufacturerOptions = [];
    allManufacturers = [];
    yearOptions = [];
    catEquipmentTypeOptions = [];
    typeOptions = [];
    modelOptions = [];
    attManufacturerOptions = [];
    attTypeOptions = [];

    get showAccordionControl() {
    return this.equipmentList.length > 1;
    }

    trashIconUrl = TRASH_ICON;
    trailerIconUrl = TRAILER_ICON;
    attachmentIconUrl = ATTACHMENT_ICON;

    get deductibleOptions() {
        if (this.industry === 'Forestry') {
            return [
                { label: '$5,000', value: '5000'},
                { label: '$10,000', value: '10000'}
            ];
        }
        return [
            { label: '$500', value: '500' },
            { label: '$1,000', value: '1000' },
            { label: '$2,500', value: '2500' },
            { label: '$5,000', value: '5000' },
            { label: '$10,000', value: '10000' }
        ];
    }

    //OS automatically checks this method before moving to next step
    @api
    checkValidity() {
        console.log('<<< checkValidity method running!! >>>');
        const isValid = this.validateFields();

        this.equipmentList.forEach(eq => {
            if (eq.catEquipmentType === 'Other' && eq.catEquipmentDescription && eq.catEquipmentDescription !== '' && this.eqKeywords.some(word => eq.catEquipmentDescription.toLowerCase().includes(word))) {
                eq.isCollapsed = false;
                eq.hasCatCustomDescError = true;
                eq.errorClass = 'has-error-border';
            } else if (eq.equipmentType === 'Other' && eq.description && eq.description !== '' && this.eqKeywords.some(word => eq.description.toLowerCase().includes(word))) {
                eq.isCollapsed = false;
                eq.hasCustomDescError = true;
                eq.errorClass = 'has-error-border';
            }
            if (eq.manufacturer && eq.serialNumber && eq.manufacturer === 'Cat' && eq.serialNumber.length !== 8) {
                eq.hasSNError = true;
            }
        });

        const allValid = [
            ...this.template.querySelectorAll('lightning-input'),
            ...this.template.querySelectorAll('lightning-combobox'),
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity(); 
            return validSoFar && inputCmp.checkValidity();
        }, true);
        
        if (!isValid) {
            this.showErrors = true;
            this.updateOmniScript();
            console.log('<<< checkValidity method false >>>');
            return false;
        }
        console.log('<<< checkValidity method true >>>');

        if (!this.newLWCInstance) {
            this.omniNextStep();
        }
        // allow the user to continue to OS next step
        return true;
    }

    connectedCallback() {
        this.industry = this.omniJsonData?.Industry?.IndustryValue;
        let currUserType = this.omniJsonData?.UserType ? this.omniJsonData.UserType : 'not provided';
        this.isCustomer = currUserType === 'PowerCustomerSuccess' ? true : false;
        console.log('userType: ' + currUserType);
        console.log('isCustomer: ' + this.isCustomer);
        if (this.omniJsonData && this.omniJsonData.EquipmentData) {
            this.newLWCInstance = true;
            console.log('newInstance===> ' + this.newLWCInstance);
            const savedData = JSON.parse(JSON.stringify(this.omniJsonData.EquipmentData));
            let numberOfEquipments = savedData.length;
            this.equipmentList = savedData.map(eq => {
                let finalDeductible = eq.deductible;
                if (this.industry === 'Forestry') {
                    const currentDeductibleNum = parseInt(eq.deductible, 10);
                    if (isNaN(currentDeductibleNum) || currentDeductibleNum < 5000) {
                        finalDeductible = '5000';
                    }
                }
                return {
                    ...eq,
                    deductible: finalDeductible,
                    isCollapsed: numberOfEquipments > 1,
                    showInsFields: true
                };
            });
            this.omniApplyCallResp({ 'isLwcValid': true });
        } else {
            // Block OS Next button on load 
            this.omniApplyCallResp({ 'isLwcValid': false });
        }
    }

    
    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: YEAR_FIELD })
    wiredYearPicklist({ error, data }) {
        if (data) {
            this.yearOptions = data.values;
        } else if (error) {
            console.error('Error setting year picklist:', error);
        }
    }
    
    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: EQUIPMENT_TYPE_FIELD })
    wiredEqTypePicklist({ error, data }) {
        if (data) {
            this.catEquipmentTypeOptions = data.values.map(item => item.label);
            this.typeOptions = data.values;
        } else if (error) {
            console.error('Error setting eq type picklist:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: MODEL_FIELD })
    wiredModelPicklist({ error, data }) {
        if (data) {
            this.modelOptions = data.values.map(item => item.label);
        } else if (error) {
            console.error('Error setting model picklist:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: ATTACHMENT_MANUFACTURER_FIELD })
    wiredAttManufacturerPicklist({ error, data }) {
        if (data) {
            this.attManufacturerOptions = data.values.map(item => item.label);
        } else if (error) {
            console.error('Error setting attachment manufacturer picklist:', error);
        }
    }

    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: ATTACHMENT_TYPE_FIELD })
    wiredAttTypePicklist({ error, data }) {
        if (data) {
            this.attTypeOptions = data.values;
        } else if (error) {
            console.error('Error setting attachment type picklist:', error);
        }
    }

    // Get picklist values for type-ahead (autocomplete)
    @wire(getPicklistValues, { recordTypeId: '012000000000000AAA', fieldApiName: MANUFACTURER_FIELD })
    wiredPicklist({ error, data }) {
        if (data) {
            this.allManufacturers = data.values.map(item => item.label);
        } else if (error) {
            console.error('Error setting manufacturer picklist:', error);
        }
    }

    // handle Autocomplete change
    handleTAInput(event) {
        const index = event.target.dataset.index;
        const childindex = event.target.dataset.childindex;
        const type = event.target.dataset.type;
        const inputVal = event.target.value;
        const field = event.target.name;
        const eq = this.equipmentList[index];
        const list = type === 'trailer' ? this.equipmentList[index].trailers : this.equipmentList[index].attachments;
        const att = list[childindex];

        if (field === 'manufacturerTA') {
            
            // User erase or press "X"
            if (!inputVal || inputVal === '') {
                eq.hasManufacturer = false;
                eq.showInsFields = false;
                this.resetEquipmentFields(index);// Clean all fields
                this.updateOmniScript();
                return; 
            }

            eq.manufacturer = inputVal;

            if (inputVal.length >= 3) {
                // Filter values
                eq.filteredOptions = this.allManufacturers.filter(option =>
                    option.toLowerCase().startsWith(inputVal.toLowerCase())
                );
                eq.showDropdown = eq.filteredOptions.length > 0;
            } else {
                eq.showDropdown = false;
            }
        }

        if (field === 'modelTA') {
            
            // User erase or press "X"
            if (!inputVal || inputVal === '') {
                eq.showFreeModel = false;
                eq.showInsFields = false;
                this.updateOmniScript();
                return; 
            }

            eq.catModel = inputVal;

            if (inputVal.length >= 3) {
                // Filter values
                eq.filteredModels = this.modelOptions.filter(option =>
                    option.toLowerCase().startsWith(inputVal.toLowerCase())
                );
                eq.showModelDropdown = eq.filteredModels.length > 0;
            } else {
                eq.showModelDropdown = false;
            }
        }

        if (field === 'catEquipmentTypeTA') {
            
            // User erase or press "X"
            if (!inputVal || inputVal === '') {
                eq.showCatEqDescription = false;
                eq.showInsFields = false;
                this.updateOmniScript();
                return; 
            }

            eq.catEquipmentType = inputVal;

            if (inputVal.length >= 3) {
                // Filter values
                eq.filteredCatEquipmentTypeOptions = this.catEquipmentTypeOptions.filter(option =>
                    option.toLowerCase().startsWith(inputVal.toLowerCase())
                );
                eq.showCatEqTypeDropdown = eq.filteredCatEquipmentTypeOptions.length > 0;
            } else {
                eq.showCatEqTypeDropdown = false;
            }
        }

        if (field === 'equipmentTypeTA') {
            
            // User erase or press "X"
            if (!inputVal || inputVal === '') {
                eq.showOtherType = false;
                eq.showInsFields = false;
                this.updateOmniScript();
                return; 
            }

            eq.equipmentType = inputVal;

            if (inputVal.length >= 3) {
                // Filter values
                eq.filteredEquipmentTypeOptions = this.catEquipmentTypeOptions.filter(option =>
                    option.toLowerCase().startsWith(inputVal.toLowerCase())
                );
                eq.showEqTypeDropdown = eq.filteredEquipmentTypeOptions.length > 0;
            } else {
                eq.showEqTypeDropdown = false;
            }
        }

        if (field === 'attachManufacturerTA') {

            // User erase or press "X"
            if (!inputVal || inputVal === '') {
                att.showAttOtherManufacturer = false;
                this.updateOmniScript();
                return; 
            }

            att.attachManufacturer = inputVal;

            if (inputVal.length >= 3) {
                // Filter values
                eq.filteredAttManufacturerOptions = this.attManufacturerOptions.filter(option =>
                    option.toLowerCase().startsWith(inputVal.toLowerCase())
                );
                att.showAttManufacturerDropdown = eq.filteredAttManufacturerOptions.length > 0;
            } else {
                att.showAttManufacturerDropdown = false;
            }
        }

    }

    // handle Autocomplete option select
    selectManufacturer(event) {
        const index = event.currentTarget.dataset.index;
        const selectedValue = event.currentTarget.dataset.value;
        const eq = this.equipmentList[index];

        this.resetEquipmentFields(index); // Clean all fields
        eq.manufacturer = selectedValue;
        eq.showDropdown = false;
        eq.hasManufacturer = true;
        eq.isCat = (selectedValue === 'Cat');
        eq.showFreeManufacturer = (selectedValue === 'Other');

        this.updateOmniScript();
    }

    selectModel(event) {
        const index = event.currentTarget.dataset.index;
        const selectedValue = event.currentTarget.dataset.value;
        const eq = this.equipmentList[index];

        eq.catModel = selectedValue;
        eq.showModelDropdown = false;
        eq.showFreeModel = (selectedValue === 'Other');
        if (eq.catYear && eq.catYear != null && eq.catYear != '' ) eq.showInsFields = true;

        this.updateOmniScript();
    }

    selectCatEqType(event) {
        const index = event.currentTarget.dataset.index;
        const selectedValue = event.currentTarget.dataset.value;
        const eq = this.equipmentList[index];

        eq.catEquipmentType = selectedValue;
        eq.showCatEqTypeDropdown = false;
        eq.showCatEqDescription = (selectedValue === 'Other');
        if (eq.isCat) {
            if (eq.catYear && eq.catYear != null && eq.catYear != '' && eq.catModel && eq.catModel != null && eq.catModel != '') {
                if (eq.showFreeModel) {
                    if (eq.catFreeModel && eq.catFreeModel != null && eq.catFreeModel != '') eq.showInsFields = true;
                } else {
                    eq.showInsFields = true;
                }
            }
        } else {
            if (eq.model && eq.model != null && eq.model != '' && eq.year &&  eq.year != null && eq.year != '') eq.showInsFields = true;
        }
        this.updateOmniScript();
    }

    selectEqType(event) {
        const index = event.currentTarget.dataset.index;
        const selectedValue = event.currentTarget.dataset.value;
        const eq = this.equipmentList[index];

        eq.equipmentType = selectedValue;
        eq.showEqTypeDropdown = false;
        eq.showOtherType = (selectedValue === 'Other');
        eq.showInsFields = true;

        this.updateOmniScript();
    }

    selectAttManufacturer(event) {
        const index = event.currentTarget.dataset.index;
        const childindex = event.currentTarget.dataset.childindex;
        const type = event.currentTarget.dataset.type;
        const value = event.currentTarget.dataset.value;
        const list = type === 'trailer' ? this.equipmentList[index].trailers : this.equipmentList[index].attachments;
        const item = list[childindex];

        item.attachManufacturer = value;
        item.showAttManufacturerDropdown = false;
        item.showAttOtherManufacturer = (value === 'Other');
        this.updateOmniScript();
    }

    handleInputChange(event) {
        const index = event.target.dataset.index;
        const field = event.target.name;
        const isCheckbox = event.target.type === 'checkbox' || event.target.type === 'checkbox-button';
        const value = isCheckbox ? event.target.checked : event.target.value;

        this.equipmentList[index][field] = value;

        this.equipmentList[index].showInsFields = false;

        if (field === 'catModel') {
            this.equipmentList[index].showFreeModel = (value === 'Other');
            //if (value !== 'Other') this.equipmentList[index].catFreeModel = ''; //This was reported as unwanted behavior: bug 97832
        }

        if (field === 'catEquipmentType') {
            this.equipmentList[index].showCatEqDescription = (value === 'Other');
            //if (value !== 'Other') this.equipmentList[index].catEquipmentDescription = ''; //This was reported as unwanted behavior: bug 97832
        }

        if (field === 'equipmentType') {
            this.equipmentList[index].showOtherType = (value === 'Other');
        }

        //remove custom error when repopulating description
        if (field === 'catEquipmentDescription') {
            this.equipmentList[index].hasCatCustomDescError = false;
            this.equipmentList[index].errorClass = '';
        }

        if (field === 'description') {
            this.equipmentList[index].hasCustomDescError = false;
            this.equipmentList[index].errorClass = '';
        }

        if (field === 'serialNumber') {
            this.equipmentList[index].hasSNError = false;
        }

        //after a change check if we need to show the insurance fields
        if (this.equipmentList[index].isCat) {
            this.equipmentList[index].imageUrl = 'https://s7d2.scene7.com/is/image/Caterpillar/CM20190927-db24b-9f392?$cc-g$&fmt=pjpeg'; //test image for cat cards TODO: point to official source once provided
            if (!this.equipmentList[index].showFreeModel && this.equipmentList[index].catModel !== '' && this.equipmentList[index].catModel !== null && this.equipmentList[index].catYear !== '' && this.equipmentList[index].catYear !== null) {
                this.equipmentList[index].showInsFields = true;
            } 
            if (this.equipmentList[index].showFreeModel && !this.equipmentList[index].showCatEqDescription && this.equipmentList[index].catFreeModel !== '' && this.equipmentList[index].catFreeModel !== null && this.equipmentList[index].catEquipmentType !== '' && this.equipmentList[index].catEquipmentType !== null) {
                this.equipmentList[index].showInsFields = true;
            }
            if (this.equipmentList[index].showCatEqDescription && this.equipmentList[index].catEquipmentDescription !== '' && this.equipmentList[index].catEquipmentDescription !== null) {
                this.equipmentList[index].showInsFields = true;
            }
        } else {
            this.equipmentList[index].imageUrl = 'https://s7d2.scene7.com/is/image/Caterpillar/CM20230404-9e567-d2130'; //test image for Other cards TODO: point to official source once provided
            if (!this.equipmentList[index].showOtherType && this.equipmentList[index].equipmentType !== '' && this.equipmentList[index].equipmentType !== null && this.equipmentList[index].model !== '' && this.equipmentList[index].model !== null && this.equipmentList[index].year !== '' && this.equipmentList[index].year !== null) {
                this.equipmentList[index].showInsFields = true;
            }
            if (this.equipmentList[index].showOtherType && this.equipmentList[index].description !== '' && this.equipmentList[index].description !== null && this.equipmentList[index].model !== '' && this.equipmentList[index].model !== null && this.equipmentList[index].year !== '' && this.equipmentList[index].year !== null) {
                this.equipmentList[index].showInsFields = true;
            }
        }

        //check if we can show T&A
        if (this.equipmentList[index].deductible !== '' && this.equipmentList[index].insuredValue !== '' && this.equipmentList[index].deductible !== null && this.equipmentList[index].insuredValue !== null) {
            this.equipmentList[index].showTandA = true;
        }

        //if a checkbox is checked add the corresponding item
        if (isCheckbox && value === true) {
            if (field === 'hasOtherManufacturer') {
                this.resetEquipmentFields(index); // Clean all fields
                this.equipmentList[index].manufacturer = 'Other';
                this.equipmentList[index].showDropdown = false;
                this.equipmentList[index].hasManufacturer = true;
                this.equipmentList[index].isCat = false;
                this.equipmentList[index].showFreeManufacturer = true;
            }
            if (field === 'hasOtherCatModel') {
                this.equipmentList[index].showFreeModel = true;
                this.equipmentList[index].catModel = 'Other';
                this.equipmentList[index].showModelDropdown = false;
            }
            if (field === 'hasOtherCatEquipmentType') {
                this.equipmentList[index].showCatEqDescription = true;
                this.equipmentList[index].catEquipmentType = 'Other';

            }
            if (field === 'hasOtherEquipmentType') {
                this.equipmentList[index].showOtherType = true;
                this.equipmentList[index].equipmentType = 'Other';

            } 
            if (field === 'hasTrailer' && (!this.equipmentList[index].trailers || this.equipmentList[index].trailers.length === 0)) {
                this.equipmentList[index].trailers.push(this.createTrailer());
            } 
            else if (field === 'hasAttachment' && (!this.equipmentList[index].attachments || this.equipmentList[index].attachments.length === 0)) {
                this.equipmentList[index].attachments.push(this.createAttachment());
            }
        }

        //delete corresponding items if a checkbox is unchecked
        if (isCheckbox && value === false) {
            if (field === 'hasOtherManufacturer') {
                this.resetEquipmentFields(index);
                this.equipmentList[index].showDropdown = false;
                this.equipmentList[index].hasManufacturer = false;
                this.equipmentList[index].isCat = false;
                this.equipmentList[index].showFreeManufacturer = false;
            }
            if (field === "hasOtherCatModel") {
                this.equipmentList[index].showFreeModel = false;
                this.equipmentList[index].catModel = '';
                this.equipmentList[index].showModelDropdown = false;
            }
            if (field === 'hasOtherCatEquipmentType') {
                this.equipmentList[index].showCatEqDescription = false;
                this.equipmentList[index].catEquipmentType = '';

            }
            if (field === 'hasOtherEquipmentType') {
                this.equipmentList[index].showOtherType = false;
                this.equipmentList[index].catEquipmentType = '';
            }
            if (field === 'hasTrailer') this.equipmentList[index].trailers = [];
            if (field === 'hasAttachment') this.equipmentList[index].attachments = [];
        }

        this.updateOmniScript();
    }

    resetEquipmentFields(index) {
        const eq = this.equipmentList[index];
        eq.manufacturer = '';
        eq.freeManufacturer = '';
        eq.model = '';
        eq.catModel = '';
        eq.catYear = '';
        eq.catFreeModel = '';
        eq.catEquipmentType = '';
        eq.catEquipmentDescription = '';
        eq.year = '';
        eq.insuredValue = '';
        eq.deductible = this.industry === 'Forestry' ? '5000' : '500'; //default value
        eq.errorClass = '';
        eq.hasCatCustomDescError = false;
        eq.hasSNError = false;
        eq.hasCustomDescError = false;
        eq.hasTrailer = false;
        eq.hasAttachment = false;
        eq.equipmentType = '';
        eq.description = '';
        eq.isCat = false;
        eq.showOtherType = false;
        eq.showFreeModel = false;
        eq.showFreeManufacturer = false;
        eq.showCatEqDescription = false;
    }

    addEquipment() {
        this.equipmentList = this.equipmentList.map(eq => ({ ...eq, isCollapsed: true }));
        this.equipmentList.push({
            id: Date.now() + Math.random(), serialNumber: '', manufacturer: '', catModel: '', catYear: '', 
            insuredValue: '', deductible: '', equipmentType: '', 
            description: '', isCat: false, showOtherType: false, isCollapsed: false,
            catFreeModel: '', catEquipmentType: '', catEquipmentDescription: '',
            freeManufacturer: '', model: '', year: '', errorClass: '', hasTrailer: false, hasAttachment: false,
            hasCatCustomDescError: false, hasSNError: false, hasCustomDescError: false, trailers: [], attachments: []
        });
        this.updateOmniScript();
    }

    deleteSection(event) {
        //const index = event.target.dataset.index;
        event.stopPropagation();
        const index = parseInt(event.currentTarget.dataset.index);
        if (this.equipmentList.length > 1) {
            this.equipmentList.splice(index, 1);
        } else {
            // First section cannot be deleted, only empty fields
            this.equipmentList[0] = {
                id: Date.now() + Math.random(), serialNumber: '', manufacturer: '', catModel: '', catYear: '', 
                insuredValue: '', deductible: '', equipmentType: '', 
                description: '', isCat: false, showOtherType: false, freeManufacturer: '',
                catFreeModel: '', catEquipmentType: '', catEquipmentDescription: '',
                model: '', year: '', errorClass: '', hasTrailer: false, hasAttachment: false, hasCatCustomDescError: false,
                hasSNError: false, hasCustomDescError: false, trailers: [], attachments: []
            };
        }
        if (this.equipmentList.length === 1) {
            this.equipmentList[0].isCollapsed = false;
        }
        this.updateOmniScript();
    }

    toggleSection(event) {
        const index = event.currentTarget.dataset.index;
        // Expand section
        this.equipmentList[index].isCollapsed = !this.equipmentList[index].isCollapsed;
    }

    createTrailer() {
        return { id: Date.now() + Math.random(), trailerManufacturer: '', trailerVin: '', trailerInsuredValue: '', trailerDeductible: '500', isCollapsed: false };
    }

    createAttachment() {
        return { id: Date.now() + Math.random(), attachManufacturer: '', attachOtherManufacturer: '', attachType: '', attachDescription: '', attachInsuredValue: '', attachDeductible: '500', showAttManufacturerDropdown: false, showAttOtherManufacturer: false, showAttDescription: false, isCollapsed: false };
    }

    addTrailer(event) {
        const index = event.currentTarget.dataset.index;
        const eq = this.equipmentList[index];
        eq.trailers = eq.trailers.map(t => ({ ...t, isCollapsed: true }));
        eq.trailers.push(this.createTrailer());
        this.updateOmniScript();
    }

    addAttachment(event) {
        const index = event.currentTarget.dataset.index;
        const eq = this.equipmentList[index];
        eq.attachments = eq.attachments.map(a => ({ ...a, isCollapsed: true }));
        eq.attachments.push(this.createAttachment());
        this.updateOmniScript();
    }

    handleChildInput(event) {
        const { index, childindex, type } = event.target.dataset;
        const field = event.target.name;
        const isCheckbox = event.target.type === 'checkbox' || event.target.type === 'checkbox-button';
        const value = isCheckbox ? event.target.checked : event.target.value;
        //const value = event.target.value;
        const list = type === 'trailer' ? this.equipmentList[index].trailers : this.equipmentList[index].attachments;
        const item = list[childindex];
        if (!isCheckbox) item[field] = value;

        if (type === 'attachment') {
            if (field === 'attachManufacturer') {
                item.showAttOtherManufacturer = (value === 'Other');
                //if (value !== 'Other') item.attachOtherManufacturer = ''; //This was reported as unwanted behavior: bug 97832
            }
            if (field === 'attachType') {
                item.showAttDescription = (value === 'Other');
                //if (value !== 'Other') item.attachDescription = ''; //This was reported as unwanted behavior: bug 97832
            }

            if (isCheckbox && value === true) {
                if (field === 'hasAttOtherManufacturer') {
                    item.showAttOtherManufacturer = true;
                    item.attachManufacturer = 'Other';
                }
                if (field === 'hasAttDescription') {
                    item.showAttDescription = true;
                    item.attachType = 'Other';
                }
            }

            if (isCheckbox && value === false) {
                if (field === 'hasAttOtherManufacturer') {
                    item.showAttOtherManufacturer = false;
                    item.attachManufacturer = '';
                }
                if (field === 'hasAttDescription') {
                    item.showAttDescription = false;
                    item.attachType = '';
                }
            }
        }

        this.updateOmniScript();
    }

    toggleChild(event) {
        const { index, childindex, type } = event.currentTarget.dataset;
        const list = type === 'trailer' ? this.equipmentList[index].trailers : this.equipmentList[index].attachments;
        list[childindex].isCollapsed = !list[childindex].isCollapsed;
    }

    deleteChild(event) {
        event.stopPropagation();
        const { index, childindex, type } = event.currentTarget.dataset;
        if (type === 'trailer') {
            this.equipmentList[index].trailers.splice(childindex, 1);
        } else {
            this.equipmentList[index].attachments.splice(childindex, 1);
        }
        this.updateOmniScript();
    }

    updateOmniScript() {
        //field validations
        const isValid = this.validateFields();
        /*if (isValid) {
            this.omniValidate();
        }*/

        //if you want to transform relevant data to send (UI neeeds all tech fields to work properly)
        /*const cleanEquipmentList = this.equipmentList.map(eq => {
            return {
                manufacturer: eq.manufacturer,
                model: eq.model,
                year: eq.year,
                insuredValue: eq.insuredValue,
                deductible: eq.deductible,
                catFreeModel: eq.catFreeModel,
                equipmentType: eq.equipmentType,
                description: eq.description,
                freeManufacturer: eq.freeManufacturer,
                catModel: eq.catModel,
                catFreeModel: eq.catFreeModel,
                catYear: eq.catYear,
                catEquipmentType: eq.catEquipmentType,
                catEquipmentDescription: eq.catEquipmentDescription,
                ...rest of the fields
            };
        });*/

        // Send json data to OS
        this.omniApplyCallResp({ 
            'EquipmentData': this.equipmentList,
            //'EquipmentData': cleanEquipmentList,
            'isLwcValid': isValid 
        });
    }

    validateFields() {
        // return true based on section validations
        return this.equipmentList.every(eq => {

            if (!eq.manufacturer || eq.manufacturer === '' || eq.manufacturer == undefined) return false;
            

            const catBasicFields = (eq.catModel && eq.catModel !== '') && (eq.catYear && eq.catYear !== '');
            const catConditionalFields = (eq.catFreeModel && eq.catFreeModel !== '') && (eq.catEquipmentType && eq.catEquipmentType !== '');
            const OtherBasicFields = (eq.model && eq.model !== '') && (eq.year && eq.year !== '') && (eq.equipmentType && eq.equipmentType !== '');
            const insBasicFields = (eq.insuredValue && eq.insuredValue !== '' && eq.insuredValue !== undefined) && (eq.deductible && eq.deductible !== '' && eq.deductible !== undefined);

            if (eq.manufacturer === 'Cat') {
                if (!catBasicFields) return false;
                if (eq.serialNumber && eq.serialNumber !== '' && eq.serialNumber.length !== 8) return false;
                if (eq.catModel === 'Other' && !catConditionalFields) return false;
                if (eq.catEquipmentType === 'Other' && (!eq.catEquipmentDescription || eq.catEquipmentDescription == '')) return false;
                if (eq.catEquipmentType === 'Other' && this.eqKeywords.some(word => eq.catEquipmentDescription.toLowerCase().includes(word))) return false;
            } else {
                if (!OtherBasicFields) return false;
                if (eq.manufacturer === 'Other' && (!eq.freeManufacturer || eq.freeManufacturer == '')) return false;
                if (eq.equipmentType === 'Other' && (!eq.description || eq.description == '')) return false;
                if (eq.equipmentType === 'Other' && this.eqKeywords.some(word => eq.description.toLowerCase().includes(word))) return false;
            }
            if (!insBasicFields) return false;

            if (eq.hasTrailer) {
                const areTrailersValid = eq.trailers.every(t => {
                    const baseFields = t.trailerManufacturer && t.trailerManufacturer !== '' &&  t.trailerInsuredValue && t.trailerInsuredValue !== '' && t.trailerDeductible && t.trailerDeductible !== '';
                    let isVinValid = true;
                    if (t.trailerVin && t.trailerVin !== '') {
                        isVinValid = t.trailerVin.length === 17;
                    }
                    return baseFields && isVinValid;
                });
                if (!areTrailersValid) return false;
            }

            if (eq.hasAttachment) {
                const areAttachmentsValid = eq.attachments.every(a => {
                    const basefields = a.attachManufacturer && a.attachManufacturer !== '' && a.attachType && a.attachType !== '' && a.attachInsuredValue && a.attachInsuredValue !== '' && a.attachDeductible && a.attachDeductible !== '';
                    const condManufacturer = a.attachManufacturer === 'Other' ? !!a.attachOtherManufacturer : true;
                    const condDescription = a.attachType === 'Other' ? !!a.attachDescription : true;
                    return basefields && condManufacturer && condDescription;
                });
                if (!areAttachmentsValid) return false;
            }

            return true;
        }); 
    }

    // Other imp options: Send the data to the OmniScript if adding a send button and move to next step if want to handle next from LWC
    /*
    handleSend() {
        // 'EquipmentsAdded' will be JSON node in OmniScript
        this.omniUpdateDataJson({
            'EquipmentsAdded': this.items
        });
        
        // Optional: Move forward to next step
        // this.omniNextStep();
    }*/
}