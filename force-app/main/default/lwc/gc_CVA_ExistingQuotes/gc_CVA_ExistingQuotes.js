import { LightningElement, track, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getOpportunities from "@salesforce/apex/GC_CVA_ExistingQuotesController.getOpportunities";
import { loadStyle } from "lightning/platformResourceLoader";
import GC_CVA_CSS from "@salesforce/resourceUrl/GC_CVA_CSS";

// apex for filters
import searchByCustomerName from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchByCustomerName";
import searchByDealerName from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchByDealerName";
import searchByCreator from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchByCreator";
import searchByReferenceNumber from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchByReferenceNumber";
import searchBySerialNumber from "@salesforce/apex/GC_CVA_ExistingQuotesController.searchBySerialNumber";

// custom labels
import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import GC_CVA_Existing_Quote_Tile from "@salesforce/label/c.GC_CVA_Existing_Quote_Tile";
import GC_CVA_Quote_Name from "@salesforce/label/c.GC_CVA_Quote_Name";
import GC_CVA_Account_Name from "@salesforce/label/c.GC_CVA_Account_Name";
import GC_CVA_Dealer_Name from "@salesforce/label/c.GC_CVA_DealerNameOrDealerCode";
import GC_CVA_Created_Date from "@salesforce/label/c.GC_CVA_Created_Date";
import GC_CVA_Expiration_Date from "@salesforce/label/c.GC_CVA_Expiration_Date";
import GC_CVA_Status_Label from "@salesforce/label/c.GC_CVA_Status_Label";
import GC_CVA_Edit_Quote from "@salesforce/label/c.GC_CVA_Edit_Quote";
import GC_CVA_Generate_Quote_Letter from "@salesforce/label/c.GC_CVA_Generate_Quote_Letter";
import GC_CVA_Clone from "@salesforce/label/c.GC_CVA_Clone";
import GC_CVA_Customer_Name from "@salesforce/label/c.GC_CVA_Customer_Name";
import GC_CVA_Reference_Number from "@salesforce/label/c.GC_CVA_Reference_Number";
import GC_CVA_Created_By from "@salesforce/label/c.GC_CVA_Created_By";
import GC_CVA_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";
import GC_CVA_Start_Date from "@salesforce/label/c.GC_CVA_Start_Date";
import GC_CVA_End_Date from "@salesforce/label/c.GC_CVA_End_Date";
import GC_CVA_Reset from "@salesforce/label/c.GC_CVA_Reset";
import GC_CVA_Return_Results from "@salesforce/label/c.GC_CVA_Return_Results";
import GC_CVA_Active from "@salesforce/label/c.GC_CVA_Active";
import GC_CVA_Expired from "@salesforce/label/c.GC_CVA_Expired";
import GC_CVA_All from "@salesforce/label/c.GC_CVA_All";
import GC_CVA_Deal_Status from "@salesforce/label/c.GC_CVA_Deal_Status";
import GC_CVA_Apply from "@salesforce/label/c.GC_CVA_Apply";
import GC_CVA_Contract_Letter from "@salesforce/label/c.GC_CVA_Contract_Letter";

const actions = [
  { label: GC_CVA_Edit_Quote, name: "Edit Quote" },
  { label: GC_CVA_Generate_Quote_Letter, name: "Generate Quote Letter" },
  { label: GC_CVA_Clone, name: "Clone" }
];

const COLUMNS = [
  {
    label: GC_CVA_Reference_Number,
    fieldName: "id",
    type: "button",
    sortable: true,
    initialWidth: 150,
    cellAttributes: { alignment: "right" },
    typeAttributes: { label: { fieldName: "referenceNo" }, variant: "base" }
  },
  {
    label: GC_CVA_Quote_Name,
    fieldName: "quoteName",
    type: "text",
    sortable: true
  },
  {
    label: GC_CVA_Account_Name,
    fieldName: "customerName",
    type: "text",
    sortable: true
  },
  {
    label: GC_CVA_Dealer_Name,
    fieldName: "dealerName",
    type: "text",
    sortable: true
  },
  {
    label: GC_CVA_Created_Date,
    fieldName: "createdDate",
    type: "date-local",
    sortable: true,
    initialWidth: 120,
    cellAttributes: { alignment: "right" }
  },
  {
    label: GC_CVA_Expiration_Date,
    fieldName: "expirationDate",
    type: "date-local",
    sortable: true,
    initialWidth: 120,
    cellAttributes: { alignment: "right" }
  },
  {
    label: GC_CVA_Deal_Status,
    fieldName: "dealStatus",
    type: "text",
    sortable: true
  },
  {
    fieldName: "pdf",
    type: "button-icon",
    fixedWidth: 40,
    typeAttributes: {
      iconName: { fieldName: 'docIcon' },
      name: "pdf",
      value: "pdf",
      title: GC_CVA_Contract_Letter,
      variant: "bare",
      size:"medium",
      alternativeText: GC_CVA_Contract_Letter,
      disabled: { fieldName: 'hideDocs' }
    }
  },
  {
    fieldName: "clone",
    type: "button-icon",
    fixedWidth: 40,
    typeAttributes: {
      iconName: "utility:copy",
      name: "clone",
      value: "clone",
      title: GC_CVA_Clone,
      variant: "bare",
      alternativeText: GC_CVA_Clone,
      disabled: false
    }
  }
];

const MOBILE_COLUMNS = [
  {
    label: GC_CVA_Reference_Number,
    fieldName: "id",
    type: "button",
    sortable: true,
    initialWidth: 150,
    cellAttributes: { alignment: "right" },
    typeAttributes: { label: { fieldName: "referenceNo" }, variant: "base" }
  },
  {
    label: GC_CVA_Quote_Name,
    fieldName: "quoteName",
    type: "text",
    sortable: true
  },
  {
    label: GC_CVA_Dealer_Name,
    fieldName: "dealerName",
    type: "text",
    sortable: true,
    cellAttributes: { class: "slds-large-size" }
  },
  {
    label: GC_CVA_Account_Name,
    fieldName: "customerName",
    type: "text",
    sortable: true,
    cellAttributes: { class: "slds-large-size" }
  },
  {
    label: GC_CVA_Deal_Status,
    fieldName: "dealStatus",
    type: "text",
    sortable: true,
    cellAttributes: { class: "slds-large-size" }
  },
  {
    label: GC_CVA_Created_Date,
    fieldName: "createdDate",
    type: "date-local",
    sortable: true,
    initialWidth: 120,
    cellAttributes: { alignment: "right" }
  },
  {
    label: GC_CVA_Expiration_Date,
    fieldName: "expirationDate",
    type: "date-local",
    sortable: true,
    initialWidth: 120,
    cellAttributes: { alignment: "right" }
  },
  {
    fieldName: "pdf",
    type: "button-icon",
    fixedWidth: 40,
    typeAttributes: {
      iconName: { fieldName: 'docIcon' },
      name: "pdf",
      value: "pdf",
      title: GC_CVA_Contract_Letter,
      variant: "bare",
      alternativeText: GC_CVA_Contract_Letter,
      disabled: { fieldName: 'hideDocs' }
    },
    cellAttributes: { alignment: "left" }
  },
  {
    fieldName: "clone",
    type: "button-icon",
    fixedWidth: 40,
    typeAttributes: {
      iconName: "utility:copy",
      name: "clone",
      value: "clone",
      title: GC_CVA_Clone,
      variant: "bare",
      alternativeText: GC_CVA_Clone,
      disabled: false
    },
	  cellAttributes: { alignment: "left" }
  }
];

export default class gc_CVA_ExistingQuotes extends NavigationMixin(
  LightningElement
) {
  // custom labels
  labels = {
    GC_CVA_Existing_Quote_Tile,
    GC_CVA_Customer_Name,
    GC_CVA_Dealer_Name,
    GC_CVA_Reference_Number,
    GC_CVA_Created_By,
    GC_CVA_Serial_Number,
    GC_CVA_Status_Label,
    GC_CVA_Start_Date,
    GC_CVA_End_Date,
    GC_CVA_Reset,
    GC_CVA_Return_Results,
    GC_CVA_Apply,
  };

  @api searchPlaceholderLabel = search_value_label;
  @api isLoaded = false;
  @api loadSpinners = false;
  loadSpinners = true;
  @api isSearch;
  @api isBlankDataFound;
  @api setFlag;
  showHeaderButton = "false";
  isSearch = true;
  setFlag = true;
  accountName;
  @track columns = COLUMNS;
  mobileColumns = MOBILE_COLUMNS;
  @track exportColumns = COLUMNS;
  @track data = [];
  error = [];
  isDealer = false;
  isInternal = false;
  searchParams = {
    customerId: null,
    dealerId: null,
    referenceNo: null,
    createdById: null,
    serialNumber: null,
    status: null,
    startDate: null,
    endDate: null
  };
  startDate;
  endDate;
  exportFilename = "existingQuotes";
  baseLinkHref = "./gc-cva-create-quote";

  // generic search related variables
  customerSearchData = [];
  dealerSearchData = [];
  referenceNumberSearchData = [];
  creatorSearchData = [];
  serialNumberSearchData = [];

  connectedCallback() {
    getUserInfo().then((result) => {
      this.accountName = result.dealerName;
      this.isDealer = result.isDealer;
      if (this.isDealer) {
        this.searchParams.dealerId = result.dealerId;
      } else {
        this.isInternal = true;
      }
      let columns = [];
      let exportColumns = [];
      const instance = this;
      this.columns.forEach((column) => {
        if (instance.isInternal || column.fieldName != "dealerName") {
          columns.push(column);
          if (column.fieldName != "clone") {
            exportColumns.push(column);
          }
        }
      });
      this.columns = columns;
      this.exportColumns = exportColumns;
      this.resetSearch();
      this.getResults();
    });
    loadStyle(this, GC_CVA_CSS + "/gcCvaFilterStyles.css");
  }

  setDefaultStartDate() {
    let today = new Date();
    today.setDate(today.getDate() - 60);
    let month = String(today.getMonth() + 1).padStart(2, "0");
    let day = String(today.getDate()).padStart(2, "0");
    this.startDate = today.getFullYear() + "-" + month + "-" + day;
  }

  setDefaultEndDate() {
    let today = new Date();
    let month = String(today.getMonth() + 1).padStart(2, "0");
    let day = String(today.getDate()).padStart(2, "0");
    this.endDate = today.getFullYear() + "-" + month + "-" + day;
    //console.log(this.endDate);
  }

  resetSearch() {
    this.setDefaultEndDate();
    this.setDefaultStartDate();
    this.searchParams = {
      customerId: null,
      dealerId: null,
      referenceNo: null,
      createdById: null,
      serialNumber: null,
      status: null,
      startDate: this.startDate,
      endDate: this.endDate
    };
    this.template
      .querySelectorAll("c-gc-_-c-v-a-_-generic-suggestion-field")
      .forEach((child) => {
        child.clearInput();
      });
    this.template
      .querySelectorAll("lightning-input, lightning-combobox")
      .forEach((input) => {
        if (input.name === "startDate") {
          input.value = this.startDate;
        } else if (input.name === "endDate") {
          input.value = this.endDate;
        } else {
          input.value = "";
        }
      });
    this.error = undefined;
    this.isLoaded = true;
    this.isBlankDataFound = true;
    this.data = [];
  }

  getResults() {
    this.isLoaded = false;
    let currentData = [];
    getOpportunities(this.searchParams)
      .then((data) => {
        if (data && data.length) {
          data.forEach((row) => {
            let rowData = {
              id: row.Id,
              referenceNo: this.getValue(row.CVA_Reference_Number_Auto__c),
              quoteName: this.getValue(row.Name),
              customerName: this.getValue(row.Account.Name),
              createdDate: this.getValue(row.CreatedDate),
              expirationDate: this.getValue(row.Quote_Expiration_Date__c),
              dealStatus: this.getValue(row.StageName)
            };
            if (!this.isDealer && row.Dealer__r) {
              rowData.dealerName = this.getValue(row.Dealer__r.Name);
            }
            if(this.getValue(row.ContentDocumentLinks) != "") {
              rowData.docId = row.ContentDocumentLinks[0].ContentDocumentId;
              rowData.hideDocs = false;
              rowData.docIcon = 'doctype:pdf';
            } else {
              rowData.hideDocs = true;
              rowData.docIcon = '';
            }

            //set status column using labels so they can be translated
            switch (row.Quote_Status__c) {
              case "Active":
                rowData.status = GC_CVA_Active;
                break;
              case "Expired":
                rowData.status = GC_CVA_Expired;
                break;
              default:
                rowData.status = "";
            }
            currentData.push(rowData);
          });
          this.data = currentData;
          this.error = undefined;
          this.isLoaded = true;
          this.isBlankDataFound = false;
        }
      })
      .catch((error) => {
        //console.log(error);
        this.error = error;
        this.data = undefined;
        this.isLoaded = true;
        this.isBlankDataFound = true;
      });
  }

  //get value returned from apex controller and change it to an empty string if it's undefined
  getValue(value) {
    if (typeof value === "undefined" || value === "" || value === null) {
      return "";
    }
    return value;
  }

  // method for handling onrowaction from the gc_CVA_DataTable LWC's datatable component
  handleRowClick(event) {
    //console.log(event);
    let action = event.detail.action;
    let rowData = event.detail.rowData;
    // take action on the row data
    const state = {};
    let attName;
    if (action === "clone") {
      attName = "GC_CVA_Create_Quote__c";
      state.clone = rowData.id;
    } else if(action === "pdf") {
      let url = '../sfc/servlet.shepherd/document/download/' + rowData.docId + '?operationContext=S1';
      this[NavigationMixin.Navigate]({
        type: 'standard__webPage',
        attributes: {
          url: url
        }
      });
    } else {
      attName = "GC_CVA_View_Quote__c";
      state.id = rowData.id;
    }
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        name: attName
      },
      state: state
    });
  }
  // method for handling onrowselection from the gc_CVA_DataTable LWC's datatable component
  handleRowSelection(event) {
    let selectedRowDetails = event.detail.selectedRowDetails;
    // take action on the selected row
  }

  // functions for handling incoming data from gc_CVA_GenericSuggestionField children

  handleCustomerSearch(event) {
    this.customerSearchData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestions = [];
    searchByCustomerName({
      searchString: searchString
    })
      .then((result) => {
        if (result && result.length) {
          result.forEach(function (suggestion) {
            let sugg = {};
            sugg.Id = suggestion.Id;
            sugg.Name = suggestion.Name;
            sugg.Lines = [];
            sugg.Lines.push(suggestion.Name);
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
              city = suggestion.BillingCity ? suggestion.BillingCity : city;
              state = suggestion.BillingState ? suggestion.BillingState : state;
              postal = suggestion.BillingPostalCode
                ? suggestion.BillingPostalCode
                : postal;
            }
            let line = city + ", " + state + " " + postal + " " + phone;
            line = line.trim().replace(/^,/, "");
            if (line !== "") {
              sugg.Lines.push(line);
            }
            suggestions.push(sugg);
          });
          this.customerSearchData = suggestions;
        }
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  handleCustomerSuggestion(event) {
    let recordId = event.detail.recordId;
    this.searchParams.customerId = recordId;
  }

  handleCustomerClear(event) {
    this.searchParams.customerId = null;
  }

  handleDealerSearch(event) {
    this.dealerSearchData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestions = [];
    searchByDealerName({
      searchString: searchString
    })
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
        //console.log(error);
      });
  }

  handleDealerSuggestion(event) {
    let recordId = event.detail.recordId;
    this.searchParams.dealerId = recordId;
  }

  handleDealerClear(event) {
    this.searchParams.dealerId = null;
  }

  handleReferenceNumberSearch(event) {
    this.referenceNumberSearchData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestions = [];
    searchByReferenceNumber({
      searchString: searchString
    })
      .then((result) => {
        if (result && result.length) {
          result.forEach(function (suggestion) {
            let sugg = {};
            sugg.Id = suggestion.CVA_Reference_Number_Auto__c;
            sugg.Name =
              suggestion.CVA_Reference_Number_Auto__c + " - " + suggestion.Name;
            sugg.Lines = [];
            sugg.Lines.push(suggestion.CVA_Reference_Number_Auto__c);
            sugg.Lines.push(suggestion.Name);
            suggestions.push(sugg);
          });
          this.referenceNumberSearchData = suggestions;
        }
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  handleReferenceNumberSuggestion(event) {
    let recordId = event.detail.recordId;
    this.searchParams.referenceNo = recordId;
  }

  handleReferenceNumberClear(event) {
    this.searchParams.referenceNo = null;
  }

  handleCreatorSearch(event) {
    this.creatorSearchData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestionMap = {};
    let suggestions = [];
    searchByCreator({
      searchString: searchString
    })
      .then((result) => {
        if (result && result.length) {
          result.forEach(function (suggestion) {
            let sugg = {};
            sugg.Id = suggestion.CreatedById;
            sugg.Name = suggestion.CreatedBy.Name;
            sugg.Lines = [];
            if (suggestion.CreatedBy.Profile.Name === "FPD-Dealer Partner") {
              sugg.Name +=
                ", " +
                instance.getValue(
                  suggestion.CreatedBy.Account.Dealer_Code_del__c
                );
            } else {
              sugg.Name += ", CFSC";
            }
            sugg.Lines.push(sugg.Name);
            suggestionMap[sugg.Id] = sugg;
          });
          for (let key in suggestionMap) {
            suggestions.push(suggestionMap[key]);
          }
          this.creatorSearchData = suggestions;
        }
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  handleCreatorSuggestion(event) {
    let recordId = event.detail.recordId;
    this.searchParams.createdById = recordId;
  }

  handleCreatorClear(event) {
    this.searchParams.createdById = null;
  }

  handleSerialNumberSearch(event) {
    this.serialNumberSearchData = [];
    let searchString = event.detail.searchString;
    let instance = this;
    let suggestionMap = {};
    let suggestions = [];
    searchBySerialNumber({
      searchString: searchString
    })
      .then((result) => {
        if (result && result.length) {
          result.forEach(function (suggestion) {
            let sugg = {};
            sugg.Id = suggestion.CVA_Serial_Number__c;
            sugg.Name = suggestion.CVA_Serial_Number__c;
            sugg.Lines = [];
            sugg.Lines.push(sugg.Name);
            suggestionMap[sugg.Id] = sugg;
          });
          for (let key in suggestionMap) {
            suggestions.push(suggestionMap[key]);
          }
          this.serialNumberSearchData = suggestions;
        }
      })
      .catch((error) => {
        //console.log(error);
      });
  }

  handleSerialNumberSuggestion(event) {
    let recordId = event.detail.recordId;
    this.searchParams.serialNumber = recordId;
  }

  handleSerialNumberClear(event) {
    this.searchParams.serialNumber = null;
  }

  updateValue(event) {
    let name = event.target.name;
    let value = event.target.value;
    if (value === "" || value === "all") value = null;
    this.searchParams[name] = value;
  }
}