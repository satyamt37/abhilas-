import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { loadScript } from 'lightning/platformResourceLoader';
import { loadStyle } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import sheetjs from '@salesforce/resourceUrl/sheetjs';
import contractLinkCss from "@salesforce/resourceUrl/GC_CPC_CSS";
import gC_Cpc_Css from "@salesforce/resourceUrl/GC_CPC_CSS";

// Menu Labels
import GC_CPC_Order_History from '@salesforce/label/c.GC_CPC_Order_History';
import gc_CPC_OrderHistoryURL from '@salesforce/label/c.gc_CPC_OrderHistoryURL';
import GC_CPC_Order_Reporting from '@salesforce/label/c.GC_CPC_Order_Reporting';
import GC_CPC_Order_ReportingURL from '@salesforce/label/c.GC_CPC_Order_ReportingURL';

// Filter Labels
import title from '@salesforce/label/c.GC_CPC_Order_Reporting';
import chooseProgram from '@salesforce/label/c.chooseProgram';
import gc_CPC_ExpirationDateError from '@salesforce/label/c.gc_CPC_ExpirationDateError';
import gc_CPC_ExpirationDateReq from '@salesforce/label/c.gc_CPC_ExpirationDateReq';
import gc_CPC_Order_Reporting_Reset_Button from '@salesforce/label/c.gc_CPC_Order_Reporting_Reset_Button';
import gc_CPC_Order_Reporting_Apply_Filters_Button from '@salesforce/label/c.gc_CPC_Order_Reporting_Apply_Filters_Button';
import GC_CPC_Order_Reporting_Filters_Accordion_Title from '@salesforce/label/c.GC_CPC_Order_Reporting_Filters_Accordion_Title';
import GC_CPC_Order_Reporting_Aux_Title from '@salesforce/label/c.GC_CPC_Order_Reporting_Aux_Title';
import GC_CPC_Order_Reporting_Dealer_Search_Input from '@salesforce/label/c.GC_CPC_Order_Reporting_Dealer_Search_Input';
import GC_CPC_Order_Reporting_Certificate_Status from '@salesforce/label/c.GC_CPC_Order_Reporting_Certificate_Status';
import GC_CPC_Order_Reporting_Start_Date from '@salesforce/label/c.GC_CPC_Order_Reporting_Start_Date';
import GC_CPC_Order_Reporting_End_Date from '@salesforce/label/c.GC_CPC_Order_Reporting_End_Date';
import GC_CPC_Order_Reporting_Data_Range_Message from '@salesforce/label/c.GC_CPC_Order_Reporting_Data_Range_Message';
import GC_CPC_SearchOrderNumberLabel from '@salesforce/label/c.GC_CPC_SearchOrderNumberLabel';

// Amount Section Labels
import GC_CPC_Order_Reporting_Total_Amount from '@salesforce/label/c.GC_CPC_Order_Reporting_Total_Amount';
import GC_CPC_Order_Reporting_Total_Amount_Spent from '@salesforce/label/c.GC_CPC_Order_Reporting_Total_Amount_Spent';
import GC_CPC_Order_Reporting_Total_Amount_Expiring from '@salesforce/label/c.GC_CPC_Order_Reporting_Total_Amount_Expiring';

// Table Labels
import GC_CPC_Order_Reporting_Order_Amount_Issued from '@salesforce/label/c.GC_CPC_Order_Reporting_Order_Amount_Issued';
import gc_CPC_OrderField_branch from '@salesforce/label/c.gc_CPC_OrderField_branch';
import gc_CPC_OrderField_city from '@salesforce/label/c.gc_CPC_OrderField_city';
import gc_CPC_OrderField_companyName from '@salesforce/label/c.gc_CPC_OrderField_companyName';
import gc_CPC_OrderField_firstName from '@salesforce/label/c.gc_CPC_OrderField_firstName';
import gc_CPC_OrderField_lastName from '@salesforce/label/c.gc_CPC_OrderField_lastName';
import gc_CPC_OrderField_email from '@salesforce/label/c.gc_CPC_OrderField_email';
import gc_CPC_OrderField_ExpirationDate from '@salesforce/label/c.gc_CPC_OrderField_ExpirationDate';
import GC_CPC_Order_Reporting_Language from '@salesforce/label/c.GC_CPC_Order_Reporting_Language';
import gc_CPC_OrderField_country from '@salesforce/label/c.gc_CPC_OrderField_country';
import gc_CPC_OrderFieldCreate_Currency from '@salesforce/label/c.gc_CPC_OrderFieldCreate_Currency'; // Currency Label
import gc_CPC_OrderField_dealerName from '@salesforce/label/c.gc_CPC_OrderField_dealerName';
import gc_CPC_OrderField_dealerCode from '@salesforce/label/c.gc_CPC_OrderField_dealerCode';
import gc_CPC_OrderField_dealerSalesRep from '@salesforce/label/c.gc_CPC_OrderField_dealerSalesRep';
import gc_CPC_OrderFieldCreate_phoneNumber2 from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber2';
import gc_CPC_OrderFieldCreate_phoneNumber from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber';
import gc_CPC_OrderField_model from '@salesforce/label/c.gc_CPC_OrderField_model';
import gc_CPC_OrderField_serialNumber from '@salesforce/label/c.gc_CPC_OrderField_serialNumber';
import gc_CPC_OrderField_streetAddress from '@salesforce/label/c.gc_CPC_OrderField_streetAddress';
import gc_CPC_OrderField_stateProvince from '@salesforce/label/c.gc_CPC_OrderField_stateProvince';
import gc_CPC_OrderField_zipPostalCode from '@salesforce/label/c.gc_CPC_OrderField_zipPostalCode';
import GC_CPC_Order_Reporting_Certificate_Number from '@salesforce/label/c.GC_CPC_Order_Reporting_Certificate_Number';
import GC_CPC_Order_Reporting_Status from '@salesforce/label/c.GC_CPC_Order_Reporting_Status';
import GC_CPC_Order_Reporting_Order_Date from '@salesforce/label/c.GC_CPC_Order_Reporting_Order_Date';
import GC_CPC_Order_Reporting_Certificate_Total from '@salesforce/label/c.GC_CPC_Order_Reporting_Certificate_Total';
import GC_CPC_Order_Reporting_Certificate_Spent from '@salesforce/label/c.GC_CPC_Order_Reporting_Certificate_Spent';
import GC_CPC_Order_Reporting_Certificate_Balance from '@salesforce/label/c.GC_CPC_Order_Reporting_Certificate_Balance';
import GC_CPC_Order_Reporting_Effective_Start_Date from '@salesforce/label/c.GC_CPC_Order_Reporting_Effective_Start_Date';
import GC_CPC_Order_Reporting_Mobile_Country_Code from '@salesforce/label/c.GC_CPC_Order_Reporting_Mobile_Country_Code';
import GC_CPC_Order_Reporting_Bundled from '@salesforce/label/c.GC_CPC_Order_Reporting_Bundled';
import GC_CPC_Order_Reporting_Submitted_By from '@salesforce/label/c.GC_CPC_Order_Reporting_Submitted_By';
import gc_CPC_Order_Reporting_Select_Program from '@salesforce/label/c.gc_CPC_Order_Reporting_Select_Program';
import gc_CPC_OrderField_id from '@salesforce/label/c.gc_CPC_OrderField_id';
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.GC_CA_Per_Page';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';
import gc_CPC_ItemsPerPage from '@salesforce/label/c.gc_CPC_ItemsPerPage';
import GC_CPC_Order_Reporting_No_Data from '@salesforce/label/c.GC_CPC_Order_Reporting_No_Data';
import gc_CPC_ExportToSpreadsheet from '@salesforce/label/c.gc_CPC_ExportToSpreadsheet';
import GC_CPC_OrderReportFilename from '@salesforce/label/c.GC_CPC_OrderReportFilename';
import gc_CPC_OrderNumberColumn from '@salesforce/label/c.gc_CPC_OrderNumberColumn';
import gc_CPC_OrderFieldCreate_programName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_programName';
import gc_CPC_ProgramNumber from '@salesforce/label/c.gc_CPC_ProgramNumber';

// Validation's Toast Labels
import GC_CPC_Order_Reporting_Select_Filters from '@salesforce/label/c.GC_CPC_Order_Reporting_Select_Filters';
import GC_CPC_Order_Reporting_Select_Both_Dates from '@salesforce/label/c.GC_CPC_Order_Reporting_Select_Both_Dates';
import GC_CPC_Order_Reporting_Invalid_End_Date from '@salesforce/label/c.GC_CPC_Order_Reporting_Invalid_End_Date';

// Status Combobox Labels
import gc_CPC_Order_Reporting_Pending from '@salesforce/label/c.gc_CPC_Order_Reporting_Pending';
import gc_CPC_Order_Reporting_Active from '@salesforce/label/c.gc_CPC_Order_Reporting_Active';
import gc_CPC_Order_Reporting_Expired from '@salesforce/label/c.gc_CPC_Order_Reporting_Expired';
import gc_CPC_Order_Reporting_Cancelled from '@salesforce/label/c.gc_CPC_Order_Reporting_Cancelled';

// Apex Classes
import getFilteredData from '@salesforce/apex/gc_CPC_OrderReportingController.getFilteredData';
// import getProgramNames from '@salesforce/apex/gc_CPC_OrderReportingController.getProgramNames';
import getProgramNames from '@salesforce/apex/GC_CPC_ProgramSelectionController.getProgramNames';
import isUserFromIntCountry from '@salesforce/apex/GC_CPC_ProgramSelectionController.isUserFromIntCountry'
import getDealerNames from '@salesforce/apex/gc_CPC_OrderReportingController.getDealerNames';
import getOrderNumbers from '@salesforce/apex/gc_CPC_OrderReportingController.getOrderNumbers';

	// security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end

// VAN Fields Custom Label
import Split_Party_1_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_1_Issued_Amts';
import Split_Party_2_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_2_Issued_Amts';
import Dealer_Eligible_Invoice_Date from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Date';
import Dealer_Eligible_Invoice_Number from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Number';
import Customer_Number from '@salesforce/label/c.gc_CPC_Customer_Number';
import Account_Rep from '@salesforce/label/c.gc_CPC_Account_Rep';
import Cell_phone from '@salesforce/label/c.gc_CPC_Cell_phone';
import gc_CPC_OrderFieldBusinessEntity from '@salesforce/label/c.gc_CPC_OrderFieldBusinessEntity';

const columns = [
  { label: gc_CPC_OrderNumberColumn, fieldName: 'orderNumber', initialWidth: 200, sortable: "true" },
  {
    label: GC_CPC_Order_Reporting_Order_Date, fieldName: 'orderDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_left'
    }
  },
  { label: gc_CPC_OrderFieldCreate_programName, fieldName: 'programName', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_ProgramNumber, fieldName: 'programNumber', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_companyName, fieldName: 'company', initialWidth: 200, sortable: "true" },
  { label: GC_CPC_Order_Reporting_Certificate_Number, fieldName: 'certificateNumber', initialWidth: 200, sortable: "true" },
  { label: GC_CPC_Order_Reporting_Status, fieldName: 'status', initialWidth: 200, sortable: "true" },
  {
    label: GC_CPC_Order_Reporting_Order_Amount_Issued, fieldName: 'orderAmountissued', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },{
    label: Split_Party_1_Issued_Amts, fieldName: 'sp1IssuedAmt', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },
  {
    label: Split_Party_2_Issued_Amts, fieldName: 'sp2IssuedAmt', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },
  {
    label: GC_CPC_Order_Reporting_Certificate_Total, fieldName: 'certificateTotal', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },
  {
    label: GC_CPC_Order_Reporting_Certificate_Spent, fieldName: 'certificateSpent', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },
  {
    label: GC_CPC_Order_Reporting_Certificate_Balance, fieldName: 'certificateBalance', type: 'currency', typeAttributes: {
      currencyCode: {
        fieldName: "currencyIso"
      },
      currencyDisplayAs: "code",
      style: "currency"
    }, initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_right'
    }
  },
  {
    label: gc_CPC_OrderField_ExpirationDate, fieldName: 'expirationDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_left'
    }
  },
  {
    label: GC_CPC_Order_Reporting_Effective_Start_Date, fieldName: 'effectiveStartDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_left'
    }
  },
  { label: gc_CPC_OrderField_firstName, fieldName: 'firstName', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_lastName, fieldName: 'lastName', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_email, fieldName: 'email', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_dealerName, fieldName: 'dealerName', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_dealerCode, fieldName: 'dealerCode', initialWidth: 200, sortable: "true" },
  // { label: gc_CPC_OrderField_branch, fieldName: 'branch', initialWidth: 200, sortable: "true" },
  // { label: gc_CPC_OrderField_dealerSalesRep, fieldName: 'dealerSalesRep', initialWidth: 200, sortable: "true" },
  { label: Account_Rep, fieldName: 'dealerSalesRep', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_serialNumber, fieldName: 'serialNumber', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_model, fieldName: 'model', initialWidth: 200, sortable: "true" },
  //{ label: GC_CPC_Order_Reporting_Mobile_Country_Code, fieldName: 'mobileCountryCode', initialWidth: 200, sortable: "true" },
  // { label: gc_CPC_OrderFieldCreate_phoneNumber, fieldName: 'mobileNumber', initialWidth: 200, sortable: "true" },

  { label: Cell_phone, fieldName: 'cellPhone', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderFieldCreate_phoneNumber2, fieldName: 'phoneNumber', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_streetAddress, fieldName: 'streetAddress', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_city, fieldName: 'city', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_stateProvince, fieldName: 'stateProvince', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_zipPostalCode, fieldName: 'zipPostalCode', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderField_country, fieldName: 'country', initialWidth: 200, sortable: "true" },
  { label: gc_CPC_OrderFieldCreate_Currency, fieldName: 'currencyIso', initialWidth: 200, sortable: "true" },
  { label: GC_CPC_Order_Reporting_Language, fieldName: 'language', initialWidth: 200, sortable: "true" },
  { label: GC_CPC_Order_Reporting_Bundled, fieldName: 'bundled', initialWidth: 200, sortable: "true" },
  { label: GC_CPC_Order_Reporting_Submitted_By, fieldName: 'submittedBy', initialWidth: 200, sortable: "true" },
  {
    label: Dealer_Eligible_Invoice_Date, fieldName: 'dealerInvoiceDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
      class: 'slds-text-align_left'
    }
  },
  { label: Dealer_Eligible_Invoice_Number, fieldName: 'dealerInvoiceNumber', initialWidth: 200, sortable: "true" },
  { label: Customer_Number, fieldName: 'ccid', initialWidth: 200, sortable: "true" }  
];


export default class Gc_CPC_OrderReporting extends LightningElement {

  @api menuData;

  label = {
    title,
    gc_CPC_Order_Reporting_Select_Program,
    gc_CPC_ExpirationDateError,
    gc_CPC_ExpirationDateReq,
    gc_CPC_Order_Reporting_Reset_Button,
    gc_CPC_Order_Reporting_Apply_Filters_Button,
    GC_CPC_Order_Reporting_Filters_Accordion_Title,
    GC_CPC_Order_Reporting_Aux_Title,
    GC_CPC_Order_Reporting_Dealer_Search_Input,
    GC_CPC_Order_Reporting_Certificate_Status,
    GC_CPC_Order_Reporting_Start_Date,
    GC_CPC_Order_Reporting_End_Date,
    viewLbl,
    perPageLbl,
    gc_CPC_ItemsPerPage,
    GC_CPC_Order_Reporting_No_Data,
    GC_CPC_Order_Reporting_Data_Range_Message,
    gc_CPC_ExportToSpreadsheet,
    GC_CPC_SearchOrderNumberLabel
  };

  amountLabels = {
    GC_CPC_Order_Reporting_Total_Amount,
    GC_CPC_Order_Reporting_Total_Amount_Spent,
    GC_CPC_Order_Reporting_Total_Amount_Expiring
  };

  toastLabels = {
    GC_CPC_Order_Reporting_Select_Filters,
    GC_CPC_Order_Reporting_Select_Both_Dates,
    GC_CPC_Order_Reporting_Invalid_End_Date
  }

  @track selectedFilters = 0;
  @track colapased = false;
  @track selectedProgramsIds = [];
  @track selectedDealerIds = [];
  @track selectedOrderNumberIds = [];
  @track startDate;
  @track selectedStatuses = [];
  @track endDate;
  @track search = search_label;
  @track isProgramDataLoaded = false;

  // Custom Combobox Dummy Data
  @track programComboboxOptions = [];
  @api showProgramAdditionalInfo;

  @track dealerComboboxOptions = [];
  @track orderNumberComboboxOptions = [];
  @api showDealerAdditionalInfo = false;

  @track statusComboboxOptions = [];

  @api showStatusAdditionalInfo = false;



  // Datatable and pagination
  @track columnList = columns;
  initialData = [];
  @track allData;
  data = [];

  @api programID;
  @track emptymessage = false;
  @track page = 1;
  @track perpage = 5;
  @track totalpages;
  @track pages = [];
  set_size = 5;
  @track defaultPage = 5;
  @track isPeginationVisible = true;
  //@track loadSpinners = false;

  @track searchText = '';
  @track filteredRecords;
  @track search = search_label;

  @track sortBy;
  @track sortDirection;

  @track showPageArrows = false;

  @track editFormModal = false;

  @track recordsCount = 0;
  @api selectedRecords = [];
  @track deleteDialogModal = false;

  @track disableDeleteButton = true;

  @track wiredPrograms = [];
  @track selectedProgramsCountries = [];
  @track showDealersResult = false;
  @track dealerInputValue = '';
  @track disableDealerInput = false;
  @track dealerResultList = [];
  @track trackSpinner = false;
  @track thereIsDealersSelected = false;
  @track selectedDealerListToShow = [];
  @track dealerPlaceholder = this.label.GC_CPC_Order_Reporting_Dealer_Search_Input;

  //Search order number variables
  @track showOrderNumbersResult = false;
  @track orderNumberInputValue = '';
  //@track disableOrderNumberInput = false;
  @track orderNumberResultList = [];
  @track thereIsOrderNumberSelected = false;
  @track selectedOrderNumberListToShow = [];
  @track orderNumberPlaceholder = this.label.GC_CPC_SearchOrderNumberLabel;

  selection = [];

  isPageSizeVisible = true;
  isBigHeaderRequired = true;
  isSearch = true;
  hideCheckboxColumn = true;
  selectedRowsInTable;
  aoa;
  fileName;

  @api urlOrderNumber;
  @api urlProgramId;
  @track executePreselect = false;
  @track thereIsProgramPreselected = false;
  @track isFunctionExecuted = false;
  @track isFunctionExecutedDealer = false;
  @track isFunctionExecutedProgram = false;
  @track isFunctionExecutedStatus = false;
  @track data = [];

  /**
     * Get the Record's Id from the URL
    */
  @wire(CurrentPageReference)
  getPageReferenceParameters(currentPageReference) {
    if (currentPageReference) {
      this.urlStateParameters = currentPageReference.state;
      this.setParametersBasedOnUrl();
    }
  }

  /**
   * Set the Record's Id obteined from the URL for navigation aplications
  */
  setParametersBasedOnUrl() {
    this.urlOrderNumber = this.urlStateParameters.order || null;
    this.urlProgramId = this.urlStateParameters.program || null;
  }

  @wire(getProgramNames, {})
  wiredProgramNames({ error, data }) {
    if (data) {
      this.wiredPrograms = data;
      data.map(entry => {
        var singleOption = {};
        singleOption['id'] = entry.Id;
        singleOption['label'] = entry.Name + ' - ' + ((entry.SOURCE__c)? entry.SOURCE__c : entry.Source__c) ;
        singleOption['addInfo'] = entry.AccountNumber;
        this.programComboboxOptions.push(singleOption);
      });
      this.isProgramDataLoaded = true;
    } else if (error) {

    }
  }

  @track isProgramFromIntCountry =false;

  get columnToDisplay(){
    let columnsListToReturn =JSON.parse(JSON.stringify(this.columnList));
    if(this.isProgramFromIntCountry){
        columnsListToReturn.push(
          { label: gc_CPC_OrderFieldBusinessEntity, fieldName: 'businessEntity', initialWidth: 200, sortable: "true" }
        );
    }
    return columnsListToReturn;
  }

  connectedCallback() {
    loadStyle(this, gC_Cpc_Css);
    //loadStyle(this, contractLinkCss);
    this.menuData = [
      { menuTileLabel: GC_CPC_Order_History, pageToRedirect: gc_CPC_OrderHistoryURL },
      { menuTileLabel: GC_CPC_Order_Reporting, pageToRedirect: GC_CPC_Order_ReportingURL }
    ];

    this.statusComboboxOptions = [
            { id: 'Pending', label: gc_CPC_Order_Reporting_Pending },
            { id: 'Active', label: gc_CPC_Order_Reporting_Active },
            { id: 'Expired', label: gc_CPC_Order_Reporting_Expired },
            { id: 'Canceled', label: gc_CPC_Order_Reporting_Cancelled }
          ];

      isUserFromIntCountry().then((res)=>{
      if(res){
        this.statusComboboxOptions = [
            { id: 'Pending', label: gc_CPC_Order_Reporting_Pending },
            { id: 'Active', label: gc_CPC_Order_Reporting_Active },
            { id: 'Expired', label: gc_CPC_Order_Reporting_Expired },
            { id: 'Terminated', label: 'Terminated' }
          ];
          this.isProgramFromIntCountry =res;
      }
     
     }).catch((err)=>{
    })

    // this.statusComboboxOptions = [
    //   { id: 'Pending', label: gc_CPC_Order_Reporting_Pending },
    //   { id: 'Active', label: gc_CPC_Order_Reporting_Active },
    //   { id: 'Expired', label: gc_CPC_Order_Reporting_Expired },
    //   { id: 'Canceled', label: gc_CPC_Order_Reporting_Cancelled },
    // ];

    this.showProgramAdditionalInfo = true;
    this.emptymessage = true;
    this.disableDealerInput = true;

    if(this.urlOrderNumber) {
      this.thereIsProgramPreselected = true;
    }
    this.colapased = true;
    this.preloadFilters();
  }

  
  handleToggleSection(event) {

    const accordion = this.template.querySelector('.example-accordion');
    const expandleSection = this.template.querySelector('.slds-section');
    var className = String(expandleSection.className);

    if (className.includes('slds-is-open')) {
      expandleSection.className = 'slds-section';
      this.colapased = false;
    } else {
      expandleSection.className = 'slds-section slds-is-open';
      this.colapased = true;
    }
  }

  handleFieldChanges(event) {
    var itemValue = event.target.value;
    var itemPlaceHolder = event.target.placeholder;

    if (itemValue !== null && itemValue !== '' && itemValue !== undefined) {
      if (itemPlaceHolder === this.label.GC_CPC_Order_Reporting_Start_Date) {
        this.startDate = itemValue;
      } else if (itemPlaceHolder === this.label.GC_CPC_Order_Reporting_End_Date) {
        this.endDate = itemValue;
      }
    }

    this.handleSelectedFilters();
  }

  handleSelectedFilters() {
    var countedFilters = 0;
    if (this.selectedProgramsIds.length > 0) {
      countedFilters += 1;
    }
    if (this.selectedStatuses.length > 0) {
      countedFilters += 1;
    }
    if (this.selectedDealerIds.length > 0) {
      countedFilters += 1;
    }
    if (this.selectedOrderNumberIds.length > 0) {
      countedFilters += 1;
    }
    if (this.startDate !== null && this.startDate !== '' && this.startDate !== undefined) {
      countedFilters += 1;
    }
    if (this.endDate !== null && this.endDate !== '' && this.endDate !== undefined) {
      countedFilters += 1;
    }
    this.selectedFilters = countedFilters;
  }

  noSelectedFilterToast() {
    const evt = new ShowToastEvent({
      message: GC_CPC_Order_Reporting_Select_Filters,
      variant: 'error',
    });
    this.dispatchEvent(evt);
  }

  dateRangeNoSelectedToast() {
    const evt = new ShowToastEvent({
      message: GC_CPC_Order_Reporting_Select_Both_Dates,
      variant: 'error',
    });
    this.dispatchEvent(evt);
  }

  startDateInvalidToast() {
    const evt = new ShowToastEvent({
      message: GC_CPC_Order_Reporting_Invalid_End_Date,
      variant: 'error',
    });
    this.dispatchEvent(evt);
  }

  handleApplyFilters(event) {
    // Apply Filters Function
    if (this.selectedFilters === 0) {
      this.noSelectedFilterToast();
      return;
    } else {
      var thereIsStartDate = (this.startDate !== null && this.startDate !== undefined) ? true : false;
      var thereIsEndtDate = (this.endDate !== null && this.endDate !== undefined) ? true : false;
      if ((thereIsStartDate && !thereIsEndtDate) || (!thereIsStartDate && thereIsEndtDate)) {
        this.dateRangeNoSelectedToast();
        return;
      }

      if (this.startDate > this.endDate) {
        this.startDateInvalidToast();
        return;
      }

      this.handleLoadFilterData();
    }
  }

  handleResetFilters(event) {
    this.selectedFilters = 0;
    this.selectedProgramsIds = [];
    this.selectedDealerIds = [];
    this.startDate = null;
    this.selectedStatuses = [];
    this.endDate = null;
    this.selectedProgramsCountries = [];
    this.dealerComboboxOptions = [];
    this.dealerResultList = [];
    this.showDealersResult = false;
    this.dealerInputValue = '';
    this.orderNumberInputValue = '';
    this.disableDealerInput = true;
    this.thereIsDealersSelected = false;
    this.selectedDealerListToShow = [];
    this.selectedOrderNumberIds = [];
    this.selectedOrderNumberListToShow = [];
    this.orderNumberComboboxOptions = [];
    this.programComboboxOptions = [];
    this.orderNumberPlaceholder = this.label.GC_CPC_SearchOrderNumberLabel;
    this.dealerPlaceholder = this.label.GC_CPC_Order_Reporting_Dealer_Search_Input;
    this.template.querySelector('c-gc_-C-P-C_-custom-combobox').resetCustomCombobox();
    this.template.querySelector('.statusesCombobox').resetCustomCombobox();
  }

  handleSelectedPrograms(event) {
    this.isFunctionExecutedProgram = true;
    this.selectedProgramsIds = event.detail;
    for (const program of this.wiredPrograms) {
      if (this.selectedProgramsIds.includes(program.Id) && !this.selectedProgramsCountries.includes(program.SOURCE__c)) {
        this.selectedProgramsCountries.push(program.SOURCE__c);
      }
    }
    this.disableDealerInput = false;
    this.handleSelectedFilters();
  }

  // Dealer Input Functionality
  async handleLoadDealers() {
    const tokenData ={
      programsCountryCodes: this.selectedProgramsCountries,
      searchTerm: this.dealerInputValue
    };
    getsignedEncryption({
      token: btoa(JSON.stringify(tokenData)),
    }).then((result) =>{
        getDealerNames({ token : result }).then(dealers => {
        this.dealerComboboxOptions = [];
        this.dealerResultList = [];
        dealers.forEach(dealer => {
          // Check if the current dealer is already on the list of slected dealers for avoid showing duplicates
          var dealerAlreadySelected = false;
          this.selectedDealerListToShow.forEach(selectedDealer => {
            if (selectedDealer.id === dealer.Id) {
              dealerAlreadySelected = true;
            }
          });

          // Pushing dealers only when they are not in the selected list
          if (!dealerAlreadySelected) {
            // Break the references with the dealers list
            var singleOption = {};
            singleOption['id'] = dealer.Id;
            singleOption['label'] = dealer.Name;
            singleOption['addInfo'] = dealer.Dealer_Code_del__c || '';
            singleOption['checked'] = false;

            // Check if the dealers retrieved are already in the list of options
            this.dealerComboboxOptions.push(JSON.parse(JSON.stringify(singleOption)));
            this.dealerResultList.push(singleOption);
          }
        });
        this.dealerResultList = Array.from(new Set(this.dealerResultList));
        this.disableDealerInput = false;
      });
    }).catch((error) =>{

    });
		
    
  }

  async handleShowDealer(event) {
    this.isFunctionExecutedDealer = true;
    this.dealerInputValue = event.target.value;

    if (this.dealerInputValue.length >= 3) {
      await this.handleLoadDealers();
      this.showDealersResult = true;
      //this.wiredDealersNames();

    } else {
      if (!this.thereIsDealersSelected) {
        this.showDealersResult = false;
      } else {
        this.dealerResultList = [];
      }
    }
  }

  handleReOpenDealerresults(event) {
    this.isFunctionExecutedDealer = true;
    this.searchForSelectedDealers();
    if (this.thereIsDealersSelected || this.dealerInputValue.length >= 3) {
      this.showDealersResult = true;
    }
  }

  handleleave() {

    let sddcheck = this.showDealersResult;

    if (sddcheck) {
      this.showDealersResult = false;
    }
  }

  handleSelectedDealers(event) {
    this.isFunctionExecutedDealer = true;
    var selectedDealerId = event.currentTarget.dataset.id;
    this.dealerResultList.forEach(dealer => {
      if (dealer.id === selectedDealerId) {
        dealer.checked = false;
        var dealerAlreadySelected = false;
        this.selectedDealerListToShow.forEach(selectedDealer => {
          if (selectedDealer.id === dealer.Id) {
            dealerAlreadySelected = true;
          }
        });

        if (!dealerAlreadySelected) {
          var singleOption = {};
          singleOption['id'] = dealer.id;
          singleOption['label'] = dealer.label;
          singleOption['addInfo'] = dealer.addInfo || '';
          singleOption['checked'] = true;
          this.selectedDealerListToShow.push(singleOption);
          this.dealerResultList = this.dealerResultList.filter(dealerAvailable => dealerAvailable.id !== dealer.id);
        }
        if (!this.selectedDealerIds.includes(selectedDealerId)) {
          this.selectedDealerIds.push(selectedDealerId);
        }
        this.searchForSelectedDealers();
      }
    });
    this.handleSelectedFilters();
  }

  handleUnselectedDealers(event) {
    this.isFunctionExecutedDealer = true;
    var selectedDealerId = event.currentTarget.dataset.id;
    this.selectedDealerListToShow.forEach(dealer => {
      if (dealer.id === selectedDealerId) {
        dealer.checked = false;
        this.selectedDealerListToShow = this.selectedDealerListToShow.filter(dealerSelected => dealerSelected.id !== selectedDealerId);
        this.handleLoadDealers();
        if (this.selectedDealerIds.includes(selectedDealerId)) {
          this.selectedDealerIds = this.selectedDealerIds.filter(id => id !== selectedDealerId);
        }
        this.searchForSelectedDealers();
      }
    });
    this.handleSelectedFilters();
  }

  searchForSelectedDealers() {
    this.thereIsDealersSelected = (this.selectedDealerIds.length > 0) ? true : false;
    if (this.thereIsDealersSelected) {
      this.dealerPlaceholder = this.label.GC_CPC_Order_Reporting_Dealer_Search_Input + '(' + this.selectedDealerIds.length + ' ' + this.label.GC_CPC_Order_Reporting_Aux_Title + ')';
    } else {
      this.dealerPlaceholder = this.label.GC_CPC_Order_Reporting_Dealer_Search_Input;
    }
  }

  handleSelectedStatuses(event) {
    this.isFunctionExecutedStatus = true;
    this.selectedStatuses = event.detail;
    this.handleSelectedFilters();
  }

  handleLoadFilterData() {
    this.trackSpinner = true;
    // Clean all the varibles for the pagination
    this.refreshPaginationData();
    const tokenData ={
        programsList: this.selectedProgramsIds, 
        dealersList: this.selectedDealerIds, 
        statusList: this.selectedStatuses, 
        startDate: this.startDate, 
        endDate: this.endDate, 
        orderNumberList: this.selectedOrderNumberIds };
        getsignedEncryption({
          token:  btoa(JSON.stringify(tokenData)),
        }).then((result) =>{
          getFilteredData({ token : result } )
            .then(orddata => {
              let finalData = [];
              this.fileName = GC_CPC_OrderReportFilename + (new Date().getMonth() + 1) + "_" + new Date().getDate() + "_" + new Date().getFullYear() + ".xlsx";
              if(this.isProgramFromIntCountry){
                  var headers = [gc_CPC_OrderField_id,gc_CPC_OrderNumberColumn, GC_CPC_Order_Reporting_Order_Date, gc_CPC_OrderFieldCreate_programName, gc_CPC_ProgramNumber, gc_CPC_OrderField_companyName, 
                                GC_CPC_Order_Reporting_Certificate_Number, GC_CPC_Order_Reporting_Status, GC_CPC_Order_Reporting_Order_Amount_Issued,Split_Party_1_Issued_Amts,Split_Party_2_Issued_Amts, 
                                GC_CPC_Order_Reporting_Certificate_Total, GC_CPC_Order_Reporting_Certificate_Spent, GC_CPC_Order_Reporting_Certificate_Balance, gc_CPC_OrderField_ExpirationDate, 
                                GC_CPC_Order_Reporting_Effective_Start_Date, gc_CPC_OrderField_firstName, gc_CPC_OrderField_lastName, gc_CPC_OrderField_email, gc_CPC_OrderField_dealerName,
                                gc_CPC_OrderField_dealerCode, Account_Rep,
                                // gc_CPC_OrderField_branch,
                                //  gc_CPC_OrderField_dealerSalesRep, 
                                gc_CPC_OrderField_serialNumber, gc_CPC_OrderField_model, GC_CPC_Order_Reporting_Mobile_Country_Code,Cell_phone, gc_CPC_OrderFieldCreate_phoneNumber2, 
                                // gc_CPC_OrderFieldCreate_phoneNumber,
                                gc_CPC_OrderField_streetAddress, gc_CPC_OrderField_city, gc_CPC_OrderField_stateProvince, gc_CPC_OrderField_zipPostalCode, gc_CPC_OrderField_country, gc_CPC_OrderFieldCreate_Currency, 
                                GC_CPC_Order_Reporting_Language, GC_CPC_Order_Reporting_Bundled, GC_CPC_Order_Reporting_Submitted_By, 
                                Dealer_Eligible_Invoice_Date, Dealer_Eligible_Invoice_Number, Customer_Number,gc_CPC_OrderFieldBusinessEntity
                              ];
                this.aoa = [headers].concat(orddata.map(record => [
                  record.id,
                  record.orderNumber,
                  record.orderDate,
                  record.programName,
                  record.programNumber,
                  record.company,
                  record.certificateNumber,
                  record.status,
                  record.orderAmountissued,
                  record.sp1IssuedAmt,
                  record.sp2IssuedAmt,
                  record.certificateTotal,
                  record.certificateSpent,
                  record.certificateBalance,
                  record.expirationDate,
                  record.effectiveStartDate,
                  record.firstName,
                  record.lastName,
                  record.email,
                  record.dealerName,
                  record.dealerCode,
                  record.dealerSalesRep,
                  // record.branch,
                  // record.dealerSalesRep,
                  record.serialNumber,
                  record.model,
                  record.mobileCountryCode,
                  // record.mobileNumber,
                  record.cellPhone,
                  record.phoneNumber,
                  record.streetAddress,
                  record.city,
                  record.stateProvince,
                  record.zipPostalCode,
                  record.country,
                  record.currencyIso,
                  record.language,
                  record.bundled,
                  record.submittedBy,
                  record.dealerInvoiceDate,
                  record.dealerInvoiceNumber,
                  record.ccid,
                  record.businessEntity
                ]));
              }else{
                  var headers = [gc_CPC_OrderField_id,gc_CPC_OrderNumberColumn, GC_CPC_Order_Reporting_Order_Date, gc_CPC_OrderFieldCreate_programName, gc_CPC_ProgramNumber, gc_CPC_OrderField_companyName, 
                                GC_CPC_Order_Reporting_Certificate_Number, GC_CPC_Order_Reporting_Status, GC_CPC_Order_Reporting_Order_Amount_Issued,Split_Party_1_Issued_Amts,Split_Party_2_Issued_Amts, 
                                GC_CPC_Order_Reporting_Certificate_Total, GC_CPC_Order_Reporting_Certificate_Spent, GC_CPC_Order_Reporting_Certificate_Balance, gc_CPC_OrderField_ExpirationDate, 
                                GC_CPC_Order_Reporting_Effective_Start_Date, gc_CPC_OrderField_firstName, gc_CPC_OrderField_lastName, gc_CPC_OrderField_email, gc_CPC_OrderField_dealerName,
                                gc_CPC_OrderField_dealerCode, Account_Rep,
                                // gc_CPC_OrderField_branch,
                                //  gc_CPC_OrderField_dealerSalesRep, 
                                gc_CPC_OrderField_serialNumber, gc_CPC_OrderField_model, GC_CPC_Order_Reporting_Mobile_Country_Code,Cell_phone, gc_CPC_OrderFieldCreate_phoneNumber2, 
                                // gc_CPC_OrderFieldCreate_phoneNumber,
                                gc_CPC_OrderField_streetAddress, gc_CPC_OrderField_city, gc_CPC_OrderField_stateProvince, gc_CPC_OrderField_zipPostalCode, gc_CPC_OrderField_country, gc_CPC_OrderFieldCreate_Currency, 
                                GC_CPC_Order_Reporting_Language, GC_CPC_Order_Reporting_Bundled, GC_CPC_Order_Reporting_Submitted_By, 
                                Dealer_Eligible_Invoice_Date, Dealer_Eligible_Invoice_Number, Customer_Number
                              ];
                this.aoa = [headers].concat(orddata.map(record => [
                  record.id,
                  record.orderNumber,
                  record.orderDate,
                  record.programName,
                  record.programNumber,
                  record.company,
                  record.certificateNumber,
                  record.status,
                  record.orderAmountissued,
                  record.sp1IssuedAmt,
                  record.sp2IssuedAmt,
                  record.certificateTotal,
                  record.certificateSpent,
                  record.certificateBalance,
                  record.expirationDate,
                  record.effectiveStartDate,
                  record.firstName,
                  record.lastName,
                  record.email,
                  record.dealerName,
                  record.dealerCode,
                  record.dealerSalesRep,
                  // record.branch,
                  // record.dealerSalesRep,
                  record.serialNumber,
                  record.model,
                  record.mobileCountryCode,
                  // record.mobileNumber,
                  record.cellPhone,
                  record.phoneNumber,
                  record.streetAddress,
                  record.city,
                  record.stateProvince,
                  record.zipPostalCode,
                  record.country,
                  record.currencyIso,
                  record.language,
                  record.bundled,
                  record.submittedBy,
                  record.dealerInvoiceDate,
                  record.dealerInvoiceNumber,
                  record.ccid
                ]));
              }

              for (var i = 0; i < orddata.length; i++) {
                /**fix for US - 25413 : Date display issue in order history page*/
                const dateObj = this.getValue(orddata[i].orderDate);
                const formattedDate = dateObj.split(' ')[0];
                let clDataObj ={
                  Id: this.getValue(orddata[i].Id),
                  orderNumber: this.getValue(orddata[i].orderNumber),
                  orderDate: formattedDate,
                  programName: this.getValue(orddata[i].programName),
                  programNumber: this.getValue(orddata[i].programNumber),
                  company: this.getValue(orddata[i].company),
                  certificateNumber: this.getValue(orddata[i].certificateNumber),
                  status: this.getValue(orddata[i].status),
                  orderAmountissued: this.getValue(orddata[i].orderAmountissued),
                  certificateTotal: this.getValue(orddata[i].certificateTotal),
                  certificateSpent: this.getValue(orddata[i].certificateSpent),
                  certificateBalance: this.getValue(orddata[i].certificateBalance),
                  expirationDate: this.getValue(orddata[i].expirationDate),
                  effectiveStartDate: this.getValue(orddata[i].effectiveStartDate),
                  firstName: this.getValue(orddata[i].firstName),
                  lastName: this.getValue(orddata[i].lastName),
                  email: this.getValue(orddata[i].email),
                  dealerName: this.getValue(orddata[i].dealerName),
                  dealerCode: this.getValue(orddata[i].dealerCode),
                  // branch: this.getValue(orddata[i].branch),
                  dealerSalesRep: this.getValue(orddata[i].dealerSalesRep),
                  serialNumber: this.getValue(orddata[i].serialNumber),
                  model: this.getValue(orddata[i].model),
                  mobileCountryCode: this.getValue(orddata[i].mobileCountryCode),
                  // mobileNumber: this.getValue(orddata[i].mobileNumber),
                  phoneNumber: this.getValue(orddata[i].phoneNumber),
                  streetAddress: this.getValue(orddata[i].streetAddress),
                  city: this.getValue(orddata[i].city),
                  stateProvince: this.getValue(orddata[i].stateProvince),
                  zipPostalCode: this.getValue(orddata[i].zipPostalCode),
                  country: this.getValue(orddata[i].country),
                  currencyIso: this.getValue(orddata[i].currencyIso),
                  language: this.getValue(orddata[i].language),
                  bundled: this.getValue(orddata[i].bundled),
                  submittedBy: this.getValue(orddata[i].submittedBy),
                  sp1IssuedAmt : this.getValue(orddata[i].sp1IssuedAmt),
                  sp2IssuedAmt : this.getValue(orddata[i].sp2IssuedAmt),
                  dealerInvoiceDate : this.getValue(orddata[i].dealerInvoiceDate),
                  dealerInvoiceNumber : this.getValue(orddata[i].dealerInvoiceNumber),
                  ccid : this.getValue(orddata[i].ccid),
                  dealerSalesRep : this.getValue(orddata[i].dealerSalesRep),
                  cellPhone : this.getValue(orddata[i].cellPhone)
                }
                if(this.isProgramFromIntCountry){
                    clDataObj['businessEntity'] = this.getValue(orddata[i].businessEntity);
                }

                finalData.push(clDataObj);
              }
              this.trackSpinner = false;
              this.initialData = [...finalData];
              this.paginationStart();
            });
        })
        .catch((error) =>{

        });
    
  }

  // Refresh Pagination Data
  refreshPaginationData() {
    this.data = [];
    this.initialData = [];
    this.allData = [];
    this.page = 1;
    this.perpage = 5;
    this.totalpages;
    this.pages = [];
    this.set_size = 5;
    this.defaultPage = 5;
    this.currentPageData;
    this.pagesList;
    this.template.querySelector("select").value = "5";
  }

  // Table and Pagination functionality

  paginationStart() {
    if (this.initialData) {
      this.data = this.initialData;
      this.allData = this.initialData;
      this.setPages(this.data);
      this.trackSpin = this.loadSpinners;

      if (this.initialData.length == 0) {
        this.emptymessage = true;
      } else {
        this.emptymessage = false;
      }

      this.pagesList;
    }
  }

  setPages = (initialData) => {
    let numberOfPages = Math.ceil(initialData.length / this.perpage);
    if (numberOfPages > 0)
      this.showPageArrows = true;
    else
      this.showPageArrows = false;

    for (let index = 1; index <= numberOfPages; index++) {
      this.pages.push(index);
    }
  }

  getValue(field) {

    return (field) ? field : '';

  }

  pageData = () => {
    let page = this.page;
    let perpage = this.perpage;
    let startIndex = (page * perpage) - perpage;
    let endIndex = (page * perpage);
    return this.data.slice(startIndex, endIndex);
  }

  get pagesList() {
    let mid = Math.floor(this.set_size / 2) + 1;
    if (this.page > mid) {
      this.totalpages = this.pages.slice(this.page - mid, this.page + mid - 1); // added this to solve pagination number issue-7629
      return this.pages.slice(this.page - mid, this.page + mid - 1);
    }
    this.totalpages = this.pages.slice(0, this.set_size);
    return this.totalpages;
  }

  get currentPageData() {
    return this.pageData();
  }

  get hasPrev() {
    return this.page > 1;
  }

  get hasNext() {
    return this.page < this.pages.length
  }

  onNext = () => {
    ++this.page;
    this.pagesList; // added this to solve pagination number issue-7629

    // START This logic is used to maintaim selction of row after page switch in data table
    this.template.querySelector(
      '[data-id="datarow"]'
    ).selectedRows = this.selection;
    // END This logic is used to maintaim selction of row after page switch in data table

  }

  onPrev = () => {
    --this.page;
    this.pagesList; // added this to solve pagination number issue-7629


    // START This logic is used to maintaim selction of row after page switch in data table
    this.template.querySelector(
      '[data-id="datarow"]'
    ).selectedRows = this.selection;
    // END This logic is used to maintaim selction of row after page switch in data table

  }

  onPageClick = (e) => {

    //this.template.querySelector('.paginationbtnbackg').classList.remove('bordered');
    this.page = parseInt(e.target.dataset.id, 10);
    // this.template.querySelector('.bordered').classList.remove('bordered');
    // START This logic is used to maintaim selction of row after page switch in data table
    this.template.querySelector(
      '[data-id="datarow"]'
    ).selectedRows = this.selection;
    // END This logic is used to maintaim selction of row after page switch in data table

  }

  updatePageSize(event) {
    this.pages = [];
    this.page = 1; // added this to solve pagination number issue-7629
    this.perpage = event.target.value;
    this.set_size = event.target.value;

    this.setPages(this.data);
    this.pagesList;
  }

  filterRecords(startingIndex) {
    if (this.filteredRecords && this.filteredRecords.length > 0) {
      this.data = this.filteredRecords;

      // To manage the paggination on search
      this.loadSpinners = false;
      this.emptymessage = false;
      this.trackSpin = false;
      this.pages = [];
      this.page = 1;

      this.accdata = this.data;
      this.loadSpinners = true;
      this.columns = this.columnList;

      this.setPages(this.data);
      this.trackSpin = this.loadSpinners;

      // To manage the paggination on search

    } else {
      this.data = [];
    }

  }

  get options() {
    return [{
      label: '10',
      value: '10'
    },
    {
      label: '25',
      value: '25'
    },
    {
      label: '50',
      value: '50'
    },
    {
      label: '100',
      value: '100'
    },
    ];
  }

  onClickRowAction(event) {
    const datarec = event.detail.row;

    if (event.detail.action.name == 'edit') {
      const selectedId = new CustomEvent("selectedrec", {
        detail: datarec
      });
      // Dispatches the event.
      this.dispatchEvent(selectedId);
    }

    if (event.detail.action.name == 'delete') {
      this.deleteDialogModal = true;
      this.selectedRecords.push(event.detail.row.Id);
    }
  }

  searchData(event) {
    this.searchText = event.target.value;
    if (this.searchText && this.searchText.length >= 1) {
      var filteredRecords = [];
      for (var index in this.initialData) {
        var record = this.initialData[index];
        for (var key in record) {
          var value = record[key].toString();
          if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
            filteredRecords.push(record);
          }
        }
      }
      //this.filteredRecords = filteredRecords;
      this.filteredRecords = this.removeDuplicates(filteredRecords);

    } else {
      this.filteredRecords = this.allData;

    }
    this.filterRecords(0);
  }


  @api changeProgram(newID) {
    this.orddata = [];
    this.data = [];
    this.initialData = [];
    this.emptymessage = false;
    this.trackSpin = false;
    this.pages = [];
    this.programID = newID;
    this.page = 1;
    this.sortBy = "";
    this.getResults(this.programID);
    this.disableDeleteButton = true;
    return true;
  }

  removeDuplicates(listData) {
    var jsonObject = listData.map(JSON.stringify);

    var uniqueSet = new Set(jsonObject);
    var uniqueArray = Array.from(uniqueSet).map(JSON.parse);

    return uniqueArray;
  }
  //Handle Sort
  handleSortdata(event) {
    // field name
    this.sortBy = event.detail.fieldName;
    // sort direction
    this.sortDirection = event.detail.sortDirection;
    if (this.sortBy === 'orderAmountissued' || this.sortBy === 'certificateBalance' || this.sortBy === 'certificateSpent' || this.sortBy === 'certificateTotal' || this.sortBy === 'orderNumber' || this.sortBy === 'programNumber') {
      this.sortDataNumbers(event.detail.fieldName, event.detail.sortDirection);
    } else {
      // calling sortdata function to sort the data based on direction and selected field
      this.sortData(event.detail.fieldName, event.detail.sortDirection);
    }
  }


  sortDataNumbers(fieldname, direction) {
    let parseNumberData = this.data;
    const numberPrimer = (value) => (('' + value).match(/^\d+(\.\d+)*$/) ? parseFloat(value) : value);
    let isReverse = direction === 'asc' ? 1 : -1;
    // sorting data
    parseNumberData.sort((x, y) => {
      x = numberPrimer(x[fieldname]) ? numberPrimer(x[fieldname]) : ''; // handling null values
      y = numberPrimer(y[fieldname]) ? numberPrimer(y[fieldname]) : '';
      // sorting values based on direction
      return isReverse * ((x > y) - (y > x));
    });
    this.data = parseNumberData;
  }

  sortData(fieldname, direction) {
    // serialize the data before calling sort function
    let parseData = JSON.parse(JSON.stringify(this.data));
    // Return the value stored in the field
    let keyValue = (a) => {
      return typeof a[fieldname] == 'string' ? a[fieldname].toLowerCase() : a[fieldname];
    };
    // cheking reverse direction 
    let isReverse = direction === 'asc' ? 1 : -1;
    // sorting data 
    parseData.sort((x, y) => {
      x = keyValue(x) ? keyValue(x) : ''; // handling null values
      y = keyValue(y) ? keyValue(y) : '';
      // sorting values based on direction
      return isReverse * ((x > y) - (y > x));
    });
    // set the sorted data to data table data
    this.data = parseData;
  }

  @api async download() {
    await loadScript(this, sheetjs);
    var wb = XLSX.utils.book_new();
    var ws = XLSX.utils.aoa_to_sheet(this.aoa);
    XLSX.utils.book_append_sheet(wb, ws, "Data");
    XLSX.writeFile(wb, this.fileName);
  };

  get programOptions() {
    this.programComboboxOptions.sort(function (a, b) { return (a.label > b.label) ? 1 : ((b.label > a.label) ? -1 : 0); });
    return this.programComboboxOptions;
  }

  handleProgramInputSelected(event) {
    this.isFunctionExecutedProgram = event.detail;
  }

  handleStatusesInputSelected(event) {
    this.isFunctionExecutedStatus = event.detail;
  }

  handleHideResults() {
    if(this.isFunctionExecutedProgram === false) {
      this.template.querySelector('.programsCombobox').hideResults();
    }

    if(this.isFunctionExecutedStatus === false) {
      this.template.querySelector('.statusesCombobox').hideResults();
    }

    if(this.isFunctionExecuted === false) {
      this.showOrderNumbersResult = false;
      this.orderNumberInputValue = '';
    }
    if(this.isFunctionExecutedDealer === false) {
      this.showDealersResult = false;
      this.dealerInputValue = '';

    }
    
    this.isFunctionExecuted = false;
    this.isFunctionExecutedDealer = false;
    this.isFunctionExecutedProgram = false;
    this.isFunctionExecutedStatus = false;
  }

  // Order Number Input Functionality
  async handleLoadOrderNumber() {
    const searchTerm ={
      searchTerm: this.orderNumberInputValue
    }; 
   await getsignedEncryption({
      token: btoa(JSON.stringify(searchTerm))
    }).then((result) =>{
        getOrderNumbers({ token : result }).then(orders => {
        this.orderNumberComboboxOptions = [];
        this.orderNumberResultList = [];
        orders.forEach(order => {
          // Check if the current dealer is already on the list of slected dealers for avoid showing duplicates
          var orderAlreadySelected = false;         
          this.selectedOrderNumberListToShow.forEach(selectedOrder => {
            if (selectedOrder.id === order.Id) {
              orderAlreadySelected = true;
            }
          });

          // Pushing dealers only when they are not in the selected list
          if (!orderAlreadySelected) {
            // Break the references with the dealers list
            var singleOption = {};
            singleOption['id'] = order.Id;
            singleOption['label'] = order.Name;
            singleOption['addInfo'] = order.Order_Number__c || '';
            singleOption['checked'] = false;

            // Check if the dealers retrieved are already in the list of options
            this.orderNumberComboboxOptions.push(JSON.parse(JSON.stringify(singleOption)));
            this.orderNumberResultList.push(singleOption);
          }
        });
        this.orderNumberResultList = Array.from(new Set(this.orderNumberResultList));
        // this.orderNumberResultList = [...new Map(this.orderNumberResultList.map(item => [item.id, item])).values()];
        this.disableDealerInput = false;
        this.executePreselect = true;
      });
    }).catch((error)=>{
      
    });
   
  }

  handleShowOrderNumber(event) {
    this.isFunctionExecuted = true;
    this.orderNumberInputValue = event.target.value;

    if (this.orderNumberInputValue.length >= 3) {
      this.handleLoadOrderNumber();
      this.showOrderNumbersResult = true;
      //this.wiredDealersNames();

    } else {
      if (!this.thereIsOrderNumberSelected) {
        this.showOrderNumbersResult = false;
      } else {
        this.orderNumberResultList = [];
      }
    }
  }

  handleReOpenOrderNumberresults(event) {
    this.isFunctionExecuted = true;
    this.searchForSelectedOrderNumbers();
    if (this.thereIsOrderNumberSelected || this.orderNumberInputValue.length >= 3) {
      this.showOrderNumbersResult = true;
    }
  }

   handleSelectedOrderNumbers(event) {
    this.isFunctionExecuted = true;
    var selectedOrderId = '';
    if (this.urlOrderNumber) {
      this.orderNumberResultList.forEach(order => {
        if(order.addInfo === this.urlOrderNumber) {
          selectedOrderId = order.id;
        }
      });
    } 

    if (event) {
      selectedOrderId = event.currentTarget.dataset.id;
    }

    this.orderNumberResultList.forEach(order => {
      if (order.id === selectedOrderId) {
        order.checked = false;
        var orderAlreadySelected = false;
        this.selectedOrderNumberListToShow.forEach(selectedOrder => {
          if (selectedOrder.id === order.Id) {
            orderAlreadySelected = true;
          }
        });

        if (!orderAlreadySelected) {
          var singleOption = {};
          singleOption['id'] = order.id;
          singleOption['label'] = order.label;
          singleOption['addInfo'] = order.addInfo || '';
          singleOption['checked'] = true;
          this.selectedOrderNumberListToShow.push(singleOption);
          this.orderNumberResultList = this.orderNumberResultList.filter(orderAvailable => orderAvailable.id !== order.id);
        }
        if (!this.selectedOrderNumberIds.includes(selectedOrderId)) {
          this.selectedOrderNumberIds.push(selectedOrderId);
        }
        this.searchForSelectedOrderNumbers();
      }
    });
    this.handleSelectedFilters();
  }

  handleUnselectedOrderNumbers(event) {
    this.isFunctionExecuted = true;
    var selectedOrderId = event.currentTarget.dataset.id;
    this.selectedOrderNumberListToShow.forEach(order => {
      if (order.id === selectedOrderId) {
        order.checked = false;
        this.selectedOrderNumberListToShow = this.selectedOrderNumberListToShow.filter(orderSelected => orderSelected.id !== selectedOrderId);
        this.handleLoadOrderNumber();
        if (this.selectedOrderNumberIds.includes(selectedOrderId)) {
          this.selectedOrderNumberIds = this.selectedOrderNumberIds.filter(id => id !== selectedOrderId);
        }
        this.searchForSelectedOrderNumbers();
      }
    });
    this.handleSelectedFilters();
  }

  searchForSelectedOrderNumbers() {
    this.thereIsOrderNumberSelected = (this.selectedOrderNumberIds.length > 0) ? true : false;
    if (this.thereIsOrderNumberSelected) {
      this.orderNumberPlaceholder = this.label.GC_CPC_SearchOrderNumberLabel + '(' + this.selectedOrderNumberIds.length + ' ' + this.label.GC_CPC_Order_Reporting_Aux_Title + ')';
    } else {
      this.orderNumberPlaceholder = this.label.GC_CPC_SearchOrderNumberLabel;
    }
  }

  async preloadOrderNumber() {
    return this.handleLoadOrderNumber();
  }

  preselectOrders() {
    this.handleSelectedOrderNumbers();
  }

  preloadFilters() {
    if (this.urlOrderNumber && this.urlProgramId) {
      this.orderNumberInputValue = this.urlOrderNumber;
      this.preloadOrderNumber().then(result => {
        this.preselectOrders();
        //this.handleToggleSection();
        this.handleLoadFilterData();
        this.isFunctionExecuted = false;
        this.isFunctionExecutedDealer = false;
      });
    }
  }

}