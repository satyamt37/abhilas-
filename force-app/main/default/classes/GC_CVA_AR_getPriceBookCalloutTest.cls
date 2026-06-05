@isTest
public class  GC_CVA_AR_getPriceBookCalloutTest {
    
    public class PriceBookApiCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"getPriceBookResponse":{"responseStatus":{"code":"GPB-399997"},"prices":[{"PRICEID":"PCD 100","PRICEDESCRIPTION":"test","PRODUCTGROUP":"grp","TOTALPRICE":100}]}}');
            return res;
        }
    }
    
    public class PriceBookApiCalloutMockError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setBody('{"responseStatus":{"code":"GPB-400000","message":"Bad request"}}');
            return res;
        }
    }
    
    
     public class PriceBookApiCalloutMockWithnodata implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"getPriceBookResponse":{"responseStatus":{"code":"GPB-399998"},"prices":[{"PRICEID":"","PRICEDESCRIPTION":"","PRODUCTGROUP":"","TOTALPRICE":0}]}}');
            return res;
        }
    }
    
    @isTest
    static void testGetQuoteOfferSuccess() {
        // Set up test data
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = acc.Id, Active_Assets__c = 2);
        insert c;
        Asset__c a = new Asset__c(Contract_Number__c = c.Id, Account__c = acc.Id, Digital_Services__c = 'Performance' );
        insert a; 
        Date todayDate = System.today();
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opportunity';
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
        Test.startTest();
        // Mock the callout
        Test.setMock(HttpCalloutMock.class, new PriceBookApiCalloutMock());
        
        // Run the method
        GC_CVA_AR_getPriceBookCallout.CVAResponseStatus response = GC_CVA_AR_getPriceBookCallout.getQuoteOffer(opp);
        Test.stopTest();
        // Verify the response
        System.assertEquals('200', response.statusCode);
        System.assertEquals('', response.message);
    }


 @isTest
    static void testGetQuoteOfferNodata() {
        // Set up test data
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = acc.Id, Active_Assets__c = 2);
        insert c;
        Asset__c a = new Asset__c(Contract_Number__c = c.Id, Account__c = acc.Id, Digital_Services__c = 'Performance' );
        insert a; 
        Date todayDate = System.today();
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opportunity';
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
        Test.startTest();
        // Mock the callout
        Test.setMock(HttpCalloutMock.class, new PriceBookApiCalloutMockWithnodata());
        
        // Run the method
        GC_CVA_AR_getPriceBookCallout.CVAResponseStatus response = GC_CVA_AR_getPriceBookCallout.getQuoteOffer(opp);
        Test.stopTest();
        // Verify the response
        System.assertEquals('400', response.statusCode);
      }
    
      @isTest
    public static void queuableTest(){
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
        
//        Opportunity oppt = [SELECT Id, name,Model__c,CurrencyIsoCode,Serial_Number__c,Contract_Number__c, CVA_Contract_Type__c,AccountId, Product_Group__c,CVA_Months__c,CVA_PM_Hours__c,Preventative_Maintenance__c,Remaining_Intervals__c,Renewal__c, Renewal_Batch_Status__c, Renewal_Integration_Error__c, Account.Customer_Division__c, CreatedDate FROM Opportunity where id =: opp.Id];
		Id jobId = System.enqueueJob(new GC_CVA_AR_PricingAPIJob(opp));
        String stats = [SELECT Id , Status FROM AsyncApexJob WHERE Id=:jobId][0].Status;
        System.debug('stats########'+stats);
        System.assertNotEquals('Completed' , [SELECT Id , Status FROM AsyncApexJob WHERE Id=:jobId][0].Status);
    }
    
    
    
    @isTest
    static void testErrorResponse() {
        
        string theQuery = 'select Id from RecordType where DeveloperName = \'';
        theQuery = theQuery + 'Standard_Opportunity_Record_Type\'';
        RecordType OppType = Database.query(theQuery);
        
        // Set up test data
        
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = acc.Id, Active_Assets__c = 2);
        insert c;
        Asset__c a = new Asset__c(Contract_Number__c = c.Id, Account__c = acc.Id, Digital_Services__c = 'Performance' );
        insert a; 
        Date todayDate = System.today();
        Opportunity opp = new Opportunity();
        opp.RecordTypeId = OppType.Id;
        opp.Name = 'Test Opportunity';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.today();
        opp.AccountId = acc.Id;
        opp.Model__c = 'Test Model';
        opp.Serial_Number__c = '12345';
        opp.CVA_Contract_Type__c = 'CVA12345';
        opp.CurrencyIsoCode='USD';
        opp.Product_Group__c = 'Test Product Group';
        opp.Preventative_Maintenance__c = 'Test Maintenance';
        opp.Remaining_Intervals__c = 5.0;
        opp.CVA_Months__c = '12';
        opp.CVA_PM_Hours__c = 100.0 ;
        insert opp;
        Test.startTest();
         
        // Mock the callout
        Test.setMock(HttpCalloutMock.class, new PriceBookApiCalloutMockError());
        
        // Run the method
        GC_CVA_AR_getPriceBookCallout.CVAResponseStatus response = GC_CVA_AR_getPriceBookCallout.getQuoteOffer(opp);
        Test.stopTest();
        
        Opportunity oppt= [select id,Renewal_Batch_Status__c from Opportunity where id = :opp.Id limit 1];
		        
        // Verify the response
        System.assertEquals('500', response.statusCode);
        //System.assertEquals('No response from Price Book Api integration callout', response.message); 
        System.assertEquals('Pricing Failed', oppt.Renewal_Batch_Status__c);
    } 
}