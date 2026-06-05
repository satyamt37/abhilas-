import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CurrentPageReference } from 'lightning/navigation';
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFIELD from '@salesforce/schema/User.Name';
import userEmailFIELD from '@salesforce/schema/User.Email';
import getPartDetails from "@salesforce/apex/GC_CVA_PartDetailsController.getPartDetails";
import updateCheckBox from "@salesforce/apex/GC_CVA_PartDetailsController.updateCheckBox";
import createCaseRecord from "@salesforce/apex/GC_CVA_PartDetailsController.createCaseForAddressChangeRequest";
import showAccountsForAccordion from "@salesforce/apex/GC_CVA_PartDetailsController.showAccountsForAccordion";
import requestExtension from "@salesforce/apex/GC_CVA_PartDetailsController.requestExtension";
import getExtensionPickListValues from "@salesforce/apex/GC_CVA_PartDetailsController.getExtensionPickListValues";
import createCaseForRequestTransfer from "@salesforce/apex/GC_CVA_PartDetailsController.createCaseForRequestTransfer";
import createCaseForAddContact from "@salesforce/apex/GC_CVA_PartDetailsController.createCaseForAddContact"
import showAssetForAccordion from "@salesforce/apex/GC_CVA_PartDetailsController.showAssetForAccordion";
//import getCountrySetting from "@salesforce/apex/GC_CVA_Utilities.getCountrySetting";
import getCFASShippingNumber from "@salesforce/apex/GC_CVA_Utilities.getCFASShippingNumber";
import { toNorthAmericanPhoneNumber, toCurrency } from 'c/gc_CVA_Utilities';
import getPublicNotes  from "@salesforce/apex/GC_CVA_PartDetailsController.getPublicNotes";
import saveDealerComment from "@salesforce/apex/GC_CVA_PartDetailsController.saveDealerComment";
import createReimbursementRequest from "@salesforce/apex/GC_CVA_PartDetailsController.createReimbursementRequest";
import partsCallout from "@salesforce/apex/GC_CVA_Parts_Callout.partsCallout";
import checkduplicateReimburseRequest from "@salesforce/apex/GC_CVA_PartDetailsController.checkduplicateReimburseRequest";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import getSetting from '@salesforce/apex/GC_CVA_Utilities.getSetting';
import getContractDetails from "@salesforce/apex/GC_CVA_PartDetailsController.getContractDetails";
import updateToggle from "@salesforce/apex/GC_CVA_PartDetailsController.updateToggle";
import getPartsReimbursementLookupLink from "@salesforce/apex/GC_CVA_PartDetailsController.getPartsReimbursementLookupLink";
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';

/* custom labels */
import service_interval_details from "@salesforce/label/c.GC_CVA_Service_Interval_Details";
import change_address from "@salesforce/label/c.GC_CVA_Change_Address";
import interval from "@salesforce/label/c.GC_CVA_Interval";
import expiration_date from "@salesforce/label/c.GC_CVA_Expiration_Date";
import change_address_request from "@salesforce/label/c.GC_CVA_Change_Address_Request";
import current_address from "@salesforce/label/c.GC_CVA_Current_Address";
import address_line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import address_line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2_optional";
import city from "@salesforce/label/c.GC_CVA_City";
import state from "@salesforce/label/c.GC_CVA_State";
import postal_code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import relevant_notes from "@salesforce/label/c.GC_CVA_Relevant_Notes";
import cancel from "@salesforce/label/c.GC_CVA_Cancel";
import reimbursement_total from "@salesforce/label/c.GC_CVA_Reimbursement_Total";
import dealer_receiving_transfer from "@salesforce/label/c.GC_CVA_Dealer_Receiving_Transfer";
import machine_address_line_1 from "@salesforce/label/c.GC_CVA_Machine_Address_Line_1";
import machine_address_line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2";
import customer_name from "@salesforce/label/c.GC_CVA_Customer_Name";
import customer_email from "@salesforce/label/c.GC_CVA_Customer_Email";
import notes from "@salesforce/label/c.GC_CVA_Notes";
import submit from "@salesforce/label/c.GC_CVA_Submit";
// import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import part_num_label from "@salesforce/label/c.GC_CVA_Part_Number";
import part_name_label from "@salesforce/label/c.GC_CVA_Part_Name";
import quantity_label from "@salesforce/label/c.GC_CVA_Quantity";
import part_price_label from "@salesforce/label/c.GC_CVA_Part_Price";
import total_price_label from "@salesforce/label/c.GC_CVA_Total_Price";
import content_id_label from "@salesforce/label/c.GC_CVA_Content_Id";
import reimbursement from "@salesforce/label/c.GC_CVA_Reimbursement";
import request_reimbursement from "@salesforce/label/c.GC_CVA_Request_Reimbursement";
import request_reimburse_text from "@salesforce/label/c.GC_CVA_Request_Reimbursement_Text";
import transfer from "@salesforce/label/c.GC_CVA_Transfer";
import request_transfer from "@salesforce/label/c.GC_CVA_Request_Transfer";
import transfer_text from "@salesforce/label/c.GC_CVA_Transfer_Text";
import extension from "@salesforce/label/c.GC_CVA_Extension";
import extension_request from "@salesforce/label/c.GC_CVA_Extension_Request";
import request_extension from "@salesforce/label/c.GC_CVA_Request_Extension";
import extension_text from "@salesforce/label/c.GC_CVA_Extension_Text";
import extension_reason from "@salesforce/label/c.GC_CVA_Extension_Reason";
import extension_success from "@salesforce/label/c.GC_CVA_Extension_Successful";
import extension_error from "@salesforce/label/c.GC_CVA_Extension_Error";
import extension_submitted from "@salesforce/label/c.GC_CVA_Extension_Submitted";
import extension_denied from "@salesforce/label/c.GC_CVA_Extension_Denied";
import Customer_Details from "@salesforce/label/c.GC_CVA_Customer_Details";
import Shipping_Address from "@salesforce/label/c.GC_CVA_Ship_To";
import Machine_Model from "@salesforce/label/c.GC_CVA_Model";
import Machine_Serial_Number from "@salesforce/label/c.GC_CVA_Serial_Number";  
import Machine_Cab_Configuration from "@salesforce/label/c.GC_CVA_Cab_Configuration";
import Preventative_Maint from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import CVA_Term  from "@salesforce/label/c.GC_CVA_Term";
import RequestTransferSuccess  from "@salesforce/label/c.GC_CVA_Request_Transfer_Submitted";
import RequestTransferError  from "@salesforce/label/c.GC_CVA_Request_Transfer_Error";
import CVA_Details  from "@salesforce/label/c.GC_CVA_CVA_Details";
import AddressChangeSuccess  from "@salesforce/label/c.GC_CVA_Address_Change_Submitted";
import GC_CVA_Contact_Change_Submitted from "@salesforce/label/c.GC_CVA_Contact_Change_Submitted";
import GC_CVA_Contact_Change_Error from "@salesforce/label/c.GC_CVA_Contact_Change_Error";
import AddressChangeError  from "@salesforce/label/c.GC_CVA_Address_Change_Error";
import YearsLabel  from "@salesforce/label/c.GC_CVA_Years";
import HoursLabel  from "@salesforce/label/c.GC_CVA_Hours";
import corporateAccount  from "@salesforce/label/c.GC_CVA_Corporate_Account";
import CVA_Service_Details_Footer_Note from "@salesforce/label/c.GC_CVA_Service_Details_Footer_Note";
import CVA_Service_Details_Footer_Dealer_Note from "@salesforce/label/c.GC_CVA_Service_Details_Footer_Dealer_Note";
import GC_CVA_UPS_Account from "@salesforce/label/c.GC_CVA_UPS_Account";
import Dealer_Name from "@salesforce/label/c.GC_CVA_Dealer_Name";
import DealerComment from "@salesforce/label/c.GC_CVA_Dealer_Comments";
import DealerInvoiceNumber from "@salesforce/label/c.GC_CVA_Dealer_Invoice_Number";
import Machine_Hours from "@salesforce/label/c.GC_CVA_Machine_Hours";
import Reimbursement_Amount from "@salesforce/label/c.GC_CVA_Reimbursement_Amount";
import standardException from "@salesforce/label/c.GC_CVA_Standard";
import Exception from "@salesforce/label/c.GC_CVA_Exception";
import hoursUnknownLabel from "@salesforce/label/c.GC_CVA_HoursUnknown";
import ReimbursementRequestSubmitted from "@salesforce/label/c.GC_CVA_ReimbursementRequestSubmitted";
import ReimbursementRequestFailed from "@salesforce/label/c.GC_CVA_ReimbursementRequestFailed";
import ReimbursementAmountValidation from "@salesforce/label/c.GC_CVA_RembursementAmountValidation";
import ReimbursementAmountZeroException from "@salesforce/label/c.GC_CVA_ReimbursementZeroException";
import MachineHourValidation from "@salesforce/label/c.GC_CVA_MachineHourValidation";
import total_reimbursement_label from "@salesforce/label/c.GC_CVA_Total_Reimbursement";
import part_reimbursement_label from "@salesforce/label/c.GC_CVA_Part_Reimbursement";
import dealer_Error_Msg from "@salesforce/label/c.GC_CVA_Dealer_Error_Msg"; 
import Character_Count from "@salesforce/label/c.GC_CVA_Character_Count"; 
import Character_remaining from "@salesforce/label/c.GC_CVA_Character_remaining"; 
import current_hours from "@salesforce/label/c.GC_CVA_Current_Hours";
import last_reported from "@salesforce/label/c.GC_CVA_Last_Reported";
import dealer_labor from "@salesforce/label/c.GC_CVA_Dealer_Labor";
import GC_CVA_Dealer_Labor_Failed  from "@salesforce/label/c.GC_CVA_Dealer_Labor_Failed";
import search_label from '@salesforce/label/c.GC_CVA_Search';
// import noDataAvailable from '@salesforce/label/c.GC_CVA_No_Data_Available';
import noDataAvailable from '@salesforce/label/c.GC_CVA_Nodata';
import Type from '@salesforce/label/c.GC_CVA_Cva_Interval';
import fulfilled_label from '@salesforce/label/c.GC_CVA_Fulfilled';
import digital_services from "@salesforce/label/c.GC_CVA_Digital_Services";
import Not_Reporting from "@salesforce/label/c.GC_CVA_Not_Reporting";
import GC_CVA_Change_Contact_Request from "@salesforce/label/c.GC_CVA_Change_Contact_Request";
import GC_CVA_Current_Contact from "@salesforce/label/c.GC_CVA_Current_Contact";
import GC_CVA_Delete_Contact from "@salesforce/label/c.GC_CVA_Delete_Contact";
import GC_CVA_Name from "@salesforce/label/c.GC_CVA_Name";
import GC_CVA_Phone from "@salesforce/label/c.GC_CVA_Phone";
import GC_CVA_Email from "@salesforce/label/c.GC_CVA_Email";
import GC_CVA_Role from "@salesforce/label/c.GC_CVA_Role";
import GC_CVA_CVA_Welcome_Contact from "@salesforce/label/c.GC_CVA_CVA_Welcome_Contact";
import GC_CVA_CVA_Maintenance from "@salesforce/label/c.GC_CVA_CVA_Maintenance";
import GC_CVA_CVA_Contact from "@salesforce/label/c.GC_CVA_CVA_Contact";
import GC_Delete_My_Account_Title from "@salesforce/label/c.GC_Delete_My_Account_Title";
import GC_CVA_Yes_Request_to_Delete_Contact from "@salesforce/label/c.GC_CVA_Yes_Request_to_Delete_Contact";
import GC_CVA_No_Cancel from "@salesforce/label/c.GC_CVA_No_Cancel";
import GC_CVA_Request_to_add_a_contact from "@salesforce/label/c.GC_CVA_Request_to_add_a_contact";
import GC_CVA_Add_Contact_Request from "@salesforce/label/c.GC_CVA_Add_Contact_Request";
import GC_CVA_Reason_Field from "@salesforce/label/c.GC_CVA_ExceptionReasonField";
import GC_CVA_Valid_Email_Alert from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import GC_CVA_Mobile from "@salesforce/label/c.GC_CVA_Mobile";
import GC_CVA_Shipping_Address from "@salesforce/label/c.GC_CVA_Shipping_Address";
import GC_CVA_Manage_Contracts_Hover_Text from "@salesforce/label/c.GC_CVA_Manage_Contracts_Hover_Text";
import GC_CVA_Contract_Unavailable_Error from "@salesforce/label/c.GC_CVA_Contract_Unavailable_Error";
import GC_CVA_Reimbursement_Exception from "@salesforce/label/c.GC_CVA_Reimbursement_Exception";

import { NavigationMixin } from "lightning/navigation";

const COLUMNS = [
	{label: quantity_label, fieldName: 'quantity', type: 'number', sortable: true, initialWidth: 90, typeAttributes: {maximumFractionDigits: '1', minimumFractionDigits: '1'}},
	{label: part_num_label, fieldName: 'partNumber', type: 'text', sortable: true},
	{label: part_name_label, fieldName: 'partName', type: 'text', sortable: true},
	{label: content_id_label, fieldName: 'contentId', type: 'text', sortable: true},
	{label: reimbursement, fieldName: 'price', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}},
	{label: total_reimbursement_label, fieldName: 'totalPrice', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}}
//{label: part_price_label, fieldName: 'price', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}},
	//{label: total_price_label, fieldName: 'totalPrice', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}}
 ];

 const MOBILE_COLUMNS = [
	{label: quantity_label, fieldName: 'quantity', type: 'number', sortable: true, initialWidth: 90, typeAttributes: {maximumFractionDigits: '1', minimumFractionDigits: '1'}},
	{label: part_num_label, fieldName: 'partNumber', type: 'text', sortable: true},
    {label: part_name_label, fieldName: 'partName', type: 'text', sortable: true},
	{label: content_id_label, fieldName: 'contentId', type: 'text', sortable: true},
	{label: reimbursement, fieldName: 'price', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}},
	{label: total_reimbursement_label, fieldName: 'totalPrice', type: 'currency', sortable: true, typeAttributes: { currencyCode: 'USD', currencyDisplayAs: 'code'}}
 ];

export default class Gc_CVA_PartDetails extends NavigationMixin(LightningElement){
	productLinkValue;
	noProductLinkValue;
	otherProductLinkValue;

    disableRRButton=false;
	assetdetail;
	accountdetail=[];
    __errors
    data;
    isSpinner= false;
    CVA_Details='';
	accountinfo=[];
    CustomerDetails=''
    customerIndex;
    isSpinner= false;
    urlId = null;
    accountName;
    Model;
    serial;
	digitalService;
    interval;
	generation;
	intervals;
	preventativemaintenance;
	productFamily;
	laborRateCode;
	filterDiscountRate;
	equipmentconfiguration;
	agreementtype;
	cvainterval;
	@track expirationDate;
	@track machineTimeStamp;
	@track currentHours;
    address1;
	address2;
    caseAdd1='';
	caseAddress2='';
    caseCity='';
    city;
    state;
    caseState='';
    caseZipcode='';
    caseReleventNotes='';
    zipcode;
    desc='';
    caseId;
	
	@track changeAddressModal = false;
    resdesc='';
    @api objectApiName;
    dealerName = '';
    dealerId = '';
	recordtypename='';
	caseStatus ='';
	origin='';
	currency='';
	type='';
	reason='';
	priority='';
	subject ='';
	country='';
    openRequestTransferModal = false;
	Dealer_Name;
    DealerComment= '';
    //isMobileNumSet;
    contactNumber;
    //contactId;
    mobileCode;
    //contactEmail;
    @track extensionModalOpen = false;
    extensionReason = '';
	extensionNotes = '';
    isContactNumDisabled = false;
    isContactCodeDisabled = false;
	isShipAddress2 = false;
	codeRequired = false;
	phoneRequired = false;
    options = [];
	connectivityDevice;
    hoursUnknown = false;
	cost;

	@api hideCheckboxColumn;
    hideCheckboxColumn=true
	@track sortBy;
	@track sortDirection;
	@api enableRowNumber=false;
	@api isBigHeaderRequired;
    isBigHeaderRequired=false;
	@api search=search_label;
	@track trackSpin = false;
	@api emptymessage = false;
	@track accdata;
	@api accdata;
	@api doConvertItintoArray = false;
	@track allData;

    objectName;
    // @track closeAddressModal = true;
    @track dealerComments;
    @track Notes;
    @track CaseAssets__c;
    @track error;
    // @api searchPlaceholderLabel = search_value_label;
    @api isLoaded = false;
    loadSpinners = true;
    @api isSearch;
    @api isBlankDataFound;
    @api setFlag;
    setFlag = true;
    showHeaderButton = "false";
    isSearch = true;
    columns = COLUMNS;
	mobileColumns = MOBILE_COLUMNS;
    data = [];
    error = [];
    reimbursement = 0;
    exportFilename = 'partDetails';
	cfasShippingNumber;
	@track disableButton = false;
	@track disabledClass = "";
	disableMachineHours = false;
	@track changeContactModal = false;
	@track deleteContactModel = false;
	@track addContactModel = false;
	@track cvaName;
	@track cvaPhone;
	@track cvaEmail;
	@track index;
	@track userId = Id;
    @track currentUserName;
    @track currentUserEmail;
	@track manageContractPage = '/gc-cva-contract-details?';
	isContactAdd = false;
	isContactDelete = false;
	isContactUpdate = false;
	

    labels = {
        extension_text,
        extension,
        extension_request,
        extension_reason,
        extension_success,
        extension_error,
        extension_submitted,
        extension_denied,
        request_extension,
        transfer_text,
        transfer,
        request_transfer,
        request_reimburse_text,
        reimbursement,
        request_reimbursement,
        Customer_Details,
        Shipping_Address,
        GC_CVA_CVA_Contact,
        CVA_Details,
        Machine_Model,
        Machine_Serial_Number,
        Machine_Cab_Configuration,
        Preventative_Maint,
        CVA_Term,
        RequestTransferSuccess,
        RequestTransferError,
		service_interval_details,
		change_address,
		interval,
		expiration_date,
		change_address_request,
		current_address,
		address_line_1,
		address_line_2,
		city,
		state,
		postal_code,
		relevant_notes,
		cancel,
		reimbursement_total,
		dealer_receiving_transfer,
		machine_address_line_1,
		machine_address_line_2,
		customer_name,
		customer_email,
		notes,
		submit,
        AddressChangeSuccess,
        AddressChangeError,
		GC_CVA_Contact_Change_Submitted,
		GC_CVA_Contact_Change_Error,
		HoursLabel,
		YearsLabel,
		corporateAccount,
		CVA_Service_Details_Footer_Note,
		GC_CVA_UPS_Account,
		Dealer_Name,
        DealerComment,
		CVA_Service_Details_Footer_Dealer_Note,
		DealerInvoiceNumber,
		Machine_Hours,
		Reimbursement_Amount,
		hoursUnknownLabel,
		ReimbursementAmountValidation,
		ReimbursementAmountZeroException,
		MachineHourValidation,
		ReimbursementRequestFailed,
		ReimbursementRequestSubmitted,
		total_reimbursement_label,
		part_reimbursement_label,
		dealer_Error_Msg,
		Character_Count,
		Character_remaining,
		dealer_labor,
		noDataAvailable,
		current_hours,
		last_reported,
		Type,
		fulfilled_label,
		digital_services,
		GC_CVA_Change_Contact_Request,
		GC_CVA_Delete_Contact,
		GC_CVA_Current_Contact,
		GC_CVA_Name,
		GC_CVA_Phone,
		GC_CVA_Email,
		GC_CVA_Role,
		GC_Delete_My_Account_Title,
		GC_CVA_No_Cancel,
		GC_CVA_Yes_Request_to_Delete_Contact,
		GC_CVA_Request_to_add_a_contact,
		GC_CVA_Add_Contact_Request,
		GC_CVA_Reason_Field,
		GC_CVA_Valid_Email_Alert,
		GC_CVA_Mobile,
		GC_CVA_Shipping_Address,
		GC_CVA_Manage_Contracts_Hover_Text,
		GC_CVA_Contract_Unavailable_Error,
		GC_CVA_Reimbursement_Exception
    };
	searchParams = {
		role: null		
	};
	isLoading = false;
	isCorporate = false;
	customerDetailLoaded = false;
	cvaDetailsLoaded = false;
	dealerCommentsLoaded = false;
	openRequestReimbursementModal = false;
	@track reimbursementOptionsValue = 'Standard';
	disabledStandard = false;
	showHoursUnknown = false;
	defaultMachineHours = null;
	@track reimbursementAmount = '';
	disableReimbursementField = false;
	standardOption = false;
	machineHours= '';
	machineHoursValue = null;
	dealerInvoiceNumber;
	reibursementAmountSubmitted ='';
	machineHoursError = false;
	ReimbursementAmtError = false;
	ReimbursementAmtRequiredError = false;
	@track characterCount = parseInt(Character_Count);
	DealerLabor =false;
	disableDealerLaborUpdate = false;
	disableToggle = false;
	contractId;
	@track displayPartDetails = true;
	@track partsReimbursementLookupLink;
	Fulfilled;
	@track filteredRecords;
	@track searchText='';
	displayReasonField = false;
	currentUserLocale = 'en_US';
	caseCurrencyCode = 'USD';
	
@wire(getSetting, {type : "Field", subType : "Connectivity Device - Linked", apexClass : null})
	getLinkedDeviceLabel({ error, data }) {
    if(data){
        this.productLinkValue = data;
    }
}
@wire(getSetting, {type : "Field", subType : "Connectivity Device - No Link", apexClass : null})
	getLinkedDeviceLabel({ error, data }) {
    if(data){
        this.noProductLinkValue = data;
    }
}
@wire(getSetting, {type : "Field", subType : "Connectivity Device - Other", apexClass : null})
	getLinkedDeviceLabel({ error, data }) {
    if(data){
        this.otherProductLinkValue = data;
    }
}

	get reimbursementoptions() {
        return [
            { label: standardException, value: 'Standard' },
            { label: Exception, value: 'Exception' },
        ];
    }

    get position() {
        return index + 1;
    }
	onClickRowAction(event) {
		const sendClickEvent = new CustomEvent('rowclick', { 
			detail: {
				action: event.detail.action.value,
				rowData: event.detail.row
			}
		});
		this.dispatchEvent(sendClickEvent);
    }
	gc_cva_link(event) {
		event.preventDefault();
		var contractId = event.currentTarget.dataset.id;
		getContractDetails({id : contractId})
        .then((result)=>{
			if(result!=null && result !=undefined){
		    this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: this.manageContractPage +"&id="+contractId
            }

        });
			}	
        }).catch(error=>{ 
            event.preventDefault();
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.labels.GC_CVA_Contract_Unavailable_Error,
                    message: error,
                    variant: 'error',
					mode: 'pester'
                }),
            );
        })
}
	handleSortdata(event) {
        // field name
        this.sortBy = event.detail.fieldName;

        // sort direction
        this.sortDirection = event.detail.sortDirection;

        // calling sortdata function to sort the data based on direction and selected field
        this.sortData(event.detail.fieldName, event.detail.sortDirection);
    }
	searchData(event){
		this.searchText = event.target.value;
		if (this.searchText && this.searchText.length > 1) {
			var filteredRecords = [];
			
			for (var index in this.data) {
				var record = this.data[index];
				for (var key in record) {
					var value = record[key].toString();
					if (value && value.length > 0 && value.toLowerCase().includes(this.searchText.toLowerCase())) {
						filteredRecords.push(record);
					}
					
				}
			}
			// this.filteredRecords = filteredRecords;
			this.filteredRecords=this.removeDuplicates(filteredRecords);
			var fRecords =this.removeDuplicates(filteredRecords);
		   
		} else {
			this.filteredRecords =  this.allData;
		}
		this.filterRecords(0);
	}
	filterRecords(startingIndex) {
		if (this.filteredRecords && this.filteredRecords.length > 0) {
			this.data=this.removeDuplicates(filteredRecords);
			 // To manage the paggination on search
			//  this.loadSpinners = false;
			 this.emptymessage = false;
			 this.trackSpin = false;
			
			 this.loadSpinners = true;
			 this.columns = this.COLUMNS;
		} else {
			// this.data=[];
			
		}
	   
	}
	removeDuplicates(listData) {
		var jsonObject = listData.map(JSON.stringify);
		var uniqueSet = new Set(jsonObject);
		var uniqueArray = Array.from(uniqueSet).map(JSON.parse);
		return uniqueArray;
	}
	@api resetData() {
		this.accdata = [];
		this.data = [];
		this.loadSpinners = true;
		this.emptymessage = false;
		this.trackSpin = false;
		this.pages = [];
		this.page = 1;
	   
	  }
	  @api initDataLoad(passedData,dataLoaded) {
    
		this.accdata = passedData;
		this.loadSpinners = dataLoaded;
		this.columns = this.COLUMNS;
		this.connectedCallback();
	   
	  }
	  @wire(getRecord, { recordId: Id, fields: [UserNameFIELD, userEmailFIELD ]}) 
    currentUserInfo({error, data}) {
        if (data) {
            this.currentUserName = data.fields.Name.value;
            this.currentUserEmail = data.fields.Email.value;
        } else if (error) {
           // this.error = error ;
        }
    }
	  get contactOptions() {
		return [
			{label: GC_CVA_CVA_Contact, value: 'CVA Contact'},
			{label: GC_CVA_CVA_Maintenance, value: 'CVA Maintenance'},
			{label: GC_CVA_CVA_Welcome_Contact, value: 'CVA_Welcome_Contact'},
		];
	}
	updateValue(event){
		let name = event.target.name;
		let value = event.target.value;
		if(value === "" || value === 'all') value = null;
		this.searchParams[name] = value;
	}

    get enablePartDetails() {
        return this.isLoaded && this.displayPartDetails;
    }
	handleRowSelection(event){
		this.selectedRowsInTable = event.detail.selectedRows;
		const sendSelectEvent = new CustomEvent("rowselection", { 
			detail: {
				selectedRowDetails: event.detail.selectedRows
			}
		});
		this.dispatchEvent(sendSelectEvent);
	}
	
    accordionToggleSection(event){
        const openSections = event.detail.openSections;
		const instance = this;
		if(openSections && openSections.length){
			openSections.forEach((section)=>{
				switch (section) {
					case 'customerDetails':
						break;
					
					case 'cvaDetails':
						if(!instance.cvaDetailsLoaded){
							instance.cvaDetailsLoaded = true;
							showAssetForAccordion({caseId : instance.urlId})
							.then((result) => {
								let assetDetails = [];
								result.forEach((asset)=>{
									let ad = {...asset};
									ad.cvaYears = parseInt(ad.CVA_Years__c/12);
									assetDetails.push(ad);
								})
								instance.assetdetail=assetDetails;
							})
							.catch((error) => {
								if(error) {
									// console.log('Error:' + error.message);
									instance.assetdetail=undefined;
            						instance.__errors = error;
								}
							});
						}
						break;
					
					case 'DealerComments':
						if(!instance.dealerCommentsLoaded){
							instance.dealerCommentsLoaded = true;
							getPublicNotes({
								caseId: instance.urlId
							})
							.then((result) => {
								instance.dealerComments = result;
							})
							.catch((error) => {
								instance.dealerComments = undefined;
								if(error) {
									// console.log('Error:' + error.message);
								}
							});
						}
						break;
					default:
						break;
				}
			});
		}
        this.Section=event.target.CustomerDetails;
	}

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
          this.urlStateParameters = currentPageReference.state;
          this.setParametersBasedOnUrl();
       }
    }

	getIntervalDetail(){
		this.isLoading = true;
		getPartDetails({id : this.urlId})
		.then((result) => {
			this.isLoading = false;
			if(result.detail){
				this.accountName = result.detail.Case__r.Account.Name;
				if(result.detail.Case__r.Dealer_Name__r){
					this.dealerName = result.detail.Case__r.Dealer_Name__r.Name;
                    this.dealerId = result.detail.Case__r.Dealer_Name__r.Id;
					this.fetchPartsReimbursementLink();
				}
				this.model = result.detail.Asset__r.Model__c;
				this.filterDiscountRate = result.detail.Asset__r.Filter_Discount_Code__c;
				this.laborRateCode = result.detail.Case__r.Dealer_Code__c;
				this.serial = result.detail.Asset__r.SerialNumber__c;
				this.interval = result.detail.Case__r.Sub_Type_1__c;
				this.expirationDate = result.detail.Case__r.CVA_Interval_Expiration_Date__c;
				this.cvainterval = result.detail.Case__r.CVA_Interval__c;
				this.Fulfilled = result.detail.Case__r.Fulfilled__c;
				this.caseId = result.detail.Case__r.Id;
				let currentHr = result.detail.Asset__r.Current_Hours__c;
				if(currentHr){
					this.currentHours = Math.round(currentHr);
				}else{
					this.currentHours = Not_Reporting;
				}
				
				if(result.detail.Asset__r.PL_Machine_Status_TimeStamp__c) {
					const dateString = String(result.detail.Asset__r.PL_Machine_Status_TimeStamp__c);
					const timeIndex = dateString.indexOf('T');
					const unformattedDate = dateString.substring(0, timeIndex);
					const dateArray = unformattedDate.split('-');
					this.machineTimeStamp = dateArray[1] + '/' + dateArray[2] + '/' + dateArray[0];
				} else {
					this.machineTimeStamp = null;
				}
				this.state = result.detail.Case__r.Account.Account_Ship_To_State_Province__c;
				this.address1 = result.detail.Case__r.Account.Account_Ship_To_Address1__c;
				if(result.detail.Case__r.Account.Account_Ship_To_Address2__c!= '' && result.detail.Case__r.Account.Account_Ship_To_Address2__c!=undefined && result.detail.Case__r.Account.Account_Ship_To_Address2__c!=null) {
					this.address2 = result.detail.Case__r.Account.Account_Ship_To_Address2__c;
                	this.isShipAddress2 = true;
				}
				this.city = result.detail.Case__r.Account.Account_Ship_To_City__c;
				this.zipcode = result.detail.Case__r.Account.Account_Ship_To_Zip_Postal_Code__c;
				this.connectivityDevice = result.detail.Asset__r.CVA_Connectivity_Device_Formula__c;
				// this.cost = result.detail.Case__r.Preventative_Maintenance__r.Cost__c;
				this.generation = result.detail.Asset__r.Generation__c;
				this.preventativemaintenance = result.detail.Asset__r.Preventative_Maintenance__c;
				this.equipmentconfiguration = result.detail.Asset__r.Equipment_Configuration__c;
				this.productFamily = result.detail.Asset__r.Product_Family__c;
				this.agreementtype = result.detail.Asset__r.Agreement_Type__c;
				if(result.detail.Asset__r.Contract_Number__r && result.detail.Asset__r.Contract_Number__r.Dealer_Labor__c!= false){
					this.DealerLabor = true;
				}
				this.contractId = result.detail.Asset__r.Contract_Number__c;
				//Check contract level CVA Special Pricing and set reimbursement option as deafault to Exception
				if(this.contractId != null && result.detail.Asset__r.Contract_Number__r.CVA_Special_Pricing__c == true){
					this.displayPartDetails = false;
					this.reimbursementOptionsValue = 'Exception';
				} 
				
				if(result.detail.Case__r.Account.Customer_Division__c == 'Corporate Account'){
					this.isCorporate = true;
				}
	
				if(this.connectivityDevice == this.productLinkValue) {
					this.showHoursUnknown = false;
					this.defaultMachineHours = Math.round(result.detail.Asset__r.Current_Hours__c != null ? result.detail.Asset__r.Current_Hours__c : 0);
					this.machineHours = this.defaultMachineHours;
					this.machineHoursValue = this.machineHours;
				}
				if (this.connectivityDevice == this.noProductLinkValue || this.connectivityDevice == this.otherProductLinkValue) {
					
					this.defaultMachineHours = 0;
					this.showHoursUnknown = true;
				}
	
				// set accountinfo values for export
				this.accountinfo.push(this.escapeForCSV(this.accountName));
				if(this.isCorporate){
					this.accountinfo.push(this.escapeForCSV(corporateAccount));
				}
				this.accountinfo.push(this.escapeForCSV(this.model));
				if(this.productFamily){
					this.accountinfo.push(this.escapeForCSV(this.productFamily));
				}
				this.accountinfo.push(this.escapeForCSV(this.serial));
				this.accountinfo.push(this.escapeForCSV(this.interval));
				this.accountinfo.push(this.escapeForCSV(this.expirationDate));
				this.accountinfo.push(this.escapeForCSV(this.address1));
				if(this.address2){
					this.accountinfo.push(this.escapeForCSV(this.address2));
				}
				this.accountinfo.push(this.escapeCityStateZipForCSV(this.city, this.state, this.zipcode));
				this.handleExpirationDate();
				this.makePartsCallout();
			}
			this.disableDealerLaborUpdate = result.isTransferredCase === true;
		})
		.catch((error) => {
			if(error) {
				// console.log('Error:' + error.message);
			}
		})
		.finally(()=>{
			this.getCfasShippingNumber();
		});
	}
	fetchPartsReimbursementLink(){
		if(this.dealerId){
			getPartsReimbursementLookupLink({ dealerId: this.dealerId })
			.then((result) => {
				if(result){
					this.partsReimbursementLookupLink = result;
				}
			})
			.catch(() => {});
		}
	}
	handlePartsLookupClick(event){
		event.preventDefault();
		if(this.partsReimbursementLookupLink){
			this[NavigationMixin.Navigate]({
				type: 'standard__webPage',
				attributes: {
					url: this.partsReimbursementLookupLink
				}
			});
		}
		/*if(this.partsReimbursementLookupLink){
			window.open(this.partsReimbursementLookupLink, '_blank');
		}*/
	}
	makePartsCallout(){
		this.cost = '';
		let curValue = this.disableRRButton;
		let curClass = this.disabledClass;
		this.disableRRButton = true;
		this.disabledClass = "cva-disabled";
		partsCallout({
			serialNumber : this.serial,
			interval : this.interval,
			equipmentConfiguration : this.equipmentconfiguration,
			generation : this.generation,
			preventativeMaintenance : this.preventativemaintenance,
			laborRateCode : this.laborRateCode,
			filterDiscountRate : this.filterDiscountRate
		})
		.then((result) => {
			let data = [];
			if(result && result.getPartsListResponse && result.getPartsListResponse.partsList) {
				result.getPartsListResponse.partsList.forEach((row) => {
					this.reimbursement += Number(row.totalPrice);
					data.push(row);
				});
				this.cost = this.reimbursement;
			} else {
				this.reimbursementOptionsValue = 'Exception';
			}
			this.data = data;
			this.error = undefined;
			this.isLoaded = true;
			this.isBlankDataFound = data.length===0;
			this.disableRRButton = curValue;
			this.disabledClass = curClass;
		})
		.catch((error) => {
			if(error) {
				// console.log('Error:' + error.message);
				this.error = error;
				this.data = undefined;
					this.isLoaded = true;
				this.isBlankDataFound = true;
			}
		});
	}

	getCfasShippingNumber(){
		//getCountrySetting({fieldName: 'CFAS_Shipping_Number__c'})
		getCFASShippingNumber()
		.then((result)=>{
			this.cfasShippingNumber = result;
			if(this.cfasShippingNumber){
				this.accountinfo.push(GC_CVA_UPS_Account + ': ' + this.cfasShippingNumber);
			}
		})
		.catch((error)=>{
			// console.log('Error:' + error.message);
		})
		.finally(()=>{
			this.getCustomerDetails();
		});
	}

	getCustomerDetails(){
		const instance = this;
		instance.customerDetailLoaded = true;
		showAccountsForAccordion({caseId : this.urlId})
		.then((result) => {
			if(result && result.length > 0){
			let accountDetail = [];
			result.forEach((Contact, i) => {
				let contactDetail = JSON.parse(JSON.stringify(Contact)); // clone the data to make it extensible
				contactDetail.Name = contactDetail.Name.toLowerCase();
				contactDetail.customerIndex = i + 1;
				contactDetail.phoneValue = instance.getContactPhoneValue(Contact);
				accountDetail.push(contactDetail);
				if(i==0){
					instance.accountinfo.push(instance.escapeForCSV(contactDetail.FirstName));
					instance.accountinfo.push(instance.escapeForCSV(contactDetail.LastName));
					instance.accountinfo.push(instance.escapeForCSV(contactDetail.Email));
					instance.accountinfo.push(instance.escapeForCSV(toNorthAmericanPhoneNumber(contactDetail.phoneValue)));
				}
			});
			this.accountdetail = accountDetail;
		}
		})
		.catch((error) => {
			if(error) {
				// console.log('Error:' + error.message);
				this.accountdetail=undefined;
				this.__errors = error;
			}
		})
		.finally(()=>{
			let acctInfoFinal = [];
			this.accountinfo.forEach((line)=>{
				if(line!==null&&line!==""&&line!=='""'){
					acctInfoFinal.push(line);
				}
			});
			acctInfoFinal.push("");
			this.accountinfo = acctInfoFinal;
		});
	}

    showRequestTransferModal() {
        this.handleCheckbox();
        this.openRequestTransferModal = true;
    }

    hideRequestTransferModal() {
        this.openRequestTransferModal = false;
    }

    showExtensionModal() {
		if(!this.disableButton){
			this.handleCheckbox();
			this.extensionModalOpen = true;
		}
    }

    hideExtensionModal() {
        this.extensionModalOpen = false;
		this.extensionReason = "";
		this.extensionNotes = "";
    }

	get requireNotes(){
		return this.extensionReason==="Other";
	}

    handleExtensionChange(event) {
        this.extensionReason = event.target.value;
		this.template.querySelector('lightning-input.extensionReason').value = this.extensionReason;
		if(this.extensionReason!=="" && this.extensionReason!==null){
			this.template.querySelector('lightning-input.extensionReason').reportValidity(); // clear error message
		}
    }

	handleExtensionNotes(event){
		this.extensionNotes = event.target.value;
	}

    submitExtensionRequest() {
		let isValid = true;
		this.template.querySelectorAll('.extension-request-form').forEach((field)=>{
			if(isValid){
				isValid = field.reportValidity();
			}
		})
		if(isValid){
			this.isLoading = true;
			let notes = (this.requireNotes)? this.extensionNotes : "";
			requestExtension({reason: this.extensionReason, caseId: this.urlId, notes : notes})
			.then((result) => {
				if(result && result.Extended){
					this.showExtensionApprovedToast();
					this.expirationDate = result.ExpirationDate;
					this.handleExpirationDate();
				} else {
					this.showExtensionDeniedToast();
				}
			})
			.catch(error => {/* console.log('Error updating case: ', error)*/})
			.finally(()=>{
				this.extensionModalOpen = false;
				this.isLoading = false;
			})
		}
    }

	handleExpirationDate(){
		if((this.getDaysToEpiration(this.expirationDate) + 30) > 59) {
			this.disableButton = true;
			this.disabledClass = "cva-disabled";
		} else {
			this.disableButton = false;
			this.disabledClass = "";
		}
	}

    showExtensionApprovedToast() {
        const event = new ShowToastEvent({
            title: this.labels.extension_success,
            message: this.labels.extension_submitted,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }

    showExtensionDeniedToast() {
        const event = new ShowToastEvent({
            title: this.labels.extension_error,
            message: this.labels.extension_denied,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

    showTransferRequestSubmitToast() {
        const event = new ShowToastEvent({
            title: this.labels.RequestTransferSuccess,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }
    showTransferRequestErrorToast() {
        const event = new ShowToastEvent({
            title: this.labels.RequestTransferError,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
    showAddressChangeSubmitToast(){
        const event = new ShowToastEvent({
            title : this.labels.AddressChangeSuccess,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }
    showAddressChangeErrorToast(){
        const event = new ShowToastEvent({
            title : this.labels.AddressChangeError,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }
	showContactChangeSubmitToast(){
        const event = new ShowToastEvent({
            title : this.labels.GC_CVA_Contact_Change_Submitted,
            variant: 'success',
        });
        this.dispatchEvent(event);
    }
    showContactChangeErrorToast(){
        const event = new ShowToastEvent({
            title : this.labels.GC_CVA_Contact_Change_Error,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

	showReimbursementRequestErrorToast(){
        const event = new ShowToastEvent({
            title : this.labels.ReimbursementRequestFailed,
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

	showReimbursementRequestSuccessToast(){
        const event = new ShowToastEvent({
            title : this.labels.ReimbursementRequestSubmitted,
            variant: 'success',
        });
        this.dispatchEvent(event);
		this.closeRequestReimbursementModal();
		this.disableRRButton=true;
		this.disabledClass = "cva-disabled";
    }
 
    setParametersBasedOnUrl() {
       this.urlId = this.urlStateParameters.id || null;
      
    }

	showChangeAddressModal(){
        this.changeAddressModal = true;
	}

    hideChangeAddressModal() {  
        this.changeAddressModal = false;
    }
    showChangeContactModal(event){
		this.changeContactModal = true;
		const selectedRecordId = event.target.dataset.id;
		
			 if(selectedRecordId == 1) {
				this.cvaName = this.accountdetail[0].Name;
				this.cvaPhone = this.accountdetail[0].phoneValue;
				this.cvaEmail = this.accountdetail[0].Email;
				this.index = this.accountdetail[0].customerIndex;
			}
			if(selectedRecordId == 2) {
				this.cvaName = this.accountdetail[1].Name;
				this.cvaPhone = this.accountdetail[1].phoneValue;
				this.cvaEmail = this.accountdetail[1].Email;
				this.index = this.accountdetail[1].customerIndex;
			}
			if(selectedRecordId == 3) {
				this.cvaName = this.accountdetail[2].Name;
				this.cvaPhone = this.accountdetail[2].phoneValue;
				this.cvaEmail = this.accountdetail[2].Email;
				this.index = this.accountdetail[2].customerIndex;
			}	
			this.isContactUpdate = true;     
	}
	hideChangeContactModal() {  
        this.changeContactModal = false;
    }
	showDeleteContactModel() {
		this.deleteContactModel = true;
		this.isContactDelete = true;
	}
	hideDeleteContactModal(){
		this.deleteContactModel = false;
	}
	showAddContactModel(){
		this.addContactModel = true;
		this.isContactAdd = true;
	}
	hideAddContactModal(){
		this.addContactModel = false;
	}
    SaveChangeAddress(){
        let Description = "";
		let sendUpdate = true;
		this.template.querySelectorAll('lightning-input.change-address-form').forEach((child)=>{
			if(sendUpdate){
				sendUpdate = child.reportValidity();
			}
		});
		if(sendUpdate){
			this.isLoading = true;
			let addressLine1Change, addressLine2Change, cityChange, stateChange, zipCodeChange, releventNotes;
			const fieldArray = this.template.querySelectorAll(".change-address-form");
			fieldArray.forEach(getFieldValues);
			function getFieldValues(item , index){
				if(item.name == "addressLine1Change") {
					addressLine1Change = String(item.value);
				}else if(item.name == "addressLine2Change") {
					addressLine2Change = String(item.value);
				} else if(item.name == "cityChange") {
					cityChange = String(item.value);
				} else if(item.name == "stateChange") {
					stateChange = String(item.value);
				} else if(item.name == "zipCodeChange") {
					zipCodeChange = String(item.value);
				}
				else if(item.name == "releventNotes") {
					releventNotes = String(item.value);
				}
			}
			Description = addressLine1Change + " ," + addressLine2Change + " ," + cityChange + " ," + stateChange + " ," + zipCodeChange + " ," + releventNotes ;
			createCaseRecord({ caseRecord : Description,
											id :  this.urlId, dealerId: this.dealerId })
			.then(result => {
				let response = result;
				if(response == "Success") {
					this.showAddressChangeSubmitToast();
				}
				else {
					this.showAddressChangeErrorToast();
				}
			}).catch( error => {
				// console.log(error);
			}).finally(()=>{
				this.changeAddressModal = false;
				this.isLoading = false;
			}) 
		}
    }

	isContactInputValid() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.inputfield');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }
	contactChangeRequest(){
		if(this.isContactInputValid()) {
			let Description = "", desLine1="Requesting Dealer Contact: ", desLine2="Contact: ", desLine3="Current Contact Information: ", desLine4="Updated Contact Information: ";
			let sendUpdate = true;
			this.template.querySelectorAll('lightning-input.change-address-form, c-gc-_-c-v-a-_-generic-phone-field').forEach((child)=>{
				if(sendUpdate){
					sendUpdate = child.reportValidity();
				}
			});

			if(sendUpdate){
				this.isLoading = true;
				let nameChange, phoneChange, emailChange, roleChange, releventNotes;
				const fieldArray = this.template.querySelectorAll(".change-address-form");
				fieldArray.forEach(getFieldValues);
				function getFieldValues(item , index){
					if(item.name == "nameChange") {
						nameChange = String(item.value);
					/*}else if(item.name == "phoneChange") {
						phoneChange = String(item.value);*/
					} else if(item.name == "emailChange") {
						emailChange = String(item.value);
					} else if(item.name == "roleChange") {
						roleChange = String(item.value);
					} else if(item.name == "releventNotes") {
						releventNotes = String(item.value);
					}
				}
				if(this.isContactAdd == true){
					Description = desLine1; 
					if(this.currentUserName){
						Description = Description + this.currentUserName+ ", ";
					}
					if(this.currentUserEmail){
						Description = Description + this.currentUserEmail + "\n" +
						desLine2 + "Addition" + "\n";
					}
					if(this.accountdetail.length > 0 && this.accountdetail != "undefined"){
						Description = Description + desLine3 + this.accountdetail[0].Name + ", " + this.accountdetail[0].Email + ", " + this.accountdetail[0].phoneValue + "\n" ;
					}
					if(this.contactNumber){
						Description = Description + desLine4 + nameChange + ", " + emailChange + ", " + this.mobileCode + "-" + this.contactNumber;
					}
					if(releventNotes && releventNotes != "undefined"){
						Description = Description + "\n" + releventNotes;
					}
				}else if(this.isContactUpdate == true){
					Description = desLine1; 
					if(this.currentUserName){
						Description = Description + this.currentUserName;
					}
					if(this.currentUserEmail){
						Description = Description + ", " + this.currentUserEmail + "\n" +
						desLine2 + "Change" + "\n" + desLine3;
					}
					if(this.cvaName){
						Description = Description + this.cvaName;
					}
					if(this.cvaEmail){
						Description = Description + ", " + this.cvaEmail;
					}
					if(this.cvaPhone){
						Description = Description +  ", " + this.cvaPhone + "\n" ;
					}
					if(this.contactNumber){
						Description = Description + desLine4 + nameChange + ", " + emailChange + ", " + this.mobileCode + "-" + this.contactNumber;
					}
					if(releventNotes && releventNotes != "undefined"){
						Description = Description + "\n" +releventNotes;
					}
				}
				createCaseForAddContact({ caseRecord : Description,
												id :  this.urlId})
				.then(result => {
					let response = result;
					if(response == "Success") {
						this.showContactChangeSubmitToast();
					}
					else {
						this.showContactChangeErrorToast();
					}
					this.isContactAdd = false;
					this.isContactUpdate = false;
				}).catch( error => {
					//console.log(error);
				}).finally(()=>{
					this.changeContactModal = false;
					this.addContactModel = false;
					this.isLoading = false;
				}) 
			}
		}

	}

	contactDeleteRequest(){
		let Description = "", desLine1="Requesting Dealer Contact: ", desLine2="Contact: ", desLine3="Current Contact Information: ";
		if(this.isContactDelete == true){
			this.isLoading = true;

			let releventNotes;
			const fieldArray = this.template.querySelectorAll(".change-address-form");
			fieldArray.forEach(getFieldValues);
			function getFieldValues(item , index){
				if(item.name == "releventNotes") {
					releventNotes = String(item.value);
				}
			}

			Description = desLine1 + this.currentUserName + ", " + this.currentUserEmail + "\n" +
							desLine2 + "Removal" + "\n" +
							desLine3 + this.cvaName + ", " + this.cvaEmail + ", " + this.cvaPhone + ', \n'+releventNotes;
			}				
			createCaseForAddContact({ caseRecord : Description,
												id :  this.urlId})
				.then(result => {
					let response = result;
					if(response == "Success") {
						this.showContactChangeSubmitToast();
					}
					else {
						this.showContactChangeErrorToast();
					}
					this.isContactDelete = false;
				}).catch( error => {
					//console.log(error);
				}).finally(()=>{
					this.deleteContactModel = false;
					this.changeContactModal = false;
					this.isLoading = false;
				}) 
	}
	
    requestTransfer() {
        let caseDescription="";
		let sendUpdate = true;
		this.template.querySelectorAll('lightning-input.request-transfer-form, c-gc-_-c-v-a-_-generic-phone-field').forEach((child)=>{
			if(sendUpdate){
				sendUpdate = child.reportValidity();
			}
		});
		if(sendUpdate){
			this.isLoading = true;
			let dealerRecTransfer, MachineAddressLine1, MachineAddressLine2, city, state, zipcode, custName, custEmail, releventNotes;     
			const fieldArray = this.template.querySelectorAll(".request-transfer-form");
			fieldArray.forEach(getFieldValues);
			function getFieldValues(item, index) {
				if(item.name == "DealerReceivingTransfer") {
					dealerRecTransfer = String(item.value);
				}else if(item.name == "MachineAddressLine1") {
					MachineAddressLine1 = String(item.value);
				} else if(item.name == "MachineAddressLine2") {
					MachineAddressLine2 = String(item.value);
				} else if(item.name == "City") {
					city = String(item.value);
				} else if(item.name == "stateChange") {
					state = String(item.value);
				} else if(item.name == "zipCodeChange") {
					zipcode = String(item.value);
				} else if(item.name == "custName") {
					custName = String(item.value);
				} else if(item.name == "custEmail") {
					custEmail = String(item.value);
				} else if(item.name == "custEmail") {
					mobileNumber = String(item.value);
				} else if(item.name == "releventNotes") {
					releventNotes =String(item.value);
				}
			}
			caseDescription = dealerRecTransfer + ", " + MachineAddressLine1 + ", " + MachineAddressLine2 +", "+ city +", "+ state +", "+ zipcode+", "+ custName+", "+ custEmail+", "+ this.mobileCode + ", "+ this.contactNumber + ", " + releventNotes;

			createCaseForRequestTransfer({ caseDetails : caseDescription,
											Id :  this.urlId})
			.then(result => {
				let response = result;
				if(response == "Success") {
					this.showTransferRequestSubmitToast();
					this.openRequestTransferModal = false;
				}
				else {
					this.showTransferRequestErrorToast();
					this.openRequestTransferModal = false;
				}
			}).catch( error => {
				// console.log('Error');
			}).finally(()=>{
				this.isLoading = false;
			});
		} 
    }

    //unchecks the extension/transfer/reimbursement checkboxes after they are clicked so the element doesn't stay highlighted
    handleCheckbox() {
        this.template.querySelectorAll("input").forEach((ele) => {
            ele.checked = false;
        });
    }

	
 
	validatePostalCode(event){
		/* TODO :: expand this functionality to accept/validate international values using custom metadata */
		let validUS = new RegExp("^[0-9]{5}(-[0-9]{4})?$");
		let value = event.target.value;
		let isValid = true;
		if(value!=""){
			isValid = validUS.test(value);
		}
		if(isValid){
			event.target.setCustomValidity(''); // clear errors
		} else {
			event.target.setCustomValidity('Please enter a valid postal code.');
		}
		event.target.reportValidity();
	}
   
    connectedCallback() {
        this.getIntervalDetail()
        getUserInfo().then((result) => {
			this.isDealer = result.isDealer;
			if(this.isDealer){
				this.dealerName = result.dealerName;
				fetchPartsReimbursementLink();
			}
        })
        .catch((error) => {
            if(error) {
                //console.log('Error:' + error.message);
            }
        });

        getExtensionPickListValues()
        .then((result) => {
			this.options = result;
        })
        .catch((error) => {
            if(error) {
                // console.log('Error:' + error.message);
            }
        });
		checkduplicateReimburseRequest({caseId: this.urlId})
			.then(result => {
				if (result) {
					this.disableRRButton = true;
				} else {
					this.disableRRButton = false;
				}
			}).catch(error => {
				// console.log('ERROR' + error);
			});

		loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
		loadStyle(this, GC_CVA_CSS + '/GC_CVA_Popover.css');
		loadStyle(this, GC_CVA_CSS + '/GC_CVA_ButtonLink.css');

		// if (this.data.length == 0) {
		// 	this.emptymessage = true;
		// }else{
		// 	this.emptymessage = false;
		// }

		if(this.accdata) {

            //START It is only used for Transction Model Pop up Level3 added on 25 NOV 2021 
            if(this.doConvertItintoArray){
                var tempArr =[]; 
                tempArr.push(this.accdata); 
                this.accdata =  tempArr;
            }
             //END It is only used for Transction Model Pop up Level3 added on 25 NOV 2021

            this.data = this.accdata;
            this.allData=this.accdata;
           
            // this.trackSpin = this.loadSpinners;
            //for pagination

            if (this.accdata.length == 0) {
                this.emptymessage = true;

            }else{
                this.emptymessage = false;
            }
            
        }
    }

	renderedCallback() {
		let popover = document.querySelector("lightning-primitive-bubble");
		if(popover){
			popover.setAttribute("style", "width: fit-content !important");
		}
	}

	getDaysToEpiration(date) {
		let today = new Date();
		let endDate = new Date(date);
		//length of a day in millisseconds
		const oneDay = 1000 * 60 * 60 * 24;

		let diffInTime = endDate.getTime() - today.getTime();
		let diffInDays = Math.round(diffInTime / oneDay);
		return diffInDays;
	}

    getPhoneFlag(event){
        //this.isMobileNumSet = event.detail.phoneFlagValue;
        this.contactNumber = event.detail.mobileNumber;
        //this.contactId = event.detail.contactId;
        this.mobileCode = event.detail.mobileCode;
        //this.contactEmail = event.detail.contactEmail;
    }

	getContactPhoneValue(contact){
		let phone = "";
		if(contact){
			if(contact.hasOwnProperty('MobilePhone') && contact.MobilePhone!==null && contact.MobilePhone!==""){
				return contact.MobilePhone;
			} else if(contact.hasOwnProperty('Phone') && contact.Phone!==null && contact.Phone!==""){
				return contact.Phone;
			}
		}
		return phone;
	}

	escapeForCSV(value){
		if(!value && value!==0){
			value = "";
		}
		return '"' + value.replace(/"/g, '""') + '"';
	}

	escapeCityStateZipForCSV(city, state, zip){
		let returnValue = city;
		if(returnValue && state){
			returnValue += ", " + state;
		}
		if(returnValue && zip){
			returnValue += " " + zip;
		}
		return '"' + returnValue.replace(/"/g, '""') + '"';
	}

	activeSections = [
		'DealerComments'
	 ];
	
	onCancelComment(event){
		
        let comment = this.template.querySelector('[data-id="dealerComment"]').value;r
        this.template.querySelector('[data-id="dealerComment"]').value = '';
		this.activeSections = [];
		this.characterCount = parseInt(Character_Count);
    }

	onSaveComment(event){
        let comment = this.template.querySelector('[data-id="dealerComment"]');
        let dealerComment = comment.value;
		if(this.isInputValid()) {
        if(dealerComment){
			saveDealerComment({
				caseId: this.urlId, 
				comment : dealerComment
			})
			.then(result => {
				comment.value= '';
				this.dealerComments = result;
				this.error = undefined;
				this.characterCount = parseInt(Character_Count);
			})
			.catch(error => {
				// console.log(error);
				this.error = error;
				this.dealerComments = undefined;
			})
		}
		} 
    }

	displayRequestReimbursementModal() {
		this.openRequestReimbursementModal = true;
		if(this.reimbursementOptionsValue == 'Standard'){
			this.standardOption = true;
			this.reimbursementAmount = this.cost;
			this.disableReimbursementField = true;
		} else if(this.reimbursementOptionsValue == 'Exception'){
			this.standardOption = false;
			this.disabledStandard = true;
			this.disableReimbursementField = false;
			this.displayReasonField = true
		}
		this.showHoursUnknown = this.connectivityDevice == this.noProductLinkValue || this.connectivityDevice == this.otherProductLinkValue ? true : false;
	}

	closeRequestReimbursementModal() {
		this.openRequestReimbursementModal = false;
		this.ReimbursementAmtRequiredError = false;
	}

	handleRequestReimbursement() {
		let invoiceNumber, reimbursementAmt, exceptionReason;
		const fieldArray = this.template.querySelectorAll(".request-reimbursement-form");
		let isValid = true;
		fieldArray.forEach(getFieldValues);
		function getFieldValues(item, index) {
			if (item.name == "dealerInvoiceNumber") {
				invoiceNumber = String(item.value);
			} 
			if (item.name == "reimbursementAmount") {
				reimbursementAmt = item.value;
			}
			if (item.name == "reasonbox") {
				exceptionReason = item.value;
			}
			if(isValid){
				isValid = item.reportValidity();
			}
		}
		if(Number(reimbursementAmt) > Number(this.cost) && isValid){
			this.reimbursementOptionsValue = 'Exception';
			this.displayReasonField = true;
			if(!exceptionReason){
				isValid = false;
				const instance = this;
				window.setTimeout(function(e){
					instance.template.querySelectorAll(".request-reimbursement-form.validate").reportValidity();
				}, 500);
			}
		}
		if(this.reimbursementOptionsValue == 'Standard'){
			reimbursementAmt = this.reimbursementAmount;
			this.reibursementAmountSubmitted = this.reimbursementAmount;
		}
		if(isValid && this.ReimbursementAmtError == false && this.machineHoursError == false) {
			if(this.reimbursementOptionsValue == 'Exception' && (this.reibursementAmountSubmitted === '' || this.reibursementAmountSubmitted === null || this.reibursementAmountSubmitted === undefined || Number(this.reibursementAmountSubmitted) <= 0)) {
				this.ReimbursementAmtRequiredError = true;
				isValid = false;
		}
		if(isValid && this.ReimbursementAmtError == false && this.ReimbursementAmtRequiredError == false && this.machineHoursError == false) {
			this.isLoading = true;
			createReimbursementRequest({
					reimbursementNo: invoiceNumber,
					machineHours: this.machineHours,
					hoursUnknown: this.hoursUnknown,
					isException: (this.reimbursementOptionsValue == 'Exception') ? true : false,
					reimbursementAmt: this.reibursementAmountSubmitted != '' ? this.reibursementAmountSubmitted : this.reimbursementAmount,
					caseId: this.urlId
				})
				.then(result => {
					let response = result;
					if (response == "Success") {
						if(this.reimbursementOptionsValue == 'Exception'){
							this.saveExceptionReason(this.urlId, exceptionReason);
						}
						this.showReimbursementRequestSuccessToast();
						this.disabledClass = "cva-disabled";
					} else {
						this.showReimbursementRequestErrorToast();
						this.disabledClass = "";
					}
				}).catch(error => {
					// console.log(error);
				}).finally(() => {
					this.changeAddressModal = false;
					this.isLoading = false;
				})
			}
		}
	}

	saveExceptionReason(caseId, reason) {
		 saveDealerComment({
			caseId: caseId, 
			comment : reason
		})
		.then(result => {
			//console.log('Saved exception reason');
		})
		.catch(error => {
			// console.log(error);
			this.error = error;
			this.dealerComments = undefined;
		})
	}
		
		handleHoursCheckbox(event) {
			this.hoursUnknown = event.detail.checked;
			this.disableMachineHours = this.hoursUnknown ? true : false;
			this.machineHoursError = this.hoursUnknown == true ? false : true;
		}
		
		handleMachineHours(event) {
			this.machineHours = event.detail.value;
			this.machineHoursValue = parseFloat(this.machineHours);
			if(isNaN(this.machineHoursValue)){
				this.machineHoursValue = 0;
			}
			if (this.machineHoursValue > 0 && this.connectivityDevice == this.productLinkValue) {
				this.showHoursUnknown = false;
				this.hoursUnknown = false;
			}
			else if(this.machineHoursValue > 0 && (this.connectivityDevice == this.noProductLinkValue || this.connectivityDevice == this.otherProductLinkValue)) {
				this.showHoursUnknown = false;
			}
			else if(this.machineHoursValue == 0 && (this.connectivityDevice == this.noProductLinkValue || this.connectivityDevice == this.otherProductLinkValue)){
				this.showHoursUnknown = true;
			}
		}

		handleMachineHoursBlur() {
			if(this.connectivityDevice== this.productLinkValue && this.machineHoursValue==0 && this.machineHoursValue!==this.defaultMachineHours){ // US-22202
				this.machineHoursError = true;
			} else if ((this.connectivityDevice == this.noProductLinkValue || this.connectivityDevice == this.otherProductLinkValue) 
			&& this.machineHoursValue == 0 && this.hoursUnknown == false) {
				this.machineHoursError = true;
			} else {
				this.machineHoursError = false;
			}
		}
	
		handleRadioChange(event) {
			this.reimbursementAmount = this.cost;
			this.reimbursementOptionsValue = event.target.value;
			if(event.target.value == 'Standard') {
				this.standardOption = true;
				this.disableReimbursementField = true;
				this.displayReasonField = false
			}
			else {
				this.standardOption = false;
				this.disableReimbursementField = false;
				this.displayReasonField = true
			}
		}
		
		handleReimbursementField(e) {
			this.reibursementAmountSubmitted = e.detail.value;
		}

		handleReimbursementFieldOnBlur() {
			if(this.reibursementAmountSubmitted === '' || this.reibursementAmountSubmitted === null || this.reibursementAmountSubmitted === undefined || Number(this.reibursementAmountSubmitted) <= 0) {
				this.ReimbursementAmtRequiredError = true;
				this.ReimbursementAmtError = false;
			} else if(this.reimbursementOptionsValue == 'Exception' && this.reibursementAmountSubmitted != '' && Number(this.reibursementAmountSubmitted) <= Number(this.cost)) {
				this.ReimbursementAmtRequiredError = false;
				// e.target.setCustomValidity(this.labels.ReimbursementAmountValidation+' '+this.cost);
				// this.ReimbursementAmtError = true;
			} else {
				// e.target.setCustomValidity('');
				this.ReimbursementAmtRequiredError = false;
				this.ReimbursementAmtError = false;
			}
		}


		isInputValid() {
			let isValid = true;
			let comment = this.template.querySelector('[data-id="dealerComment"]');
			let inputFields = this.template.querySelectorAll('.validate');
			inputFields.forEach(inputField => {
				if(comment.value == '' || comment.value == undefined) {
					inputField.setCustomValidity("Please enter a note and click Submit to Proceed");
					inputField.reportValidity();
					isValid = false;
				}else{
					inputField.setCustomValidity("");
					inputField.reportValidity();
				}
			});
			return isValid;
		}
	
	validateTextAreaInput(event){
		const maxLength = parseInt(Character_Count);
		let showWarning = false;
		let inputValue = event.target.value;
		let inputLength = inputValue.length;
		if (inputLength > maxLength)
		{
			inputLength = maxLength;
			event.target.value = inputValue.substring(0,maxLength);
			showWarning = true;
		}
		let newCharCount = maxLength - inputLength;
		if(this.characterCount===0 && newCharCount===0){
			showWarning = true;
		}
		this.characterCount = newCharCount;
		if(showWarning){
			const evt = new ShowToastEvent({
				title: "Error",
				message: dealer_Error_Msg,
				variant: 'error',
			});
			this.dispatchEvent(evt);
		}
	}


	updateDealerLabor(event){
		let checked = event.target.checked;
		if(! this.disableDealerLaborUpdate){
			this.disableDealerLaborUpdate = true;
			updateCheckBox({
				id : this.contractId,
				checked : checked
			})
			.then((data)=>{		
				if(data){		
					this.DealerLabor = checked;		
				} else {		
					this.DealerLabor = !checked;		
					this.displayCheckboxUpdateError();		
				}		
			})		
			.catch((error)=>{		
				this.DealerLabor = !checked;		
				this.displayCheckboxUpdateError();		
			})		
			.finally(()=>{		
				this.disableDealerLaborUpdate = false;		
			})		
		}		
	}		
	
	updateToggleButton(event){
		let checked = event.target.checked;
		//alert(checked+' ** '+this.caseId);
		
			if(! this.disableToggle){
				this.disableToggle = true;
				updateToggle({
					id : this.caseId,
					checked : checked
				})
				.then((data)=>{	
					if(data){		
						this.Fulfilled = checked;		
					} else {		
						this.Fulfilled = !checked;		
								
					}		
				})		
				.catch((error)=>{		
					this.Fulfilled = !checked;		
					
				})		
				.finally(()=>{		
					this.disableToggle = false;		
				})		
			}
				
	}	

	displayCheckboxUpdateError(){		
		const event = new ShowToastEvent({		
			title : GC_CVA_Dealer_Labor_Failed,		
			variant: 'error',		
		});		
		this.dispatchEvent(event);		
	}

	get defaultReimbursementAmount(){
		if(this.reimbursementAmount!==null && this.reimbursementAmount!==undefined && this.reimbursementAmount!==""){
			return toCurrency(this.reimbursementAmount, this.currentUserLocale, this.caseCurrencyCode, '', true).replace(/[^0-9\.]/g,'');
		} else {
			return labels.Reimbursement_Amount;
		}
	}

	get hasProductFamily(){
		return this.productFamily != undefined && this.productFamily != null && this.productFamily != "";
	}
}