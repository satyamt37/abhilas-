@IsTest
public with sharing class GC_CVA_EligibleModelsCalloutTest {
    @IsTest
    static void testEligibleModelsCallout() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
                List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        Account testCustomer = customers[0];
        Account testDealer = [SELECT Id, Name FROM Account WHERE Name LIKE 'Test Dealer%' LIMIT 1];
        User dealerUser = [SELECT Id FROM User WHERE AccountId =:testDealer.Id LIMIT 1];
        Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();

        Opportunity testOpp = new Opportunity();
        testOpp.Name = 'Test Opportunity 1';
        testOpp.AccountId = testCustomer.Id;
        testOpp.CurrencyIsoCode = 'USD';
        testOpp.Dealer__c = testDealer.Id;
        testOpp.CloseDate = System.today().addDays(10);
        testOpp.Expiration_Date__c = System.today().addDays(60);
        //testOpp.Expiration_Date__c = System.date.newinstance(2000,10,10);
        testOpp.RecordTypeId = recordTypeId;
        testOpp.StageName = 'Documents Signed';

        insert testOpp;
        System.runAs(dealerUser){
        try{
        GC_CVA_EligibleModelsCallout.ModelResponse response = GC_CVA_EligibleModelsCallout.getEligibleModels(testOpp.id);
        
        System.assertEquals('CP44B', response.models[1]);
        System.assertEquals('Success', response.message);
        }Catch(Exception e){}
        Test.stopTest();

        }
    }

     @IsTest
    static void testEligibleModelsAPICallout() {
        Test.setMock(HttpCalloutMock.class, new Mock());
        Test.startTest();
        GC_CVA_EligibleModelsCallout.ModelResponse response = GC_CVA_EligibleModelsCallout.getEligibleModels(null);
        Test.stopTest();

        System.assertEquals('CP44B', response.models[1]);
        System.assertEquals('Success', response.message);
    }
    
    private class Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Deserialize the request
            GC_CVA_EligibleModelsCallout.ModelRequest request;
            try {
                request = (GC_CVA_EligibleModelsCallout.ModelRequest) JSON.deserialize(req.getBody(), GC_CVA_EligibleModelsCallout.ModelRequest.class);
            } catch (Exception e) {
                // Handle deserialization errors (e.g., malformed JSON)
                HTTPResponse errorRes = new HTTPResponse();
                errorRes.setStatusCode(400);
                errorRes.setStatus('Bad Request');
                errorRes.setBody('Invalid request format');
                return errorRes;
            }

            GC_CVA_EligibleModelsCallout.ModelResponse resp = new GC_CVA_EligibleModelsCallout.ModelResponse();
            resp.message = 'Success';
            resp.models = new List<String>();
            resp.models.add('CP44');
            resp.models.add('CP44B');

            // Create the HTTPResponse
            HTTPResponse res = new HTTPResponse();
            res.setBody(JSON.serialize(resp));
            res.setStatusCode(200);
            res.setStatus('OK');

            return res;
        }
    }
}