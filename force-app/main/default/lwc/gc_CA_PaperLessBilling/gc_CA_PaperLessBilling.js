import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import CONTACT_ID from "@salesforce/schema/User.ContactId";
import USER_ID from "@salesforce/user/Id";
//Labels
import Enroll_Header from "@salesforce/label/c.Enroll";
import PaperLess_Header from "@salesforce/label/c.GC_PaperLess_heading";
import Paperless_Content1 from "@salesforce/label/c.GC_Paperless";
import Paperless_Content2 from "@salesforce/label/c.GC_Paperless_Content2";
import Paperless_AlreadyEnrolled from "@salesforce/label/c.GC_Paperless_AlreadyEnrolled";
import Paperless_Question from "@salesforce/label/c.GC_Paperless_Question";
import Contact_Us from "@salesforce/label/c.GC_paperless_Contactus";
import Paperless_AfterEnrollStatusMsg from "@salesforce/label/c.GC_Paperless_AfterEnrollStatusMsg";
import Paperless_AFterEnrollConfirmationMsg from "@salesforce/label/c.GC_Paperless_AFterEnrollConfirmationMsg";
import Paperless_HaveQuestion from "@salesforce/label/c.GC_Paperless_HaveQuestion";
import Paperless_Unenroll from "@salesforce/label/c.GC_Paperless_Unenroll";
import PaperlessBilling_Header from "@salesforce/label/c.GC_PaperlessBilling_Header";
import Paperless_SignupContent from "@salesforce/label/c.GC_Paperless_SignupContent";
import Paperless_TermsAndConditionsHeading from "@salesforce/label/c.GC_Paperless_TermsAndConditionsHeading";
import Paperless_EnrollBilling from "@salesforce/label/c.GC_Paperless_EnrollBilling";
import PaperLess_ConditionMsg from "@salesforce/label/c.GC_PaperLess_ConditionMsg";
import PaperLess_ConditionMsg3 from "@salesforce/label/c.GC_PaperLess_ConditionMsg3";
import PaperLess_ConditionMsg2 from "@salesforce/label/c.GC_PaperLess_ConditionMsg2";
import PaperLess_ConditionMsg4 from "@salesforce/label/c.GC_PaperLess_ConditionMsg4";
import PaperLess_ConditionMsg5 from "@salesforce/label/c.GC_PaperLess_ConditionMsg5";
import CancelLabel from "@salesforce/label/c.GC_POS_Cancel";
import SubmitLabel from "@salesforce/label/c.GC_CA_Submit";
import Paperless_SuccessToastMsgHeader from "@salesforce/label/c.GC_Paperless_SuccessToastMsgHeader";
import Paperless_SuccessToastMsg from "@salesforce/label/c.GC_Paperless_SuccessToastMsg";
import Paperless_ErrorToastMsgHeader from "@salesforce/label/c.GC_Paperless_ErrorToastMsgHeader";
import Paperless_ErrorToastMsg from "@salesforce/label/c.GC_Paperless_ErrorToastMsg";
import ManageNotifications from "@salesforce/label/c.GC_Paperless_manageNotifications";
//Apex Classes
//us-59546 starts
import enrollInPaperlessBilling from '@salesforce/apex/GC_PaperlessBillingEnrollmentController.enrollInPaperlessBilling';
import getEnrollmentStatus from '@salesforce/apex/GC_PaperlessBillingEnrollmentController.getEnrollmentStatus';
import { CurrentPageReference } from 'lightning/navigation';
//us-59546 ends

export default class Gc_CA_PaperLessBilling extends NavigationMixin(LightningElement) {

    customlables = {
        Enroll_Header, PaperLess_Header, Paperless_Content1, Paperless_Content2,
        Paperless_AlreadyEnrolled, Paperless_Question, Paperless_AfterEnrollStatusMsg,
        Paperless_AFterEnrollConfirmationMsg, Paperless_HaveQuestion, Paperless_Unenroll,
        PaperlessBilling_Header, Contact_Us, Paperless_SignupContent, Paperless_TermsAndConditionsHeading,
        Paperless_EnrollBilling, PaperLess_ConditionMsg, PaperLess_ConditionMsg2,
        PaperLess_ConditionMsg3, PaperLess_ConditionMsg4, CancelLabel, SubmitLabel,
        ManageNotifications, PaperLess_ConditionMsg5, Paperless_SuccessToastMsgHeader,
        Paperless_SuccessToastMsg, Paperless_ErrorToastMsgHeader, Paperless_ErrorToastMsg
    };
    openModal = false;
    isLoaded = true;
    afterEnroll = false;
    contactSupportPage = "contactsupport";
    manageNotificationspage = "gc-preferencescenter";
    isCheckboxChecked = false;
    SubmitBtnDisable = true;

    connectedCallback() {
        this.isLoaded = false;
    }

    /**US-59546 starts */
    contactId;
    accountId;
    @wire(getRecord, { recordId: USER_ID, fields: [CONTACT_ID] })
    user({ error, data }) {
        if (error) {
            //console.log("error:", JSON.stringify(error));
        } else if (data) {
            //console.log('user data', data);
            this.contactId = getFieldValue(data, CONTACT_ID);
        }
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference){
        if(currentPageReference){
            this.accountId = currentPageReference.state?.id;
        }
    }

    @wire(getEnrollmentStatus,{accountId: '$accountId'})
	wiredCases({data, error}){
        // console.log('accountId', this.accountId);
        // console.log('case status', data);
		if(data){
            this.afterEnroll = true;
        } else {
            this.afterEnroll = false;
        }
        this.isLoaded = true;
	}

    /**US-59546 ends */
    EnrollOpenModelPopUp(event) {
        this.isLoaded = false;
        this.openModal = true;
        this.isLoaded = true;

    }
    CancelBtn() {
        this.openModal = false;
    }
    isCheckBoxClicked(event) {
        this.isCheckboxChecked = event.target.checked;
        if (this.isCheckboxChecked) {
            this.SubmitBtnDisable = false;
        } else {
            this.SubmitBtnDisable = true;
        }
    }

    SubmitBtn() {
        this.isLoaded = false;
        enrollInPaperlessBilling({
            contactId: this.contactId,
            accountId: this.accountId
        }).then(result => {
            //console.log('case result '+result);
            this.isLoaded = true;
            let success = result;
            if (success == true) {
                this.openModal = false;
                this.afterEnroll = true;
                //to show success message
                const evt = new ShowToastEvent({
                    title: Paperless_SuccessToastMsgHeader,
                    message: Paperless_SuccessToastMsg,
                    variant: "success",
                    mode: "dismissible"
                });
                this.dispatchEvent(evt);

            }
            else {
                //showErrorToast(message)
                this.openModal = false;
                const evt = new ShowToastEvent({
                    title: Paperless_ErrorToastMsgHeader,
                    message: Paperless_ErrorToastMsg,
                    variant: "error",
                    mode: "dismissible"
                });
                this.dispatchEvent(evt);
            }
            // }


        })
    }
    contactuspage() {
        //console.log('contactsupporturl: ' + this.contactsupporturl);
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                pageName: this.contactSupportPage
            }
        });
    }
    mangeNotificationpage() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                pageName: this.manageNotificationspage
            }
        });

    }


}