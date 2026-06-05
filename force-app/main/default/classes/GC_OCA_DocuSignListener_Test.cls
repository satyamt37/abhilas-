@isTest
public class GC_OCA_DocuSignListener_Test {
    @testSetup
    static void setupTestData(){
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();

        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader', RecordTypeId = prospectRecordTypeId);
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();

        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        insert dealer;
        
        
        Contact testContact = new Contact(LastName = 'Test',
                                          AccountId = testAccount.Id,
                                          Phone='121 212121212',
                                          MobilePhone='12112 121212');
        insert testContact;
        
        Opportunity opp = new Opportunity(Name = 'test opp', AccountId = testAccount.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                            AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test');
        insert opp;
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_IN_REVIEW;
        oca.Account__c = testAccount.Id;
        oca.Business_Contact__c = testContact.Id;
        oca.Opportunity__c = opp.Id;
        insert oca;
        System.debug('~~~ oca '+oca);
    }
    static testMethod void testDocuSignListener() {
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        GC_OCA_DocuSignWrapper docuSignWrapper = new GC_OCA_DocuSignWrapper();
        GC_OCA_DocuSignWrapper.textCustomFields customField = new GC_OCA_DocuSignWrapper.textCustomFields();
        customField.name = 'OCAId' ;
        customField.value = oca.Id;
        
        List<GC_OCA_DocuSignWrapper.textCustomFields> listCustomFields = new List<GC_OCA_DocuSignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_OCA_DocuSignWrapper.customFields cf = new GC_OCA_DocuSignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_OCA_DocuSignWrapper.envelopeSummary es = new GC_OCA_DocuSignWrapper.envelopeSummary();
        es.customFields = cf;
        GC_OCA_DocuSignWrapper.data d = new GC_OCA_DocuSignWrapper.data();
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/mxOCA';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_OCA_DocuSignListener.run();
        Test.stopTest();
    }
}