@istest 
public with sharing class GC_CVA_Vertex_API_CalloutTest {
    @TestSetup
    static void createTestData(){
        GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        opportunity Opp = testData.opportunities[0];
        Account acc = testData.customers[0];
        opp.Customer_Tax_Rate__c = 0;
        opp.CVA_Install_At_City__c = 'Nashville';
        opp.CVA_Install_At_Country__c = 'US';
        opp.CVA_Install_At_State_Province__c = 'TN';
        opp.CVA_Install_At_Zip_Postal_Code__c = '37206';
        opp.Renewal__c = true;
        opp.Renewal_Batch_Status__c = 'Created by Automation';
        update opp;
        string quoteRecordtypeid = Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
        Quote q = new quote();
        q.name = 'test';
        q.opportunityid = opp.id;
        q.recordTypeId = quoteRecordtypeid;
        insert q;
        CVA_Quote_Offer__c o = new CVA_Quote_Offer__c();
        o.name = 'test';
        o.Quote__c = q.Id;
        o.cva_value__c = 1000;
        o.CVA_Customer_Cost__c = 900;
        o.CVA_Discounts_Applied__c = 100;
        o.CVA_Customer_Sales_Tax__c = 0.00;
        o.CVA_Customer_Cost__c = 0.00;
        insert o;
        
                Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
        recordTypes = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id aftermarketTypeId = recordTypes.get('Aftermarket').getRecordTypeId();
        Contract_c__c contr;
        contr = new Contract_c__c();
         
        contr.Account__c = acc.Id;
        //contr.Dealer_Name__c = dAcct.Id;
        contr.CVA_Booking_Date__c = system.Today();
        contr.Reportable_Collection_Status__c = 'Current';
        insert contr;
        
       
        
        Asset__c asst1 = new Asset__c();
        asst1.name = 'cvaIDShouldBecomeId_asst';
        asst1.SerialNumber__c = 'JKL11111';
        asst1.source__c = 'US_CFSC_OU';
        asst1.Product_Group__c = 'BCP Core';
        asst1.RecordTypeId = aftermarketTypeId;
        asst1.CVA_Registration_ID__c = '';
        asst1.Convert_to_Managed__c = FALSE;        
        asst1.Disposition_Date__c = null;
        asst1.Effective_Date__c = Date.TODAY();
        asst1.Expected_Termination_Date__c = Date.TODAY() + 365;
        asst1.CVA_Starting_Hours__c = 0;
        asst1.Contract_Number__c = contr.Id;
        insert asst1; 
        Asset_Location__c assetLocation = new Asset_Location__c();
        assetLocation.Asset__c = asst1.Id;
        assetLocation.Install_At_City__c = 'DETROIT';
        assetLocation.Install_At_State_Province__c = 'MI';
        assetLocation.Install_At_Country__c='USA';
        assetLocation.Postal_Code__c = '48209';
        insert assetLocation;
         opp.Contract_Number__c = contr.Id;
        update opp;
    }
    
    @IsTest
    public static void testVertexCall(){
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		System.runAs(testUser){
            GC_CVA_Vertex_API_CalloutTest.createTestData();
            Test.startTest();
            resultId = GC_CVA_Vertex_API_Callout.vertexCallout(Opp.Id, null);
            Test.stopTest();
            CVA_Quote_Offer__c result = [select CVA_State_Tax__c, CVA_County_Tax__c, CVA_City_Tax__c, CVA_District_Tax__c, CVA_Customer_Sales_Tax__c, CVA_Customer_Cost__c from CVA_Quote_Offer__c where Quote__r.OpportunityId =: resultId];
            Opportunity resultOpp = [select id, Renewal_Batch_Status__c from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
            Assert.areEqual(100, result.CVA_State_Tax__c);
            Assert.areEqual(200, result.CVA_County_Tax__c);
            Assert.areEqual(300, result.CVA_District_Tax__c);
            Assert.areEqual(400, result.CVA_City_Tax__c);
            Assert.areNotEqual(null, result.CVA_Customer_Sales_Tax__c, 'Customer Sales Tax should be populated for batch records');
            Assert.areNotEqual(null, result.CVA_Customer_Cost__c, 'Customer Cost should be populated for batch records');
            Assert.areNotEqual(0.00, result.CVA_Customer_Sales_Tax__c, 'Customer Sales Tax should be populated for batch records');
            Assert.areNotEqual(0.00, result.CVA_Customer_Cost__c, 'Customer Cost should be populated for batch records');
            Assert.areEqual('Batch Complete', resultOpp.Renewal_Batch_Status__c, 'Opportunity Renewal batch status field should be properly populated');
        }
    }
    
    @IsTest
    public static void vertexCalloutResult() {
        GC_CVA_Vertex_API_CalloutTest.createTestData();
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser) {
            Test.startTest();
            boolean calloutResult = GC_CVA_Vertex_API_Callout.vertexCalloutResult(Opp.Id);
            Test.stopTest();
            
            Assert.areEqual(true, calloutResult, 'Vertex callout should be successful');
        }
    }
    
    @IsTest
    public static void vertexCalloutFailedResult() {
        GC_CVA_Vertex_API_CalloutTest.createTestData();
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexFailedCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser) {
            Test.startTest();
            boolean calloutResult = GC_CVA_Vertex_API_Callout.vertexCalloutResult(Opp.Id);
            Test.stopTest();
            
            Opportunity resultOppty = [SELECT Id, Renewal_Batch_Status__c, Renewal_Integration_Error__c FROM Opportunity where Id = :resultId];
            
            Assert.areEqual(false, calloutResult, 'Vertex callout should be failure');
            Assert.areEqual('Vertex Failed', resultOppty.Renewal_Batch_Status__c, 'Opportunity Batch Status field shloud be properly populated');
            Assert.areNotEqual(null, resultOppty.Renewal_Integration_Error__c, 'Opportunity integration error field shloud be properly populated');
        }
    }
    
    @IsTest
    public static void vertexCalloutFailedResultForManualRenewals() {
        GC_CVA_Vertex_API_CalloutTest.createTestData();
        Opportunity Opp = [select Id, Renewal_Batch_Status__c from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        opp.Renewal_Batch_Status__c = null;
        Id resultId = Opp.Id;
        update opp;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexFailedCalloutMock());
        
        Test.startTest();
        boolean calloutResult = GC_CVA_Vertex_API_Callout.vertexCalloutResult(Opp.Id);
        Test.stopTest();
        
        Opportunity resultOppty = [SELECT Id, Renewal_Batch_Status__c, Renewal_Integration_Error__c FROM Opportunity where Id = :resultId];
        
        Assert.areEqual(null, calloutResult, 'Vertex callout result should not be populated');
        Assert.areEqual(null, resultOppty.Renewal_Batch_Status__c, 'Opportunity Batch Status field should not be populated');
        Assert.areEqual(null, resultOppty.Renewal_Integration_Error__c, 'Opportunity integration error field should not be populated');
    }
    
    @IsTest
    public static void testVertexCaseCreation(){
        GC_CVA_Vertex_API_CalloutTest.createTestData();
        Opportunity Opp = [select id, Dealer__c, AccountId from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Test.startTest();
        GC_CVA_Vertex_API_Callout.createCaseForFailedVertexCall(Opp, 'test subject', 'test message');
        Test.stopTest();
        case c = [select id, Opportunity__c, RMComments__c from case where Subject = 'test subject' limit 1];
        system.assertEquals (c.RMComments__c, 'test message');

    }
    
        @IsTest
    public static void testAutoQuoteVertexCall(){
        
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Opp.CVA_Contract_Type__c = 'Auto Quote-Used';
        update opp;
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		System.runAs(testUser){
            GC_CVA_Vertex_API_CalloutTest.createTestData();
            Test.startTest();
            resultId = GC_CVA_Vertex_API_Callout.vertexCallout(Opp.Id, null);
            Test.stopTest();
            CVA_Quote_Offer__c result = [select CVA_State_Tax__c, CVA_County_Tax__c, CVA_City_Tax__c, CVA_District_Tax__c, CVA_Customer_Sales_Tax__c, CVA_Customer_Cost__c from CVA_Quote_Offer__c where Quote__r.OpportunityId =: resultId];
            Opportunity resultOpp = [select id, Renewal_Batch_Status__c from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
            Assert.areEqual(100, result.CVA_State_Tax__c);
            Assert.areEqual(200, result.CVA_County_Tax__c);
            Assert.areEqual(300, result.CVA_District_Tax__c);
            Assert.areEqual(400, result.CVA_City_Tax__c);
            Assert.areNotEqual(null, result.CVA_Customer_Sales_Tax__c, 'Customer Sales Tax should be populated for batch records');
            Assert.areNotEqual(null, result.CVA_Customer_Cost__c, 'Customer Cost should be populated for batch records');
            Assert.areNotEqual(0.00, result.CVA_Customer_Sales_Tax__c, 'Customer Sales Tax should be populated for batch records');
            Assert.areNotEqual(0.00, result.CVA_Customer_Cost__c, 'Customer Cost should be populated for batch records');
            Assert.areEqual('Docs Failed', resultOpp.Renewal_Batch_Status__c, 'Opportunity Renewal batch status field should be properly populated');
        }
    }
    
     @IsTest
    public static void testVertexCallNull(){
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
         opp.CVA_Install_At_City__c = null;
        opp.CVA_Install_At_Country__c = null;
         opp.CVA_Install_At_State_Province__c = null;
         opp.CVA_Install_At_Zip_Postal_Code__c = null;
       update opp;
        
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_Vertex_API_CalloutTest.createTestData();
            Test.startTest();
            resultId = GC_CVA_Vertex_API_Callout.vertexCallout(Opp.Id, null);
            Test.stopTest();
        }   
        }
    
    
     @IsTest
    public static void testVertexCallNullQuote(){
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        
        CVA_Quote_Offer__c cva =[select id from CVA_Quote_Offer__c limit 1];
          cva.Quote__r=null;
        update cva;
         opp.CVA_Install_At_City__c = null;
        opp.CVA_Install_At_Country__c = null;
         opp.CVA_Install_At_State_Province__c = null;
         opp.CVA_Install_At_Zip_Postal_Code__c = null;
      
       update opp;
        
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            GC_CVA_Vertex_API_CalloutTest.createTestData();
            Test.startTest();
            resultId = GC_CVA_Vertex_API_Callout.vertexCallout(Opp.Id, null);
            Test.stopTest();
        }   
        }
}