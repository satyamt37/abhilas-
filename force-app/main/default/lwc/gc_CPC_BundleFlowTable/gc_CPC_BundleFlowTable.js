import { LightningElement, api, track, wire } from 'lwc';
import getSubmittedOrdersInfo from '@salesforce/apex/GC_CPC_BundleFlowController.getSubmittedOrdersInfo';
import getSubmittedOrdersInfoApprove from '@salesforce/apex/GC_CPC_BundleFlowController.getSubmittedOrdersInfoApprove';
import approveRejectOrders from '@salesforce/apex/GC_CPC_BundleFlowController.approveRejetOrders';
		// security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end
import getListViewId from '@salesforce/apex/GC_CPC_BundleFlowController.getListViewId';
import { loadStyle } from "lightning/platformResourceLoader";
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.gc_CPC_ItemsPerPage';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';
import gC_Cpc_Css from "@salesforce/resourceUrl/GC_CPC_CSS";
import {FlowAttributeChangeEvent, FlowNavigationNextEvent, FlowNavigationFinishEvent, FlowNavigationBackEvent} from 'lightning/flowSupport';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';

//import column name labels
import gc_CPC_OrderField_companyName from '@salesforce/label/c.gc_CPC_OrderField_companyName';
import gc_CPC_OrderFieldCreate_programName from '@salesforce/label/c.gc_CPC_OrderFieldCreate_programName';
import gc_CPC_OrderField_email from '@salesforce/label/c.gc_CPC_OrderField_email';
import gc_CPC_orderName from '@salesforce/label/c.gc_CPC_orderName';
import gc_CPC_ProgramNumber	from '@salesforce/label/c.gc_CPC_ProgramNumber';
import gc_CPC_OrderAmountColumn from '@salesforce/label/c.gc_CPC_OrderAmountColumn';
import gc_CPC_SubmittedByColumn from '@salesforce/label/c.gc_CPC_SubmittedByColumn';
import gc_CPC_SubmittedDateColumn from '@salesforce/label/c.gc_CPC_SubmittedDateColumn';
import gc_CPC_StatusColumn from '@salesforce/label/c.gc_CPC_StatusColumn';
import gc_CPC_CertificateTotalColumn from '@salesforce/label/c.gc_CPC_CertificateTotalColumn';
import gc_CPC_Approve_Reject_Reject_Option from '@salesforce/label/c.gc_CPC_Approve_Reject_Reject_Option';
import gc_CPC_Approve_Reject_Approve_Option from '@salesforce/label/c.gc_CPC_Approve_Reject_Approve_Option';
import gc_CPC_Approve_Reject_Radio_Button_Label from '@salesforce/label/c.gc_CPC_Approve_Reject_Radio_Button_Label';
import gc_CPC_Approve_Reject_Finish_Button from '@salesforce/label/c.gc_CPC_Approve_Reject_Finish_Button';
import gc_CPC_Bundle_Flow_No_Parent_Help_Text from '@salesforce/label/c.gc_CPC_Bundle_Flow_No_Parent_Help_Text';
import gc_CPC_Bundle_Flow_Radio_Button_Create_New from '@salesforce/label/c.gc_CPC_Bundle_Flow_Radio_Button_Create_New';
import gc_CPC_Bundle_Flow_Radio_Button_Add_Existing from '@salesforce/label/c.gc_CPC_Bundle_Flow_Radio_Button_Add_Existing';
import gc_CPC_Bundle_Flow_Radio_Button_Bundle_Records from '@salesforce/label/c.gc_CPC_Bundle_Flow_Radio_Button_Bundle_Records';
import gc_CPC_approveManagerColumn from '@salesforce/label/c.gc_CPC_approveManagerColumn';
import gc_CPC_CancelLabel from '@salesforce/label/c.gc_CPC_CancelLabel';
import GC_OCA_Button_Label_Next from '@salesforce/label/c.GC_OCA_Button_Label_Next';
import GC_CPC_PrepaidOrderNumber from '@salesforce/label/c.GC_CPC_PrepaidOrderNumber';

// VAN Fields
import Split_Party_1_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_1_Issued_Amts';
import Split_Party_2_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_2_Issued_Amts'; 
import Dealer_Eligible_Invoice_Date from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Date';
import Dealer_Eligible_Invoice_Number from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Number';
import Customer_Number from '@salesforce/label/c.gc_CPC_Customer_Number';
import Account_Rep from '@salesforce/label/c.gc_CPC_Account_Rep';
import Cell_phone from '@salesforce/label/c.gc_CPC_Cell_phone';

//Bundle Flow Table Columns
const bundleColumns = [
    { label: GC_CPC_PrepaidOrderNumber, fieldName: 'masterNumber', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_orderName, fieldName: 'orderUrl', initialWidth: 200, sortable: "true", type: 'url', typeAttributes: {
        label: { fieldName: 'orderName' },
        target: "_blank" ,linkify: true
    } },
    { label: gc_CPC_OrderFieldCreate_programName, fieldName: 'programName', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_ProgramNumber, fieldName: 'programNumber', initialWidth: 200, sortable: "true" },
    //{ label: gc_CPC_OrderField_companyName, fieldName: 'companyName', initialWidth: 200, sortable: "true", type: "text" },
    { label: gc_CPC_OrderField_email, fieldName: 'orderEmail', initialWidth: 200, sortable: "true" },
    { label: Cell_phone, fieldName: 'cellPhone', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_OrderAmountColumn, fieldName: 'orderAmount', initialWidth: 400, sortable: "true" },
    { label: Split_Party_1_Issued_Amts, fieldName: 'sp1IssuedAmt', initialWidth: 400, sortable: "true" },
    { label: Split_Party_2_Issued_Amts, fieldName: 'sp2IssuedAmt', initialWidth: 400, sortable: "true" },
    { label: Account_Rep, fieldName: 'dealerSalesRep', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_CertificateTotalColumn, fieldName: 'certificateTotal', initialWidth: 400, sortable: "true" }, 
    { label: gc_CPC_StatusColumn, fieldName: 'orderStatus', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_SubmittedDateColumn, fieldName: 'submittedDate', initialWidth: 200, sortable: "true", type: 'date', typeAttributes: {
        year: "numeric",
        month: "numeric",
        day: "numeric",
        hour: "2-digit",
        minute: "2-digit" 
    } },
    { label: gc_CPC_SubmittedByColumn, fieldName: 'submittedBy', initialWidth: 200, sortable: "true" },
     
    {
      label: Dealer_Eligible_Invoice_Date, fieldName: 'dealerInvoiceDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
        class: 'slds-text-align_left'
      }
    },
    { label: Dealer_Eligible_Invoice_Number, fieldName: 'dealerInvoiceNumber', initialWidth: 200, sortable: "true" },
    { label: Customer_Number, fieldName: 'ccid', initialWidth: 200, sortable: "true" }
];

//Approve Table Columns
const approveColumns = [
    { label: GC_CPC_PrepaidOrderNumber, fieldName: 'masterNumber', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_orderName, fieldName: 'orderUrl', initialWidth: 200, sortable: "true", type: 'url', typeAttributes: {
        label: { fieldName: 'orderName' },
        target: "_blank" ,linkify: true
    } },
    { label: gc_CPC_OrderFieldCreate_programName, fieldName: 'programName', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_ProgramNumber, fieldName: 'programNumber', initialWidth: 200, sortable: "true" },
    //{ label: gc_CPC_OrderField_companyName, fieldName: 'companyName', initialWidth: 200, sortable: "true", type: "text" },
    { label: gc_CPC_OrderField_email, fieldName: 'orderEmail', initialWidth: 200, sortable: "true" },
    { label: Cell_phone, fieldName: 'cellPhone', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_OrderAmountColumn, fieldName: 'orderAmount', initialWidth: 400, sortable: "true" },
    { label: Split_Party_1_Issued_Amts, fieldName: 'sp1IssuedAmt', initialWidth: 400, sortable: "true" },
    { label: Split_Party_2_Issued_Amts, fieldName: 'sp2IssuedAmt', initialWidth: 400, sortable: "true" },
    { label: Account_Rep, fieldName: 'dealerSalesRep', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_CertificateTotalColumn, fieldName: 'certificateTotal', initialWidth: 400, sortable: "true" }, 
    { label: gc_CPC_approveManagerColumn, fieldName: 'managerApproval', initialWidth: 200, sortable: "true", type:'boolean' },
    { label: gc_CPC_StatusColumn, fieldName: 'orderStatus', initialWidth: 200, sortable: "true" },
    { label: gc_CPC_SubmittedDateColumn, fieldName: 'submittedDate', initialWidth: 200, sortable: "true", type: 'date', typeAttributes: {
        year: "numeric",
        month: "numeric",
        day: "numeric",
        hour: "2-digit",
        minute: "2-digit" 
     } 
    },
    { label: gc_CPC_SubmittedByColumn, fieldName: 'submittedBy', initialWidth: 200, sortable: "true" },  
    {
     label: Dealer_Eligible_Invoice_Date, fieldName: 'dealerInvoiceDate', type: 'date-local', initialWidth: 200, sortable: "true", cellAttributes: {
       class: 'slds-text-align_left'
     }
    },
    { label: Dealer_Eligible_Invoice_Number, fieldName: 'dealerInvoiceNumber', initialWidth: 200, sortable: "true" },
    { label: Customer_Number, fieldName: 'ccid', initialWidth: 200, sortable: "true" },
];


export default class Gc_CPC_BundleFlowTable extends NavigationMixin(LightningElement) {
    label = {
        viewLbl,
        perPageLbl,
        noDataAvailable,
        gc_CPC_Approve_Reject_Reject_Option,
        gc_CPC_Approve_Reject_Approve_Option,
        gc_CPC_Approve_Reject_Radio_Button_Label,
        gc_CPC_Approve_Reject_Finish_Button,
        gc_CPC_Bundle_Flow_No_Parent_Help_Text,
        gc_CPC_Bundle_Flow_Radio_Button_Create_New,
        gc_CPC_Bundle_Flow_Radio_Button_Add_Existing,
        gc_CPC_Bundle_Flow_Radio_Button_Bundle_Records,
        gc_CPC_CancelLabel,
        GC_OCA_Button_Label_Next
    };    

    @api displayErrorMessage = false;
    @api orderRecords = [];
    @api programID;
    @api selectedRecords = [];
    @api flowName;
    @api createNewBoolean;
    @api addToExistingBoolean;
    @api createBoolean;
    @api selectedTableRecords = [];
    @api allSelectedRecords = [];
    @api createNewMeetCriteria = false;
    @api addExistingMeetCriteria = false;
    @api isSameMasterOrder = false;
    @api masterOrderNumber ;
    @api masterOrder ;
    @api amountOfSelectedRecords;
    @api isApprove = false ;
    @api isRejected = false;
    @api isCreate = false;
    @api isAddExisting = false;
    @api isApproveRejectOutcome = false;
    @api approvalAmountOfSelectedRecords = 0;
    @api parentLookupId;
    @api parentLookupIBundle;
    @api parentDoesnotSelected = false;
    @api isCancelOutcome = false;
    @api isApproveDefaultOutcome = false;
    @api showCancelButton;
    @api hideFinalToast;
    @api screenLanguage;

    @track bundleColumnList = bundleColumns;
    @track approveColumnList = approveColumns;
    @track resultsData = [];
    @track allData;
      data = [];
    @track emptymessage = false;
    @track page = 1;
    @track perpage = 5;
    @track totalpages;
    @track pages =[];
     set_size = 5;
    @track defaultPage = 5;
    @track isPeginationVisible = true;
    @track searchText='';
    @track filteredRecords;
    @track search=search_label;
    @track sortBy;
    @track sortDirection;
    @track showPageArrows = false;
    @track editFormModal = false;  
    @track recordsCount = 0;
    @track deleteDialogModal = false;
    @track disableDeleteButton = true;
    selection = [];
    isPageSizeVisible=true;
    isBigHeaderRequired = true;
    isSearch = true;
    hideCheckboxColumn = false;
    selectedRowsInTable;
    @track trackSpinner = false;
    @track isApproveFlow = false;

    connectedCallback() {
        //loadStyle(this, gC_Cpc_Css);
        if (this.flowName === 'bundleFlow') {
            this.isApproveFlow = false;
            this.getResultsBundle();
        }
        else if(this.flowName === 'approvalFlow') {
            this.isApproveFlow = true;
            this.getResultsApprove();
        }

        if(this.displayErrorMessage) {
            this.isCreate = false;
            this.isAddExisting = true;
            var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isCreate', this.isCreate );
            this.dispatchEvent(attributeChangeEvent);
            attributeChangeEvent = new FlowAttributeChangeEvent ( 'isAddExisting', this.isAddExisting );
            this.dispatchEvent(attributeChangeEvent);
        } else {
            this.isCreate = true;
            this.isAddExisting = false;
            var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isCreate', this.isCreate );
            this.dispatchEvent(attributeChangeEvent);
            attributeChangeEvent = new FlowAttributeChangeEvent ( 'isAddExisting', this.isAddExisting );
            this.dispatchEvent(attributeChangeEvent);
        }
    }

    //HTML Flow Type Check
    get isApprovalFlow(){
        return this.flowName === 'approvalFlow';
    }

    get isBundleFlow(){
        return this.flowName === 'bundleFlow';
    }

    //Table Data Functions
    getResultsBundle() {
        this.resultsData=[];
        getSubmittedOrdersInfo()
            .then(orddata => {
                let finalData=[];
                for(var i=0;i<orddata.length;i++) {
                    finalData.push({
                        Id : String(this.getValue(orddata[i].id)),
                        masterNumber: String(this.getValue(orddata[i].orderNumber)),
                        orderUrl: this.getValue(orddata[i].orderUrl),
                        orderName: String(this.getValue(orddata[i].orderName)),
                        programName: String(this.getValue(orddata[i].programName)),
                        programNumber: String(this.getValue(orddata[i].programNumber)),
                        companyName: String(this.getValue(orddata[i].companyName)),
                        orderEmail: String(this.getValue(orddata[i].mail)),
                        orderAmount: String(this.getValue(orddata[i].orderAmount)),
                        certificateTotal: String(this.getValue(orddata[i].certificateTotal)),
                        orderStatus: String(this.getValue(orddata[i].orderStatus)),
                        submittedDate: new Date(this.getValue(orddata[i].submitDate)),
                        submittedBy: String(this.getValue(orddata[i].submittedBy)),
                        numericOrderAmount: String(this.getValue(orddata[i].numericOrderAmount)),
                        numericCertTotal: String(this.getValue(orddata[i].numericCertTotal)),
                        sp1IssuedAmt : this.getValue(orddata[i].sp1IssuedAmt),
                        sp2IssuedAmt : this.getValue(orddata[i].sp2IssuedAmt),
                        dealerInvoiceDate : this.getValue(orddata[i].dealerInvoiceDate),
                        dealerInvoiceNumber : this.getValue(orddata[i].dealerInvoiceNumber),
                        ccid : this.getValue(orddata[i].ccid),
                        dealerSalesRep : this.getValue(orddata[i].dealerSalesRep),
                        cellPhone : this.getValue(orddata[i].cellPhone)

                    });
                }
                this.resultsData = [... finalData];
                this.paginationStart();
            })
            .catch(error => {
                this.errors = error;
            });
    }

    getResultsApprove() {
        this.resultsData=[];
        getSubmittedOrdersInfoApprove()
            .then(orddata => {
                let finalData=[];
                for(var i=0;i<orddata.length;i++) {
                    finalData.push({
                        Id : String(this.getValue(orddata[i].id)),
                        masterNumber: String(this.getValue(orddata[i].orderNumber)),
                        orderUrl: this.getValue(orddata[i].orderUrl),
                        orderName: String(this.getValue(orddata[i].orderName)),
                        programName: String(this.getValue(orddata[i].programName)),
                        programNumber: String(this.getValue(orddata[i].programNumber)),
                        companyName: String(this.getValue(orddata[i].companyName)),
                        orderEmail: String(this.getValue(orddata[i].mail)),
                        orderAmount: String(this.getValue(orddata[i].orderAmount)),
                        certificateTotal: String(this.getValue(orddata[i].certificateTotal)),
                        orderStatus: String(this.getValue(orddata[i].orderStatus)),
                        submittedDate: new Date(this.getValue(orddata[i].submitDate)),
                        submittedBy: String(this.getValue(orddata[i].submittedBy)),
                        managerApproval: this.getValue(orddata[i].managerApproval),
                        numericOrderAmount: String(this.getValue(orddata[i].numericOrderAmount)),
                        numericCertTotal: String(this.getValue(orddata[i].numericCertTotal)),

                        sp1IssuedAmt : this.getValue(orddata[i].sp1IssuedAmt),
                        sp2IssuedAmt : this.getValue(orddata[i].sp2IssuedAmt),
                        dealerInvoiceDate : this.getValue(orddata[i].dealerInvoiceDate),
                        dealerInvoiceNumber : this.getValue(orddata[i].dealerInvoiceNumber),
                        ccid : this.getValue(orddata[i].ccid),
                        dealerSalesRep : this.getValue(orddata[i].dealerSalesRep),
                        cellPhone : this.getValue(orddata[i].cellPhone)
                    });
                }
                this.resultsData = [... finalData];
                this.paginationStart();
            })
            .catch(error => {
                this.errors = error;
            });
    }   

    getValue(field) {
        return (field) ? field : '';
    }

    //************* */
    handleRowSelection(event) {
        this.selectedTableRecords = [];
        this.allSelectedRecords = [];

        this.orderRecords = event.detail.selectedRows;

        this.createNewMeetCriteria = false;
        this.addExistingMeetCriteria = false;

        var auxAmountOfRecords = 0;
        this.orderRecords.forEach(ordRecord => {
            auxAmountOfRecords += 1;
            
            this.selectedTableRecords.push(ordRecord.Id);
            this.allSelectedRecords.push(ordRecord);
        });

        this.createNewMeetCriteria = this.selectedTableRecords.length >= 2;
        this.addExistingMeetCriteria = this.selectedTableRecords.length >= 1;
        this.amountOfSelectedRecords = auxAmountOfRecords;

        
        var attributeChangeEvent = new FlowAttributeChangeEvent ( 'orderRecords', this.orderRecords );
        this.dispatchEvent(attributeChangeEvent);
        /*
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'createNewMeetCriteria', this.createNewMeetCriteria );
        this.dispatchEvent(attributeChangeEvent);
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'addExistingMeetCriteria', this.addExistingMeetCriteria );
        this.dispatchEvent(attributeChangeEvent);
        */
    }

    //Approve & Reject Flow Button Click Event
    handleChangeOnApproveRadioButton() {
        this.isApprove = !this.isApprove;
        this.isRejected = !this.isApprove;
        var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isApprove', this.isApprove );
        this.dispatchEvent(attributeChangeEvent);
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'isRejected', this.isRejected );
        this.dispatchEvent(attributeChangeEvent);
    }

    handleChangeOnRejectRadioButton() {
        this.isRejected = !this.isRejected;
        this.isApprove = !this.isRejected;
        var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isRejected', this.isRejected );
        this.dispatchEvent(attributeChangeEvent);
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'isApprove', this.isApprove );
        this.dispatchEvent(attributeChangeEvent);
    }

    // Bundle Flow Button Click Event
    handleChangeOnCreateRadioButton() {
        this.isCreate = !this.isCreate;
        this.isAddExisting = !this.isCreate;
        var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isCreate', this.isCreate );
        this.dispatchEvent(attributeChangeEvent);
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'isAddExisting', this.isAddExisting );
        this.dispatchEvent(attributeChangeEvent);
    }

    handleChangeOnAddExistingRadioButton() {
        this.isAddExisting = !this.isAddExisting;
        this.isCreate = !this.isAddExisting;
        var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isCreate', this.isCreate );
        this.dispatchEvent(attributeChangeEvent);
        attributeChangeEvent = new FlowAttributeChangeEvent ( 'isAddExisting', this.isAddExisting );
        this.dispatchEvent(attributeChangeEvent);
    }

    handleClick(){
        if(this.isApprove == true || this.isRejected == true){
            var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isApproveRejectOutcome', true );
            this.dispatchEvent(attributeChangeEvent);

            if(this.amountOfSelectedRecords >= 1) {
                var attributeChangeEvent1 = new FlowAttributeChangeEvent ( 'approvalAmountOfSelectedRecords', 1);
                this.dispatchEvent(attributeChangeEvent1);
                this.trackSpinner = true;

                const orderData = {
                     setOrderId: this.selectedTableRecords,
                     decision : this.isApprove
                };
              
                getsignedEncryption({
                token: btoa(JSON.stringify(orderData))
                }).then((result)=>{
                    approveRejectOrders({ token : result})
                    .then(result => {
                        //window.history.back();
                        this.redirectToListView();
                    })
                    .catch(error => {
                        this.error = error;
                        this.redirectToListView();
                    });
                })
                .catch(error => {
                        this.error = error;
                        this.redirectToListView();
                });
                
            } else {
                var attributeChangeEvent = new FlowAttributeChangeEvent ( 'approvalAmountOfSelectedRecords', 0 );
                this.dispatchEvent(attributeChangeEvent);
                const navigateNextEvent = new FlowNavigationNextEvent();
                this.dispatchEvent(navigateNextEvent);
                
            }
        }else{
            var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isApproveRejectOutcome', false );
            this.dispatchEvent(attributeChangeEvent);
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
        
    }

    //Bundle Flow Next & Cancel Button Events
    handleClickBundleNext() {
        if (this.isCreate || this.isAddExisting) {
            let creditOrderNumber = '';
            if(this.allSelectedRecords != ''){
                creditOrderNumber = this.allSelectedRecords[0].masterNumber ;
                //console.log('***this.allSelectedRecords[0].masterOrder***'+this.allSelectedRecords[0].masterNumber);
                var attributeChangeEvent = new FlowAttributeChangeEvent ( 'masterOrderNumber', this.allSelectedRecords[0].masterNumber );
                this.dispatchEvent(attributeChangeEvent);
            }

            for(let i =0 ; i < this.allSelectedRecords.length ; i++) {
                if(creditOrderNumber != this.allSelectedRecords[i].masterNumber){
                    //console.log('**Current**'+this.allSelectedRecords[i].masterNumber);
                    var attributeChangeEvent = new FlowAttributeChangeEvent ( 'isSameMasterOrder', true );
                    this.dispatchEvent(attributeChangeEvent);
                    break;
                }
                creditOrderNumber = this.allSelectedRecords[i].masterNumber;
            }
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    handleClickBundleCancel() {
        if (!this.showCancelButton) {
            var attributeChangeEvent = new FlowAttributeChangeEvent ('isCancelOutcome', true);
            this.dispatchEvent(attributeChangeEvent);
            const navigateToList = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateToList);
        } else {
            var attributeChangeEvent = new FlowAttributeChangeEvent ('isCancelOutcome', true);
            this.dispatchEvent(attributeChangeEvent);

            const navigateToList = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateToList);
        }
        
    }

    redirectToListView() {
        this.trackSpinner = false;
        if(this.amountOfSelectedRecords > 0 && this.isApprove !== null && this.isApprove !== undefined && this.isRejected !== null && this.isRejected !== undefined) {
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    get theresNoParent() {
        return ((this.parentLookupIBundle === null || this.parentLookupIBundle === undefined) && (this.isAddExisting));
    }

//Table Page Functions
    paginationStart(){
        if(this.resultsData){
            this.data=this.resultsData;
            this.allData=this.resultsData;
            this.setPages(this.data);
            this.trackSpin = this.loadSpinners;

            if (this.resultsData.length == 0) {
                this.emptymessage = true;
            }else{
                this.emptymessage = false;
            }
            this.pagesList;
            }
    }

    setPages = (testdata) => {
        let numberOfPages = Math.ceil(testdata.length / this.perpage);
        if(numberOfPages > 0)
            this.showPageArrows = true;
        else
            this.showPageArrows = false;
        
        for (let index = 1; index <= numberOfPages; index++) {
            this.pages.push(index);
        }
    }

    pageData = () => {
        let page = this.page;
        let perpage = this.perpage;
        let startIndex = (page * perpage) - perpage;
        let endIndex = (page * perpage);
        return this.data.slice(startIndex, endIndex);
    }

    get currentPageData() {
        return this.pageData();
    }

    get pagesList() {
        let mid = Math.floor(this.set_size / 2) + 1;
        if (this.page > mid) {
            this.totalpages=this.pages.slice(this.page - mid, this.page + mid - 1);
            return this.pages.slice(this.page - mid, this.page + mid - 1);
        }
        this.totalpages = this.pages.slice(0, this.set_size);
        return this.totalpages;
    }

    get hasPrev() {
        return this.page > 1;
    }

    get hasNext() {
        return this.page < this.pages.length
    }

    onNext = () => {
        ++this.page;
        this.pagesList;
        this.template.querySelector('[data-id="datarow"]').selectedRows = this.selection;
    }

    onPrev = () => {
        --this.page;
        this.pagesList;
         this.template.querySelector('[data-id="datarow"]').selectedRows = this.selection;
    }

	onPageClick = (e) => {
        this.page = parseInt(e.target.dataset.id, 10);
        this.template.querySelector('[data-id="datarow"]').selectedRows = this.selection;
    }

    //Table Page Update Functions
    filterRecords(startingIndex) {
        if (this.filteredRecords && this.filteredRecords.length > 0) {
            this.data=this.filteredRecords;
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
            this.data=[];
        }
    }

    updatePageSize(event) {
        this.pages = [];
        this.page = 1;
        this.perpage = event.target.value;
        this.set_size = event.target.value;
        this.setPages(this.data); 
        this.pagesList;
    }

    get options() {
        return [
            { label: '10', value: '10' },
            { label: '25', value: '25' },
            { label: '50', value: '50' },
            { label: '100', value: '100' },
        ];
    }

    //Handle Sort
    handleSortdata(event) {
        // field name
        this.sortBy = event.detail.fieldName;
        // sort direction
        this.sortDirection = event.detail.sortDirection;
        if (this.sortBy === 'masterNumber' || this.sortBy === 'programNumber' || this.sortBy === 'orderAmount' || this.sortBy === 'certificateTotal') {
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
        if (fieldname === 'orderAmount') {
            parseNumberData.sort((x, y) => {
                x = numberPrimer(x['numericOrderAmount']) ? numberPrimer(x['numericOrderAmount']) : ''; // handling null values
                y = numberPrimer(y['numericOrderAmount']) ? numberPrimer(y['numericOrderAmount']) : '';
                // sorting values based on direction
                return isReverse * ((x > y) - (y > x));
            });
            this.data = parseNumberData;
        } else if (fieldname === 'certificateTotal') {
            parseNumberData.sort((x, y) => {
                x = numberPrimer(x['numericCertTotal']) ? numberPrimer(x['numericCertTotal']) : ''; // handling null values
                y = numberPrimer(y['numericCertTotal']) ? numberPrimer(y['numericCertTotal']) : '';
                // sorting values based on direction
                return isReverse * ((x > y) - (y > x));
            });
            this.data = parseNumberData;   
        } else {
            parseNumberData.sort((x, y) => {
                x = numberPrimer(x[fieldname]) ? numberPrimer(x[fieldname]) : ''; // handling null values
                y = numberPrimer(y[fieldname]) ? numberPrimer(y[fieldname]) : '';
                // sorting values based on direction
                return isReverse * ((x > y) - (y > x));
            });
            this.data = parseNumberData;  
        }
    }

    sortData(fieldname, direction) {
        // serialize the data before calling sort function
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            if (fieldname === 'orderUrl') {
                return typeof a['orderName'] == 'string' ? a['orderName'].toLowerCase() : a['orderName'];
            } else {
                return typeof a[fieldname] == 'string' ? a[fieldname].toLowerCase() : a[fieldname]; 
            }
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

    //Table Function Not In Use
    onClickRowAction(event) {
        const datarec =  event.detail.row; 
        
         if(event.detail.action.name == 'edit'){
             const selectedId = new CustomEvent("selectedrec", {
                 detail: datarec
             });
             // Dispatches the event.
             this.dispatchEvent(selectedId);
         }
 
         if(event.detail.action.name == 'delete'){
             this.deleteDialogModal = true;
             this.selectedRecords.push(event.detail.row.Id);
         }
     }
}