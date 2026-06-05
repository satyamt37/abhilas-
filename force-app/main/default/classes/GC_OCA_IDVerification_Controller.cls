// Created by Harshdeep for new IDV ID Verification.
/*<!--
- @author  Perficient
- @date    13 May 2025
- @group 
-
- @description
- This Class is used for US Dual IDV ID Verification
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 13 MAY 2025     CAT FI Perficient(Harshdeep Toor)          Initial Creation 
-->*/
public without sharing class GC_OCA_IDVerification_Controller {
    @AuraEnabled
    //public static void updateIDVData(String ocaId,String ownerId, String idvPhone, String idvPhoneCode, Boolean isPrimary) {
    public static void updateIDVData(String token) {
    
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            
            String ocaId = (String) payloadMap.get('ocaId');
            String ownerId = (String) payloadMap.get('ownerId');
            String idvPhone = (String) payloadMap.get('idvPhone');
    		String idvPhoneCode = (String) payloadMap.get('idvPhoneCode');
            Boolean isPrimary = String.valueOf(payloadMap.get('isPrimary')).toLowerCase() == 'true';

            String CountryCode = GC_Utility.currentUserCountry;
            //string currentusercountrycode = GC_Utility.currentUserCountry;
            User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
            /*System.debug('CountryCode@@@' +CountryCode);
            System.debug('currentUser@@@' +currentUser);
            System.debug('ocaId@@@' +ocaId);
            System.debug('isPrimary@@@' +isPrimary);*/
            if (!String.isBlank(ocaId) && isPrimary) {
                Boolean hasAccess = hasEditAccessToRecord(currentUser.id,ocaId);
                if (!hasAccess) {
                    System.debug('No access to records');
                    return;
                }
            }
        
            try {
                List<Online_Credit_Application_Owner__c> ownersToUpdate = [
                                                                                SELECT Id, IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c
                                                                                FROM Online_Credit_Application_Owner__c
                                                                                WHERE Id = :ownerId AND Online_Credit_Application__c = :ocaId 
                                                                                AND Is_Primary__c = :isPrimary LIMIT 1
                                                                            ]; //removed user mode as it wont work for coapp
        
                for (Online_Credit_Application_Owner__c owner : ownersToUpdate) {
                    owner.IDV_Mobile_Number__c = idvPhone;
                    owner.IDV_Mobile_Number_Country_Code__c = idvPhoneCode;
                }
        
                if (!ownersToUpdate.isEmpty()) {
                    System.debug('coming here@@@' +isPrimary);
                   // SObjectAccessDecision decision = Security.stripInaccessible(AccessType.UPDATABLE, ownersToUpdate);
                   // update decision.getRecords();
                   Database.update(ownersToUpdate, false, System.AccessLevel.SYSTEM_MODE);
                }
            } catch (Exception e) {
                System.debug('Error in updateIDVData: ' + e.getMessage());
            }
        }
         //checks sharing edit access to a record for a particular user
        private static boolean hasEditAccessToRecord(id currentUserId, id recordId){
            UserRecordAccess access = [select HasEditAccess, RecordId from UserRecordAccess where UserId = :currentUserId and RecordId = :recordId  with SYSTEM_MODE LIMIT 1];
            if(access != null && access.HasEditAccess){
                return true;
            }
            else{
                return false;
            }
        }
        /**
         * Added to get ID varification status.
         * //Added to get Status of IDV Story 68927
         */
        @AuraEnabled
       // public static Boolean verificationStatusComplete(String currentOcaId){
        public static Boolean verificationStatusComplete(String token){
                      
           String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
           Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
           String currentOcaId = (String) payloadMap.get('currentOcaId');

            String CountryCode = GC_Utility.currentUser.Portal_Country__c;
            User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
            if (!String.isBlank(currentOcaId)) {
                Boolean hasAccess = hasEditAccessToRecord(currentUser.id,currentOcaId);
                if (!hasAccess) {
                    System.debug('No access to records');
                    return null;
                }
              
                List<Online_Credit_Application_Owner__c> lstOCAOwner = [Select ID_Check_Complete__c FROM Online_Credit_Application_Owner__c Where Online_Credit_Application__c =:currentOcaId AND Is_Primary__c = true AND ID_Check_Complete__c != null WITH USER_MODE LIMIT 1]; 
                Set<String> setOfValues = new Set<String>{'Yes','No','Failed'};
                return lstOCAOwner.size()>0 && setOfValues.contains(String.valueOf(lstOCAOwner[0].ID_Check_Complete__c)) ? true : false;
              }
            return false;
         }
    
        //added story changes 69811
        @AuraEnabled
        //public static Boolean verificationStatusCompleteCoApp(String currentOcaId){
        public static Boolean verificationStatusCompleteCoApp(String token){    
            
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
            String currentOcaId = (String) payloadMap.get('currentOcaId');
            String ownerEmail = payloadMap.containsKey('OwnerEmail') ? (String)payloadMap.get('OwnerEmail'): null;
      
            if (!String.isBlank(currentOcaId)) {
                List<Online_Credit_Application_Owner__c> lstOCAOwner = new List<Online_Credit_Application_Owner__c>();
                if( ownerEmail != null && String.isNotBlank(ownerEmail)) {
                    lstOCAOwner = [Select ID_Check_Complete__c FROM Online_Credit_Application_Owner__c Where Online_Credit_Application__c =:currentOcaId AND Is_Primary__c = false AND ID_Check_Complete__c != null AND Business_Email__c =: ownerEmail  LIMIT 1];
                } else {
                    lstOCAOwner = [Select ID_Check_Complete__c FROM Online_Credit_Application_Owner__c Where Online_Credit_Application__c =:currentOcaId AND Is_Primary__c = false AND ID_Check_Complete__c != null  LIMIT 1];
                }
                Set<String> setOfValues = new Set<String>{'Yes','No','Failed'};
               
                return lstOCAOwner.size()>0 && setOfValues.contains(String.valueOf(lstOCAOwner[0].ID_Check_Complete__c)) ? true : false;
            }
            return false;
        }
        // Aishwarya: added for document Verification api call story of financing page US:65046 START
        // doc verification SMS callout with tokenization for both primary and coapp user
         @AuraEnabled
        public static Integer triggerDocVerificationCheckToken(String token) {
              Boolean isCalloutSuccessful = false;
             Integer trackAttempt = 0;
            try {
                String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
                Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
                Id ocaId = (Id) payloadMap.get('ocaId');
                String referenceTransactionId = (String) payloadMap.get('referenceTransactionId');
                Id ownerId = (Id) payloadMap.get('ownerId');
                Boolean isPrimary = String.valueOf(payloadMap.get('isPrimary')).toLowerCase() == 'true';
                // system.debug('in 135'+String.isNotBlank(ocaId));
                // system.debug('in 136'+String.isNotBlank(ownerId));

                //****doc verification logic  for COAPP****
                if (String.isNotBlank(ocaId) && String.isNotBlank(ownerId)) {
                String userCountry = GC_Utility.currentUserCountry;

                 // Fetch the target owner record
                 Online_Credit_Application_Owner__c owner = [
                        SELECT Id, IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c, Is_Primary__c,
                     	Liveness_Status_Ref_Transaction_Id__c,Track_Maximum_Number_of_Attempts__c
                        FROM Online_Credit_Application_Owner__c
                        WHERE Id = :ownerId AND Online_Credit_Application__c = :ocaId AND Is_Primary__c = :isPrimary
                        LIMIT 1
                 ]; // WITH USER_MODE will not be feasible when we call this for coapplicant
        
                //  if (owner == null) {
                //        // System.debug('No owner record found for provided ownerId and isPrimary = ' + isPrimary);
                //     return false;
                //   }
        
                    // Fetch metadata
                 List<GC_OCA_Callout_Mapping__mdt> settings = [
                        SELECT Id, Country_Name__c
                        FROM GC_OCA_Callout_Mapping__mdt
                        WHERE Functionality_Name__c = 'EQF Liveness Status Check'
                        AND Country_Name__c = :userCountry
                        LIMIT 1
                 ];
        
                 if (!settings.isEmpty()) {
                       //System.debug('updated owner:' + owner);
                     // Invoke callout for specific owner
                     isCalloutSuccessful = GC_OCA_Utils.invokeDocVerificationAsync( ocaId,settings[0].Id, owner.Id, referenceTransactionId,isPrimary ); 
                     owner.Liveness_Status_Ref_Transaction_Id__c = referenceTransactionId;
                      //System.debug('updated isCalloutSuccessful:' + isCalloutSuccessful);
                     if(isCalloutSuccessful == true)
                     {
                        Integer currentAttempt = owner.Track_Maximum_Number_of_Attempts__c == null ? 0 : (Integer) owner.Track_Maximum_Number_of_Attempts__c;
                         //System.debug('currentAttempt is:' + currentAttempt);
                        owner.Track_Maximum_Number_of_Attempts__c = currentAttempt + 1;
                         trackAttempt =  (Integer) owner.Track_Maximum_Number_of_Attempts__c;
                        //System.debug('Track attempt is:' + trackAttempt);
                     }
    				 update owner;
                    //  if(isPrimary){
                    //    GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Doc_Verification_Complete, ocaId,false);
                    //  }
                  }else {
                   // isCalloutSuccessful = false;
                       // System.debug('No matching metadata found for country: ' + userCountry);
                    }
                    
                }       
            } catch (Exception e) {
               // isCalloutSuccessful = false;
                throw new AuraHandledException('Error processing coapp token: ' + e.getMessage());
            }
             System.debug('trackAttempt178:' + trackAttempt);
               return trackAttempt;
           // return isCalloutSuccessful;
        }
        
           //// doc verification STATUS callout with tokenization for both primary and coapp user
         @AuraEnabled
        public static Map<String, String> triggerDocVerificationStatusToken(String token) {
            //String isDocVerificationDone;
             Map<String, String> result = new Map<String, String>(); 
            try {
                String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
                Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
                Id ocaId = (String) payloadMap.get('ocaId');
                //String referenceTransactionId = (String) payloadMap.get('referenceTransactionId');
                Id ownerId = (String) payloadMap.get('ownerId');
                Boolean isPrimary = String.valueOf(payloadMap.get('isPrimary')).toLowerCase() == 'true';
    
                //****doc verification STATUS logic  for COAPP****
                 if (String.isNotBlank(ocaId) && String.isNotBlank(ownerId)) {
                 String userCountry = GC_Utility.currentUserCountry;
        
                    // Fetch the target owner record
                    Online_Credit_Application_Owner__c owner = [
                        SELECT Id, IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c, Is_Primary__c, Liveness_Status_Ref_Transaction_Id__c
                        FROM Online_Credit_Application_Owner__c
                        WHERE Id = :ownerId AND Online_Credit_Application__c = :ocaId AND Is_Primary__c = :isPrimary
                        LIMIT 1
                    ]; // WITH USER_MODE will not be feasible when we call this for coapplicant
                                    
                    // if (owner == null) {
                    //    // System.debug('No owner record found for provided ownerId and isPrimary = ' + isPrimary);
                    //     return isDocVerificationDone;
                    // }
        
                    // Fetch metadata
                    List<GC_OCA_Callout_Mapping__mdt> settings = [
                        SELECT Id, Country_Name__c
                        FROM GC_OCA_Callout_Mapping__mdt
                        WHERE Functionality_Name__c = 'EQF Liveness Status Check'
                        AND Country_Name__c = :userCountry
                        LIMIT 1
                    ];
        
                    if (!settings.isEmpty()) {
                        result = GC_OCA_Utils.invokeDocVerificationStatusAsync(ocaId, settings[0].Id, owner.Id, owner.Liveness_Status_Ref_Transaction_Id__c,isPrimary);  
                        // if(isPrimary){
                        // GC_OCA_Utils.trackCalloutStart(GC_OCA_Utils.Doc_Verification_Status_Complete, ocaId,false);
                        // }// Invoke callout for specific owner
                        
                        Online_Credit_Application_Owner__c owner2 = [
                            SELECT Id, Document_Verification_Trust_Status__c
                            FROM Online_Credit_Application_Owner__c
                            WHERE Id = :ownerId AND Online_Credit_Application__c = :ocaId AND Is_Primary__c = :isPrimary
                            LIMIT 1
                        ]; // WITH USER_MODE will not be feasible when we call this for coapplicant
            
                        // if (owner2 != null) {
                        //     isDocVerificationDone = owner2.Document_Verification_Trust_Status__c;
                        // }
                    }else {
                       // System.debug('No matching metadata found for country: ' + userCountry);
                    }
                }
                //return isDocVerificationDone;       
            } catch (Exception e) {
                throw new AuraHandledException('Error processing coapp token: ' + e.getMessage());
            }
                    return result;
        }
    
        // Aishwarya: added for document Verification api call story of financing page US:65046 END
/*
         @AuraEnabled
       // public static Boolean verificationStatusComplete(String currentOcaId){
        public static Boolean fetchIdvverificationStatus(String token){
                      
           String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
           Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
           String currentOcaId = (String) payloadMap.get('ocaId');

            User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
            if (!String.isBlank(currentOcaId)) {
                Boolean hasAccess = hasReadAccessToRecord(currentUser.id,currentOcaId);
                if (!hasAccess) {
                    System.debug('No access to records');
                    return null;
                }
              
                List<Online_Credit_Application_Owner__c> lstOCAOwner = [Select ID_Check_Complete__c FROM Online_Credit_Application_Owner__c Where Online_Credit_Application__c =:currentOcaId AND Is_Primary__c = true AND ID_Check_Complete__c != null WITH USER_MODE LIMIT 1]; 
                return lstOCAOwner.size()>0 ? true : false;
              }
            return false;
         }   

         private static boolean hasReadAccessToRecord(id currentUserId, id recordId){
            UserRecordAccess access = [select HasReadAccess, RecordId from UserRecordAccess where UserId = :currentUserId and RecordId = :recordId  with SYSTEM_MODE LIMIT 1];
            if(access != null && access.HasReadAccess){
                return true;
            } else{
                return false;
            }
        } */
    }