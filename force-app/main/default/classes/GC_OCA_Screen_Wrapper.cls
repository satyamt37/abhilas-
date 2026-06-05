// Created by Santoshi for new prototype.
/*<!--
- @author  Perficient
- @date    17 Sep 2023
- @group 
-
- @description
- This Component is used for OCA CatCard Screen Wrapper class
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 13 JAN 2021     CAT FI Perficient(Santoshi Mishra)          Initial Creation 
-->*/
public with sharing class GC_OCA_Screen_Wrapper {
    public GC_OCA_Screen_Wrapper() {

    }
    public class PageData{
        @AuraEnabled
        public String screenName {get;set;}
        @AuraEnabled
        public Integer Sequence {get;set;}
        @AuraEnabled
        public String screenTitle {get;set;}
        @AuraEnabled
        public String objectApiName {get;set;}
        @AuraEnabled
        public String fieldApiName{get;set;}
        @AuraEnabled
        public String fieldValue {get;set;}
        @AuraEnabled
        public String fieldLabel {get;set;}
        @AuraEnabled
        public String recordId{get;set;}
        @AuraEnabled
        public Boolean displayDemographic{get;set;}
        @AuraEnabled
        public Boolean displayLandingPage{get;set;}
        @AuraEnabled
        public String countryCode{get;set;}
        @AuraEnabled
        public GC_OCA_DetailController.OCAInformationWrapper ocaWrapper {get;set;}
        @AuraEnabled
        public List<FieldData> fieldDisplayList {get;set;}
        @AuraEnabled
        public Online_Credit_Application__c ocaDataObj {get;set;}
        @AuraEnabled
        public Contact primaryContact {get;set;}
        @AuraEnabled
        public Online_Credit_Application_Owner__c primaryOwner {get;set;}
        @AuraEnabled
        public Account accountSobj {get;set;}
        @AuraEnabled
        public Boolean isPilotProgramEnabledForDual {get;set;}
		@AuraEnabled
        public GC_OCA_CoApplicantController.decryptedParams paramResults;
        @AuraEnabled
        public Boolean coAppMiddleNameRequired {get;set;} //Added for story number 65755
        @AuraEnabled
        public String uuid {get;set;}
        @AuraEnabled
        public Map<String,String> ditKountSetting {get;set;}

        public PageData(){
            ocaDataObj = new Online_Credit_Application__c();
            primaryContact = new Contact();
            primaryOwner = new Online_Credit_Application_Owner__c();
            ditKountSetting = new Map<String,String>();
        }
      
    }
    public class FieldData{
        @AuraEnabled
        public Integer fieldSequence {get;set;}
        @AuraEnabled
        public Integer displaySequence {get;set;}
        @AuraEnabled
        public String supportedBusniessTypes {get;set;}
        @AuraEnabled
        public String objectApiName {get;set;}
        @AuraEnabled
        public String fieldApiName{get;set;}
        @AuraEnabled
        public String fieldValue {get;set;}
        @AuraEnabled
        public String stateAbbreviationValue {get;set;}
        @AuraEnabled
        public String fieldLabel {get;set;}
        @AuraEnabled
        public String placeholderLabel {get;set;}
        @AuraEnabled
        public String type {get;set;}
        @AuraEnabled
        public Boolean isRequired{get;set;}
        @AuraEnabled
        public Boolean isDisable{get;set;}//added for story number 55286
        @AuraEnabled
        public Boolean isCheckboxDisable{get;set;}
        @AuraEnabled
        public String variant{get;set;}
        @AuraEnabled
        public String sectionHeader{get;set;}
        @AuraEnabled
        public Boolean displayTypeInputField{get;set;}
        @AuraEnabled
        public Boolean displayTypeHeader{get;set;}
        @AuraEnabled
        public Boolean displayTypeSection{get;set;}
        @AuraEnabled
        public boolean fieldisEditable {get;set;}
        @AuraEnabled
        public Boolean isPicklist{get;set;}
        @AuraEnabled
        public Boolean isradio{get;set;}
        @AuraEnabled
        public Boolean isownerradio{get;set;}
        @AuraEnabled
        public Boolean isfileupload{get;set;}
        @AuraEnabled
        public Boolean isphone{get;set;}
        @AuraEnabled
        public Boolean isDealer{get;set;}
        @AuraEnabled
        public Boolean isOther{get;set;}
        @AuraEnabled
        public Boolean isCheckbox{get;set;}
        @AuraEnabled
        public Boolean isFullLengthField{get;set;}
        @AuraEnabled
        public String fieldDataType{get;set;}
        @AuraEnabled
        public List<SelectOption> picklistOptions {get;set;} 
        @AuraEnabled
        public Boolean booleanValue{get;set;}
        @AuraEnabled
        public String displayValue{get;set;}
        @AuraEnabled
        public String maxLengthField{get;set;}
        @AuraEnabled
        public String minFieldValue{get;set;}  // US:33243
        @AuraEnabled
        public Boolean displayTripleInputLayout{get;set;}

        @AuraEnabled
        public Boolean isBillingStreet {get;set;}

        @AuraEnabled
        public Boolean isShippingStreet {get;set;}

        @AuraEnabled
        public Boolean isZipCode {get;set;}

        @AuraEnabled
        public Boolean isState {get;set;}

        @AuraEnabled
        public Boolean isCity {get;set;}
        
        //added as part of UserStory#34383 -- VB
        @AuraEnabled
        public Boolean isBusinessFirstName {get;set;}
        @AuraEnabled
        public Boolean isBusinessMiddleName {get;set;}
        @AuraEnabled
        public Boolean isBusinessLastName {get;set;}

        @AuraEnabled
        public Boolean isauthuser {get;set;}

        @AuraEnabled
        public Boolean displayBusinessInformation {get;set;}

        @AuraEnabled
        public Boolean displayApplicantInformation {get;set;}

        @AuraEnabled
        public Boolean displayCoApplicantInformation {get;set;}

        @AuraEnabled
        public Boolean displayFinancingRequirement {get;set;}
        
        @AuraEnabled
        public Boolean displaySign {get;set;}

        @AuraEnabled
        public Boolean solePropValidation {get;set;} //75953

        @AuraEnabled
        public Boolean displayFirstColumn {get;set;}

        @AuraEnabled
        public Boolean displaySecondColumn {get;set;}

        @AuraEnabled
        public Boolean displayAddress {get;set;}

        @AuraEnabled
        public Decimal otherValue {get;set;}

        @AuraEnabled
        public Boolean isLicenseUpload {get;set;}

        @AuraEnabled
        public Boolean isFinancialStatementsUpload {get;set;}

        @AuraEnabled
        public Boolean showOwnershipHelpText {get;set;}

        @AuraEnabled
        public Boolean showdisclosuretext {get;set;}
          //US 42769
        @AuraEnabled
        public Boolean isHTMLLabel {get;set;}

         @AuraEnabled
        public Boolean businessDeclarationLink {get;set;}
        
        @AuraEnabled
        public string HTMLLabel {get;set;}

         @AuraEnabled
        public string toolTipLabel {get;set;}
        
         @AuraEnabled
        public Boolean displayToolTip {get;set;}

         @AuraEnabled
         public Boolean displayTextbox {get;set;}//us88252

        @AuraEnabled
        public Boolean conditionalDisplay {get;set;} //US 35718

        @AuraEnabled
        public String conditionalDisplayType {get;set;} //US 50092
        
        @AuraEnabled
        public string unsupportedBusinessTypes {get;set;} //US 35718
        
        @AuraEnabled
        public string percentOwnershipOptional {get;set;}
        
        @AuraEnabled
        public string supportedBusinessTypes {get;set;}

        @AuraEnabled
        public Boolean isBusinessCoApp {get;set;}

        @AuraEnabled
        public Boolean isIndividualCoApp {get;set;}

        @AuraEnabled
        public String helpText {get;set;}

        @AuraEnabled // US:33243
        public Boolean isOtherCreditLimit {get;set;}

        @AuraEnabled
        public Boolean isCurrency {get;set;} //US 48907

        @AuraEnabled
        public Boolean displayWhaIsYourTitle {get;set;} 

        @AuraEnabled
        public Boolean displayApplicationNotice {get;set;} 

        @AuraEnabled
        public Boolean displayCatCardCustomerAgree {get;set;} 

        @AuraEnabled
        public String percentofBusinessOwnership {get;set;} //65687

        // Bug Bounty Issue
        @AuraEnabled
        public String regexPattern {get;set;} 
        
        /* START 75309: Added for validation error */
        @AuraEnabled
        public String regexPatternError {get;set;} 
        /* END 75309: Added for validation error */

        @AuraEnabled
        public String defaultCountryCode {get;set;}
        public FieldData(String fieldType, String fieldApiName, String sectionName){

            if(sectionName =='Business Information'){
                this.displayBusinessInformation =true;
            }else{
                this.displayBusinessInformation =false;
            }

            if(sectionName =='Applicant Information'){
                this.displayApplicantInformation =true;
            }else{
                this.displayApplicantInformation =false;
            }

            if(sectionName =='Co-Applicant Information'){
                this.displayCoApplicantInformation =true;
            }else{
                this.displayCoApplicantInformation =false;
            }

            if(sectionName =='Financing Requirements'){
                this.displayFinancingRequirement =true;
            }else{
                this.displayFinancingRequirement =false;
            }

            if(sectionName =='signedName'){
                this.displaySign =true;
            }else{
                this.displaySign =false;
            }
            if(sectionName =='Application Notices'){
                this.displayApplicationNotice =true;
            }else{
                this.displayApplicationNotice =false;
            }
            if(sectionName =='Cat Card Customer Agreement'){
                this.displayCatCardCustomerAgree =true;
            }else{
                this.displayCatCardCustomerAgree =false;
            }

            if(fieldApiName == 'Financial_Statements'){
                this.isFinancialStatementsUpload = true;
            }else {
                this.isFinancialStatementsUpload = false;
            }

            if(fieldApiName == 'License_Upload'){
                this.isLicenseUpload = true;
            }else {
                this.isLicenseUpload = false;
            }

            if(fieldType == 'RADIO'){
                this.isradio = true;
            } else {
                this.isradio = false;
            }

            if(fieldType == 'Fileupload'){
                this.isfileupload = true;
            } else {
                this.isfileupload = false;
            }

            if(fieldType == 'authuser'){
                this.isauthuser = true;
            } else {
                this.isauthuser = false;
            }

            if(fieldType == 'PHONE'){
                this.isphone = true;
            } else {
                this.isphone = false;
            }

            if(fieldType == 'checkbox'){
                this.isCheckbox = true;
            } else {
                this.isCheckbox = false;
            }

            if((fieldType != 'PHONE')&&(fieldType != 'RADIO')&&(fieldType != 'picklist')&&(fieldType != 'checkbox') &&(fieldType != 'Dealer')&&(fieldType != 'Fileupload')&&(fieldType != 'authuser')){
                this.isOther=true;
            } else{
                this.isOther=false;
            }

            if(fieldType == 'DISCLOSURETEXT'){
                this.showdisclosuretext = true;
            } else {
                this.showdisclosuretext = false;
            }


            if(fieldApiName == 'Account__r.BillingStreet'){
                this.isBillingStreet =true;
            } else {
                this.isBillingStreet =false;
            }


            if(fieldApiName == 'Account__r.ShippingStreet'){
                this.isShippingStreet =true;
            } else {
                this.isShippingStreet =false;
            }

            if(fieldApiName == 'Are_you_oca_owner__c'){
                this.isownerradio =true;
            } else {
                this.isownerradio =false;
            }

            if(fieldType == 'Dealer'){
                this.isDealer = true;
            } else {
                this.isDealer = false;
            }

            // Added as part of UserStory#34383  
            if(fieldApiName == 'Business_Contact__r.FirstName'){
             this.isBusinessFirstName =true;
            } else {
             this.isBusinessFirstName =false;
            }
                         
            if(fieldApiName == 'Business_Contact__r.Middle_Name__c'){
             this.isBusinessMiddleName =true;
            } else {
             this.isBusinessMiddleName =false;
            }

            if(fieldApiName == 'Business_Contact__r.LastName'){
             this.isBusinessLastName =true;
            } else {
             this.isBusinessLastName =false;
            }
            //UserStory#34383 ends
            

            if((fieldApiName == 'Account__r.ShippingCity')||fieldApiName == 'Account__r.BillingCity' ||
               fieldApiName == 'Business_Contact__r.MailingCity' || fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_City__c'){
                this.isCity =true;
            } else {
                this.isCity =false;

            }
            
            if((fieldApiName == 'Account__r.ShippingState')||(fieldApiName == 'Account__r.BillingState') ||
              fieldApiName == 'Business_Contact__r.MailingState' || fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_State__c'){
                this.isState =true;
            } else {
                this.isState =false;
            }


            if((fieldApiName == 'Account__r.ShippingPostalCode')||fieldApiName == 'Account__r.BillingPostalCode' ||
              fieldApiName == 'Business_Contact__r.MailingPostalCode' || fieldApiName == 'Online_Credit_Application_Owner__r.Previous_Home_Postal_Code__c'){
                this.isZipCode =true;
            } else {
                this.isZipCode =false;

            }

            if((fieldApiName == 'Account__r.ShippingCountry')||(fieldApiName == 'Account__r.ShippingStreet')||(fieldApiName == 'Account__r.ShippingCity')
            ||(fieldApiName == 'Account__r.ShippingState')||(fieldApiName == 'Account__r.ShippingPostalCode')){
                this.displayAddress =true;
            } else {
                this.displayAddress =false;

            }

            if(fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c'){
                this.showOwnershipHelpText =true;
            } else {
                this.showOwnershipHelpText =false;
            }
            
            if(sectionName =='Business'){
                this.isBusinessCoApp =true;
            }else{
                this.isBusinessCoApp =false;
            }

            if(sectionName =='Individual'){
                this.isIndividualCoApp =true;
            }else{
                this.isIndividualCoApp =false;
            }

            if(fieldApiName == 'Credit_Amount__c'){
                this.isOtherCreditLimit =true;
            } else {
                this.isOtherCreditLimit =false;
            }

            if(fieldApiName == 'Online_Credit_Application_Owner__r.Title__c'){
                this.displayWhaIsYourTitle = true;
            }else {
                this.displayWhaIsYourTitle = false;
            }
        }
        
    }

     public class SelectOption {
        public SelectOption(String value, String label) {
            this.value = value;
            this.label = label;
            this.disabled = false;
            this.escapeItem = false;
        }
    
        public SelectOption(String value, String label, Boolean isDisabled) {
            this.value = value;
            this.label = label;
            this.disabled = isDisabled;
            this.escapeItem = false;
        }
    
        @AuraEnabled
        public String label { get;set; }
        @AuraEnabled
        public String value { get;set; }
        @AuraEnabled
        public Boolean disabled { get;set; }
        @AuraEnabled
        public Boolean escapeItem { get;set; }

    }
    
}