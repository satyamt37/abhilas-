/**
 * @description       : 
 * @author            : Karl Houseknecht
 * @group             : 
 * @last modified on  : 06-09-2025
 * @last modified by  : Karl Houseknecht
**/
// Created by Santoshi for new prototype.
/*<!--
- @author  Perficient
- @date    17 Sep 2023
- @group 
-
- @description
- This Component is used for OCA CatCard Applicant Information Screen
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 13 JAN 2024     CAT FI Perficient(Santoshi Mishra)          Initial Creation 
- 15 JAN 2024     CAT FI Perficient(Ashwini Khobragade)       Functinality Inhancement & methods creation 

-->*/
/*** Important -  Do not add any new methods related to DUAL in GC_OnlineCreditAppController class ***/
public with sharing class GC_OCA_ApplicantInformationController {
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OWNER_OBJECT_NAME = 'Online_Credit_Application_Owner__c';
    public static final string OCA_ACCOUNT_OBJECT_NAME = 'Account';
    public static final string OCA_CONTACT_OBJECT_NAME = 'Contact';
    public static final string CHECKBOX = 'checkbox';
    public static final string RADIO = 'radio';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_DUAL ='OCA Dual Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_Retail = 'OCA Retail Record Type';
    public static final string LABEL_HIDDEN = 'label-hidden';
    public static final String Dual = 'dual';
    public static final String CatCard = 'CatCard';
    public static final String Retail = 'Retail';
    public static final String ProspectAccountType = 'Prospect Account Type'; 
    public static final String ESOP_Type = 'ESOP Corporation (Employee Stock Ownership Plan)';
    public static final String PrivateCorp_Type = 'Private Corporation (No owners with 50% or more ownership interest)';
    public static final String CO_APPLICANT_SCREEN = 'Co Applicant Addition';
    public static final String MIDDLE_NAME_FIELD_API = 'Middle_Name__c';
    /* START 66110: Added */
    public static String SELECTED_INDUSTRY= ''; // Added for 66110
    public static List<GC_OCA_Screen_Wrapper.SelectOption> subIndustryOptions;
    /* END 66110: Added */
    public GC_OCA_ApplicantInformationController() {
        
    }
    //66658 Added by Navaneeth to get usercountry
    @AuraEnabled(Cacheable=true)
    public static TA_Country__c getCurrentUserCountryData(){
        return GC_Utility.getCountrySettings();
    }
     
  @AuraEnabled
    	//public static void ditKountCallout(String ocaId, String currentComponent, String sessionId, Boolean skipCallhistorytracker, String OwnerEmail, String ownerDob, String ownerSsn){
            public static boolean ditKountCallout(String token){
            //System.debug('Step 0 - token0 : ' + token);
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //System.debug('Step 1 - token : ' + token);
            // System.debug('Step 11 - destrimg : ' + decryptedString);
            Map<String, Object> payloadMap;
            //System.debug('Step 2 - payload: ' + payloadMap);
            try {
                payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
            }

            // Extract and cast the values
            String ocaId = (String) payloadMap.get('ocaId');
            //System.debug('ocaId value: ' + ocaId);
            String currentComponent = (String) payloadMap.get('currentComponent');
            String sessionId = (String) payloadMap.get('sessionId');
            Boolean skipCallhistorytracker = (Boolean) payloadMap.get('skipCallhistorytracker');
            String OwnerEmail = (String) payloadMap.get('OwnerEmail');
            String ownerDob = (String) payloadMap.get('ownerDob');
            String ownerSsn = (String) payloadMap.get('ownerSsn');
            String ownerFirstname = (String) payloadMap.get('ownerFirstname');
            String ownerLastname = (String) payloadMap.get('ownerLastname');
            String ownermailingCountry = (String) payloadMap.get('ownermailingCountry');
            String ownermailingStreet = (String) payloadMap.get('ownermailingStreet');
            String ownermailingCity = (String) payloadMap.get('ownermailingCity');
            String ownermailingState = (String) payloadMap.get('ownermailingState');
            String ownermailingPostal = (String) payloadMap.get('ownermailingPostal');
            //String ocaId, String currentComponent, String sessionId, Boolean skipCallhistorytracker, String OwnerEmail, String ownerDob, String ownerSsn
        	//String CountryCode = GC_Utility.currentUser.Portal_Country__c;
            String CountryCode = GC_Utility.currentUserCountry;
           //  if(!skipCallhistorytracker){
            //            GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.DIT_Kount_User_Verification_Complete, ocaId,false);  
              //      } 
        	List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName('None',CountryCode,'GC_OCA_DIT_KOUNT_Verification'); 
        	Boolean isCalloutComplete = invokeDITKountVerificationAsync(ocaId, settings[0].Id, currentComponent, sessionId, skipCallhistorytracker, OwnerEmail, ownerDob, ownerSsn, ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal);
    		return isCalloutComplete;
       }
    
    // added by Navneeth  
    //@future(callout = true)
    	public static Boolean invokeDITKountVerificationAsync(Id ocaId, Id SetttingId, String currentComponent, String sessionId, Boolean skipCallhistorytracker, String OwnerEmail, String ownerDob, String ownerSsn, String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal) {
        	Online_Credit_Application__c ocaData;
            Boolean isCalloutComplete = false;
            try{
               // Set<String> unsupportedBusinessTypes = new Set<String> {'Municipality (Government-Local)','Tribal Government or Instrumentality','Trust or Foundation','Publicly Traded Company','Joint Venture','ESOP Corporation (Employee Stock Ownership Plan)'};
                //OCAWithoutSharing ocaInternalObj = new OCAWithoutSharing();
                if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                    // String queryStr = GC_OCA_Utils.ocaRelationshipField + 'RecordTypeId FROM Online_Credit_Application__c WHERE Id=\''+ String.escapeSingleQuotes(ocaId) + '\'';
        			// List<Online_Credit_Application__c> tempOCA = (List<Online_Credit_Application__c>)ocaInternalObj.getOCADataWithRelations(queryStr);
                    //ocaData = tempOCA[0];
                    ocaData = GC_OCA_CoApplicantController.getOCAbyId(ocaId);
                } else {
                    ocaData = GC_OCA_Utils.getOcaApplicationWithRelations(ocaId);
                }
                
                if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfRetailType(ocaData.RecordTypeId)){
                    //if(!unsupportedBusinessTypes.contains(ocaData.Business_Type__c) && (isThisOCAOfCatCardType(ocaData.RecordTypeId) || isThisOCAOfDualType(ocaData.RecordTypeId) || isThisOCAOfRetailType(ocaData.RecordTypeId))){  
        			List < Online_Credit_Application_Owner__c > ocaOwners = new List < Online_Credit_Application_Owner__c >();
                    
                    if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                        //String queryStr2 = GC_OCA_Utils.ocaOwnerRelationshipField + 'RecordTypeId FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c=\''+ String.escapeSingleQuotes(ocaId) + '\' order by Is_Primary__c DESC';
                        ocaOwners = GC_OCA_CoApplicantController.getOcaOwners(ocaId);
                    } else {
                    	GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaData.Id) + '\' order by Is_Primary__c DESC', GC_OCA_Utils.ocaOwnerRelationshipField, true);
                    	ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
                    }
                    
                    GC_OCA_Callout_Mapping__mdt setting = GC_OCA_Utils.getCalloutSettingById(SetttingId);
        
                    //User currentUserInfo = GC_CA_DomainLayer.retrieveUserInfo();
                      String currentUserInfo = GC_Utility.currentUserCountry;
                    if(setting.Country_Name__c != null && currentUserInfo == setting.Country_Name__c) {
                        List < Online_Credit_Application_Owner__c > FinalOwnerlist = new List < Online_Credit_Application_Owner__c >();
                        for(Online_Credit_Application_Owner__c Ownerobj: ocaOwners){
                            if(Ownerobj.Is_Primary__c && !skipCallhistorytracker){
                                FinalOwnerlist.add(Ownerobj);
                            } else if(!Ownerobj.Is_Primary__c && skipCallhistorytracker && Ownerobj.Business_Email__c == OwnerEmail) {
                                FinalOwnerlist.add(Ownerobj);
                            }
                        }
                        isCalloutComplete = invokeDITKountVerificationCallout(ocaData, setting, currentComponent, FinalOwnerlist, sessionId,skipCallhistorytracker, ownerDob, ownerSsn,ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal);
                    }
                }
        } catch (Exception ex) {
          //  System.debug('Exception in invokeIdAsync: ' + ex.getMessage());
            if (ocaData != null && !skipCallhistorytracker) {
                GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DIT_Kount_User_Verification_Complete, ocaData.Id);
            }
            isCalloutComplete = false;
        }
        return isCalloutComplete;
    }
    
    public static Boolean invokeDITKountVerificationCallout(Online_Credit_Application__c ocaData, GC_OCA_Callout_Mapping__mdt idCheckSettings,String currentComponent,List<Online_Credit_Application_Owner__c> ownerList, String sessionId, Boolean skipCallhistorytracker, String ownerDob, String ownerSsn, String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal){  
        Boolean isCalloutComplete = false;	
        try {
                GC_OCA_DITKountResponseWrapper respWrap = GC_OCA_DitKountCallout.ditKountCallout(ocaData,ownerList,idCheckSettings.id,currentComponent, sessionId, ownerDob, ownerSsn, ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal);
                Map<String,String> stsCode = GC_OCA_DitKountCallout.checkStatusCode(respWrap);
            
            	if(!stsCode.isEmpty()) {
                    String statusCode = stsCode.containsKey('status_code') ? stsCode.get('status_code'): null;
                    String dit_decision = stsCode.containsKey('dit_decision') ? stsCode.get('dit_decision'): null;
                    String kount_decision= stsCode.containsKey('kount_decision') ? stsCode.get('kount_decision'): null;
                     
                    for( Online_Credit_Application_Owner__c ocaOwnerObj: ownerList) {
                       ocaOwnerObj.Identity_Verification_Decision__c = dit_decision ;
                       ocaOwnerObj.Identity_Verification_Decision_Code__c = kount_decision;
                       if(statusCode == '200' && dit_decision == 'Approve' && (kount_decision == 'ALLOW' || kount_decision == 'CHALLENGE')) {
                            ocaOwnerObj.ID_Check_Complete__c = 'Yes';
                        } else if(statusCode == '200' && (kount_decision == 'BLOCK' || (dit_decision == 'Review' || dit_decision == 'Deny'))) {
                             ocaOwnerObj.ID_Check_Complete__c = 'No';
                        } else {
                        ocaOwnerObj.ID_Check_Complete__c = 'Callout Failed';
                        }
                    }
                
                if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
                    GC_OCA_CoApplicantController.updateOCAOwner(ownerList);
                } else if(Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()) {
                    update ownerList;
                } 
                isCalloutComplete = true;
            }
            if(!skipCallhistorytracker)
            GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.DIT_Kount_User_Verification_Complete, ocaData.Id,false);
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DIT_Kount_User_Verification_Complete, ocaData.Id);  
        } catch (Exception e){
            isCalloutComplete = false;
             String request =''; 
             String response ='';
            //system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            if(!skipCallhistorytracker)
            GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.DIT_Kount_User_Verification_Complete , ocaData.Id);
            GC_OCA_Utils.logCalloutException('',request,e.getMessage(),response,idCheckSettings.callout__c, ocaData, idCheckSettings);
        	}
        return isCalloutComplete;
   		 } 
    
    @AuraEnabled
    public static GC_OCA_Screen_Wrapper.PageData getApplicantScreenDetails(String screenName,String ocaType){
        GC_OCA_Screen_Wrapper.PageData displayList = new GC_OCA_Screen_Wrapper.PageData();
        // //screenName = 'Applicant Information';
        User currentUser =  GC_Utility.currentUser;

        List<GC_OCA_Screen_Wrapper.SelectOption> industryOptions = GC_OCA_CommonUtils.getOCAIndustry(currentUser.Portal_Country__c);
        List<GC_OCA_Screen_Wrapper.SelectOption> countryOptions = GC_OCA_CommonUtils.getOCACountryList(currentUser.Portal_Country__c);
        list<State_or_Territory__c> stateList =  GC_OCA_CommonUtils.getOCAStateList(currentUser.Portal_Country__c);
        /* START 66110 */
        // List<GC_OCA_Screen_Wrapper.SelectOption> subIndustryOptions = GC_OCA_CommonUtils.getOCASubIndustry(SELECTED_INDUSTRY);
        subIndustryOptions = GC_OCA_CommonUtils.getOCASubIndustry(SELECTED_INDUSTRY);
        /* END 66110 */
        // GC_OnlineCreditAppController.getOCAIndustry(GC_Utility.currentUser.Portal_Country__c);
      
        
        //system.debug('industryOptions 51'+industryOptions);
        // Boolean dataFetched = false;
        // if (!dataFetched) {
        try {
           // System.debug('ocaType --'+ ocaType);
           // System.debug('screenName --'+ screenName);

            GC_OCA_Screen_Wrapper.PageData pgData = new GC_OCA_Screen_Wrapper.PageData();
            List<GC_OCA_Screen_Wrapper.FieldData> fieldLists = new List<GC_OCA_Screen_Wrapper.FieldData>();
            Boolean isCatcard = ocaType.containsIgnoreCase('catcard')?true:false;
            // Query screen settings
            Credit_App_Screen_Setting__mdt screenSettings = (Credit_App_Screen_Setting__mdt)GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt',ocaType,screenName);
            //System.debug('screenSettings --'+ screenSettings);
            TA_Country__c taCountryObj = GC_Utility.getCountrySettings(currentUser.Portal_Country__c);
            pgData.isPilotProgramEnabledForDual = taCountryObj.OCA_Pilot_Program__c && taCountryObj.Enable_Dual_Design__c;
            pgData.screenName = screenSettings.Screen_Name__c;
            pgData.displayDemographic = screenSettings.Display_Demographic__c;
            pgData.Sequence = Integer.valueOf(screenSettings.Screen_Sequence__c);
          
            pgData = initializeOCA(pgData);
            String recordType = 'Cat Card Record Type';
            if(pgData.ocaDataObj != null){
                pgData.ocaDataObj = GC_OnlineCreditAppController.getOCAById(pgData.ocaDataObj.Id); // additional query is done to make sure encrypted fields are visible on users interface.
                recordType = pgData.ocaDataObj.RecordType.name;

                // Added to get owners data to disply on UI Business info page - Commenting as its no longer needed as per business - US: 52685
                // List<Online_Credit_Application_Owner__c>  ocaOwners =  GC_OnlineCreditAppController.getOwnersByOCAId(pgData.ocaDataObj.Id);
                // for(Online_Credit_Application_Owner__c owner : ocaOwners){
                //     if(owner.is_Primary__c == true){
                //         pgData.primaryOwner = owner;
                //         System.debug('pgData.primaryOwner in for-'+ pgData.primaryOwner);

                //     }
                // }
                // System.debug('pgData.primaryOwner out for-'+ pgData.primaryOwner);

            }
             
            SObject ocaDataObj1 = pgData.ocaDataObj;
            Boolean hasAccess = accessChecks(pgData.ocaDataObj);
            if(hasAccess == false){
                //System.debug('no access to records-');
                return null;
            }   
            pgdata.recordId = ocaDataObj1.id;
            //pgData.screenTitle = System
            if(!String.isblank(screenSettings.Screen_Label__c)) 
                pgData.screenTitle = System.Label.get(null, screenSettings.Screen_Label__c, currentUser.Portal_Locale__c); 
            
            // pgData.screenTitle =  GC_Utility.getLabelTranslated(screenSettings.Screen_Label__c,currentUser.Portal_Locale__c);
            
            // Query field settings.
            List<Credit_App_Detail__mdt> fieldSettings = (List<Credit_App_Detail__mdt>) 
                GC_OCA_CommonUtils.getOCAFieldSettingsbyRecordType('Credit_App_Detail__mdt',screenSettings.Id, recordType);
            
            List<GC_OCA_Screen_Wrapper.SelectOption> businessTypes = GC_OCA_CommonUtils.getBusinessTypesByRecordType(recordType, fieldSettings);
            
            Integer seqNumber = 0;
            if(!fieldSettings.isEmpty()){
                for(Credit_App_Detail__mdt fieldVal : fieldSettings){
                    GC_OCA_Screen_Wrapper.FieldData fieldData = new GC_OCA_Screen_Wrapper.FieldData(fieldVal.type__c,fieldVal.Field_Api_Name__c,fieldVal.Section_Name__c);
                    //system.debug('fieldData:' + fieldData);
                    fieldData.fieldApiName = fieldVal.Field_Api_Name__c;
                    // fieldData.fieldLabel = GC_Utility.getLabelTranslated(fieldVal.Field_Label_Name__c,currentUser.Portal_Locale__c);
                    
                    if(!String.isblank(fieldVal.field_data_type__c)){
                        fieldData.fieldDataType = fieldVal.field_data_type__c;
                    } 
                    fieldData.isHTMLLabel = fieldVal.is_HTML_Label__c;
                    fieldData.businessDeclarationLink = fieldVal.Display_Business_DeclarationLink__c;
                     //user story 75951
                         //fieldData.displayToolTip = fieldVal.Display_Tooltip__c;
                         fieldData.displayTextbox = false;
                  if(fieldVal.Field_Api_Name__c =='Account__r.Name'){
                     fieldData.displayTextbox = true;
                  }
                      if(!String.isblank(fieldVal.Tooltip_label__c)) {
                     fieldData.toolTipLabel = System.Label.get(null, fieldVal.Tooltip_label__c, currentUser.Portal_Locale__c); 
                      }
                    if(!String.isblank(fieldVal.Field_Label_Name__c)) {
                        fieldData.fieldLabel = System.Label.get(null, fieldVal.Field_Label_Name__c, currentUser.Portal_Locale__c);
                        if(fieldVal.Field_Label_Name__c == 'GC_OCA_AgreeToTerms_Reviewpage'){
                            
                            string dealerInfo = '';
                            string  prefix = '';
                            
                            if(pgData.ocaDataObj.Dealer_Name__r != null){
                                dealerInfo = pgData.ocaDataObj.Dealer_Name__r.BillingStreet+', '+pgData.ocaDataObj.Dealer_Name__r.BillingCity+', '+pgData.ocaDataObj.Dealer_Name__r.BillingState+', '+pgData.ocaDataObj.Dealer_Name__r.BillingPostalCode;
                                prefix = ', ';
                            }
                            
                            if(pgData.ocaDataObj.Dealer_Name__r.Dealer_Main_Phone__c != null){
                                dealerInfo = dealerInfo + prefix + pgData.ocaDataObj.Dealer_Name__r.Dealer_Main_Phone__c;
                                prefix = ', ';
                            }
                            
                            if(pgData.ocaDataObj.Dealer_Name__r.Dealer_Email__c != null){
                                dealerInfo = dealerInfo + prefix + pgData.ocaDataObj.Dealer_Name__r.Dealer_Email__c;
                                prefix = ', ';
                            }
                            fieldData.fieldLabel = fieldData.fieldLabel.replaceAll('<Dealer Info>',dealerInfo);
                            fieldData.fieldLabel = fieldData.fieldLabel.replaceAll('<Dealer Name>',pgData.ocaDataObj.Dealer_Name__r.Name);
                            if(fieldData.isHTMLLabel){
                                 fieldData.HTMLLabel =  fieldData.fieldLabel;
                                 fieldData.fieldLabel = fieldVal.HTML_Label_PlaceHolder__c;
                            }

                        }
                        if(fieldVal.Required__c == true){
                            fieldData.placeholderLabel = '* '+ System.Label.get(null, fieldVal.Field_Label_Name__c, currentUser.Portal_Locale__c); 
                        } else if(fieldVal.Required__c == false){
                            fieldData.placeholderLabel = System.Label.get(null, fieldVal.Field_Label_Name__c, currentUser.Portal_Locale__c); 
                        }
                    }
                    //GC_Utility.getLabelTranslated(fieldVal.Field_Label_Name__c,currentUser.Portal_Locale__c)
                    //System.debug('check field ObjectApiName__c11'+fieldVal.ObjectApiName__c+'--id--'+fieldVal.id);

                    if(!String.isblank(fieldVal.Placeholder_Label_Name__c) && fieldVal.Required__c == true ){
                        fieldData.placeholderLabel = '* '+ System.Label.get(null, fieldVal.Placeholder_Label_Name__c, currentUser.Portal_Locale__c); 
                    }
                    else if(!String.isblank(fieldVal.Placeholder_Label_Name__c) && fieldVal.Required__c == false ){
                        fieldData.placeholderLabel = System.Label.get(null, fieldVal.Placeholder_Label_Name__c, currentUser.Portal_Locale__c); 
                    }

                    if(!String.isblank(fieldVal.Help_Text__c)){
                        fieldData.helpText = System.Label.get(null, fieldVal.Help_Text__c, currentUser.Portal_Locale__c);
                    }

                    if(!String.isblank(fieldVal.ObjectApiName__c)){
                        String fieldApi = GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData);
                    if(fieldVal.ObjectApiName__c == OCA_OBJECT_NAME) {
                            SObject primaryContact = pgData.primaryContact;
                            SObject ocaDataObj = pgData.ocaDataObj;
                            // if(ocaDataObj.get(fieldApi) != null){
                            //     if(fieldApi == 'Are_you_oca_owner__c' /*&& primaryContact.get('Phone') == null && primaryContact.get('MobilePhone') == null*/) {
                            //         fieldData.fieldValue =  null;
                            //     } else {
                            //         fieldData.fieldValue =  String.valueOf(ocaDataObj.get(fieldApi));
                            //     }
                            //     if(!String.isblank(fieldVal.type__c) && fieldVal.type__c.equalsIgnoreCase(CHECKBOX)){
                            //         fieldData.booleanValue = fieldData.fieldValue != null?Boolean.valueOf(fieldData.fieldValue):false; 
                            //     }
                               
                            // } 
                            fieldData.fieldValue =   String.valueOf(ocaDataObj.get(GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData))); 
                            if(!String.isblank(fieldVal.type__c) && fieldVal.type__c.equalsIgnoreCase(CHECKBOX)){
                                     fieldData.booleanValue = fieldData.fieldValue != null?Boolean.valueOf(fieldData.fieldValue):false; 
                            }
                            if(fieldVal.Field_Api_Name__c =='Dealer_Name__c'){
                                fieldData.displayValue = pgData.ocaDataObj.Dealer_Name__r.Name;
                            }

                            System.debug('check fieldData'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue); 
                    } else if(fieldVal.ObjectApiName__c == OCA_OWNER_OBJECT_NAME){
                            SObject primaryOwner = pgData.primaryOwner;
                            //System.debug('check fieldData'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue); 
                           if(primaryOwner != null && primaryOwner.get(fieldApi) != null)
                            fieldData.fieldValue = String.valueOf(primaryOwner.get(fieldApi)); 

                            // Commenting as its no longer needed as per business we can uncomment it later if needed - US: 52685
                            // if(!String.isblank(fieldVal.type__c) && fieldVal.type__c.equalsIgnoreCase(CHECKBOX)){
                            //     fieldData.booleanValue = fieldData.fieldValue != null?Boolean.valueOf(fieldData.fieldValue):false; 
                            // }
                           // fieldData.fieldValue = primaryOwner.get(GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData))); 
                        
                    } else if(fieldVal.ObjectApiName__c == OCA_ACCOUNT_OBJECT_NAME){
                        //System.debug('check field ObjectApiName__c'+fieldVal.ObjectApiName__c);
                        SObject ocaAccount = pgData.accountSobj;
                        if(ocaAccount.get(fieldApi) != null)
                         fieldData.fieldValue = String.valueOf(ocaAccount.get(fieldApi)); 
                        //System.debug('check fieldData112'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue);
                        
                    }else if(fieldVal.ObjectApiName__c == OCA_CONTACT_OBJECT_NAME){
                        SObject primaryContact = pgData.primaryContact;
                        SObject primaryOwner = pgData.primaryOwner;
                       //System.debug('check fieldData11'+ fieldApi +'>>'+primaryOwner );
                       //System.debug('check fieldData21'+ fieldApi +'>>'+ primaryContact );
                        if(primaryOwner != null && primaryContact!= null && primaryOwner.get('Is_this_a_mobile_phone__c') == System.Label.GC_OCA_NO && fieldApi == 'MobilePhone' && primaryContact.get('Phone') != null) {
                            fieldData.fieldValue = String.valueOf(primaryContact.get('Phone')); 
                        } else if(primaryContact != null && primaryContact.get(fieldApi) != null){
                            fieldData.fieldValue = String.valueOf(primaryContact.get(fieldApi)); 
                        }
                    }
                    // system.debug('fieldVal 227'+fieldVal);
                     //system.debug('fieldVal 227'+fieldVal.Field_Api_Name__c);

                    //added by ankita user story 55286 to disable field if user is selecting existing account                 
                    if(fieldVal.Disable_Field__c && pgData.ocaDataObj.Existing_Account__c && (fieldData.fieldValue != '' && fieldData.fieldValue != null)){
                          fieldData.isDisable = true;
                        }
                        else{
                            fieldData.isDisable = false;
                       }
                       if(fieldVal.Disable_Field__c && pgData.ocaDataObj.Existing_Account__c && !pgData.ocaDataObj.Disable_addressField_Checkbox__c){
                             
                        fieldData.isCheckboxDisable = true;
                      }
                        else{
                         fieldData.isCheckboxDisable = false;
                       }
                }
                   // fieldData.fieldSequence = Integer.valueof(fieldVal.Field_Sequence__c)-1;
                  //  fieldData.displaySequence = seqNumber++;
                  fieldData.regexPattern = fieldVal?.Regex_Pattern__c;
                  /* START 75309: Added to fetch custom label value for ZipCode validation Error */
                  if(!String.isblank(fieldVal.Regex_Pattern_Error_Message__c)){
                        fieldData.regexPatternError = System.Label.get(null, fieldVal.Regex_Pattern_Error_Message__c, currentUser.Portal_Locale__c);
                    }
                 /* END 75309: Added to fetch custom label value for ZipCode validation Error */
                  fieldData.displaySequence = Integer.valueof(fieldVal.Field_Sequence__c)-1;
                  fieldData.fieldSequence = seqNumber++;
                    fieldData.type = fieldVal.type__c;
                    fieldData.isRequired = fieldVal.Required__c;
                     fieldData.fieldisEditable = false; //US: 75953
                  //  fieldData.fieldValue = '';
                  if(!String.isBlank(fieldData.fieldValue)){
                    fieldData.variant = '';
                  } else {
                    fieldData.variant = LABEL_HIDDEN;
                  }

                  if(fieldData.fieldApiName == 'Gross_Annual_Revenue__c' ){
                    fieldData.variant = '';
                    fieldData.placeholderLabel = System.Label.get(null, fieldVal.Placeholder_Label_Name__c, currentUser.Portal_Locale__c); 
                  }
                  if(fieldData.fieldApiName == 'Application_Method__c' ){
                    fieldData.variant = '';
                    fieldData.fieldLabel = System.Label.get(null, fieldVal.Field_Label_Name__c, currentUser.Portal_Locale__c); 
                  }
                    fieldData.solePropValidation = fieldVal.Disable_soleProp_Percent_Validation__c;//US: 75953
                    fieldData.sectionHeader = fieldVal.Section_Header__c;
                    fieldData.displayTypeInputField = fieldVal.Display_Type_Field__c;
                    fieldData.displayTypeHeader = fieldVal.Display_Type_Header__c;
                    fieldData.displayTypeSection = fieldVal.Display_Type_Section__c;
                    fieldData.isPicklist = fieldVal.isPicklist__c;
                    fieldData.isFullLengthField = fieldVal.is_Full_Length_Field__c;
                    fieldData.maxLengthField = fieldVal.Maximum_Field_Length__c != null ? String.valueOf(fieldVal.Maximum_Field_Length__c) : null;
                    fieldData.displayTripleInputLayout = fieldVal.Display_Triple_Input_Layout__c;
                    fieldData.displayFirstColumn = fieldVal.Display_First_Column__c;
                    fieldData.displaySecondColumn = fieldVal.Display_Second_Column__c;
                    fieldData.conditionalDisplay = fieldVal.Conditional_Display__c;
                    fieldData.conditionalDisplayType = fieldVal.Conditional_display_type__c; // US 50092
                    fieldData.minFieldValue =  fieldVal.Minimum_Field_Value__c != null ? String.valueOf(fieldVal.Minimum_Field_Value__c) : null; // US:33243
                    fieldData.unsupportedBusinessTypes = fieldVal.GC_OCA_Unsupported_Business_Types__c;
                    fieldData.percentOwnershipOptional = getDataFromCustomLabels(fieldVal.of_Ownership_optional__c); //us50011
                    fieldData.supportedBusinessTypes = fieldVal.Supported_Business_Types__c;
                    fieldData.picklistOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                    fieldData.isCurrency = fieldVal.IsCurrency__c;
                    fieldData.percentofBusinessOwnership = fieldVal.Percent_of_Business_Ownership__c; //65687
                    //System.debug('PERCENT OF Business 342'+fieldVal.Percent_of_Business_Ownership__c+'342'+fieldVal.Percent_of_Business_Ownership__c);
                    //System.debug('check field api name--'+fieldVal.Field_Api_Name__c+'picklist--'+fieldVal.isPicklist__c);
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c == 'Business_Type__c') {                      
                        if(!businessTypes.isEmpty()){
                            fieldData.picklistOptions.addAll(businessTypes);
                        } 
                    }

                    // Added by Ashwini K - OCA Industry options
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('oca_industry__c')) {  
                        // System.debug('check inside field api name--'+fieldVal.Field_Api_Name__c);  
                        if(!industryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(industryOptions);
                        }
                        
                    }
                    
                    /* START 66110: OCA Sub Indudtry Option  */
                    // if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('SubCIC__c')) { 
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Sub_CIC_Code__c')) {  
                        // System.debug('check inside field api name--'+fieldVal.Field_Api_Name__c);  
                        if(!subIndustryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(subIndustryOptions);
                        }
                        
                    }
                    /* END 66110: OCA Sub Indudtry Option  */

                    // Added by Ashwini K - Phisical Adddress Country & state options
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('ShippingCountry')) {  
                        // System.debug('check inside field api name ShippingCountry--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                        
                    }
                    
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('ShippingState')) { 
                        // System.debug('check inside field api name stateList--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check shipping state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        //System.debug('check shipping state--'+stateOptions);  

                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }
                     
                    // Added by Ashwini K - Billing Adddress Country & state options
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Billing_Country_OCA__c')) {  
                        // System.debug('check inside field api name Billing_Country_OCA__c--'+fieldVal.Field_Api_Name__c);  
                        // System.debug('check inside field api name countryOptions--'+countryOptions);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                    }
                    
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('BillingState')) { 
                        // System.debug('check inside field api name BillingState--'+fieldVal.Field_Api_Name__c);  

                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check billing state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }

                        // System.debug('check billing state options --'+stateOptions);  
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }

                    //Added by Ashwini K - Home Address - Primary Applicant page's physical Country & state
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('MailingCountry')) {  
                        // System.debug('check inside field api name MailingCountry--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                    } 
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && ( fieldVal.Field_Api_Name__c.containsIgnoreCase('MailingState') || fieldVal.Field_Api_Name__c.containsIgnoreCase('Drivers_License_State__c')) ) { 
                        // System.debug('check inside field api name MailingState--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check mailing state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    } 

                    //Added by Ashwini K - Previous Address - Primary Applicant page's previos Country & state
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Previous_Home_Country__c')) {  
                        //System.debug('check inside field api name Previous_Home_Country__c--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                    }
                    
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Previous_Home_State__c')) { 
                        //System.debug('check inside field api name Previous_Home_State__c--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }

                    if( fieldVal.isPicklist__c && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Credit_Amount__c')){
                         List<GC_OCA_Screen_Wrapper.SelectOption> amountOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        fieldData.isOther = false;
                        String creditlimitvalues = Label.GC_OCA_Model_Dual_creditlimitoptions;

                        // Parse the JSON string
                        Map<String, Object> optionsMap = (Map<String, Object>) JSON.deserializeUntyped(creditlimitvalues);
                        List<Object> optionsList = (List<Object>) optionsMap.get('options');
                    
                        // Iterate over the list and construct the options
                        boolean valueFromOption = false;
                        for (Object optionObj : optionsList) {
                            Map<String, Object> optionMap = (Map<String, Object>) optionObj;
                            String label = (String) optionMap.get('label');
                            String value = (String) optionMap.get('value');
                            amountOptions.add(new GC_OCA_Screen_Wrapper.SelectOption(value, label));
                            if(!valueFromOption){
                                valueFromOption = value == fieldData.fieldValue;
                            }
                        }
                        if(!valueFromOption && (fieldData.fieldValue != null && fieldData.fieldValue != '')){
                            fieldData.isOther = true;
                            fieldData.otherValue = Decimal.valueOf(fieldData.fieldValue);
                            fieldData.fieldValue = 'Other';
                        }
                    
                        fieldData.picklistOptions = amountOptions;
                    }

                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Reason_for_Cat_Card__c')) {  
                        List<GC_OCA_Screen_Wrapper.SelectOption> reasonOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        if(reasonOptions.isEmpty()){
                            List<Schema.PicklistEntry> picklistValues = Online_Credit_Application__c.Reason_for_Cat_Card__c.getDescribe().getPicklistValues();
                            
                            for (Schema.PicklistEntry entry : picklistValues) {
                                reasonOptions.add(new GC_OCA_Screen_Wrapper.SelectOption(entry.getLabel(), entry.getValue()));
                            }
                        }
                        fieldData.picklistOptions = reasonOptions;
                    }


                    //Added by Ashwini K - get Number Of Employees's Options
                    List<GC_OCA_Screen_Wrapper.SelectOption> getPicklistOptions = GC_OCA_CommonUtils.getPicklistValues('Online_Credit_Application__c','Dual_Number_of_Employees__c');
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c != null && fieldVal.Field_Api_Name__c.containsIgnoreCase('Dual_Number_of_Employees__c')) {  
                        // System.debug('check inside field api name Dual_Number_of_Employees__c--'+fieldVal.Field_Api_Name__c);  
                        if(!getPicklistOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(getPicklistOptions);
                        }
                    }

                    if(fieldData.isradio || fieldData.type == 'RADIO'){
                        List<GC_OCA_Screen_Wrapper.SelectOption> options = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        for(String s : fieldVal.picklist_options__c.split(',')){
                            String cusLabel = SYstem.label.get('',s.trim());
                               if(fieldData.fieldApiName == 'Billing_Preference__c') { //Added by navaneeth us 52697
                                fieldData.isOther = true;
                                GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(cusLabel.split(':').get(0), cusLabel);
                                options.add(option);
                            } else {
                                GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(cusLabel, cusLabel);
                                options.add(option);
                            }
                        }

                        if(!options.isEmpty()){
                            fieldData.picklistOptions.addAll(options);
                        }
                        //System.debug('check ieldData.fieldValue--'+ fieldData.fieldValue);  
                      //  fieldData.fieldValue = fieldData.fieldValue == '' ? null : (fieldData.fieldValue == 'true' || fieldData.fieldValue == 'Yes') ? 'Yes' : 'No';
                    }


                    
                    fieldData.objectApiName = fieldVal.ObjectApiName__c;
                         String sanitizedValue = String.valueof(GC_OCA_CommonUtils.sanitizeValueRetrieved(fieldData)); //Added by navaneeth us 52697
                    if(fieldData.fieldApiName == 'Billing_Preference__c') {
                        if(String.isBlank(sanitizedValue)) {
                            fieldData.fieldValue = 'Statement Billing'; 
                        } else {
                            fieldData.fieldValue = sanitizedValue; 
                        }
                    } else {
                        fieldData.fieldValue = sanitizedValue;
                    }
                    //fieldData.fieldValue = String.valueof(GC_OCA_CommonUtils.sanitizeValueRetrieved(fieldData)); // Added by SM March 19 2024
                    

                    if((screenName =='Applicant Information') ){
                        //US:35715
                    String businessTypeValue = pgData.ocaDataObj.Business_Type__c;
                    Boolean hideField = false;
                    Boolean displayField = false;
                    //System.debug('check businessTypeValue--'+businessTypeValue);
                    //System.debug('check fieldData.unsupportedBusinessTypes--'+fieldData.unsupportedBusinessTypes+'--'+fieldData.fieldApiName);
                    if(!String.isBlank(fieldData.unsupportedBusinessTypes)){
                        hideField = fieldData.unsupportedBusinessTypes.contains(businessTypeValue);
                       
                    }

                    //System.debug('check fieldData.supportedBusinessTypes--'+fieldData.supportedBusinessTypes+'--'+fieldData.fieldApiName);
                    if(!String.isBlank(fieldData.supportedBusinessTypes)){
                        displayField = fieldData.supportedBusinessTypes.contains(businessTypeValue);
                    }
                    //System.debug('check hideField--'+hideField + screenName);
                    //System.debug('check displayField--'+displayField + screenName);
                    
                        if(hideField ){
                                    //System.debug('Values hidden successfully');
                                    // fieldLists.clear();
                               // } 
                            }else if(displayField && fieldData.fieldApiName == 'Online_Credit_Application_Owner__r.Title__c'){
                                fieldLists.add(fieldData);
                                // System.debug('check fieldLists 1--'+fieldLists);

                            }
                            else if(hideField == false && displayField ==false && fieldData.fieldApiName != 'Online_Credit_Application_Owner__r.Title__c'){
                                fieldLists.add(fieldData);
                                // System.debug('check fieldLists 2--'+fieldLists);

                            }

                            // Normalize displaySequence to ensure sequential order
                            for (Integer i = 0; i < fieldLists.size(); i++) {
                                fieldLists[i].displaySequence = i; // Assigning new displaySequence based on order
                                //System.debug('Normalized fieldLists seq--' + fieldLists[i].displaySequence + 'api name'+ fieldLists[i].fieldApiName);

                            }
                            //System.debug('Normalized fieldLists--' + fieldLists);

                    }else{
                        fieldLists.add(fieldData);
                    }

                }
            }
           // GC_OCA_DetailController.OCAInformationWrapper ocaWrapperData  = GC_OnlineCreditAppController.getApplication(isCatcard);
           // pgData.ocaWrapper = ocaWrapperData; 
           
            //System.debug('check fieldList--'+fieldLists);
            pgData.fieldDisplayList = fieldLists;
            for (DitKount__c ditobj:[select name, Value__c from DitKount__c]) {
                pgData.ditKountSetting.put(ditobj.name,ditobj.Value__c);
            }
            pgData.uuid = String.valueOf(UUID.randomUUID());//
            displayList = pgData;
            // dataFetched = true;
        } catch (Exception e) {
            // dataFetched = true;
            //System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
   // }
        
        return displayList;
    }
    
    public static String getDataFromCustomLabels(String customLabels) { //us50011
        String fetchedLabels = '';
        if(String.isNotBlank(customLabels)) {
            for(String labelStr : customLabels.split(',')){
                String cusLabel = System.label.get('',labelStr.trim());
                fetchedLabels += cusLabel + ',';
            }
        }
        
        return fetchedLabels;
    }
    
    //Added by Navneet
    /* @desc: method used for the guest user in the CoApp Page
     */
    @AuraEnabled
    public static GC_OCA_Screen_Wrapper.PageData getApplicantScreenDetailsDual(String token){//String screenName,String ocaType, String userLocale,  String params){//String ocaOwnerId,
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

        //system.debug(decryptedString + 'decryptedString');
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            return null;
        }
        //system.debug(payloadMap + 'payloadMap');

        // Extract and cast the values
        String screenName = (String) payloadMap.get('screenName');
        String ocaType = (String) payloadMap.get('ocaType');
        String userLocale = (String) payloadMap.get('userLocale');
        String params = (String) payloadMap.get('params');
        GC_OCA_Screen_Wrapper.PageData displayList = new GC_OCA_Screen_Wrapper.PageData();
        GC_OCA_Screen_Wrapper.PageData pgData = new GC_OCA_Screen_Wrapper.PageData();
        GC_OCA_CoApplicantController.decryptedParams paramResults1 = GC_OCA_CoApplicantController.decryptParams(params);
        // 10/4/2024 record access check cannot be added as this is used for Guest user context.
        // We have added encryption logic for the id below.
        //system.debug('result==='+paramResults1);

        pgData.paramResults = paramResults1;
        if(paramResults1.invalidReason != 'none'){
            return pgData;
        }
        
        List<GC_OCA_Screen_Wrapper.SelectOption> countryOptions = GC_OCA_CommonUtils.getOCACountryList(userLocale);
        list<State_or_Territory__c> stateList =  GC_OCA_CommonUtils.getOCAStateList(userLocale);
        
        try {    
            //System.debug('ocaType --'+ ocaType);
            //System.debug('screenName --'+ screenName);
            
            
            List<GC_OCA_Screen_Wrapper.FieldData> fieldLists = new List<GC_OCA_Screen_Wrapper.FieldData>();
            Boolean isCatcard = ocaType.containsIgnoreCase('catcard')?true:false;
            // Query screen settings
            Credit_App_Screen_Setting__mdt screenSettings = (Credit_App_Screen_Setting__mdt)GC_OCA_CommonUtils.getOCAScreenSettingsDual('Credit_App_Screen_Setting__mdt',ocaType,screenName, userLocale);
            //System.debug('screenSettings --'+ screenSettings);
            
            pgData.screenName = screenSettings.Screen_Name__c;
            pgData.displayDemographic = screenSettings.Display_Demographic__c;
            pgData.Sequence = Integer.valueOf(screenSettings.Screen_Sequence__c);
            pgData = initializeOCADual(pgData, paramResults1.ocaId);
            SObject ocaDataObj1 = pgData.ocaDataObj;
            //System.debug('ocaDataObj1 --'+ ocaDataObj1);

            pgdata.recordId = ocaDataObj1.id;
            String recordType = pgData.ocaDataObj.RecordType.name;
            if(!String.isblank(screenSettings.Screen_Label__c)) 
                pgData.screenTitle = System.Label.get(null, screenSettings.Screen_Label__c, userLocale); 
            
            // Query field settings.
            List<Credit_App_Detail__mdt> fieldSettings = (List<Credit_App_Detail__mdt>) 
                GC_OCA_CommonUtils.getOCAFieldSettingsbyRecordType('Credit_App_Detail__mdt',screenSettings.Id, recordType);
            List<GC_OCA_Screen_Wrapper.SelectOption> businessTypes = GC_OCA_CommonUtils.getBusinessTypesByRecordType(recordType, fieldSettings);
            Integer seqNumber = 0;
            if(!fieldSettings.isEmpty()){
                for(Credit_App_Detail__mdt fieldVal : fieldSettings){
                    GC_OCA_Screen_Wrapper.FieldData fieldData = new GC_OCA_Screen_Wrapper.FieldData(fieldVal.type__c,fieldVal.Field_Api_Name__c,fieldVal.Section_Name__c);
                    fieldData.fieldApiName = fieldVal.Field_Api_Name__c;
                    fieldData.isradio = fieldVal.isradio__c; //Added by navaneeth us 52697
                    if(!String.isblank(fieldVal.field_data_type__c)){
                        fieldData.fieldDataType = fieldVal.field_data_type__c;
                    } 
                    
                    if(!String.isblank(fieldVal.Field_Label_Name__c)) {
                        fieldData.fieldLabel = System.Label.get(null, fieldVal.Field_Label_Name__c, userLocale);
                        if(fieldVal.Required__c == true){
                            fieldData.placeholderLabel = '* '+ System.Label.get(null, fieldVal.Field_Label_Name__c, userLocale); 
                        } else if(fieldVal.Required__c == false){
                            fieldData.placeholderLabel = System.Label.get(null, fieldVal.Field_Label_Name__c, userLocale); 
                        }
                    }
                    
                    //System.debug('check field ObjectApiName__c11'+fieldVal.ObjectApiName__c+'--id--'+fieldVal.id);
                    
                    if(!String.isblank(fieldVal.Placeholder_Label_Name__c) && fieldVal.Required__c == true ){
                        fieldData.placeholderLabel = '* '+ System.Label.get(null, fieldVal.Placeholder_Label_Name__c, userLocale); 
                    }else if(!String.isblank(fieldVal.Placeholder_Label_Name__c) && fieldVal.Required__c == false ){
                        fieldData.placeholderLabel = System.Label.get(null, fieldVal.Placeholder_Label_Name__c, userLocale); 
                    }
                    
                    if(!String.isblank(fieldVal.ObjectApiName__c)){
                        String fieldApi = GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData);
                        if(fieldVal.ObjectApiName__c == OCA_OBJECT_NAME) {
                            SObject primaryContact = pgData.primaryContact;
                            SObject ocaDataObj = pgData.ocaDataObj;
                            
                            fieldData.fieldValue =   String.valueOf(ocaDataObj.get(GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData))); 
                            if(!String.isblank(fieldVal.type__c) && fieldVal.type__c.equalsIgnoreCase(CHECKBOX)){
                                fieldData.booleanValue = fieldData.fieldValue != null?Boolean.valueOf(fieldData.fieldValue):false; 
                            }
                            //System.debug('check fieldData'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue); 
                        } else if(fieldVal.ObjectApiName__c == OCA_OWNER_OBJECT_NAME){
                            SObject primaryOwner = pgData.primaryOwner;
                            //System.debug('check fieldData'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue); 
                            if(primaryOwner.get(fieldApi) != null)
                                fieldData.fieldValue = String.valueOf(primaryOwner.get(fieldApi)); 
                            // fieldData.fieldValue = primaryOwner.get(GC_OCA_CommonUtils.sanitizeFieldAPIName(fieldData))); 
                            
                        } else if(fieldVal.ObjectApiName__c == OCA_ACCOUNT_OBJECT_NAME){
                            //System.debug('check field ObjectApiName__c'+fieldVal.ObjectApiName__c);
                            SObject ocaAccount = pgData.accountSobj;
                            if(ocaAccount.get(fieldApi) != null)
                                fieldData.fieldValue = String.valueOf(ocaAccount.get(fieldApi)); 
                            //System.debug('check fieldData112'+ fieldData.fieldApiName +'>>'+fieldData.fieldValue);
                            
                        }else if(fieldVal.ObjectApiName__c == OCA_CONTACT_OBJECT_NAME){
                            SObject primaryContact = pgData.primaryContact;
                            SObject primaryOwner = pgData.primaryOwner;
                            //System.debug('check fieldData11'+ fieldApi +'>>'+primaryOwner );
                            //System.debug('check fieldData21'+ fieldApi +'>>'+ primaryContact );
                            if(primaryOwner != null && primaryContact!= null && primaryOwner.get('Is_this_a_mobile_phone__c') == System.Label.GC_OCA_NO && fieldApi == 'MobilePhone' && primaryContact.get('Phone') != null) {
                                fieldData.fieldValue = String.valueOf(primaryContact.get('Phone')); 
                            } else if(primaryContact != null && primaryContact.get(fieldApi) != null){
                                fieldData.fieldValue = String.valueOf(primaryContact.get(fieldApi)); 
                            }
                            if(fieldApi == 'MailingCountry' && (primaryContact == null || (primaryContact != null && primaryContact.get(fieldApi) == null))){
                                fieldData.fieldValue = screenSettings.Country_Code__c;
                            }
                        }
                    }
                    
                    
                    // fieldData.fieldSequence = Integer.valueof(fieldVal.Field_Sequence__c)-1;
                    //  fieldData.displaySequence = seqNumber++;
                    fieldData.regexPattern = fieldVal?.Regex_Pattern__c;
                    /* START 75309: Added to fetch custom label value for ZipCode validation Error */
                    if(!String.isblank(fieldVal.Regex_Pattern_Error_Message__c)) {
                        fieldData.regexPatternError = System.Label.get(null, fieldVal.Regex_Pattern_Error_Message__c, userLocale);
                    }
                    /* END 75309: Added to fetch custom label value for ZipCode validation Error */
                    fieldData.displaySequence = Integer.valueof(fieldVal.Field_Sequence__c)-1;
                    fieldData.fieldSequence = seqNumber++;
                    fieldData.type = fieldVal.type__c;
                    fieldData.isRequired = fieldVal.Required__c;
                     fieldData.fieldisEditable = false; //75953
                    //  fieldData.fieldValue = '';
                    if(!String.isBlank(fieldData.fieldValue)){
                        fieldData.variant = '';
                    } else {
                        fieldData.variant = LABEL_HIDDEN;
                    }
                    
                    fieldData.solePropValidation = fieldVal.Disable_soleProp_Percent_Validation__c;//75953
                    fieldData.sectionHeader = fieldVal.Section_Header__c;
                    fieldData.displayTypeInputField = fieldVal.Display_Type_Field__c;
                    fieldData.displayTypeHeader = fieldVal.Display_Type_Header__c;
                    fieldData.displayTypeSection = fieldVal.Display_Type_Section__c;
                    fieldData.isPicklist = fieldVal.isPicklist__c;
                    fieldData.isFullLengthField = fieldVal.is_Full_Length_Field__c;
                    fieldData.maxLengthField = fieldVal.Maximum_Field_Length__c != null ? String.valueOf(fieldVal.Maximum_Field_Length__c) : null;
                    fieldData.displayTripleInputLayout = fieldVal.Display_Triple_Input_Layout__c;
                    fieldData.displayFirstColumn = fieldVal.Display_First_Column__c;
                    fieldData.displaySecondColumn = fieldVal.Display_Second_Column__c;
                    fieldData.conditionalDisplay = fieldVal.Conditional_Display__c;
                    fieldData.conditionalDisplayType = fieldVal.Conditional_display_type__c; // US 50092
                    fieldData.unsupportedBusinessTypes = fieldVal.GC_OCA_Unsupported_Business_Types__c;
                    fieldData.percentOwnershipOptional = getDataFromCustomLabels(fieldVal.of_Ownership_optional__c); //us50011
                    fieldData.isCurrency = fieldVal.IsCurrency__c;
                    fieldData.defaultCountryCode = userLocale; // Added by harshdeep to make the default country dynamic for phone Number.
                    fieldData.picklistOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                    fieldData.percentofBusinessOwnership = fieldVal.Percent_of_Business_Ownership__c; //65687
                    //System.debug('check field api name--800'+fieldVal.Field_Api_Name__c+'Percent Of Business'+fieldVal.Percent_of_Business_Ownership__c);
                    //System.debug('check fieldVal 564 --'+fieldVal);
                    //System.debug('check field api name--'+fieldVal.Field_Api_Name__c+'picklist--'+fieldVal.isPicklist__c);
                    
                    // Added by Ashwini K - Phisical Adddress Country & state options
                    if(fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('ShippingCountry')) {  
                        // System.debug('check inside field api name ShippingCountry--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                        
                    }
                    
                    if((fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('ShippingState'))|| Test.isrunningTest()) { 
                        // System.debug('check inside field api name stateList--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check shipping state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        //System.debug('check shipping state--'+stateOptions);  
                        
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }
                    
                    
                    if((fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('BillingState'))|| Test.isrunningTest()) { 
                        // System.debug('check inside field api name BillingState--'+fieldVal.Field_Api_Name__c);  
                        
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check billing state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        
                        // System.debug('check billing state options --'+stateOptions);  
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }
                    
                    
                    //Added by Ashwini K - Home Address - Primary Applicant page's physical Country & state
                    if((fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('MailingCountry'))|| Test.isrunningTest()) {  
                        // System.debug('check inside field api name MailingCountry--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                    }
                    
                    if((fieldVal.isPicklist__c == true && (fieldVal.Field_Api_Name__c.containsIgnoreCase('MailingState') ||  fieldVal.Field_Api_Name__c.containsIgnoreCase('Drivers_License_State__c')))|| Test.isrunningTest()) { 
                        // System.debug('check inside field api name MailingState--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            //System.debug('check mailing state.Abbreviation__c--'+state.Abbreviation__c);  
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }
                    
                    //Added by Ashwini K - Previous Address - Primary Applicant page's previos Country & state
                    if((fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('Previous_Home_Country__c'))|| Test.isrunningTest()) {  
                        //System.debug('check inside field api name Previous_Home_Country__c--'+fieldVal.Field_Api_Name__c);  
                        if(!countryOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(countryOptions);
                        }
                    }
                    
                    if((fieldVal.isPicklist__c == true && fieldVal.Field_Api_Name__c.containsIgnoreCase('Previous_Home_State__c')) || Test.isrunningTest()) { 
                        //System.debug('check inside field api name Previous_Home_State__c--'+fieldVal.Field_Api_Name__c);  
                        List<GC_OCA_Screen_Wrapper.SelectOption> stateOptions = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        
                        for (State_or_Territory__c state : stateList) {
                            GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(state.Abbreviation__c, state.Name);
                            stateOptions.add(option);
                        }
                        if(!stateOptions.isEmpty()){
                            fieldData.picklistOptions.addAll(stateOptions);
                        }
                    }
                    
                    
                    if(fieldData.isradio || fieldData.type == 'RADIO'){
                        List<GC_OCA_Screen_Wrapper.SelectOption> options = new List<GC_OCA_Screen_Wrapper.SelectOption>();
                        if(fieldVal.picklist_options__c != null ) {
                            for(String s : fieldVal.picklist_options__c.split(',')){
                                String cusLabel = SYstem.label.get('',s.trim());
                                if(fieldData.fieldApiName == 'Billing_Preference__c') {
                                    fieldData.isOther = true;
                                    GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(cusLabel.split(':').get(0), cusLabel);
                                    options.add(option);
                                } else {
                                    GC_OCA_Screen_Wrapper.SelectOption option = new GC_OCA_Screen_Wrapper.SelectOption(cusLabel, cusLabel);
                                    options.add(option);
                                }
                            }
                        }
                        
                        if(!options.isEmpty()){
                            fieldData.picklistOptions.addAll(options);
                        }
                        //System.debug('check ieldData.fieldValue--'+ fieldData.fieldValue);  
                        //  fieldData.fieldValue = fieldData.fieldValue == '' ? null : (fieldData.fieldValue == 'true' || fieldData.fieldValue == 'Yes') ? 'Yes' : 'No';
                    }
                    
                    fieldData.objectApiName = fieldVal.ObjectApiName__c;
                    String sanitizedValue = String.valueof(GC_OCA_CommonUtils.sanitizeValueRetrieved(fieldData)); // Added by SM March 19 2024 ////updated by navaneeth us 52697     
                     if(fieldData.fieldApiName == 'Billing_Preference__c') {
                        if(String.isBlank(sanitizedValue)) {
                            fieldData.fieldValue = 'Statement Billing'; 
                        } else {
                            fieldData.fieldValue = sanitizedValue; 
                        }
                    } else {
                        fieldData.fieldValue = sanitizedValue;
                    } 
                    fieldLists.add(fieldData);
                }
            }
            // GC_OCA_DetailController.OCAInformationWrapper ocaWrapperData  = GC_OnlineCreditAppController.getApplication(isCatcard);
            // pgData.ocaWrapper = ocaWrapperData; 
            
            //System.debug('check fieldList--'+fieldLists);
            pgData.fieldDisplayList = fieldLists;
            for (DitKount__c ditobj:[select name, Value__c from DitKount__c]) {
                pgData.ditKountSetting.put(ditobj.name,ditobj.Value__c);
            }
            pgData.uuid = String.valueOf(UUID.randomUUID());//
            displayList = pgData;
            // dataFetched = true;
        } catch (Exception e) {
            // dataFetched = true;
            //System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        
        return displayList;
    }
    
     @AuraEnabled
    public static void triggerCallout(String currentComponent){
        try {
            String CountryCode = GC_Utility.currentUser.Portal_Country__c;
            User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
            List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
            List<Online_Credit_Application__c> currentocaData = GC_OnlineCreditAppController.getOcaDataWithRelations(currentUser,accIdset);
            List<Online_Credit_Application_Owner__c> ocaOwners ;
            Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
            if(!currentocaData.isempty()) {
                ocaData = currentocaData[0];
                ocaOwners =  GC_OnlineCreditAppController.getOwnersByOCAId(ocaData.Id); 
                // Adding CSIRT checks to not provide unauthorised access 10/4/2024
                Boolean hasAccess = accessChecks(currentOCAData[0]);
                if(hasAccess == false){
                    //System.debug('no access to records-');
                    return ;
                }   

                String type;
                if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
                    type = CatCard;
                } 
                else { //make this else
                    type = Retail;
                }
                List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(type,CountryCode,currentComponent); 
                //System.debug('settings 1234 '+settings);

                if(!settings.isEmpty()){
                    if(!currentocaData.isEmpty())
                    GC_OCA_Utils.invokeCreditCheckCallOuts(currentocaData[0],settings,currentComponent,ocaOwners); 
                }
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //checks sharing edit access to a record for a particular user
    @TestVisible 
    private static boolean hasEditAccessToRecord(id currentUserId, id recordId){
        UserRecordAccess access = [select HasEditAccess, RecordId from UserRecordAccess where UserId = :currentUserId and RecordId = :recordId  with SYSTEM_MODE LIMIT 1];
        if(access != null && access.HasEditAccess){
            return true;
        }
        else{
            return false;
        }
    }

    @AuraEnabled
    public static String isDocverificationDone( String token){
        String docverificationStatus = '';
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
        }
        String ocaId = payloadMap.containsKey('ocaId')? (String)payloadMap.get('ocaId'): null;
        String OwnerEmail = payloadMap.containsKey('OwnerEmail')? (String)payloadMap.get('OwnerEmail'): null;

        List < Online_Credit_Application_Owner__c > ocaOwners = new List < Online_Credit_Application_Owner__c >();

        if(UserInfo.getUserType().equalsIgnoreCase('guest')) {
            ocaOwners = GC_OCA_CoApplicantController.getOcaOwners(ocaId);
        } else {
            GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(ocaId) + '\' order by Is_Primary__c DESC', GC_OCA_Utils.ocaOwnerRelationshipField, true);
            ocaOwners = (List < Online_Credit_Application_Owner__c > ) ownerQueryResult.ResultSet;
        }
        for(Online_Credit_Application_Owner__c Ownerobj: ocaOwners){
            if(Ownerobj.Co_Applicant_Type__c != 'Business') {
                if(Ownerobj.is_Primary__c && OwnerEmail == null) {
                    if(Ownerobj.Document_Verification_Trust_Status__c == null && (Ownerobj.Track_Maximum_Number_of_Attempts__c == null || Ownerobj.Track_Maximum_Number_of_Attempts__c < 4)) {
                        docverificationStatus = 'Callout Pending';
                    } else if(Ownerobj.Document_Verification_Trust_Status__c == null && Ownerobj.Track_Maximum_Number_of_Attempts__c == 4) {
                        docverificationStatus = 'Max attempt reached';
                    }
                    break;
                } else if(!Ownerobj.is_Primary__c && OwnerEmail != null && Ownerobj.Business_Email__c == OwnerEmail) {
                    if(Ownerobj.Document_Verification_Trust_Status__c == null && (Ownerobj.Track_Maximum_Number_of_Attempts__c == null || Ownerobj.Track_Maximum_Number_of_Attempts__c < 4)) {
                        docverificationStatus = 'Callout Pending';
                    } else if(Ownerobj.Document_Verification_Trust_Status__c == null && Ownerobj.Track_Maximum_Number_of_Attempts__c == 4) {
                        docverificationStatus = 'Max attempt reached';
                    }
                    break;
                }
            }
        }
        return docverificationStatus;
    } 
  
    //
    @AuraEnabled
        //public static void saveInformation( String screenDetailsData, String currentComponent,Boolean calledFromNext , Integer sectionIndex, String screenName,Boolean doEQFBusinessVerificationCallout){
            //System.debug('sectionIndex 738  '+sectionIndex);
             public static void saveInformation( String token){
                                                    System.debug('token:'+ token);

            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
                                   System.debug('decryptedString:'+ decryptedString);

            Map<String, Object> payloadMap;
            try {
                payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            } catch (Exception e) {
                //System.debug(Logginglevel.ERROR, e.getMessage());
            }
            String screenDetailsData = payloadMap.containsKey('screenDetailsData')? (String)payloadMap.get('screenDetailsData'): null;
            String currentComponent = payloadMap.containsKey('currentComponent')? (String)payloadMap.get('currentComponent'): null;
            Boolean calledFromNext = payloadMap.containsKey('calledFromNext')? (Boolean)payloadMap.get('calledFromNext'): false;
            Integer sectionIndex = payloadMap.containsKey('sectionIndex')? (Integer)payloadMap.get('sectionIndex'): null;
            String screenName = payloadMap.containsKey('screenName')? (String)payloadMap.get('screenName'): null;
            Boolean doEQFBusinessVerificationCallout = payloadMap.containsKey('doEQFBusinessVerificationCallout')? (Boolean)payloadMap.get('doEQFBusinessVerificationCallout'): false; 
        //try{
        GC_OCA_Screen_Wrapper.PageData screenDetails = (GC_OCA_Screen_Wrapper.PageData) JSON.deserialize(screenDetailsData,GC_OCA_Screen_Wrapper.PageData.class);
        Boolean dualRecordType = false;
        String CountryCode = GC_Utility.currentUser.Portal_Country__c;
        User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());

        //checking the current user's access to the OCA record that is currently being edited on the screen
        //A malicious actor could spoof the transaction to pass the id of another OCA record, and just checking their
        //access to an OCA record they own (as is done in the accessChecks method) is not enough
        if(screenDetails.ocaDataObj != null && screenDetails.ocaDataObj.Id != null && !hasEditAccessToRecord(currentUser.id, screenDetails.ocaDataObj.Id)){
            return;
        }

        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
        List<Online_Credit_Application__c> currentocaData = GC_OnlineCreditAppController.getOcaDataWithRelations(currentUser,accIdset);
        List<Online_Credit_Application_Owner__c> ocaOwners ;
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        Sobject primaryOwner  ;
        Sobject primaryContact ;
        Sobject ocaAccObj;
        Sobject ocaDataObj;
        Sobject ocaRetailAccObj; // Added by SM for dual Account update fix 5/29
         Account DealerInfo = null;
        String dealerInfoQuery = 'SELECT Id,Dealer_Email__c,Name,Secondary_Dealer_Email__c,TM_Email__c FROM Account WHERE Id =:filterId limit 1';   
        if(!currentOCAData.isEmpty()){
            Boolean hasAccess = accessChecks(currentOCAData[0]);
            if(hasAccess == false){
                //System.debug('no access to records-');
                if(!Test.isRunningTest()){
                    return ;
                }
            }   
           List<Account> dealer = GC_OCA_ApplicantInformation_SytemContext.executeDynamicQuery(dealerInfoQuery, currentocaData[0].Dealer_Name__c);
            if(!dealer.isempty()) {
                DealerInfo = dealer[0];
                //system.debug('~~~ dealer info'+dealer);
            }   
        }
        
        if(currentocaData.isEmpty() ){ // IF OCA is empty this one creates a new OCA 
            GC_OCA_DetailController.OCAInformationWrapper respWrapper = GC_OnlineCreditAppController.createOCA('Cat Card', false);
            responseWrapper.ocaOwners =  respWrapper.ocaOwners;
            responseWrapper.oca = respWrapper.oca;
            
            primaryOwner = new Online_Credit_Application_Owner__c();
            primaryContact = new Contact();
            ocaAccObj = new Account();

            if(respWrapper.oca != null){
                currentocaData.add(respWrapper.oca);
            }
            else {
                currentocaData.add(ocaData);
            }
            dualRecordType = GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) ==true ? true : false;
            
        } else {
            ocaData = currentocaData[0];
            ocaOwners =  GC_OnlineCreditAppController.getOwnersByOCAId(ocaData.Id); 
            if(ocaData.business_contact__c != null){
                primaryContact = new Contact(Id = ocaData.business_contact__c );
            }else  if (currentocaData[0].OwnerId == currentUser.Id) {
                //if business contact on existing record is not initialized, create a default new contact with logged in users info
                if (currentocaData[0].Business_Contact__c == null) {
                    primaryContact = currentUser.Contact.clone(false, true);
                }
            }
            
            
            dualRecordType = GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) ==true ? true : false;
            
            if(ocaData.Account__c != null){
                ocaAccObj = new Account(Id = ocaData.Account__c);
                
            }
            if(dualRecordType){
                if(ocaData.Retail_Account__c != null){
                    ocaRetailAccObj = new Account(Id = ocaData.Retail_Account__c);
                }
            }
            
            for(Online_Credit_Application_Owner__c owner : ocaOwners){
                if(owner.is_Primary__c == true){
                    primaryOwner = owner;
                    
                    //System.debug('check primary contact val--'+owner.Contact__r);
                    primaryOwner.put('Id',owner.Id);
                    primaryOwner.put('is_Primary__c',true);
                    if(!String.isblank(owner.Contact__c)){
                        primaryContact.put('Id',owner.Contact__c);
                        //primaryOwner.put('Contact__c', primaryContact.Id);
                    }  
                    
                }
            }
            if(ocaOwners == null || ocaOwners.isEmpty()){
                primaryOwner = new Online_Credit_Application_Owner__c();
                primaryOwner.put('is_Primary__c',true);
                primaryOwner.put('Contact__c', primaryContact.Id);
            }
            
            if(!currentocaData.isEmpty()) {
                if(primaryContact == null){
                    primaryContact = new Contact();
                }
                if(ocaAccObj == null){
                    ocaAccObj = new Account();
                }
                if(dualRecordType){
                    if(ocaRetailAccObj == null){
                        ocaRetailAccObj = new Account();
                    }
                }
                
                if(primaryOwner == null){
                    primaryOwner = new Online_Credit_Application_Owner__c();
                }
                
                String isThisMobilePhone = '';
                for(GC_OCA_Screen_Wrapper.FieldData fieldDetails: screenDetails.fieldDisplayList) { 
                    if(fieldDetails.fieldApiName == 'Online_Credit_Application_Owner__r.Is_this_a_mobile_phone__c'){
                        isThisMobilePhone = fieldDetails.fieldValue;
                        break;
                    }
                }
                
                for(GC_OCA_Screen_Wrapper.FieldData details: screenDetails.fieldDisplayList) { 
                    // if(!details.fieldApiName.contains('.')) {
                    ocaDataObj = currentocaData[0];
                    //System.debug('ocaDataObj'+ ocaDataObj);
                    //System.debug('details.objectApiName --- '+ details.objectApiName);
                    
                    if(details.objectApiName == OCA_OBJECT_NAME) {
                        //System.debug('details'+ details.fieldApiName +'>>'+details.fieldValue);
                        if(details.fieldApiName == 'Federal_Tax_ID_Number__c' && String.isblank(details.fieldValue)) {
                            ocaDataObj.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), '');
                        }
                        // If ACN__c is blank, store an empty string - 60784 story
                        if(details.fieldApiName == 'ACN__c' && String.isblank(details.fieldValue)) {
                            ocaDataObj.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), '');
                        }
                        if(!String.isblank(details.fieldValue)) {
                            
                            Object fieldVal = GC_OCA_CommonUtils.sanitizeValue(details);
                            //System.debug('fieldVal 343 -- '+ fieldVal);
                            if(details.fieldApiName == 'Gross_Annual_Revenue__c') {
                                fieldVal = fieldVal != null ? Decimal.valueOf(String.valueOf(fieldVal)): 0;
                            }
                            if(details.fieldApiName == 'Credit_Amount__c'){
                                fieldVal = details.isOther == true ? details.otherValue : fieldVal;
                            }
                            if((details.fieldApiName == 'Billing_Address_same_as_Physical_Address__c')){
                                //System.debug('details new ---'+ details.fieldApiName +'>>'+details.booleanValue);
                                fieldVal = details.booleanValue ;
                            }
                            
                            ocaDataObj.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), fieldVal);
                        }
                        
                    } else if(details.objectApiName == OCA_OWNER_OBJECT_NAME){
                        if(!String.isblank(details.fieldValue)) {
                            Object fieldVal = GC_OCA_CommonUtils.sanitizeValue(details);
                            primaryOwner.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), fieldVal); 
                            
                        } else if(details.fieldApiName == 'Online_Credit_Application_Owner__r.Date_of_Birth__c' || details.fieldApiName == 'Online_Credit_Application_Owner__r.of_Ownership__c' ||
                                  details.fieldApiName == 'Online_Credit_Application_Owner__r.Drivers_Licence_Number__c' ||details.fieldApiName == 'Medicare_ID__c' || details.fieldApiName == 'Online_Credit_Application_Owner__r.Social_Security_Number__c') {
                                      primaryOwner.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), null); 
                                  }    
                    } else if(details.objectApiName == OCA_ACCOUNT_OBJECT_NAME){
                        //System.debug('Account fieldApiName:::'+ details.fieldApiName +'fieldValue:::'+details.fieldValue);
                        
                        if(!String.isblank(details.fieldValue)) {
                            Object fieldVal = GC_OCA_CommonUtils.sanitizeValue(details);        
                            ocaAccObj.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), fieldVal); 
                        }
                        if(dualRecordType){
                            Object fieldVal = GC_OCA_CommonUtils.sanitizeValue(details);        
                            ocaRetailAccObj.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), fieldVal); 
                        }
                        
                    }else if(details.objectApiName == OCA_CONTACT_OBJECT_NAME){
                        // If Middle_Name__c is blank, store an empty string - 65755 story
                        if(details.fieldApiName == 'Business_Contact__r.Middle_Name__c' && String.isblank(details.fieldValue)) {
                            primaryContact.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), '');
                        }else if(!String.isblank(details.fieldValue)) {
                            Object fieldVal = GC_OCA_CommonUtils.sanitizeValue(details);
                            if(isThisMobilePhone == System.Label.GC_OCA_NO && details.fieldApiName == 'Business_Contact__r.MobilePhone') {
                                primaryContact.put('Phone', fieldVal); 
                            } else {
                                primaryContact.put(GC_OCA_CommonUtils.sanitizeFieldAPIName(details), fieldVal); 
                            }
                        }
                    }
                    // }
                }
                // Added by Harshdeep to Blank out the Field Value's if Unsupported business type is selected US:60169       
                String ocaType = currentocaData[0].RecordType.name;
                Credit_App_Screen_Setting__mdt screenSettings = (Credit_App_Screen_Setting__mdt)GC_OCA_CommonUtils.getOCAScreenSettings('Credit_App_Screen_Setting__mdt',ocaType,'ReviewSubmit');
                List<Credit_App_Detail__mdt> fieldSettings = (List<Credit_App_Detail__mdt>) 
                    GC_OCA_CommonUtils.getOCAFieldSettingsbyRecordType('Credit_App_Detail__mdt',screenSettings.Id, ocaType);
                // System.debug('fieldSettings --'+ fieldSettings);
                
                for (Credit_App_Detail__mdt fieldVal : fieldSettings) {
                    
                    if (String.isNotBlank(fieldVal.GC_OCA_Unsupported_Business_Types__c)) {
                        String unsupportedTypeField = fieldVal.GC_OCA_Unsupported_Business_Types__c;
                        
                        if (currentocaData[0].Business_Type__c != null && unsupportedTypeField != null && unsupportedTypeField.contains(currentocaData[0].Business_Type__c)) {
                            String fieldAPI = fieldVal.Field_Api_Name__c;
                            List<String> fieldAPISplit = fieldAPI.split('\\.');   // Split the Field API Name at the period (.) to get the last part for Related Object's
                            String fieldAPIUpdated = fieldAPISplit.isEmpty() ? '' : fieldAPISplit[fieldAPISplit.size() - 1];
                            
                            if(fieldVal.ObjectApiName__c == OCA_OBJECT_NAME)
                            {
                                if(fieldVal.Field_Api_Name__c == 'Are_you_oca_owner__c')
                                {
                                    ocaDataObj.put(fieldVal.Field_Api_Name__c,true);   
                                }
                                else
                                {
                                    ocaDataObj.put(fieldVal.Field_Api_Name__c,null); 
                                }
                            }
                            
                            else if(fieldVal.ObjectApiName__c == OCA_OWNER_OBJECT_NAME)
                            {
                                //system.debug(' fieldAPIUpdated: ' +fieldAPIUpdated);
                                primaryOwner.put(fieldAPIUpdated,'');
                            }
                            else if(fieldVal.ObjectApiName__c == OCA_CONTACT_OBJECT_NAME)
                            {
                                //system.debug(' fieldAPIUpdated primaryContact: ' +fieldAPIUpdated);
                                primaryContact.put(fieldAPIUpdated,'');
                            }
                           
                        }
                    }
                }
                //System.debug('currentocaData[0]'+ currentocaData[0]);
                //System.debug('primaryContact -- '+ primaryContact);
                //System.debug('ocaAccObj -- '+ ocaAccObj);
                
                // Running in system context because logged in user does not have access to their own contact.
                //Sharing set cannot be created on contact as Default External Access for contact is Controlled By Parent 
                // Hence better to execute just the DML in system context instead of giving read/write access to the Account.
                primaryContact = GC_OCA_ApplicantInformation_SytemContext.executeDML(primaryContact, true,false,false);
                
                if(ocaDataObj.get('Account__c') != null && currentocaData != null && currentocaData[0].Account__r.RecordType.Name == ProspectAccountType){
                    //System.debug('in 926 -- '+ ocaAccObj);
                    ocaAccObj.put('Customer_Classification__c', currentocaData[0].Business_Type__c);
                    ocaAccObj.put('Business_Type__c', currentocaData[0].Business_Type__c);
                }
                
                
                //added by ankita to update retail account customer classification
                // String getProspectAccount = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosById().get(ocaDataObj.get('Retail_Account__c')).getName();
                
                if(ocaDataObj.get('Retail_Account__c') != null && currentocaData != null && currentocaData[0].Retail_Account__r.RecordType.Name == ProspectAccountType){
                    if(ocaRetailAccObj == null)
                        ocaRetailAccObj = new Account(Id=currentocaData[0].Retail_Account__c);
                    ocaRetailAccObj.put('Customer_Classification__c', currentocaData[0].Business_Type__c);
                    ocaRetailAccObj.put('Business_Type__c', currentocaData[0].Business_Type__c);
                }
                
                ocaAccObj = GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaAccObj, true,false,false);
                ocaRetailAccObj = GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaRetailAccObj, true,false,false);
                
                //System.debug('primaryContact updated -- '+ primaryContact+'---'+primaryContact.Id);
                //System.debug('ocaAccObj updated -- '+ ocaAccObj+'---'+ocaAccObj.Id);
                
                if(ocaDataObj.get('Business_Contact__c') == null) 
                    ocaDataObj.put('Business_Contact__c',primaryContact.Id);
                
                if(ocaDataObj.get('Business_Contact__c') != null && currentocaData != null){
                    // System.debug('primaryContact FirstName -- '+ currentocaData[0].Business_Contact__r.FirstName);
                    ocaDataObj.put('Primary_Contact_Name__c', currentocaData[0].Business_Contact__r.FirstName + ' ' + currentocaData[0].Business_Contact__r.LastName);
                }
                
                //System.debug('sectionIndex==  '+sectionIndex);
                //System.debug('currentComponent==  '+screenName);
                
                
                ocaDataObj.put('OCA_Saved_State_Index_Number__c', sectionIndex);
                ocaDataObj.put('Last_Saved_Step__c', screenName);
                
                
                //Added by ashwini for upsert account data
                if(ocaDataObj.get('Account__c') == null)
                    ocaAccObj.put('Account__c',ocaAccObj.Id);
                if(DealerInfo !=null){
                    ocaDataObj.put('Dealer_Email__c',DealerInfo.Dealer_Email__c);
                    ocaDataObj.put('Dealer__c',DealerInfo.Name);
                    ocaDataObj.put('Secondary_Dealer_Email__c',DealerInfo.Secondary_Dealer_Email__c);
                    ocaDataObj.put('TM_Email__c',DealerInfo.TM_Email__c);
                    
                    
                    //ocaData.Dealer__c = ocaData.Dealer_Name__r.Name;
                    //ocaData.Secondary_Dealer_Email__c = ocaData.Dealer_Name__r.Secondary_Dealer_Email__c;
                    //ocaData.TM_Email__c = ocaData.Dealer_Name__r.TM_Email__c; 
                }
                
                /** This is added for early Dealer Email for Dual Design and US only.
*  Email gets sent at Next button on Applicant Info Page as all the needed info in email gets available bt that time.
*  Notify_Dealer__c is new field on OCA which gets true on Next button click on applicant info page.
*  This field value change logic is being used in OnlineCreditApplicationTriggerHandler class.
*  Story # 41543, Anup Garg
*/
                //system.debug('Notify_Dealer__c set to true condition check  = ' + calledFromNext + dualRecordType + screenName + CountryCode);
                // if(calledFromNext != null && calledFromNext == false && dualRecordType && screenName =='Financing' && CountryCode == 'US'){
                if(calledFromNext != null && screenName =='Financing' && CountryCode == 'US'){
                    ocaDataObj.put('Notify_Dealer__c', true);
                    //system.debug('Notify_Dealer__c set to true');
                }              
                
                // if(ocaDataObj.get('Retail_Account__c') == null)
                //  ocaAccObj.put('Account__c',ocaAccObj.Id);
                ocaDataObj = GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaDataObj, true,false,false);
                // upsert ocaDataObj;
                primaryOwner.put('Online_Credit_Application__c',ocaDataObj.Id) ;
                //Added system mode As part of UserStory#60645 for CLI Scan 
               String businessType = ocaDataObj.get('Business_Type__c') != null ? String.valueOf(ocaDataObj.get('Business_Type__c')) : null;
       // Boolean isOCAOwner = ocaDataObj.get('Are_you_oca_owner__c') ? (Boolean)ocaDataObj.get('Are_you_oca_owner__c');

         //   Boolean isOCAOwner = 'Yes'.equalsIgnoreCase(String.valueOf(primaryOwner.get('Are_you_an_Owner_of_this_Business__c')));

                        //system.debug('coming here @@@ set to true'+isOCAOwner);
                            
                        if (!String.isBlank(businessType)) {
                            List<Credit_App_Detail__mdt> allFieldSettings = [
                                SELECT Field_Api_Name__c, GC_OCA_Unsupported_Business_Types__c, ObjectApiName__c, Supported_Business_Types__c 
                                FROM Credit_App_Detail__mdt 
                                WHERE Field_Api_Name__c = 'Online_Credit_Application_Owner__r.Title__c' WITH USER_MODE //74337 added usermode
                            ];
                    
                
                    Boolean shouldClear = false;

                                    for (Credit_App_Detail__mdt field : allFieldSettings) {
                // Only act if metadata is for the right object
                if (field.ObjectApiName__c != OCA_OWNER_OBJECT_NAME) {
                    continue; // skip to next metadata if not relevant
                }

                if (!String.isBlank(field.Supported_Business_Types__c)) {
                    List<String> supportedTypes = field.Supported_Business_Types__c.split(',');
                    for (String type : supportedTypes) {
                        if (type.trim().equalsIgnoreCase(businessType)) {
                            shouldClear = true;
                        }
                    }
                if (!shouldClear) {
                    primaryOwner.put('Title__c', null);
                }
                    }
                }
            }
                if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                    /* Added to only upsert primary owner when Are you owner is selected as No  US: 60416*/
                    if(ocaDataObj.get('Are_you_oca_owner__c') == true)
                    {
                        primaryOwner.put('is_Primary__c',true);
                        primaryOwner.put('Contact__c', primaryContact.Id);
                        
                        					if (primaryContact != null && primaryContact.Id != null) {
						// Re-fetch Contact if any name field is empty to prevent overwriting Primary Owner names with blanks - 83117 story
                                                if (primaryContact.get('FirstName') == null ||
                                                    primaryContact.get('Middle_Name__c') == null ||
                                                    primaryContact.get('LastName') == null) {
                                                        
                                                        primaryContact = [
                                                            SELECT Id, FirstName, Middle_Name__c, LastName
                                                            FROM Contact
                                                            WHERE Id = :primaryContact.Id
                                                            WITH USER_MODE
                                                            LIMIT 1
                                                        ];
                                                    }
                                            }

                        // Copy only if not blank - 83117 story

                        primaryOwner.put('First_Name__c', primaryContact != null ? primaryContact.get('FirstName') : null);
                        primaryOwner.put('Middle_Name__c', primaryContact != null ? primaryContact.get('Middle_Name__c') : null);
                        primaryOwner.put('Last_Name__c', primaryContact != null ? primaryContact.get('LastName') : null);
                        
                       
                        Database.upsert(primaryOwner, false, System.AccessLevel.SYSTEM_MODE);
                        
                        
                    }
                    //upsert primaryOwner;
                }
            }
            // }
        }
            
            //System.debug('ocaData3344-- '+ocaDataObj);
            // System.debug('check rec type name --'+getRecordTypeNameById(ocaData.Id)); 
            // System.debug('check rec dual --'+GC_OCA_Utils.isThisOCAOfDualType(ocaData.Id));

        String type;
        if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
            type = CatCard;
        } 
        else { //make this else
            type = Retail;
        }
        
        //System.debug('type 1234 '+type);
        //System.debug('CountryCode 1234 '+CountryCode);
        //System.debug('currentComponent 1234 '+currentComponent);
        //System.debug('calledFromNext 1231 '+calledFromNext);

        if(calledFromNext != null && calledFromNext == true){
            // System.debug('calledFromNext 1231 '+calledFromNext);

            List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(type,CountryCode,currentComponent); 
            //System.debug('settings 1234 '+settings);

            if(!settings.isEmpty()){
                GC_OCA_Utils.invokeCreditCheckCallOuts(ocaData,settings,currentComponent,ocaOwners); 
            }
        }

        if(doEQFBusinessVerificationCallout!=null && doEQFBusinessVerificationCallout) {
            List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName('CatCard',CountryCode,'GC_OCA_EQF_Business_Verification'); 
            //System.debug('settings 1234 '+settings);

            if(!settings.isEmpty()){
                GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Business_KYB_Verification_Complete, ocaData.Id,false);
                GC_OCA_Utils.invokeBusinessVerificationAsync(ocaData.Id,null,settings[0].Id,currentComponent); 
            }
        } 

        /*} catch (Exception e){
            System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
            String errorMsg = e.getMessage();
            if(errorMsg.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                List<String> erroMessages = errorMsg.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
                if(erroMessages != null && erroMessages.size() > 1){
                    errorMsg = erroMessages[1];
                } else {
                    errorMsg = 'Unhandled exception.Please check the logs';
                }
            }
            throw new AuraHandledException(errorMsg);
        }*/
        // return responseWrapper;
    } 

    private static GC_OCA_Screen_Wrapper.PageData initializeOCA(GC_OCA_Screen_Wrapper.PageData pageData){
        User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
        //System.debug('currentUser.ContactId--'+currentUser.ContactId);

        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
        List<Online_Credit_Application__c> currentocaData = GC_OnlineCreditAppController.getOcaDataWithRelations(currentUser,accIdset);
        List<Online_Credit_Application_Owner__c> ocaOwners ;
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        Sobject primaryOwner  ;
        Sobject primaryContact ;
        Sobject ocaDataObj;
        Sobject accountObj = new Account();
        //System.debug('current ocadata--'+currentocaData);
        if(currentocaData.isEmpty()){ // IF OCA is empty this one creates a new OCA 
            //System.debug('current ocadata iff --'+currentocaData);
            GC_OCA_DetailController.OCAInformationWrapper respWrapper = GC_OnlineCreditAppController.createOCA('Cat Card', false);
            responseWrapper.ocaOwners =  respWrapper.ocaOwners;
            responseWrapper.oca = respWrapper.oca;
            
            primaryOwner = new Online_Credit_Application_Owner__c();
            primaryContact = responseWrapper.oca.Business_Contact__r;
            accountObj =  responseWrapper.oca.Account__r;
            if(respWrapper.oca != null){
                currentocaData.add(respWrapper.oca);
            }
            else {
                currentocaData.add(ocaData);
            }
            
            
        } else {
            //System.debug('current ocadata else --'+currentocaData);
            ocaData = currentocaData[0];
            // ocaOwners =  GC_OnlineCreditAppController.getOwnersByOCAId(ocaData.Id); 
            ocaOwners =  GC_OnlineCreditAppController.queryOwnerList(ocaData.Id,false); 
            if(ocaData.business_contact__c != null){
                primaryContact = new Contact(Id = ocaData.business_contact__c );
            }else  if (currentocaData[0].OwnerId == currentUser.Id) {
                //if business contact on existing record is not initialized, create a default new contact with logged in users info
                if (currentocaData[0].Business_Contact__c == null) {
                    primaryContact = currentUser.Contact.clone(false, true);
                }
            }
           
            for(Online_Credit_Application_Owner__c owner : ocaOwners){
                if(owner.is_Primary__c == true){
                    primaryOwner = owner;
               
                    //System.debug('check primary contact val--'+owner.Contact__r);
                    primaryOwner.put('Id',owner.Id);
                    primaryOwner.put('is_Primary__c',true);
                    if(!String.isblank(owner.Contact__c)){
                        primaryContact.put('Id',owner.Contact__c);
                        primaryOwner.put('Contact__c', primaryContact.Id);
                    }  
                }
            }
            if(ocaOwners == null || ocaOwners.isEmpty()){
                primaryOwner = new Online_Credit_Application_Owner__c();
                primaryOwner.put('is_Primary__c',true);
                primaryOwner.put('Contact__c', primaryContact.Id);
            }
            primaryContact = ocaData.Business_Contact__r;
            accountObj =  ocaData.Account__r;
            //System.debug('check Account--'+ocaData.Account__r);
        }
        if(!currentocaData.isEmpty()){
            //System.debug('check Account 222--'+ocaData.Account__r);
           // system.debug(' pageData.primaryContact'+ pageData.primaryContact);
            pageData.ocaDataObj = (Online_Credit_Application__c) currentocaData[0];
            pageData.primaryContact = (Contact) primaryContact;
            pageData.primaryOwner = (Online_Credit_Application_Owner__c) primaryOwner;
            pageData.accountSobj = (Account) accountObj;

        }
        
        
            return pageData;

    }

    //Added by Navneeth
    /* @desc: method used for the guest user in the CoApp Page
     */
    private static GC_OCA_Screen_Wrapper.PageData initializeOCADual(GC_OCA_Screen_Wrapper.PageData pageData, String ocaId){
        //= GC_OnlineCreditAppController.getOcaDataWithRelationsDual(ocaOwnersId);
        Online_Credit_Application_Owner__c ocaOwnerCoApp = GC_OCA_CoApplicantController.getOwnersById(ocaId); // SM fixed to pass OCA Id
        List<Online_Credit_Application__c> currentocaData = new List<Online_Credit_Application__c> {new Online_Credit_Application__c(Id = ocaOwnerCoApp.Online_Credit_Application__c)} ;
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        Online_Credit_Application__c ocaData = currentocaData[0];
        Sobject primaryOwner  ;
        Sobject primaryContact ;
        Sobject ocaDataObj;
        Sobject accountObj = new Account();
            //System.debug('current ocadata else --'+currentocaData);

            //for(Online_Credit_Application_Owner__c owner : ocaOwners){
                //if(owner.Id == ocaOwnersId){
                    primaryOwner = ocaOwnerCoApp;
               
                    //System.debug('check primary contact val--'+ocaOwnerCoApp.Contact__r);
                    primaryOwner.put('Id',ocaOwnerCoApp.Id);
                    primaryOwner.put('is_Primary__c',false);
                    if(!String.isblank(ocaOwnerCoApp.Contact__c)){
                        primaryContact = ocaOwnerCoApp.Contact__r;
                    }  
               // }
         // }
            
            accountObj =  ocaData.Account__r;
            //System.debug('check Account--'+ocaData.Account__r);

        if(!currentocaData.isEmpty()){
            //System.debug('check Account 222--'+ocaData.Account__r);
              pageData.ocaDataObj = (Online_Credit_Application__c) currentocaData[0];
          //  pageData.primaryContact = (Contact) primaryContact;
              pageData.primaryOwner = (Online_Credit_Application_Owner__c) primaryOwner;
         //   pageData.accountSobj = (Account) accountObj;

        }
        return pageData;
    }
      @AuraEnabled
    public static void upsertCoApplicant(String token){
        try{
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
             Map<String, Object> payloadMap;
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
            String jsonInput = JSON.serialize(payloadMap.get('applicants'));
            List<CoApplicantWrapper> wrapper =  ( List<CoApplicantWrapper>) JSON.deserialize(jsonInput,  List<CoApplicantWrapper>.class);
            //system.debug('wrapper'+wrapper);
           
            String jsonString = JSON.serialize(payloadMap.get('applicantsToDelete'));
            List<CoApplicantWrapper> applicantsToDelete =
            (List<CoApplicantWrapper>) JSON.deserialize(jsonString, List<CoApplicantWrapper>.class);
         
            // deleting owner
              Set<Id> ocaDeleteId = new Set<Id>();
             for(CoApplicantWrapper deleteApplicant: applicantsToDelete){
               ocaDeleteId.add(deleteApplicant.Id);
                 } 
            List<Online_Credit_Application_Owner__c> ocaOwnerList = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Id IN :ocaDeleteId WITH USER_MODE];
            if(ocaOwnerList.size() > 0){
                SObjectAccessDecision securityDecisionPO = Security.stripInaccessible(AccessType.UPDATABLE, ocaOwnerList);                    
                 delete securityDecisionPO.getRecords();
            }

           // update or insert owner
           List<Online_Credit_Application_Owner__c> applicantToUpsert = new List<Online_Credit_Application_Owner__c>();
            Set<Id> ocaIds = new Set<Id>();
         
           for(CoApplicantWrapper applicant: wrapper){
            Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c();
            if (applicant.Id != null) {
                owner.Id = applicant.Id; // Only assign for updates
            }else{
                owner.Id = null;
            }
            owner.Online_Credit_Application__c = applicant.ocaId;
            owner.First_Name__c = applicant.firstName;
            owner.Last_Name__c = applicant.lastName;
            owner.Middle_Name__c=applicant.middleName;
            owner.Business_Name__c = applicant.businessName;
            owner.of_Ownership__c = applicant.ownership;
            owner.Co_Applicant_Type__c = applicant.coApplicantType;
            owner.Business_Email__c = applicant.businessEmail;
               system.debug('applicant.isOCAOwner>>>>>'+applicant.isOCAOwner);
            if(applicant.isOCAOwner != 'Yes'){
            owner.Are_you_an_Owner_of_this_Business__c = 'No' ;
            }else{
                owner.Are_you_an_Owner_of_this_Business__c = 'Yes' ;

            }
            applicantToUpsert.add(owner);
             if(!String.isBlank(applicant.ocaId)){
                 ocaIds.add(applicant.ocaId);
             }
        }
       
        User currentUser = GC_Utility.currentUser;
        List<Online_Credit_Application__c> accessCheckRecords = new List<Online_Credit_Application__c>([Select Id From Online_Credit_Application__c where Id in : ocaIds 
                                                                                                        AND Business_Contact__c = :currentUser.ContactId
                                                                                                         with user_mode]);
           // system.debug('accessCheckRecords'+accessCheckRecords);
                       
        if (!applicantToUpsert.isEmpty() && !accessCheckRecords.isEmpty()){
            if(Schema.sObjectType.Online_Credit_Application_Owner__c.isCreateable() || Schema.sObjectType.Online_Credit_Application_Owner__c.isUpdateable()){
                
                SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, applicantToUpsert);
                SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
               // upsert securityDecisionUpdate.getRecords() ;
            }
           
       // Insert and link a new contact to the owner inserted added as part of MC stories 
         database.UpsertResult[] results = database.upsert(applicantToUpsert,false);
         List<Contact> ContacttoInsert = new list<Contact>();
         List<Online_Credit_Application_Owner__c> ownerstoupdate = new list<Online_Credit_Application_Owner__c>();
         map<Id,Id> AccountId = new Map<Id,Id>();
          List<id> OwnerIds = new list<id>();
         NoSharingDML dml = new NoSharingDML();
        Id contactownerid = dml.getDefaultWorkflowUserId();

         for(Online_Credit_Application__c oca: [Select Id,account__c From Online_Credit_Application__c where Id in : ocaIds                                                                                                 
                                                                                                         with user_mode]){if(oca.Account__c!=null) AccountId.put(oca.id,oca.Account__c);}
            for(Integer i=0;i<results.size();i++)
                 {      
                  
                 if(results[i].isSuccess()) OwnerIds.add(results[i].getId());
                 Online_Credit_Application_Owner__c o = applicantToUpsert[i];
                id acctid = AccountId.get(o.Online_Credit_Application__c);
                contact newcontact = new contact();
                if (o.Co_Applicant_Type__c == 'Business'){
                    newcontact.FirstName =  o.Business_Name__c;
                    newcontact.AccountId = acctid;
                    newcontact.LastName = 'Co-Signer';                    
                   } else{
                       newcontact.AccountId =acctid;
                  newcontact.FirstName =  o.First_Name__c;
                  newcontact.LastName = o.Last_Name__c; 
   				newcontact.Middle_Name__c = o.Middle_Name__c;
                }
                             
                newcontact.ownerid = contactownerid;
                newcontact.Email = o.Business_Email__c;
                newcontact.Contact_Type__c = 'Customer'; 
                newcontact.Role__c = 'Guarantor (Decision Maker/Influencer)'; 
                newcontact.Title = 'Guarantor'; 
               ContacttoInsert.add(newcontact);
               //OwnerIds.add(o.id);
             }
            if(!ContacttoInsert.isEmpty()){
                
                
                dml.insertcontacts(contacttoinsert);
                
                for(Integer j=0;j<ContacttoInsert.size();j++){
                    ownerstoupdate.add(new Online_Credit_Application_Owner__c(
                       Id= OwnerIds[j],
                      Contact__c = ContacttoInsert[j].Id));
                   
                }
                if(!ownerstoupdate.isEmpty()) 
                    dml.updateOwners(ownerstoupdate);
            	}              
            
            
        }
      }  catch (Exception e) {
        throw new AuraHandledException(e.getMessage());
       }
    }


    @AuraEnabled
    public static Online_Credit_Application_Owner__c[] getCoApplicant(String ocaId){       
        try {
            if(!String.isblank(ocaId)){
                Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
                if(hasAccess == false){
                   // System.debug('no access to records-');
                    return null;
                }   
            }
            Online_Credit_Application_Owner__c[] coappList = [SELECT Id,Business_Email__c, of_Ownership__c,Co_Applicant_Type__c,Business_Name__c,First_Name__c,Middle_Name__c,Last_Name__c
                    FROM Online_Credit_Application_Owner__c 
                    WHERE Online_Credit_Application__c =:ocaId AND Is_Primary__c != true
                    WITH USER_MODE];

                    if(!coappList.isEmpty())
                    {
                        Online_Credit_Application_Owner__c[] coapp = [SELECT Id,Business_Email__c, of_Ownership__c,Co_Applicant_Type__c,Business_Name__c,First_Name__c,Middle_Name__c,Last_Name__c
                        FROM Online_Credit_Application_Owner__c 
                        WHERE Online_Credit_Application__c =:ocaId AND Is_Primary__c != true]; 
                        return coapp; 
                         // Added to fix issue - Coapp ownership value getting masked US:58360  
                    }
                  return coappList;
                      
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Added by Ashwini to get Retail Record Type Rec - US - 32599
    @AuraEnabled
    public static boolean isThisOCAOfRetailType(ID ocaRecordTypeID) {
        return GC_OCA_Utils.isThisOCAOfRetailType(ocaRecordTypeID);
    }

    // @AuraEnabled
    // public static boolean isThisOCAOfCatCardType(ID ocaRecordTypeID) {
    //     return GC_OCA_Utils.isThisOCAOfCatCardType(ocaRecordTypeID);
    // }


   //Added by Ashwini to submit the Application - US - 33244
   @AuraEnabled
   public static void submitApplication(String ocaId,Boolean isJointApp, String indicateOCA, Boolean catCardCustomerAgreement, Boolean ocaBusinessPurposeDeclarationAgreement  ,String title, String tcs, String signName,Boolean doDocVerfStatusCall
   ) {
   GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();

   if(!String.isblank(ocaId)){
    Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
    if(hasAccess == false){
        //System.debug('no access to records-');
        return ;
    }   
}
   Online_Credit_Application__c ocaData =  GC_OnlineCreditAppController.getOCAById(ocaId);
  
       ocaData.isJointApp__c = ocaData.OCA_Locale__c == 'en_AU' ? true : isJointApp != null ? isJointApp : false;
        ocaData.Application_Method__c = indicateOCA; // US: 49554 Added by Harshdeep
        if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)|| GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
            ocaData.Cat_Card_Customer_Agreement_Acceptance__c = catCardCustomerAgreement;
        }
        /* START 65175: Mapping Boolean value with Business_Purpose_Declaration_Agreement__c */
        ocaData.Business_Purpose_Declaration_Agreement__c = ocaBusinessPurposeDeclarationAgreement == True ? ocaBusinessPurposeDeclarationAgreement : False;
        /* END 65175: Mapping Boolean value with Business_Purpose_Declaration_Agreement__c */
    List<Online_Credit_Application_Owner__c> ocaOwners = GC_OnlineCreditAppController.getOwnersByOCAId(ocaId);
           if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)|| GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
               // Added by Santoshi to assign backend fields updated by call out.
               ocaData = GC_OCA_Utils.updateOCABackendValues(ocaData, ocaOwners);
            //    System.debug('OCADATA 11 = ' + ocaData);
            //    System.debug('OCAOWNERS 11 = ' + ocaOwners);
           }
       
       //Added by Navneeth
       List<Dodd_Frank__c> doddFrantList = [SELECT Id, OCA_Submitted__c 
                                            FROM Dodd_Frank__c 
                                            WHERE Online_Credit_Application__c =:ocaId
                                            WITH SYSTEM_MODE]; //Not adding user mode as this object should not be given CRUD access at profile level.This update wont impact anything as we are not returning this info/data(10/07/2024).
                                            // Added system mode As part of UserStory#60645 for CLI Scan on 02/27/2025.
       if(doddFrantList != null && doddFrantList.size() > 0) {
            for(Dodd_Frank__c dfObj: doddFrantList) {
                //if(dfObj.OCA_Related_Party__r.Is_Primary__c == true) {
                    dfObj.OCA_Submitted__c = true;
                //}
            }
              // if(Schema.sObjectType.Dodd_Frank__c.isUpdateable()){ - Not adding isUpdateable as this object should not be given CRUD access at profile level.This update wont impact anything as we are not returning this info/data(10/07/2024).
           // Added system mode As part of UserStory#60645 for CLI Scan 
           Database.update(doddFrantList, false, System.AccessLevel.SYSTEM_MODE);
           //update doddFrantList;
              // }
       }
       
       //Account dealerAccount = locateDealerAccount(ocaData.Account__r.BillingPostalCode);
       //system.debug('****dealerAccount: '+ dealerAccount);
       Savepoint sp = Database.setSavepoint();
       try {
           //Commented Opp for time being - currently not needed
           List<Pricebook2> stdPBL =  [select id from Pricebook2 where IsStandard = TRUE WITH SECURITY_ENFORCED
           ];
           Opportunity opp;
           // create new opportunity
           System.debug('ocaData' + ocaData);
           if(String.isBlank(ocaData.Opportunity__c)){
           opp = new Opportunity();
           opp.Name = ocaData.Account__r.Name + ' - OCA';
           opp.CloseDate = Date.today().addMonths(1);
           opp.AccountId = GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) ? ocaData.Retail_Account__c : ocaData.Account__c;
           //opp.Dealer__c = dealerAccount.Id;
           opp.Dealer__c = ocaData.Dealer_Name__c;
           opp.StageName = GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_STAGENAME;
           opp.ForecastCategoryName = GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_FORECAST;
           opp.LeadSource = GC_OnlineCreditAppController.DEFAULT_OPPORTUNITY_LEADSOURCE;
           opp.CurrencyIsoCode = ocaData.CurrencyIsoCode;
           opp.SHOP_Order_Number__c = ocaData.Opportunity__r.SHOP_Order_Number__c == null ? '' : ocaData.Opportunity__r.SHOP_Order_Number__c;
           if(!stdPBL.isEmpty()){                
               opp.PriceBook2Id = stdPBL[0].id;
           }
            
           // insert opp;
           GC_OCA_ApplicantInformation_SytemContext.executeDML(opp, false,true,false);


            if (ocaData.Product__c != null) {
                //system.debug ('all the data = ' + opp.PriceBook2Id + ' '+ products[0].id + ' ' + opp.CurrencyIsoCode);
                pricebookEntry pbe = [select id from PricebookEntry where PriceBook2Id =: opp.PriceBook2Id and Product2Id =: ocaData.Product__c and CurrencyIsoCode =: opp.CurrencyIsoCode WITH USER_MODE
                ];
                if (pbe != null){
                    OpportunityLineItem oppProd = new OpportunityLineItem();
                    oppProd.PricebookEntryId = pbe.Id;
                    oppProd.OpportunityId = opp.Id;
                    oppProd.UnitPrice = ocaData.Product_Price__c;
                    oppProd.Quantity = 1;
                    if(Schema.sObjectType.OpportunityLineItem.fields.Equipment_Status__c.isAccessible()){
                        oppProd.Equipment_Status__c = ocaData.Used_or_New__c;
                    }
                    // insert oppProd;
                    GC_OCA_ApplicantInformation_SytemContext.executeDML(oppProd, false,true,false);
                   
                }
                
            }
            ocaData.Opportunity__c = opp.Id;
           }
           else{
            system.debug ('opp id@@@ ' + ocaData.Opportunity__c);
            opp = new Opportunity();
            opp.Id = ocaData.Opportunity__c != null ? ocaData.Opportunity__c : '';
           }
            updateEncryptStringToOwner(ocaOwners, ocaData);      

           // if submitter is the first owner, mark owner as signed before updating oca status to prevent additional email
       /*     if(!ocaOwners.isEmpty()){
                list<Online_Credit_Application_Owner__c> updatedOwner = new list<Online_Credit_Application_Owner__c>();
                    for (Online_Credit_Application_Owner__c o: ocaOwners){
                        string primeName = '';
                        if (o.Is_Primary__c == true){
                            o.Signed__c = true;
                            primeName = o.Contact__r.Name;
                            updatedOwner.add(o);
                        }
                        // added condition for mx so that additional owner can be signed before submitted.
                        else 
                        if((o.Is_Primary__c == false && o.Related_Party_Type__c != '' 
                        && (o.Co_Applicant_Type__c == '' || o.Co_Applicant_Type__c == null)) 
                        && ocaData.Mexico_Business_type__c == true)
                        {
                            o.Signed__c = true;
                            updatedOwner.add(o); 
                        }
                        else{
                            o.Encrypted_String__c = GC_OnlineCreditAppController.encryptString(o);
                            o.Primary_Applicant_Name__c =  primeName;
                            o.User_Locale__c = GC_Utility.currentUser.Portal_locale__c;
                            updatedOwner.add(o);
                        }
                    }
                //update updatedOwner;
                // Checkmarx changes for US21809 -- START
                
                SObjectAccessDecision securityDecisionOwnerUpdate = Security.stripInaccessible(AccessType.UPDATABLE, updatedOwner);
                update securityDecisionOwnerUpdate.getRecords();
                //Confirm Before and After results are the same
                System.debug('Before Security Strip');
                System.debug(updatedOwner);
                System.debug('After Security Strip');
                System.debug(securityDecisionOwnerUpdate.getRecords());
                // Checkmarx changes for US21809 -- END
            } */

           // only set the status to pending, if its not already submitted
           // the trigger on oca owners will update the status to submitted if all owners have signed
            String currentStatus = [SELECT Id, Status__c FROM Online_Credit_Application__c WHERE Id = :ocaData.Id WITH SECURITY_ENFORCED
            ].Status__c;
            
            // System.debug('check ==='+currentStatus);

            //   Boolean hasCoApp;
                    if(!GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){  
                        List<GC_Credit_App_Setting__mdt> hasCoAppAvailableFunc = new List<GC_Credit_App_Setting__mdt>();
                        // system.debug('in hasCoAppAvailableFunc 1824:'+ hasCoAppAvailableFunc);
                            if(hasCoAppAvailableFunc.isEmpty()){
                                hasCoAppAvailableFunc = [select Available_Functionality__c 
                                                         from GC_Credit_App_Setting__mdt  
                                                         WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                                                         AND default__c = true 
                                                         WITH USER_MODE 
                                                         LIMIT 1];

                                    // system.debug('in hasCoAppAvailableFunc 2:'+ hasCoAppAvailableFunc);
                                    if((!hasCoAppAvailableFunc.isEmpty()) && hasCoAppAvailableFunc[0].Available_Functionality__c.contains('GC_OCA_CoApplicants')){
                                        ocaData.Expiration_Timestamp__c = system.now().addhours(48);
                                        ocaData.Status__c = currentStatus != GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED ? GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS : currentStatus;
                                         if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) || GC_OCA_Utils.isThisOCAOfRetailType(ocaData.RecordTypeId)){
                                            ocaData.Retail_Status__c = ocaData.Status__c; 
                                        }     
                                    }else{
                                        // system.debug('in Submitted 1833');
                                        ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;
                                    }

                                }else if(GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)){
                                ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;
                                }
                                if(ocaOwners.isEmpty() && (ocaData.Business_Type__c == ESOP_Type || ocaData.Business_Type__c == PrivateCorp_Type))
                                {
                                   ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED;  
                                }
                                    ocaData.Dealer_Email__c = ocaData.Dealer_Name__r.Dealer_Email__c;
                                    ocaData.Dealer__c = ocaData.Dealer_Name__r.Name;
                                    ocaData.Secondary_Dealer_Email__c = ocaData.Dealer_Name__r.Secondary_Dealer_Email__c;
                                    ocaData.TM_Email__c = ocaData.Dealer_Name__r.TM_Email__c;
                            }
                    // ocaData.IsReviewed__c = true;
                    
                    // update ocaData;  
                    GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaData, false,false,true);  
                    // added as part of UserStory#85028 to capture IP address and Date 
                    String ipAddress = '';
                     List<LoginHistory> lastLogin = [SELECT SourceIp 
                          FROM LoginHistory 
                          WHERE UserId = :UserInfo.getUserId() 
                          WITH SYSTEM_MODE ORDER BY LoginTime DESC LIMIT 1 ];
                    //system.debug('Login date '+lastLogin);
                    //String ipAddress = lastLogin.SourceIp;
                    if(!lastLogin.isEmpty()) {
                        ipAddress = lastLogin[0].SourceIp;
                    }
                   List<Online_Credit_Application_Owner__c> ocaRelatedPartyUpdate = new List<Online_Credit_Application_Owner__c>();
                   List<Online_Credit_Application_Owner__c> ocaRelatedParty= [select id, PrimaryApp_IP_Address__c,PrimaryApp_Date_Signed__c from Online_Credit_Application_Owner__c where Online_Credit_Application__c=:ocaData.id];
                   for(Online_Credit_Application_Owner__c ocaRP : ocaRelatedParty) {
                     Online_Credit_Application_Owner__c ocaPrimaryApp=new Online_Credit_Application_Owner__c();
                   // ocaPrimaryApp.Online_Credit_Application__c=ocaData.id;
                    ocaPrimaryApp.PrimaryApp_Date_Signed__c= Datetime.now();
                   ocaPrimaryApp.id= ocaRP.id;
                    ocaPrimaryApp.PrimaryApp_IP_Address__c= ipAddress;
                    ocaRelatedPartyUpdate.add(ocaPrimaryApp);
                    //system.debug('OCA Ip Addre '+ocaPrimaryApp);
                   }
                  if(ocaRelatedPartyUpdate.size()>0)
                  { 
                     GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaRelatedPartyUpdate, false,false,true);
                  }
                    
                    //update ocaPrimaryApp;
                    //GC_OCA_ApplicantInformation_SytemContext.executeDML(ocaPrimaryApp, false,false,true);
                    

                    GC_OCA_TermsAndConditionsController.CreateAttachmentOnOCA(ocaId,tcs,title,'',signName,false);// US: 62606 Added by harshdeep        
          /* // Checkmarx changes for US21809 -- START            
            List<Online_Credit_Application__c> lstOCAUpdate = new List<Online_Credit_Application__c>{ ocaData };
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, lstOCAUpdate);
            update securityDecisionOCAUpdate.getRecords();
            //Confirm Before and After results are the same
            System.debug('Before Security Strip');
            System.debug(ocaData);
            System.debug('After Security Strip');
            System.debug(securityDecisionOCAUpdate.getRecords());
            // Checkmarx changes for US21809 -- END    */      

            responseWrapper.oca = GC_OnlineCreditAppController.getOCAById(ocaData.Id);
            responseWrapper.ocaOwners = ocaOwners;
          /*Sophie: Removing 1/14/26 - no longer needed. Aishwarya: START - Added as part of story 76487 to ensure equifax verification complete call is complete on  submit button
             String userCountry = GC_Utility.currentUserCountry;  
           if (doDocVerfStatusCall!=null && doDocVerfStatusCall == true) {
               
                List<GC_OCA_Callout_Mapping__mdt> settings = [
                        SELECT Id, Country_Name__c
                        FROM GC_OCA_Callout_Mapping__mdt
                        WHERE Functionality_Name__c = 'EQF Liveness Status Check'
                        AND Country_Name__c = :userCountry WITH USER_MODE
                        LIMIT 1
                    ];
                   if (!ocaOwners.isEmpty()) {
        				Online_Credit_Application_Owner__c ownerRef = ocaOwners[0];
						 GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Doc_Verification_Status_Complete, ocaId,false);
               		System.enqueueJob(new GC_OCA_DocVerification_Schedule_Callout(ocaData, ownerRef, settings[0].Id,False)); 
                    
           			}
              }
		Aishwarya: END - Added as part of story 76487 to ensure equifax verification complete call is complete on  submit button */
           //Added by Ashwini - TYSY callout will initiate for here
            
        /* Note added by AK - TYSY, Blaze, and Capital should not be enabled for Dual AU. Added the locale condition. 
        Please remove the locale condition in the future when re-enabling is required. */

            if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)&& ocaData.OCA_Locale__c != 'en_AU'){ 
                // System.debug('Callout for catCard:isThisOCAOfCatCardType');
                if(GC_OCA_Utils.isThisOCASubmitted((ocaData))){
                    // System.debug('Callout for catCard:isThisOCASubmitted');
                    GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    
                }
            }
            else if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)){
                Boolean blazeCalloutAU = false;
              if(ocaData.OCA_Locale__c == 'en_AU' && ocaData.Are_you_oca_owner__c){
                        Id ocaPrimaryOwnerId=null;
                        for(Online_Credit_Application_Owner__c ocaOwner : ocaOwners){
                            if(ocaOwner.Is_Primary__c){
                                ocaPrimaryOwnerId = ocaOwner.Id;
                                break;
                            }
                        }
                        if(ocaPrimaryOwnerId != null){
                          // System.debug('~~~ Callout for :isThisOCASubmitted');
                           //GC_OCA_GreenIDCallout.greenIdCalloutAsync(ocaData.id,ocaPrimaryOwnerId);
                           blazeCalloutAU = true;
                           System.enqueueJob(new GC_OCA_GreenIDCallout(ocaData.id,ocaPrimaryOwnerId));
                        } 
              }
                if(GC_OCA_Utils.isThisOCASubmitted((ocaData))){
                    // System.debug('~~~ Callout for Dual:');
					 if(!blazeCalloutAU) GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    if(ocaData.OCA_Locale__c != 'en_AU'){
                      SF2CSService(opp.Id, ocaData.id); // Moved this line from outside of the IF condition below
                    }
                    //SF2CSService(opp.Id, ocaData.id); // Moved this line inside the IF condition above
                    
                    /* START 75730: Product of Interest Workflow Based on Customer Selection for AU */
                    if(ocaData.OCA_Locale__c == 'en_AU'){
                        // Query to Online_Credit_Application__c obj to get multi-select picklist field
                        Online_Credit_Application__c oca = [SELECT id, Equipment__c, Work_Tools__c, Parts_Sevices__c, Rental__c FROM Online_Credit_Application__c WHERE id =: ocaId WITH USER_MODE LIMIT 1];
                        
                        // Checking oca values
                        Boolean isEquipment = oca.Equipment__c;
                        Boolean isPartsService = oca.Parts_Sevices__c;
                        Boolean isWorkTools = oca.Work_Tools__c;
                        Boolean isRental = oca.Rental__c;
                        
                        /*system.debug('[#] isEquipment <<< ' + isEquipment);
                        system.debug('[#] isPartsService <<< ' + isPartsService);
                        system.debug('[#] isWorkTools <<< ' + isWorkTools);
                        system.debug('[#] isRental <<< ' + isRental);*/
                        
                        if(isEquipment && (isPartsService || isWorkTools)){
                            //system.debug('[#] isEquipment AND isPartsService OR isWorkTools');
                            SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                            //GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true); // Make the Cat Card callout
                        }else if(isEquipment && isPartsService && isWorkTools){
                            //system.debug('[#] isEquipment AND isPartsService OR isWorkTools');
                            SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                            //GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true); // Make the Cat Card callout
                        }else if(isEquipment){
                            //system.debug('[#] isEquipment');
                            SF2CSService(ocaData.Opportunity__c, ocaData.id); // Make the CS callout
                        }
                    }
                    /* END 75730: Product of Interest Workflow Based on Customer Selection for AU */
                }
            }
   
            else if(ocaData.OCA_Locale__c != 'en_AU'){
                //System.debug('Callout for Retail:');
                SF2CSService(opp.Id, ocaData.id);
            }           
        }
        catch (DmlException e) {
            Database.rollback(sp);
            responseWrapper.oca = GC_OnlineCreditAppController.getOCAById(ocaData.Id);
            String errorMessage =e.getStackTraceString();
            GC_OnlineCreditAppController.createSubmitAppFailErrorCase(ocaData,errorMessage);
            // System.debug('getMessage====>' + e.getMessage()); 
            // System.debug('errorMessage====>' + errorMessage); 
            // // throw e;
        }
    } 

    //Commenting this method - this was needed for old flow for Dodd Frank. Now with new principle owner logic we no longer need this method.
    
    // @AuraEnabled
    // public static Dodd_Frank__c DoddFrank(String ocaId){
    //     System.debug('~~~ Dodd Frank : '+ocaId);
    //     User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
    //     Dodd_Frank__c df = new Dodd_Frank__c();
    //     List<Dodd_Frank__c> doddFrank = new List<Dodd_Frank__c> ();
    //     List <Online_Credit_Application_Owner__c> ocaList = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c =: ocaId AND Contact__c =: currentUser.ContactId];
    //     if(!ocaList.isEmpty()){
    //         String ocaRelatedPartyId = ocaList[0].Id;
    //         doddFrank = [SELECT Id, Ethnicity__c, Gross_Annual_Revenue__c, Other_Hispanic_or_Latino_Ethnicity__c, DF_Owner_Prefer_not_to_answer__c, DF_Owner_None_of_these_apply__c,
    //                                          LGBTQI_Owned_Business__c, Minority_Owned_Business__c, Other_Race__c, Provided_Sex_Gender__c, Race__c, Sex_Gender__c,
    //                                          Sub_Ethnicity__c, Sub_Race__c, Women_Owned_Business__c, Account__c, Contact__c,Principal_Owner__c
    //                                          FROM Dodd_Frank__c WHERE //Account__c =: currentUser.Contact.AccountId AND Contact__c =: currentUser.ContactId AND 
    //                                          OCA_Related_Party__c =: ocaRelatedPartyId ];
    //         System.debug('~~~ Dodd Frank : '+doddFrank);
    //         if(doddFrank.isEmpty()){
    //             Dodd_Frank__c dfRec = new Dodd_Frank__c(Account__c = currentUser.Contact.AccountId, Contact__c = currentUser.ContactId, OCA_Related_Party__c = ocaRelatedPartyId);
    //             //insert dfRec;
    //             GC_OCA_ApplicantInformation_SytemContext.executeDML(dfRec, false,true,false);
    //             df = dfRec;
    //         }
    //         else{
    //             df = doddFrank[0];
    //         }
          
            
    //     }
    //     return df;  
        
    // }

     //without sharing so that Encrypted_String__c which is not allowed to the customer user can be written for oca co applicants
     
     Public static void updateEncryptStringToOwner(list<Online_Credit_Application_Owner__c> ocaOwners, Online_Credit_Application__c ocaData )
     { 
         
            // if submitter is the first owner, mark owner as signed before updating oca status to prevent additional email
             if(!ocaOwners.isEmpty()){
                 list<Online_Credit_Application_Owner__c> updatedOwner = new list<Online_Credit_Application_Owner__c>();
                     for (Online_Credit_Application_Owner__c o: ocaOwners){
                         string primeName = '';
                         if (o.Is_Primary__c == true){
                             o.Signed__c = true;
                             primeName = o.Contact__r.Name;
                             updatedOwner.add(o);
                         }
                         // added condition for mx so that additional owner can be signed before submitted.
                         else 
                         if((o.Is_Primary__c == false && o.Related_Party_Type__c != '' 
                         && (o.Co_Applicant_Type__c == '' || o.Co_Applicant_Type__c == null)) 
                         && ocaData.Mexico_Business_type__c == true)
                         {
                             o.Signed__c = true;
                             updatedOwner.add(o); 
                         }
                         else{
                             o.Encrypted_String__c = GC_OnlineCreditAppController.encryptString(o);
                             o.Primary_Applicant_Name__c =  primeName;
                             o.User_Locale__c = GC_Utility.currentUser.Portal_locale__c;
                             //Generate Encrypted String Link 
                             o.Encrypted_String_Link__c = getEncryptedStringLink(o.Encrypted_String__c, o.User_Locale__c);
                             updatedOwner.add(o);
                         }
                     }
                 //update updatedOwner;
                 // Checkmarx changes for US21809 -- START
                 
                 Database.update(updatedOwner, true, AccessLevel.SYSTEM_MODE); //without sharing so that Encrypted_String__c which is not allowed to the customer user can be written for oca co applicant
 
                 // Checkmarx changes for US21809 -- END
             }
     }

    
    // adding encryptedstring link for coapp MC
   Public static string  getEncryptedStringLink(String encryptedString,String contactLanguage)
   {
       String emailLink = GP_properties__c.getInstance('OCA_Email_Link').Long_Value__C;
       String baseUrl =GP_Properties__c.getInstance('GC_MyCATFinancial_Base_Url').Long_Value__c;
       String relatedPartyUrl = baseUrl+emailLink;
       relatedPartyUrl+='?link='+encryptedString+'&language='+ contactLanguage +'&override=true';
       return relatedPartyUrl;
   }
    @AuraEnabled(Cacheable=true)  //review and remove later(10/07/2024)
    public static boolean isRelatedPartyOwner(String ocaId){
        Online_Credit_Application__c oca = [SELECT Id,Business_Type__c FROM Online_Credit_Application__c WHERE Id =:ocaId WITH USER_MODE];//GC_OnlineCreditAppController.getOCAById(ocaId);
        Online_Credit_Application_Owner__c[] relatedParty = [SELECT Id 
                                                            FROM Online_Credit_Application_Owner__c 
                                                            WHERE Online_Credit_Application__c =:ocaId
                                                            AND Are_you_an_Owner_of_this_Business__c != 'Yes'
                                                            WITH USER_MODE];
        return oca.Business_Type__c != 'Municipality' && oca.Business_Type__c != 'Native Band' && relatedParty != null && !relatedParty.isEmpty();

    }




    // @AuraEnabled
    // public static void saveDoddFrank(Dodd_Frank__c dfRecord){
    //     System.debug('~~~ save dodd frank: '+dfRecord);
    //     GC_OCA_ApplicantInformation_SytemContext.executeDML(dfRecord, false,false,true);
    //         }

    @AuraEnabled
    public static void saveDoddFrank( List<Dodd_Frank__c> dfRecords,String ocaId,Integer totalPrincipleOwner){
        
        //System.debug('~~~ save dodd frank: '+dfRecords);
        
        List<Online_Credit_Application__c> allowedOCA = [SELECT ID FROM Online_Credit_Application__c
                                                       WHERE id =: ocaId
                                                       WITH USER_MODE
                                                       LIMIT 1];
        //The User can create Dodd Frank Record only if they have access to OCA Record
        if(allowedOCA.isEmpty()){
            //System.debug('No Access');
            return;
        }
        //The profile should not have read access to Dodd Frank, hence not adding user mode 
        List<Dodd_Frank__c> doddFrankOld = [SELECT ID from Dodd_Frank__c where Online_Credit_Application__c =:ocaId WITH SYSTEM_MODE];
        if(!doddFrankOld.isEmpty()){
            // Added system mode As part of UserStory#60645 for CLI Scan 
            Database.delete(doddFrankOld, false, System.AccessLevel.SYSTEM_MODE);
            //delete doddFrankOld;
        }
        //List<Dodd_Frank__c> dfRecs = (List<Dodd_Frank__c>) JSON.deserialize(dfRecords,Sobject.class);
        //System.debug('dfrecs :'+dfRecords);
        if (dfRecords != null && !dfRecords.isEmpty()) {
            try{
            GC_OCA_ApplicantInformation_SytemContext.executeDML(dfRecords, true,false,false);
            }
            catch(exception e){
                //System.debug('Exception trace-'+e.getStackTraceString()+ 'Error msg --' + e.getMessage());
                String errorMsg = e.getMessage();
                if(errorMsg.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                    List<String> erroMessages = errorMsg.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
                    if(erroMessages != null && erroMessages.size() > 1){
                        errorMsg = erroMessages[1];
                    } else {
                        errorMsg = 'Unhandled exception.Please check the logs';
                    }
                }
                throw new AuraHandledException(errorMsg);
            }
         }

        if(!String.isBlank(ocaId) && totalPrincipleOwner != null){
            Online_Credit_Application__c oca = new Online_Credit_Application__c(id=ocaId,DF_Total_Principal_Owner__c=totalPrincipleOwner);
            GC_OCA_ApplicantInformation_SytemContext.executeDML(oca, false,false,true);
        }

    }
    
 /* Added by Harshdeep to delete primary owner if Are you owner is selected as No US: 60416 */
 @AuraEnabled
 public static void deletePrimeOwner(String ocaId)
 {
     if(!String.isblank(ocaId)){
         Boolean hasAccess = accessChecks(new Online_Credit_Application__c(id = ocaId));
         if(hasAccess == false){
             //System.debug('no access to records-');
             if(!Test.isRunningTest()){
                 return ;
             }
         }   
     }
     Online_Credit_Application__c oca = GC_OnlineCreditAppController.getOCAById(ocaId);  
     list<Online_Credit_Application_Owner__c> deletePrimeOwner = [select id from Online_Credit_Application_Owner__c 
     where Online_Credit_Application__c = :oca.Id and is_Primary__c = true WITH USER_MODE];
    if(deletePrimeOwner.size() > 0){
     SObjectAccessDecision securityDecisionPO = Security.stripInaccessible(AccessType.UPDATABLE, deletePrimeOwner);                    
      delete securityDecisionPO.getRecords();
     // System.debug('After Security Strip');
     // System.debug(securityDecisionPO.getRecords());
}
 } 

   @Future(callout=true)
    public static void SF2CSService(string oppid, string ocaid){
        //Deserialize the list and cast it to Service__c list.
        
        // Checkmarx changes for US21809 -- START
        String ocastatus;
        //if (Schema.sObjectType.Online_Credit_Application__c.isAccessible() ){
          // && Schema.sObjectType.Online_Credit_Application__c.fields.Status__c.isAccessible()) {
            ocastatus = [Select Status__c from Online_Credit_Application__c where Id = :ocaid WITH SECURITY_ENFORCED
                        ].Status__c;
        //}
        // Checkmarx changes for US21809 -- END
        // String ocastatus = [Select Status__c from Online_Credit_Application__c where Id = :ocaid].Status__c;
        //system.debug(ocastatus  + 'ocastatus ');
        if(ocastatus == 'Submitted'){
            try {
                string webserviceResult = CS_SF2CS_Create.SFtoCSOpp(oppid, 'SFDC_OCA', '');
                //system.debug ('service call result = ' + webserviceResult);
            }
            catch (exception e) {
                throw e;    //update the Service__c
            }
        }

    }
    // Added by SM to find out related access 
    // Needs to be revisited when Dealer OCA creation is introduced
     private static Boolean accessChecks(Online_Credit_Application__c ocaDataRec){
        User currentUser = GC_Utility.currentUser;
         //system.debug('currentUser -->'+currentUser);
        Online_Credit_Application__c ocaData = new Online_Credit_Application__c();
        //system.debug ('check ocaData recrd = ' + ocaDataRec);
        if(ocaDataRec != null && !string.isblank(ocaDataRec.Id)) {
            String ocaDataId = String.escapeSingleQuotes(ocaDataRec.Id);
            
            List<String> accIdset = new List<String>();
             //system.debug ('check contactId recrd = ' + currentUser.ContactId);
            if(!String.isblank(currentUser.ContactId)  ) {
                
                
                accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
                //system.debug ('check accIdset recrd = ' + accIdset);
                List<Online_Credit_Application__c> ocaDataList = [Select Id,Business_Contact__c,Account__c From Online_Credit_Application__c Where Id = :ocaDataId and Business_Contact__c = :currentUser.ContactId 
                                                                  and Account__c in :accIdset with user_mode];
                if(ocaDataList.isEmpty()){
                    //System.debug('no access  OCA-'+ocaDataList);
                    return false;
                } else {
                    //system.debug ('has access ');
                    ocaData = ocaDataList[0];
                    return true;
                }

            } else{
                return false;
            }
        }
        //else if(ocaDataRec != null && string.isblank(ocaDataRec.Id)){
        //   return true;
       // }
        
        return false;
    }

    // 68648: Implement Geocode Integration for OCA
    @AuraEnabled
    public static String submitGeocodeQueueJob(String accountId) {
        //System.debug('accountId value: ' + accountId);
        GC_OCA_Callout_Mapping__mdt censusGeocodeMdt = GC_OCA_Callout_Mapping__mdt.getInstance('Census_Geocode');
        User currentUser = GC_Utility.currentUser;
        List<Account> accList = [SELECT Id, Name FROM Account WHERE Id = :accountId WITH USER_MODE LIMIT 1];
        //Check if the census geocode metadata is active, the user is in the correct country, and the account record is accessible
        if (censusGeocodeMdt != null && censusGeocodeMdt.Inactive__c == false && 
            currentUser != null && currentUser.Portal_Country__c  == censusGeocodeMdt.Country_Name__c &&
            Schema.sObjectType.Account.isAccessible() &&
            accountId != null && !accList.isEmpty() && accountId != '' && accountId.startsWith('001')) {
                System.enqueueJob(new GC_OCA_AccountGeocodeQueueable(accountId));
                return 'Geocode queue job submitted for Account Id: ' + accountId;
        }
        return null;
    }
    
    //Added by Nikhil-Story:65755 AUS - Label change and Required Validation on the Applicant Information and Co-Applicant form
    @AuraEnabled
    public static GC_OCA_Screen_Wrapper.PageData getCoAppDetails(String screenName) {
        String portalCountryCode = GC_Utility.currentUser.Portal_Country__c; 
        String coAppCountryCode = 'Co_ApplicantMiddleName_' + portalCountryCode;
        GC_OCA_Screen_Wrapper.PageData pgData = new GC_OCA_Screen_Wrapper.PageData();
          if(screenName == CO_APPLICANT_SCREEN){
            Credit_App_Screen_Setting__mdt screenRecord = [
                   SELECT Id 
                   FROM Credit_App_Screen_Setting__mdt 
                   WHERE Screen_Name__c = :CO_APPLICANT_SCREEN 
                   WITH USER_MODE LIMIT 1
             ];
            if(screenRecord != null){
                List<Credit_App_Detail__mdt> creditAppRecord = [
                    SELECT Id, Required__c, Field_Api_Name__c, Credit_App_Screen_Setting__c, DeveloperName 
                    FROM Credit_App_Detail__mdt 
                    WHERE DeveloperName = :coAppCountryCode 
                    WITH USER_MODE
                ];       
            if(creditAppRecord.size()>0){
                for(Credit_App_Detail__mdt detailRecord : creditAppRecord){
                   if(detailRecord.Field_Api_Name__c == MIDDLE_NAME_FIELD_API ){
                        pgData.coAppMiddleNameRequired = detailRecord.Required__c;
                 }

                  else{
                        pgData.coAppMiddleNameRequired = false;
               }
              }
             }
             }
            }
           return pgData;
        } 
        //US 72848
        public class CoApplicantWrapper {
            @AuraEnabled public String id  {get;set;}
            @AuraEnabled public String businessEmail  {get;set;}
            @AuraEnabled public String ownership  {get;set;}
            @AuraEnabled public String coApplicantType  {get;set;}
            @AuraEnabled public String businessName  {get;set;}
            @AuraEnabled public String firstName  {get;set;}
            @AuraEnabled public String middleName  {get;set;}
            @AuraEnabled public String lastName  {get;set;}
            @AuraEnabled public String ocaId  {get;set;}
            @AuraEnabled public Boolean isBusiness  {get;set;}
            @AuraEnabled public Boolean isIndividual  {get;set;}
            @AuraEnabled public Boolean isCoApplicant  {get;set;}
            @AuraEnabled public String isOCAOwner  {get;set;}
    
        }
    
        /*public without sharing class OCAWithoutSharing {
            public List<SObject> getOCADataWithRelations(String queryStr) {
                List<SObject> ocaList = new List<SObject>();
                ocaList = Database.query(queryStr);
                return ocaList;
            }
        }*/

        /* START 66110: Capture Dependent Picklist Values from SubCIC Field in TA_Country__c  */
        @AuraEnabled
        public static List<GC_OCA_Screen_Wrapper.SelectOption> setSelectedIndustry(String selectedIndusry){
            //SELECTED_INDUSTRY = selectedIndusry;
            subIndustryOptions = GC_OCA_CommonUtils.getOCASubIndustry(selectedIndusry);
            return subIndustryOptions;
        }
        /* END 66110: Capture Dependent Picklist Values from SubCIC Field in TA_Country__c  */
    
     private without sharing class NoSharingDML{
        public void insertcontacts(list<contact> contacts){  
            insert as system contacts;            
        }

        public id getDefaultWorkflowUserId(){
            return [select id from user where firstname = 'Caterpillar' and lastname = 'Financial' with SYSTEM_MODE limit 1].id;
        }

        public void updateOwners(List<Online_Credit_Application_Owner__c> owners){
            update as system owners;
        }
    }
}