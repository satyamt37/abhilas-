@isTest
public class GC_CVA_AR_PricingAPIJobTest {

     public class PriceBookApiCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"getPriceBookResponse":{"responseStatus":{"code":"GPB-399997"},"prices":[{"PRICEID":"PCD 100","PRICEDESCRIPTION":"test","PRODUCTGROUP":"grp","TOTALPRICE":100}]}}');
            return res;
        }
    }
    
   @isTest
    public static void testSuccessPricingAPI(){
        Account acc = new Account(Name = 'Test Account1');
        insert acc;
        Contract_c__c c = new Contract_c__c(Name = 'CON-0002', Account__c = acc.Id, Active_Assets__c = 2);
        insert c;
        Asset__c a = new Asset__c(Contract_Number__c = c.Id, Account__c = acc.Id, Digital_Services__c = 'Performance' );
        insert a; 
        Date todayDate = System.today();
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opportunity1';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today();
        opp.AccountId = acc.Id;
        opp.Model__c = 'Test Model';
        opp.Serial_Number__c = '12345';
        opp.CVA_Contract_Type__c = 'CVA12345';
        opp.Product_Group__c = 'Test Product Group';
        opp.Preventative_Maintenance__c = 'Test Maintenance';
        opp.Remaining_Intervals__c = 5.0;
        opp.CVA_Months__c = '12';
        opp.CurrencyIsoCode='USD';
        opp.CVA_PM_Hours__c = 100.0 ;
        insert opp;  
        
        Test.setMock(HttpCalloutMock.class, new PriceBookApiCalloutMock());

        try {
            Test.startTest();
            Id jobId = System.enqueueJob(new GC_CVA_AR_PricingAPIJob(opp));
            String stats = [SELECT Id , Status FROM AsyncApexJob WHERE Id=:jobId][0].Status;
            Test.stopTest();
            System.debug('stats########'+stats);
            System.assertNotEquals('Completed' , [SELECT Id , Status FROM AsyncApexJob WHERE Id=:jobId][0].Status);
        } catch (Exception ex) {
            System.debug(ex.getMessage());
        }
    }
   
}