@isTest
public with sharing class GC_CP_SendCatCreditsCertInvocationTest {
    public class BridgerMockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success","message":"Mock response"}');
            res.setStatusCode(200);
            return res;
        }
    }
    @TestSetup
    static void setupTestData() {
        // Create Account Record Type for Prepaid Credit Account
        String recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Prepaid_Credit_Account_Type' LIMIT 1].Id;
         
        Account prepaidAccountFather = new Account(
            Name='Test Prepaid Account2',
            VAN__c = '1234567890123457',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            RR_Loyalty_Account_ID__c = null,
            RecordTypeId = recordTypeId,
            SOURCE__c='US_CPC',
            Account_Country__c='US',
            AccountNumber='123987459',
            CurrencyIsoCode = 'USD');
        insert prepaidAccountFather;
        // Create test account (Prepaid Account)
        Account prepaidAccount = new Account(
            Name='Test Prepaid Account',
            VAN__c = '1234567890123456',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            RR_Loyalty_Account_ID__c = null,
            RecordTypeId = recordTypeId,
            SOURCE__c='US_CPC',
            Account_Country__c='US',
            AccountNumber='123987456',
            CurrencyIsoCode = 'USD',
            Cat_Credit_Account_ID__c = prepaidAccountFather.id);
        insert prepaidAccount;
        
        
        
        CPC_Prepaid_Program__c programName = new CPC_Prepaid_Program__c(
            Name = 'Test CPC Program',
            Source__c = 'US_CPC',
            Country__c = 'US'
        );
        insert programName;
        
        // Create test CPC_Prepaid_Credit__c
        CPC_Prepaid_Credit__c prepaidCredit = new CPC_Prepaid_Credit__c(
            Account__c = prepaidAccount.Id,
            CPC_Amount_Issued__c = 1000,
            Source__c = 'US_CPC',
            CPC_Prepaid_Program__c = programName.Id,
            CPC_Status__c = 'Active'
        );
        insert prepaidCredit;
        
        // Create a contact for the test
        Contact contact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'johndoe@test.com',
            Preferred_Language__c = 'en_US',
            AccountId = prepaidAccount.Id,
            Contact_Type__c = 'Other',
            Role__c = 'Rewards',
            Inactive__c = false
        );
        insert contact;
         List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
            gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_SandboxNA', Long_Value__c = 'APIEvent-4c56d9cd-0b4a-5cea-1971-9d77df086d96'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_SandboxIntl', Long_Value__c = 'APIEvent-a5207c14-df3b-49ac-d4c6-e3589ba2a38c'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_ProdNA', Long_Value__c = 'APIEvent-594ca330-fcfe-1583-cd10-d1827487bf4b'));
            gpProperties.add(new GP_Properties__c(Name = 'GC_CP_EventDefinitionKey_ProdIntl', Long_Value__c = 'APIEvent-9a5e6f23-e116-c3ea-7ca8-e92e9e0486ff'));
            insert gpProperties;
       
    }
  
    @isTest
    static void testSendIntlCatCreditsEmailusingUser() {
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'System Administrator' AND isActive = true AND Country__c  ='US' LIMIT 1];
        List<Account> prepaidCreditList = [SELECT Id FROM Account where  Name='Test Prepaid Account'];
        List<Id> prepaidCreditIds = new List<Id>();
        List<Id> intlPrepaidCreditIds = new List<Id>();
        
        for (Account prepaidCredit : prepaidCreditList) {
            prepaidCreditIds.add(prepaidCredit.Id);
        }
        
        Contact contactId = [SELECT ID FROM Contact WHERE Role__c = 'Rewards' WITH USER_MODE LIMIT 1];
        System.runAs(oebsUser){
            ID userId = UserInfo.getUserId();
            User u = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
            GC_CP_Countries_Config__mdt countryRec = GC_CP_CatCreditsSummaryController.isInternationalCountry(u.Portal_Country__c);
            Boolean isNAUser = countryRec.Is_North_America_Enabled__c;
            if(!isNAUser){
                CPC_Prepaid_Credit__c catCreditData = new CPC_Prepaid_Credit__c();
                catCreditData = [SELECT Id, Name, Account__c, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c, CPC_Prepaid_Program__r.Name,
                                    CPC_Effective_Start_Date__c, Source__c, CPC_Amount_Issued__c FROM CPC_Prepaid_Credit__c WHERE Source__c = 'US_CPC'
                                        WITH USER_MODE LIMIT 1];
                intlPrepaidCreditIds.add(catCreditData.Id);
                
            }
            
            // Mock the response for the external callout
            Test.setMock(HttpCalloutMock.class, new BridgerMockHttpResponseGenerator());
            
            // Run the test for sendIntlCatCreditsEmail
            Test.startTest();
            if(isNAUser){
                GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(prepaidCreditIds, 'Test_Contact_Id');
            } else {
                GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(intlPrepaidCreditIds, contactId.Id);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testHandleExceptionInSendIntlCatCreditsEmail() {
        // Simulate a failure by providing invalid data or forcing an exception
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'System Administrator' AND isActive = true AND Country__c  ='US' LIMIT 1];
        List<Id> prepaidCreditIds = new List<Id>();
            
            // Mock the response for the external callout
            Test.setMock(HttpCalloutMock.class, new BridgerMockHttpResponseGenerator());
        
        // Run the test for sendIntlCatCreditsEmail, expecting an exception
         System.runAs(oebsUser){
            Test.startTest();
            try {
                GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(prepaidCreditIds, 'Test_Contact_Id');
                Test.stopTest();
                System.assert(false, 'The method should throw an exception for invalid prepaid credit IDs');
            } catch (Exception e) {
                System.assert(true, 'Expected exception was thrown');
            }
         }
    }
    
}