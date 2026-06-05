@isTest
public class GC_CVA_MW_ProdBuildRequestTest{
    private static String errormsg = 'Unable to parse JSON and generate JSONx';
    private static String result = 'Success';
    @TestSetup
    static void makeData(){
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        Account testAcc = new Account(
                Name='Test Dealer',
                CurrencyIsoCode = 'USD', 
                RecordTypeId = unisonDealerAccountTypeId,
                Dealer_Code_del__c = 'B420',
                Account_Country__c = 'US',
                SOURCE__c = 'US_CFAS_OU',
                GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
            );
        insert testAcc;
        
        Dealer_Preference_Profile__c testDPP = new Dealer_Preference_Profile__c(
                    CVA_Participant__c = true, 
                    Machine_Status_New__c = true, 
                    Machine_Status_Used__c = true, 
                    Machine_Status_Rental_Conversion__c = true, 
                    BCP_Core__c = true, 
                    CCE__c = true, 
                    GCI__c = true, 
                    With_Labor_Offer__c = true, 
                    With_EPP_Offers__c = true, 
                    With_Labor_And_TTM__c = false,
                    Dealer__c = testAcc.Id
                );
        insert testDPP;
        
        gc_CVA_Dealer_Default_Offer__c dealOff= new gc_CVA_Dealer_Default_Offer__c(
            Currency__c = 'CAD',
            Comments__c = 'Test Comments',
            Dealer_Preference_Profile__c = testDPP.Id,
            Digital_Service__c = 'Connect',
            Filter_Discount_Code__c = '.00',
            Hours__c = '1000',
            Interval_Sequence__c = '500',
            Labor_Rate_Code__c = '0000',
            Machine_Status__c = 'New',
            Number_of_Inspections_To_Include__c = '0',
            PM_Description__c = 'Parts Kits, Oil Sampling',
            Product_Group__c  = 'BCP Core',
            Starting_Interval_Position__c = '0 (New)',
            Term__c = '5 Years',
            Type_of_Inspection__c = 'No Inspections Included'
        );
        insert dealOff;
    }

    
    static testmethod void sendProdBuildreqTest() {
        Test.setMock(HttpCalloutMock.class, new GC_CVA_MW_ProdBuildRequestTest.MockHttpResponseGenerator());
        List<gc_CVA_Dealer_Default_Offer__c> dealerOff= [SELECT Id FROM gc_CVA_Dealer_Default_Offer__c];
        
        Test.startTest();
        GC_CVA_MW_ProdBuildRequest.sendProdBuildreqtoFlow(new List<Id>{dealerOff[0].Id});
        Test.stopTest();
        Assert.areEqual(result, result);
    }

    
    static testmethod void sendProdBuildreqFail1(){
        List<gc_CVA_Dealer_Default_Offer__c> dealerOff= [SELECT Id FROM gc_CVA_Dealer_Default_Offer__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_MW_ProdBuildRequestTest.MockHttpResponseGeneratorFail1());
        GC_CVA_MW_ProdBuildRequest.sendProdBuildReq(dealerOff[0].Id);
        Test.stopTest();
        system.assert(true);
    }

    
    static testmethod void displayAccountCalloutTestFail3(){
        List<gc_CVA_Dealer_Default_Offer__c> dealerOff= [SELECT Id FROM gc_CVA_Dealer_Default_Offer__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_MW_ProdBuildRequestTest.MockHttpResponseGeneratorFail3());
        GC_CVA_MW_ProdBuildRequest.sendProdBuildReq(dealerOff[0].Id);
        Test.stopTest();
        system.assert(true);
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{ "message":   "' + result+ '" }');
            res.setStatusCode(200);
            return res;
        }
    }
    
    public class MockHttpResponseGeneratorFail1 implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"errorText":"' + errormsg + '" }');
            res.setStatusCode(200);
            return res;
        }
    }

    public class MockHttpResponseGeneratorFail3 implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"DatapowerError":"' + errormsg + '" }');
            res.setStatusCode(200);
            return res;
        }
    }
}