import { LightningElement, wire,track , api} from 'lwc';
import {NavigationMixin} from "lightning/navigation";
import { loadStyle } from 'lightning/platformResourceLoader';
import GC_CVA_CSS from '@salesforce/resourceUrl/GC_CVA_CSS';
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFIELD from '@salesforce/schema/User.Name';
import userEmailFIELD from '@salesforce/schema/User.Email';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getContractDetails from "@salesforce/apex/GC_CVA_ContractDetailsController.getContractDetails";
import createServiceCase from "@salesforce/apex/GC_CVA_ContractDetailsController.createServiceCase";
import updateCheckBox  from "@salesforce/apex/GC_CVA_ContractDetailsController.updateCheckBox";
import getUserInfo from "@salesforce/apex/GC_CVA_Utilities.getUserInfo";
import { toNorthAmericanPhoneNumber } from 'c/gc_CVA_Utilities';
import createCaseForAddressChangeRequest from "@salesforce/apex/GC_CVA_ContractDetailsController.createCaseForAddressChangeRequest"
import createCaseForAddContact from "@salesforce/apex/GC_CVA_ContractDetailsController.createCaseForAddContact"
import getPreventativeMaintenances from "@salesforce/apex/GC_CVA_ContractDetailsController.getPreventativeMaintenances"
import updatePreventativeMaintanance from "@salesforce/apex/GC_CVA_ContractDetailsController.updatePreventativeMaintanance"
import createRequestToCancel from "@salesforce/apex/GC_CVA_ContractDetailsController.createRequestToCancel"
import getCancellationRequest from "@salesforce/apex/GC_CVA_ContractDetailsController.getCancellationRequest"
import areFeaturesActive from '@salesforce/apex/GC_CVA_Utilities.areFeaturesActive';
import showAccountsForAccordion from "@salesforce/apex/GC_CVA_ContractDetailsController.showAccountsForAccordion";
import getTransferForm from "@salesforce/apex/GC_CVA_ContractDetailsController.getTransferForm";
import getPathPrefix from "@salesforce/apex/GC_CVA_ContractDetailsController.getPathPrefix";
import getLocale from "@salesforce/apex/GC_CVA_ContractDetailsController.getLocale";
 
/* custom labels */
import checkbox_helptext from "@salesforce/label/c.GC_CVA_Checkbox_Helptext";
import change_address from "@salesforce/label/c.GC_CVA_Change_Address";
import current_address from "@salesforce/label/c.GC_CVA_Current_Address";
import address_line_1 from "@salesforce/label/c.GC_CVA_Address_Line_1";
import address_line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2_optional";
import city from "@salesforce/label/c.GC_CVA_City";
import state from "@salesforce/label/c.GC_CVA_State";
import postal_code from "@salesforce/label/c.GC_CVA_Zip_Postal_Code";
import relevant_notes from "@salesforce/label/c.GC_CVA_Relevant_Notes";
import customer_name from "@salesforce/label/c.GC_CVA_Customer_Name";
import customer_email from "@salesforce/label/c.GC_CVA_Customer_Email"
import notes from "@salesforce/label/c.GC_CVA_Notes";
import change_address_request from "@salesforce/label/c.GC_CVA_Change_Address_Request";
import machine_address_line_1 from "@salesforce/label/c.GC_CVA_Machine_Address_Line_1";
import machine_address_line_2 from "@salesforce/label/c.GC_CVA_Address_Line_2";
import submit from "@salesforce/label/c.GC_CVA_Submit";
import cancel from "@salesforce/label/c.GC_CVA_Cancel";
import account_name from "@salesforce/label/c.GC_CVA_Account_Name";
import GC_CVA_Start_Date from "@salesforce/label/c.GC_CVA_Start_Date";
import effective_date from "@salesforce/label/c.GC_CVA_Effective_Date";
import expiration_date from "@salesforce/label/c.GC_CVA_Expiration_Date";
import page_header from "@salesforce/label/c.GC_CVA_CVA_Contract_Details";
import contract_label from "@salesforce/label/c.GC_CVA_Contract";
import contract_details from "@salesforce/label/c.GC_CVA_Contract_Details";
import change_details from "@salesforce/label/c.GC_CVA_Change_Details";
import digital_services from "@salesforce/label/c.GC_CVA_Digital_Services";
import preventative_maintenance from "@salesforce/label/c.GC_CVA_Preventative_Maint";
import ship_to_address from "@salesforce/label/c.GC_CVA_Ship_To_Address";
import dealer_labor from "@salesforce/label/c.GC_CVA_Dealer_Labor";
import agreement_type from "@salesforce/label/c.GC_CVA_Agreement_Type";
import GC_CVA_CANCEL_CVA_CONTRACT from "@salesforce/label/c.GC_CVA_CANCEL_CVA_CONTRACT";
import GC_CVA_REQUEST_UPFRONT_FULLFILLMENT from "@salesforce/label/c.GC_CVA_REQUEST_UPFRONT_FULLFILLMENT";
import GC_CVA_Case_Success from "@salesforce/label/c.GC_CVA_Case_Success";
import GC_CVA_Case_Failed from "@salesforce/label/c.GC_CVA_Case_Failed";
import Interval_Status from "@salesforce/label/c.GC_CVA_Interval_Status";
import Interval from "@salesforce/label/c.GC_CVA_Interval";
import Invoice_Number from "@salesforce/label/c.GC_CVA_Invoice_Number";
import Interval_Name from "@salesforce/label/c.GC_CVA_Interval_Name";
import Invoice_Amount from "@salesforce/label/c.GC_CVA_Invoice_Amount";
import Reimbursement_Amount from "@salesforce/label/c.GC_CVA_Reimbursement_Amount";
import Reimbursment_Status from "@salesforce/label/c.GC_CVA_Reimbursment_Status";
import CancellationRequest from "@salesforce/label/c.GC_CVA_CancellationRequest";
import CancellationRequestReasons from "@salesforce/label/c.GC_CVA_CancellationRequestReasons";
import Open from "@salesforce/label/c.GC_CVA_Open";
import Expired from "@salesforce/label/c.GC_CVA_Expired";
import Paid from "@salesforce/label/c.GC_CVA_Paid";
import Completed from "@salesforce/label/c.GC_CVA_Completed";
import Not_Scheduled from "@salesforce/label/c.GC_CVA_Not_Scheduled";
import search_value_label from "@salesforce/label/c.GC_CVA_Search_Value";
import Request_Cancellation_Failed from "@salesforce/label/c.GC_CVA_Request_Cancellation_Failed";
import Request_Cancellation_Submitted from "@salesforce/label/c.GC_CVA_Cancellation_Submitted";
import Request_Cancellation_Already_Exists from "@salesforce/label/c.GC_CVA_Cancellation_Already_Exists";
import Cancellation_Notes_Error from "@salesforce/label/c.GC_CVA_Cancellation_Notes_Error";
import New from "@salesforce/label/c.GC_CVA_New";
import Used from "@salesforce/label/c.GC_CVA_Used";
import Unfulfilled from "@salesforce/label/c.GC_CVA_Unfulfilled";
import Converted from "@salesforce/label/c.GC_CVA_Converted";
import Cancelled from "@salesforce/label/c.GC_CVA_Cancelled";
import MCF_Success from "@salesforce/label/c.GC_CVA_MCF_Success";
import MCF_failed from "@salesforce/label/c.GC_CVA_MCF_failed";
import AddressChangeSuccess  from "@salesforce/label/c.GC_CVA_Address_Change_Submitted";
import AddressChangeError  from "@salesforce/label/c.GC_CVA_Address_Change_Error";
import GC_CVA_Contact_Change_Submitted from "@salesforce/label/c.GC_CVA_Contact_Change_Submitted";
import GC_CVA_Contact_Change_Error from "@salesforce/label/c.GC_CVA_Contact_Change_Error";
import GC_CVA_Upsold_to_Dealer_CVA  from "@salesforce/label/c.GC_CVA_Upsold_to_Dealer_CVA";
import GC_CVA_Customer_sold_traded_in_machine  from "@salesforce/label/c.GC_CVA_Customer_sold_traded_in_machine";
import GC_CVA_Customer_no_longer_wants  from "@salesforce/label/c.GC_CVA_Customer_no_longer_wants";
import GC_CVA_Repossession  from "@salesforce/label/c.GC_CVA_Repossession";
import GC_CVA_Other  from "@salesforce/label/c.GC_CVA_Other";
import GC_CVA_Dealer_Labor_Success  from "@salesforce/label/c.GC_CVA_Dealer_Labor_Success";
import GC_CVA_Dealer_Labor_Failed  from "@salesforce/label/c.GC_CVA_Dealer_Labor_Failed";
import GC_CVA_Cancel_CVA_Contract_Note from "@salesforce/label/c.GC_CVA_Cancel_CVA_Contract_Note";
import currentHours from "@salesforce/label/c.GC_CVA_Current_Hours";
import GC_CVA_Start_Hours from "@salesforce/label/c.GC_CVA_Start_Hours";
import GC_CVA_End_Hours from "@salesforce/label/c.GC_CVA_End_Hours";
import GC_CVA_Select_All from "@salesforce/label/c.GC_CVA_Select_All";
import GC_CVA_Transferred from "@salesforce/label/c.GC_CVA_Transferred";
import transfer from "@salesforce/label/c.GC_CVA_Transfer";
import request_transfer from "@salesforce/label/c.GC_CVA_Request_Transfer";
import transfer_text from "@salesforce/label/c.GC_CVA_Transfer_Text";
import GC_CVA_Cancellation from "@salesforce/label/c.GC_CVA_Cancellation";
import GC_CVA_CancellationRequest_Text from "@salesforce/label/c.GC_CVA_CancellationRequest_Text";
import GC_CVA_Upfront_Text from "@salesforce/label/c.GC_CVA_Upfront_Text";
import GC_CVA_Upfront_Fulfillment from "@salesforce/label/c.GC_CVA_Upfront_Fulfillment";
import GC_CVA_Request_Fulfillment from "@salesforce/label/c.GC_CVA_Request_Fulfillment";
import GC_CVA_Transfer_CVA_Text from "@salesforce/label/c.GC_CVA_Transfer_CVA_Text";
import Shipping_Address from "@salesforce/label/c.GC_CVA_Ship_To";
import Customer_Details from "@salesforce/label/c.GC_CVA_Customer_Details";
import Not_Reporting from "@salesforce/label/c.GC_CVA_Not_Reporting";
import GC_CVA_Edit from "@salesforce/label/c.GC_CVA_Edit";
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
import GC_CVA_Valid_Email_Alert from "@salesforce/label/c.GC_CVA_Valid_Email_Alert";
import GC_CVA_Please_Note from "@salesforce/label/c.GC_CVA_Please_Note";
import GC_CVA_Download_T_A_Form from "@salesforce/label/c.GC_CVA_Download_T_A_Form";
import GC_CVA_Request_Transfer_Note from "@salesforce/label/c.GC_CVA_Request_Transfer_Note";
import GC_CVA_Request_Transfer_Note2 from "@salesforce/label/c.GC_CVA_Request_Transfer_Note2";
import GC_CVA_Close from "@salesforce/label/c.GC_CVA_Close";
import GC_CVA_Asset_Location from "@salesforce/label/c.GC_CVA_Asset_Location";
import GC_CVA_Contract_Status from "@salesforce/label/c.GC_CVA_Contract_Status";
import GC_CVA_Not_Available from "@salesforce/label/c.GC_CVA_Not_Available";
import GC_CVA_Mobile from "@salesforce/label/c.GC_CVA_Mobile";
import GC_CVA_All_Intervals_Completed from "@salesforce/label/c.GC_CVA_All_Intervals_Completed";
import GC_CVA_Shipping_Address from "@salesforce/label/c.GC_CVA_Shipping_Address";

const CHECKBOX_COLUMN = {
	label: "",
	fieldName : 'id',
	type: 'button-icon', 
	initialWidth: 10, 
	iconName: 'utility:none',
	hideLabel: true,
	title: GC_CVA_Select_All,
	alternativeText: GC_CVA_Select_All,
	cellAttributes: {
		alignment: 'center',
	},
	typeAttributes: { 
		name: 'check',
		value: 'check',
		class: { fieldName: 'checkboxClass' }, 
		iconName: 'utility:none',  // a bogus value but used for css
		variant: 'border-filled',
		disabled: { fieldName: 'checkboxDisabled' }
	}
};

const COLUMNS = [
	{label: Interval_Status, fieldName: 'id', sortable: true, cellAttributes:{ 
        iconName: { fieldName: 'displayIconName'}} , type: 'button', typeAttributes: {label: { fieldName: 'intervalStatus' }, variant: 'base'}},
	{label: Interval, fieldName: 'interval', type: 'text', sortable: true},
	//{label: currentHours, fieldName: 'currentHours', type: 'text', sortable: true},
	{label: Invoice_Number, fieldName: 'invoiceNumber', type: 'text', sortable: true, wrapText: true},

	{label: Reimbursement_Amount, fieldName: 'reimbursementAmount', type: 'currency', sortable: true, wrapText: true, cellAttributes: { alignment: 'right' },},
	{label: Reimbursment_Status, fieldName: 'reimbursementStatus', type: 'text', sortable: true, wrapText: true,
    },
	
 ];

 const EXPORTCOLUMNS = [
	{label: Interval_Status, fieldName: 'intervalStatus', type: 'text'},
	{label: Interval, fieldName: 'interval', type: 'text'},
	{label: Reimbursment_Status, fieldName: 'reimbursementStatus', type: 'text'},
	{label: Invoice_Number, fieldName: 'invoiceNumber', type: 'text'},
	{label: Reimbursement_Amount, fieldName: 'reimbursementAmount', type: 'currency'},
	{label: Reimbursment_Status, fieldName: 'reimbursementStatus', type: 'text'},
	
 ];

 const CANCELLATION_REASONS = [
	{label: GC_CVA_Upsold_to_Dealer_CVA, value: "Upsold to Dealer CVA"},
	{label: GC_CVA_Customer_sold_traded_in_machine, value: "Customer sold/traded in machine"},
	{label: GC_CVA_Customer_no_longer_wants, value: "Customer no longer wants"},
	{label: GC_CVA_Repossession, value:  "Repossession"},
	{label: GC_CVA_Other, value: "Other"}
 ];


export default class gc_CVA_ContractDetails extends NavigationMixin(LightningElement) {
	@track userId = Id;
    @track currentUserName;
    @track currentUserEmail;
    isLoading = false;
    @api recordId;
    @track changeAddressModal = false;
	@track changeContactModal = false;
	@track deleteContactModel = false;
	@track addContactModel = false;
	@track getTAForm;
	pathPrefix;
	userlocale;
	remainingIntervals;
	isContactAdd = false;
	isContactDelete = false;
	isContactUpdate = false;
    @api isLoaded = false;
    isDealer = false;
    showHeaderButton = "false";
	disableDealerLaborUpdate = false;
    urlStateParameters;
    urlId = '';
    dealerName;
    contractNumber;
    acccountName;
	accountdetail=[];
	accountinfo=[];
    customerEmail;
    phone;
    address;
	address2;
    city;
    state;
    postalCode;
    digitalServices;
    effectiveDate;
    terminationDate;
	startHours;
	endHours;
   	currentHours;
  	serialNumber;
   	model;
    DealerLabor;
	cvaAgreementType;
    value='';
	assetLocation;
	contractStatus;
    @api searchPlaceholderLabel = search_value_label;
    @api isSearch;
    @api loadSpinners = false;
    loadSpinners = true;
    currentPageReference;
    showOpenUrl;
    wiredPMData;
    @api isBlankDataFound;
    @api setFlag;
	@api hideCheckboxColumn;
	hideCheckboxColumn=true;
	@track showButtons=false;
    isSearch = false; // no search for our datatable
	isShipAddress2 = false;
	isPeginationVisible = true; // pagination visiblefor our datatable
	isPageSizeVisible = true; // page size options visible for our datatable
	perpage = 15; // 15 results per page
	defaultPage = 15 // default to 15 results per page
    setFlag = true;
    @track columns = COLUMNS;
    @track data = [];
    error = [];
    options = CANCELLATION_REASONS;
	showRequestTransferModal = false;
    showCancelCVAContractModal = false;
    displayNotes = false;
    notes = '';
    selectedReason = '';
    exportFilename = "ContractDetails";
    detailPageApiName = 'GC_CVA_OpenInterval_Detail__c';
    cancellationNotesError = false;
    labels = {
		checkbox_helptext,
        change_address,
        account_name,
        effective_date,
        expiration_date,
        page_header,
        contract_label,
        contract_details,
        change_details,
        digital_services,
        preventative_maintenance,
        ship_to_address,
        dealer_labor,
        GC_CVA_REQUEST_UPFRONT_FULLFILLMENT,
		GC_CVA_CANCEL_CVA_CONTRACT,
        GC_CVA_Case_Success, 
        GC_CVA_Case_Failed,
        address_line_1,
        address_line_2,
        city,
        state,
        postal_code,
        relevant_notes,
        customer_name,
        customer_email,
        notes,
        New,
        Used,
        Unfulfilled,
        Converted,
        Cancelled,
        machine_address_line_1,
        machine_address_line_2,
        current_address,
        submit,
        cancel,
        change_address_request,
        Interval_Status,
        Interval,
        Interval_Name,
        Invoice_Number,
		Invoice_Amount,
        Reimbursement_Amount,
        Reimbursment_Status,
        CancellationRequest,
        CancellationRequestReasons,
        Open,
        Expired,
        Completed,
		Not_Scheduled,
        Paid,
        Request_Cancellation_Failed,
        Request_Cancellation_Submitted,
		Request_Cancellation_Already_Exists,
        Cancellation_Notes_Error,
        MCF_Success,
        MCF_failed,
		AddressChangeSuccess,
		AddressChangeError,
		GC_CVA_Contact_Change_Submitted,
		GC_CVA_Contact_Change_Error,
		GC_CVA_Cancel_CVA_Contract_Note,
		agreement_type,
		GC_CVA_Start_Date,
		GC_CVA_Start_Hours,
		GC_CVA_End_Hours,
		currentHours,
		transfer,
		transfer_text,
		request_transfer,
		GC_CVA_Cancellation,
		GC_CVA_CancellationRequest_Text,
		GC_CVA_Upfront_Text,
		GC_CVA_Upfront_Fulfillment,
		GC_CVA_Request_Fulfillment,
		GC_CVA_Transfer_CVA_Text,
		GC_CVA_CVA_Contact,
		Shipping_Address,
		Customer_Details,
		GC_CVA_Edit,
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
		GC_CVA_Valid_Email_Alert,
		GC_CVA_Please_Note,
		GC_CVA_Download_T_A_Form,
		GC_CVA_Request_Transfer_Note2,
		GC_CVA_Close,
		GC_CVA_Request_Transfer_Note,
		GC_CVA_Asset_Location,
		GC_CVA_Contract_Status,
		GC_CVA_Not_Available,
		GC_CVA_Mobile,
		GC_CVA_All_Intervals_Completed,
		GC_CVA_Shipping_Address
    };

	searchParams = {
		role: null		
	};
	@track cvaName;
	@track cvaPhone;
	@track cvaEmail;
	@track index;
	
	isContactNumDisabled = false;
    isContactCodeDisabled = false;
	codeRequired = false;
	phoneRequired = false;
	contactNumber;
    mobileCode;
    
	@track enableRequestUpfrontFulfillment = false;
	@track enableCancelContractButton = false;
	@track showActionButtons = false;
	@track fromSave = false;
	
	exportColumns = EXPORTCOLUMNS;
    
	_handler;
	@track pmsToSchedule = [];
	checkboxClassBase = 'slds-checkbox-button';
	checkboxClassDisabled = this.checkboxClassBase + '_is-disabled';
	checkboxClassChecked = this.checkboxClassBase + '_is-checked';
	checkboxClassMinus = this.checkboxClassBase + '_is-minus';
    
	libInitialized = false;
	@track sessionId;
	@track cometdError;
	EVENT_TYPE = 'Cancellation Request';
	timestamp = new Date().toISOString(); // needed to force fresh apex data
    
	// flags for features still in development
    featureFlagsLoaded = false;
	useUpfrontFulfillmentCheckboxes = false;
	areActionTilesActive = true;
    productBuilderActive = false;

	@wire(getRecord, { recordId: Id, fields: [UserNameFIELD, userEmailFIELD ]}) 
    currentUserInfo({error, data}) {
        if (data) {
            this.currentUserName = data.fields.Name.value;
            this.currentUserEmail = data.fields.Email.value;
        } else if (error) {
           // this.error = error ;
        }
    }
	@wire(CurrentPageReference)
	curPageReference
    
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
       if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.setParametersBasedOnUrl();
       }
    }

	get allBoxesChecked(){
		let checked = 0;
		let all = 0;
		if(this.pmsToSchedule.length){
			this.data.forEach((row)=>{
				if(!row.checkboxDisabled){
					all+=1;
					if(this.pmsToSchedule.indexOf(row.id)>-1){
						checked+=1;
					}
				}
			});
			if(all>0){
				return all===checked;
			}
		}
		return false;
	}

	get isCancelled(){
		const isCancelled = (this.wiredCancellation && this.wiredCancellation.data) ? true : false;
		return isCancelled;
	}

	get disableCancelContractButton(){
		return this.isCancelled || !this.enableCancelContractButton;
	}

	get showCancelContractButton(){
		return !this.isCancelled && this.enableCancelContractButton;
	}

	get disableRequestUpfrontFulfillment(){
		return this.isCancelled || !this.enableRequestUpfrontFulfillment; 
	}

	get disableUpfrontFulfillmentSubmit(){
		return ! this.pmsToSchedule || ! this.pmsToSchedule.length;
	}
	getPhoneFlag(event){
        this.contactNumber = event.detail.mobileNumber;
        this.mobileCode = event.detail.mobileCode;
	}
    handleRowClick(event){
		let action = event.detail.action;
		let rowData = event.detail.rowData;
		if(action==='check'){ // checkbox functionality
			if(!rowData.checkboxDisabled){ // only run for enabled checkboxes
				let row;
				let rowNo;
				this.data.forEach((r, index)=>{
					if(r.id===rowData.id){
						row = r;
						rowNo = index;
					}
				});
				if(row){
					const inx = this.pmsToSchedule.indexOf(rowData.id);
					if(inx > -1){
						this.pmsToSchedule.splice(inx, 1);
						row.checkboxClass = this.checkboxClassBase;
					} else {
						this.pmsToSchedule.push(rowData.id);
						row.checkboxClass = this.checkboxClassChecked;
					}
					this.data.splice(rowNo, 1, row);
					this.setCheckAllCss();
				}
			}
		} else {
			if (rowData.intervalStatus == Open){
				this[NavigationMixin.Navigate]({
					type: 'comm__namedPage',
					attributes: {
						name: this.detailPageApiName
					},
					state: {
						id: rowData.id
					}
				});
			} else if (rowData.intervalStatus == Unfulfilled) {
				this.isLoading = true;
				updatePreventativeMaintanance({
					id: rowData.id
				})
				.then((result)=>{
					if (result == 'Success') {
						this.isLoading = false;
						this.isLoaded = false;
						this.data = [];
						this.showMCFSuccessToast();
						this.refreshPmData();
					} else {
						this.showMCFFailedToast();
					}
				})    
				.finally(()=>{
					this.isLoading = false;
				})
			}
		}
    }
    showMCFSuccessToast(){
        
        const event = new ShowToastEvent({
            title : this.labels.MCF_Success,
            variant: 'success',
            
        });
       
        this.dispatchEvent(event);
    }
    showMCFFailedToast(){
        const event = new ShowToastEvent({
            title : this.labels.MCF_failed,
            variant: 'error',
        });

        this.dispatchEvent(event);
    }
    @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
        this.currentPageReference = currentPageReference;

        if (this.connected) {
            
            this.generateUrls();
        } else {
           
            this.generateUrlOnConnected = true;
        }
    }

    get showPanel() {
      
        return this.currentPageReference &&
            this.currentPageReference.state.c__showPanel == 'true';
    }

    generateUrls() {
        this[NavigationMixin.GenerateUrl](this.showPanelPageReference)
            .then(url => this.showOpenUrl = url);
       
    }

   
    get showPanelPageReference() {
        return this.getUpdatedPageReference({
            c__showPanel: 'true' // Value must be a string
        });
    }

   
    get noPanelPageReference() {
        return this.getUpdatedPageReference({
         
            c__showPanel: undefined
        });
    }

   
    getUpdatedPageReference(stateChanges) {
       
        return Object.assign({}, this.currentPageReference, {
         
            state: Object.assign({}, this.currentPageReference.state, stateChanges)
        });
    }

   
 	handleRowSelection(event){
		let selectedRows = event.detail.selectedRowDetails;
		let row= this.rowData;
		let selectedRowIds= selectedRows.map(row => row.id);
		//console.log('SELECTED ROWS=', selectedRowIds);
		// take action on the selected row
		
	}
    connectedCallback() {
        getUserInfo().then((result) => {
			this.isDealer = result.isDealer;
			if(this.isDealer){
				this.dealerName = result.dealerName;
			}
        })
        .catch((error) => {
            if(error) {
                //console.log('Error:' + error.message);
            }
        });
        getContractDetails({id : this.urlId})
        .then((result) => {
			if(result.Dealer_Name__r){
				this.dealerName = result.Dealer_Name__r.Name;
			}
			if(result.Account__r.Account_Ship_To_Address2__c !='' && result.Account__r.Account_Ship_To_Address2__c !=undefined && result.Account__r.Account_Ship_To_Address2__c !=null){				this.address2 = result.Account__r.Account_Ship_To_Address2__c.toLowerCase();
                this.address2 = result.Account__r.Account_Ship_To_Address2__c.toLowerCase();
				this.isShipAddress2 = true;
			}
            this.contractNumber = result.Name;
            this.accountName = result.Account__r.Name;
            this.customerEmail = result.Account__r.Account_Site_Email__c;
            this.phone = result.Account__r.Phone;
            this.address = result.Account__r.Account_Ship_To_Address1__c.toLowerCase();
            this.city = result.Account__r.Account_Ship_To_City__c.toLowerCase();
            this.state = result.Account__r.Account_Ship_To_State_Province__c;
            this.postalCode = result.Account__r.Account_Ship_To_Zip_Postal_Code__c.toLowerCase();
            this.digitalServices = result.Assets2__r[0].Digital_Services__c;
            this.preventativeMaintenance = result.Assets2__r[0].Preventative_Maintenance__c;
			this.startHours = result.Assets2__r[0].CVA_Starting_Hours__c;
			this.assetLocation = result.Assets2__r[0].Location__c;			
			//console.log('asset location from result = ' + result.Assets2__r[0].Location__c);
			this.currentHours = Math.round(result.Assets2__r[0].Current_Hours__c);
			if(isNaN(this.currentHours)){
				this.currentHours = Not_Reporting;
			}
			this.remainingIntervals = result.Assets2__r[0].Remaining_Intervals__c;
			if(this.remainingIntervals == 0){
				this.remainingIntervals = 'Yes';
			}else if(this.remainingIntervals > 0){
				this.remainingIntervals = 'No';
			}
			
			this.endHours = result.Assets2__r[0].CVA_Starting_Hours__c + result.Assets2__r[0].CVA_Hours__c;//result.Assets2__r[0].CVA_Hours__c;
			this.serialNumber = result.Assets2__r[0].SerialNumber__c;
			this.model = result.Assets2__r[0].Model__c;
			this.cvaAgreementType = result.Assets2__r[0].Agreement_Type__c;
			if(isNaN(this.endHours)){
				this.endHours = null;
			}
            this.DealerLabor = result.Dealer_Labor__c;
            this.effectiveDate = this.changeDateFormat(result.CVA_Effective_Date__c);
            this.terminationDate = this.changeDateFormat(result.CVA_Expected_Termination_Date__c);
			if(result.CVA_Status__c == null || result.CVA_Status__c == undefined){
				this.contractStatus = GC_CVA_Not_Available;
			}else if(result.CVA_Status__c == 'ACTIVE' || result.CVA_Status__c == 'Active'){
				this.contractStatus = 'Active';
			}else if(result.CVA_Status__c == 'Terminated' || result.CVA_Status__c == 'TERMINATED'){
				this.contractStatus = 'Terminated';
			}else if(result.CVA_Status__c == 'EXPIRED' || result.CVA_Status__c == 'Expired'){
				this.contractStatus = 'Expired';
			}
			
		    //this.effectiveDate = result.CVA_Effective_Date__c;
		   // this.terminationDate = result.CVA_Expected_Termination_Date__c;
        })
       

		.catch((error) => {
		    if (error) {
		        //console.log('Error:' + error.message);
		    }
		});
		getPathPrefix().then((result) => {
			this.pathPrefix = result;
			this.pathPrefix = this.pathPrefix.replace('/s','');
		})
		.catch((error) => {
		    if (error) {
		        //console.log('Error:' + error.message);
		    }
		});
		getLocale().then((result) =>{
			this.userlocale= result;
		})
		.catch((error) => {
			if(error) {
				// console.log('Error:' + error.message);
			}
		})
		if (this.generateUrlOnConnected) {
		    this.generateUrls();
		}

		this.getCustomerDetails();

		loadStyle(this, GC_CVA_CSS + '/gcCvaFormFieldStyles.css');
		this.checkActiveFeatures();
    }

    disconnectedCallback(){
        this.featureFlagsLoaded = false;
        this.wiredPMData = null; // force data to refresh properly on right-click>reload
    }

	checkActiveFeatures(){
        let featureNames = [
            'Contract_Details_Action_Tiles',
            'Upfront_Fulfillment_Checkboxes',
            'ProductBuilderActive'
        ];
		areFeaturesActive({
			featureNames : featureNames
		})
		.then (result =>{
			if(result){
                this.areActionTilesActive = (result.Contract_Details_Action_Tiles) ? true : false;
                this.useUpfrontFulfillmentCheckboxes = (result.Upfront_Fulfillment_Checkboxes) ? true : false;
                this.productBuilderActive = (result.ProductBuilderActive) ? true : false;
			}
		})
		.catch (error =>{
			this.areActionTilesActive = false;
            this.useUpfrontFulfillmentCheckboxes = false;
            this.productBuilderActive = false;
		})
        .finally(()=>{
            this.featureFlagsLoaded = true;
            this.refreshPmData();
        })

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

    toastMsgForCasseUpdate(){
       
        let isSuccess = this.currentPageReference.state?.issuccess;
        if(isSuccess == 'true') {
            this.showMCFSuccessToast();
        } else {
            
            this.showMCFFailedToast();
        }
        
    }

	getCustomerDetails(){
		const instance = this;
		instance.customerDetailLoaded = true;
		showAccountsForAccordion({contractId : this.urlId})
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
				//console.log('Error:' + error.message);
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

    handleReasonChange(e) {
        this.selectedReason = e.target.value;
		this.template.querySelector('.extension-request-form.extensionReason').value = e.target.value;
		if(e.target.value){
			this.template.querySelector('.extension-request-form.extensionReason').reportValidity();
		}
        if(e.target.value == 'Other') {
            this.displayNotes = true;
        } else {
            this.displayNotes = false;
            this.cancellationNotesError = false;
        }
    }

    submitCancellationRequest() {
		let isValid = this.template.querySelector('.extension-request-form.extensionReason').reportValidity();
		if(isValid){

			if(this.displayNotes) {
				let note = this.template.querySelector('.reason-note');
				if(!note.value) {
					this.cancellationNotesError = true;
				} else {
					this.cancellationNotesError = false;
				}
			}
			if (!this.cancellationNotesError) {
				this.isLoading = true;
				createRequestToCancel({
					contractId: this.urlId,
					reason: this.selectedReason,
					notes: this.notes
				})
				.then((result) => {
					if(result==="success"){
						this.wiredCancellation.data = this.urlId;
						this.showCancellationRequestSuccessToast();
					} else if(result==="exists"){
						this.showCancellationRequestAlreadyExistsToast();
					}
				}).catch((error) => {
					//console.log('Error:' + error.message);
					this.showCancellationRequestFailedToast();
				})
				.finally(()=>{
					this.handleCancellationResponse();
				})
			}
		}
    }
    
	handleCancellationResponse(){
		this.isLoading = false;
		this.isLoaded = false;
		this.data = [];
		this.closeCancelCVAContractModal();
		this.refreshPmData();
    }
    
	handleUpfrontFulfilment(){
		this.handleCheckbox();
		if(this.useUpfrontFulfillmentCheckboxes){
			let curScroll = window.scrollY;
			this.isLoaded = false;
			this.pmsToSchedule = [];
			this.isPeginationVisible = false;
			this.isPageSizeVisible = false;
			const instance = this;
			window.setTimeout(function(){
				const rows = [];
				instance.data.forEach((row)=>{
					if(row.checkboxDisabled){
						row.checkboxClass = instance.checkboxClassDisabled;
					} else {
						row.checkboxClass = instance.checkboxClassBase;
					}
					rows.push(row);
				});
				instance.columns.unshift(CHECKBOX_COLUMN);
				instance.data = rows;
				instance.isLoaded = true;
				instance.showButtons=true;
				instance.enableRequestUpfrontFulfillment=false;
				window.setTimeout(function(){
					window.scroll(0, curScroll);
				}, 50);
				instance.bindCheckAll();
			}, 100);
		} else {
			this.createServiceIntervalCase();
		}
	}

	closeFulfilmentRequest(){
		let curScroll = window.scrollY;
		this.isLoaded = false;
		this.pmsToSchedule = [];
		const instance = this;
		let timer = (this.fromSave) ? 1000 : 100;
		this.isPeginationVisible = true;
		this.isPageSizeVisible = true;
		window.setTimeout(function(){
			const rows = [];
			instance.data.forEach((row)=>{
				row.checkboxClass = undefined;
				rows.push(row);
			});
			instance.data = rows;
			instance.columns.splice(0,1);
			instance.isLoaded = true;
			instance.showButtons=false;
			if(!instance.fromSave){
				instance.enableRequestUpfrontFulfillment=true;
			}
			this.fromSave = false;
			window.setTimeout(function(){
				window.scroll(0, curScroll);
			}, 50);
		}, timer);
	}

	handleSubmitUpfrontFulfilment(){
        this.createServiceIntervalCase();
		this.showButtons=false;
	}

    handleNotesChange(e) {
        this.notes = e.target.value;
        if(e.target.value == '' || !e.target.value) {
            this.cancellationNotesError = true;
        } else {
            this.cancellationNotesError = false;
        }
    }

    showCancellationRequestFailedToast() {
        const event = new ShowToastEvent({
            title: this.labels.Request_Cancellation_Failed,
            
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

    showCancellationRequestSuccessToast() {
        const event = new ShowToastEvent({
            title: this.labels.Request_Cancellation_Submitted,
            
            variant: 'success',
        });
        this.dispatchEvent(event);
    }

	showCancellationRequestAlreadyExistsToast(){
		const event = new ShowToastEvent({
            title: this.labels.Request_Cancellation_Already_Exists,
            
            variant: 'error',
        });
        this.dispatchEvent(event);
	}

	 //unchecks the transfer/Upfront Fulfillment/CancelCVA  checkboxes after they are clicked so the element doesn't stay highlighted
	 handleCheckbox() {
        this.template.querySelectorAll("input").forEach((ele) => {
            ele.checked = false;
        });
    }


    getValue(field) {
        return (field) ? field : '';
    }

	@wire(getCancellationRequest, {id : "$curPageReference.state.id"})
	wiredCancellation;

	@wire(getPreventativeMaintenances, {id : "$curPageReference.state.id",  timestamp : "$timestamp", featureFlagsLoaded : "$featureFlagsLoaded"})
    loadDataTable(value){
		this.isLoaded = false;
		if(!value || !this.featureFlagsLoaded){
			this.data = [];
			this.isBlankDataFound = true;
			return;
		}
		this.wiredPMData = value; // for refeshing later
		let enableRequestUpfrontFulfillment = false;
		const { data, error } = value;
		if(data){
			let currentData = [];
			if(data.length){
				data.forEach((r) => {
					let row = JSON.parse(JSON.stringify(r));
					
					if(row.pmRecord){
						let checkboxClass = this.checkboxClassDisabled; // disable the checkbox by default
						let checkboxDisabled = true; // disable the checkbox by default
						let subType_1 = (row.caseRecord) ? row.caseRecord.Sub_Type_1__c : null;
						if(subType_1===undefined || subType_1===null || subType_1===""){
							const agreementType = row.pmRecord.Asset__r.Agreement_Type__c;
							const intervalSequenceInteger = parseInt(row.pmRecord.Interval_Sequence__c);
							const PMIntervalName = row.pmRecord.Interval_Name__c;
							if(agreementType.indexOf('New') > -1){
								subType_1 = "" + intervalSequenceInteger;
							} else if (agreementType.indexOf('Used') > -1){
                                if(this.productBuilderActive){
                                    subType_1 = "" + intervalSequenceInteger;
                                } else {
                                    subType_1 = PMIntervalName.substring(PMIntervalName.indexOf('Used')+5);
                                }
							} else {
								subType_1 = "";
							}
						}
						let rowData = {
							id : row.pmRecord.Id,
							invoiceNumber : this.getValue(row.pmRecord.Dealer_Invoice_Number__c),
							reimbursementAmount : this.getValue(row.pmRecord.Dealer_Invoice_Amount__c),
							interval : this.getValue(subType_1)
						};
						// if(row.pmRecord.Asset__r.Agreement_Type__c.includes(New)){
						// 	rowData.intervalName = this.getValue(row.pmRecord.Interval_Name__c.substring( 0 , row.pmRecord.Interval_Name__c.indexOf('/')));
						// } else if(row.pmRecord.Asset__r.Agreement_Type__c.includes(Used)){
						// 	rowData.intervalName = this.getValue(row.pmRecord.Interval_Name__c.substring(row.pmRecord.Interval_Name__c.indexOf(Used , 1) ));
						// }
						
						if(row.pmRecord.Completed__c == 'YES'){
							rowData.intervalStatus = Completed;
							//this.disabledCheckbox=true;
						} else if(row.pmRecord.Completed__c == 'NO'){
							this.enableCancelContractButton = this.enableCancelContractButton || ! row.isTransferredCase; // set to true if this case hasn't been transferred
							if(row.caseRecord){
								if(row.pmRecord.Asset__r.Current_Hours__c) {
									//rowData.currentHours = Math.round(this.getValue(row.pmRecord.Asset__r.Current_Hours__c));
									// this.currentHours = Math.round(this.getValue(row.pmRecord.Asset__r.Current_Hours__c));
								}
								if(row.caseRecord.Status == 'Open'){
									rowData.intervalStatus = Open;
									rowData.displayIconName = 'utility:open';
									rowData.id = row.caseRecord.Id;
									//this.disabledCheckbox=true;
								} else if(row.caseRecord.Status == 'Cancelled' && row.caseRecord.CVA_Interval__c == 'Unfulfilled'){
									rowData.intervalStatus = Unfulfilled;//Expired;
									rowData.displayIconName = 'utility:refresh';
									rowData.id = row.caseRecord.Id;
									enableRequestUpfrontFulfillment = enableRequestUpfrontFulfillment || ! row.isTransferredCase; // set to true if this case hasn't been transferred
									checkboxClass = this.checkboxClassBase; // if this row hasn't been scheduled yet, enable the checkbox
									checkboxDisabled = false; // if this row hasn't been scheduled yet, enable the checkbox
								}
							} else {
								rowData.intervalStatus = Not_Scheduled;
								enableRequestUpfrontFulfillment = enableRequestUpfrontFulfillment || ! row.isTransferredCase; // set to true if this case hasn't been transferred
								checkboxClass = this.checkboxClassBase; // if this row hasn't been scheduled yet, enable the checkbox
								checkboxDisabled = false; // if this row hasn't been scheduled yet, enable the checkbox
							}
						}
						rowData.checkboxClass = checkboxClass;
						rowData.checkboxDisabled = checkboxDisabled;
						if(row.pmRecord.AP_Invoice_Number__c && row.pmRecord.AP_Invoice_Number__c == Converted.toLowerCase() || row.pmRecord.AP_Invoice_Number__c == Converted.toUpperCase() || row.pmRecord.AP_Invoice_Number__c == Converted ){
							rowData.reimbursementStatus = Paid; 
						}else if(row.pmRecord.Reimbursement_Date__c){
							row.pmRecord.Reimbursement_Date__c=this.changeDateFormat(row.pmRecord.Reimbursement_Date__c);
							rowData.reimbursementStatus = (Paid +' '+ this.getValue(row.pmRecord.Reimbursement_Date__c));
						}else if (!row.caseRecord){
							rowData.reimbursementStatus = " ";
						} else{
							rowData.reimbursementStatus = this.getValue(row.caseRecord.CVA_Reimbursement_Status__c);
						}
						// if this case has been transferred to another dealer, set values accordingly
						if(row.isTransferredCase){
							rowData.intervalStatus = GC_CVA_Transferred;
							rowData.displayIconName = null;
							rowData.id = row.pmRecord.Id;
							rowData.checkboxClass = this.checkboxClassDisabled;
							rowData.checkboxDisabled = true;
							rowData.reimbursementStatus = " ";
							row.pmRecord.AP_Invoice_Number__c = null;
							row.pmRecord.Reimbursement_Date__c = null;
						}
						currentData.push(rowData);
					}
				});
				
			} else {
				this.enableCancelContractButton = true;
			}
			this.data = currentData;
			this.error = undefined;
			if(!this.fromSave){
				this.isLoaded = true;
			}
			this.isBlankDataFound = false;
		} else if(error){
			//console.log('Error:' + error.message);
			
			this.error = error;
			this.data = undefined;
			this.isLoaded = true;
			this.isBlankDataFound = true;
		}
		
		this.enableRequestUpfrontFulfillment = enableRequestUpfrontFulfillment;
		this.showActionButtons = true;
	}

	bindCheckAll(){
		const instance = this;
		window.setTimeout(function(){
			const icons = instance.getElementsByClassName('slds-icon-utility-none');
			if(icons && icons.length){
				if(instance._handler){
					try{
						icons[0].removeEventListener('click', instance._handler)
					} catch(e){
						// event listener wasn't set
					}
				}
				icons[0].addEventListener('click', instance._handler = instance.handleCheckAllClick.bind(instance));
				icons[0].title = GC_CVA_Select_All;
			}
		}, 100);
	}

	handleCheckAllClick(){
		const checkAllBoxes = ! this.allBoxesChecked;
		const rows = [];
		const pmsToSchedule = [];
		const instance = this;
		this.data.forEach((row)=>{
			if(!row.checkboxDisabled){
				if(checkAllBoxes){
					pmsToSchedule.push(row.id);
					row.checkboxClass = instance.checkboxClassChecked;
				} else {
					row.checkboxClass = instance.checkboxClassBase;
				}
			}
			rows.push(row);
		});
		this.pmsToSchedule = pmsToSchedule;
		this.data = rows;
		this.setCheckAllCss();
	}

	setCheckAllCss(){
		const icons = this.getElementsByClassName('slds-icon-utility-none');
		if(icons && icons.length){
			icons[0].classList.remove(this.checkboxClassChecked, this.checkboxClassMinus);
			if(this.allBoxesChecked){
				icons[0].classList.add(this.checkboxClassChecked);
			} else if(this.pmsToSchedule.length){
				icons[0].classList.add(this.checkboxClassMinus);
			}
		}
	}

	updateCheckAll(){

	}

	refreshPmData(){
		this.timestamp = new Date().toISOString();
	}

    //adjusts date string so that it display MM/DD/YYYY
    changeDateFormat(date) {
		if(date){
			let dateArray = date.split("-");
			let year = dateArray.shift("-");
			dateArray.push(year);
			date = dateArray.join("/");
		}
        return date;
    }
    
    setParametersBasedOnUrl() {
        this.urlId = this.urlStateParameters.id || null;
    }

    updateDealerLabor(event){
		let checked = event.target.checked;
		if(! this.disableDealerLaborUpdate){
			this.disableDealerLaborUpdate = true;
			updateCheckBox({
				id : this.urlId,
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
	
	displayCheckboxUpdateError(){		
		const event = new ShowToastEvent({		
			title : GC_CVA_Dealer_Labor_Failed,		
			variant: 'error',		
		});		
		this.dispatchEvent(event);		
	}
	openRequestTransferModal(){
		this.handleCheckbox();
		this.showRequestTransferModal = true;
	}
	hideRequestTransferModal(){
		this.showRequestTransferModal = false;
	}
    displayCancelCVAContractModal(){
		this.handleCheckbox();
        this.showCancelCVAContractModal = true;  
    }

    closeCancelCVAContractModal(){
        this.showCancelCVAContractModal = false;
        this.displayNotes = false;
    }
	downloadTAForm(){
		getTransferForm({ locale :  this.userlocale})
		.then((result) => {
			if(result) {
				this.getTAForm = result.Id;
			}
		var encodedUrl = encodeURI(this.pathPrefix + "/servlet/servlet.FileDownload?file="+this.getTAForm+"&type=pdf");
        window.open(encodedUrl);
		})
		.catch((error) => {
			if(error) {
				// console.log('Error:' + error.message);
			}
		})
	}
    createServiceIntervalCase() {
         this.isLoading = true;
		 let params = { id: this.urlId, pmIdSet: null};
		 if(this.useUpfrontFulfillmentCheckboxes){
			params.pmIdSet = this.pmsToSchedule;
		 }
		 // console.log('SELECEDIDS=',JSON.stringify(this.pmsToSchedule));
         createServiceCase(params)
		.then((result) => {
			if (result) {
				this.isLoading = false;
				this.isLoaded = false;
				this.data = [];
				this.refreshPmData();
				this.showCaseCreatedToast();
				if(this.useUpfrontFulfillmentCheckboxes){
					this.fromSave = true;
					this.closeFulfilmentRequest();
				}
			} else {
				this.showCaseCreationFailedToast();
			}
		})
		.catch((error)=>{
			this.showCaseCreationFailedToast();
		})
		.finally(()=>{
			this.isLoading = false;
		})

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
	isInputValid() {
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
	SaveChangeAddress(){
		if(this.isInputValid()) {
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
				createCaseForAddressChangeRequest({ caseRecord : Description,
												id :  this.urlId})
				.then(result => {

					
					let response = result;
					if(response == "Success") {
						this.showAddressChangeSubmitToast();
					}
					else {
						this.showAddressChangeErrorToast();
					}
				}).catch( error => {
					//console.log(error);
				}).finally(()=>{
					this.changeAddressModal = false;
					this.isLoading = false;
				}) 
			}
		}
	}
	contactChangeRequest(){
		if(this.isInputValid()) {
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
						Description = Description +"\n" + releventNotes;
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
							desLine3 + this.cvaName + ", " + this.cvaEmail + ", " + this.cvaPhone + ", \n" +releventNotes;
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

     showCaseCreatedToast() {
        const event = new ShowToastEvent({
            title: this.labels.GC_CVA_Case_Success,
            
            variant: 'success',
        });
        this.dispatchEvent(event);
    }

    showCaseCreationFailedToast() {
        const event = new ShowToastEvent({
            title: this.labels.GC_CVA_Case_Failed,
          
            variant: 'error',
        });
        this.dispatchEvent(event);
    }

}