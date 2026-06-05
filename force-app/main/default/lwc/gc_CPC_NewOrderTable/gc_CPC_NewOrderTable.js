//CPC System Import
import {
    LightningElement,
    api,
    track,
    wire
} from 'lwc';
import getOrders from '@salesforce/apex/GC_CPC_NewOrderTableController.getOrders';
import deleteSelectedOrders from '@salesforce/apex/GC_CPC_NewOrderTableController.deleteSelectedOrders';
import isUserFromIntCountry from '@salesforce/apex/GC_CPC_NewOrderTableController.isUserFromIntCountry'
// security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// security vulnerabilities--> end
import {
    loadStyle
} from "lightning/platformResourceLoader";
import noDataAvailable from '@salesforce/label/c.GC_CA_No_Data_Available';
import viewLbl from '@salesforce/label/c.GC_CA_View';
import perPageLbl from '@salesforce/label/c.GC_CA_Per_Page';
import search_label from '@salesforce/label/c.GC_CA_SearchLabel';

import gC_Cpc_Css from "@salesforce/resourceUrl/GC_CPC_CSS";

//import column name labels
import gc_CPC_OrderField_amountIssued from '@salesforce/label/c.gc_CPC_OrderField_amountIssued';
import gc_CPC_OrderField_branch from '@salesforce/label/c.gc_CPC_OrderField_branch';
import gc_CPC_OrderField_city from '@salesforce/label/c.gc_CPC_OrderField_city';
import gc_CPC_OrderField_companyName from '@salesforce/label/c.gc_CPC_OrderField_companyName';
import gc_CPC_OrderField_firstName from '@salesforce/label/c.gc_CPC_OrderField_firstName';
import gc_CPC_OrderField_lastName from '@salesforce/label/c.gc_CPC_OrderField_lastName';
import gc_CPC_OrderField_email from '@salesforce/label/c.gc_CPC_OrderField_email';
import gc_CPC_OrderField_ExpirationDate from '@salesforce/label/c.gc_CPC_OrderField_ExpirationDate';
import gc_CPC_OrderFieldCreate_language from '@salesforce/label/c.gc_CPC_OrderFieldCreate_language';
import gc_CPC_OrderField_country from '@salesforce/label/c.gc_CPC_OrderField_country';
import gc_CPC_OrderFieldCreate_Currency from '@salesforce/label/c.gc_CPC_OrderFieldCreate_Currency'; // Currency Label
import gc_CPC_OrderField_dealerName from '@salesforce/label/c.gc_CPC_OrderField_dealerName';
import gc_CPC_OrderField_dealerCode from '@salesforce/label/c.gc_CPC_OrderField_dealerCode';
import gc_CPC_OrderField_dealerSalesRep from '@salesforce/label/c.gc_CPC_OrderField_dealerSalesRep';
import gc_CPC_Reference_Label_Field from '@salesforce/label/c.gc_CPC_Reference_Label_Field';
import gc_CPC_OrderFieldCreate_phoneNumber2 from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber2';
import gc_CPC_OrderFieldCreate_phoneNumber from '@salesforce/label/c.gc_CPC_OrderFieldCreate_phoneNumber';
import gc_CPC_OrderField_model from '@salesforce/label/c.gc_CPC_OrderField_model';
import gc_CPC_OrderField_serialNumber from '@salesforce/label/c.gc_CPC_OrderField_serialNumber';
import gc_CPC_OrderField_streetAddress from '@salesforce/label/c.gc_CPC_OrderField_streetAddress';
import gc_CPC_OrderField_stateProvince from '@salesforce/label/c.gc_CPC_OrderField_stateProvince';
import gc_CPC_OrderField_zipPostalCode from '@salesforce/label/c.gc_CPC_OrderField_zipPostalCode';
import gc_CPC_DeleteMessage from '@salesforce/label/c.gc_CPC_DeleteMessage';
import gc_CPC_Product_Group from '@salesforce/label/c.gc_CPC_Product_Group';
import gc_CPC_CAT_Responsibility from '@salesforce/label/c.gc_CPC_CAT_Responsibility_c';
import gc_CPC_Dealer_Responsibility from '@salesforce/label/c.gc_CPC_Dealer_Responsibility_c';

// VAN Fields
import Split_Party_1_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_1_Issued_Amts';
import Split_Party_2_Issued_Amts from '@salesforce/label/c.gc_CPC_Split_Party_2_Issued_Amts';
import Dealer_Eligible_Invoice_Date from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Date';
import Dealer_Eligible_Invoice_Number from '@salesforce/label/c.gc_CPC_Dealer_Eligible_Invoice_Number';
import Customer_Number from '@salesforce/label/c.gc_CPC_Customer_Number';
import Account_Rep from '@salesforce/label/c.gc_CPC_Account_Rep';
import Cell_phone from '@salesforce/label/c.gc_CPC_Cell_phone';        
import gc_CPC_OrderFieldBusinessEntity from '@salesforce/label/c.gc_CPC_OrderFieldBusinessEntity';


const actions = [{
        label: 'Edit',
        name: 'edit'
    },
    {
        label: 'Delete',
        name: 'delete'
    }
];

const columnsNA = [{
        type: 'action',
        typeAttributes: {
            rowActions: actions,
            menuAlignment: 'auto'
        }
    },
    {
        label: gc_CPC_OrderField_companyName,
        fieldName: 'companyName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_firstName,
        fieldName: 'firstName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_lastName,
        fieldName: 'lastName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_email,
        fieldName: 'email',
        initialWidth: 250,
        sortable: "true"
    },
    // {
    //     label: gc_CPC_OrderFieldCreate_phoneNumber,
    //     fieldName: 'mobileNumber',
    //     initialWidth: 200,
    //     sortable: "true"
    // },
    {
        label: gc_CPC_OrderField_amountIssued,
        fieldName: 'amountIssued',
        initialWidth: 200,
        sortable: "true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            class: 'slds-text-align_right'
        }
    },
    {
        label : Split_Party_1_Issued_Amts,
        fieldName:'sp1IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label : Split_Party_2_Issued_Amts,
        fieldName:'sp2IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: gc_CPC_OrderField_ExpirationDate,
        fieldName: 'expirationDate',
        initialWidth: 200,
        sortable: "true",
        type: 'date-local'
    }, //fix, create label
    {
        label: gc_CPC_OrderField_dealerName,
        fieldName: 'dealerFormula',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_dealerCode,
        fieldName: 'dealerCode',
        initialWidth: 200,
        sortable: "true"
    },
    // {
    //     label: gc_CPC_OrderField_branch,
    //     fieldName: 'branch',
    //     initialWidth: 200,
    //     sortable: "true"
    // },
    // {
    //     label: gc_CPC_OrderField_dealerSalesRep,
    //     fieldName: 'dealerSalesRep',
    //     initialWidth: 200,
    //     sortable: "true"
    // },
    {
        label: gc_CPC_Reference_Label_Field,
        fieldName: 'reference',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Account_Rep,
        fieldName:'dealerSalesRep',
        initialWidth:200,
        sortable:"true"
    },
    {
        label: gc_CPC_OrderField_model,
        fieldName: 'model',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_serialNumber,
        fieldName: 'serialNumber',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_Product_Group,
        fieldName: 'productGroup',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Cell_phone,
        fieldName:'cellPhone',
        initialWidth:200,
        sortable:"true"
    },
    {
        label: gc_CPC_OrderFieldCreate_phoneNumber2,
        fieldName: 'PhoneNumber2',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_streetAddress,
        fieldName: 'streetAddress',
        initialWidth: 200
    },
    {
        label: gc_CPC_OrderField_city,
        fieldName: 'city',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_stateProvince,
        fieldName: 'stateProvince',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_zipPostalCode,
        fieldName: 'zipPostalCode',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_country,
        fieldName: 'country',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderFieldCreate_Currency,
        fieldName: 'currency',
        initialWidth: 200,
        sortable: "true"
    }, //currency label
    {
        label: gc_CPC_OrderFieldCreate_language,
        fieldName: 'language',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Dealer_Eligible_Invoice_Date,
        fieldName:'invoiceDate',
        initialWidth:200,
        sortable:"true",
        type: 'date-local'
        
    },
    {
        label : Dealer_Eligible_Invoice_Number,
        fieldName:'invoiceNumber',
        initialWidth:200,
        sortable:"true"
    },
    {
        label : Customer_Number,
        fieldName:'ccid',
        initialWidth:200,
        sortable:"true"
    }
];

const columnsIntl = [{
    type: 'action',
    typeAttributes: {
        rowActions: actions,
        menuAlignment: 'auto'
        }
    },
    {
        label: gc_CPC_OrderField_companyName,
        fieldName: 'companyName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_firstName,
        fieldName: 'firstName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_lastName,
        fieldName: 'lastName',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_email,
        fieldName: 'email',
        initialWidth: 250,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_amountIssued,
        fieldName: 'amountIssued',
        initialWidth: 200,
        sortable: "true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            class: 'slds-text-align_right'
        }
    },
    {
        label : Split_Party_1_Issued_Amts,
        fieldName:'sp1IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label : Split_Party_2_Issued_Amts,
        fieldName:'sp2IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: gc_CPC_OrderField_ExpirationDate,
        fieldName: 'expirationDate',
        initialWidth: 200,
        sortable: "true",
        type: 'date-local'
    }, //fix, create label
    {
        label: gc_CPC_OrderField_dealerName,
        fieldName: 'dealerFormula',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_dealerCode,
        fieldName: 'dealerCode',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_Reference_Label_Field,
        fieldName: 'reference',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Account_Rep,
        fieldName:'dealerSalesRep',
        initialWidth:200,
        sortable:"true"
    },
    {
        label: gc_CPC_OrderField_model,
        fieldName: 'model',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_serialNumber,
        fieldName: 'serialNumber',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_Product_Group,
        fieldName: 'productGroup',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Cell_phone,
        fieldName:'cellPhone',
        initialWidth:200,
        sortable:"true"
    },
    {
        label: gc_CPC_OrderFieldCreate_phoneNumber2,
        fieldName: 'PhoneNumber2',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_streetAddress,
        fieldName: 'streetAddress',
        initialWidth: 200
    },
    {
        label: gc_CPC_OrderField_city,
        fieldName: 'city',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_stateProvince,
        fieldName: 'stateProvince',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_zipPostalCode,
        fieldName: 'zipPostalCode',
        initialWidth: 150,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderField_country,
        fieldName: 'country',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label: gc_CPC_OrderFieldCreate_Currency,
        fieldName: 'currency',
        initialWidth: 200,
        sortable: "true"
    }, //currency label
    {
        label: gc_CPC_OrderFieldCreate_language,
        fieldName: 'language',
        initialWidth: 200,
        sortable: "true"
    },
    {
        label : Dealer_Eligible_Invoice_Date,
        fieldName:'invoiceDate',
        initialWidth:200,
        sortable:"true",
        type: 'date-local'
    },
    {
        label : Dealer_Eligible_Invoice_Number,
        fieldName:'invoiceNumber',
        initialWidth:200,
        sortable:"true"
    },
    {
        label : Customer_Number,
        fieldName:'ccid',
        initialWidth:200,
        sortable:"true"
    },
    {
        label : gc_CPC_OrderFieldBusinessEntity,
        fieldName:'businessEntity',
        initialWidth:200,
        sortable:"true"
    }
];

const splitBillingColumns = [{
    type: 'action',
    typeAttributes: {
        rowActions: actions,
        menuAlignment: 'auto'
    }
},
{
    label: gc_CPC_OrderField_companyName,
    fieldName: 'companyName',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_firstName,
    fieldName: 'firstName',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_lastName,
    fieldName: 'lastName',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_email,
    fieldName: 'email',
    initialWidth: 250,
    sortable: "true"
},
// {
//     label: gc_CPC_OrderFieldCreate_phoneNumber,
//     fieldName: 'mobileNumber',
//     initialWidth: 200,
//     sortable: "true"
// },
{
    label: gc_CPC_CAT_Responsibility,
    fieldName: 'catResponsibility',
    initialWidth: 200,
    sortable: "true",
    type: 'currency',
    typeAttributes: {
        
        currencyCode: {
            fieldName: "currency"
        },
        currencyDisplayAs: "code",
        style: "currency"
    },
    cellAttributes: {
        class: 'slds-text-align_right'
    }
},
{
    label: gc_CPC_Dealer_Responsibility,
    fieldName: 'dealerResponsibility',
    initialWidth: 200,
    sortable: "true",
    type: 'currency',
    typeAttributes: {
        
        currencyCode: {
            fieldName: "currency"
        },
        currencyDisplayAs: "code",
        style: "currency"
    },
    cellAttributes: {
        class: 'slds-text-align_right'
    }
},
{
    label: gc_CPC_OrderField_amountIssued,
    fieldName: 'amountIssued',
    initialWidth: 200,
    sortable: "true",
    type: 'currency',
    typeAttributes: {
        
        currencyCode: {
            fieldName: "currency"
        },
        currencyDisplayAs: "code",
        style: "currency"
    },
    cellAttributes: {
        class: 'slds-text-align_right'
    }
},
{
        label : Split_Party_1_Issued_Amts,
        fieldName:'sp1IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label : Split_Party_2_Issued_Amts,
        fieldName:'sp2IssuedAmt',
        initialWidth:200,
        sortable:"true",
        type: 'currency',
        typeAttributes: {
            
            currencyCode: {
                fieldName: "currency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
{
    label: gc_CPC_OrderField_ExpirationDate,
    fieldName: 'expirationDate',
    initialWidth: 200,
    sortable: "true",
    type: 'date-local'
}, //fix, create label
{
    label: gc_CPC_OrderField_dealerName,
    fieldName: 'dealerFormula',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_dealerCode,
    fieldName: 'dealerCode',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_Reference_Label_Field,
    fieldName: 'reference',
    initialWidth: 200,
    sortable: "true"
},
// {
//     label: gc_CPC_OrderField_branch,
//     fieldName: 'branch',
//     initialWidth: 200,
//     sortable: "true"
// },
// {
//     label: gc_CPC_OrderField_dealerSalesRep,
//     fieldName: 'dealerSalesRep',
//     initialWidth: 200,
//     sortable: "true"
// },
{
        label : Account_Rep,
        fieldName:'dealerSalesRep',
        initialWidth:200,
        sortable:"true"
    },
{
    label: gc_CPC_OrderField_model,
    fieldName: 'model',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_serialNumber,
    fieldName: 'serialNumber',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_Product_Group,
    fieldName: 'productGroup',
    initialWidth: 200,
    sortable: "true"
},

    {
        label : Cell_phone,
        fieldName:'cellPhone',
        initialWidth:200,
        sortable:"true"
    },
{
    label: gc_CPC_OrderFieldCreate_phoneNumber2,
    fieldName: 'PhoneNumber2',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_streetAddress,
    fieldName: 'streetAddress',
    initialWidth: 200
},
{
    label: gc_CPC_OrderField_city,
    fieldName: 'city',
    initialWidth: 150,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_stateProvince,
    fieldName: 'stateProvince',
    initialWidth: 150,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_zipPostalCode,
    fieldName: 'zipPostalCode',
    initialWidth: 150,
    sortable: "true"
},
{
    label: gc_CPC_OrderField_country,
    fieldName: 'country',
    initialWidth: 200,
    sortable: "true"
},
{
    label: gc_CPC_OrderFieldCreate_Currency,
    fieldName: 'currency',
    initialWidth: 200,
    sortable: "true"
}, //currency label
{
    label: gc_CPC_OrderFieldCreate_language,
    fieldName: 'language',
    initialWidth: 200,
    sortable: "true"
},
    {
        label : Dealer_Eligible_Invoice_Date,
        fieldName:'invoiceDate',
        initialWidth:200,
        sortable:"true",
        type: 'date-local'
    },
    {
        label : Dealer_Eligible_Invoice_Number,
        fieldName:'invoiceNumber',
        initialWidth:200,
        sortable:"true"
    },
    {
        label : Customer_Number,
        fieldName:'ccid',
        initialWidth:200,
        sortable:"true"
    }
];

export default class Gc_CPC_NewOrderTable extends LightningElement {
    label = {
        viewLbl,
        perPageLbl,
        noDataAvailable,
        gc_CPC_DeleteMessage
    };

    @track columnListNA = columnsNA;
    @track columnListIntl = columnsIntl;
    @track splitColumnList = splitBillingColumns;
    //@track initialData;
    initialData = [];
    @track trackSpinner = false;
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

    selection = [];

    isPageSizeVisible = true;
    isBigHeaderRequired = true;
    isSearch = true;
    hideCheckboxColumn = false;
    selectedRowsInTable;

    @api isSplitBillingTable = false;
    @track loadIntPage = false;


    connectedCallback() {
        loadStyle(this, gC_Cpc_Css);
        this.programID
        this.getResults(this.programID);

        isUserFromIntCountry().then((res)=>{
            this.loadIntPage = res;
        }).catch(()=>{

        })
    }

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

    getResults() {
        this.initialData = [];
        this.trackSpinner = true;
        const program ={
            program: this.programID
        };
        getsignedEncryption({
          token: btoa(JSON.stringify(program))
        }).then((result)=>{
            getOrders({
                token : result
            })
            .then(orddata => {
                let finalData = [];
                for (var i = 0; i < orddata.length; i++) {
                    let record = {
                        Id: this.getValue(orddata[i].Id),
                        mobileNumberEditCode: this.getValue(orddata[i].mobileNumberEditCode),
                        mobileNumberEditPhone: this.getValue(orddata[i].mobileNumberEditPhone),
                        companyName: this.getValue(orddata[i].Company_Name),
                        firstName: this.getValue(orddata[i].First_Name),
                        lastName: this.getValue(orddata[i].Last_Name),
                        email: this.getValue(orddata[i].Email),
                        mobileNumber: this.getValue(orddata[i].Phone_Number),
                        amountIssued: this.getValue(orddata[i].Amount_Issued),
                        catResponsibility: this.getValue(orddata[i].catRespons),
                        dealerResponsibility: this.getValue(orddata[i].dealerRespons),
                        expirationDate: this.getValue(orddata[i].Expiration_Date),
                        dealerName: this.getValue(orddata[i].Dealer),
                        dealerCode: this.getValue(orddata[i].Dealer_Code),
                        // branch: this.getValue(orddata[i].Branch),
                        dealerSalesRep: this.getValue(orddata[i].Dealer_Sales_Rep),
                        model: this.getValue(orddata[i].Model),
                        serialNumber: this.getValue(orddata[i].Serial_Number),
                        productGroup: this.getValue(orddata[i].Product_Group),
                        reference: this.getValue(orddata[i].Reference),
                        PhoneNumber2: this.getValue(orddata[i].PhoneNumber2),
                        streetAddress: this.getValue(orddata[i].Street_Address),
                        city: this.getValue(orddata[i].City),
                        stateProvince: this.getValue(orddata[i].State_Province),
                        zipPostalCode: this.getValue(orddata[i].Zip_Postal_Code),
                        country: this.getValue(orddata[i].Country),
                        currency: this.getValue(orddata[i].CurrencyIsoCode),
                        language: this.getValue(orddata[i].Primary_Language),
                        dealerId: this.getValue(orddata[i].DealerId),
                        //currencyMap : this.getValue(orddata[i].CurrencyOverride),
                        dealerFormula: this.getValue(orddata[i].DealerForm),
                        dealerFormulaId: this.getValue(orddata[i].DealerFormID),
                        
                        sp1IssuedAmt:this.getValue(orddata[i].sp1IssuedAmt),
                        sp2IssuedAmt:this.getValue(orddata[i].sp2IssuedAmt),
                        invoiceDate:this.getValue(orddata[i].dealerInvoiceDate),
                        invoiceNumber:this.getValue(orddata[i].dealerInvoiceNumber),
                        ccid:this.getValue(orddata[i].ccid),
                        cellPhone :this.getValue(orddata[i].cellPhone),
                    };
                    if(this.loadIntPage){
                        record.businessEntity = this.getValue(orddata[i].businessEntity);
                    }
                    finalData.push(record);
                }

                this.initialData = [...finalData];
                //this.initialData = finalData;
                this.paginationStart();
                this.trackSpinner = false;
            })
            .catch(error => {
                this.errors = error;
                this.trackSpinner = false;
            });

        })
        .catch(error => {
                this.errors = error;
                this.trackSpinner = false;
        });
        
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
            //this.columnsNA = this.columnList;
            
            if(!this.loadIntPage){
                this.columnsNA = this.columnListNA;
            }
            else{
                this.columnsIntl = this.columnListIntl;
            }
            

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
            {
                label: '250',
                value: '250'
            },
            {
                label: '500',
                value: '500'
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

    deleteSelected(event) {
        const selectedRows = event.detail.selectedRows;

        this.recordsCount = event.detail.selectedRows.length;
        this.selectedRecords = new Array();
        for (let i = 0; i < selectedRows.length; i++) {
            this.selectedRecords.push(selectedRows[i].Id);
        }

        try {
            if (this.recordsCount !== 0) {
                this.disableDeleteButton = false;
            } else {
                this.disableDeleteButton = true;
            }
        } catch (e) {
        }
    }

    showDeleteModal() {
        if (this.selectedRecords) {
            this.deleteDialogModal = true;
        }
    }

    closeDeleteModal() {
        this.deleteDialogModal = false;
    }

    deleteRecords() {
        if (this.selectedRecords) {
            const orderList ={
                orderList: this.selectedRecords,
            };
            getsignedEncryption({
                token: btoa(JSON.stringify(orderList))
            }).then((result)=>{
                deleteSelectedOrders({
                    token: result
                }).then(result => {
                    this.template.querySelector('lightning-datatable').selectedRows = [];
                    this.recordsCount = 0;
                    //Call cloned changeProgram function
                    this.changeProgramOnDelete(this.programID);
                }).catch(error => {
                })
            }).catch(error =>{

            });

            
        }
        this.deleteDialogModal = false;
        this.disableDeleteButton = true;

    }

    @api changeProgram(newID, isSplit) {
        this.orddata = [];
        this.data = [];
        this.initialData = [];
        this.emptymessage = false;
        this.trackSpin = false;
        this.pages = [];
        this.programID = newID;
        this.isSplitBillingTable = isSplit;
        this.page = 1;
        this.sortBy = "";
        this.getResults(this.programID);
        this.disableDeleteButton = true;
        return true;
    }

    changeProgramOnDelete(newID) {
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
        this.selectedRecords = [];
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
        if (this.sortBy === 'amountIssued' || this.sortBy === 'certificateTotal') {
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
}