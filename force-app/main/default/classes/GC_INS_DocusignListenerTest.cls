@IsTest
private with sharing class GC_INS_DocusignListenerTest {
    @testSetup
    static void setupTestData(){
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();

        Account testAccount = new Account(Name = 'test account', RecordTypeId = prospectRecordTypeId);
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        Contact testContact = new Contact(LastName = 'Test',
                                          AccountId = testAccount.Id,
                                          Phone='121 212121212',
                                          MobilePhone='12112 121212');
        insert testContact;
        
        Request__c testRequest = new Request__c(
            Account__c = testAccount.Id,
            Contact_Name__c = testContact.Id
        );
        insert testRequest;
    }

    @IsTest
    static void testDocuSignSentEvent() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'envelope-sent';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        es.customFields = cf;
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Quote_Delivered__c FROM Request__c LIMIT 1];
        System.assertNotEquals(null, result.Quote_Delivered__c);
    }

    @IsTest
    static void testDocuSignDeclinedEvent() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-declined';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        es.customFields = cf;
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Declined', result.Request_Status__c);
    }

    @IsTest
    static void testDocuSignSignedEvent() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-completed';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        rgt.groupName ='paymentMethod';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'CustomerPayByAccount';
        rad.selected = 'true';
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Signed', result.Request_Status__c);
        System.assertEquals('ACH', result.Payment_Method__c);
    }

    @IsTest
    static void testDocuSignCreditCard() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-completed';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        system.debug('@@@@rgt::'+rgt);
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.groupName = 'paymentMethod';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'paybyCreditCard';
        rad.selected = 'true';
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c, More_Information_Needed__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Signed', result.Request_Status__c);
        System.assertEquals('Credit Card', result.Payment_Method__c);
        
    }
    @IsTest
    static void testDocuSignCatCard() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-completed';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        system.debug('@@@@rgt::'+rgt);
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.groupName = 'paymentMethod';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'paybyCatCard';
        rad.selected = 'true';
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c, More_Information_Needed__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Signed', result.Request_Status__c);
        System.assertEquals('Cat Card', result.Payment_Method__c);
        
    }
      @IsTest
    static void testDocuCheck() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-completed';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        system.debug('@@@@rgt::'+rgt);
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.groupName = 'paymentMethod';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'CustomerPayByCheck';
        rad.selected = 'true';
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c, More_Information_Needed__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Signed', result.Request_Status__c);
        System.assertEquals('Check', result.Payment_Method__c);
        
    }
     @IsTest
    static void testDocuACcount() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-completed';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        system.debug('@@@@rgt::'+rgt);
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.groupName = 'paymentMethod';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'paybyAccountName';
        rad.selected = 'true';
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c, More_Information_Needed__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Signed', result.Request_Status__c);
        System.assertEquals('ACH', result.Payment_Method__c);
        
    }
     @IsTest
    static void testDocuDeclined() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-declined';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        GC_INS_DocusignWrapper.recipients r = new GC_INS_DocusignWrapper.recipients();
        es.customFields = cf;
        es.recipients = r;
        
        GC_INS_DocusignWrapper.signers s = new GC_INS_DocusignWrapper.signers();
        r.signers = new List<GC_INS_DocusignWrapper.signers>();
        GC_INS_DocusignWrapper.tabs t = new GC_INS_DocusignWrapper.tabs();
        t.radioGroupTabs = new List<GC_INS_DocusignWrapper.radioGroupTabs>();
        GC_INS_DocusignWrapper.radioGroupTabs rgt = new GC_INS_DocusignWrapper.radioGroupTabs();
        system.debug('@@@@rgt::'+rgt);
        rgt.radios = new List<GC_INS_DocusignWrapper.radios>();
        rgt.groupName = 'disposition';
        GC_INS_DocusignWrapper.radios rad = new GC_INS_DocusignWrapper.radios();
        rad.value = 'PaymentDeclined';
        rad.selected = 'true';
        rgt.radios.add(rad);
        t.radioGroupTabs.add(rgt);
        s.tabs = t;
        r.signers.add(s);
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id, Request_Status__c, Payment_Method__c, Customer_Signed__c, More_Information_Needed__c FROM Request__c LIMIT 1];
        System.assertEquals('Customer Declined', result.Request_Status__c);
        System.assertEquals(null, result.Customer_Signed__c);
        
    }
    @IsTest
    static void testDocuSignAutoRespond() {
        Request__c testRequest = [SELECT Id FROM Request__c LIMIT 1];
        GC_INS_DocusignWrapper docuSignWrapper = new GC_INS_DocusignWrapper();
        docuSignWrapper.event = 'recipient-autoresponded';
        GC_INS_DocusignWrapper.textCustomFields customField = new GC_INS_DocusignWrapper.textCustomFields();
        customField.name = 'ReqId' ;
        customField.value = testRequest.Id;
        
        List<GC_INS_DocusignWrapper.textCustomFields> listCustomFields = new List<GC_INS_DocusignWrapper.textCustomFields>();
        listCustomFields.add(customField);
        
        GC_INS_DocusignWrapper.customFields cf = new GC_INS_DocusignWrapper.customFields();
        cf.textCustomFields = listCustomFields;
        GC_INS_DocusignWrapper.envelopeSummary es = new GC_INS_DocusignWrapper.envelopeSummary();
        es.customFields = cf;
        GC_INS_DocusignWrapper.data d = new GC_INS_DocusignWrapper.data();
        d.envelopeSummary = es;
        docuSignWrapper.data = d;
        
        
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        
        req.requestURI = '/services/apexrest/docusignlistener/gcINS';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(docuSignWrapper));
        
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_INS_DocuSignListener.updateRequest();
        Test.stopTest();
        Request__c result = [SELECT Id FROM Request__c LIMIT 1];
        Case moreInfoCase = [SELECT Id, Request__c FROM Case WHERE Request__r.Id = :result.Id LIMIT 1];
        System.assertNotEquals(null, moreInfoCase);
    }
}