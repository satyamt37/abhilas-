import { LightningElement, wire, track } from 'lwc';
import { loadStyle } from "lightning/platformResourceLoader";
import gC_Ca_Css from "@salesforce/resourceUrl/GC_CA_CSS";
import { NavigationMixin } from "lightning/navigation";
import profile_label from "@salesforce/label/c.GC_ProfileLabel";
import submitButtonLabel from "@salesforce/label/c.GC_CA_SubmitLabel";
import complete_label from "@salesforce/label/c.GC_CompleteLabel";
import update_profile from "@salesforce/label/c.GC_UpdateProfileLabel";
import manage_preference from "@salesforce/label/c.GC_ManagePreferenceLabel";
import MFA_Settings_Label from "@salesforce/label/c.GC_EnableMFA";
import MFA_Settings_Tooltip_Label from "@salesforce/label/c.GC_EnableMFATooltip";
import MFA_Tooltip1 from "@salesforce/label/c.GC_MFA_Tooltip1";
import MFA_Tooltip2 from "@salesforce/label/c.GC_MFA_Tooltip2";
import MFA_Tooltip3 from "@salesforce/label/c.GC_MFA_Tooltip3";
import MFA_Logo from '@salesforce/resourceUrl/GC_MFA_Icon';
import Manage_Notifications_Logo from '@salesforce/resourceUrl/GC_Manage_Notifications_Logo';
import Update_Profile_Logo from '@salesforce/resourceUrl/GC_Update_Profile_Logo';
import formFactor from "@salesforce/client/formFactor";

import getUserData from "@salesforce/apex/GC_UserProfileViewIndicatorController.getUserInfo";
import getMFASettingsLink from "@salesforce/apex/GC_UserProfileViewIndicatorController.getMFASettingsLink";

export default class Gc_UserProfileViewIndicator extends NavigationMixin(LightningElement) {
    profilePercentCompleted;
    managePreferencePage="gc-preferencescenter";
    updateProfilePage="gc-usermaintenance";

    loginUserContactDetails=[];
    loginUserCountryDetails=[];
    showMFAIcon;
    showMFATooltip;
    @track tooltipGroup;

    userLables = {
        profile_label,
        submitButtonLabel,
        complete_label,
        update_profile,
        manage_preference,
        MFA_Settings_Label,
        MFA_Settings_Tooltip_Label
    }

    mfaLogoURL = `${MFA_Logo}#mfalogowithtooltip`;
    manageNotificationsLogoURL = `${Manage_Notifications_Logo}#managenotifications`;
    updateProfileLogoURL = `${Update_Profile_Logo}#updateprofile`;

    showTooltip = false;
    mfaSettingsLink;

    connectedCallback() {
        Promise.all([
            loadStyle(this, gC_Ca_Css + '/userprofile.css')
        ]).then(() => {
            // console.log( 'CSS loaded' );
        }).catch(error => {
            // console.log('CSS load error', error);
        });

        this.getUSerProfileData().then(() => {
            this.setMFATooltipLabel();
        });
    }

    //to get login user data
    getUSerProfileData() {
        return new Promise((resolve) => {
        getUserData({}).then((result) => {
            if (!result.isSuccess) {
                // console.log('result');
                // console.log(result);
                var contactData=result.user.Contact;
                this.profilePercentCompleted=contactData.GC_Total_Profile_Completion__c;
                this.loginUserContactDetails=result.user.Contact;
                this.loginUserCountryDetails=result.userCountry;
                this.showMFAIcon=this.loginUserCountryDetails.GC_Enable_MFA_Icon__c;
                this.showMFATooltip=this.loginUserCountryDetails.GC_Enable_MFA_Tooltip__c;
                this.tooltipGroup=this.loginUserCountryDetails.GC_MFA_Tooltip_Label_Group__c
                //console.log('tooltipGroup: '+this.tooltipGroup);
            }
             resolve(); // fulfill the promise once logic is done 
        }).catch((error) => {
            // console.log("Error in getUserData");
            // console.log(error);
        });
       
    });
    }

    setMFATooltipLabel() {
       // console.log('label 1: '+this.userLables.MFA_Settings_Tooltip_Label);
        switch (this.tooltipGroup) {
            case 'Tooltip 1':
                this.userLables.MFA_Settings_Tooltip_Label = MFA_Tooltip1;
                //console.log('label: '+this.userLables.MFA_Settings_Tooltip_Label);
                break;
            case 'Tooltip 2':
                this.userLables.MFA_Settings_Tooltip_Label = MFA_Tooltip2;
                break;
            case 'Tooltip 3':
                this.userLables.MFA_Settings_Tooltip_Label = MFA_Tooltip3;
                break;
        }
    }

    @wire(getMFASettingsLink)
    getMFASettingsLink({error, data}){
        if(data){
            this.mfaSettingsLink = data;
        } 
    }

    updateProfile(event) {
        event.preventDefault();
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                pageName: this.updateProfilePage
            }, state: {}
        });
    }

    managePreference(event) {
        event.preventDefault();
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                pageName: this.managePreferencePage
            }, state: {}
        });
    }

    navigateToMFASettings() {
        const config = {
            type: "standard__webPage",
            attributes: {
                url: this.mfaSettingsLink,
            },
        };
        this[NavigationMixin.Navigate](config);
    }

    mouseActionOnIcon(){
        if(formFactor === 'Large'){
            this.toggleToolTip();
        }
    }

    clickActionOnIcon(){
        if(formFactor !== 'Large'){
            this.toggleToolTip();
        }
    }

    toggleToolTip(){
        if(this.showTooltip){
            this.showTooltip = false;
        } else{
            this.showTooltip = true;
        }
    }
}