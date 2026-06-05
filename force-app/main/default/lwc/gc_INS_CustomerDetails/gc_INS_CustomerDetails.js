import { LightningElement, wire, api, track } from "lwc";
import { getObjectInfo, getPicklistValues } from "lightning/uiObjectInfoApi";
import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import gC_Ins_Css from "@salesforce/resourceUrl/GC_INS_CSS";
import getUserInfo from "@salesforce/apex/GC_INS_CreateProspects.getUserInfo";
import initProspect from "@salesforce/apex/GC_INS_CreateProspects.initProspect";
import getCustomerAccounts from "@salesforce/apex/GC_INS_CreateProspects.retrieveRelatedAccounts";
import searchByDealerName from "@salesforce/apex/GC_INS_CustomerDetailsController.searchByDealerName";
import getCustomerSearchResults from "@salesforce/apex/GC_INS_CustomerDetailsController.getCustomerSearchResults";
import getCustomerDetails from "@salesforce/apex/GC_INS_CustomerDetailsController.getCustomerDetails";
import getContacts from "@salesforce/apex/GC_INS_CustomerDetailsController.getContacts";

import REQUEST_OBJECT from "@salesforce/schema/Request__c";
import BUSINESS_TYPE_FIELD from "@salesforce/schema/Request__c.Business_Type__c";
import BUSINESS_INDUSTRY_FIELD from "@salesforce/schema/Request__c.Primary_Operations__c";
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";

//label imports
import businessInd from "@salesforce/label/c.GC_INS_BusinessIndustry";
import busStartYr from "@salesforce/label/c.GC_INS_BusinessStartYear";
import contactEmail from "@salesforce/label/c.GC_INS_ContactEmail";
import contactFirstName from "@salesforce/label/c.GC_INS_ContactFirstName";
import contactLastName from "@salesforce/label/c.GC_INS_ContactLastName";
import contactPhone from "@salesforce/label/c.GC_INS_ContactPhone";
import customerInformation from "@salesforce/label/c.GC_INS_CustomerInformation";
import dealerName from "@salesforce/label/c.GC_INS_DealerName";
import doingBusiAs from "@salesforce/label/c.GC_INS_DoingBusinessAs";
import frequentDealer from "@salesforce/label/c.GC_INS_FrequentDealer";
import getStartedCust from "@salesforce/label/c.GC_INS_GetStartedCustomer";
import getStartedDealer from "@salesforce/label/c.GC_INS_GetStartedDealer";
import onlyNumbers from "@salesforce/label/c.GC_INS_OnlyNumbers";
import indDesc from "@salesforce/label/c.GC_INS_OtherIndustryDescription";
import holderName from "@salesforce/label/c.GC_INS_PolicyholderName";
import holderType from "@salesforce/label/c.GC_INS_PolicyholderType";
import requiredFields from "@salesforce/label/c.GC_INS_RequiredFields";
import workedWithDealer from "@salesforce/label/c.GC_INS_WorkedWithDealer";
import workedWithCustomer from "@salesforce/label/c.GC_INS_WorkedWithCustomer";
import customerInfoExplanation from "@salesforce/label/c.GC_Ins_CustomerInfoExplanation";
import GC_INS_YES from "@salesforce/label/c.GC_Ins_Yes";
import GC_INS_NO from "@salesforce/label/c.GC_Ins_No";
import selectNamedInsured from "@salesforce/label/c.GC_INS_SelectNamedInsured";

export default class Gc_INS_CustomerDetails extends LightningElement {
    requestRecordTypeId;
    isInternalUser = false;
    isDealerUser = false;
    isCustomer = false;
    showIndDesc = false;
    showDetailsFields = false;
    isCountryCodeDisabled = false;
    isPhoneNumberDisabled = false;
    isPhoneRequired = true;
    disableUserPhone = true;
    isBusTypeReadOnly = false;
    isDBAReadOnly = false;
    hasRendered = false;
    createNewProspect = false;
    firstLoad = true;
    hasDealer;
    dealerRendered = false;
    hasCustomer;
    workedWithDealerSelection = "No";
    isFormComplete = false;
    suggestionFieldClasses = "addressInfo required-data";
    phoneFieldClasses = "addressInfo required-data";
    pageLoad= true;
    customerSelected = false;
    dealerSearchData = [];
    customerSearchData = [];
    customerRelatedAccounts = [];
    customerAccountMap = {};
    @track contactPicklistValues = [];
    @track contactMap = {};
    selectedContactOption;
    selectedAccountOption;
    hasContacts = false;
    showContacts = false;
    contactSelected = false;
    customerDetailFields = {
        policyholderType: "",
        policyholderName: "",
        doingBusinessAs: "",
        firstName: "",
        lastName: "",
        email: "",
        industry: "",
        indDescription: "",
        businessStartYr: "",
        phone: "",
        selectedDealer: ""
    };
    setCustomerSuggestionField = false;
    setDealerSuggestionField = false;

    @api selectedDealer;
    @api selectedDealerName;
    @api accountId;
    @api policyholderType;
    @api policyholderName;
    @api doingBusinessAs;
    @api contactId;
    @api firstName;
    @api lastName;
    @api email;
    @api industry;
    @api indDescription;
    @api businessStartYr;
    currentYear = new Date().getFullYear();
    @api phone = "";
    userId;
    insuranceProspectAccs = [];
    showAddressChangeLink = false;

    //labels
    label = {
        businessInd,
        busStartYr,
        contactEmail,
        contactFirstName,
        contactLastName,
        contactPhone,
        customerInformation,
        dealerName,
        doingBusiAs,
        frequentDealer,
        getStartedCust,
        getStartedDealer,
        onlyNumbers,
        indDesc,
        holderName,
        holderType,
        requiredFields,
        workedWithDealer,
        workedWithCustomer,
        customerInfoExplanation,
        selectNamedInsured
    };

    //picklist options
    dealerDecOptions = [
        { label: GC_INS_YES, value: "Yes" },
        { label: GC_INS_NO, value: "No" }
    ];
    policyholderTypeOptions;
    businessTypeOptions;

    @wire(getObjectInfo, { objectApiName: REQUEST_OBJECT })
    getRequestRecId({ error, data }) {
        if (data) {
            this.requestRecordTypeId = data.defaultRecordTypeId;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.accountRecordTypeId = undefined;
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: "$requestRecordTypeId",
        fieldApiName: BUSINESS_TYPE_FIELD
    })
    getPolicyholderTypeOptions({ error, data }) {
        if (data) {
            this.policyholderTypeOptions = data.values;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.policyholderTypeOptions = undefined;
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: "$requestRecordTypeId",
        fieldApiName: BUSINESS_INDUSTRY_FIELD
    })
    getBusinessTypeOptions({ error, data }) {
        if (data) {
            this.businessTypeOptions = data.values;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.businessTypeOptions = undefined;
        }
    }

    connectedCallback() {
        loadStyle(this, gC_Ins_Css + "/CustomerForm.css");

        getUserInfo()
            .then((result) => {
                this.isCustomer = result.isCustomer;
                //New Flag for internal anmd dealer User 
                this.isInternalUser = result.isInternalUser;
                this.isDealerUser = result.isDealer;
                if(!this.userId) {
                    this.userId = result.currUserInfo.ContactId;
                }
                if (this.isCustomer) {
                    this.suggestionFieldClasses = this.suggestionFieldClasses + " slds-m-bottom_none";
                    this.handleGetAccounts(result.currUserInfo.ContactId);
                } else {
                    this.suggestionFieldClasses = this.suggestionFieldClasses + " left-col";
                }
                
                if ((this.isCustomer || this.isInternalUser) && this.selectedDealer) {
                    this.workedWithDealerSelection = "Yes";
                    this.hasDealer = true;
                }
            })
            .catch((error) => {
                if (error) {
                    // console.log("Error:" + error.message);
                }
            });
        this.hasCustomer = true;
    }

    renderedCallback() {
        if (!this.isCustomer && this.getValue(this.accountId) != "") {
            this.workedWithCustomerSelection = "Yes";
            this.setCustomerSuggestionField = true;
            this.hasCustomer = true;
            this.showDetailsFields = true;
            this.handleCustomerRendered();
            if(this.firstLoad) {
                this.populateContacts(this.accountId);
                
                if(this.getValue(this.doingBusinessAs) != "" && this.getValue(this.accountId) != ""){
                    this.isDBAReadOnly = true;
                }
                if(this.getValue(this.policyholderType) != "" && this.getValue(this.accountId) != ""){
                    this.isBusTypeReadOnly = true;
                }
            }
        }
        if ((this.isCustomer  || this.isInternalUser ) ) {
            if(this.getValue(this.selectedDealer) != "" && !this.dealerRendered) {
                this.setDealerSuggestionField = true;
                this.workedWithDealerSelection = "Yes";
                this.dealerRendered = true;
                this.handleDealerRendered();
            }
            if(this.accountId && this.customerAccountMap.hasOwnProperty(this.accountId) && !this.hasRendered) {
                const account = this.customerAccountMap[this.accountId];
                if (account) {
                    this.policyholderType = account.Business_Type__c;
                    this.policyholderName = account.Name;
                    this.doingBusinessAs = account.Cust_DBA__c;
                    this.selectedAccountOption = account.Id;
                }
                this.customerSelected = true;
                this.populateContacts(this.accountId);
                if(this.getValue(this.doingBusinessAs) != "" && this.getValue(this.accountId) != ""){
                    this.isDBAReadOnly = true;
                }
                if(this.getValue(this.policyholderType) != "" && this.getValue(this.accountId) != ""){
                    this.isBusTypeReadOnly = true;
                }
                this.hasRendered = true;
            } else if(this.firstLoad && this.getValue(this.accountId) == "") {
                this.createNewProspect = true;
                this.hasRendered = true;
            }
        }

        if(this.getValue(this.doingBusinessAs) != "" && this.getValue(this.accountId) != "" && this.firstLoad){
            this.isDBAReadOnly = true;
        }
        if(this.getValue(this.policyholderType) != "" && this.getValue(this.accountId) != "" && this.firstLoad){
            this.isBusTypeReadOnly = true;
        }
        this.firstLoad = false;
        this.updateStatus("all");
    }

    //method to grab all related accounts for a customer user and add them to a picklist
    handleGetAccounts(contId) {
        this.customerRelatedAccounts = [];
        getCustomerAccounts({ contId: contId })
        .then((accResults) => {
            let accounts = [];
            let map = {};
            if(accResults.length > 0) {
                accResults.forEach((account) => {
                    if(this.getValue(account.Cust_DBA__c) != "") {
                        accounts.push({
                            label:
                                account.Name +
                                " DBA " +
                                account.Cust_DBA__c,
                            value: account.Id
                        });
                    } else {
                        accounts.push({
                            label:
                                account.Name,
                            value: account.Id
                        });
                    }
                    map[account.Id] = account
                });
            } else {
                this.initInsuranceProspect();
            }
            accounts.push({
                label: "CREATE NEW NAMED INSURED",
                value: "new"
            });
            this.customerRelatedAccounts = accounts;
            this.customerAccountMap = map;
        })
        .catch((error) => {
            if (error) {
                // console.log("Error:" + error.message);
            }
        });
    }

    //create an initial insurance prospect if the user doesn't have one
    initInsuranceProspect() {
        initProspect()
        .then(result => {
            this.handleGetAccounts(this.userId); //repopulate the account selection picklist
        })
        .catch((error) => {
            if (error) {
                // console.log("Error:" + error.message);
            }
        });
    }

    //handle when a customer selects an option from the Named Insured picklist
    handleCustomerAccSelection(event) {
        this.hasRendered = false;
        let id = event.target.value
        let address = {}
        if (id && this.getValue(id) != "new" && this.customerAccountMap.hasOwnProperty(id)) {
            this.showAddressChangeLink = true;
            this.dispatchEvent(new CustomEvent('insuranceaccountselected', {detail : this.showAddressChangeLink}));
            const account = this.customerAccountMap[id];
            if (account) {
                this.accountId = account.Id;
                this.selectedAccountOption = account.Id;
                address = {
                    accountId: this.accountId,
                    dealerId: this.selectedDealer,
                    dealerName: this.selectedDealerName,
                    policyholderName: this.policyholderName,
                    paStAddr: account.Account_Ship_To_Address1__c, 
                    paCity: account.Account_Ship_To_City__c, 
                    paCountry: account.Account_Ship_To_Country__c, 
                    paState: account.Account_Ship_To_State_Province__c,
                    paZipcode: account.Account_Ship_To_Zip_Postal_Code__c, 
                    baStAddr: account.Account_AR_Address__c, 
                    baCity: account.Account_AR_City__c, 
                    baState: account.Account_AR_State__c, 
                    baZipcode: account.Account_AR_Zip__c, 
                    baCountry: account.Account_AR_Country__c,
                    new: false
                }
                this.updateAddressDetails(address);
                this.policyholderType = account.Business_Type__c;
                this.policyholderName = account.Name;
                this.doingBusinessAs = account.Cust_DBA__c;
                this.customerSelected = true;
                this.showDetailsFields = true;

                if(this.getValue(this.doingBusinessAs) != ""){
                    this.isDBAReadOnly = true;
                }
                if(this.getValue(this.policyholderType) != ""){
                    this.isBusTypeReadOnly = true;
                }  
            }
        } else {
            if(this.getValue(this.accountId) != "") {
                this.clearForm();
            }

            this.isDBAReadOnly = false;
            this.isBusTypeReadOnly = false;
            this.createNewProspect = true;
            this.accountId = null;
            this.selectedAccountOption = "new";
            this.policyholderName = "";
            this.policyholderType = null
            this.doingBusinessAs = "";
            this.showDetailsFields = true;
        }
        this.showDetailsFields = true;
        this.populateContacts(this.accountId);
        this.updateStatus("all");
    }

    //method to populate the contact dropdown after an account has been selected
    populateContacts(accId) {
        let contacts = [];
        let map = {};
        if(this.getValue(accId) != "") {
            var details = {accId: accId};
            const req = btoa(JSON.stringify(details));
            getsignedEncryption({token: req})
            .then((result) => {
                this.encryptedData = result; // Store the result in a variable
                getContacts({ token : this.encryptedData })
                //getContacts({ accountId: accId, timestamp: new Date().getMilliseconds() })
                .then((result) => {
                    if (result && result.length && accId != null && accId != "") {
                    result.forEach((contact) => {
                        let contPhone = contact.MobilePhone
                        ? contact.MobilePhone
                        : contact.Phone;
                        contacts.push({
                        label:
                            contact.FirstName +
                            " " +
                            contact.LastName +
                            "\xa0\xa0\xa0\xa0\xa0\xa0\xa0" +
                            this.getValue(contact.Email) +
                            "\xa0\xa0\xa0\xa0\xa0\xa0\xa0" +
                            this.getValue(contPhone),
                        value: contact.Id
                        });
                        map[contact.Id] = contact;
                    });
                    contacts.push({
                        label: "CREATE NEW CONTACT",
                        value: "new"
                    });
                    this.contactPicklistValues = contacts;
                    this.contactMap = map;
                    this.hasContacts = true;
                    if (this.contactId) {
                        this.handleContactSelect({ target: { value: this.contactId } });
                        this.contactSelected = true;
                    }
                } else { // if there's no contacts on the account, add the create new option
                    contacts.push({
                        label: "CREATE NEW CONTACT",
                        value: "new"
                    });
                    this.contactPicklistValues = contacts;
                    this.hasContacts = true;
                }
            })
            .catch((error) => {
                this.showMessage('Error', error.message, 'error');
            })
            .finally(()=>{
                this.showContacts = true;
            })
            })
            .catch((error) => {
                 
            });
        } else {
            contacts.push({
                label: "CREATE NEW CONTACT",
                value: "new"
            });
            this.contactPicklistValues = contacts;
            this.hasContacts = true;
            this.showContacts = true;
            this.showDetailsFields = true;
        }
    }

    //handle when a contact is selected from the picklist
    handleContactSelect(event) {
        let id = event.target.value;
        if (id && this.contactMap.hasOwnProperty(id)) {
            const selectedContact = this.contactMap[id];
            // populate the first name, last name, email, and mobile fields with the values from the contact record
            if (selectedContact) {
                this.contactId = selectedContact.Id;
                this.selectedContactOption = selectedContact.Id;
                this.firstName = selectedContact.FirstName;
                this.lastName = selectedContact.LastName;
                let selectedPhone = this.getValue(selectedContact.MobilePhone) != "" ? this.getValue(selectedContact.MobilePhone) : this.getValue(selectedContact.Phone);
                if(selectedPhone.startsWith('+')) {
                    this.phone = selectedPhone.slice(1);
                } else {
                    this.phone = selectedPhone;
                }
                this.email = selectedContact.Email;
            }
        } else {
            this.contactId = null;
            this.selectedContactOption = "new";
            this.firstName = "";
            this.lastName = "";
            this.phone = "";
            this.mobile = "";
            this.email = "";
        }
        this.contactSelected = true;
    }

    handleInput(event) {
        const value = event.target.value;
        const fieldName = event.target.name;
        this[fieldName] = value;
        if (fieldName == "industry") {
            if (value == "Other") {
                this.showIndDesc = true;
            } else {
                this.showIndDesc = false;
            }
        }
        this.updateStatus(event);
    }

    //handles displaying the phone number after the phone component formats and validates it
    getPhoneFlag(event) {
        if (event.detail.phoneFlagValue) {
            let mobileCode = event.detail.mobileCode;
            let mobileNumber = event.detail.mobileNumber;
            if (mobileNumber != "" && mobileNumber != null) {
                if (
                    mobileCode &&
                    !mobileNumber.startsWith("+") &&
                    !mobileNumber.startsWith(mobileCode)
                ) {
                    mobileNumber = "+" + mobileCode + " " + mobileNumber;
                } else if (mobileCode && !mobileNumber.startsWith("+")) {
                    mobileNumber = "+" + mobileNumber;
                }
            }
            this.phone = mobileNumber;
        } else {
            this.phone = "";
        }
        this.updateStatus(event);
    }

    handleDealerDecision(event) {
        this.workedWithDealerSelection = event.detail.value;
        this.hasDealer = event.detail.value == "Yes" ? true : false;
        this.updateStatus(event);
    }

    // clears data when a dealer/interal user switches from an existing customer to a new one or vice versa
    handleCustomerDecision(event) {
        let resetForm = this.getValue(this.workedWithCustomerSelection) != "" ? true : false;
        this.workedWithCustomerSelection = event.detail.value;
        this.hasCustomer = event.detail.value == "Yes" ? true : false;
        this.customerSearchData = [];
        this.accountId = null;
        this.policyholderName = null;
        this.doingBusinessAs = null;
        this.policyholderType = null;
        this.isDBAReadOnly = false;
        this.isBusTypeReadOnly = false;
        this.showDetailsFields = true;
        if(resetForm) {
            this.clearForm();
        }
        this.updateStatus("all");
        if(event.detail.value == "No") {
            this.populateContacts(this.accountId);
        }
    }

    //display results when a customer searches for a dealer
    handleDealerSearch(event) {
        this.dealerSearchData = [];
        let searchString = event.detail.searchString;
        let instance = this;
        let suggestions = [];

        searchByDealerName({ searchString: searchString })
            .then((result) => {
                if (result && result.length) {
                    result.forEach(function (suggestion) {
                        let sugg = {};
                        sugg.Id = suggestion.Id;
                        sugg.Name = suggestion.Name;
                        let code = instance.getValue(suggestion.Dealer_Code_del__c);
                        if (code) {
                            sugg.Name += ", " + code;
                        }
                        sugg.Lines = [];
                        sugg.Lines.push(sugg.Name);
                        let city = instance.getValue(suggestion.BillingCity);
                        let state = instance.getValue(suggestion.BillingState);
                        let postal = instance.getValue(suggestion.BillingPostalCode);
                        let phone = instance.getValue(suggestion.Phone);
                        let line = city + ", " + state + " " + postal + " " + phone;
                        line = line.trim();
                        while (/^,/.test(line)) {
                            line = line.replace(/^,/, "").trim();
                        }
                        while (/,$/.test(line)) {
                            line = line.replace(/,$/, "").trim();
                        }
                        if (line !== "") {
                            sugg.Lines.push(line);
                        }
                        suggestions.push(sugg);
                    });
                    this.dealerSearchData = suggestions;
                }
            })
            .catch((error) => { 
                //console.log(error.message);
            });
    }

    //render the selected dealer when a customer reloads the page
    handleDealerRendered() {
        if (this.setDealerSuggestionField) {
            const instance = this;
            if (this.getValue(this.selectedDealer) != "") {
                this.template.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
                .forEach((child) => {
                        if (child.dataset.context === "selectedDealer" && this.getValue(this.selectedDealer) != "" && this.getValue(this.selectedDealerName) != "") {
                            const evt = {
                                detail: {
                                    value: this.selectedDealerName,
                                    locked: false
                                }
                            };
                            child.setValue(evt);
                            instance.setDealerSuggestionField = false;
                        }
                    });
            }
        }
    }

    //display results when a deal/internal user searches for a customer
    handleCustomerSearch(event) {
        this.customerSearchData = [];
        let searchString = event.detail.searchString;
        let instance = this;
        let suggestions = [];
        let insuranceProspectAccs = [];
        getCustomerSearchResults({ searchString: searchString })
            .then((result) => {
                if (result && result.length > 0) {
                    result.forEach(function (suggestion) {
                        let sugg = {};
                        sugg.Id = suggestion.Id;
                        sugg.Name = suggestion.Name;
                        sugg.Lines = [];
                        if (suggestion.RecordType.DeveloperName == "Insurance_Prospect") {
                            sugg.Lines.push(suggestion.Name + " - Insurance");
                            sugg.accountType = "insurance";
                            insuranceProspectAccs.push(suggestion.Id);
                        } else {
                            sugg.Lines.push(suggestion.Name + " - CFSC");
                            sugg.accountType = "unison";
                        }
                        sugg.source = suggestion.SOURCE__c;
                        let street1 = instance.getValue(
                            suggestion.Account_Ship_To_Address1__c
                        );
                        let street2 = instance.getValue(
                            suggestion.Account_Ship_To_Address2__c
                        );
                        let city = instance.getValue(suggestion.Account_Ship_To_City__c);
                        let state = instance.getValue(
                            suggestion.Account_Ship_To_State_Province__c
                        );
                        let postal = instance.getValue(
                            suggestion.Account_Ship_To_Zip_Postal_Code__c
                        );
                        let phone = instance.getValue(suggestion.Phone);

                        let line =
                            street1 +
                            ", " +
                            street2 +
                            ", " +
                            city +
                            ", " +
                            state +
                            " " +
                            postal +
                            " " +
                            phone;
                        line = line
                            .trim()
                            .replace(/^,/, "")
                            .replace(/,( )?,/, ", ");
                        if (line !== "") {
                            sugg.Lines.push(line);
                        }
                        sugg.addressLine =
                            street1 +
                            "**" +
                            street2 +
                            "**" +
                            city +
                            "**" +
                            state +
                            "**" +
                            postal;
                        suggestions.push(sugg);
                    });
                    this.customerSearchData = suggestions;
                    this.insuranceProspectAccs = insuranceProspectAccs;
                }
            })
            .catch((error) => {
                // console.log("Error: ");
                // console.log(error);
            });
    }

    //handle rendering the named insured when a dealer/internal user reloads the page
    handleCustomerRendered() {
        if (this.setCustomerSuggestionField) {
            const instance = this;
            if (this.accountId) {
                this.suggestionFieldClasses = "";
                this.template
                    .querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
                    .forEach((child) => {
                        if (
                            child.dataset.context === "customer" &&
                            this.accountId &&
                            this.policyholderName
                        ) {
                            const evt = {
                                detail: {
                                    value: this.policyholderName,
                                    locked: false
                                }
                            };
                            child.setValue(evt);
                            instance.setCustomerSuggestionField = false;
                        }
                    });
            }
        }
        this.showDetailsFields = true;
        this.updateStatus('all');
    }

    //handle when a dealer or internal user selects an account from the suggestion field
    handleCustomerSuggestion(event) {
        this.accountId = event.detail.recordId;
        this.policyholderName = event.detail.fieldValue;
        this.showAddressChangeLink = this.insuranceProspectAccs.includes(this.accountId) ? true : false;
        this.dispatchEvent(new CustomEvent('insuranceaccountselected', {detail : this.showAddressChangeLink}));
        getCustomerDetails({ custId: this.accountId })
            .then((result) => {
                this.policyholderType = result.Business_Type__c;
                this.doingBusinessAs = result.Cust_DBA__c;
                if(this.getValue(this.doingBusinessAs) != ""){
                    this.isDBAReadOnly = true;
                }
                if(this.getValue(this.policyholderType) != ""){
                    this.isBusTypeReadOnly = true;
                }
                let country = this.getValue(result.Account_Ship_To_Country__c) != "" ? result.Account_Ship_To_Country__c : "US";
                let billingCountry = this.getValue(result.Account_AR_Country__c) != "" ? result.Account_AR_Country__c : "US";

                let address = {
                    accountId: this.accountId,
                    policyholderName: event.detail.fieldValue,
                    paStAddr: result.Account_Ship_To_Address1__c, 
                    paCity: result.Account_Ship_To_City__c, 
                    paCountry: country, 
                    paState: result.Account_Ship_To_State_Province__c,
                    paZipcode: result.Account_Ship_To_Zip_Postal_Code__c,
                    baStAddr: result.Account_AR_Address__c,
                    baCity: result.Account_AR_City__c, 
                    baState: result.Account_AR_State__c, 
                    baZipcode: result.Account_AR_Zip__c, 
                    baCountry: billingCountry,
                    new: false
                }
                if(result.RecordType.Name == 'Unison Customer Account Type' && result.SOURCE__c == 'US_CFSC_OU') {
                    address.baStAddr = "";
                    address.baCity = "";
                    address.baState = "";
                    address.baZipcode = "";
                    address.baCountry =  billingCountry;
                }
                this.updateAddressDetails(address);
                this.populateContacts(this.accountId);
                this.updateStatus("all");
            })
            .catch((error) => {
               // console.log(error);
            });
        this.updateStatus(event);
    }

    handleCustomerClear(event) {
        this.accountId = null;
        this.isDBAReadOnly = false;
        this.isBusTypeReadOnly = false;
        this.createNewProspect = true;
        this.policyholderName = "";
        this.policyholderType = null
        this.doingBusinessAs = "";
        this.clearForm();
        this.updateStatus("all");
    }

    handleDealerSuggestion(event) {
        this.selectedDealer = event.detail.recordId;
        this.selectedDealerName = event.detail.fieldValue;
        this.updateStatus(event);
    }

    handleDealerClear(event) {
        this.selectedDealer = null;
        this.selectedDealerName = null;
        this.updateStatus(event);
    }

    updateAddressDetails(addresses) {
        //emit address details to update the address component
        const addressDetails = new CustomEvent("accountselected", {
            detail: {
              addressDetail: addresses,
            }
        });
        this.dispatchEvent(addressDetails);
    }

    clearForm() {
        this.contactPicklistValues = [];
        this.contactMap = {};
        this.showContacts = false;
        this.customerSelected = false;
        this.isDBAReadOnly = false;
        this.isBusTypeReadOnly = false;
        this.industry = null;
        this.businessStartYr = "";
        this.firstName = "";
        this.lastName = "";
        this.contactId = ""
        this.phone = "";
        this.email = "";
        this.updateStatus("all");
        let addresses = {
            accountId: "",
            policyholdername: "",
            paStAddr: "", 
            paCity: "", 
            paCountry: "US", 
            paState: "",
            paZipcode: "", 
            baStAddr: "", 
            baCity: "", 
            baState: "", 
            baZipcode: "", 
            baCountry: "US",
            new: false
        }

        //emit address details to update the address component
        const addressDetails = new CustomEvent("accountselected", {
            detail: {
              addressDetail: addresses,
            }
        });
        this.dispatchEvent(addressDetails);
    }

    handleDetailUpdate() {
        let accountDetails = {
            policyholderType: this.policyholderType,
            accountName: this.policyholderName,
            doingBusAs: this.doingBusinessAs,
            accountId: this.accountId
        };
        let contactDetails = {
            phone: this.phone,
            contactId: this.contactId,
            firstName: this.firstName,
            lastName: this.lastName,
            email: this.email
        };
        const changeEvent = new CustomEvent("custinfoupdate", {
            detail: { 
                isFormComplete: this.isFormComplete,
                dealerId: this.selectedDealer,
                dealerName: this.selectedDealerName,
                industryDescription: this.indDescription,
                businessStartYr: this.businessStartYr,
                primaryOperations: this.industry,
                accountDetails: accountDetails,
                contactDetails: contactDetails
            }
        });
        this.dispatchEvent(changeEvent);
    }

    updateStatus(event) {
        // validate all fields are entered
        let ignoreDescription = true;
        this.isFormComplete = true;
        for (const key in this.customerDetailFields) {
            const value = this[key];
            if (key == "industry" && value == "Other") {
                ignoreDescription == false;
            }
            if (key == "businessStartYr" && (value > this.currentYear || value < 0)) {
                let yrElement = this.template.querySelector(".year-entry");
                if(yrElement){
                    yrElement.setCustomValidity("Invalid year entered.");
                    this.isFormComplete = false;
                    yrElement.reportValidity();
                }
            } else if (
                key == "businessStartYr" &&
                value != null &&
                value != "" &&
                value != "undefined"
            ) {
                let yrElement = this.template.querySelector(".year-entry");
                if(yrElement){
                    yrElement.setCustomValidity("");
                    yrElement.reportValidity();
                }
            }
            if (
                (value == null || value == "" || value == "undefined") &&
                key != "doingBusinessAs"
            ) {
                if (key == "indDescription" && !ignoreDescription) {
                    this.isFormComplete = false;
                } else if (key == "indDescription" && ignoreDescription) {
                    this.isFormComplete = this.isFormComplete;
                } else if (key == "selectedDealer") {
                    if (this.isCustomer && this.hasDealer) {
                        this.isFormComplete = false;
                    } else {
                        this.isFormComplete = this.isFormComplete;
                    }
                } else if (key == "policyholderName") {
                    if (!this.isCustomer && !this.hasCustomer) {
                        this.isFormComplete = false;
                    } else {
                        this.isFormComplete = this.isFormComplete;
                    }
                } else {
                    this.isFormComplete = false;
                }
            }
        }
        if(this.getValue(this.selectedContactOption) == "") {
            this.isFormComplete = false;
        }
        //update CSS on input field
        if (event == "all") {
            this.template.querySelectorAll("lightning-input").forEach((child) => {
                let inputVal = child.value;
                if (inputVal == null || inputVal == "" || inputVal == "undefined") {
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
        } else {
            if (event.target.classList.contains("suggestion-field")) {
                let inputVal = event.detail;
                // console.log(inputVal.value+'#########'+inputVal.hasOwnProperty("recordId"));
                // console.log(inputVal);
                if (
                    inputVal == null ||
                    !inputVal.hasOwnProperty("recordId") ||
                    inputVal == "undefined"
                ) {
                   
                    if (event.target.classList.contains("dealer-suggestion")) {
                        this.suggestionFieldClasses =
                            "addressInfo required-data slds-m-bottom_none";
                    } else {
                        this.suggestionFieldClasses = "addressInfo required-data";
                    }
                } else {
                    this.suggestionFieldClasses = "query-box slds-m-bottom_none";
                }
                // console.log('suggestionFieldClasses:'+this.suggestionFieldClasses);
            } else if (event.target.classList.contains("phone-field")) {
                let inputVal = event.detail.mobileNumber;
                if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                    this.phoneFieldClasses = "addressInfo required-data";
                } else {
                    this.phoneFieldClasses = "phone-entered";
                }
            } else {
                if (event.target.classList.contains("addressOptionInfo")) {
                    event.target.classList.remove("addressOptionInfo");
                    event.target.classList.remove("required-data");
                } else {
                    let inputVal = event.detail.value;
                    if (inputVal == null || inputVal == "" || inputVal == "undefined") {
                        event.target.classList.add("addressInfo");
                        if (!event.target.classList.contains("not-required-data")) {
                            event.target.classList.add("required-data");
                        }
                    } else {
                        event.target.classList.remove("addressInfo");
                        event.target.classList.remove("required-data");
                    }
                }
            }
        }
        this.handleDetailUpdate();
    }

    @api
    getRequestDetails() {
        return {
            policyholderType: this.policyholderType,
            policyholderName: this.policyholderName,
            doingBusinessAs: this.doingBusinessAs,
            firstName: this.firstName,
            lastName: this.lastName,
            email: this.email,
            industry: this.industry,
            indDescription: this.indDescription,
            businessStartYr: this.businessStartYr,
            phone: this.phone,
            selectedDealer: this.selectedDealer,
            selectedDealerName: this.selectedDealerName,
            contactId: this.contactId,
            accountId: this.accountId
        };
    }

    @api
    checkRequiedFields() {
         this.template.querySelectorAll("lightning-input").forEach((child) => {
              child.reportValidity();
         });
         this.template.querySelectorAll("lightning-combobox").forEach((child) => {
            child.reportValidity();
        });
        if(this.getValue(this.phone) == "") {
            this.template.querySelectorAll(".phone-field").forEach((child) => {
                child.reportValidity();
            });
        }
    }

    getValue(value) {
        if (typeof value === "undefined" || value === "" || value === null) {
            return "";
        }
        return value;
    }

    showMessage(titleText, messageText, variant) {
        const evt = new ShowToastEvent({
          title: titleText,
          message: messageText,
          variant: variant
        });
        this.dispatchEvent(evt);
      }
}