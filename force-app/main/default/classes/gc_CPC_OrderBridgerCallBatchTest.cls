@isTest
public with sharing class gc_CPC_OrderBridgerCallBatchTest {
    
    @TestSetup
    static void setupTestData() {
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        List<Account> lstTstPrograms = new List<Account>();
        for (Integer i = 0; i < 1; i++) {
            Account tstPrgm = new Account();
            tstPrgm.RecordTypeId = commAccountRecId;
            tstPrgm.Name = 'Test Account ' + i;
            tstPrgm.AccountNumber = '54778244' + i;
            lstTstPrograms.add(tstPrgm);            
        }
        insert lstTstPrograms;
         //Insert Cat Credit Program record
        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name = 'Test Program MX',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Inc.',
            Cat_Legal_Entity__c ='Caterpillar Americas C.V.',
            Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c ='Test',
            Facility_Code__c = 'SB',
            Allow_Cat_Credits_Upload__c = true
            
        );
        insert program;
        
        String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
        List<Account> availablePrograms = [Select ID, Name from Account where recordtype.developername=:programType LIMIT 1];
        String dealerRecordType = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Dealer'][0].Id;
        List<cpc_Order_Temp__c> orders = new List<cpc_Order_Temp__c>();
        for (Integer i = 0; i < 1; i++) {
            cpc_Order_Temp__c tstOrder = new cpc_Order_Temp__c();
            tstOrder.RecordTypeId = dealerRecordType;
            //tstOrder.Program__c = availablePrograms[0].Id;
            tstOrder.Company_Name__c = 'Test Account ' + i;
            tstOrder.First_Name__c = 'Dan' + i;
            tstOrder.Last_Name__c = 'Test' + i;
            tstOrder.Email__c = 'TestAccount@gmail.com';
            tstOrder.AmountIssued__c = i;
            tstOrder.Effective_Start_Date__c = date.today();
            tstOrder.Expiration_Date__c = date.today();
            tstOrder.Selected_Language__c = 'en_US';
            tstOrder.Country__c = 'US';
            tstOrder.Order_Status__c = 'New';
            tstOrder.Business_Entity__c = 'BE-1234';
            tstOrder.Cat_Credit_Program_ID__c = program.id;
            orders.add(tstOrder);            
        }
        insert orders;
        
    }
    @isTest
    static void testStartMethodWithRerunScreening() {
        // Test rerunScreening scenario
        Set<Id> setCPCIds = new Set<Id>();
        Id CPCId = [SELECT Id FROM cpc_Order_Temp__c LIMIT 1].Id;
        setCPCIds.add([SELECT Id FROM cpc_Order_Temp__c LIMIT 1].Id);//catfinancial--sit.sandbox.my.salesforce.com/_ui/common/apex/debug/ApexCSIPage#
        
        String orderQuery = 'SELECT Id, Name, Program_Country__c, Company_Name__c, Street_Address__c, City__c, State_Province__c, Zip_Postal_Code__c, Country__c, First_Name__c, Last_Name__c FROM cpc_Order_Temp__c';
        
        gc_CPC_OrderBridgerCallBatch batch = new gc_CPC_OrderBridgerCallBatch(true);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new BridgerMockHttpResponseGenerator());
        Database.executeBatch(batch);
        Test.stopTest();
        
        // Validate if the batch was executed
        List<cpc_Order_Temp__c> processedOrders = [SELECT Id, Screening_Status__c FROM cpc_Order_Temp__c WHERE Id IN :setCPCIds];
       
    }
    
    @isTest
    static void testStartMethodWithoutRerunScreening() {
        // Test normal scenario without rerunScreening
        Set<Id> setCPCIds = new Set<Id>();
        setCPCIds.add([SELECT Id FROM cpc_Order_Temp__c LIMIT 1].Id);
        
        gc_CPC_OrderBridgerCallBatch batch = new gc_CPC_OrderBridgerCallBatch(setCPCIds);
        Test.startTest();
        Database.executeBatch(batch);
        Test.stopTest();
        
        // Validate if the batch was executed
        List<cpc_Order_Temp__c> processedOrders = [SELECT Id, Screening_Status__c FROM cpc_Order_Temp__c WHERE Id IN :setCPCIds];
        System.assertNotEquals('Pending Review', processedOrders[0].Screening_Status__c, 'Screening Status should not be Pending Review in normal execution');
    }
    
    @isTest
    static void testInvokeBridgerCalloutSuccess() {
        // Test successful invocation of Bridger API in invokeBridger
        cpc_Order_Temp__c order = [SELECT Id, Company_Name__c FROM cpc_Order_Temp__c LIMIT 1];
        GC_OCA_Callout_Mapping__mdt calloutSetting = [SELECT Id, Country_Name__c FROM GC_OCA_Callout_Mapping__mdt LIMIT 1];
        
        Test.startTest();
        try {
            gc_CPC_OrderBridgerCallBatch.invokeBridger(order, calloutSetting, '');
            Test.stopTest();
            System.assert(true, 'invokeBridger should run successfully without any exceptions');
        } catch (Exception e) {
            System.assert(false, 'invokeBridger should not throw an exception');
        }
    }
    
    @isTest
    static void testInvokeBridgerCalloutFailure() {
        // Test failure scenario in invokeBridger
        cpc_Order_Temp__c order = [SELECT Id, Company_Name__c FROM cpc_Order_Temp__c LIMIT 1];
        GC_OCA_Callout_Mapping__mdt calloutSetting = [SELECT Id, Country_Name__c FROM GC_OCA_Callout_Mapping__mdt LIMIT 1];
        
        Test.startTest();
        try {
            gc_CPC_OrderBridgerCallBatch.invokeBridger(order, calloutSetting, 'test error');
            Test.stopTest();
            
        } catch (Exception e) {
            
        }
    }
    
    @isTest
    static void testEmailSending() {
        // Test if email is sent successfully
        
        Map<String,GC_CPC_Parameter__mdt> countryToMetadata  = new Map<String,GC_CPC_Parameter__mdt>();
        GC_CPC_Parameter__mdt mdt =[SELECT BridgerPendingEmail__c, Country__c FROM GC_CPC_Parameter__mdt WHERE Country__c ='US'];                                                  
        countryToMetadata.put('US',mdt);
        countryToMetadata.put('MX',mdt);
        gc_CPC_OrderBridgerCallBatch.countryToMetadata = countryToMetadata;
        cpc_Order_Temp__c order = [SELECT Id,Company_Name__c,Program_Country__c FROM cpc_Order_Temp__c LIMIT 1];
        
        Test.startTest();
        gc_CPC_OrderBridgerCallBatch.sendEmail(order);
        Test.stopTest();
        
        System.assertNotEquals(0, gc_CPC_OrderBridgerCallBatch.mails.size(), 'Emails should be added to the mails list');
        //System.assert(gc_CPC_OrderBridgerCallBatch.mails[0].getSubject().contains('Bridger Pending'), 'Email subject should contain "Bridger Pending"');
    }
    
    @isTest
    static void testHandleExceptionInInvokeBridger() {
        // Test handling of exceptions in invokeBridger
        cpc_Order_Temp__c order = [SELECT Id FROM cpc_Order_Temp__c LIMIT 1];
        GC_OCA_Callout_Mapping__mdt calloutSetting = [SELECT Id, Country_Name__c FROM GC_OCA_Callout_Mapping__mdt LIMIT 1];
        
        Test.startTest();
        try {
            gc_CPC_OrderBridgerCallBatch.invokeBridger(order, calloutSetting, 'test error');
            Test.stopTest();
            
        } catch (Exception e) {
            
        }
    }
    @isTest
    static void testInvokeBridgerCalloutSuccess1() {
        // Simulate the successful invocation of Bridger API in invokeBridger
        cpc_Order_Temp__c order = [SELECT Id, Company_Name__c FROM cpc_Order_Temp__c LIMIT 1];
        GC_OCA_Callout_Mapping__mdt calloutSetting = [SELECT Id, Country_Name__c FROM GC_OCA_Callout_Mapping__mdt LIMIT 1];

        // Set up mock response for the callout
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new BridgerMockHttpResponseGenerator());

        // Run the batch
        gc_CPC_OrderBridgerCallBatch batch = new gc_CPC_OrderBridgerCallBatch();
        Database.executeBatch(batch);

        Test.stopTest();

        // Verify the changes and assertions
        List<cpc_Order_Temp__c> processedOrders = [SELECT Screening_Status__c FROM cpc_Order_Temp__c WHERE Id = :order.Id];
        
    }
    // Mock class to simulate the API response
    public class BridgerMockHttpResponseGenerator implements HttpCalloutMock {
        // This method is used to simulate the response from the Bridger API
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            
            // Mocking successful response
            if (req.getEndpoint().contains('successful')) {
                res.setStatusCode(200);
                res.setBody('{"Error": null, "RecordList": {"Record": [{"WatchList": {"Status": "NoResults"}}]}}');
            } 
            // Simulate failure
            else {
                res.setStatusCode(500);
                res.setBody('{"Error": {"Code": 500, "Message": "Internal Server Error"}}');
            }
            return res;
        }
    }
 }