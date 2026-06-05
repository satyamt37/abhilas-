/**
 * @author  CAT FI Perficient
 * @date    01 JULY 2024
 * @area    Customer Portal View
 * @group
 *
 * @description This Component is used for Cat Credits DataTable
 *
 * @log
 * -----------------------------------------------------------------------------
 * Date             Developer                           Description
 * -----------------------------------------------------------------------------
 * 01 JULY 2024     CAT FI Perficient(Sakshi Sayre)     Initial Creation
 */
import { LightningElement, api, track, wire } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c'

import getCatCreditsData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getCatCreditsData";
import getCatCreditDataNA from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getCatCreditDataNA";
import getExportData from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getExportData";
import getExportDataNA from "@salesforce/apex/GC_CP_CatCreditsSummaryController.getExportDataNA";
import active from '@salesforce/label/c.GC_CA_Active';
import inactive from '@salesforce/label/c.GC_CA_Inactive';
import catCredits from '@salesforce/label/c.GC_CP_CatCredits';
import creditNumber  from '@salesforce/label/c.GC_CA_CreditNumber';
import issueDate from '@salesforce/label/c.GC_CA_IssueDate';
import programName from '@salesforce/label/c.GC_RR_ProgramName';
import rewardsAmount from '@salesforce/label/c.GC_RR_AmountIssued';
import balance from '@salesforce/label/c.GC_CA_Balance';
import expirationDate from '@salesforce/label/c.GC_RR_ExpirationDate';
import serialNumber from '@salesforce/label/c.GC_RR_Serial_Number';
import resendLabel  from '@salesforce/label/c.GC_CA_Resend';
import pending_label  from '@salesforce/label/c.GC_CA_PendingLabel';

import catCreditsAccountNumber  from '@salesforce/label/c.GC_CP_catCreditsAccountNumber';
import catCreditsNumber  from '@salesforce/label/c.GC_CP_CatCreditsNumber';
import certificateNumber  from '@salesforce/label/c.GC_RR_CertificateNumber';
import creditAmount  from '@salesforce/label/c.GC_CP_CreditAmount';
import availableBalance  from '@salesforce/label/c.GC_CP_AvailableBalance';
import cp_expirationDate  from '@salesforce/label/c.GC_CP_ExpirationDate';
import transactionDate  from '@salesforce/label/c.GC_CP_TransactionDate';
import dealer  from '@salesforce/label/c.GC_CP_Dealer';
import dealerInvoiceNumber  from '@salesforce/label/c.GC_CP_DealerInvoiceNumber';
import amount  from '@salesforce/label/c.GC_CP_Amount';
import catCreditsInformation  from '@salesforce/label/c.GC_CP_CatCreditsInformation';
import transactionInformation  from '@salesforce/label/c.GC_CP_TransactionInformation';

import countryDetails from "@salesforce/apex/GC_CP_CatCreditsSummaryController.countryDetails";


import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

const smcEnabledColumns = [
    {
        label: creditNumber,
        fieldName: 'CreditNumber',
        sortable: true,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "CreditNumber"
            },
            variant: 'base',
            disabled:false,
            value:'CreditNumberVal',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: issueDate,
        fieldName: "IssueDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: programName,
        fieldName: "ProgramName",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: rewardsAmount,
        fieldName: "Amount",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: balance,
        fieldName: "Balance",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: resendLabel,
        fieldName: "Resend",
        sortable: false,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "Resend"
            },
            variant: 'base',
            disabled:false,
            value:'ResendLink',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: "left"
        }
    }
];

const smcDisabledColumns = [
    {
        label: creditNumber,
        fieldName: 'CreditNumber',
        sortable: true,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "CreditNumber"
            },
            variant: 'base',
            disabled:false,
            value:'CreditNumberVal',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: issueDate,
        fieldName: "IssueDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: programName,
        fieldName: "ProgramName",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: rewardsAmount,
        fieldName: "Amount",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: balance,
        fieldName: "Balance",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    }
];

const smcEnabledcolumnsNA = [
    {
        label: creditNumber,
        fieldName: 'CreditNumber',
        sortable: true,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "CreditNumber"
            },
            variant: 'base',
            disabled:false,
            value:'CreditNumberVal',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: issueDate,
        fieldName: "IssueDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: programName,
        fieldName: "ProgramName",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: rewardsAmount,
        fieldName: "Amount",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: balance,
        fieldName: "Balance",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: serialNumber,
        fieldName: "SerialNumber",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: resendLabel,
        fieldName: "Resend",
        sortable: false,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "Resend"
            },
            variant: 'base',
            disabled:false,
            value:'ResendLink',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: "left"
        }
    }
];

const smcDisabledcolumnsNA = [
    {
        label: creditNumber,
        fieldName: 'CreditNumber',
        sortable: true,
        type: "button",
        wrapText: true,
        typeAttributes: {
            label: {
                fieldName: "CreditNumber"
            },
            variant: 'base',
            disabled:false,
            value:'CreditNumberVal',
            class: 'buttAccNumber',
            disabled: { fieldName: 'IsPending'},
        },
        cellAttributes: {
            alignment: 'left'
        }
    },
    {
        label: issueDate,
        fieldName: "IssueDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: programName,
        fieldName: "ProgramName",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: rewardsAmount,
        fieldName: "Amount",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: balance,
        fieldName: "Balance",
        type: "currency",
        sortable: true,
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        },
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    },
    {
        label: expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        sortable: true,
        wrapText: true,
        typeAttributes: {
            timeZone: "GMT"
        },
        cellAttributes: {
            alignment: "left"
        }
    },
    {
        label: serialNumber,
        fieldName: "SerialNumber",
        type: "text",
        sortable: true,
        cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
        }
    }
];

exportDataColumns = [
    {
        label: catCreditsAccountNumber,
        fieldName: 'CatCreditsAccountNumber',
        typeAttributes: {
            label: {
                fieldName: "CatCreditsAccountNumber"
            }
        }
    },
    {
        label: catCreditsNumber,
        fieldName: 'CatCreditsNumber',
        typeAttributes: {
            label: {
                fieldName: "CatCreditsNumber"
            }
        }
    },
    {
        label: creditAmount,
        fieldName: "CreditAmount",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: availableBalance,
        fieldName: "AvailableBalance",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: cp_expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        typeAttributes: {
            timeZone: "GMT"
        }
    },
    {
        label: transactionDate,
        fieldName: "TransactionDate",
        type: "date",
        typeAttributes: {
            timeZone: "GMT"
        }
    },
    {
        label: dealer,
        fieldName: "Dealer",
        type: "text"
    },
    {
        label: dealerInvoiceNumber,
        fieldName: "DealerInvoiceNumber",
        type: "text"
    },
    {
        label: amount,
        fieldName: "Amount",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    }
];

// Export Columns NA
exportDataColumnsNA = [
    {
        label: catCreditsAccountNumber,
        fieldName: 'CatCreditsAccountNumber',
        typeAttributes: {
            label: {
                fieldName: "CatCreditsAccountNumber"
            }
        }
    },
    {
        label: certificateNumber,
        fieldName: 'CertificateNumber',
        typeAttributes: {
            label: {
                fieldName: "CertificateNumber"
            }
        }
    },
    {
        label: creditAmount,
        fieldName: "CreditAmount",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: availableBalance,
        fieldName: "AvailableBalance",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    },
    {
        label: cp_expirationDate,
        fieldName: "ExpirationDate",
        type: "date",
        typeAttributes: {
            timeZone: "GMT"
        }
    },
    {
        label: transactionDate,
        fieldName: "TransactionDate",
        type: "date",
        typeAttributes: {
            timeZone: "GMT"
        }
    },
    {
        label: dealer,
        fieldName: "Dealer",
        type: "text"
    },
    {
        label: dealerInvoiceNumber,
        fieldName: "DealerInvoiceNumber",
        type: "text"
    },
    {
        label: amount,
        fieldName: "Amount",
        type: "currency",
        typeAttributes: {
            currencyCode: {
                fieldName: "AccountCurrency"
            },
            currencyDisplayAs: "code",
            style: "currency"
        }
    }
];

export default class Gc_CP_PrepaidCatCredits extends LightningElement {    
    @track label={
        active,
        inactive,
        catCredits
    };

    @api userPortalCountry;
    @track DataProcessed = false; // To ensure we only process once
    @api activeLink='active';
    @api loadSpinners=false;
    @api columnsList = smcEnabledColumns;
    @api accountId;
    @api prepaidCatCreditsData = [];
    @api prepaidCatCreditsActiveData = [];
    @api prepaidCatCreditsInactiveData = [];
    @api catCreditsBalance;
    @api currencyIsoCode;  
    @api accNumber;  
    @api isNAPage;
    isSpinner = false;
    isActiveTabVisible = true;
    activeColumns = [];
    inActiveColumns = [];
    @track hrefdata;
    exportFileName;
    modifiedActiveData = [];
    @track isSMCEnabled;
    @track isNAUser = false;
    @track isINTUser = false;

    /*
    @wire(getRecord, {recordId: USER_ID, fields: [USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
        if (data) {
            const countryFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (countryFromApex != null) {
                this.userPortalCountry = countryFromApex;
            }
        }
    }*/

    @api
    reload() {
        if(this.isINTUser){
            this.getCatCreditsDetails();
        } else{
            this.getvirtualAccDetails();
        }
    }

    connectedCallback() {
        if(this.userPortalCountry){
            this.getUserCountryData(this.userPortalCountry);

            if(this.isNAPage){
                this.isNAUser = true;
                this.getvirtualAccDetails();
                this.getTransactionExportDataNA();
            } else{
                this.isINTUser = true;
                this.getCatCreditsDetails();
                this.getTransactionExportData();
            }
        }
       

        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + "/prepaidcredittrans.css");
    }

    get divClass() {
        return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    get divClass1() {
        return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    loadActiveData() {
        this.activeLink = "active";
        this.prepaidCatCreditsData = [];
        this.columnsList = [];
        this.columnsList = this.activeColumns;
        this.prepaidCatCreditsData = this.prepaidCatCreditsActiveData;
        this.isActiveTabVisible = true;
    }

    loadInactiveData() {
        this.activeLink = "InActive";
        this.prepaidCatCreditsData = [];
        this.columnsList = [];
        this.columnsList = this.inActiveColumns;
        this.prepaidCatCreditsData = this.prepaidCatCreditsInactiveData;
        this.isActiveTabVisible = false;
    }

    handleActiveTab(event){
        if (event.keyCode == 13) {
            this.prepaidCatCreditsData=[];
            this.prepaidCatCreditsData=this.prepaidCatCreditsActiveData;
            this.activeLink="active";
            this.isActiveTabVisible=true;
        }
    }

    handleInactiveTab(event){
        if (event.keyCode == 13) {
            this.prepaidCatCreditsData=[];
            this.prepaidCatCreditsData=this.prepaidCatCreditsInactiveData;
            this.activeLink="InActive";
            this.isActiveTabVisible=false;
        }
    }
    
    getCatCreditsDetails(){
        this.activeLink="active";
        this.isSpinner = false;

        getCatCreditsData({
            prepaidAccountID : this.accountId
        }).then((result) => {
            if (result != undefined && result != null) {
                const today = new Date().toISOString().slice(0, 10);

                let modifiedActivePrepaidResp = [];
                let modifiedInActivePrepaidResp = [];

                let activeRecords = result.filter(x => x.CPC_Status__c == 'Active');
                let inActiveRecords = result.filter(x => x.CPC_Status__c != 'Active');
    
                for (let i = 0; i < activeRecords.length; i++) {
                    try{
                        if (activeRecords[i].Name != null && activeRecords[i].Name != undefined && activeRecords[i].Name != "") {
                            activeRecords[i].MaskVANNumber = activeRecords[i].Name.replace(/\d(?=\d{4})/g, "");
                        } else {
                            activeRecords[i].Name = "";
                        }
                        modifiedActivePrepaidResp.push({
                            CreditNumber : (today < activeRecords[i].CPC_Effective_Start_Date__c || activeRecords[i].Name == "") ? pending_label : activeRecords[i].MaskVANNumber,
                            IsPending : (today < activeRecords[i].CPC_Effective_Start_Date__c || activeRecords[i].Name == "") ? true : false,
                            IssueDate : activeRecords[i].CPC_Effective_Start_Date__c,
                            AccountCurrency : activeRecords[i].CurrencyIsoCode,
                            ProgramName : activeRecords[i].CPC_Prepaid_Program__r.Name,
                            Amount : activeRecords[i].CPC_Amount_Issued__c,
                            Balance : activeRecords[i].CPC_Amount_Remaining__c,
                            ExpirationDate : activeRecords[i].CPC_Expiration_Date__c,
                            Resend : resendLabel,
                            Id : activeRecords[i].Id
                        });
                    } catch(error){

                    }
                }
    
                modifiedActivePrepaidResp.sort((x, y) => {
                    x = x.IssueDate ? x.IssueDate : '';
                    y = y.IssueDate ? y.IssueDate : '';
                    return -1 * ((x > y) - (y > x));
                });
    
                for (let i = 0; i < inActiveRecords.length; i++) {
                    try{
                        if (inActiveRecords[i].Name != null && inActiveRecords[i].Name != undefined && inActiveRecords[i].Name != "") {
                            inActiveRecords[i].MaskVANNumber = inActiveRecords[i].Name.replace(/\d(?=\d{4})/g, "");
                        } else {
                            inActiveRecords[i].Name = "";
                        }
                        modifiedInActivePrepaidResp.push({
                            CreditNumber : inActiveRecords[i].MaskVANNumber,
                            IssueDate : inActiveRecords[i].CPC_Effective_Start_Date__c,
                            ProgramName : inActiveRecords[i].CPC_Prepaid_Program__r.Name,
                            Amount : inActiveRecords[i].CPC_Amount_Issued__c,
                            Balance : inActiveRecords[i].CPC_Amount_Remaining__c,
                            ExpirationDate : inActiveRecords[i].CPC_Expiration_Date__c,
                            Resend : resendLabel.toUpperCase(),
                            Id : inActiveRecords[i].Id
                        });
                    } catch(error){

                    }
                }
    
                modifiedInActivePrepaidResp.sort((x, y) => {
                    x = x.IssueDate ? x.IssueDate : '';
                    y = y.IssueDate ? y.IssueDate : '';
                    return -1 * ((x > y) - (y > x));
                });
    
                this.prepaidCatCreditsActiveData = modifiedActivePrepaidResp;
                this.prepaidCatCreditsInactiveData = modifiedInActivePrepaidResp;
                this.prepaidCatCreditsData = this.prepaidCatCreditsActiveData;
            }
            this.isSpinner = true;
        }).catch((error) => {
            this.isSpinner = true;
        });
    }

    getvirtualAccDetails() {
        this.activeLink="active";
        this.isSpinner = false;
            
        getCatCreditDataNA({
            consolidatedAccId : this.accountId
        }).then((result) => {
            if (result != undefined && result != null) {
                const today = new Date().toISOString().slice(0, 10);
    
                let modifiedActivePrepaidResp = [];
                let modifiedInActivePrepaidResp = [];

                let activeRecords = result.filter(x => x.GC_CA_Virtual_Account_Status__c == 'ACTIVE');
                let inActiveRecords = result.filter(x => x.GC_CA_Virtual_Account_Status__c != 'ACTIVE');
    
                for (let i = 0; i < activeRecords.length; i++) {
                    if (activeRecords[i].VAN__c != null && activeRecords[i].VAN__c != undefined && activeRecords[i].VAN__c != "") {
                        activeRecords[i].MaskVANNumber = activeRecords[i].VAN__c.replace(/\d(?=\d{4})/g, "");
                    } else {
                        activeRecords[i].VAN__c = "";
                    }
    
                    modifiedActivePrepaidResp.push({
                        CreditNumber : (today < activeRecords[i].Effective_Start_Date__c || activeRecords[i].VAN__c == "") ? pending_label : activeRecords[i].MaskVANNumber,
                        IsPending : (today < activeRecords[i].Effective_Start_Date__c || activeRecords[i].VAN__c == "") ? true : false,
                        IssueDate : activeRecords[i].Effective_Start_Date__c,
                        AccountCurrency : activeRecords[i].CurrencyIsoCode,
                        ProgramName : activeRecords[i].Program_Name__c,
                        Amount : activeRecords[i].Prepaid_Credit_Amount__c,
                        Balance : activeRecords[i].Available_Amount__c,
                        ExpirationDate : activeRecords[i].Credit_Expiration_Date__c,
                        SerialNumber : activeRecords[i].Serial_Number__c,
                        Resend : resendLabel,
                        Id : activeRecords[i].Id,
                        VanNumber : activeRecords[i].VAN__c,
                        PanNumber : activeRecords[i].PAN__c
                    });
                }
    
                modifiedActivePrepaidResp.sort((x, y) => {
                    x = x.IssueDate ? x.IssueDate : '';
                    y = y.IssueDate ? y.IssueDate : '';
                    return -1 * ((x > y) - (y > x));
                });
    
                for (let i = 0; i < inActiveRecords.length; i++) {
                    if (inActiveRecords[i].VAN__c != null && inActiveRecords[i].VAN__c != undefined && inActiveRecords[i].VAN__c != "") {
                        inActiveRecords[i].MaskVANNumber = inActiveRecords[i].VAN__c.replace(/\d(?=\d{4})/g, "");
                    } else {
                        inActiveRecords[i].VAN__c = "";
                    }
    
                    modifiedInActivePrepaidResp.push({
                        CreditNumber : inActiveRecords[i].MaskVANNumber,
                        IssueDate : inActiveRecords[i].Effective_Start_Date__c,
                        ProgramName : inActiveRecords[i].Program_Name__c,
                        Amount : inActiveRecords[i].Prepaid_Credit_Amount__c,
                        Balance : inActiveRecords[i].Available_Amount__c,
                        ExpirationDate : inActiveRecords[i].Credit_Expiration_Date__c,
                        SerialNumber : inActiveRecords[i].Serial_Number__c,
                        Resend : resendLabel,
                        Id : inActiveRecords[i].Id,
                        VanNumber : inActiveRecords[i].VAN__c,
                        PanNumber : inActiveRecords[i].PAN__c
                    });                    
                }
    
                modifiedInActivePrepaidResp.sort((x, y) => {
                    x = x.IssueDate ? x.IssueDate : '';
                    y = y.IssueDate ? y.IssueDate : '';
                    return -1 * ((x > y) - (y > x));
                });
    
                this.prepaidCatCreditsActiveData = modifiedActivePrepaidResp;
                this.prepaidCatCreditsInactiveData = modifiedInActivePrepaidResp;
                this.prepaidCatCreditsData = this.prepaidCatCreditsActiveData;
    
                //this.loadActiveData();
            }
            this.isSpinner = true;
        }).catch((error) => {
            this.isSpinner = true;
        });  
    }

    getTransactionExportData(){
        getExportData({
            prepaidAccountID : this.accountId,
        }).then((result) => {
            for (let i = 0; i < result.length; i++) {
                this.modifiedActiveData.push({
                    CatCreditsAccountNumber : result[i].CPC_Prepaid_Credit_POS_Order__r.Account__r.AccountNumber.replace(/\d(?=\d{4})/g, ""),
                    CatCreditsNumber : result[i].CPC_Prepaid_Credit__r.Name.replace(/\d(?=\d{4})/g, ""),
                    CreditAmount : result[i].CPC_Prepaid_Credit__r.CPC_Amount_Issued__c,
                    AvailableBalance : result[i].CPC_Prepaid_Credit__r.CPC_Amount_Remaining__c,
                    ExpirationDate : result[i].CPC_Prepaid_Credit__r.CPC_Expiration_Date__c,
                    TransactionDate : result[i].CPC_Transaction_Date__c,
                    Dealer : result[i].CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c,
                    DealerInvoiceNumber : result[i].CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c,
                    Amount : result[i].CPC_Transaction_Amount__c,
                    AccountCurrency : result[i].CurrencyIsoCode
                });
            }
        }).catch((error) => {
            this.isSpinner = true;
        });
    }

    getTransactionExportDataNA(){
        getExportDataNA({
            consolidatedAccountID : this.accountId
        }).then((result) => {
            for (let i = 0; i < result.length; i++) {
                this.modifiedActiveData.push({
                    CatCreditsAccountNumber : result[i].Virtual_Account__r.Cat_Credit_Account_ID__r.AccountNumber.replace(/\d(?=\d{4})/g, ""),
                    CertificateNumber : result[i].Virtual_Account__r.VAN__c.replace(/\d(?=\d{4})/g, ""),
                    CreditAmount : result[i].Virtual_Account__r.Prepaid_Credit_Amount__c,
                    AvailableBalance : result[i].Virtual_Account__r.Available_Amount__c,
                    ExpirationDate : result[i].Virtual_Account__r.Credit_Expiration_Date__c,
                    TransactionDate : result[i].Transaction_Date__c,
                    Dealer : result[i].Transacting_Dealer_Name_TSYS__c,
                    DealerInvoiceNumber : result[i].Dealer_Inv_Number_TSYS__c,
                    Amount : result[i].Original_Amount_TSYS__c,
                    AccountCurrency : result[i].CurrencyIsoCode
                });
            }
        }).catch((error) => {
            this.isSpinner = true;
        });
    }

    exportToExcel(event){
        //Get current date and time
        let currentdate = new Date();
        const month = (currentdate.getMonth() + 1).toString().padStart(2, '0');
        const day = currentdate.getDate().toString().padStart(2, '0');
        const hour = currentdate.getHours().toString().padStart(2, '0');
        const minute = currentdate.getMinutes().toString().padStart(2, '0');
        const second = currentdate.getSeconds().toString().padStart(3, '0');
        this.exportFileName = currentdate.getFullYear()+'_'+month+'_'+day+'_'+hour+minute+second+ '_' + this.accNumber +".csv";
        let columnHeader=[];
        let mainHeader=[];
        let jsonKeys=[];
       
        mainHeader = [catCreditsInformation,,,,,transactionInformation,,,];
        if(this.isNAPage){
            columnHeader = [catCreditsAccountNumber,certificateNumber,creditAmount,availableBalance,cp_expirationDate,transactionDate,dealer,dealerInvoiceNumber,amount];  // This array holds the Column headers to be displayd
            jsonKeys = ["CatCreditsAccountNumber","CertificateNumber","CreditAmount","AvailableBalance","ExpirationDate","TransactionDate","Dealer","DealerInvoiceNumber","Amount"];// This array holds the keys in the json data  
        }
        else{
            columnHeader = [catCreditsAccountNumber,catCreditsNumber,creditAmount,availableBalance,cp_expirationDate,transactionDate,dealer,dealerInvoiceNumber,amount];  // This array holds the Column headers to be displayd
            jsonKeys = ["CatCreditsAccountNumber","CatCreditsNumber","CreditAmount","AvailableBalance","ExpirationDate","TransactionDate","Dealer","DealerInvoiceNumber","Amount"];// This array holds the keys in the json data  
        }
        
        var jsonRecordsData = this.modifiedActiveData;  

        let csvIterativeData;  
        let csvSeperator  
        let newLineCharacter;  
        csvSeperator = ",";  
        newLineCharacter = "\n";  
        csvIterativeData = "";  
        csvIterativeData += mainHeader.join(csvSeperator);
        csvIterativeData += newLineCharacter; 
        csvIterativeData += columnHeader.join(csvSeperator);  
        csvIterativeData += newLineCharacter;  

        for (let i = 0; i < jsonRecordsData.length; i++) {  
            let counter = 0;  
            for (let iteratorObj in jsonKeys) {  
              let dataKey = jsonKeys[iteratorObj];  
              if (counter > 0) { 
                 csvIterativeData += csvSeperator; 
                 }  
              if (  jsonRecordsData[i][dataKey] !== null &&  
                jsonRecordsData[i][dataKey] !== undefined  
              ) {
      
                 if(dataKey==="CreditAmount" || dataKey==="AvailableBalance" || dataKey==="Amount"){
                  let amt=this.currencyFormat(parseFloat(jsonRecordsData[i][dataKey]));
                    csvIterativeData += '"' +jsonRecordsData[i]["AccountCurrency"]+" "+ amt + '"'; 
                 }
                else{
                  csvIterativeData += '"' + jsonRecordsData[i][dataKey] + '"';
                }
      
              } else { 
                 csvIterativeData += '""';  
              }  
              counter++;  
            }  
            csvIterativeData += newLineCharacter;  
          }   
          this.hrefdata = "data:text/csv;charset=utf-8," + encodeURI(csvIterativeData);  
    }

    currencyFormat(num) {
        return num.toFixed(2).replace(/(\d)(?=(\d{9})+(?!\d))/g, "$1,");
    }

    getUserCountryData(country){
        countryDetails({
            userPortalCountry : country,
            accID : this.accountId
        })
        .then((result) => {
            this.isSMCEnabled = result ? result.Cat_Credits_Certificate_SMC__c : false; // Default value
            if(this.isNAPage){
                //Check if isSMCEnabled & load the column list in Active - Inactive Tabs accordingly
                if(this.isSMCEnabled){
                    this.activeColumns = smcEnabledcolumnsNA;
                    this.inActiveColumns = smcEnabledcolumnsNA;
                    this.DataProcessed = true;
                }
                else{
                    this.activeColumns = smcDisabledcolumnsNA;
                    this.inActiveColumns = smcDisabledcolumnsNA;
                    this.DataProcessed = true;
                }
            }   
            else{
                if(this.isSMCEnabled){
                    this.activeColumns = smcEnabledColumns;
                    this.inActiveColumns = smcEnabledColumns;
                    this.DataProcessed = true;
                }
                else{
                    this.activeColumns = smcDisabledColumns;
                    this.inActiveColumns = smcDisabledColumns;
                    this.DataProcessed = true;
                }
            } 
        })
        .catch((error) => {
            
        });
    }
}