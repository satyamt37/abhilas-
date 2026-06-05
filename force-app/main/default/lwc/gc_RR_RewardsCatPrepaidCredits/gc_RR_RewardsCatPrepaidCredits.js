import { LightningElement, api, track, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import active from '@salesforce/label/c.GC_CA_Active';
import inactive from '@salesforce/label/c.GC_CA_Inactive';
import creditNumber  from '@salesforce/label/c.GC_CA_CreditNumber';
import issueDate from '@salesforce/label/c.GC_CA_IssueDate';
import creditType from '@salesforce/label/c.GC_CA_CreditType';
import programName from '@salesforce/label/c.GC_RR_ProgramName';
import serialNumber from '@salesforce/label/c.GC_RR_Serial_Number';
import rewardsAmount from '@salesforce/label/c.GC_RR_AmountIssued';
import balance from '@salesforce/label/c.GC_CA_Balance';
import expirationDate from '@salesforce/label/c.GC_CA_ExpirationDate';
import resendLabel  from '@salesforce/label/c.GC_CA_Resend';
import GC_RR_RewardsAvailBalanceUpdateMessage  from '@salesforce/label/c.GC_RR_RewardsAvailBalanceUpdateMessage';
import rewards_more_info_msg  from '@salesforce/label/c.GC_RR_RewardsMoreInfoMessage';
import rewards_more_info_url  from '@salesforce/label/c.GC_RR_RewardsMoreInfoURL';
import rewardsMarketingMessageLabel  from '@salesforce/label/c.GC_RR_RewardsMarketingMessage';
import pending_label  from '@salesforce/label/c.GC_CA_PendingLabel';
import GC_CA_Account_Number from '@salesforce/label/c.GC_CA_Account_Number';
import GC_RR_Reward_Contact_Chart_Title from '@salesforce/label/c.GC_RR_Reward_Contact_Chart_Title';
import GC_RR_CVR_Member_Representative_Info_Icon from '@salesforce/label/c.GC_RR_CVR_Member_Representative_Info_Icon';
import GC_RR_Reward_Contact_Chart_Footer_v1 from '@salesforce/label/c.GC_RR_Reward_Contact_Chart_Footer_v1';
import GC_RR_Reward_Contact_Chart_Footer_v2 from '@salesforce/label/c.GC_RR_Reward_Contact_Chart_Footer_v2';
import GC_RR_Reward_Contact_Chart_Footer_Url from '@salesforce/label/c.GC_RR_Reward_Contact_Chart_Footer_Url';
/* START: imported labels for 37994 */
import GC_RR_Reward_Contact_Support_URL from '@salesforce/label/c.GC_RR_Reward_Contact_Support_URL';
import GC_RR_Reward_Contact_Chart_Footer from '@salesforce/label/c.GC_RR_Reward_Contact_Chart_Footer';
/* END: imported labels for 37994 */

import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";

import catCreditsLabel from '@salesforce/label/c.GC_RR_CatCredits';
import catCreditsBalanceLabel from '@salesforce/label/c.GC_RR_CatCreditsBalance';

import getCatCreditsData from "@salesforce/apex/GC_RR_RewardsSummaryController.getCatCreditsData";
import getContactInformation from "@salesforce/apex/GC_RR_RewardsSummaryController.getContactInformation";
import getINTCatCreditsData from "@salesforce/apex/GC_RR_RewardsSummaryController.getINTCatCreditsData";
import getCPCAccount from "@salesforce/apex/GC_RR_RewardsSummaryController.getCPCAccount";
import replaceHardcodedPhoneByCountryPhone from "@salesforce/apex/GC_RR_RewardsSummaryController.replaceHardcodedPhoneByCountryPhone";
import getExportData from "@salesforce/apex/GC_RR_RewardsSummaryController.getExportData";
import getExportDataNA from "@salesforce/apex/GC_RR_RewardsSummaryController.getExportDataNA";

import TodayDate from '@salesforce/label/c.TodayDate';

/* START: imported labels for 24536 */
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import add_cat_credit from '@salesforce/label/c.GC_RR_AddCatCredit';
import close from '@salesforce/label/c.GC_RR_Close';
import add_cat_credit_to_account from '@salesforce/label/c.GC_RR_AddCatCreditToAccount';
import certificate_number from '@salesforce/label/c.GC_RR_CertificateNumber';
import certificate_number_should_be  from '@salesforce/label/c.GC_RR_CertificateNumberShouldBe';
import expiration_date from '@salesforce/label/c.GC_RR_ExpirationDate';
import expiration_date_should_be from '@salesforce/label/c.GC_RR_ExpirationDateShouldBe';
import submit from '@salesforce/label/c.GC_RR_Submit';
import invalid_expiration_date from '@salesforce/label/c.GC_RR_InvalidExpirationDate';
import unable_add_cat_credit_msg from '@salesforce/label/c.GC_RR_UnableAddCatCreditMessage';
import certificate_already_linked_msg from '@salesforce/label/c.GC_RR_CertificateAlreadyLinkedMessage';
import certificate_successfully_linked_msg from '@salesforce/label/c.GC_RR_CertificateSuccessfullyLinkedMessage';
import getLoyaltyAccountId from '@salesforce/apex/GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId';
import getCatVantageRewardsCustomerServicePhone from '@salesforce/apex/GC_RR_LinkCatCreditToCatVantageRwdAcc.getCatVantageRewardsCustomerServicePhone';

import catCreditsInformation  from '@salesforce/label/c.GC_CP_CatCreditsInformation';
import transactionInformation  from '@salesforce/label/c.GC_CP_TransactionInformation';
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
import fullTransaction from '@salesforce/label/c.GC_RR_FullTransaction';

// Commented for US-51655 security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// Commented for US-51655 security vulnerabilities--> end

/* END: imported labels for 24536 */
/*
//Import for User Country Check
import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c'
*/
const catPrepaidCreditsActiveColumn = [
    {
        label: creditNumber,
        fieldName: 'CreditNumber',
        sortable: true,
        type: "button", // US 35169: Enabled Hyperlink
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
        fieldName: 'Resend',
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
            alignment: 'left'
        }
    }
];

  const catPrepaidCreditsInActiveColumn = [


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
          type: "text",
          sortable: false,
          cellAttributes: {
            alignment: "left",
            class: "cellWrapClass"
          }
      }

    ];

const mxcatPrepaidCreditsActiveColumn = [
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
        fieldName: 'Resend',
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
            alignment: 'left'
        }
    }
]

const exportDataColumns = [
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

export default class Gc_RR_CatPrepaidCredits extends LightningElement {

    //INT Check
    @api loadINTPage;
    @api isShowMarketingMessage; // Added for 59295
   
    @track authContactFound = false;
    @track hrefdata;
    exportFileName;
    modifiedActiveData = [];

    @track userPortalCountry = '';
    @track isNAUser = false;
    @track isINTUser = false;
    @track showMarketingMessage = true;
    @track cpcAccountName = '';
    /*
    @wire(getRecord, {recordId: USER_ID, fields: [USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
         if (data) {
            const countryFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (countryFromApex != null) {
                this.userPortalCountry = countryFromApex;
                    if(this.userPortalCountry == 'US' || this.userPortalCountry == 'CA'){
                        this.isNAUser = true;
                        this.getCatCreditsDetails();
                    } else{
                        this.isINTUser = true;
                        this.getINTCatCreditsDetails();
                    }
            }
            
        }
    }
    */

    @track label = {
    GC_CA_Account_Number,
      catCreditsLabel,
      catCreditsBalanceLabel,
      active,
      inactive,
      rewardsMarketingMessageLabel,
      GC_RR_RewardsAvailBalanceUpdateMessage,
      rewards_more_info_msg,
      rewards_more_info_url,
      /* START: Added label for 24536 */
      add_cat_credit,
      close,
      add_cat_credit_to_account,
      certificate_number,
      certificate_number_should_be,
      expiration_date,
      expiration_date_should_be,
      submit,
      invalid_expiration_date,
      unable_add_cat_credit_msg,
      certificate_already_linked_msg,
      certificate_successfully_linked_msg,
      /* END: Added label for 24536 */
      GC_RR_Reward_Contact_Chart_Title,
      GC_RR_CVR_Member_Representative_Info_Icon,
      GC_RR_Reward_Contact_Chart_Footer_v1,
      GC_RR_Reward_Contact_Chart_Footer_v2, 
      GC_RR_Reward_Contact_Chart_Footer_Url,
      /* START: imported labels for 37994 */
      GC_RR_Reward_Contact_Support_URL,
      GC_RR_Reward_Contact_Chart_Footer,
      /* END: imported labels for 37994 */
      fullTransaction
    };

    @api activeLink='active';
    @api loadSpinners=false;
    @api columnsList = catPrepaidCreditsActiveColumn;
    @api intColumnsList = mxcatPrepaidCreditsActiveColumn;
    @api accountId;//Loyalty Account ID
    @api prepaidCreditsData = [];
    @api prepaidCreditsActiveData = [];
    @api prepaidCreditsInactiveData = [];
    @api contactEmail;
    @api catCreditsBalance;
    @api currencyIsoCode;
    accEndingIn = '';
    @api isCvrEnabled;
    
    isSpinner = false;
    isSearch=false; // added for reward page view update
    rewardsMoreInforUrl;
    isActiveTabVisible=true;
    activeColumns=catPrepaidCreditsActiveColumn;
    inActiveColumns=catPrepaidCreditsInActiveColumn;
    intActiveColumns = mxcatPrepaidCreditsActiveColumn;

    /* START: Added for 24536 */
    @api loyaltyAccountSource;
    isModalOpen = false;
    certificatenumbervalue;
    expirationdatevalue;
    @track phoneCatVantageRewardsCustomerService;
    lytAccSource;// = 'TSYS_VPP_' + this.loyaltyAccountSource.substring(0, 2);;
    curentDate = new Date().toISOString().substring(0, 10);
    /* END: Added for 24536 */

    /* START: Added for 31701 */
    @track rewardContactName;
    @track rewardContactEmail;
    /* END: Added for 31701 */

    /* START: imported labels for 37994 */
    @track formattedLables = {};
    /* END: imported labels for 37994 */


    @api
    reload() {
        if(this.isNAUser){
            this.getCatCreditsDetails();
        } else{
            this.getINTCatCreditsDetails();
        }
    }

    connectedCallback() {
        this.showMarketingMessage = !!this.isShowMarketingMessage; // Added for 59295
        if(!this.loadINTPage){
            // this.isNAUser = true;
            this.getCatCreditsDetails();
            this.getTransactionExportDataNA();
        } else{
            // this.isINTUser = true;
            this.getINTCatCreditsDetails();
            this.getTransactionExportData();
        }
        loadStyle(this, gC_Ca_Css + "/datatablegeneric.css");
        loadStyle(this, gC_Ca_Css + "/prepaidcredittrans.css");

        this.getRewardContactInformation(this.accountId);

        /* calling Cat Vantage Rewards Customer Service Phone from Apex Under 24536*/
        this.getServicePhone();
        
        // Creating a list with the names of the labels that we need to fill in with the Support Number
        let labelsToFormat = [
            'GC_RR_Reward_Contact_Chart_Footer',
            'GC_RR_RewardsAvailBalanceUpdateMessage'
            
        ];
        // Calling Apex to get the above labels formatted
        this.getLabelsFormatted(labelsToFormat);
    }

    get divClass() {
        return this.activeLink == 'active' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    get divClass1() {
        return this.activeLink == 'InActive' ? 'ContractHeader activeLink' : 'ContractHeader';
    }

    loadActiveData() {
        this.activeLink = "active";
        this.prepaidCreditsData = [];
        this.columnsList = [];
        this.columnsList = catPrepaidCreditsActiveColumn;
        this.intColumnsList = [];
        this.intColumnsList =mxcatPrepaidCreditsActiveColumn
        this.prepaidCreditsData = this.prepaidCreditsActiveData;
        this.isActiveTabVisible = true;

    }

    loadInactiveData() {
        this.activeLink = "InActive";
        this.prepaidCreditsData = [];
        this.columnsList = [];
        this.columnsList = catPrepaidCreditsInActiveColumn;
        this.intColumnsList = [];
        this.intColumnsList =mxcatPrepaidCreditsActiveColumn
        this.prepaidCreditsData = this.prepaidCreditsInactiveData;
        this.isActiveTabVisible = false;
    }

    handleActiveTab(event){
        if (event.keyCode == 13) {
            this.prepaidCreditsData=[];
            this.prepaidCreditsData=this.prepaidCreditsActiveData;
            this.activeLink="active";
            this.isActiveTabVisible=true;
        }
    }
    handleInactiveTab(event){
        if (event.keyCode == 13) {
            this.prepaidCreditsData=[];
            this.prepaidCreditsData=this.prepaidCreditsInactiveData;
            this.activeLink="InActive";
            this.isActiveTabVisible=false;
        }
    }

    getCatCreditsDetails() {

        this.activeLink="active";
        this.isSpinner = false;
         const paramObj={loyaltyAccountID : this.accountId};
        const rawDataForToken = btoa(JSON.stringify(paramObj));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
            getCatCreditsData({
            token : resString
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
                        Resend : resendLabel.toUpperCase(),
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

                this.prepaidCreditsActiveData = modifiedActivePrepaidResp;
                this.prepaidCreditsInactiveData = modifiedInActivePrepaidResp;
                this.prepaidCreditsData = this.prepaidCreditsActiveData;
                this.isNAUser = true;
                //this.loadActiveData();
            }

                this.isSpinner = true;
            }).catch((error) => {
                this.isSpinner = true;
            });
        }).catch(()=>{
        })
        
    }

    getINTCatCreditsDetails(){
        this.activeLink="active";
        this.isSpinner = false;
        const paramObj1={loyaltyAccountID : this.accountId};
        const rawDataForToken1 = btoa(JSON.stringify(paramObj1));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken1
        }).then((resStr)=>{
            getCPCAccount({
            token : resStr
        }).then((result) => {
            if (result != undefined && result != null) {
             this.cpcAccountName = result.AccountNumber != null ? result.AccountNumber.replace(/\d(?=\d{4})/g, "") : '';
            }

            //Checking if cpc account is present to hide/show accEndingIn label
            if(this.cpcAccountName != ''){
                this.accEndingIn = this.label.GC_CA_Account_Number + ' ' + this.cpcAccountName;
            }
            
            const paramObj2={
                loyaltyAccountID : this.accountId,
                prepaidAccountID : result.Id
                };
        const rawDataForToken2 = btoa(JSON.stringify(paramObj2));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken2
        }).then((resString)=>{
            getINTCatCreditsData({token:resString}).then((result) => {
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
                                Id : activeRecords[i].Id,
                                VanNumber : activeRecords[i].Name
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
                                Id : inActiveRecords[i].Id,
                                VanNumber : inActiveRecords[i].Name
                            });
                    } catch(error){
                    }
                }
    
                    modifiedInActivePrepaidResp.sort((x, y) => {
                        x = x.IssueDate ? x.IssueDate : '';
                        y = y.IssueDate ? y.IssueDate : '';
                        return -1 * ((x > y) - (y > x));
                    });
    
                    this.prepaidCreditsActiveData = modifiedActivePrepaidResp;
                    this.prepaidCreditsInactiveData = modifiedInActivePrepaidResp;
                    this.prepaidCreditsData = this.prepaidCreditsActiveData;
                    this.isINTUser = true;
                    //this.loadActiveData();
                }
    
                this.isSpinner = true;
            }).catch((error) => {
                this.isSpinner = true;
            });
        }).catch(err=>{
        })

            
        }).catch((error) => {
            this.isSpinner = true;
        });
        }).catch(err=>{
        })
        
    }

    /* START: Added for 24536 */
    /* This is to handle close Modal */
    handleCloseModal(){
        this.isModalOpen = false;
    }
    /* This is to handle open Modal */
    handleOpenModal(){
        this.isModalOpen = true;
    }
    /* This is to handle value input by user */
    handlechange(event) {
        var inp = this.template.querySelectorAll("lightning-input");
        inp.forEach(function (element) {
            if (event.target.name === 'certificatenumbername') {
                this.certificatenumbervalue = event.target.value;
            }
            if (event.target.name === 'expirationdatename') {
                this.expirationdatevalue = event.target.value;
            }
        }, this);
    }
    /* This is for submit data validation */
    submit() {
        const isInputsCorrect = [...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
            }, true);
        if (isInputsCorrect) {
            this.handleSubmit();
        }
    }
    /* This is for send submit data to Apex to get the result */
    handleSubmit(){
        this.lytAccSource = 'TSYS_VPP_' + this.loyaltyAccountSource.substring(0, 2);
        const getLoyaltyAccountIdRaw = {
            accId: this.accountId,
            van: this.certificatenumbervalue,
            creaditexpiration: this.expirationdatevalue,
            sourcecode: this.lytAccSource,//lytAccSource,
            currencycode: this.currencyIsoCode
        };

        const rawDataStr = btoa(JSON.stringify(getLoyaltyAccountIdRaw));

        getsignedEncryption({
            token: rawDataStr
           // sensitivity: this.sensitivity
          })
              .then((resultStr) => {
                getLoyaltyAccountId({
                        token:resultStr
                    }).then((result) => {
                    if(result == 'No_Record_Found'){
                        this.showErrorToast(this.label.unable_add_cat_credit_msg + this.phoneCatVantageRewardsCustomerService);
                        this.isModalOpen = false;
                    }
                    if(result == 'Already_Linked'){
                        this.showSuccessToast(this.label.certificate_already_linked_msg);
                        this.isModalOpen = false;
                        this.certificatenumbervalue = '';
                        this.expirationdatevalue = '';
                    }
                    if(result == 'Successfully_Linked'){
                        this.showSuccessToast(this.label.certificate_successfully_linked_msg);
                        this.isModalOpen = false;
                        this.certificatenumbervalue = '';
                        this.expirationdatevalue = '';
                        this.reload();
                        this.dispatchEvent(new CustomEvent('handlerefresh'));
                         const redeemEvent = new CustomEvent('redeem');
                         this.dispatchEvent(redeemEvent);
                    // window.location.reload();
                }
            }).catch(error => {
                this.errors = error;
            });
          }).catch(()=>{
          })
           
        
        //This is in use to get responce from Apex for validation and link Cat Credit to Cat Vantage Rewards Account */
       
    }
    /* This is in use to show Toast message */
    showSuccessToast(message) {
        const evt = new ShowToastEvent({
            // title: 'Toast Success',
            message: message,
            variant: 'success',
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    }
    /* This is in use to show Toast message */
    showErrorToast(message) {
        const evt = new ShowToastEvent({
            // title: 'Toast Error',
            message: message,
            variant: 'error',
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    }
    /* This is in use to get Cat Vantage Rewards Customer Service number from Country object */
    getServicePhone(){
        getCatVantageRewardsCustomerServicePhone({
        }).then((result) => {
            this.phoneCatVantageRewardsCustomerService = result;
        }).catch(error => {
            this.errors = error;
        });
    }
    /* END: Added for 24536 */

    /* START: imported labels for 37994 */
    getLabelsFormatted(labelsToFormat) {
        // Calling 'replaceHardcodedPhoneByCountryPhone' method from 'GC_RR_RewardsSummaryController' Apex class to get the formatted labels
        const paramObj={labels: labelsToFormat};
        const rawDataForToken = btoa(JSON.stringify(paramObj));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
            replaceHardcodedPhoneByCountryPhone({ token: resString }).then(
            (result) => {
                if (result !== null) { 
                    this.formattedLables = {
                        'GC_RR_Reward_Contact_Chart_Footer': result[0],
                        'GC_RR_RewardsAvailBalanceUpdateMessage': result[1]
                    }
                }
            }
            );
        }).catch(err=>{
        })
        
    }
    /* END: imported labels for 37994 */

    getRewardContactInformation(loyaltyAccountId){

        const paramObj={loyaltyAccountID : this.accountId};
        const rawDataForToken = btoa(JSON.stringify(paramObj));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
            getContactInformation({token: resString}).then((result) => {
                if(result['Email'] == null || result['Email'] == '' || result['Name'] == null || result['Name'] == ''){
                    this.authContactFound = false;
                } else{
                    this.authContactFound = true;
                    this.rewardContactEmail = result['Email'];
                    this.rewardContactName = result['Name'];
                }
            });
        }).catch(err=>{
        })
        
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
            loyaltyAccountID : this.accountId
        }).then((result) => {
            if (result && result.length > 0 && !this.cpcAccountName) {
                const cccAccNumber = result[0]?.Virtual_Account__r?.Cat_Credit_Account_ID__r?.AccountNumber;
                if (cccAccNumber) {
                    this.cpcAccountName = cccAccNumber.replace(/\d(?=\d{4})/g, "");
                }
            }

            for (let i = 0; i < result.length; i++) {
                this.modifiedActiveData.push({
                    CatCreditsAccountNumber : result[i].Virtual_Account__r?.Cat_Credit_Account_ID__r?.AccountNumber?.replace(/\d(?=\d{4})/g, ""),
                    CertificateNumber : result[i].Virtual_Account__r?.VAN__c?.replace(/\d(?=\d{4})/g, ""),
                    CreditAmount : result[i].Virtual_Account__r?.Prepaid_Credit_Amount__c,
                    AvailableBalance : result[i].Virtual_Account__r?.Available_Amount__c,
                    ExpirationDate : result[i].Virtual_Account__r?.Credit_Expiration_Date__c,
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
        this.exportFileName = currentdate.getFullYear()+'_'+month+'_'+day+'_'+hour+minute+second+ '_' + this.cpcAccountName +".csv";
        let columnHeader=[];
        let mainHeader=[];
        let jsonKeys=[];
       
        mainHeader = [catCreditsInformation,,,,,transactionInformation,,,];
        if(this.isNAUser){
            columnHeader = [catCreditsAccountNumber,certificateNumber,creditAmount,availableBalance,cp_expirationDate,transactionDate,dealer,dealerInvoiceNumber,amount];  // This array holds the Column headers to be displayd
            jsonKeys = ["CatCreditsAccountNumber","CertificateNumber","CreditAmount","AvailableBalance","ExpirationDate","TransactionDate","Dealer","DealerInvoiceNumber","Amount"];// This array holds the keys in the json data
        } else{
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
}