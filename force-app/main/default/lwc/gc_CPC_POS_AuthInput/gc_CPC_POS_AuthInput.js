/*
 * Author: Niraj Baghele (Perficient)
 * 10/23/2023
 * Description : This component in use for Auth/Sale Input fields
 */

import { LightningElement, api, track, wire } from 'lwc';
import getInvoiceTypePicklistValues from '@salesforce/apex/GC_CPC_POS_AuthInputController.getPicklistValues';
import POS_InvoiceNumber from "@salesforce/label/c.CPC_POS_InvoiceNumber";
import POS_InvoiceType from "@salesforce/label/c.CPC_POS_InvoiceType";
import POS_CustomerNumber from "@salesforce/label/c.CPC_POS_CustomerNumber";
import POS_OrderNumber from "@salesforce/label/c.CPC_POS_OrderNumber";
/* START: Added under 31801 */
import POS_SpendAmount from "@salesforce/label/c.CPC_POS_SpendAmountMXN";
import POS_SpendAmountConv from "@salesforce/label/c.CPC_POS_SpendAmountUSD";
import POS_InvoiceTotalUSD from "@salesforce/label/c.CPC_POS_InvoiceTotalUSD";
import POS_AddPromo from "@salesforce/label/c.CPC_POS_AddPromo";
import POS_Edit from "@salesforce/label/c.CPC_POS_Edit";
import POS_AddOrder from "@salesforce/label/c.CPC_POS_AddOrder";
import POS_Auth from "@salesforce/label/c.CPC_POS_Auth";
import POS_Sale from "@salesforce/label/c.CPC_POS_Sale";
import POS_SpendAmountErrorMsg from "@salesforce/label/c.CPC_POS_SpendAmountErrorMsg";
import POS_InvoiceNumberErrorMsg from "@salesforce/label/c.CPC_POS_InvoiceNumberErrorMsg";
import POS_InvoiceTypeErrorMsg from "@salesforce/label/c.CPC_POS_InvoiceTypeErrorMsg";
import POS_DealerCustomerNumberErrorMsg from "@salesforce/label/c.CPC_POS_DealerCustomerNumberErrorMsg";
/* END: Added under 31801 */
/* START: Added under 34847 */
import POS_NewTransactionsSuccessMsg from "@salesforce/label/c.POS_New_Transactions_Success_Msg";
import POS_NewTransactionsFailedMsg from "@salesforce/label/c.POS_New_Transactions_Failed_Msg";
/* END: Added under 34847 */
/* START: Added under 32256 */
import getCurrencyCode from '@salesforce/apex/GC_CPC_POS_AuthInputController.getCurrencyCode';
import POS_Delete from "@salesforce/label/c.CPC_POS_Delete";
import Id from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
import UserNameFIELD from '@salesforce/schema/User.Name';
import UserCountryFIELD from '@salesforce/schema/User.Country__c';
/* END: Added under 32256 */
import Default_Dealer from "@salesforce/label/c.GC_POS_SelectDefaultDealer";

/* START: Added under 31132 */
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createOrderAndTransaction from '@salesforce/apex/GC_CPC_POS_AuthInputController.createOrderAndTransaction';
import createSDSTrxTokenization from '@salesforce/apex/GC_CPC_POS_AuthInputController.createSDSTrxTokenization'; //US 43294

/* END: Added under 31132 */
/* START: Added under 33641 */
import POS_Remove from "@salesforce/label/c.GC_POS_Remove";
import POS_OfferSelected from "@salesforce/label/c.GC_POS_OfferSelected";
/* END: Added under 33641 */
/* START: Added for under 31783 */
import POS_RECEIPT_SENT from "@salesforce/label/c.GC_POS_ReceiptSent";
import POS_RECEIPT_FAILED_TO_SEND from "@salesforce/label/c.GC_POS_ReceiptFailedtoSend";
/* END: Added for under 31783 */
import POS_ErrorInProcessingOrder from "@salesforce/label/c.POS_ErrorInProcessingOrder";   //Added for US 50716
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption"; //US 43294

export default class Gc_CPC_POS_AuthInput extends LightningElement {

    _handler; //_
    @api defaultDealer;
    /* *32526 */
    // Data is being passed from GC_CPC_POS_TransactionTab.html. 
    // These controls the visibility of POS functionalities based on POS Actions assigned for the Selected Dealer in MCF POS UI
    @api showFinancingOffer = false;
    @api showAuth = false;
    @api showSale = false;
    @api disableDelEditBtn;
    @api editFlag = false;
    // Start US 43294
    accountNumSDS = '';
    isSameDaySale = false;
    // Start US 43294

    /* *32526 */
    @track error;
    @track userId = Id;
    @track currentUserName;
    @track currentUserCountry;
    @track countryCodeVal;
    @track countryCodeConvVal;
    @track trackDelBtn;

    @track listOfProcessSale = [];
    @track scrollClass = '';
    @track scrollStyle = '';
    nonEditableValueHide = 'nonEditableValueHide';
    nonEditableValueShow = 'nonEditableValueShow';
    editableFieldHide = 'field-contents validate editableFieldHide';
    editableFieldShow = 'slds-float_right field-contents editableFieldShow';
    editableFieldCombHide = 'field-contents field-combobox editableFieldHide';
    editableFieldCombShow = 'slds-float_right field-contents field-combobox editableFieldShow';
    disableBtn = true;
    editFlag = true;
    showDelete = true;
    checkValue = 'required';

    invoiceTypeOptions = [];

    @api setDisableBtn(flag) {
        this.disableBtn = flag;
    }

    /* START: Added under 31132 */
    @track isSpinner = false;
    accountData = {};

    /* END: Added under 31132 */
    /* START: Added under 33641 */
    isAddOffer = false;
    idActiveCard = '';
    /* END: Added under 33641 */
    /*Start us:31809*/
    @track processModal = false;
    @track mpn = false;
    @track trxdetailid;
    @track transactionsIds;
    @track allSuccess;
    @track declinedvalue = false;
    canceleventValue = false;
    /*end us:31809*/
    //us - 44843 starts
    @track spentamount;
    @track invoicetyp;
    showTrxButton = true;
    //us - 44843 ends
    posNewTransactionView1Enabled = false;//61735
    integrationLogName = '';

    // Labels
    labels = {
        POS_InvoiceNumber,
        POS_InvoiceType,
        POS_CustomerNumber,
        POS_OrderNumber,
        /* START: Added under 31801 */
        POS_SpendAmount,
        POS_SpendAmountConv,
        POS_AddPromo,
        POS_Edit,
        POS_AddOrder,
        POS_Auth,
        POS_Sale,
        POS_SpendAmountErrorMsg,
        POS_InvoiceNumberErrorMsg,
        POS_InvoiceTypeErrorMsg,
        POS_DealerCustomerNumberErrorMsg,
        /* END: Added under 31801 */
        /* START: Added under 32256 */
        POS_Delete,
        POS_InvoiceTotalUSD,
        /* END: Added under 32256 */
        /* START: Added under 34847 */
        POS_NewTransactionsSuccessMsg,
        POS_NewTransactionsFailedMsg,
        /* END: Added under 34847 */
        Default_Dealer,
        /* START: Added under 33641 */
        POS_Remove,
        POS_OfferSelected,
        /* END: Added under 33641 */
        /* STRAT: Added for 31783 */
        POS_RECEIPT_SENT,
        POS_RECEIPT_FAILED_TO_SEND,
        /* END: Added for 31783 */
        POS_ErrorInProcessingOrder   //US 50716
    };
    /* START: Added under 32256 */
    @wire(getRecord, { recordId: Id, fields: [UserNameFIELD, UserCountryFIELD] })
    currentUserInfo({ error, data }) {
        if (data) {
            this.currentUserName = data.fields.Name.value;
            this.currentUserCountry = data.fields.Country__c.value;
            this.getCurrCode();
        } else if (error) {
            this.error = error;
        }
    }
    /* END: Added under 32256 */
    connectedCallback() {
        document.addEventListener('click', this._handler = this.close.bind(this)); //_
        this.getInvoiceTypePicklistValues();
        this.handleData();
    }

    //_
    disconnectedCallback() {
        document.removeEventListener('click', this._handler);
    }

    /* This is in use to get picklist value from CPC_Dealer_Invoice_Type__c field from CPC_Prepaid_Credit_POS_Order__c object */
    getInvoiceTypePicklistValues() {
        getInvoiceTypePicklistValues({}).then((result) => {
            this.invoiceTypeOptions = result;
        }).catch((error) => {
            //console.log("Error in getInvoiceTypePicklistValues: ", error);
        });
    }

    /* This is in use for assignement */
    handleData() {
        let listOfProcessSale = [];
        this.createOrder(listOfProcessSale);
        this.listOfProcessSale = listOfProcessSale;
    }

    /* This is in use to handle Add New Row */
    addNewOrder(event) {
        this.createOrder(this.listOfProcessSale);
        event.stopPropagation();
        return false;
    }

    editBtnHandler(event) {
        this._accntEditFlag = true;
        this.handleEdit(event);
    }

    @api
    get accntEditFlag() {
        return this._accntEditFlag;
    }

    set accntEditFlag(value) {
        this._accntEditFlag = value;
    }
    _accntEditFlag = false;

    /* This is in use to handle Remove Row */
    removeOrder(event) {
        this.editFlag = false;
        let toBeDeletedOrderIndex = event.target.dataset.id; //event.target.name;
        let listOfProcessSale = this.listOfProcessSale;

        listOfProcessSale.splice(toBeDeletedOrderIndex, 1);

        for (let i = 0; i < listOfProcessSale.length; i++) {
            listOfProcessSale[i] = {
                'index': i,
                'nonEditableValue': this.nonEditableValueShow,
                'editableField': this.editableFieldHide,
                'editableFieldComb': this.editableFieldCombHide,
                'holdSpendAmount': listOfProcessSale[i].holdSpendAmount,
                'holdSpendAmountConv': listOfProcessSale[i].holdSpendAmountConv,
                'holdCustomerNumber': listOfProcessSale[i].holdCustomerNumber,
                'holdWorkOrderNumber': listOfProcessSale[i].holdWorkOrderNumber,
                'holdInvoiceAmount': listOfProcessSale[i].holdInvoiceAmount,
                'holdInvoiceAmountConv': listOfProcessSale[i].holdInvoiceAmountConv,
                'holdInvoiceNumber': listOfProcessSale[i].holdInvoiceNumber,
                'holdInvoiceType': listOfProcessSale[i].holdInvoiceType,

                'SpendAmount': listOfProcessSale[i].holdSpendAmount,
                'SpendAmountConv': listOfProcessSale[i].holdSpendAmountConv,
                'CustomerNumber': listOfProcessSale[i].holdCustomerNumber,
                'WorkOrderNumber': listOfProcessSale[i].holdWorkOrderNumber,
                'InvoiceAmount': listOfProcessSale[i].holdInvoiceAmount,
                'InvoiceAmountConv': listOfProcessSale[i].holdInvoiceAmountConv,
                'InvoiceNumber': listOfProcessSale[i].holdInvoiceNumber,
                'InvoiceType': listOfProcessSale[i].InvoiceType,

                'isReadOnly': true,
                /* START: Added under 33641 */
                'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                'offer': this.listOfProcessSale[i].offer,
                'offerId': this.listOfProcessSale[i].offerId,
                'isOfferSelected': this.listOfProcessSale[i].isOfferSelected,
                /* END: Added under 33641 */
                'tenderCurrency': this.countryCodeVal,
                'tenderForeignCurrency': this.countryCodeConvVal,
                'financingOfferId': this.listOfProcessSale[i].financingOfferId
            }
        }
        this.listOfProcessSale = [];
        this.listOfProcessSale = listOfProcessSale;
        // console.log('listOfProcessSale>>' + JSON.stringify(this.listOfProcessSale));

        if (this.listOfProcessSale.length === 0) {
            this.createOrder(this.listOfProcessSale);
            event.stopPropagation();
            return false;
        }

        this.scrollClass = listOfProcessSale.length < 3 ? '' : 'slds-scrollable_y scrollStyle';
        //this.editFlag = true;
        this.showTrxButton = listOfProcessSale.length < 5 ? true : false;
        this.validateInputs();
    }

    /* This is in use to handle Create Row */
    createOrder(listOfProcessSale) {
        let orderObject = {
            nonEditableValue: this.nonEditableValueShow,
            editableField: this.editableFieldHide,
            editableFieldComb: this.editableFieldCombHide,
            holdSpendAmount: '',
            holdSpendAmountConv: '',
            holdCustomerNumber: '',
            holdWorkOrderNumber: '',
            holdInvoiceAmount: '',
            holdInvoiceAmountConv: '',
            holdInvoiceNumber: '',
            holdInvoiceType: '',
            /* START: Added under 33641 */
            addFinancingOffer: true,
            offer: '',
            offerId: '',
            /* END: Added under 33641 */
            tenderCurrency: this.countryCodeVal,
            tenderForeignCurrency: this.countryCodeConvVal,
            financingOfferId: null
        };


        if (listOfProcessSale.length > 0) {
            orderObject.index = listOfProcessSale.length + 1;

            orderObject.showDelete = true;
            this.disableBtn = true;
        } else {
            orderObject.index = 0;
            orderObject.showDelete = true; //false;

        }

        listOfProcessSale.push(orderObject);
        if (
            listOfProcessSale[0].holdSpendAmount == '' ||
                listOfProcessSale[0].holdInvoiceNumber == '' ||
                listOfProcessSale[0].holdInvoiceType == '' ||
                this.posNewTransactionView1Enabled == true ? listOfProcessSale[0].holdCustomerNumber == '' : false) {
            this.disableBtn = true;
        }
        this.scrollClass = listOfProcessSale.length < 3 ? '' : 'slds-scrollable_y scrollStyle';
        this.showTrxButton = listOfProcessSale.length < 5 ? true : false;
    }

    /* This is in use to handle Input Field Change */
    handleInputChange(event) {
        let index = event.target.dataset.id;
        let fieldName = event.target.name;
        let value = event.target.value;
        let invLabel = event.target.value;
        // console.log('Value>>' + JSON.stringify(value));
        if (fieldName == 'InvoiceType') {
            // value = event.target.options.find(opt => opt.value === event.detail.value).label;
            value = event.target.options.find(opt => opt.value === event.detail.value).value; //US 50716
            invLabel = event.target.options.find(opt => opt.value === event.detail.value).label;  //US 50716
            // console.log('Invoice Value11>>' + JSON.stringify(invLabel));
            // console.log('Invoice Value>>' + JSON.stringify(value));

        }

        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            if (this.listOfProcessSale[i].index === parseInt(index)) {
                this.listOfProcessSale[i][fieldName] = value;
                this.listOfProcessSale[i] = {
                    'index': i,
                    'holdSpendAmount': fieldName == 'SpendAmount' ? value : this.listOfProcessSale[i].holdSpendAmount,
                    'holdSpendAmountConv': fieldName == 'SpendAmountConv' ? value : this.listOfProcessSale[i].holdSpendAmountConv,
                    'holdCustomerNumber': fieldName == 'CustomerNumber' ? value : this.listOfProcessSale[i].holdCustomerNumber,
                    'holdWorkOrderNumber': fieldName == 'WorkOrderNumber' ? value : this.listOfProcessSale[i].holdWorkOrderNumber,
                    'holdInvoiceAmount': fieldName == 'InvoiceAmount' ? value : this.listOfProcessSale[i].holdInvoiceAmount,
                    'holdInvoiceAmountConv': fieldName == 'InvoiceAmountConv' ? value : this.listOfProcessSale[i].holdInvoiceAmountConv,
                    'holdInvoiceNumber': fieldName == 'InvoiceNumber' ? value : this.listOfProcessSale[i].holdInvoiceNumber,
                    'holdInvoiceType': fieldName == 'InvoiceType' ? invLabel : this.listOfProcessSale[i].holdInvoiceType, //US 50716
                    'SpendAmount': fieldName == 'SpendAmount' ? value : this.listOfProcessSale[i].SpendAmount,
                    'SpendAmountConv': fieldName == 'SpendAmountConv' ? value : this.listOfProcessSale[i].SpendAmountConv,
                    'CustomerNumber': fieldName == 'CustomerNumber' ? value : this.listOfProcessSale[i].CustomerNumber,
                    'WorkOrderNumber': fieldName == 'WorkOrderNumber' ? value : this.listOfProcessSale[i].WorkOrderNumber,
                    'InvoiceAmount': fieldName == 'InvoiceAmount' ? value : this.listOfProcessSale[i].InvoiceAmount,
                    'InvoiceAmountConv': fieldName == 'InvoiceAmountConv' ? value : this.listOfProcessSale[i].InvoiceAmountConv,
                    'InvoiceNumber': fieldName == 'InvoiceNumber' ? value : this.listOfProcessSale[i].InvoiceNumber,
                    'InvoiceType': fieldName == 'InvoiceType' ? value : this.listOfProcessSale[i].InvoiceType,
                    'EditableValue': this.nonEditableValueHide,
                    'editableField': this.editableFieldShow,
                    'editableFieldComb': this.editableFieldCombShow,
                    'showDelete': true, //this.listOfProcessSale[i].index === 0 ? false : true
                    /* START: Added under 33641 */
                    'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                    // 'offer' : this.listOfProcessSale[i].offer,
                    // 'offerId' : this.listOfProcessSale[i].offerId,
                    // 'isOfferSelected' : this.listOfProcessSale[i].isOfferSelected,
                    /* END: Added under 33641 */

                    // START : US 66157

                    'offer': '',
                    'offerId': '',
                    'isOfferSelected': false,
                    'financingOfferId': null,

                    // END : US 66157
                    'tenderCurrency': this.countryCodeVal,
                    'tenderForeignCurrency': this.countryCodeConvVal,
                    // 'financingOfferId' : this.listOfProcessSale[i].financingOfferId
                }
            }
            // console.log('  handleInputChange listOfProcessSale' + JSON.stringify(this.listOfProcessSale[0]));
        }
        this.validateInputs();
    }

    /* This will be in use to handle records */
    createRecordPOS() {
        insertRecordsPOS({
            jsonOfListOfProcessSale: JSON.stringify(this.listOfProcessSale)
        })
            .then(data => {
                this.initData();
                let event = new ShowToastEvent({
                    message: "Record successfully created!",
                    variant: "success",
                    duration: 2000
                });
                this.dispatchEvent(event);
            })
            .catch(error => {
                //console.log(error);
            });
    }

    /* This is in use to handle requiered field validation */
    validateInputs() {
        this.isInputValid();
        let checkRequierdField = false;

        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            /* START: Added under 33641 */
            let SpendAmount = this.listOfProcessSale[i].holdSpendAmount;
            let invoiceNumber = this.listOfProcessSale[i].holdInvoiceNumber;
            let invoiceType = this.listOfProcessSale[i].holdInvoiceType;
            let custNumber = this.listOfProcessSale[i].holdCustomerNumber;

            /*Added under 77089*/
            const regex = /^\d+(\.\d{1,2})?$/;

            if (!regex.test(SpendAmount)) {
                this.listOfProcessSale[i].holdSpendAmount = null;
            }
            /*END Added under 77089*/

            if (SpendAmount != '' && invoiceNumber != '' && invoiceType != '') {
                this.listOfProcessSale[i].addFinancingOffer = false;
            } else {
                this.listOfProcessSale[i].addFinancingOffer = true;
            }


            /* END: Added under 33641 */

            if (checkRequierdField == false) {
                checkRequierdField = [
                    this.listOfProcessSale[i].holdSpendAmount,
                    this.listOfProcessSale[i].holdInvoiceNumber,
                    this.listOfProcessSale[i].holdInvoiceType,
                    // this.listOfProcessSale[i].holdCustomerNumber
                    this.posNewTransactionView1Enabled == true ? custNumber != '' : true
                ].some(value => !value);
            } else if (checkRequierdField != false) {
                checkRequierdField = true;
            }
        }

        if (checkRequierdField == false) {
            this.disableBtn = false;
        } else if (checkRequierdField != false) {
            this.disableBtn = true;
        }
    }

    /* This is in use to handle validation */
    isInputValid() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('.validate');
        inputFields.forEach(inputField => {
            if (!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }

    disableEditOnRowRemoval

    /* This is to handle Edit event */
    handleEdit(event) {
        let index = event.target.dataset.id;
        if (this._accntEditFlag === true) {
            for (let i = 0; i < this.listOfProcessSale.length; i++) {
                this.listOfProcessSale[i] = {
                    'index': i,
                    'nonEditableValue': this.listOfProcessSale[i].index === parseInt(index) ? this.nonEditableValueHide : this.nonEditableValueShow,
                    'editableField': this.listOfProcessSale[i].index === parseInt(index) ? this.editableFieldShow : this.editableFieldHide,
                    'editableFieldComb': this.listOfProcessSale[i].index === parseInt(index) ? this.editableFieldCombShow : this.editableFieldCombHide,
                    'holdSpendAmount': this.listOfProcessSale[i].holdSpendAmount,
                    'holdSpendAmountConv': this.listOfProcessSale[i].holdSpendAmountConv,
                    'holdCustomerNumber': this.listOfProcessSale[i].holdCustomerNumber,
                    'holdWorkOrderNumber': this.listOfProcessSale[i].holdWorkOrderNumber,
                    'holdInvoiceAmount': this.listOfProcessSale[i].holdInvoiceAmount,
                    'holdInvoiceAmountConv': this.listOfProcessSale[i].holdInvoiceAmountConv,
                    'holdInvoiceNumber': this.listOfProcessSale[i].holdInvoiceNumber,
                    'holdInvoiceType': this.listOfProcessSale[i].holdInvoiceType,
                    'isReadOnly': this.listOfProcessSale[i].index === parseInt(index) ? false : true,
                    'showDelete': true, //this.listOfProcessSale[i].index === 0 ? false : true,
                    'SpendAmount': this.listOfProcessSale[i].SpendAmount,
                    'SpendAmountConv': this.listOfProcessSale[i].SpendAmountConv,
                    'CustomerNumber': this.listOfProcessSale[i].CustomerNumber,
                    'WorkOrderNumber': this.listOfProcessSale[i].WorkOrderNumber,
                    'InvoiceAmount': this.listOfProcessSale[i].InvoiceAmount,
                    'InvoiceAmountConv': this.listOfProcessSale[i].InvoiceAmountConv,
                    'InvoiceNumber': this.listOfProcessSale[i].InvoiceNumber,
                    'InvoiceType': this.listOfProcessSale[i].InvoiceType,
                    /* START: Added under 33641 */
                    'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                    'offer': this.listOfProcessSale[i].offer,
                    'offerId': this.listOfProcessSale[i].offerId,
                    'isOfferSelected': this.listOfProcessSale[i].isOfferSelected,
                    /* END: Added under 33641 */
                    'tenderCurrency': this.countryCodeVal,
                    'tenderForeignCurrency': this.countryCodeConvVal,
                    'financingOfferId': this.listOfProcessSale[i].financingOfferId
                }
                // console.log('listOfProcessSale' + JSON.stringify(this.listOfProcessSale[0]));
            }
        }
        //this.editFlag = true;
        event.stopPropagation();
        return false;
    }

    /* This is to handle to stop edit cards */
    @api
    handleStopEdit(event) {
        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            this.listOfProcessSale[i] = {
                'showDelete': true,
                'nonEditableValue': this.nonEditableValueShow,
                'editableField': this.editableFieldHide,
                'editableFieldComb': this.editableFieldCombHide
            }
        }
        this.editFlag = false;
    }

    /* This is to handle to add Promo */
    /*handleAddPromo(){
        for(let i = 0; i < this.listOfProcessSale.length; i++) {
            this.listOfProcessSale[i] = {
                'index' : i,
                'nonEditableValue' : this.listOfProcessSale[i].index === parseInt(index) ? this.nonEditableValueHide : this.nonEditableValueShow,
                'editableField' : this.listOfProcessSale[i].index === parseInt(index) ? this.editableFieldShow : this.editableFieldHide,
                'editableFieldComb' : this.listOfProcessSale[i].index === parseInt(index) ? this.editableFieldCombShow : this.editableFieldCombHide,
                'isReadOnly' : this.listOfProcessSale[i].index === parseInt(index) ? false : true,
                'showDelete' : true, //this.listOfProcessSale[i].index === 0 ? false : true
                // START: Added under 33641 //
                'addFinancingOffer' : this.listOfProcessSale[i].addFinancingOffer,
                'offer' : this.listOfProcessSale[i].offer,
                'offerId' : this.listOfProcessSale[i].offerId,
                'isOfferSelected' : this.listOfProcessSale[i].isOfferSelected
                // END: Added under 33641 //
            }
        }
        this.editFlag = false;
    }*/

    /* This is in use to handle outclick event */
    close() {
        this.collapseAll();
    }

    /* This is to handle collapse card from edit mode */
    collapseAll() {
        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            this.listOfProcessSale[i] = {
                'index': i,
                'nonEditableValue': this.nonEditableValueShow,
                'editableField': this.editableFieldHide,
                'editableFieldComb': this.editableFieldCombHide,
                'holdSpendAmount': this.listOfProcessSale[i].holdSpendAmount,
                'holdSpendAmountConv': this.listOfProcessSale[i].holdSpendAmountConv,
                'holdCustomerNumber': this.listOfProcessSale[i].holdCustomerNumber,
                'holdWorkOrderNumber': this.listOfProcessSale[i].holdWorkOrderNumber,
                'holdInvoiceAmount': this.listOfProcessSale[i].holdInvoiceAmount,
                'holdInvoiceAmountConv': this.listOfProcessSale[i].holdInvoiceAmountConv,
                'holdInvoiceNumber': this.listOfProcessSale[i].holdInvoiceNumber,
                'holdInvoiceType': this.listOfProcessSale[i].holdInvoiceType,
                'isReadOnly': true,
                'showDelete': true, //this.listOfProcessSale[i].index === 0 ? false : true,
                'SpendAmount': this.listOfProcessSale[i].SpendAmount,
                'SpendAmountConv': this.listOfProcessSale[i].SpendAmountConv,
                'CustomerNumber': this.listOfProcessSale[i].CustomerNumber,
                'WorkOrderNumber': this.listOfProcessSale[i].WorkOrderNumber,
                'InvoiceAmount': this.listOfProcessSale[i].InvoiceAmount,
                'InvoiceAmountConv': this.listOfProcessSale[i].InvoiceAmountConv,
                'InvoiceNumber': this.listOfProcessSale[i].InvoiceNumber,
                'InvoiceType': this.listOfProcessSale[i].InvoiceType,
                /* START: Added under 33641 */
                'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                'offer': this.listOfProcessSale[i].offer,
                'offerId': this.listOfProcessSale[i].offerId,
                'isOfferSelected': this.listOfProcessSale[i].isOfferSelected,
                /* END: Added under 33641 */
                'tenderCurrency': this.countryCodeVal,
                'tenderForeignCurrency': this.countryCodeConvVal,
                'financingOfferId': this.listOfProcessSale[i].financingOfferId
            }
        }
        this.validateInputs();
    }

    /* START: Added under 32256 */
    getCurrCode() {
        getCurrencyCode({
            countryCode: this.currentUserCountry
        }).then((result) => {
            this.countryCodeVal = result.GP_Currency_Code__c;
            this.countryCodeConvVal = result.CPC_POS_Currency_Code__c;
            this.posNewTransactionView1Enabled = result.CPC_POS_NewTransactionView1__c;//61735
        }).catch((error) => {
            // console.log("Error in Get Currency Code : ", error);
        });
    }
    /* END: Added under 32256 */

    /* START: Added for 31132 */
    @api
    get selectedAccount() {
        return this._selectedAccount;
    }

    set selectedAccount(accountData) {
        this._selectedAccount = accountData;

        if (accountData != null && accountData != undefined) {
            this.accountData = accountData;
            this.accountData = JSON.parse(JSON.stringify(this.accountData)); //31814: Clay Phillips
            //console.log('Account Data' + JSON.stringify(accountData));
            // Remove previously added 4 digit account number. e.g. "Some Account Name (1234)"
            if (this.accountData.AccountName != null && this.accountData.AccountName != undefined) {
                this.accountData.AccountName = this.accountData.AccountName.slice(0, -7);
            }
            if (this.accountData.SubAccountName != null && this.accountData.SubAccountName != undefined) {
                this.accountData.SubAccountName = this.accountData.SubAccountName.slice(0, -7);
            }
            if (this.accountData.CorpAccountName != null && this.accountData.CorpAccountName != undefined) {
                this.accountData.CorpAccountName = this.accountData.CorpAccountName.slice(0, -7);
            }
        } else {
            this.accountData = {}; // reset
        }
    }
    _selectedAccount;

    @api
    resetFields() {
        this.listOfProcessSale = [{
            InvoiceAmountConv: '',
            CustomerNumber: '',
            SpendAmountConv: '',
            WorkOrderNumber: '',
            holdSpendAmountConv: '',
            SpendAmount: '',
            holdSpendAmount: '',
            holdInvoiceType: '',
            InvoiceType: '',
            holdCustomerNumber: ''
        }];
        /*this.listOfProcessSale.forEach(elem => {
            elem.InvoiceAmount = '';
            /*
            elem.InvoiceAmountConv = '';
            elem.CustomerNumber = '';
            elem.SpendAmountConv = '';
            elem.WorkOrderNumber = '';
            elem.holdSpendAmountConv = '';
            elem.SpendAmount = '';
            elem.holdSpendAmount = '';
            elem.holdInvoiceType = '';
            elem.InvoiceType = '';
            
        });*/
    }

    createRecords(approved) {

        if (!this.defaultDealer) {
            const evt = new ShowToastEvent({
                message: this.labels.Default_Dealer,
                variant: 'error'
            });
            this.dispatchEvent(evt);
            return;
        }
        // console.log("[SB] approved?: ", approved);
        if (this.accountData != null && this.accountData != undefined && this.listOfProcessSale.length) {
            const serializedAccountData = JSON.stringify(this.accountData);
            // console.log("[SB] serializedAccountData: ", serializedAccountData);
            const serializedTransactionList = JSON.stringify(this.listOfProcessSale);
            this.isSpinner = true;
            // console.log('serializedAccountData', serializedAccountData);
            // console.log('serializedTransactionList', serializedTransactionList);
            // console.log('approved', approved);
            // console.log('selectedDealer', this.defaultDealer);
            createOrderAndTransaction({
                serializedAccountData: serializedAccountData,
                serializedTransactionList: serializedTransactionList,
                approved: approved,
                selectedDealer: this.defaultDealer
            }).then((result) => {
                // console.log("[SB] success: ", result);
                if (result != null && result != undefined) {
                    let responseObj = result.includes('allSuccess') ? JSON.parse(result) : result;
                    /* Start us:31809*/
                    this.trxdetailid = responseObj.transactionDetailsIds.toString();
                    this.transactionsIds = responseObj.transactionsIds.toString();
                    this.allSuccess = responseObj.allSuccess;
                    this.integrationLogName = JSON.parse(result).integrationLog;
                    // console.log('this.integrationLogName 1>>' + this.integrationLogName);
                    // console.log('responseObj >' + JSON.stringify(responseObj));
                    // console.log('responseObj.allSuccess >' + responseObj.allSuccess);
                    /* end us:31809*/
                    if (responseObj && responseObj.allSuccess && !responseObj.sysErrorRecord) {//AllSuccess (All transactions are success) is True. Show success toast message 
                        /* Start us:43171*/
                        /**  const evt = new ShowToastEvent({
                             message: this.labels.POS_NewTransactionsSuccessMsg, //'Processed an order: ' + result,
                             variant: 'success'
                             // , mode: 'sticky'
                         });
                         this.dispatchEvent(evt);*/
                        /* end us:43171*/
                        /* Start us:31809*/
                        this.processModal = true;
                        this.mpn = true;
                        /* end us:31809*/
                        /* START: Added for 34847 */
                        this.resetRecordData();
                        /* END: Added for 34847 */
                    } else {
                        // console.log(`Response Error ${JSON.stringify(responseObj)}`);
                        const evt = new ShowToastEvent({
                            message: this.labels.POS_NewTransactionsFailedMsg + ' ' + this.integrationLogName, //'Unable to process an order',
                            variant: 'error',
                            mode: 'sticky'
                        });
                        this.dispatchEvent(evt);
                        this.resetRecordData();
                    }

                } else {
                    const evt = new ShowToastEvent({
                        message: this.labels.POS_NewTransactionsFailedMsg + ' ' + this.integrationLogName, //'Unable to process an order',
                        variant: 'error',
                        mode: 'sticky'
                    });
                    this.dispatchEvent(evt);
                    this.resetRecordData();
                }
                this.disableBtn = false;
                this.isSpinner = false;
            }).catch((error) => {
                // console.log("[SB] error in createOrderAndTransaction:", error);
                const evt = new ShowToastEvent({
                    // message: 'Error during processing an order',
                    message: this.labels.POS_ErrorInProcessingOrder,   //Added under US 50716
                    variant: 'error'
                    // , mode: 'sticky'
                });
                this.dispatchEvent(evt);
                this.disableBtn = false;
                this.isSpinner = false;
            });
            //this.isSpinner = false;
        }
    }

    processAuth() {
        this.isSpinner = true;
        this.disableBtn = true;
        if (this.accountData.isSameDaySale != true) { //US 43294
            this.createRecords(false);
        } else {
            this.sameDaySaleRecordCreationToken(false);
        }

    }

    processSale() {
        this.isSpinner = true;
        this.disableBtn = true;
        // this.createRecords(true);
        if (this.accountData.isSameDaySale != true) { // US 43294
            this.createRecords(true);
        } else {
            this.sameDaySaleRecordCreationToken(true);
        }
    }
    /* END: Added for 31132 */

    /* START: Added for 34847 */
    resetRecordData() {
        let accountDetails = {};
        accountDetails.corpAcc = '';
        accountDetails.subAcc = '';
        accountDetails.address = '';
        accountDetails.creditlimit = '';
        accountDetails.creditavail = '';
        /* START: Added for 49538 */
        accountDetails.corpAccNum = '';
        accountDetails.corpAccCurrCode = '';
        accountDetails.isSameDaySale = false;
        /* END: Added for 49538 */
        const newEvt = new CustomEvent('cleardetail', { detail: accountDetails });
        this.dispatchEvent(newEvt);

        this.handleData();
    }
    /* END: Added for 34847 */

    /* START: Added under 33641 */

    /* Description: This is to get ID of active card and call Financing offer Modal */
    financingOffer(event) {
        this.idActiveCard = event.target.dataset.id;
        //us - 44843 starts
        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            if (i == this.idActiveCard) {
                this.spentamount = this.listOfProcessSale[i].holdSpendAmount;
                //  this.invoicetyp=this.listOfProcessSale[i].holdInvoiceType;
                this.invoicetyp = this.listOfProcessSale[i].InvoiceType; //DR US 50716
                //  console.log('holdInvoiceType' + this.listOfProcessSale[i].holdInvoiceType);
                //  console.log('invoicetyp' + this.listOfProcessSale[i].InvoiceType);

            }
        }
        //us- 44843 ends
        this.handleFinancingOffer(event);
        // console.log('F. Offers>>');

        event.stopPropagation();
        return false;
    }

    /* Description: This is to handle Financing Offer Modal (open/close) */
    handleFinancingOffer(event) {

        let closeFlag = event.detail.message;
        if (this.isAddOffer == false) {
            this.isAddOffer = true;
        } else {
            this.isAddOffer = closeFlag;
        }
    }

    /* Description: This is to assign selected offer to specific card */
    handleSetOffers(event) {
        let index = this.idActiveCard;
        let offerName = event.detail.offer;
        let offerId = event.detail.offerId;
        let offerSelected = event.detail.offerSelected;
        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            this.listOfProcessSale[i] = {
                'index': i,
                'nonEditableValue': this.nonEditableValueHide,
                'editableField': this.nonEditableValueHide,
                'editableFieldComb': this.nonEditableValueHide,
                'holdSpendAmount': this.listOfProcessSale[i].holdSpendAmount,
                'holdSpendAmountConv': this.listOfProcessSale[i].holdSpendAmountConv,
                'holdCustomerNumber': this.listOfProcessSale[i].holdCustomerNumber,
                'holdWorkOrderNumber': this.listOfProcessSale[i].holdWorkOrderNumber,
                'holdInvoiceAmount': this.listOfProcessSale[i].holdInvoiceAmount,
                'holdInvoiceAmountConv': this.listOfProcessSale[i].holdInvoiceAmountConv,
                'holdInvoiceNumber': this.listOfProcessSale[i].holdInvoiceNumber,
                'holdInvoiceType': this.listOfProcessSale[i].holdInvoiceType,
                'isReadOnly': this.listOfProcessSale[i].index === parseInt(index) ? false : true,
                'showDelete': true, //this.listOfProcessSale[i].index === 0 ? false : true,
                'SpendAmount': this.listOfProcessSale[i].SpendAmount,
                'SpendAmountConv': this.listOfProcessSale[i].SpendAmountConv,
                'CustomerNumber': this.listOfProcessSale[i].CustomerNumber,
                'WorkOrderNumber': this.listOfProcessSale[i].WorkOrderNumber,
                'InvoiceAmount': this.listOfProcessSale[i].InvoiceAmount,
                'InvoiceAmountConv': this.listOfProcessSale[i].InvoiceAmountConv,
                'InvoiceNumber': this.listOfProcessSale[i].InvoiceNumber,
                'InvoiceType': this.listOfProcessSale[i].InvoiceType,
                /* START: Added under 33641 */
                'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                'offer': this.listOfProcessSale[i].index === parseInt(index) ? offerName : this.listOfProcessSale[i].offer,
                'offerId': this.listOfProcessSale[i].index === parseInt(index) ? offerId : this.listOfProcessSale[i].offerId,
                'isOfferSelected': this.listOfProcessSale[i].index === parseInt(index) ? offerSelected : this.listOfProcessSale[i].isOfferSelected,
                /* END: Added under 33641 */
                'tenderCurrency': this.countryCodeVal,
                'tenderForeignCurrency': this.countryCodeConvVal,
                'financingOfferId': this.listOfProcessSale[i].index === parseInt(index) ? offerId : this.listOfProcessSale[i].financingOfferId
            }
        }
    }

    /* Description: This is to remove selected offer from specific card */
    removeOffer(event) {
        let index = event.target.dataset.id;
        for (let i = 0; i < this.listOfProcessSale.length; i++) {
            this.listOfProcessSale[i] = {
                'index': i,
                'nonEditableValue': this.nonEditableValueHide,
                'editableField': this.nonEditableValueHide,
                'editableFieldComb': this.nonEditableValueHide,
                'holdSpendAmount': this.listOfProcessSale[i].holdSpendAmount,
                'holdSpendAmountConv': this.listOfProcessSale[i].holdSpendAmountConv,
                'holdCustomerNumber': this.listOfProcessSale[i].holdCustomerNumber,
                'holdWorkOrderNumber': this.listOfProcessSale[i].holdWorkOrderNumber,
                'holdInvoiceAmount': this.listOfProcessSale[i].holdInvoiceAmount,
                'holdInvoiceAmountConv': this.listOfProcessSale[i].holdInvoiceAmountConv,
                'holdInvoiceNumber': this.listOfProcessSale[i].holdInvoiceNumber,
                'holdInvoiceType': this.listOfProcessSale[i].holdInvoiceType,
                'isReadOnly': this.listOfProcessSale[i].index === parseInt(index) ? false : true,
                'showDelete': true, //this.listOfProcessSale[i].index === 0 ? false : true,
                'SpendAmount': this.listOfProcessSale[i].SpendAmount,
                'SpendAmountConv': this.listOfProcessSale[i].SpendAmountConv,
                'CustomerNumber': this.listOfProcessSale[i].CustomerNumber,
                'WorkOrderNumber': this.listOfProcessSale[i].WorkOrderNumber,
                'InvoiceAmount': this.listOfProcessSale[i].InvoiceAmount,
                'InvoiceAmountConv': this.listOfProcessSale[i].InvoiceAmountConv,
                'InvoiceNumber': this.listOfProcessSale[i].InvoiceNumber,
                'InvoiceType': this.listOfProcessSale[i].InvoiceType,
                /* START: Added under 33641 */
                'addFinancingOffer': this.listOfProcessSale[i].addFinancingOffer,
                'offer': this.listOfProcessSale[i].index === parseInt(index) ? '' : this.listOfProcessSale[i].offer,
                'offerId': this.listOfProcessSale[i].index === parseInt(index) ? '' : this.listOfProcessSale[i].offerId,
                'isOfferSelected': this.listOfProcessSale[i].index === parseInt(index) ? false : this.listOfProcessSale[i].isOfferSelected,
                /* END: Added under 33641 */
                'tenderCurrency': this.countryCodeVal,
                'tenderForeignCurrency': this.countryCodeConvVal,
                'financingOfferId': this.listOfProcessSale[i].index === parseInt(index) ? null : this.listOfProcessSale[i].financingOfferId
            }
        }

        // event.stopPropagation();
        // return false;
    }
    /* END: Added under 33641 */
    /*Start -us:31809*/
    cancelevent(event) {
        this.canceleventValue = event.detail.value;
        if (this.canceleventValue == true) {
            this.mpn = false;
            this.processModal = false;
        }
        /* START: Addd under 47292*/
        this.resetRecordData();
        /* END: Addd under 47292*/
    }
    /*end -us:31809*/

    /* START: Added for under 31783 */
    /* Handle event to display 'Toast' on condition basis */
    handeEmailStatus(event) {
        this.isEmailSuccess = event.detail.status;
        // console.log('[#] isEmailSuccess >>> ' + this.isEmailSuccess);
        if (this.isEmailSuccess == 'success') {
            this.title = this.labels.POS_RECEIPT_SENT;//'Receipt Sent';
            this.variant = 'success';
            this.showEmailToast();
        } else if (this.isEmailSuccess == 'failed') {
            this.title = this.labels.POS_RECEIPT_FAILED_TO_SEND;//'Receipt Failed to Send';
            this.variant = 'error';
            this.showEmailToast();
        }
    }

    /* This is to handle 'Toast' */
    showEmailToast() {
        const evt = new ShowToastEvent({
            title: this.title,
            variant: this.variant,
            mode: this.mode
        });
        this.dispatchEvent(evt);
    }
    /* END: Added for under 31783 */

    // start US 43294
    @api
    get individualAccDetail() {
        return this._individualAccDetail;
    }

    set individualAccDetail(value) {
        this._individualAccDetail = value;
        this._accntEditFlag = true;
        this.accountNumSDS = value?.individualAccNum;
        this.isSameDaySale = value?.isSameDaySale;
    }
    _individualAccDetail;

    encryptedData;
    sameDaySaleRecordCreationToken(approved) {
        if (!this.defaultDealer) {
            const evt = new ShowToastEvent({
                message: this.labels.Default_Dealer,
                variant: 'error'
            });
            this.dispatchEvent(evt);
            return;
        }

        const SDStransactionData = {
            SDSAccountDetails: this.accountData,
            SDSTransactionList: this.listOfProcessSale,
            SDSapproved: approved,
            SDSselectedDealer: this.defaultDealer
        }

        //   console.log('SDStransactionData' + SDStransactionData);
        //    console.log('SDStransactionData **' + JSON.stringify(SDStransactionData));
        //    const rawData = btoa(JSON.stringify(SDStransactionData));

        const rawData = btoa(encodeURIComponent(JSON.stringify(SDStransactionData)));

        getsignedEncryption({
            token: rawData
        })
            .then((result) => {
                this.encryptedData = result;
                //  console.log('this.encryptedData' + this.encryptedData);
                this.isSpinner = true;
                createSDSTrxTokenization({
                    token: this.encryptedData
                }).then((result) => {
                    this.result = JSON.parse(JSON.stringify(result));
                    // console.log('this.result >> ' + this.result );
                    if (result != null && result != undefined) {
                        let responseObj = result.includes('allSuccess') ? JSON.parse(result) : result;
                        /* Start us:31809*/
                        this.trxdetailid = responseObj.transactionDetailsIds.toString();
                        this.transactionsIds = responseObj.transactionsIds.toString();
                        this.allSuccess = responseObj.allSuccess;
                        this.integrationLogName = JSON.parse(result).integrationLog;
                        // console.log('this.integrationLogName 1>>' + this.integrationLogName);
                        /* end us:31809*/
                        if (responseObj && responseObj.allSuccess && !responseObj.sysErrorRecord) {//AllSuccess (All transactions are success) is True. Show success toast message 
                            this.processModal = true;
                            this.mpn = true;
                            this.resetRecordData();
                        } else {
                            // console.log(`Response Error ${JSON.stringify(responseObj)}`);
                            const evt = new ShowToastEvent({
                                message: this.labels.POS_NewTransactionsFailedMsg + ' ' + this.integrationLogName, //'Unable to process an order',
                                variant: 'error',
                                mode: 'sticky'
                            });
                            this.dispatchEvent(evt);
                            this.resetRecordData();
                        }

                    } else {
                        const evt = new ShowToastEvent({
                            message: this.labels.POS_NewTransactionsFailedMsg + ' ' + this.integrationLogName, //'Unable to process an order',
                            variant: 'error',
                            mode: 'sticky'
                        });
                        this.dispatchEvent(evt);
                        this.resetRecordData();
                    }
                    this.disableBtn = false;
                    this.isSpinner = false;
                }).catch((error) => {
                    // console.log("[SB] error in createOrderAndTransaction:", error);
                    const evt = new ShowToastEvent({
                        // message: 'Error during processing an order',
                        message: this.labels.POS_ErrorInProcessingOrder,
                        variant: 'error'
                    });
                    this.dispatchEvent(evt);
                    this.disableBtn = false;
                    this.isSpinner = false;
                });
            }).catch((error) => {
                //console.log("Error in sameDaySAleRecordCreationToken: ");
            });
    }
    // end US 43294
}