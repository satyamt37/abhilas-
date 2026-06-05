import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin  } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import RewardsUnavailableLabel from '@salesforce/label/c.GC_RR_RewardsTemporarilyUnavailable';
import RewardsBalanceLabel from '@salesforce/label/c.GC_CA_RewardsBalance';
import PointsBalanceLabel from '@salesforce/label/c.GC_RR_RewardsPointsBalance';
import PointsBalanceUnderLabel from '@salesforce/label/c.GC_RR_PointsBalanceUnderLabel';
import RedeemLinkLabel from '@salesforce/label/c.GC_RR_Redeem_Points';
import CatCreditsLabel from '@salesforce/label/c.GC_CA_CatPrepaidCredits';
import CatCreditsBalanceLabel from '@salesforce/label/c.GC_RR_CatCreditsBalanceLabel';
import CatCreditsUnderLabel from '@salesforce/label/c.GC_RR_CatCreditsUnderLabel';
import DetailsLinkLabel from '@salesforce/label/c.GC_RR_View_Certificates';
import ViewCresditsLabel from '@salesforce/label/c.GC_RR_ViewCredits';

import RewardsBalanceInfoHeader from '@salesforce/label/c.GC_RR_RewardsBalanceInfoHeader';
import RewardsBalanceInfoBody from '@salesforce/label/c.GC_RR_RewardsBalanceInfoBody';
import CatCreditsInfoHeader from '@salesforce/label/c.GC_RR_CatCreditsInfoHeader';
import CatCreditsInfoBody from '@salesforce/label/c.GC_RR_CatCreditsInfoBody';

import Rewards_Tiles1 from '@salesforce/label/c.GC_RR_Rewards_Tiles1';
import program_overview from '@salesforce/label/c.GC_RR_Program_Overview'; 
import cat_com_rewarded from '@salesforce/label/c.cat_com_get_rewarded';
import Rewards_Earn1 from '@salesforce/label/c.GC_RR_Rewards_Tile_Earn1'; 
import Rewards_Earn2 from '@salesforce/label/c.GC_RR_Rewards_Tile_Earn2'; 
import Rewards_Join1 from '@salesforce/label/c.GC_RR_Rewards_Tile_Join1'; 
import Rewards_Join2 from '@salesforce/label/c.GC_RR_Rewards_Tile_Join2'; 
import Rewards_Redeem1 from '@salesforce/label/c.GC_RR_Rewards_Tile_Redeem1'; 
import Rewards_Redeem2 from '@salesforce/label/c.GC_RR_Rewards_Tile_Redeem2'; 
import Rewards_Redeem3 from '@salesforce/label/c.GC_RR_Rewards_Tile_Redeem3';
import Rewards_ErrorPage1 from '@salesforce/label/c.GC_RR_Rewards_ErrorPage1';
import Rewards_ErrorPage2 from '@salesforce/label/c.GC_RR_Rewards_ErrorPage2';

import pointsLabel from '@salesforce/label/c.GC_RR_Points_Label';
import currencyLabel from '@salesforce/label/c.GC_RR_Currency_Label';
import use_cat_credits_label from '@salesforce/label/c.GC_RR_Use_Your_Cat_Label';
import buy_genuine_label from '@salesforce/label/c.GC_RR_Buy_Genuine_Cat_Label';
import getCatPartsLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxLabel';
import partsPurchaseLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxUnderLabel';
import CatCreditsGoverningRuleLabel from '@salesforce/label/c.GC_CP_CatCreditsGoverningRuleLabel';
import parts_cat_com from '@salesforce/label/c.gc_RR_Parts_Cat_com';
import login_register from '@salesforce/label/c.GC_RR_Login_Register_Btn';
import findDealerLink1 from '@salesforce/label/c.GC_CP_FindDealerLink1';
import findDealerLink2 from '@salesforce/label/c.GC_CP_FindDealerLink2';

import Rewards_Enroll from '@salesforce/label/c.Enroll';

// New UI/UX Labels
import rewardsAuxText from '@salesforce/label/c.GC_RR_Rewards_Summary_Aux_Text';
import catVantageSignUp from '@salesforce/label/c.GC_RR_Cat_Vantage_Signup';
import signUpButton from '@salesforce/label/c.GC_RR_Signup_Button';
import signUpPopUpText from '@salesforce/label/c.GC_RR_SignUp_PopUp_Text';
import confirmSignUp from '@salesforce/label/c.GC_RR_Confirm_Signup';
import submitButton from '@salesforce/label/c.GC_RR_Submit';
import signupCheckboxLabel from '@salesforce/label/c.GC_RR_Signup_Checkbox_label';
import signupNameInput from '@salesforce/label/c.GC_RR_Signup_Name_Input';
import signupLastNameInput from '@salesforce/label/c.GC_RR_Signup_Lastname_Input';
import signupEmailInput from '@salesforce/label/c.GC_RR_Signup_Email_Input';
import signupCheckboxHelpText from '@salesforce/label/c.GC_RR_Signup_Checkbox_Help_Text';
import signedAlreadyToast from '@salesforce/label/c.GC_RR_Already_Signed_Toast';
import singingToast from '@salesforce/label/c.GC_RR_Signing_Toast';
import singingErrorToast from '@salesforce/label/c.GC_RR_Signing_Error_Toast';
import AutoRedeemptionMessage from '@salesforce/label/c.GC_RR_AutoRedeemptionMsg';
import GetRewardedLink from '@salesforce/label/c.GC_RR_GetRewardedLink';

// POP-UP Apex Methods 
import getUserSignUpData from "@salesforce/apex/GC_RR_RewardsSummaryController.getUserSignUpInfo";
import signUpProccess from "@salesforce/apex/GC_RR_RewardsSummaryController.signUpProccess";
// Commented for US-51655 security vulnerabilities--> start
import getsignedEncryption from "@salesforce/apex/MCF_EncryptionUtility.getsignedEncryption";
// Commented for US-51655 security vulnerabilities--> end

//INT Apex Methods
import isINTCountry from '@salesforce/apex/GC_RR_RewardRedeemController.isINTCountry';
import getDisablePCCBanner from '@salesforce/apex/GC_RR_RewardsSummaryController.getDisablePCCBanner';

import getLoyaltyAccounts from "@salesforce/apex/GC_RR_RewardsSummaryController.getLoyaltyAccountData";
import getLoyaltyAccountDataMX from "@salesforce/apex/GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX";
import getRewardsBalance from "@salesforce/apex/GC_RR_RewardRedeemController.getRewardsBalance";
import rewardConfigsData from "@salesforce/apex/GC_RR_RewardsSummaryController.rewardConfigsData";
import getAutoRRStatus from "@salesforce/apex/GC_RR_RewardsSummaryController.getAutoRedeemptionStatus";
import getTierInformation from "@salesforce/apex/GC_RR_RewardsSummaryController.getTierInformation";


import rewards_earn from "@salesforce/resourceUrl/GC_RR_Rewards_Earn"; 
import rewards_redeem from "@salesforce/resourceUrl/GC_RR_Rewards_Redeem"; 
import rewards_join from "@salesforce/resourceUrl/GC_RR_Rewards_Join";
import redeem_cvr from "@salesforce/resourceUrl/GC_RR_Redeem_CVR";

import USER_ID from '@salesforce/user/Id';
import USER_CONTACT_ID from '@salesforce/schema/User.ContactId';
import USER_LOCALE_SID_KEY from '@salesforce/schema/User.LocaleSidKey';
import USER_PORTAL_COUNTRY from '@salesforce/schema/User.Portal_Country__c';

import catCreditsBoxLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxLabel';
import catCreditsBoxUnderLabel from '@salesforce/label/c.GC_CP_CatCreditsBoxUnderLabel';
import findDealerLabel from '@salesforce/label/c.GC_CP_FindDealerLabel';
//import CatCreditsGoverningRuleLabel from '@salesforce/label/c.GC_CP_CatCreditsGoverningRuleLabel';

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
import tierTableFrCa from "@salesforce/resourceUrl/GC_RR_TIER_TABLE_FR_CA";
import tierTableMxEn from "@salesforce/resourceUrl/GC_RR_TIER_TABLE_MX_EN";
import tierTableMXEs from "@salesforce/resourceUrl/GC_RR_TIER_TABLE_MX_ES";
import MEMBERSHIPTIER from '@salesforce/label/c.GC_RR_MEMBERSHIP_TIER';
import SPENDADITIONAL from '@salesforce/label/c.GC_RR_SPEND_ADITIONAL';
import BUY1NEW from '@salesforce/label/c.GC_RR_BUY_1NEW';
import BUY3NEW from '@salesforce/label/c.GC_RR_BUY_3NEW';
import GC_Or from '@salesforce/label/c.GC_RR_OR';
import NEXT_TIER from '@salesforce/label/c.GC_RR_NEXT_TIER';
import MANAGETIER_TEXT1 from '@salesforce/label/c.GC_RR_MANAGETIER_TEXT1';
import MANAGETIER_TEXT2 from '@salesforce/label/c.GC_RR_MANAGETIER_TEXT2';
import TierBronzeName from '@salesforce/label/c.GC_RR_TierBronzeName';
import TierSilverName from '@salesforce/label/c.GC_RR_TierSilverName';
import TierGoldName from '@salesforce/label/c.GC_RR_TierGoldName';
import TierPlatinumName from '@salesforce/label/c.GC_RR_TierPlatinumName';
import OPENA from '@salesforce/label/c.GC_RR_OPEN_A';
import CATCOMERCIAL from '@salesforce/label/c.GC_RR_CAT_COMERCIAL';



// Commonly used constants
const OUTER_BOX_CLASS = "slds-box slds-p-around_medium slds-text-align_center";

export default class Gc_RR_RewardsSummaryDashboard extends NavigationMixin(LightningElement) {
    
    isSpinner = true;

    // Fields for current user
    userContactId = '';
    userLocaleSidKey = '';
    userPortalCountry = '';
    localsidkey = '';

    // Cat Card related APIs
    loyaltyAccountData = null;
    CurrencyIsoCode = null;
    catCardAccountData = [];
    catCardRewardsBalances = [];
    sumOfAvailableCatCredits = null;
    rewardsTemporarilyUnavailable = false;
    
    // loyalty Tier Information
    currentTierName = null;
    nextTierName = null;
    currentTierSpend = null;
    currentPartsMachine = null;
    isMaxTier = false;
    isManagedTier = false;
    toNextTierSpend = null;

    imagesRR = {
        rewards_earn,
        rewards_join,
        rewards_redeem,
        redeem_cvr
    };
    
    tierImages = {
        bronzeTierPng,
        bronzeNlTierPng,
        silverTierPng,
        silverNlTierPng,
        goldTierPng,
        goldNlTierPng,
        platinumTierPng,
        platinumNlTierPng,
        tierTable : tierTableEn
        
    };

    labelsRR = {
        program_overview,
        Rewards_Tiles1,
        cat_com_rewarded,
        Rewards_Earn1,
        Rewards_Earn2,
        Rewards_Join1,
        Rewards_Join2,
        Rewards_Redeem1,
        Rewards_Redeem2,
        Rewards_Redeem3,
        Rewards_Enroll,
        Rewards_ErrorPage1,
        Rewards_ErrorPage2,
        GetRewardedLink,
        getCatPartsLabel,
        partsPurchaseLabel,
        parts_cat_com,
        login_register,
        rewardsAuxText,
        catVantageSignUp,
        signUpButton,
        signUpPopUpText,
        confirmSignUp,
        submitButton,
        signupCheckboxLabel,
        signupNameInput,
        signupLastNameInput,
        signupEmailInput,
        signupCheckboxHelpText,
        CatCreditsGoverningRuleLabel,
        catCreditsBoxLabel,
        catCreditsBoxUnderLabel,
        findDealerLabel,
        ProgramSummaryCurrencyHelpText,
        MEMBERSHIPTIER,
        SPENDADITIONAL,
        BUY1NEW,
        BUY3NEW,
        GC_Or,
        NEXT_TIER,
        MANAGETIER_TEXT1,
        MANAGETIER_TEXT2,
        TierBronzeName,
        TierSilverName,
        TierGoldName,
        TierPlatinumName,
        OPENA,
        CATCOMERCIAL
        };
    
    AutoRedeemptionMsg = AutoRedeemptionMessage;

    // APIs for info popover
    sectionClass = 'slds-popover slds-nubbin_top slds-popover_small'; //slds-popover_full-width';
    sectionStyle = 'position: absolute;';
    showHeader = true;
    showPopover = false;
    
    
    @track barHeight = 20;
    @track progressPct = 30;
    @track progressBarfill = '--pct:30; --bar-h:20px;';
    @track RRSummaryPage;
    @track RRTilePage;
    @track RRErrorPage;
    @track RRMessagePage = false;
    @track showSignUpPopUp = false;
    @track popUpName = '';
    @track popUpLastName = '';
    @track popUpEmail = '';
    @track popUpId = '';
    @track popUpCheckbox = true;
    @track disableSubmitButton = false;
    @track AutoRedeemtionStatus;
    @track pccBannerDisabled = false;
    @track isFiservEnabled;
    @track isCVREnabled;
    @track isAustraliaCountry = false;
    parameters;

    @track summaryData = [
        {
            label: PointsBalanceLabel,
            subHeader: PointsBalanceUnderLabel,
            amount: 0,
            underLabel: pointsLabel,
            link: RedeemLinkLabel,
            handleClick: this.handleRedeem,
            showPopover: false,
            header: RewardsBalanceInfoHeader,
            body: RewardsBalanceInfoBody,
            outerBoxClass: "outer-box-rewards-balance " + OUTER_BOX_CLASS,
            amountTextClass: "amount-text"
        },
        {
            
            label: CatCreditsBalanceLabel,
            subHeader: CatCreditsUnderLabel,
            amount: '0',
            underLabel: this.CurrencyIsoCode,
            link: ViewCresditsLabel,
            handleClick: this.handleDetails,
            showPopover: false,
            header: CatCreditsInfoHeader,
            body: CatCreditsInfoBody,
            outerBoxClass: "outer-box-cat-credits " + OUTER_BOX_CLASS,
            amountTextClass: "amount-text"
        },
    ];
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
            currentPartsMachine: 3,
            toNextTierSpend: 0,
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
    @track summaryAUTierData = [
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
    buttomlabel = {
        GC_ViewDetails,
        GC_RR_Login_Register_Btn
    };

    // Fields for Rewards Redeem page
    rewardsRedeemUrl = 'gc-RR-Rewards';
    showRewardsRedeem = 'GC_RR_Rewards';
    
    //Internation User Check
    @track loadINTPage = false;
    @track isINTchecked = false;

    @wire(getRecord, {recordId: USER_ID, fields: [USER_LOCALE_SID_KEY, USER_CONTACT_ID, USER_PORTAL_COUNTRY]})
    wiredRecord({ error, data }) {
         if (data) {
            const localeFromApex = getFieldValue(data, USER_LOCALE_SID_KEY);
            const portalLocalFromApex = getFieldValue(data, USER_PORTAL_COUNTRY);
            if (localeFromApex != null) {
                this.localsidkey = localeFromApex;
                this.userLocaleSidKey = localeFromApex.replace('_', '-');
            }
            this.userPortalCountry = (portalLocalFromApex) ? portalLocalFromApex : '';
            this.userContactId = getFieldValue(data, USER_CONTACT_ID);
            this.checkPCCBannerEnabled();
            this.checkInternationCountryRecord();
            this.checkCountryConfig();
        }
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
                getDisablePCCBanner({
                token : resString
            }).then((result) => {
                if (result != null && result != undefined) {
                    this.pccBannerDisabled = result;
                }
            }).catch((error) => {
            });
        })
    }

 
     checkInternationCountryRecord(){
        let accountId =null;
        if (this.parameters) {
            if (this.parameters.id) {
                accountId = this.parameters.id;
            }
        }
         isINTCountry({
             userPortalCountry : this.userPortalCountry,
             accID : accountId 
         })
         .then((result) => {
             if (result != null && result != undefined) {
                 this.loadINTPage = result.GC_RR_CVR_International__c;
                 this.isINTchecked = true;
                if (this.userContactId != null) {
                    this.getAutoRedeemptionData();
                    this.getAccountData();
                    this.getTierAccountData();
                } 
             }
         })
         .catch((error) => {
            
         });
     }

    checkCountryConfig(){
        rewardConfigsData({country: this.userPortalCountry})
        .then((result) => {
            this.isFiservEnabled = result.FiServ_Enabled__c;
            this.isCVREnabled = result.CVR_2_0_Enabled__c;
            
        })
        .catch((error) => {
        })
    }

    connectedCallback() {
        this.parameters = this.getQueryParameters();
        //this.getAccountData();
    }

    getAutoRedeemptionData(){
        getAutoRRStatus()
        .then((result) => {
            if (result != null && result != undefined) {
                this.AutoRedeemtionStatus = result;
            }
        })
        .catch((error) => {
            
        });
    }
    
    getAccountData() {
        if(!this.loadINTPage){
            // Commented for US-51655MM security vulnerabilities ---start
            const getLoyaltyAccountsObj={
                accountID : '', // Empty, but it will be queried from Contact
                contactID : this.userContactId
            }
            const rawDataForToken = btoa(JSON.stringify(getLoyaltyAccountsObj));
            // this.showSpinner();
            getsignedEncryption({
              token: rawDataForToken
            }).then((resString)=>{
            // Commented for US-51655 security vulnerabilities ---end

                getLoyaltyAccounts({
                    token:resString
                }).then((result) => {
                    if (result != null && result != undefined) {
                        this.loyaltyAccountData = result.loyaltyAccountData;
                        this.catCardAccountData = result.catCardAccountData;
                        this.CurrencyIsoCode = result.loyaltyAccountData.CurrencyIsoCode;
                        this.sumOfAvailableCatCredits = result.sumOfAvailableCatCredits;
                        this.currentTierName = result.tierInfo.currentTierName;
                        this.currentTierSpend = result.tierInfo.currentTierSpend;
                        this.currentPartsMachine = result.tierInfo.purchasedParts;
                        this.toNextTierSpend = result.tierInfo.toNextTierSpend;
                        this.isManagedTier = result.tierInfo.isManagedTier;
                        // Call Web Service only unless the status of Loyalty account is 'Inactive'
                        if (this.loyaltyAccountData != null && this.loyaltyAccountData.RR_Loyalty_Account_Status__c != 'Inactive') {
                            this.getRewardsBalanceByCard();
                            if(this.loyaltyAccountData.source__c == 'AU_LTY'){
                                this.isAustraliaCountry = true;
                            }
                        } else {
                            // This will not do much if we are showing Error page
                            this.displayRewardsBalance(0);
                        }

                    } else {
                        // [SB]: Still need to render
                        this.isSpinner = false;
                    }
                    this.setPage();
                }).catch((error) => {
                    this.isSpinner = false;
                    this.setPage();
                });
            }).catch(()=>{
                this.isSpinner = false;
                this.setPage();
            })    
        }else{
            // Commented for US-51655MM security vulnerabilities ---start
            const getLoyaltyAccountsObj={
                accountID : '',  // Empty, but it will be queried from Contact
                contactID : this.userContactId
            }
            const rawDataForToken = btoa(JSON.stringify(getLoyaltyAccountsObj));
            // this.showSpinner();
            getsignedEncryption({
              token: rawDataForToken
            }).then((resString)=>{
                getLoyaltyAccountDataMX({
                    token: resString
                }).then((result) => {
                    if (result != null && result != undefined) {
                        this.loyaltyAccountData = result.loyaltyAccountData;
                        this.catCardAccountData = result.catCardAccountData;
                        this.CurrencyIsoCode = result.loyaltyAccountData.CurrencyIsoCode;
                        this.sumOfAvailableCatCredits = result.sumOfAvailableCatCredits;
                        this.currentTierName = result.tierInfo.currentTierName;
                        this.currentTierSpend = result.tierInfo.currentTierSpend;
                        this.currentPartsMachine = result.tierInfo.purchasedParts;
                        this.toNextTierSpend = result.tierInfo.toNextTierSpend;
                        this.isManagedTier = result.tierInfo.isManagedTier;
                         
                        // Call Web Service only unless the status of Loyalty account is 'Inactive'
                        if (this.loyaltyAccountData != null && this.loyaltyAccountData.RR_Loyalty_Account_Status__c != 'Inactive' && !this.isFiservEnabled) {
                            this.getRewardsBalanceByCard();
                        } else {
                            // This will not do much if we are showing Error page
                            this.displayRewardsBalance(0);
                        }
                            
                        //
                    } else {
                        // [SB]: Still need to render
                        this.isSpinner = false;
                    }
                    this.setPage();
                }).catch((error) => {
                    this.isSpinner = false;
                    this.setPage();
                });
            }).catch(()=>{
                this.isSpinner = false;
                this.setPage();
            })
        }
    }
    getTierAccountData() {
        if(!this.loadINTPage){
           
            
            //            this.loyaltyAccountData = result.loyaltyAccountData;
            
        }else{
            const rawDataForToken = btoa(JSON.stringify(getLoyaltyAccountsObj));
            if (this.loyaltyAccountData != null && this.loyaltyAccountData.RR_Loyalty_Account_Status__c != 'Inactive' && !this.isFiservEnabled) {
                            this.getRewardsBalanceByCard();
                        } else {
                            // This will not do much if we are showing Error page
                            this.displayRewardsBalance(0);
                        }
                    }
    }

encryptedData;
    // Get Rewards Balance by card number
    getRewardsBalanceByCard() {
        if (this.catCardAccountData.length > 0) {
            const sumOfRewardsBalanceFromSF = this.catCardAccountData.reduce((n, {Rewards_Balance__c}) => n + parseFloat(Rewards_Balance__c), 0);
            // TODO: Instead of outer loop, change getRewardsBalance to accept multiple card numbers
            for (let i = 0; i < this.catCardAccountData.length; i++) {
                    // Commented for US-51655 security vulnerabilities--> start
                    const linkCatCardData = {
                    cardNum: this.catCardAccountData[i].CCAN__c
                    };

                    this.linkCatCardData = btoa(JSON.stringify(linkCatCardData));
                   // Call Apex controller method to link contract
                        getsignedEncryption({
                        token: this.linkCatCardData
                        })
                        .then((result) => {
                        this.encryptedData = result; // Store the result in a variable
                        // this.showSpinner();
                            getRewardsBalance({
                            token: this.encryptedData
                            })
                        .then((result) => {
                            if (result != null && result != undefined) {
                                if (result.isSuccess) {
                                    if (result.resp != null && result.resp != undefined) {
                                        const rewardsBalance = (result.resp.rewardsBalance !== undefined) ? parseInt(result.resp.rewardsBalance.available.value) : 0;
                                        if (isNaN(rewardsBalance)) {
                                            this.catCardRewardsBalances.push(0);
                                        } else {
                                            this.catCardRewardsBalances.push(rewardsBalance);
                                        }
                                    }
                                } else {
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
                                this.displayRewardsBalance(sumOfRewardsBalanceFromWeb);
                            }
                        }).catch((error) => {
                            this.isSpinner = false;
                        }) ;
                        }).catch((error) => {
                        // this.showErrorToast(error.message);
                        // console.log('OUTPUT : ',JSON.stringify(););
                        // this.hideSpinner();
                        });   
                        
            }
            // Commented for US-51655 security vulnerabilities--> end
        } else {
            this.displayRewardsBalance(0);
        }
    }

    displayRewardsBalance(sumOfRewardsBalanceFromWeb) {
        let totalRewardsBalance = sumOfRewardsBalanceFromWeb;
        if (this.loyaltyAccountData != null) {
            const loyaltyTotalRewardsBalance = this.loyaltyAccountData.RR_Total_Cat_Rewards_Balance__c;
            if (loyaltyTotalRewardsBalance != undefined && loyaltyTotalRewardsBalance != null) {
                totalRewardsBalance += parseInt(loyaltyTotalRewardsBalance);
            }
        }
        let tempData = this.summaryData;
        tempData[1].underLabel = this.CurrencyIsoCode;

        if (this.rewardsTemporarilyUnavailable) {
            tempData[0].amount = RewardsUnavailableLabel;
            tempData[0].amountTextClass = "unavailable-text";
        } else {
            tempData[0].amount = Number(totalRewardsBalance).toLocaleString(this.userLocaleSidKey);
        
        }
        let sumOfCatCredits = 0;
        if (this.sumOfAvailableCatCredits != undefined && this.sumOfAvailableCatCredits != null) {
            sumOfCatCredits = this.sumOfAvailableCatCredits;
        }
        const formattedAmount = Number(sumOfCatCredits).toLocaleString(
            this.userLocaleSidKey,
            { style: 'currency', currency: this.CurrencyIsoCode, currencyDisplay: 'code' }
        );
        tempData[1].amount = formattedAmount.replace(this.CurrencyIsoCode, '').trim();
        this.summaryData = tempData;
        if(this.userPortalCountry != 'AU'){
            if(this.isCVREnabled){  
                this.summaryData.splice(0, 1);
            }
            let tempDataTier = this.summaryTierData;
            tempDataTier[0].subHeader = this.currentTierName ;
            this.currentTierSpend = this.currentTierSpend ?? 0;
            tempDataTier[0].currentTierSpend = parseFloat(Number(this.currentTierSpend.toFixed(2)));
            tempDataTier[0].toNextTierSpend =  this.toNextTierSpend;  
            tempDataTier[0].isbronze = (this.currentTierName === 'BRONZE');
            tempDataTier[0].issilver = (this.currentTierName === 'SILVER');
            tempDataTier[0].isgold = (this.currentTierName === 'GOLD');
            tempDataTier[0].isplatinum = (this.currentTierName === 'PLATINUM');
            tempDataTier[0].isManagedTier = this.isManagedTier;
            tempDataTier[0].IsBarVisible = (this.currentTierName === 'MANAGED') ? false : true;
            tempDataTier[0].nextThresholdSpend = parseFloat((this.toNextTierSpend - this.currentTierSpend).toFixed(2));
            tempDataTier[1].underLabel = this.CurrencyIsoCode;
            tempDataTier[0].isManagedTier = this.isManagedTier;
            tempDataTier[1].amount = formattedAmount.replace(this.CurrencyIsoCode, '').trim();
            tempDataTier[0].nextThresholdSpend = this.currencyFormat(tempDataTier[0].nextThresholdSpend);
            tempDataTier[0].currentTierSpend =   this.currencyFormat(tempDataTier[0].currentTierSpend);
            tempDataTier[0].toNextTierSpend = this.currencyFormat(tempDataTier[0].toNextTierSpend); 
            let tempDataTableTier = this.tierImages;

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
        
            if (this.userPortalCountry == 'MX') {
                if (this.userLocaleSidKey == 'es-MX') {
                    tempDataTableTier.tierTable = tierTableMXEs;
                }
                if (this.userLocaleSidKey == 'en-US') {
                    tempDataTableTier.tierTable = tierTableMxEn;
                }
            }
            if (this.userPortalCountry == 'CA') {
                if (this.userLocaleSidKey == 'fr-CA') {
                    tempDataTableTier.tierTable = tierTableFrCa;
                }
            }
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
                    this.progressPct = Math.round(raw * 100) / 100; 
                    this.progressBarfill = '--pct:' + this.progressPct + '; --bar-h:20px;';
                    
                }
            }
        } else{
            this.isAustraliaCountry = true;
            if(this.isCVREnabled){  
                this.summaryData.splice(0, 1);
            }
            this.summaryTierData.splice(0,1);
            let tempDataTier = this.summaryTierData;
            tempDataTier[0].amount = formattedAmount.replace(this.CurrencyIsoCode, '').trim();
            tempDataTier[0].underLabel = this.CurrencyIsoCode;
        }
        this.isSpinner = false;

    }
    currencyFormat(amount) {
        return Number(amount).toLocaleString(
            this.userLocaleSidKey,
            { style: 'currency', currency: this.CurrencyIsoCode, currencyDisplay: 'code' }
        ).replace(this.CurrencyIsoCode, '').trim();
    }
    
    
    handleRedeem() {
        this.gotoRewardsRedeem();
    }

    handleDetails() {
        this.gotoRewardsRedeem();
    }

    setPage() {
        if (this.loyaltyAccountData != null && this.loyaltyAccountData.RR_Loyalty_Account_Status__c == 'Active') {
            //this.RRSummaryPage = true;
            if(this.AutoRedeemtionStatus.AutoRedeemProcess__c == false){
                this.RRSummaryPage = true;
            }
            else{
                this.RRMessagePage = true;
            }
        } else if (this.loyaltyAccountData != null && this.loyaltyAccountData.RR_Loyalty_Account_Status__c == 'Inactive') {
            this.RRErrorPage = true;
        } else {
            this.RRTilePage = true;
        }
    }


    gotoRewardsRedeem() {
         
        if (this.loyaltyAccountData != null) {
            const accountId = this.loyaltyAccountData.Id;
            const accountNumberLastFourDigit = this.loyaltyAccountData.AccountNumber.replace(/\d(?=\d{4})/g, "");
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    pageName: this.rewardsRedeemUrl
                },
                state: {
                    show: this.showRewardsRedeem,
                    id: accountId,
                    accNo: accountNumberLastFourDigit
                }
            });
        } else {

        }
    }

    openPopover(event) {
        const buttonLabel = event.target.dataset.label;
        //const buttonElement = this.template.querySelector('[data-label="' + buttonLabel + '"]');
        let tempData = this.summaryData;
        tempData.forEach(function (summary) {
            if (summary.showPopover) {
                summary.showPopover = false;
            } else if (summary.label == buttonLabel) {
                summary.showPopover = true;
            }
        });
        this.summaryData = tempData;
        this.showPopover = this.summaryData.some(summary => summary.showPopover);
    }

    closePopover() {
        let tempData = this.summaryData;
        tempData.forEach(function (summary) {
            summary.showPopover = false;
        });
        this.summaryData = tempData;
        this.showPopover = false;
        this.dispatchEvent(new CustomEvent('close', {}));
    }

    rr_button_link() {
        let localsidekey = this.userLocaleSidKey;
        localsidekey = localsidekey.slice(0,2);
        
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: 'https://parts.cat.com/' +localsidekey+'/catcorp'
            }
        });
	}

    openPopUp() {
        getUserSignUpData().then((result)=>{
            let fullname = result[0].Name;
            this.popUpName = fullname.replace(result[0].LastName, '');
            this.popUpLastName = result[0].LastName;
            this.popUpEmail = result[0].Email;
            this.showSignUpPopUp = true;
        });
    }

    handlePopUpCheckboxChange(event) {
        this.popUpCheckbox = !this.popUpCheckbox;
        this.disableSubmitButton = !this.disableSubmitButton;
    }

    handleSubmit() {
        signUpProccess().then((result) => {
            if(result === 'Singned'){
                const evt = new ShowToastEvent({
                    message: signedAlreadyToast,
                    variant: "success",
                    mode: "pester"
                });
                this.dispatchEvent(evt);
            }
            else if(result === 'Singing'){
                const evt = new ShowToastEvent({
                    message: singingToast,
                    title: 'Success!',
                    variant: "success",
                    mode: "pester"
                });
                this.dispatchEvent(evt);
            } 
            else{
                const evt = new ShowToastEvent({
                    message: singingErrorToast,
                    variant: "error",
                    mode: "pester"
                });
                this.dispatchEvent(evt);
            }
        });
        this.closePopup();
    }

    closePopup() {
        this.showSignUpPopUp = false;
    }

    getQueryParameters() {
        let params = {};
        let search = encodeURI(location.search.substring(1));
    
        if (search) {
            params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
                return key === "" ? value : decodeURIComponent(value)
            });
        }
        return params;
    }

    fd_button_link() {
        let localsidkey = this.localsidkey;
		this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: findDealerLink1 + localsidkey + findDealerLink2
            }
        });
	}
    rr_detail_link() {
        this.gotoRewardsRedeem();
    }
    serializeSummaryTierData(items) {
        return items.map((item, idx) => ({
            label: item.label,
            subHeader: item.subHeader,
            amount: item.amount,
            underLabel: item.underLabel,
            link: item.link,
            showPopover: item.showPopover,
            header: item.header,
            body: item.body,
            outerBoxClass: item.outerBoxClass,
            amountTextClass: item.amountTextClass,
            IsBarVisible: item.IsBarVisible,
            currentTierSpend: item.currentTierSpend,
            currentPartsMachine: item.currentPartsMachine,
            toNextTierSpend: item.toNextTierSpend,
            isbronze: item.isbronze,
            issilver: item.issilver,
            isgold: item.isgold,
            isplatinum: item.isplatinum,
            isManagedTier: item.isManagedTier,
            managelabel: item.managelabel,
            isCatCreditsBalance: item.isCatCreditsBalance,
            action: idx === 0 ? 'redeem' : 'details'
        }));
    }


}