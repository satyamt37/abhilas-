import { LightningElement,api, track, wire } from 'lwc';
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import { NavigationMixin  } from 'lightning/navigation';
import btnLabel from '@salesforce/label/c.GC_CA_AllCard';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import { CurrentPageReference } from 'lightning/navigation';
//import loglevel from '@salesforce/resourceUrl/loglevel';

//Internation User And Page Version Check
import USER_ID from '@salesforce/user/Id';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c'
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
import isINTCountry from '@salesforce/apex/GC_RR_RewardRedeemController.isINTCountry';


import RewardsDetailPageTitle from '@salesforce/label/c.GC_RR_RewardsDetailPageTitle';
import AutoRedeemptionMessage from '@salesforce/label/c.GC_RR_AutoRedeemptionMsg';
// Commented for US-51655 security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// Commented for US-51655 security vulnerabilities--> end
import getLoyaltyAccounts from "@salesforce/apex/GC_RR_RewardsSummaryController.getLoyaltyAccountData";
import getINTLoyaltyAccounts from "@salesforce/apex/GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX";
import getRewardsBalance from "@salesforce/apex/GC_RR_RewardRedeemController.getRewardsBalance";
import getAutoRRStatus from "@salesforce/apex/GC_RR_RewardsSummaryController.getAutoRedeemptionStatus";
import getDisablePCCBanner from '@salesforce/apex/GC_RR_RewardsSummaryController.getDisablePCCBanner'; 
import checkUserPermission from '@salesforce/apex/GC_RR_RewardRedeemController.checkUserPermission'; 
import rewardConfigsData from '@salesforce/apex/GC_RR_RewardsSummaryController.rewardConfigsData'; 
import catCreditsBoxHeader from '@salesforce/label/c.GC_CP_GotCatCredits';
import partsPurchaseLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxUnderLabel';
import CatCreditsGoverningRuleLabel from '@salesforce/label/c.GC_CP_GoverningRule';
import catCreditsGoverningRule from '@salesforce/label/c.GC_CP_CatCreditsGoverningRule';
import findDealerLabel from '@salesforce/label/c.GC_CP_FindDealerLabel';
import catCreditsBalanceLabel from '@salesforce/label/c.GC_CP_CatCreditsBalanceLabel';
import activeCatCreditsInfoLabel from '@salesforce/label/c.GC_CP_CatCreditsInfoIconText';
import getTierInformation from "@salesforce/apex/GC_RR_RewardsSummaryController.getTierInformation";


//New Current tier Labels
import currentTierTile from '@salesforce/label/c.GC_RR_CURRENT_TIER';
import TierLevel from '@salesforce/label/c.GC_RR_REWARDSLEVEL';
import manageLabel from '@salesforce/label/c.GC_RR_MANAGED';
import bronzeTierPng from "@salesforce/resourceUrl/GC_RR_BRONZE_TIER";
import bronzeNlTierPng from "@salesforce/resourceUrl/GC_RR_BRONZENL_TIER";
import silverNlTierPng from "@salesforce/resourceUrl/GC_RR_SILVERNL_TIER";
import silverTierPng from "@salesforce/resourceUrl/GC_RR_SILVER_TIER";
import goldTierPng from "@salesforce/resourceUrl/GC_RR_GOLD_TIER";
import goldNlTierPng from "@salesforce/resourceUrl/GC_RR_GOLDNL_TIER";
import platinumTierPng from "@salesforce/resourceUrl/GC_RR_platinum_TIER";
import platinumNlTierPng from "@salesforce/resourceUrl/GC_RR_PLATINUMNL_TIER";
import GC_RR_Login_Register_Btn from '@salesforce/label/c.GC_RR_Login_Register_Btn';
import GC_ViewDetails from '@salesforce/label/c.GC_ViewDetails';
import ProgramSummaryCurrencyHelpText from '@salesforce/label/c.GC_CPC_ProgramSummaryCurrencyHelpText';
import CatCreditsBalanceLabelnew from '@salesforce/label/c.GC_RR_CatCreditsBalanceLabelNew';
import tierTableEn from "@salesforce/resourceUrl/GC_RR_TIER_TABLE_EN";
import MEMBERSHIPTIER from '@salesforce/label/c.GC_RR_MEMBERSHIP_TIER';
import SPENDADITIONAL from '@salesforce/label/c.GC_RR_SPEND_ADITIONAL';
import BUY1NEW from '@salesforce/label/c.GC_RR_BUY_1NEW';
import BUY3NEW from '@salesforce/label/c.GC_RR_BUY_3NEW';
import GC_Or from '@salesforce/label/c.GC_RR_OR';
import NEXT_TIER from '@salesforce/label/c.GC_RR_NEXT_TIER';
import RedeemLinkLabel from '@salesforce/label/c.GC_RR_Redeem_Points';
import RewardsBalanceInfoHeader from '@salesforce/label/c.GC_RR_RewardsBalanceInfoHeader';
import RewardsBalanceInfoBody from '@salesforce/label/c.GC_RR_RewardsBalanceInfoBody';
import CatCreditsInfoHeader from '@salesforce/label/c.GC_RR_CatCreditsInfoHeader';
import CatCreditsInfoBody from '@salesforce/label/c.GC_RR_CatCreditsInfoBody';
import ViewCresditsLabel from '@salesforce/label/c.GC_RR_ViewCredits';
import PointsBalanceUnderLabel from '@salesforce/label/c.GC_RR_PointsBalanceUnderLabel';
import pointsLabel from '@salesforce/label/c.GC_RR_Points_Label';
const OUTER_BOX_CLASS = "slds-box slds-p-around_medium slds-text-align_center";
import TierBronzeName from '@salesforce/label/c.GC_RR_TierBronzeName';
import TierSilverName from '@salesforce/label/c.GC_RR_TierSilverName';
import TierGoldName from '@salesforce/label/c.GC_RR_TierGoldName';
import TierPlatinumName from '@salesforce/label/c.GC_RR_TierPlatinumName';
import OPENA from '@salesforce/label/c.GC_RR_OPEN_A';
import CATCOMERCIAL from '@salesforce/label/c.GC_RR_CAT_COMERCIAL';


  /*  const script = document.createElement('script');
    script.src = loglevel;
    document.body.appendChild(script);*/

export default class Gc_RR_RewardsRedeemMain extends NavigationMixin(LightningElement) {
    //Internation User Check
    @track userPortalCountry = '';
    @track loadINTPage = false;
    @track isINTchecked = false;
    @track vipRedEnabled = false;
    @track pccBannerDisabled = false;
    @track disableRedemption = false;
    @track blockCatCardRedemption = false;
    @track barHeight = 20;
    @track progressPct = 30;
    @track progressBarfill = '--pct:30; --bar-h:20px;';
    
    countryInfo;
    localsidkey = '';
    userLocaleSidKey = '';

    @track summaryTierData = [
            {
                label: currentTierTile,
                subHeader: PointsBalanceUnderLabel,
                amount: 0,
                underLabel: pointsLabel,
                link: RedeemLinkLabel,
                handleClick: this.handleRedeem,
                showPopover: false,
                header: RewardsBalanceInfoHeader,
                body: RewardsBalanceInfoBody,
                outerBoxClass: "outer-box-rewards-balance " + OUTER_BOX_CLASS,
                amountTextClass: "amount-text",
                IsBarVisible: true,
                currentTierSpend: 0,
                toNextTierSpend: 0,
                currentPartsMachine: 3,
                nextThresholdSpend: 0,
                isbronze: false,
                issilver: false,
                isgold: false,
                isplatinum: false,
                isManagedTier: false,
                managelabel: manageLabel
                
            },
            {
                
                label: CatCreditsBalanceLabelnew,   
                amount: '0',
                underLabel: this.CurrencyIsoCode,
                link: ViewCresditsLabel,
                handleClick: this.handleDetails,
                showPopover: false,
                header: CatCreditsInfoHeader,
                body: CatCreditsInfoBody,
                outerBoxClass: "outer-box-cat-credits " + OUTER_BOX_CLASS,
                amountTextClass: "amount-text slds-p-around_medium",
                IsBarVisible: false,
                isCatCreditsBalance: true
            },
        ];

    tierImages = {
        bronzeTierPng,
        bronzeNlTierPng,
        silverTierPng,
        silverNlTierPng,
        goldTierPng,
        goldNlTierPng,
        platinumTierPng,
        platinumNlTierPng,
        tierTableEn      
        
    };
    // loyalty Tier Information
    currentTierName = null;
    nextTierName = null;
    currentTierSpend = null;
    currentPartsMachine = null;
    isMaxTier = false;
    isManagedTier = false;
    toNextTierSpend = null;
    buttomlabel = {
        GC_ViewDetails,
        GC_RR_Login_Register_Btn
    };
    labelsRR = {
        ProgramSummaryCurrencyHelpText,
        MEMBERSHIPTIER,
        SPENDADITIONAL,
        BUY1NEW,
        BUY3NEW,
        GC_Or,
        NEXT_TIER,
        TierBronzeName,
        TierSilverName,
        TierGoldName,
        TierPlatinumName,
        OPENA,
        CATCOMERCIAL
    };
    

    @wire(getRecord, {recordId: USER_ID, fields: [USER_LOCALE_SID_KEY, USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
         if (data) {
            const countryFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            const localeFromApex = getFieldValue(data, USER_LOCALE_SID_KEY);

            if (localeFromApex != null) {
                this.userLocaleSidKey = localeFromApex.replace('_', '-');
            }
            if (countryFromApex != null) {
                this.userPortalCountry = countryFromApex;
                this.checkInternationCountryRecord();
                
            }
            
        }
        
    }
    

    @wire(CurrentPageReference)
    parseState(pageRef) {
        const state = pageRef?.state || {};
        const raw = state.data;
        this.accountId = state.id || null;
        this.accountNumberLastFour = state.accNo || null;
    }
    



    checkUserRedemptionPermission(){
        checkUserPermission({})
        .then((result)=> {
            if (result != null && result != undefined) {
                this.disableRedemption = result;
                
            }
        }) .catch((error) => {
            
        });
    }

    checkPCCBannerEnabled(){
        // Commented for US-51655MM security vulnerabilities ---start
        const countryAcrnym={
            countryAcronym : this.userPortalCountry
        }
        const rawDataForToken = btoa(JSON.stringify(countryAcrnym));
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
        // Commented for US-51655MM security vulnerabilities ---end
            getDisablePCCBanner({
                token : resString
            })
            .then((result) => {
                if (result != null && result != undefined) {
                    this.pccBannerDisabled = result;
                }
            }) .catch((error) => {
               // console.log("[DM] Error in checkPCCBannerEnabled");
            });
        }).catch(err=>{
            //console.log('OUTPUT : ','Some error in checkPCCBannerEnabled');
        })
        
    }

    checkInternationCountryRecord(){
        //Check if Redemption Enabled on Page Load
        
        this.checkUserRedemptionPermission();
        //return TA_Country record
       isINTCountry ({
            userPortalCountry : this.userPortalCountry,
            accID :null
        })
        .then((result) => {
            if (result != null && result != undefined) {
                this.checkPCCBannerEnabled();
                this.loadINTPage = result.GC_RR_CVR_International__c; //this.loadINTPage = result; 
                this.vipRedEnabled = result.GC_RR_Enable_VIP_Redeem__c;
                this.isINTchecked = true;
                if(!result.GC_RR_CVR_International__c){
                    if (this.parameters) {
                        if (this.parameters.id) {
                            this.accountId = this.parameters.id;
                            this.getAccountData();
                        } 
                        if (this.parameters.accNo) {
                            this.accNumber = this.parameters.accNo;
                        }
                    }
                    this.getAutoRedeemptionData();
                     
                } else{
                    if (this.parameters) {
                        if (this.parameters.id) {
                            this.accountId = this.parameters.id;
                            this.getINTAccountData();
                        } 
                        if (this.parameters.accNo) {
                            this.accNumber = this.parameters.accNo;
                        }
                    }
                    this.getAutoRedeemptionData();
                     
                }
            }
        })
        .catch((error) => {
            
        });
    }

  
    @track pageTitle = RewardsDetailPageTitle;
    @track btnLabel = btnLabel;
    @track accName = "";
    @track accountId;
    @track accountCurrency;
    @track rewardsBalanceValue = 0;
    @track RRMessagePage = false;
    accNumber;
    isDataLoaded = false;
    catCardListUrl = "gc-ca-list-catcard";
    isLoaded = false;
    tierLevelLoad = false;
    isCorporateAccount=false;
    isFOSubAccount=false;
    isVIPAccount=false;
    isMangedAccount=false;
    isAutoRedeem = false;
    catCardSummaryUrl='gc-ca-cardsummary';
    showCatCardSummary='GC_CA_CardSummary';
    rewardContactEmail;
    AutoRedeemptionMsg = AutoRedeemptionMessage;

    labelsCatCredits = {
        catCreditsBoxHeader,
        partsPurchaseLabel,
        CatCreditsGoverningRuleLabel,
        catCreditsGoverningRule,
        //login_register,
        findDealerLabel,
        catCreditsBalanceLabel,
        activeCatCreditsInfoLabel
    }

    catCreditsBalanceValue = 0;
    currencyIsoCodeValue = "USD";
    loyaltyAccountSourceValue; // Added for 24536
    isShowMarketingMessage = true;// Added for 59295
    isFiServEnabled = false;// Added for 59399
    isCVREnabled = false; // Added for 79383

    // Cat Card related APIs
    accountDetails = null;
    loyaltyAccountData = null;
    catCardAccountData = [];
    catCardRewardsBalances = [];
    sumOfAvailableCatCredits = null;
    rewardsTemporarilyUnavailable = false;
    refreshRewardsBalance = false;
    @track checkPastDue = false;
    daysToBlockRedeem;
    // @track catCardData = false;

    connectedCallback() {

        this.parameters = this.getQueryParameters();
       // console.log("[SB] params: " + JSON.stringify(this.parameters));
    }

    getAutoRedeemptionData(){
        getAutoRRStatus()
        .then((result) => {
            if (result != null && result != undefined) {
                this.RRMessagePage = result.AutoRedeemProcess__c;
            }
        })
        .catch((error) => {
           // console.log("[SB] Error in getAutoRedeemptionStatus");
        });
    }
   
    amountRedeemed() {
        //console.log("[SB] amountRedeemed");
        // Refresh the balances
        this.refreshRewardsBalance = true;
        if(this.loadINTPage){
            this.getINTAccountData();
        } else{
            this.getAccountData();
        }
        //console.log('[DM] after data refresh catCredits total being sent = ' + this.catCreditsBalanceValue);
        this.template.querySelector('c-gc_-r-r_-rewards-cat-prepaid-credits').reload();
    }

    getQueryParameters() {
        let params = {};
        let search = encodeURI(location.search.substring(1));
       // console.log("[SB] search: " + JSON.stringify(search));
    
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
    
        return params;
    }
    
    getAccountData() {
        // Commented for US-51655MM security vulnerabilities ---start
        //console.log("[SB] search: " );
        const getLoyaltyAccountsObj={
            accountID : this.accountId,
            contactID : '' // Empty since accountId is passed
        }
        const rawDataForToken = btoa(JSON.stringify(getLoyaltyAccountsObj));
        // this.showSpinner();
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
            // Commented for US-51655 security vulnerabilities ---end
            getLoyaltyAccounts({token:resString})
                .then((result) => {
                    if (result != null && result != undefined) {
                          // console.log("[SB] getAccountData: ", JSON.stringify(result));
                        this.accountDetails = result;
                        this.loyaltyAccountData = result.loyaltyAccountData;
                        this.catCardAccountData = result.catCardAccountData;
                        this.sumOfAvailableCatCredits = result.sumOfAvailableCatCredits;
                        this.rewardContactEmail = result.contactEmail;
                        this.currencyIsoCodeValue = this.loyaltyAccountData.CurrencyIsoCode;
                        this.loyaltyAccountSourceValue =this.loyaltyAccountData.SOURCE__c;
                        this.blockCatCardRedemption = result.blockRedemption;
                        this.daysToBlockRedeem = result.daysToBlockRedeem;

                        //
                        this.currentTierName = result.tierInfo.currentTierName;
                        this.currentTierSpend = result.tierInfo.currentTierSpend;
                        this.currentPartsMachine = result.tierInfo.purchasedParts;
                        this.toNextTierSpend = result.tierInfo.toNextTierSpend;
                        this.isManagedTier = result.tierInfo.isManagedTier;
                        
                        if (this.refreshRewardsBalance) {
                            this.refreshRewardsBalance = false;
                            this.template.querySelector('c-gc-_-r-r-_-rewards-redeem-amount').reload(result.loyaltyAccountData, result.catCardAccountData);
                            this.template.querySelector('c-gc-_-r-r-_-rewards-cat-prepaid-credits-total').reload(result.sumOfAvailableCatCredits, this.currencyIsoCodeValue);
                        }
                        if(result.blockRedemption){
                            this.checkPastDue = true;
                        }

                        this.getCountryInfoMetadata();
                    } else {
                        this.isLoaded = true;
                    }
                })
                .catch((error) => {
                    this.isLoaded = true;
                });
        }).catch((err)=>{
            this.isLoaded = true;
        })

        
    }

    getINTAccountData() {
        // Commented for US-51655MM security vulnerabilities
        const getLoyaltyAccountsObj={
            accountID : this.accountId,
            contactID : '' // Empty since accountId is passed
        }
        const rawDataForToken = btoa(JSON.stringify(getLoyaltyAccountsObj));
        
        getsignedEncryption({
          token: rawDataForToken
        }).then((resString)=>{
            // Commented for US-51655MM security vulnerabilities ---end
            getINTLoyaltyAccounts({
                token:resString
            }).then((result) => {
                if (result != null && result != undefined) {
                    this.accountDetails = result;
                    this.loyaltyAccountData = result.loyaltyAccountData;
                    this.catCardAccountData = result.catCardAccountData;
                    this.sumOfAvailableCatCredits = result.sumOfAvailableCatCredits;
                    this.rewardContactEmail = result.contactEmail;
                    this.currencyIsoCodeValue = this.loyaltyAccountData.CurrencyIsoCode;
                    this.loyaltyAccountSourceValue =this.loyaltyAccountData.SOURCE__c;
                    this.blockRedemption=result.blockRedemption;
                    this.daysToBlockRedeem = result.daysToBlockRedeem;
                    //
                    this.currentTierName = result.tierInfo.currentTierName;
                    this.currentTierSpend = result.tierInfo.currentTierSpend;
                    this.currentPartsMachine = result.tierInfo.purchasedParts;
                    this.toNextTierSpend = result.tierInfo.toNextTierSpend;
                    this.isManagedTier = result.tierInfo.isManagedTier;
                    
                       
                  
        
                    //                        
                    if (this.refreshRewardsBalance) {
                        this.refreshRewardsBalance = false;
                        this.template.querySelector('c-gc-_-r-r-_-rewards-redeem-amount').reload(result.loyaltyAccountData, result.catCardAccountData);
                        this.template.querySelector('c-gc-_-r-r-_-rewards-cat-prepaid-credits-total').reload(result.sumOfAvailableCatCredits, this.currencyIsoCodeValue);
                    }
                    
                    if(result.blockRedemption){
                        this.checkPastDue = true;
                    }
                    this.getCountryInfoMetadata();
                } else {
                    // [SB]: Still need to render
                    this.isLoaded = true;
                }
            }).catch((error) => {
                this.isLoaded = true;
            });
        }).catch((err)=>{
            this.isLoaded = true;
        })
    }

    // Get Rewards Balance by card number
    getRewardsBalanceByCard() {
        //console.log('Inside getRewardsBalanceByCard');
        if (this.catCardAccountData.length > 0) {
            //console.log('Had Cat Card');
            const sumOfRewardsBalanceFromSF = this.catCardAccountData.reduce((n, {Rewards_Balance__c}) => n + parseFloat(Rewards_Balance__c), 0);
           // console.log("[SB] Sum of Cat Card Rewards Balance from Salesforce = ", sumOfRewardsBalanceFromSF);
           // console.log("[SB] Getting Rewards Balance by Card number from Web service");
            this.catCardRewardsBalances = [];  // must reset this
            for (let i = 0; i < this.catCardAccountData.length; i++) {
                // Commented for US-51655 security vulnerabilities--> start
                const linkCatCardData = {
                    cardNum: this.catCardAccountData[i].CCAN__c
                    };

                    this.linkCatCardData = btoa(JSON.stringify(linkCatCardData));
                    //console.log('Calling for getRewardsBalance');
                    // Call Apex controller method to link contract
                    if (this.isFiServEnabled) {
                        this.displayRewardsBalance(0);
                    } else {
                            getsignedEncryption({
                            token: this.linkCatCardData
                            })
                            .then((result) => {
                            this.encryptedData = result; // Store the result in a variable
                            // this.showSpinner();
                                getRewardsBalance({
                                token: this.encryptedData
                                })
                    // Commented for US-51655 security vulnerabilities--> end

                    .then((result) => {
                        if (result != null && result != undefined) {
                            //console.log('getRewardsBalance called');
                            if (result.isSuccess) {
                                //console.log('getRewardsBalance succeeded');
                                if (result.resp != null && result.resp != undefined) {
                                    const rewardsBalance = (result.resp.rewardsBalance !== undefined) ? parseInt(result.resp.rewardsBalance.available.value) : 0;
                                // console.log("[SB] Rewards Balance: ", rewardsBalance);
                                    if (isNaN(rewardsBalance)) {
                                        this.catCardRewardsBalances.push(0);
                                    } else {
                                        this.catCardRewardsBalances.push(rewardsBalance);
                                    }
                                }
                            } else {
                            //console.log("[SB] Gc_RR_RewardsRedeemMain: Unsuccessful response in getRewardsBalance: " + result.message);
                                this.catCardRewardsBalances.push(0);  // Double-check if this is ok for unsuccessful response
                                if (!this.rewardsTemporarilyUnavailable) {
                                    this.rewardsTemporarilyUnavailable = true;
                                    const evt = new ShowToastEvent({
                                        message: result.message,
                                        variant: "error",
                                        mode: "sticky"
                                    });
                                    this.dispatchEvent(evt);
                                }
                            }
                        }
                        if (this.catCardAccountData.length == this.catCardRewardsBalances.length) {
                            const sumOfRewardsBalanceFromWeb = this.catCardRewardsBalances.reduce((a, b) => a + b, 0);
                            //console.log('displayRewardsBalance called with web balance');
                            this.displayRewardsBalance(sumOfRewardsBalanceFromWeb);
                        }
                    })
                    .catch((error) => {
                    // console.log("[SB] Error in getRewardsBalance");
                       this.isLoaded = true;
                    });
                            })
                            // Commented for US-51655 security vulnerabilities--> start
                            .catch((error) => {
                            // this.showErrorToast(error.message);
                            // this.hideSpinner();
                            });
                            // Commented for US-51655 security vulnerabilities--> end   

                }
            }
        } else {
            //console.log('displayRewardsBalance called with 0 web balance');
            this.displayRewardsBalance(0);
        }
    }

    displayRewardsBalance(sumOfRewardsBalanceFromWeb) {
       //console.log("[SB] Sum of Cat Card Rewards Balance from Web Service = ", sumOfRewardsBalanceFromWeb);
        let totalRewardsBalance = sumOfRewardsBalanceFromWeb;
        if (this.loyaltyAccountData != null) {
            this.accName = this.loyaltyAccountData.Name;
            const loyaltyTotalRewardsBalance = this.loyaltyAccountData.RR_Total_Cat_Rewards_Balance__c;
            if (loyaltyTotalRewardsBalance != undefined && loyaltyTotalRewardsBalance != null) {
                totalRewardsBalance += parseInt(loyaltyTotalRewardsBalance);
            
            }
        }
        if (!this.rewardsTemporarilyUnavailable) {
            this.rewardsBalanceValue = totalRewardsBalance;
            
            
        }
        if (this.sumOfAvailableCatCredits != undefined && this.sumOfAvailableCatCredits != null) {
            this.catCreditsBalanceValue = this.sumOfAvailableCatCredits;
            
        }
        this.isLoaded = true;
        if(this.loyaltyAccountData.SOURCE__c != 'AU_LTY'){
            let tempDataTier = this.summaryTierData;
            tempDataTier[0].subHeader = this.currentTierName;
            this.currentTierSpend = this.currentTierSpend ?? 0;
            tempDataTier[0].currentTierSpend = parseFloat(this.currentTierSpend.toFixed(2));
            tempDataTier[0].toNextTierSpend =  this.toNextTierSpend;  
            tempDataTier[0].isbronze = (this.currentTierName === 'BRONZE');
            tempDataTier[0].issilver = (this.currentTierName === 'SILVER');
            tempDataTier[0].isgold = (this.currentTierName === 'GOLD');
            tempDataTier[0].isplatinum = (this.currentTierName === 'PLATINUM');
            tempDataTier[0].isManagedTier = this.isManagedTier;
            tempDataTier[0].IsBarVisible = (this.currentTierName === 'MANAGED') ? false : true;
            tempDataTier[0].nextThresholdSpend = parseFloat((this.toNextTierSpend - this.currentTierSpend).toFixed(2));
            tempDataTier[1].amount = this.currencyFormat(parseFloat(this.catCreditsBalanceValue));
            tempDataTier[1].underLabel =this.currencyIsoCodeValue;
            tempDataTier[0].nextThresholdSpend = this.currencyFormat(tempDataTier[0].nextThresholdSpend);
            tempDataTier[0].currentTierSpend =   this.currencyFormat(tempDataTier[0].currentTierSpend);
            tempDataTier[0].toNextTierSpend = this.currencyFormat(tempDataTier[0].toNextTierSpend); 
            
            if (tempDataTier[0].isbronze) {
            tempDataTier[0].subHeader = TierBronzeName;
            } else if (tempDataTier[0].issilver) {
            tempDataTier[0].subHeader = TierSilverName;
            } else if (tempDataTier[0].isgold) {
            tempDataTier[0].subHeader = TierGoldName;
            this.currentPartsMachine = this.currentPartsMachine ?? 3;
            const label = this.labelsRR.BUY3NEW || '';
            this.currentPartsMachine = label.replace('{0}',  this.currentPartsMachine);
            tempDataTier[0].currentPartsMachine = this.currentPartsMachine ;  
            } else if (tempDataTier[0].isplatinum) {
            tempDataTier[0].subHeader = TierPlatinumName;
            }

            this.tierLevelLoad   = true;
            if(this.currentTierName != 'MANAGED'){
                if(this.currentTierName === 'PLATINUM'){
                    this.progressBarfill = '--pct:' + 100 + '; --bar-h:20px;'; 
                    this.isMaxTier = true;
                } else {
                    const spend = Number(this.currentTierSpend ?? 0);
                    const toNext = Number(this.toNextTierSpend ?? 0);
                    /*if (!isFinite(toNext) || toNext <= 0) {
                    return 70;
                    }*/
                    const raw = (spend / toNext) * 100;
                    //const clamped = Math.max(30, Math.min(70, raw));
                    this.progressPct = Math.round(raw * 100) / 100; // 
                    this.progressBarfill = '--pct:' + this.progressPct + '; --bar-h:20px;';
                    
                }
            }
        } else{
            this.summaryTierData.splice(0,1);
            
            let tempDataTier = this.summaryTierData[0];
            this.tierLevelLoad = true;
            tempDataTier.amount = this.currencyFormat(parseFloat(this.catCreditsBalanceValue));
            tempDataTier.underLabel = this.currencyIsoCodeValue;
        }
    }
    currencyFormat(amount) {
        return Number(amount).toLocaleString(
            this.userLocaleSidKey,
            { style: 'currency', currency: this.currencyIsoCodeValue, currencyDisplay: 'code' }
        ).replace(this.currencyIsoCodeValue, '').trim();
    }


    showToast(message, variant) {
        const evt = new ShowToastEvent({
            message: message,
            variant: variant,
            mode: "pester"
        });
        this.dispatchEvent(evt);
    }
    // Added for 59295
    getCountryInfoMetadata() { 
        if (!this.loyaltyAccountSourceValue) {
            return;
        }
        rewardConfigsData({country: this.loyaltyAccountSourceValue.substring(0, 2)})
        .then((result) => {
            this.isShowMarketingMessage = !result.GC_RR_Hide_Marketing_Message__c;
            this.isFiServEnabled = result.FiServ_Enabled__c;
            this.isCVREnabled = result.CVR_2_0_Enabled__c;
            this.getRewardsBalanceByCard();
        })
        .catch((error) => {
        })
        
    }

    /*rr_button_link() {        
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: 'https://www.cat.com/en_AU/support/dealer-network.html'
            }
        });
	}*/
    rr_button_link() {
        try{
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: 'https://parts.cat.com/en/catcorp'
                }
            });
        }catch(e){
        }
    }
}