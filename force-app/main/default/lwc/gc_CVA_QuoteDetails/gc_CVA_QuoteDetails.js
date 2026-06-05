import { LightningElement, track, api, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getCustomerSearchResults from "@salesforce/apex/GC_CVA_CreateQuoteController.getCustomerSearchResults";
import getPrimaryEBSAddresses from "@salesforce/apex/GC_CVA_CreateQuoteController.getPrimaryEBSAddresses";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getCustomerContacts from "@salesforce/apex/GC_CVA_CreateQuoteController.getCustomerContacts";
import getCaseStatus from "@salesforce/apex/GC_CVA_CreateQuoteController.getCaseStatus";
import getSettings from "@salesforce/apex/GC_CVA_Utilities.getSettings";
import getContactTypes from "@salesforce/apex/GC_CVA_CreateQuoteController.getContactTypes";

//custom labels
import GC_CVA_Update from "@salesforce/label/c.GC_CVA_Update";
import GC_CVA_Search_Customers_By_Name from "@salesforce/label/c.GC_CVA_Search_Customers_By_Name";
import GC_CVA_Quote_Details from "@salesforce/label/c.GC_CVA_Quote_Details";
import MQA_ExpirationDate from "@salesforce/label/c.GC_CVA_Quote_Valid_Until";
import CVA_Quote_Name from "@salesforce/label/c.GC_CVA_Quote_Name";
import MQA_State from "@salesforce/label/c.GC_CVA_State";
import MQA_City from "@salesforce/label/c.GC_CVA_City";
import gc_CPC_OrderField_streetAddress from "@salesforce/label/c.GC_CVA_Street_Address";
import GP_EquipLocation from "@salesforce/label/c.GC_CVA_Equipment_Location";
import GC_OCA_Field_Label_EmailAddress from "@salesforce/label/c.GC_CVA_Email_Address";
import GC_CA_MobileNumber from "@salesforce/label/c.GC_CVA_Mobile_Number";
import gc_CPC_OrderField_lastName from "@salesforce/label/c.GC_CVA_Last_Name";
import gc_CPC_OrderField_firstName from "@salesforce/label/c.GC_CVA_First_Name";
import GC_CVA_Complete_Customer_Details from "@salesforce/label/c.GC_CVA_Complete_Customer_Details";
import GC_CVA_Customer_Information from "@salesforce/label/c.GC_CVA_Customer_Information";
import Customer_Account_Name from "@salesforce/label/c.GC_CVA_Customer_Account_Name";
import GC_CA_Zip_Postal_Code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import MQA_Select_Existing_Account from "@salesforce/label/c.GC_CVA_Select_Existing_Account";
import MQA_Create_New_Account from "@salesforce/label/c.GC_CVA_Create_New_Account";
import GC_CVA_Existing_Account_Warning from "@salesforce/label/c.GC_CVA_Existing_Account_Warning";
import GC_CVA_Customer_Tax_Rate from "@salesforce/label/c.GC_CVA_Customer_Tax_Rate";
import GC_CVA_Same_as_Ship_To_Address from "@salesforce/label/c.GC_CVA_Same_as_Ship_To_Address";
import GC_CVA_Bill_To_Address from "@salesforce/label/c.GC_CVA_Bill_To_Address";
import GC_CVA_Ship_To_Address from "@salesforce/label/c.GC_CVA_Ship_To_Address";
import GC_CVA_Verify_Cust_Authenticity from "@salesforce/label/c.GC_CVA_Verify_Cust_Authenticity";
import GC_CVA_Auth_Cust_Info from "@salesforce/label/c.GC_CVA_Auth_Cust_Info";
import GC_CVA_Address_Details from "@salesforce/label/c.GC_CVA_Address_Details";
import GC_CVA_Contact_Details from "@salesforce/label/c.GC_CVA_Contact_Details";
import GC_CVA_Contact_Details_1 from "@salesforce/label/c.GC_CVA_Contact_Details_1";
import GC_CVA_Create_New from "@salesforce/label/c.GC_CVA_Create_New";
import GC_CVA_Tax_Exempt from "@salesforce/label/c.GC_CVA_Tax_Exempt";
import GC_CVA_Change_Ship_To_Address from "@salesforce/label/c.GC_CVA_Change_Ship_To_Address";
import GC_CVA_Change_Address from "@salesforce/label/c.GC_CVA_Change_Address";
import GC_CVA_Change_Address_Request from "@salesforce/label/c.GC_CVA_Change_Address_Request";
import GC_CVA_Current_Address from "@salesforce/label/c.GC_CVA_Current_Address";
import GC_CVA_Address_Line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import CVA_Address_Line_2_optional from "@salesforce/label/c.GC_CVA_Address_Line_2_optional";
import GC_CVA_City from "@salesforce/label/c.GC_CVA_City";
import GC_CVA_State from "@salesforce/label/c.GC_CVA_State";
import GC_CVA_Zip_Postal_Code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import GC_CVA_Relevant_Notes from "@salesforce/label/c.GC_CVA_Relevant_Notes";
import GC_CVA_Submit from "@salesforce/label/c.GC_CVA_Submit";
import GC_CVA_Address_Change_Submitted from "@salesforce/label/c.GC_CVA_Address_Change_Submitted";
import GC_CVA_Address_Change_Error from "@salesforce/label/c.GC_CVA_Address_Change_Error";
import GC_CVA_CVA_Renewal from "@salesforce/label/c.GC_CVA_CVA_Renewal";
import GC_CVA_Contact from "@salesforce/label/c.GC_CVA_Contact";
import GC_CVA_Select_Signor from "@salesforce/label/c.GC_CVA_Select_Signor";
import GC_CVA_Contract_Signer from "@salesforce/label/c.GC_CVA_Contract_Signer";
import GC_CVA_Dealer_Salesperson from "@salesforce/label/c.GC_CVA_Dealer_Salesperson";
import GC_CVA_No from "@salesforce/label/c.GC_CVA_No";
import GC_CVA_Yes from "@salesforce/label/c.GC_CVA_Yes";
import GC_CVA_Remove_Contact from "@salesforce/label/c.GC_CVA_Remove_Contact";
import GC_CVA_CompleteContact from "@salesforce/label/c.GC_CVA_CompleteContact";
import GC_CVA_SaveExit from "@salesforce/label/c.GC_CVA_SaveExit";
import GC_CVA_SaveContinue from "@salesforce/label/c.GC_CVA_SaveContinue";
import GC_CVA_Quote_Details_Cancel_Modal_Header from "@salesforce/label/c.GC_CVA_Quote_Details_Cancel_Modal_Header";
import GC_CVA_Exit_Quote_Info from "@salesforce/label/c.GC_CVA_Exit_Quote_Info";
import GC_CVA_Cancel from "@salesforce/label/c.GC_CVA_Cancel";
import GC_CVA_DoNotSave from "@salesforce/label/c.GC_CVA_DoNotSave";
import GC_CVA_ContactTypeError from "@salesforce/label/c.GC_CVA_ContactTypeError";
import GC_CVA_Dealer_Managing_Invoice from "@salesforce/label/c.GC_CVA_Dealer_Managing_Invoice";
import gc_CVA_Aftermarket from "@salesforce/label/c.gc_CVA_Aftermarket";
import gc_CVA_InternalAftermarket  from "@salesforce/label/c.gc_CVA_InternalAftermarket";
import gc_CVA_None from "@salesforce/label/c.gc_CVA_None";
import GC_CVA_Address from "@salesforce/label/c.GC_CVA_Address";

export default class Gc_CVA_QuoteDetails extends NavigationMixin(LightningElement) {
  // custom labels
  placeholder = GC_CVA_Search_Customers_By_Name;
  quoteDetailsLabel = GC_CVA_Quote_Details;
  quoteExpiresLabel = MQA_ExpirationDate;
  quoteNameLabel = CVA_Quote_Name;
  stateLabel = MQA_State;
  cityLabel = MQA_City;
  streetAddressLabel = gc_CPC_OrderField_streetAddress;
  equipmentLocationLabel = GP_EquipLocation;
  emailAddressLabel = GC_OCA_Field_Label_EmailAddress;
  mobileNumberLabel = GC_CA_MobileNumber;
  lastNameLabel = gc_CPC_OrderField_lastName;
  firstNameLabel = gc_CPC_OrderField_firstName;
  completeCustomerDetailsLabel = GC_CVA_Complete_Customer_Details;
  customerInformationLabel = GC_CVA_Customer_Information;
  customerAccountNameLabel = Customer_Account_Name;
  postalCodeLabel = GC_CA_Zip_Postal_Code;
  existing_account_warning = GC_CVA_Existing_Account_Warning;
  customerTaxRateLabel = GC_CVA_Customer_Tax_Rate;
  billToAddress = GC_CVA_Bill_To_Address;
  shipToAddress = GC_CVA_Ship_To_Address;
  GC_CVA_Verify_Cust_Authenticity = GC_CVA_Verify_Cust_Authenticity;
  GC_CVA_Auth_Cust_Info = GC_CVA_Auth_Cust_Info;
  GC_CVA_Same_as_Ship_To_Address = GC_CVA_Same_as_Ship_To_Address;
  contactDetailLabel = GC_CVA_Contact_Details;
  addressDetailLabel = GC_CVA_Address_Details;
  contactDetail = GC_CVA_Contact_Details_1;
  GC_CVA_Create_New;
  updateLabel = GC_CVA_Update;
  taxExemptLabel = GC_CVA_Tax_Exempt;
  change_ship_to_address = GC_CVA_Change_Ship_To_Address;
  change_address_request = GC_CVA_Change_Address_Request;
  change_address = GC_CVA_Change_Address;
  current_address = GC_CVA_Current_Address;
  address_line_1 = GC_CVA_Address_Line_1;
  address_line_2 = CVA_Address_Line_2_optional;
  city_label = GC_CVA_City;
  state_label = GC_CVA_State;
  postal_code = GC_CVA_Zip_Postal_Code;
  relevant_notes = GC_CVA_Relevant_Notes;
  submit = GC_CVA_Submit;
  AddressChangeSuccess = GC_CVA_Address_Change_Submitted;
  AddressChangeError = GC_CVA_Address_Change_Error;
  AddressChangePendingLabel = GC_CVA_Address;
  CVARenewalLabel = GC_CVA_CVA_Renewal;
  contactLabel = GC_CVA_Contact;
  signorError = GC_CVA_Select_Signor;
  signerLabel = GC_CVA_Contract_Signer;
  dealerSalespersonLabel = GC_CVA_Dealer_Salesperson;
  noLabel = GC_CVA_No;
  yesLabel = GC_CVA_Yes;
  removeContactLabel = GC_CVA_Remove_Contact;
  completeContactLabel = GC_CVA_CompleteContact;
  saveAndExitButton = GC_CVA_SaveExit;
  saveAndContinueButton = GC_CVA_SaveContinue;
  cancelModalHeader = GC_CVA_Quote_Details_Cancel_Modal_Header;
  exitQuoteInfo = GC_CVA_Exit_Quote_Info;
  cancelButton = GC_CVA_Cancel;
  doNotSaveButton = GC_CVA_DoNotSave;
  dealerManagingInvoiceLabel = GC_CVA_Dealer_Managing_Invoice;
  afterMarket = gc_CVA_Aftermarket;
  none = gc_CVA_None ;
  internalAftermarket = gc_CVA_InternalAftermarket;
  contactTypeErrorLabel = GC_CVA_ContactTypeError;

  customerInputClass = "quoteInfo required-data";

  aftermarketingValue;
  isLoading = false;
	@track openCancelQuotePopup = false;
  showContactModal = false;
  deleteIndex;
  @track phoneFieldReady = false;
  @track disabledHyperlink = false;
  isDifferentAddressSelected = true;
  isDifferentBillingAddressSelected = true;
  isContactNumDisabled = false;
  isContactCodeDisabled = false;
  isTaxRateDisabled = false;
  suggestionData;
  urlId = null;
  showHeaderButton = "false";
  @track quoteDetail;
  customerType;
  accountType;
  @api dealerId;
  @api dealerName;
  @api participantOverride;
  @api isInternal = false;
  @track contactPicklistValues = [];
  @track contactMap = {};
  @track contactUpdated = false;
  @track hasQuoteDetail = false;
  @track disableCustomerType = false;
  @track initialize = false;
  @track activeSections;
  @track radioGroupClass = "";
  _quote = {};
  @api nextStep;
  isReadOnly = false;
  hasContacts = false;
  isFocused = false;
  @track expiry = new Date().setDate(new Date().getDate() + 120);
  @api fromClone = false;

  @track validSignor = false;
  @track quoteContacts = [
    {
      contactId: null,
      firstName: "",
      lastName: "",
      email: "",
      mobile: "",
      signor: false,
      contactType: null
    }
  ];

  afterMarketOptions = [
    {label: this.internalAftermarket, value: 'Internal Aftermarket'},
    {label: this.afterMarket, value: 'Aftermarket'},
    {label: 'N/A', value: 'None'},
    
];

	quoteLandingPage = 'GC_CVA_Quote_Landing__c';
  setCustomerSuggestionField = false;
  isscrolled = false;

  @api showUpdate = false;

  _section;

  @api
  get section() {
    return this._section;
  }
  set section(value) {
    this._section = value;
    if (value) {
      this.activeSections = [value];
      this.isscrolled = false;
      this.showUpdate = true;
    }
  }

  @api returnToValue;

  @api
  get quote() {
    return this._quote;
  }
  set quote(value) {
    if (value) {
      this._quote = JSON.parse(JSON.stringify(value));
      if (
        this._quote &&
        typeof this._quote == "object" &&
        this._quote.hasOwnProperty("quoteDetail")
      ) {
        this.quoteDetail = this._quote.quoteDetail;
        if(this.quoteDetail && this.quoteDetail.accountInfo){
          this.hasQuoteDetail = true;
          this.initialize = true;
          if (this._quote.id && this.quoteDetail.accountInfo.accountId) {
            this.disableCustomerType = true;
            this.radioGroupClass = "hidden-element";
          }
        } else {
          this.quoteDetail = {};
          this.initialize = true;
          this.hasQuoteDetail = false;
        }
      } else {
        this.quoteDetail = {};
        this.initialize = true;
        this.hasQuoteDetail = false;
      }
    } else {
      this._quote = {};
      this.quoteDetail = {};
      this.hasQuoteDetail = false;
      this.initialize = true;
    }

    if(this.quoteDetail.afterMarketingIdentifier) {
      this.aftermarketingValue =  this.quoteDetail.afterMarketingIdentifier == this.afterMarket ? this.afterMarket
      : this.quoteDetail.afterMarketingIdentifier == this.internalAftermarket ? this.internalAftermarket :
      this.quoteDetail.afterMarketingIdentifier == this.none ? this.none : null;

    }
    this.isAftermarketOpp = this.quoteDetail.isAftermarketOpp ? true : false
  }

  customerTypes = [
    {
      label: MQA_Select_Existing_Account,
      value: "existing"
    },
    {
      label: MQA_Create_New_Account,
      value: "new"
    }
  ];

  contactTypeOptions = [
    {
      label: "CVA Contact",
      value: "CVA Contact"
    },
    {
      label: "CVA Maintenance Contact",
      value: "CVA Maintenance Contact"
    }
  ];

  selectedvalue = "sameaddress";
  billingselectedvalue = "sameaddress";

  @track accountAddress;
  @track equipmentAddress;
  @track billingAddress;
  BILLTO;
  SHIPTO;
  INSTALLAT;

  @wire(getSettings, {
    customSettings: {
      BILLTO: {
        type: "Field",
        subType: "Site Use - Bill",
        apexClass: null
      },
      SHIPTO: {
        type: "Field",
        subType: "Site Use - Ship",
        apexClass: null
      },
      INSTALLAT: {
        type: "Field",
        subType: "Site Use - Install",
        apexClass: null
      }
    }
  })
  getLinkedDeviceLabel({ error, data }) {
    if (data) {
      if (data.BILLTO && data.BILLTO.length) {
        this.BILLTO = data.BILLTO[0];
      }
      if (data.SHIPTO && data.SHIPTO.length) {
        this.SHIPTO = data.SHIPTO[0];
      }
      if (data.INSTALLAT && data.INSTALLAT.length) {
        this.INSTALLAT = data.INSTALLAT[0];
      }
    }
  }

  @wire(getContactTypes,{})
  getContactTypeValues({ error, data }) {
    if(data) {
      this.contactTypes = data;
    } else {
      //console.log(error);
    }
  }

  renderedCallback() {
    if (this.section && !this.isscrolled) {
      let accord = this.template.querySelector(
        "lightning-accordion-section." + this.section
      );
      if (accord) {
        window.setTimeout(function () {
          accord.scrollIntoView();
          let curScroll = window.scrollY;
          window.scroll(0, curScroll - 75);
        }, 200);
        this.isscrolled = true;
      }
    }
    if (this.initialize) {
      this.initialize = false;
      this.initQuoteDetail();
      if (this.hasQuoteDetail) {
        if (this.quoteDetail.accountInfo.accountId) {
          this.handleContactsForAccount(this.quoteDetail.accountInfo.accountId);
        }
      }
    }
    if (
      this.template.querySelector("lightning-input.quoteName") &&
      this.fromClone &&
      !this.isFocused
    ) {
      this.template.querySelector("lightning-input.quoteName").focus();
      this.isFocused = true;
    }
    this.handleLabelChange('all');
  }

  connectedCallback() {
    loadStyle(this, GC_CVA_CSS + "/gcCvaFormFieldStyles.css");
    loadStyle(this, GC_CVA_CSS + "/gcCvaForm.css");
    loadStyle(this, GC_CVA_CSS + "/gcCvaQuoteDetails.css");
    loadStyle(this, GC_CVA_CSS + "/GC_CVA_ButtonLink.css");
    if (!this._quote || !this.quote.id) {
      this.accountAddress = this.initAddress();
      this.billingAddress = this.initAddress();
      this.equipmentAddress = this.initAddress();
    }
  }

  get isNewSelected() {
    return this.customerType === "new";
  }

  get isExistingSelected() {
    return this.customerType === "existing";
  }

  get isSameAddressSelected() {
    return this.isNewSelected && !this.isDifferentAddressSelected;
  }

  get isSameBillingAddressSelected() {
    return this.isNewSelected && !this.isDifferentBillingAddressSelected;
  }

  get customerTypeSelected() {
    return this.customerType === "new" || this.customerType === "existing";
  }

  get lockShipToAddressFields() {
    return this.customerType === "existing" && this.accountType === "unison";
  }
  
  handleContactInput(event) {
    let name = event.target.name;
    let value = event.detail.value;
    this[name] = value;
    this.contactUpdated = true;
    this.handleLabelChange(event);
  }

  handleQuoteName(event) {
    this.handleInput(event, null);
  }
  
  handleDealerSalesperson(event) {
		this.handleInput(event, null);
	}

  handleAccountInput(event) {
    this.handleInput(event, "accountInfo");
  }

  handleInput(event, subLevel) {
    let name = event.target.name;
    let value = event.detail.value;
    if (subLevel) {
      this.quoteDetail[subLevel][name] = value;
    } else {
      this.quoteDetail[name] = value;
    }
    this.handleLabelChange(event);
  }

  // this is for the 'existing customer' search

  handleSearch(event) {
    this.suggestionData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestions = [];
    getCustomerSearchResults({
      searchString: searchString
    })
      .then((result) => {
        if (result && result.length) {
          result.forEach(function (suggestion) {
            let sugg = {};
            sugg.Id = suggestion.Id;
            sugg.Name = suggestion.Name;
            sugg.Lines = [];
            /*if(suggestion.SOURCE__c === 'US_CFSC_OU'){
            	sugg.Lines.push(suggestion.Name + ' - CFSC');
            } else if(suggestion.SOURCE__c === 'US_CFAS_OU'){
            	sugg.Lines.push(suggestion.Name + ' - CFAS');
            } else{
            	sugg.Lines.push(suggestion.Name);
            }*/
            if (
              suggestion.RecordType.DeveloperName !=
              "Aftermarket_Prospect_Account_Type"
            ) {
              if (suggestion.SOURCE__c === "US_CFSC_OU") {
                sugg.Lines.push(suggestion.Name + " - CFSC");
              } else if (suggestion.SOURCE__c === "US_CFAS_OU") {
                sugg.Lines.push(suggestion.Name + " - CFAS");
              }
            } else {
              sugg.Lines.push(suggestion.Name);
            }

            sugg.source = suggestion.SOURCE__c;
            sugg.accountType = "unison";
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
            if (
              suggestion.RecordType.DeveloperName ===
              "Aftermarket_Prospect_Account_Type"
            ) {
              let street = instance.getValue(suggestion.BillingStreet);
              street1 = "";
              street2 = "";
              if (street) {
                street = street.split(/\n/);
                street1 = street[0].trim();
                if (street.length > 1) {
                  street2 = street[1].trim();
                }
              }
              city = instance.getValue(suggestion.BillingCity);
              state = instance.getValue(suggestion.BillingState);
              postal = instance.getValue(suggestion.BillingPostalCode);
              sugg.accountType = "prospect";
            }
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
          this.suggestionData = suggestions;
        }
      })
      .catch((error) => {});
  }

  // this is for the 'existing customer' search
  handleSuggestion(event) {
    let recordId = event.detail.recordId;
    this.quoteDetail.accountInfo.accountId = recordId;
    this.quoteDetail.accountInfo.acctName = event.detail.fieldValue;
    let suggestedRow;
    this.suggestionData.forEach((row) => {
      if (row.Id == recordId) {
        suggestedRow = row;
      }
    });

    this.accountAddress = this.initAddress();
    this.equipmentAddress = this.initAddress();
    this.billingAddress = this.initAddress();

    //this.isDifferentAddressSelected = false;
    //this.isDifferentBillingAddressSelected = false;

    if (suggestedRow) {
      if (
        suggestedRow.accountType !== "unison" ||
        (suggestedRow.source !== "US_CFAS_OU" &&
          suggestedRow.source !== "US_CFSC_OU")
      ) {
        let addressArr = suggestedRow.addressLine.split("**");
        this.accountAddress = {
          street1: addressArr[0],
          street2: addressArr[1],
          city: addressArr[2],
          state: addressArr[3],
          postalCode: addressArr[4]
        };
      } else {
        // callout to get primary ebs addresses
        const contexts = [this.SHIPTO, this.BILLTO, this.INSTALLAT];
        getPrimaryEBSAddresses({ acctId: suggestedRow.Id, contexts: contexts })
          .then((result) => {
            if (result[this.SHIPTO]) {
              this.accountAddress = {
                street1: this.getValue(result[this.SHIPTO].Address_Line_1__c),
                street2: this.getValue(result[this.SHIPTO].Address_Line_2__c),
                city: this.getValue(result[this.SHIPTO].City__c),
                state: this.getValue(result[this.SHIPTO].State__c),
                postalCode: this.getValue(
                  result[this.SHIPTO].Zip_Postal_Code__c
                )
              };
            }
            if (result[this.BILLTO]) {
              this.billingAddress = {
                street1: this.getValue(result[this.BILLTO].Address_Line_1__c),
                street2: this.getValue(result[this.BILLTO].Address_Line_2__c),
                city: this.getValue(result[this.BILLTO].City__c),
                state: this.getValue(result[this.BILLTO].State__c),
                postalCode: this.getValue(
                  result[this.BILLTO].Zip_Postal_Code__c
                )
              };
            }
            if (result[this.INSTALLAT]) {
              this.equipmentAddress = {
                street1: this.getValue(
                  result[this.INSTALLAT].Address_Line_1__c
                ),
                street2: this.getValue(
                  result[this.INSTALLAT].Address_Line_2__c
                ),
                city: this.getValue(result[this.INSTALLAT].City__c),
                state: this.getValue(result[this.INSTALLAT].State__c),
                postalCode: this.getValue(
                  result[this.INSTALLAT].Zip_Postal_Code__c
                )
              };
            }
          })
          .catch((error) => {});
      }
      this.accountType = suggestedRow.accountType;
    }
    this.handleContactsForAccount(recordId);
    this.handleCases();
    this.handleLabelChange(event);
  }

  handleCases() {
    getCaseStatus({ accid: this.quoteDetail.accountInfo.accountId }).then(
      (data) => {
        this.disabledHyperlink = data;
      }
    );
  }

  handleContactsForAccount(recordId) {
    // clear the contact lists
    this.contactPicklistValues = [];
    this.contactMap = {};
    this.hasContacts = false;
    // make your callout ....
    getCustomerContacts({ accID: recordId })
      .then((result) => {
        let contacts = [];
        let map = {};
        if (result && result.length && recordId != null && recordId != "") {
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
                contact.Email +
                "\xa0\xa0\xa0\xa0\xa0\xa0\xa0" +
                contPhone +
                "\xa0\xa0\xa0\xa0\xa0\xa0\xa0" +
                contact.Contact_Type__c,
              value: contact.Id
            });
            map[contact.Id] = contact;
          });
          contacts.push({
            label: GC_CVA_Create_New,
            value: ""
          });
          this.contactPicklistValues = contacts;
          this.contactMap = map;
          this.hasContacts = true;
          if (this.contactId) {
            this.handleContact({ target: { value: this.contactId } });
          }
        }
      })
      .catch((error) => {});
  }

  handleContact(event) {
    let id = event.target.value;
    if (id && this.contactMap.hasOwnProperty(id)) {
      const contact = this.contactMap[id];
      // populate the first name, last name, email, and mobile fields with the values from the contact record
      if (contact) {
        this.contactId = contact.Id;
        this.isReadOnly = false;
        this.firstName = contact.FirstName;
        this.lastName = contact.LastName;
        this.phone = contact.MobilePhone ? contact.MobilePhone : contact.Phone;
        this.mobile = this.phone;
        this.email = contact.Email;
        this.contactType = contact.Contact_Type__c;
      }
    } else {
      this.isReadOnly = false;
      this.contactId = null;
      this.firstName = "";
      this.lastName = "";
      this.phone = "";
      this.mobile = "";
      this.email = "";
      this.contactType = "";
    }
    this.contactUpdated = true;
  }

  // this is for the 'existing customer' search
  handleClear(event) {
    this.accountType = this.customerType === "new" ? "prospect" : "";
    this.quoteDetail.accountInfo.accountType = this.accountType;
    this.quoteDetail.accountInfo.accountId = null;

    this.accountAddress = this.initAddress();
    this.equipmentAddress = this.initAddress();
    this.billingAddress = this.initAddress();

    this.contactPicklistValues = [];
    this.contactMap = {};
    this.hasContacts = false;

    this.isReadOnly = false;
    this.contactId = null;
    this.firstName = "";
    this.lastName = "";
    this.phone = "";
    this.mobile = "";
    this.email = "";
    this.handleLabelChange('all');
  }

  handleToggleSection(event) {
    if (!event.detail.openSections.length) {
      this.template
        .querySelector("lightning-accordion-section")
        .querySelectorAll("lightning-input")
        .forEach((item) => {
          if (item.name == "email") {
            if (!item.reportValidity()) {
              item.value = "";
              item.reportValidity(); // clear formatting errors for email
            }
          }
        });
    } else {
      this.phoneFieldReady = true;
    }
    if (event.detail.openSections.includes("contact") && this.contactUpdated) {
      this.handleContactsForAccount(this.quoteDetail.accountInfo.accountId);
      this.contactUpdated = false;
    }
  }

  isAddressTheSame(address1, address2) {
    if (!address1 && address2) {
      return false;
    }
    if (address1 && !address2) {
      return false;
    }
    for (let key in address1) {
      if (address1.hasOwnProperty(key)) {
        if (!address2.hasOwnProperty(key) || address2[key] != address1[key]) {
          return false;
        }
      }
    }
    for (let key in address2) {
      if (address2.hasOwnProperty(key)) {
        if (!address1.hasOwnProperty(key) || address1[key] != address2[key]) {
          return false;
        }
      }
    }
    return true;
  }

  getValue(value) {
    if (typeof value === "undefined" || value === "" || value === null) {
      return "";
    }
    return value;
  }

  updateCustomerType(event) {
    this.customerType = event.detail.value;
    this.quoteDetail.customerType = event.detail.value;
    this.accountType = this.customerType === "new" ? "prospect" : "";
    this.quoteDetail.accountInfo = {
      accountId: null,
      accountType: this.accountType,
      acctName: "",
      taxRate: null
    };
    if (this.isNewSelected) {
      this.isDifferentAddressSelected = false;
      this.isDifferentBillingAddressSelected = false;
    } else {
      this.isDifferentAddressSelected = true;
      this.isDifferentBillingAddressSelected = true;
    }
    this.suggestionData = [];
    this.handleClear();
  }

  handleCustomerRendered() {
    if (this.setCustomerSuggestionField) {
      let details = this.quoteDetail;
      const instance = this;
      this.template
        .querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
        .forEach((child) => {
          if (
            child.dataset.context === "customer" &&
            details.accountInfo.accountId
          ) {
            const evt = {
              detail: {
                value: details.accountInfo.acctName,
                locked: true
              }
            };
            child.setValue(evt);
            instance.setCustomerSuggestionField = false;
          }
        });
    }
  }

  updateAddressType(event) {
    this.selectedvalue = event.detail.value;
    if (event.target.checked == false) {
      this.isDifferentAddressSelected = true;
      this.equipmentAddress = this.initAddress();
    } else {
      this.isDifferentAddressSelected = false;
    }
  }

  updateBillingAddressType(event) {
    //this.billingselectedvalue = event.detail.value;
    if (event.target.checked == false) {
      this.isDifferentBillingAddressSelected = true;
      this.billingAddress = this.initAddress();
    } else {
      this.isDifferentBillingAddressSelected = false;
    }
  }

  initAddress(address) {
    let addr = {
      street1: "",
      street2: "",
      city: "",
      state: "",
      postalCode: ""
    };
    if (address) {
      addr.street1 = this.getValue(address.street1);
      addr.street2 = this.getValue(address.street2);
      addr.city = this.getValue(address.city);
      addr.state = this.getValue(address.state);
      addr.postalCode = this.getValue(address.postalCode);
    }
    return addr;
  }

  handleNextClick(){
		if(this.validateCvaQuote()){
			// save and continue
			this.saveCvaQuote(this.nextStep);
		}
	}

  @api
  validateStep() {
    this.handleNextClick();
  }

  initQuoteDetail() {
    const defaultExpirationDate = new Date(this.expiry)
      .toISOString()
      .substring(0, 10);
    if (this.hasQuoteDetail) {
      if (!this._quote.id) {
        this.quoteDetail.expirationDate = defaultExpirationDate;
      }
      if (this.quoteDetail.accountInfo.accountId) {
        this.customerType = "existing";
        this.setCustomerSuggestionField = true;
      } else {
        this.customerType = "new";
      }
      this.accountType = this.quoteDetail.accountInfo.accountType;
      let details = this.quoteDetail;
      if (this.quoteDetail.shipToAddress) {
        this.accountAddress = this.initAddress(this.quoteDetail.shipToAddress);
      }
      if (this.quoteDetail.billToAddress) {
        this.billingAddress = this.initAddress(this.quoteDetail.billToAddress);
        if (this.isNewSelected) {
          this.isDifferentBillingAddressSelected = !this.isAddressTheSame(
            this.quoteDetail.billToAddress,
            this.quoteDetail.shipToAddress
          );
        }
      }
      if (this.quoteDetail.equipmentAddress) {
        this.equipmentAddress = this.initAddress(
          this.quoteDetail.equipmentAddress
        );
        if (this.isNewSelected) {
          this.isDifferentAddressSelected = !this.isAddressTheSame(
            this.quoteDetail.equipmentAddress,
            this.quoteDetail.shipToAddress
          );
        }
      }
      if (this.quoteDetail.contactDetails.length > 0) {
        this.quoteContacts = this.quoteDetail.contactDetails;
      }
      if (this.section) {
        this.activeSections = [this.section];
      }
      this.handleCases();
    } else {
      this.quoteDetail = {
        quoteName: "",
        customerType: null,
        dealerId: this.dealerId,
        dealerName: this.dealerName,
        participantOverride: this.participantOverride,
        dealerSalesperson: null, 
        accountInfo: {
          accountId: null,
          accountType: "",
          acctName: "",
          taxRate: null
        },
        contactDetails: [
          {
            contactId: null,
            firstName: "",
            lastName: "",
            email: "",
            mobile: ""
          }
        ],
        expirationDate: defaultExpirationDate,
        shipToAddress: {},
        equipmentAddress: {},
        billToAddress: {},
        verification: false,
        disclosure: false,
        CVARenewal: false,
        dealerManagingInvoice: false
      };
    }
  }

  validateCvaQuote(){
    let sendUpdate = true;
    this.template
      .querySelectorAll(
        "lightning-input, lightning-radio-group, c-gc-_-c-v-a-_-required-checkbox"
      )
      .forEach((child) => {
        if (sendUpdate) {
          sendUpdate = child.reportValidity();
        }
      });
      for (let i = 0; i < this.quoteContacts.length; i++) {
        if (this.quoteContacts[i].signor == true) {
          this.validSignor = true;
        }
      }
    if (!this.validSignor) {
      sendUpdate = false;
      const evt = new ShowToastEvent({
        message: this.signorError,
        variant: "error"
      });
      this.dispatchEvent(evt);
    }
      if (sendUpdate) {
      this.quoteContacts.forEach((cont) => {
        let contactTypeError = this.contactTypes.includes(cont.contactType) ? false : true;
        if (!(cont.firstName && cont.lastName && !contactTypeError)) {
          sendUpdate = false;
        }
      });
      if (!sendUpdate) {
        const evt = new ShowToastEvent({
          message:
            this.contactTypeErrorLabel,
          variant: "error"
        });
        this.dispatchEvent(evt);
      }
    }
    if (sendUpdate && this.contactUpdated) {
      this.template.querySelectorAll("lightning-combobox").forEach((child) => {
        if (sendUpdate) {
          sendUpdate = child.reportValidity();
        }
      });
    }
    if (sendUpdate) {
      if (
        this.customerType === "existing" &&
        !this.quoteDetail.accountInfo.accountId
      ) {
        sendUpdate = false;
        const evt = new ShowToastEvent({
          message: this.existing_account_warning,
          variant: "error"
        });
        this.dispatchEvent(evt);
      }
    }
    return sendUpdate;
  }

  saveCvaQuote(next){
    this.template
      .querySelectorAll("c-gc-_-c-v-a-_-address-form")
      .forEach((child) => {
        child.retrieveAddressDetails();
      });
    if (this.isNewSelected) {
      if (!this.isDifferentAddressSelected) {
        this.quoteDetail.equipmentAddress = this.quoteDetail.shipToAddress;
      }
      if (!this.isDifferentBillingAddressSelected) {
        this.quoteDetail.billToAddress = this.quoteDetail.shipToAddress;
      }
    }
    this.quoteDetail.contactDetails = this.quoteContacts;
    this.quoteDetail.accountInfo.accountType = this.accountType;
    const saveQuoteDetails = new CustomEvent("savestep", {
      detail: {
        quoteDetail: this.quoteDetail,
        nextStep: next
      }
    });
    this.dispatchEvent(saveQuoteDetails);
  }

  saveAndContinue(event) {
    if (this.validateCvaQuote()) {
      this.saveCvaQuote(this.nextStep);
    }
  }

	closeCancelQuotePopup(){
		this.openCancelQuotePopup = false;
	}

  populateAddress(event) {
    this.quoteDetail[event.detail.context] = event.detail.address;
  }

  updateHiddenInput(event) {
    this.quoteDetail[event.detail.name] = event.detail.checked;
  }

  // for Opportunity renewal field
  updateCVARenewal(event) {
    let cvarenewalEvent = {
      target: {
        name: event.target.name
      },
      detail: {
        value: event.target.checked
      }
    };
    this.handleInput(cvarenewalEvent);
  }

  updateDealerManagingInvoice(event) {
    let dealerManagingInvoiceEvent = {
      target: {
        name: event.target.name
      },
      detail: {
        value: event.target.checked
      }
    };
    this.handleInput(dealerManagingInvoiceEvent);
  }

  handleUpdate(event) {
    this.handleNextClick(event);
  }

  updateTaxExempt(event) {
    debugger;
    this.isTaxRateDisabled = event.target.checked;
    if (event.target.checked) {
      let exemptEvt = event;
      exemptEvt.detail.value = -1;
      this.handleInput(exemptEvt, "accountInfo");
    }
  }

	saveAndExit(){
		if(this.validateCvaQuote()) {
			// save and exit
			this.saveCvaQuote(this.quoteLandingPage);
		}
	}

  handleAddContact() {
    let allowAdd = this.quoteContacts.length < 3;
    if (allowAdd) {
      for (let i = 0; i < this.quoteContacts.length; i++) {
        allowAdd =
          this.quoteContacts[i].firstName != null &&
          this.quoteContacts[i].firstName != "" &&
          this.quoteContacts[i].lastName != null &&
          this.quoteContacts[i].lastName != "" &&
          this.quoteContacts[i].contactType != null &&
          this.quoteContacts[i].contactType != "";
      }
    }else {
      const evt = new ShowToastEvent({
        title: "Error",
        message: this.completeContactLabel,
        variant: "error"
      });
      this.dispatchEvent(evt);
    }
    if (allowAdd) {
      this.quoteContacts.push({
        contactId: null,
        firstName: "",
        lastName: "",
        email: "",
        mobile: "",
        signor: false,
        contactType: null
      });
    } 
  }

  handleContactUpdate(event) {
    let index = event.detail.index;
    let updatedContact = event.detail.contactDetail;
    //console.log('updatedContact:');
    //console.log(updatedContact);
    this.quoteContacts[index] = {
      ...this.quoteContacts[index],
      ...updatedContact
    };
    //console.log('merged contact:');
    //console.log(this.quoteContacts[index]);
    this.contactUpdated = true;
  }

  handleContactDelete(event) {
    this.deleteIndex = event.detail.index;
    this.toggleContactModal();
  }

  confirmDelete() {
    this.toggleContactModal();
    this.quoteContacts.splice(this.deleteIndex, 1);
    //make sure there's at least 1 contact
    if (this.quoteContacts.length < 1) {
      this.quoteContacts.push({
        contactId: null,
        firstName: "",
        lastName: "",
        email: "",
        mobile: "",
        signor: false,
        contactType: null
      });
    }
  }

  cancelDelete() {
    this.toggleContactModal();
  }

  toggleContactModal() {
    this.showContactModal = !this.showContactModal;
  }

  handleSignorUpdate(event) {
    let index = event.detail.index;
    let value = event.detail.value;
    for (let i = 0; i < this.quoteContacts.length; i++) {
      if (i == index) {
        this.quoteContacts[i].signor = value;
      }
      if (value && i != index) {
        this.quoteContacts[i].signor = !value;
      }
    }
    this.validSignor = value;
  }

  handleLabelChange(event) {
    if(event == 'all') {
      this.template.querySelectorAll("lightning-input").forEach((child) => {
        if(!child.classList.contains("checkbox")) {
          let inputVal = child.value;
          if(inputVal == null || inputVal == "" || inputVal == "undefined") {
            child.classList.add("quoteInfo");
            if(!child.classList.contains("not-required-data")) {
              child.classList.add("required-data");
            }
          } else {
            child.classList.remove("quoteInfo");
            child.classList.remove("required-data");
          }
        }
      });
      this.template.querySelectorAll("lightning-combobox").forEach((child) => {
        let inputVal = child.value;
        if(inputVal == null || inputVal == "" || inputVal == "undefined") {
          child.classList.add("quoteOptionInfo");
          child.classList.add("required-data");
        } else {
          child.classList.remove("quoteOptionInfo");
          child.classList.remove("required-data");
        }
      });
      this.template.querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
        .forEach((child) => {
          if (child.dataset.context === "dealer" && this.dealerName!='' && this.dealerName =="undefined"){
            this.dealerInputClass = "query-box slds-m-bottom_none";
          }
        });
    } else {
      const inputVal = event.currentTarget.value;
      if(event.target.classList.contains("suggestion-field")) {
        if(event.target.classList.contains("customer-search")) {
          let inputVal = event.detail;
          if(inputVal == null || !inputVal.hasOwnProperty("recordId") || inputVal == "undefined") {
              this.modelInputClass = "quoteInfo slds-m-bottom_none";
          } else {
            this.modelInputClass = "query-box slds-m-bottom_none";
          }
        }
      } else {
        if(inputVal == null || inputVal == "" || inputVal == "undefined") {
          event.target.classList.add("quoteInfo");
          if(!event.target.classList.contains("not-required-data")) {
            event.target.classList.add("required-data");
          }
        } else {
          event.target.classList.remove("quoteInfo");
          event.target.classList.remove("quoteOptionInfo");
          event.target.classList.remove("required-data");
        }
      }
    }
  }
}