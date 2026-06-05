@IsTest 
public with sharing class GC_CVA_DocusignPaymentCalloutTest {
    private static String testCCAN = '98767890';
	private static String testRegistryId = '87654321';
	private static String testSourceId = '9876543';
	private static String testSourceDB = 'US_CFAS_OU';
    
    @TestSetup
    static void makeData(){
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
		Account testCustomer = customers[0];
        Account testDealer = [SELECT Id, Name FROM Account WHERE Name LIKE 'Test Dealer%' LIMIT 1];
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();

		Opportunity testOpp = new Opportunity();
        testOpp.Name = 'Test Opportunity 1';
        testOpp.AccountId = testCustomer.Id;
        testOpp.CurrencyIsoCode = 'USD';
        testOpp.Dealer__c = testDealer.Id;
        testOpp.CloseDate = System.today()+10;
        testOpp.Expiration_Date__c = System.date.newinstance(2000,10,10);
        testOpp.RecordTypeId = recordTypeId;
        testOpp.StageName = 'Documents Signed';

        insert testOpp;
	}

    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            String checkResponse = '{"formData": [{"name": "PaymentOptionTab","value": "Check"},{"name": "RenewalOptOut","value": "X"}],"prefillFormData": {"formData": [{"name": "PaymentOptionTab","value": ""}],"senderUserId": "sample string 1","senderName": "sample string 2","senderEmail": "sample string 3"},"envelopeId": "sample string 1","status": "sample string 2","emailSubject": "sample string 3","sentDateTime": "sample string 4","recipientFormData": [{"formData": [{"name": "PaymentOptionTab","value": "Check"}],"recipientId": "sample string 1","name": "sample string 2","email": "sample string 3","signedTime": "sample string 4","sentTime": "sample string 5","deliveredTime": "sample string 6","declinedTime": "sample string 7"}]}';                
            String achResponse = '{"formData": [{"name": "PaymentOptionTab","value": "ACH"},{"name": "RenewalOptOut","value": "X"}],"prefillFormData": {"formData": [{"name": "PaymentOptionTab","value": ""}],"senderUserId": "sample string 1","senderName": "sample string 2","senderEmail": "sample string 3"},"envelopeId": "sample string 1","status": "sample string 2","emailSubject": "sample string 3","sentDateTime": "sample string 4","recipientFormData": [{"formData": [{"name": "PaymentOptionTab","value": "Check"}],"recipientId": "sample string 1","name": "sample string 2","email": "sample string 3","signedTime": "sample string 4","sentTime": "sample string 5","deliveredTime": "sample string 6","declinedTime": "sample string 7"}]}';                
            String catCardResponse = '{"formData": [{"name": "PaymentOptionTab","value": "CatCard"},{"name": "RenewalOptOut","value": "X"}],"prefillFormData": {"formData": [{"name": "PaymentOptionTab","value": ""}],"senderUserId": "sample string 1","senderName": "sample string 2","senderEmail": "sample string 3"},"envelopeId": "sample string 1","status": "sample string 2","emailSubject": "sample string 3","sentDateTime": "sample string 4","recipientFormData": [{"formData": [{"name": "PaymentOptionTab","value": "Check"}],"recipientId": "sample string 1","name": "sample string 2","email": "sample string 3","signedTime": "sample string 4","sentTime": "sample string 5","deliveredTime": "sample string 6","declinedTime": "sample string 7"}]}';                
            String creditCardResponse = '{"formData": [{"name": "PaymentOptionTab","value": "Credit"},{"name": "RenewalOptOut","value": "X"}],"prefillFormData": {"formData": [{"name": "PaymentOptionTab","value": ""}],"senderUserId": "sample string 1","senderName": "sample string 2","senderEmail": "sample string 3"},"envelopeId": "sample string 1","status": "sample string 2","emailSubject": "sample string 3","sentDateTime": "sample string 4","recipientFormData": [{"formData": [{"name": "PaymentOptionTab","value": "Check"}],"recipientId": "sample string 1","name": "sample string 2","email": "sample string 3","signedTime": "sample string 4","sentTime": "sample string 5","deliveredTime": "sample string 6","declinedTime": "sample string 7"}]}';
            String moreinfoResponse = '{"formData": [{"name": "PaymentOptionTab","value": "MoreInfo"},{"name": "RenewalOptOut","value": "X"}],"prefillFormData": {"formData": [{"name": "PaymentOptionTab","value": ""}],"senderUserId": "sample string 1","senderName": "sample string 2","senderEmail": "sample string 3"},"envelopeId": "sample string 1","status": "sample string 2","emailSubject": "sample string 3","sentDateTime": "sample string 4","recipientFormData": [{"formData": [{"name": "PaymentOptionTab","value": "Check"}],"recipientId": "sample string 1","name": "sample string 2","email": "sample string 3","signedTime": "sample string 4","sentTime": "sample string 5","deliveredTime": "sample string 6","declinedTime": "sample string 7"}]}';

            String endpoint = req.getEndpoint();
            if(endpoint.contains('CHECK')) {
                res.setBody(checkResponse);
            } else if(endpoint.contains('ACH')) {
                res.setBody(achResponse);
            } else if(endpoint.contains('CAT_CARD')) {
                res.setBody(catCardResponse);
            } else if(endpoint.contains('MoreInfo')) {
                res.setBody(moreinfoResponse);
            }
            else {
                res.setBody(creditCardResponse);
            }
            res.setStatusCode(200);
            res.setStatus('OK');
            return res;
        }
    }

    private class MockFailure implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            string sampleResponse = '{"errorDetails": {"errorCode": "400", "message": "Whoops"}}';                
            res.setBody(sampleResponse);
            res.setStatusCode(400);
            res.setStatus('OK');
            return res;
        }
    }

    @IsTest
    static void testCheckCallout() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = 'CHECK';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;

        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        System.assertEquals('Check by Mail', updatedOpp.Payment_Method__c);
    }

    @IsTest
    static void testAchCallout() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = 'ACH';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;

        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        System.assertEquals('ACH', updatedOpp.Payment_Method__c);
    }

    @IsTest
    static void testCatCardCallout() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = 'CAT_CARD';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;

        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        System.assertEquals('Cat Card', updatedOpp.Payment_Method__c);
    }

    @IsTest
    static void testCreditCallout() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = 'CREDIT';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;

        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        System.assertEquals('Credit Card', updatedOpp.Payment_Method__c);
    }

    @IsTest
    static void testFailedCallout() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = '1234-5678-1234-5678';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;

        Test.setMock(HttpCalloutMock.class, new MockFailure());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        System.assertEquals(null, updatedOpp.Payment_Method__c);
    }
    
    @IsTest
    static void testMoreInfo() {
        Opportunity testOpp = [SELECT Id, Name FROM Opportunity WHERE Name = 'Test Opportunity 1' LIMIT 1];
        
        dfsle__EnvelopeStatus__c envStatus = new dfsle__EnvelopeStatus__c();
        envStatus.dfsle__DocuSignId__c = 'MoreInfo';
        envStatus.dfsle__SourceId__c = testOpp.Id;
        insert envStatus;
        		List<Account> testAccounts = new List<Account>();

        Account testAccount3 = GC_TestUtil.createAccount('TEST CUSTOMER', 'Aftermarket_Prospect_Account_Type');
		testAccount3.SOURCE__c = testSourceDB;
		testAccount3.CCAN__c = testCCAN;
		testAccount3.Registry_ID__c = testRegistryId;
		testAccounts.add(testAccount3);
        insert testAccounts;
        
        CVA_EBS_Staging__c testStaging = new CVA_EBS_Staging__c(
			Opportunity_Name__c = testOpp.Id,
			Account_Name__c = testAccount3.Id,
			Registry_ID__c = testRegistryId,
			CS_Customer_Number__c = testCCAN,
			Quote_Source__c = 'CS'
		);

    	insert testStaging;
        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        List<String> oppIds = new List<String>();
        oppIds.add(envStatus.Id);
        GC_CVA_DocusignPaymentCallout.getPaymentMethod(oppIds);
        Test.stopTest();

        Opportunity updatedOpp = [SELECT Id, Payment_Method__c FROM Opportunity WHERE Id = :testOpp.Id LIMIT 1];
        //System.assertEquals('MoreInfo', updatedOpp.Payment_Method__c);
    }

    
}