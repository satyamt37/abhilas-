import { LightningElement, api, track } from 'lwc';
import GC_Signed from '@salesforce/label/c.GC_Signed';
import GC_OCA_Pending from '@salesforce/label/c.GC_OCA_Pending';
import GC_OCA_CA_Status_InProgress from '@salesforce/label/c.GC_OCA_CA_Status_InProgress';
import GC_OCA_CA_Land_InProgressTagline from '@salesforce/label/c.GC_OCA_CA_Land_InProgressTagline';
import GC_OCA_Landing_Their_Turn from '@salesforce/label/c.GC_OCA_Landing_Their_Turn';
import GC_OCA_CA_Land_WaitingTagline from '@salesforce/label/c.GC_OCA_CA_Land_WaitingTagline';
import GC_OCA_CA_Land_WaitingTaglineTwo from '@salesforce/label/c.GC_OCA_CA_Land_WaitingTaglineTwo';
import GC_Status from '@salesforce/label/c.GC_Status';
import GC_OCA_Field_Label_EmailAddress from '@salesforce/label/c.GC_OCA_Field_Label_EmailAddress';
import GC_OCALand_ResendEmail from '@salesforce/label/c.GC_OCALand_ResendEmail';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import GC_ViewDetails from '@salesforce/label/c.GC_ViewDetails';
import GC_OCALand_ExpiredTagline from '@salesforce/label/c.GC_OCALand_ExpiredTagline';
import GC_OCAStatus_Expired from '@salesforce/label/c.GC_OCAStatus_Expired';
import GC_OCA_CA_Land_Decision_Title from '@salesforce/label/c.GC_OCA_CA_Land_Decision_Title';
import GC_OCA_CA_Land_Decision_Tagline from '@salesforce/label/c.GC_OCA_CA_Land_Decision_Tagline';
import GC_OCA_CA_Land_InReviewTagline from '@salesforce/label/c.GC_OCA_CA_Land_InReviewTagline';
import GC_OCAStatus_InProgress from '@salesforce/label/c.GC_OCAStatus_InProgress';
import GC_OCA_Land_WaitingTagline from '@salesforce/label/c.GC_OCA_Land_WaitingTagline';
import GC_OCA_Land_WaitingTagline_Two from '@salesforce/label/c.GC_OCA_Land_WaitingTagline_Two';
import GC_OCALand_InProgressTagline from '@salesforce/label/c.GC_OCALand_InProgressTagline';
import GC_Continue from '@salesforce/label/c.GC_Continue';
import GC_OCA_Land_Continue from '@salesforce/label/c.GC_OCA_Land_Continue';
import GC_OCA_Landing_Current_Progress from '@salesforce/label/c.GC_OCA_Landing_Current_Progress';
import GC_OCA_Landing_Action from '@salesforce/label/c.GC_OCA_Landing_Action';
import { NavigationMixin } from 'lightning/navigation';
import GC_CA_LastSavedLabel from '@salesforce/label/c.GC_CA_LastSavedLabel';
import GC_ReferenceNumLabel from '@salesforce/label/c.GC_ReferenceNumLabel';
import GC_OCAStatus_Primary_Application from '@salesforce/label/c.GC_OCAStatus_Primary_Application';
import GC_OCAStatus_Waiting from '@salesforce/label/c.GC_OCAStatus_Waiting';
import GC_OCAStatus_Waiting_AU from '@salesforce/label/c.GC_OCAStatus_Waiting_AU'; //US 71577
import GC_OCAStatus_Submitted from '@salesforce/label/c.GC_OCAStatus_Submitted';
import GC_OCAStatus_InReview from '@salesforce/label/c.GC_OCAStatus_InReview';
import GC_OCAStatus_Decision from '@salesforce/label/c.GC_OCAStatus_Decision';
import GC_OCA_ViewCardInfoLabel from '@salesforce/label/c.GC_OCA_ViewCardInfoLabel';
import GC_OCA_CA_Land_InProgressTaglineTwo_PartOne from '@salesforce/label/c.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne';
import getFieldAccountChanges from '@salesforce/apex/GC_OCALandingController.getFieldAccountChange';
import SERVICE_IMAGES from "@salesforce/resourceUrl/GC_OCA_Images";
import GC_OCA_Please from '@salesforce/label/c.GC_OCA_Please';
import GC_ClickHere from '@salesforce/label/c.GC_ClickHere';
import GC_OCA_Start_New_OCA from '@salesforce/label/c.GC_OCA_Start_New_OCA';
import GC_OCALand_ApplicationCancelationNotification from '@salesforce/label/c.GC_OCALand_ApplicationCancelationNotification';
import GC_OCALand_CancelApplication1 from '@salesforce/label/c.GC_OCALand_CancelApplication1';
import GC_OCALand_CancelApplication2 from '@salesforce/label/c.GC_OCALand_CancelApplication2';
import changeStatusOldOca from '@salesforce/apex/GC_OCALandingController.changeStatusOldOca';
import GC_OCALand_Delete_Application_Title from '@salesforce/label/c.GC_OCALand_Delete_Application_Title';
import GC_OCALand_Delete_Application from '@salesforce/label/c.GC_OCALand_Delete_Application';
import GC_OCALand_Take_Me_Back from '@salesforce/label/c.GC_OCALand_Take_Me_Back';
import GC_OCALand_Delete_Confirmation from '@salesforce/label/c.GC_OCALand_Delete_Confirmation';
import deleteApplication from '@salesforce/apex/GC_OCALandingController.deleteApplication';
import CreditApplication from '@salesforce/label/c.GC_CreditApplications';
import GC_OCA_CA_LandDual_InReviewTagline from '@salesforce/label/c.GC_OCA_CA_LandDual_InReviewTagline';
import GC_OCALandDual_WaitingStatus from '@salesforce/label/c.GC_OCALandDual_WaitingStatus';
import GC_OCA_CA_DualLand_Decision_Tagline from '@salesforce/label/c.GC_OCA_CA_DualLand_Decision_Tagline';
import  GC_OCA_CA_Land_Decision_TaglineDual from '@salesforce/label/c.GC_OCA_CA_Land_Decision_TaglineDual';
import  GC_OCA_CA_Land_InReviewTaglineDual from '@salesforce/label/c.GC_OCA_CA_Land_InReviewTaglineDual';
import  GC_OCA_DualCatCard_Decision_Tagline from '@salesforce/label/c.GC_OCA_DualCatCard_Decision_Tagline';
import  GC_OCA_CA_Land_Decision_TaglineDualCatCard from '@salesforce/label/c.GC_OCA_CA_Land_Decision_TaglineDualCatCard';
import GC_OCA_CatCard from '@salesforce/label/c.GC_OCA_CatCard'; // // 78187 AU story



import GC_OCA_Print_App_Button from '@salesforce/label/c.GC_OCA_Print_App_Button';
import generateOCALetter from '@salesforce/apex/GC_OCALandingController.generateOCALetter';
import getCardInfo from '@salesforce/apex/GC_OCALandingController.getCardInfo';

export default class gc_oca_CatCardLanding extends  NavigationMixin(LightningElement) {
    @api currentOCA; // Holds the current OCA object
    @api user; // Holds the current user information
    @api coOwners = []; // Tracks co-owners data
    @track columns = []; // Tracks columns configuration for data table
    @track progressStepper = []; // Tracks steps for progress tracking
    @track currentStep = 'In Review';
    @track currentIndex = 1;
    @track totalSteps;
    @track total;
    @track steps;
    @track index = 1;
    @track progressPercentage;
    @track currentApplicationStep;
    @track subtagline;
    @track currentApplicationStepCount;
    @track status;
    @track tagline;
    @track icon;
    @track buttonLabel;
    @track buttonVariant;
    @track buttonURL;
    @track showViewCardInfo = false;
    @track dualEnabled;
    @track isModalOpen =false;
    @track cardInfoObj = [];
    @track hasOCADual
    @track hasCatCard;
    serviceImageResourceTile2 = SERVICE_IMAGES+ '/images/credit-card.png';
    /* START 88540: Added for AU dual record type */
    equipmentActive = true;
    workToolsActive = true;
    partsServicesActive = true;
    ocaLocale = '';
    showCardSection = true;
    /* END 88540: Added for AU dual record type */


    continueApplication(event){
       

        try {
            var response;
            getFieldAccountChanges({ ocaId: this.currentOCA.Id  })
            .then(result => {
                response =  result;
            
                let url;
               
                 
                if (response.dualEnabled && response.ocaStartedAsDual == true) {
                    url = response.dualCatCardUrl;
                } else {
                    url = response.nonDualCatCardUrl;
                }

                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: url
                    }
                });
            })
            .catch(error => {
               // console.error('Error ', error);
            }); 

            this.currentApplicationStep = this.currentOCA.Last_Saved_Step__c;
            this.currentApplicationStepCount = this.currentOCA.OCA_Saved_State_Index_Number__c + 1;
        } catch (error) {
           // console.error('Error: ', error.body.message);
        }
    }

     get displayPrintAppButton(){
         const displayStatuses = [
            'Approved',
            'Declined',
            'Submitted',
            'Waiting on Co-Applicants',
            'DocuSign Pending',
            'DocuSign Submitted',
            'DocuSign Completed',
            'In Review',
            'Decision'
        ];

        if (displayStatuses.includes(this.currentOCA.Status__c)) {
            return true;
        } else {
            return  false;
        }
    }


    labels = {
        GC_OCA_CA_Land_Decision_TaglineDualCatCard,
        GC_OCAStatus_Primary_Application,
        GC_OCA_Landing_Current_Progress,
        GC_OCA_Landing_Action,
        GC_OCA_Land_Continue,
        GC_OCALand_InProgressTagline,
        GC_ReferenceNumLabel,
        GC_OCA_Print_App_Button,
        GC_OCA_Land_WaitingTagline,
        GC_OCA_Land_WaitingTagline_Two,
        GC_CA_LastSavedLabel,
        GC_OCA_CA_Land_InProgressTaglineTwo_PartOne,
        GC_OCAStatus_Waiting,
        GC_OCAStatus_Waiting_AU, //US 71577
        GC_OCAStatus_Submitted,
        GC_OCAStatus_InReview,
        GC_OCAStatus_Decision,
        GC_OCAStatus_InProgress,
        GC_OCALand_Delete_Application_Title,
    GC_OCALand_Delete_Application,
    GC_OCALand_Take_Me_Back,
    GC_OCALand_Delete_Confirmation,
        GC_Signed,
        GC_OCA_Pending,
        GC_OCA_CA_Status_InProgress,
        GC_OCA_CA_Land_InProgressTagline,
        GC_OCA_Landing_Their_Turn,
        GC_OCA_CA_Land_WaitingTagline,
        GC_OCA_CA_Land_WaitingTaglineTwo,
        GC_Status,
        GC_OCA_Field_Label_EmailAddress,
        GC_OCALand_ResendEmail,
        GC_ViewDetails,
        GC_OCALand_ExpiredTagline,
        GC_OCAStatus_Expired,
        GC_OCA_CA_Land_Decision_Title,
        GC_OCA_CA_Land_Decision_Tagline,
        GC_OCA_CA_Land_InReviewTagline,
        GC_Continue,
        GC_OCA_ViewCardInfoLabel,
        GC_OCA_Please,
    GC_ClickHere,
    GC_OCA_Start_New_OCA ,
    GC_OCALand_ApplicationCancelationNotification ,
    GC_OCALand_CancelApplication1 ,
    GC_OCALand_CancelApplication2,
    CreditApplication,
    GC_OCA_CA_LandDual_InReviewTagline,
    GC_OCA_CA_DualLand_Decision_Tagline,
    GC_OCALandDual_WaitingStatus,
    GC_OCA_CA_Land_Decision_TaglineDual,
    GC_OCA_CA_Land_InReviewTaglineDual,
    GC_OCA_DualCatCard_Decision_Tagline,
    GC_OCA_CatCard // 78187 AU story
    };

    connectedCallback() {
        /* START 88540: Updated logic for AU dual record type */
        this.equipmentActive = this.currentOCA.Equipment__c;
        this.workToolsActive = this.currentOCA.Work_Tools__c;
        this.partsServicesActive = this.currentOCA.Parts_Sevices__c;
        this.ocaLocale = this.currentOCA.OCA_Locale__c;
        /* END 88540: Updated logic for AU dual record type */

        this.dualEnabled = true;
        this.initializeSteps();
        this.initializeColumns();
        this.loadCardInfo();
        //this.updateCoOwners();

        if (this.currentOCA?.RecordType?.Name === 'Cat Card Record Type' || this.currentOCA?.RecordType?.Name === 'OCA Dual Record Type') {
            this.setDisplayTextForCatCardApplication();
        }
        if (this.currentOCA?.RecordType?.Name === 'Cat Card Record Type') {
            this.hasCatCard = true;
            this.hasOCADual = false;
        } else if (this.currentOCA?.RecordType?.Name === 'OCA Dual Record Type') {
            this.hasCatCard = false;
            this.hasOCADual = true;
            /* START 88540: Updated logic for AU dual record type */
            if(this.currentOCA.OCA_Locale__c.endsWith("_AU") && this.equipmentActive) {
                this.showCardSection = false;
            }
            if(this.currentOCA.OCA_Locale__c.endsWith("_AU") && (this.workToolsActive || this.partsServicesActive)) {
                this.showCardSection = true;
            }
            /* END 88540: Updated logic for AU dual record type */
        }
    }

    initializeSteps() {
        const status = this.currentOCA.Status__c;
        switch (status) {
            case 'Primary Application':
                this.steps = [
                    { name: this.labels.GC_OCAStatus_Primary_Application, component: 'Primary Application', completed: false, isActive: true }
                ];
                //US 71577
                if (this.coOwners.length > 0) {
                    this.steps.push({ name: this.labels.GC_OCAStatus_Waiting_AU, component: 'Waiting on Co-Applicants', completed: false, isActive: false });
                }
                this.steps.push(
                    { name: this.labels.GC_OCAStatus_InReview, component: 'In Review', completed: false, isActive: false },
                    { name: this.labels.GC_OCAStatus_Decision, component: 'Decision', completed: false , isActive: false}
                );
                break;
            case 'Waiting on Co-Applicants':
                this.steps = [
                    { name: this.labels.GC_OCAStatus_Primary_Application, component: 'Primary Application', completed: true, isActive: false }
                ];
                //US 71577
                if (this.coOwners.length > 0) {
                    this.steps.push({ name: this.labels.GC_OCAStatus_Waiting_AU, component: 'Waiting on Co-Applicants', completed: false, isActive: true });
                    this.steps.push(
                        { name: this.labels.GC_OCAStatus_InReview, component: 'In Review', completed: false, isActive: false },
                        { name: this.labels.GC_OCAStatus_Decision, component: 'Decision', completed: false , isActive: false}
                    );
                } else {
                    this.steps.push(
                        { name: this.labels.GC_OCAStatus_InReview, component: 'In Review', completed: false, isActive: true },
                        { name: this.labels.GC_OCAStatus_Decision, component: 'Decision', completed: false , isActive: false}
                    );
                }
                break;
            case 'In Review':
                this.steps = [
                    { name: this.labels.GC_OCAStatus_Primary_Application, component: 'Primary Application', completed: true, isActive: false }
                ];
                //US 71577
                if (this.coOwners.length > 0) {
                    this.steps.push({ name: this.labels.GC_OCAStatus_Waiting_AU, component: 'Waiting on Co-Applicants', completed: true, isActive: false });
                } 
                
                this.steps.push(
                    { name: this.labels.GC_OCAStatus_InReview, component: 'In Review', completed: false, isActive: true },
                    { name: this.labels.GC_OCAStatus_Decision, component: 'Decision', completed: false , isActive: false}
                );
                break;
            case 'Decision':
                this.steps = [
                    { name: this.labels.GC_OCAStatus_Primary_Application, component: 'Primary Application', completed: true, isActive: false }
                ];
                //US 71577
                if (this.coOwners.length > 0) {
                    this.steps.push({ name: this.labels.GC_OCAStatus_Waiting_AU, component: 'Waiting on Co-Applicants', completed: true, isActive: false });
                } 
                
                this.steps.push(
                    { name: this.labels.GC_OCAStatus_InReview, component: 'In Review', completed: true, isActive: false },
                    { name: this.labels.GC_OCAStatus_Decision, component: 'Decision', completed: false , isActive: true}
                );
                break;
        }

        this.total = this.steps.length - 1;
        this.index = this.steps.findIndex(e => e.component === this.currentOCA.Status__c);

        this.updateState(this.steps, this.index, this.total);
    }

    updateState(steps, index, total) {
        if (index !== -1) {
            this.currentStep = steps[index].component;
        }
        this.currentIndex = index;
        this.progressStepper = steps;
        if (index === total) {
            this.progressStepper[index].completed = true;
        }
        this.totalSteps = total;
        this.progressPercentage = (index / total) * 100;
    }

    getSignedString(isSigned) {
        return isSigned ? this.labels.GC_Signed : this.labels.GC_OCA_Pending;
    }
    get isVisible() {
        if(this.currentOCA != undefined ){
        return this.currentOCA.Status__c !== 'Expired' && this.currentOCA.Status__c !== 'Declined';
        } else{
            return true;
        }
    }

    get isWaitingOnCoApplicants(){
        if(this.currentOCA != undefined ){
            return this.currentOCA.Status__c == 'Waiting on Co-Applicants' ;
            } else{
                return true;
            }
    }

    get isPrimaryApplication() {
        return this.currentOCA.Status__c == 'Primary Application';
    }

    loadCardInfo() {
        getCardInfo({
            ocaId: this.currentOCA.Id
        })
        .then(result => {
            this.cardInfoObj = result;
            const todayDate = new Date();
            const formattedTodayDate = todayDate.toISOString().replace(/-/g, ' ');
                   
           if(result.isVisible == true && result.ocaLocale != 'en_AU' && formattedTodayDate < result.cardInfoDecisionDate && result.cardNameValue != '' && (result.status == 'Approved with Conditions' || result.status == 'Approved')) {	
                this.showViewCardInfo = true;
            }
            // Seperated for AU as part of story 75737
           if(result.isVisible == true && result.ocaLocale == 'en_AU' && (result.status == 'Approved with Conditions' || result.status == 'Approved'))
            {
                this.showViewCardInfo = true;  
            }
        })
        .catch(error => {
            this.showToast('Error', 'An error occurred while getting card info', 'error');
        });
    }

    initializeColumns() {
        this.columns = [
            { label: this.labels.GC_OCA_CoApplicants, fieldName: 'name', type: 'text', initialWidth: 100 },
            { label: this.labels.GC_OCA_Field_Label_EmailAddress, fieldName: 'Business_Email__c', type: 'email', editable: true, initialWidth: 150 },
            { label: this.labels.GC_Status, fieldName: 'signed', type: 'text', initialWidth: 75 },
            {
                type: 'button',
                sortable: false,
                initialWidth: 100,
                typeAttributes: {
                    label: this.labels.GC_OCALand_ResendEmail,
                    name: 'resend',
                    disabled: false,
                    variant: 'brand-outline',
                    title: this.labels.GC_OCALand_ResendEmail,
                    value: 'resend',
                    class: { fieldName: 'showButton' }
                }
            }
        ];
    }

    updateCoOwners() {
        const ocaOwners = this.currentOCA.coOwners;
        this.coOwners = ocaOwners.map(owner => {
            const coOwnerName = owner.Co_Applicant_Type__c === 'Business' ? owner.Business_Name__c : `${owner.First_Name__c} ${owner.Last_Name__c}`;
            const showButtonClass = owner.Signed__c ? 'slds-hide' : 'slds-show';
            const showEdit = owner.Signed__c ? 'disable' : 'enable';

            return {
                Id: owner.Id,
                name: coOwnerName,
                Business_Email__c: owner.Business_Email__c,
                actualBusinessEmail: owner.Business_Email__c,
                signed: this.getSignedString(owner.Signed__c),
                showButton: showButtonClass,
                showEdit: showEdit,
                iseditemailmode: false
            };
        });
    }

    updateDisplayText() {
        const status = this.currentOCA.Status__c;
        const isOwner = this.currentOCA.OwnerId === this.user.Id;
        const ocaDetailPage = `/online-credit-application/${this.currentOCA.Id}`;
        const ocaPage = '/gc-online-credit-application';
        const additionalOwnerPage = `/gc-oca-additional-owner-form?id=${this.currentOCA.Id}`;

        switch (status) {
            case 'Primary Application':
                this.setStatus({
                    status: this.labels.GC_OCA_CA_Status_InProgress,
                    tagline: this.labels.GC_OCA_CA_Land_InProgressTagline,
                    subtagline: this.labels.GC_OCA_CA_Land_InProgressTaglineTwo_PartOne,
                    icon: 'utility:note',
                    buttonLabel: this.labels.GC_Continue,
                    buttonVariant: 'brand',
                    buttonURL: ocaPage,
                    currentApplicationStep: this.currentOCA.Last_Saved_Step__c,
                    currentApplicationStepCount: this.currentOCA.OCA_Saved_State_Index_Number__c + 1
                });
                break;
            case 'Waiting on Co-Applicants':
                this.setStatus({
                    status: this.labels.GC_OCA_Landing_Their_Turn,
                    tagline: this.labels.GC_OCA_CA_Land_WaitingTagline,
                    subtagline: this.labels.GC_OCA_CA_Land_WaitingTaglineTwo,
                    icon: 'utility:approval',
                    buttonLabel: this.labels.GC_ViewDetails,
                    buttonVariant: 'brand',
                    buttonURL: isOwner ? ocaPage : additionalOwnerPage
                });
                break;
            case 'In Review':
                this.setStatus({
                    status: this.labels.GC_OCALandDual_WaitingStatus,
                    tagline: this.labels.GC_OCA_CA_LandDual_InReviewTagline,
                    
                    icon: 'utility:approval',
                    buttonLabel: this.labels.GC_ViewDetails,
                    buttonVariant: 'brand',
                    buttonURL: ocaDetailPage
                });
                break;
            case 'Decision':
                this.setStatus({
                    status: this.labels.GC_OCA_CA_Land_Decision_Title,
                    tagline: this.labels.GC_OCA_CA_Land_Decision_TaglineDualCatCard,
                    
                    icon: 'utility:success',
                    buttonLabel: this.labels.GC_ViewDetails,
                    buttonVariant: 'brand',
                    buttonURL: ocaDetailPage
                });
                break;
            case 'Expired':
                this.setStatus({
                    status: this.labels.GC_OCAStatus_Expired,
                    tagline: this.labels.GC_OCALand_ExpiredTagline,
                    icon: 'utility:clear',
                    buttonLabel: this.labels.GC_ViewDetails,
                    buttonVariant: 'neutral',
                    buttonURL: ocaDetailPage
                });
                break;
        }
    }

    setStatus({ status, tagline, subtagline, icon, buttonLabel, buttonVariant, buttonURL, currentApplicationStep, currentApplicationStepCount }) {
        this.status = status;
        this.tagline = tagline;
        this.subtagline = subtagline || '';
        this.icon = icon;
        this.buttonLabel = buttonLabel;
        this.buttonVariant = buttonVariant;
        this.buttonURL = buttonURL;
        if (currentApplicationStep !== undefined) {
            this.currentApplicationStep = currentApplicationStep;
        }
        if (currentApplicationStepCount !== undefined) {
            this.currentApplicationStepCount = currentApplicationStepCount;
        }
    }

    // new code for tag and subtag 
    setDisplayTextForCatCardApplication() {
        const ocaPage = `/gc-online-credit-application`;
        const additionalOwnerPage = `/gc-oca-additional-owner-form?id=${this.currentOCA.Id}`;
        const isOwner = this.currentOCA.OwnerId === this.user.Id;
        if (this.currentOCA.Status__c === 'Primary Application') {
            this.status = GC_OCA_CA_Status_InProgress;
            this.tagline = GC_OCA_CA_Land_InProgressTagline;
            this.subtagline = GC_OCA_CA_Land_InProgressTaglineTwo_PartOne; // Add any subtagline logic here
            this.icon = 'utility:note';
            this.buttonLabel = GC_Continue;
            this.buttonVariant = 'brand';
            this.buttonURL = ocaPage;
            this.currentApplicationStep = this.currentOCA.Last_Saved_Step__c;
            this.currentApplicationStepCount = this.currentOCA.OCA_Saved_State_Index_Number__c + 1;
        } else if (this.currentOCA.Status__c === 'Waiting on Co-Applicants') {
            this.status = GC_OCA_Landing_Their_Turn;
            this.tagline = GC_OCA_CA_Land_WaitingTagline;
            this.subtagline = GC_OCA_CA_Land_WaitingTaglineTwo; // Add any subtagline logic here
            this.icon = 'utility:approval';
            this.buttonLabel = GC_ViewDetails;
            this.buttonVariant = 'brand';
            this.buttonURL = isOwner ? ocaPage : additionalOwnerPage;
        }else if (this.currentOCA.Status__c === 'In Review'){
            this.status = this.labels.GC_OCALandDual_WaitingStatus;
            this.tagline = this.labels.GC_OCA_CA_LandDual_InReviewTagline;
            this.subtagline = ''; // Add any subtagline logic here        
            this.currentApplicationStep = this.currentOCA.Last_Saved_Step__c;
            this.currentApplicationStepCount = this.currentOCA.OCA_Saved_State_Index_Number__c + 1;

        // Add remaining status conditions...
     } else if (this.currentOCA.Status__c === 'Decision'){ 
        this.status = this.labels.GC_OCA_CA_Land_Decision_Title;
        this.tagline = this.labels.GC_OCA_CA_Land_Decision_TaglineDualCatCard;
        this.subtagline = ''; // Add any subtagline logic here        
        this.currentApplicationStep = this.currentOCA.Last_Saved_Step__c;
        this.currentApplicationStepCount = this.currentOCA.OCA_Saved_State_Index_Number__c + 1;

        }
   }
    viewCardInfo() {
        this.template.querySelector("c-card-modal").openModal();
    }

    handlePrintApp() {
        generateOCALetter({
            oca: this.currentOCA,
            locale: this.user.Portal_Language__c
        })
        .then((document) => {
            if (document.docPublicUrl) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: document.docPublicUrl
                    }
                }, true);   // true to open in a new tab
            } else {
                this.showToast('Error Message', 'Failed to Generate PDF, please try after sometime', 'error');
            }
        })
        .catch((error) => {
           // console.error('Error:', error);
            this.showToast('Error', 'An error occurred while generating the PDF', 'error');
        });
    }
     changeStatusOldOcaDual() {
        changeStatusOldOca({ ocaId: this.currentOCA.Id })
            .then(() => {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/gc-oca-tab'
                    }
                });
            })
            .catch(error => {
               //console.error('Error in changeStatusOldOca:', error);
            });
    }

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

     deleteOnlineCreditApp() {
        deleteApplication({ ocaId: this.currentOCA.Id })
            .then(response => {
                if (response.isSuccess) {
                    this.showToast('Success', response.message, 'success');
                    this[NavigationMixin.Navigate]({
                        type: 'standard__webPage',
                        attributes: {
                            url: '/gc-oca-tab'
                        }
                    });
                } else {
                    this.showToast('Error', response.message, 'error');
                }
            })
            .catch(error => {
               // console.error('Error in deleteApplication:', error);
                this.showToast('Error', 'An unknown error occurred', 'error');
            });
    }

      showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'pester'
        });
        this.dispatchEvent(event);
    }

}