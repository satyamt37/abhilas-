@isTest
public class GC_CVA_StagingCostDetailsTest {
    private static String errormsg = 'Unable to parse JSON and generate JSONx';
    private static String testCostId = 'N10424540922110482000221401';
    private static String testprcId = 'N104245409221104820002215401';
    @TestSetup
    static void makeData(){
    Id recType = Schema.SObjectType.Account.getrecordtypeinfosbydevelopername().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
        Account testAccount = new Account (
            RecordTypeId = recType,
            Name = 'test Account'
        );
        insert testAccount;
        
        Opportunity testOpp = new Opportunity(
            Name = 'Test Opp', 
            StageName = 'Quoted', 
            CloseDate = Date.parse('01/01/2024'),
            Renewal__c = True, 
            Renewal_Batch_Status__c = 'Created by Automation',
            AccountId = testAccount.id );
        insert testOpp;
        
        Quote testQuote = new Quote(  
            Name = 'Test Quote',
            Labor_Rate_Code__c = 'T001',
            OpportunityId = testOpp.id);
        insert testQuote;
        
        CVA_EBS_Staging__c stagingRecord = new CVA_EBS_Staging__c(
            Quote_Name__c = testQuote.Id,
            Revenue_Adjustment__c = 30,
            Term__c = 20,
            Internal_Adjustment__c = 20,
            Sales_Tax_Adjustment__c = 25, 
            Internal_Adjustment_Reason__c ='CFAS CVA Merchandising',
            Staging_Message__c = 'rtyuioc',
            Revenue_Adjustment_Reason__c = 'Misc Revenue', 
            Sales_Tax_Adjustment_Reason__c = 'Sales Tax not Collected',
            Opportunity_Name__c = testOpp.id
        );
        insert stagingRecord;
    }

    @isTest
    static void displayAccountCalloutTest() {
        List<CVA_EBS_Staging__c> stagings = [SELECT Id FROM CVA_EBS_Staging__c];
        system.debug('stagings::'+stagings );
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_StagingCostDetailsTest.MockHttpResponseGenerator());
        String result = GC_CVA_StagingCostDetails.displayAccountCallout(stagings[0].Id);
        Test.stopTest();
        //Assert.areEqual('Success', result);
        stagings = [SELECT Id, CVA_Cost_ID__c, CVA_Price_ID__c FROM CVA_EBS_Staging__c];
        //Assert.areEqual(testCostId, stagings[0].CVA_Cost_ID__c);
        //Assert.areEqual(testprcId, stagings[0].CVA_Price_ID__c);
    }

    @IsTest
    static void displayAccountCalloutTestFail1(){
        List<CVA_EBS_Staging__c> stagings = [SELECT Id FROM CVA_EBS_Staging__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_StagingCostDetailsTest.MockHttpResponseGeneratorFail1());
        String result = GC_CVA_StagingCostDetails.displayAccountCallout(stagings[0].Id);
        Test.stopTest();
        //Assert.areEqual(errormsg, result);
    }

    @IsTest
    static void displayAccountCalloutTestFail2(){
        List<CVA_EBS_Staging__c> stagings = [SELECT Id FROM CVA_EBS_Staging__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_StagingCostDetailsTest.MockHttpResponseGeneratorFail2());
        String result = GC_CVA_StagingCostDetails.displayAccountCallout(stagings[0].Id);
        Test.stopTest();
       // Assert.areEqual(errormsg, result);
    }

    @IsTest
    static void displayAccountCalloutTestFail3(){
        List<CVA_EBS_Staging__c> stagings = [SELECT Id FROM CVA_EBS_Staging__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_StagingCostDetailsTest.MockHttpResponseGeneratorFail3());
        String result = GC_CVA_StagingCostDetails.displayAccountCallout(stagings[0].Id);
        Test.stopTest();
       // Assert.areEqual('DatapowerError: ' + errormsg, result);
    }

    @IsTest
    static void displayAccountCalloutTestFail4(){
        List<CVA_EBS_Staging__c> stagings = [SELECT Id FROM CVA_EBS_Staging__c];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_CVA_StagingCostDetailsTest.MockHttpResponseGeneratorFail4());
        String result = GC_CVA_StagingCostDetails.displayAccountCallout(stagings[0].Id);
        String sresult = GC_CVA_OffersController.searchSerialNoForModelNumber('test1234');
       
        Test.stopTest();
        //Assert.areEqual('DatapowerError: ' + errormsg, result);
    }
    
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{ "CVA_PRC_ID": "' + testprcId + '", "CVA_COST_ID": "' + testCostId + '", "CVA_COST_DESC": "GZ8,308.5-07,48,2000 Hours,500 Standard Interval,Parts Kits, Oil Sampling, Labor, Fluids, TT&M,Connect,Gen 1,With Cab, Standard liter ", "CVA_PRC_AMT": "8640.00"}');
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

    public class MockHttpResponseGeneratorFail2 implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"errorText":"' + errormsg + '" }');
            res.setStatusCode(400);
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

    public class MockHttpResponseGeneratorFail4 implements HttpCalloutMock {
        // Implement this interface method
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"DatapowerError":"' + errormsg + '" }');
            res.setStatusCode(400);
            return res;
        }
    }
}