/*<!--
- @author  Niraj Baghele (Perficient)
- @date    27 April 2023
- @group 
-
- @description
- This Class in Use For Credit Limit Increase on CC Card Summary Pages
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 27 April 2024     CAT FI Perficient (Niraj Baghele)    Initial Creation 
- 4 Oct 2024        CAT FI Perficient (Clay Phillips)    Security updates
-->*/

public with sharing class GC_CA_CreditLimitIncreases {

    //Commenting 'CreateCreditApp' method, as creation of Credit App is no longer required .
     /*   @AuraEnabled
        public static string CreateCreditApp(Id customerName, String amountRequested, String currencyCode) {
            customerName = String.escapeSingleQuotes(customerName); //added for US 51630 10/04/24 Clay Phillips
            String returnMsg;
    
            //lines 23-30 were added for US 51630 10/04/24 Clay Phillips
            List<Account> lstAccount = new List<Account>();
            if(customerName != null){ 
                lstAccount = [Select Id From Account Where Id = :customerName WITH USER_MODE];
            }
            if (lstAccount.size() == 0){
                returnMsg = 'Failed';
                return returnMsg;
            }
    
            Id idRecordType = Schema.SObjectType.Credit_App__c.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Credit_App').getRecordTypeId();
            try {
                List<Credit_App__c> createCreditApp = new List<Credit_App__c>();
    
                Credit_App__c newCreditApp = new Credit_App__c();
                newCreditApp.RecordTypeId = idRecordType; //Schema.SObjectType.Credit_App__c.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Credit_App').getRecordTypeId();
                newCreditApp.Customer_Name__c = customerName; //Cat Card Account associated with MCF login
                // newCreditApp.Credit_App_Number__c = 'CLI';
                // newCreditApp.Dealer_Name__c = dealerAccountId; //Dealer associated with existing Cat Card account
                newCreditApp.Division__c = 'NABC - Commercial Account';
                newCreditApp.Credit_App_Request_Received__c = System.now(); //Date and Time the customer submitted the Request
                newCreditApp.Amount_Requested__c = integer.ValueOf(amountRequested);
                newCreditApp.Finance_Type__c = 'Commercial Account';
                newCreditApp.Industry_Type__c = 'General Construction';
                newCreditApp.CurrencyIsoCode = currencyCode; //'USD or CAD based on the MCF login'
    
                createCreditApp.add(newCreditApp);
                System.debug('[#] createCreditApp: '+createCreditApp);
    
                //Schema.sObjectType.Credit_App__c.isCreateable() was added to line 52 for US 51630 10/04/24 Clay Phillips
                if(!createCreditApp.isEmpty() && Schema.sObjectType.Credit_App__c.isCreateable()){
                    SObjectAccessDecision newCreateCreditApp = Security.stripInaccessible(AccessType.CREATABLE, createCreditApp);
                    System.debug('removed fields: '+newCreateCreditApp.getRemovedFields());
                    
                    insert newCreateCreditApp.getRecords();
                    // insert createCreditApp;
                    
    
                    returnMsg = 'Succes';
                }
                else {
                    returnMsg = 'Failed';
                }
            }catch (Exception e) {
                System.debug('caught exception \n'
                             + 'Exception Message: ' + e.getMessage() + '\n'
                            //  + 'Exception Cause: ' + e.getCause() + '\n'
                            //  + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                            //  + 'Exception TypeName: ' + e.getTypeName() + '\n'
                            );
                returnMsg = 'Failed';
            }
            return returnMsg;
        }
    */
        @AuraEnabled
        public static string CreateCase(Id customerName, String countryCode, String increaseReason, Id contactId, String contactEmail, String dealerCode, String requestedAmount){
            customerName = String.escapeSingleQuotes(customerName); //added for US 51630 10/04/24 Clay Phillips
            contactId = String.escapeSingleQuotes(contactId); //added for US 51630 10/04/24 Clay Phillips
            countrycode = String.escapeSingleQuotes(countryCode);
            
            list<TA_Country__c> codeCountry = [SELECT Id, GC_CreditLimitIncrease_Queue__c, CatCard_Case_FPD_Division__c, CatCard_Case_FPD_Office__c FROM TA_Country__c WHERE Country_Code__c = :countryCode WITH USER_MODE LIMIT 1];
            String queueName =  codeCountry[0].GC_CreditLimitIncrease_Queue__c; 
            
            //WITH SECURITY_ENFORCED was replaced with WITH USER_MODE for US 51630 10/04/24 Clay Phillips
            if(queueName == null){
                return 'Queue is Empty';
            }
            /** Get queue Id */
            group qid = [Select Id from group where name =: queueName and type = 'queue' WITH USER_MODE limit 1];
                    
            String returnMsg;
            //lines 84-91 were added for US 51630 10/04/24 Clay Phillips
            List<Account> lstAccount = new List<Account>();
            if(customerName != null){ 
                lstAccount = [Select Id, Dealer_Name__c, Dealer_Code__c, Dealer_Code_del__c From Account Where Id = :customerName WITH USER_MODE];
            }
            if (lstAccount.size() == 0){
                returnMsg = 'Failed';
                return returnMsg;
            }
    
            //lines 94-101 were added for US 51630 10/04/24 Clay Phillips
            List<Contact> lstContact = new List<Contact>();
            if(customerName != null){ 
                lstContact = [Select Id From Contact Where Id = :contactId WITH USER_MODE];
            }
            if (lstContact.size() == 0){
                returnMsg = 'Failed';
                return returnMsg;
            }
            
            Id idRecordType = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Origination').getRecordTypeId();
            try {
                List<Case> createCreditCase = new List<Case>();
                Case newCase = new Case();
                newCase.RecordTypeId = idRecordType; //Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Origination').getRecordTypeId();
                newCase.Type = 'Credit Line Rehash';
                newCase.Status = 'Open';
                newCase.Priority = 'Medium';
                newCase.Country__c = countryCode;
                newCase.Subject = System.Label.GC_CA_CreditLimitIncreaseCaseSubject; // Credit Limit Increase Request
               // newCase.Description  = 'New Credit Limit: '+ requestedAmount +'\n Reason for Increase: ' + increaseReason + '\n Dealer Name: ' + (lstAccount[0].Dealer_Name__c!=null ? lstAccount[0].Dealer_Name__c : ' ') + '\n Dealer Code: ' + (lstAccount[0].Dealer_Code_del__c!=null ? lstAccount[0].Dealer_Code_del__c : ' ') ; //User input, reason for Increase //US 62860
                newCase.Description  = System.Label.GC_CA_NewCreditLimit_For_Case + ' '+ requestedAmount +'\n' + System.Label.GC_CA_Reason_for_Increase + ': ' + increaseReason + '\n' + System.Label.GC_CA_DealerName + ' '+(lstAccount[0].Dealer_Name__c!=null ? lstAccount[0].Dealer_Name__c : ' ') + '\n'+ System.Label.GC_CA_DealerCode + ' ' + (lstAccount[0].Dealer_Code_del__c!=null ? lstAccount[0].Dealer_Code_del__c : ' ') ;
                newCase.AccountId = customerName;
                newCase.OwnerId = qid.Id;
                newCase.ContactId = contactId; // MCF User Name
                newCase.SuppliedEmail = contactEmail; // Contact Email Address
                newCase.FPD_Division__c = codeCountry[0].CatCard_Case_FPD_Division__c; //'Cat Card'; US 62860
                newCase.FPD_Office__c = codeCountry[0].CatCard_Case_FPD_Office__c; //'Cat Card - US/ Cat Card - CA'; US 62860
    
                createCreditCase.add(newCase);
    
                //Schema.sObjectType.Case.isCreateable() was added to line 122 for US 51630 10/04/24 Clay Phillips
                if(!createCreditCase.isEmpty() && Schema.sObjectType.Case.isCreateable()){
                    SObjectAccessDecision newCreateCreditCase = Security.stripInaccessible(AccessType.CREATABLE, createCreditCase);
                    insert newCreateCreditCase.getRecords();
                    // insert createCreditCase;
    
                    returnMsg = 'Success';
                }
            }catch (Exception e) {
                System.debug('caught exception \n'
                             + 'Exception Message: ' + e.getMessage() + '\n'
                            //  + 'Exception Cause: ' + e.getCause() + '\n'
                            //  + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                            //  + 'Exception TypeName: ' + e.getTypeName() + '\n'
                            );
                returnMsg = 'Failed';
            }
            return returnMsg;
        }
         
        @AuraEnabled(cacheable=true)
        public static String getCaseDetails(Id accId){
            Datetime caseCreatedDateTime;
            Date caseCreatedDate;
            String dateString;
            List<Case> caseLst= [Select Id, Customer_Request_Open_Date__c, Type From Case Where AccountId=:accId AND Type='Credit Line Rehash' AND Status='Open' WITH USER_MODE Order By Customer_Request_Open_Date__c DESC Limit 1];
            if(caseLst.size()> 0){
                caseCreatedDateTime= caseLst[0].Customer_Request_Open_Date__c;
            }else caseCreatedDateTime= null;
            
            
            system.debug('datetime:: '+caseCreatedDateTime);
            caseCreatedDate= caseCreatedDateTime.date();
            system.debug('date:: '+caseCreatedDate);
            dateString = caseCreatedDate.format();
            system.debug('string:: '+dateString);
            return dateString;
        }   
        
}