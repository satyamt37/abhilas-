@isTest
public class GC_CVA_AR_VertexAPIJobTest {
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
    }
    
    @IsTest
    public static void vertexCalloutResult() {
        createTestData();
        Opportunity Opp = [select id from Opportunity where CVA_Install_At_City__c = 'Nashville' limit 1];
        Id resultId = Opp.Id;
        Test.setMock(HttpCalloutMock.class, new GC_CVA_VertexCalloutMock());
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser) {
            try {
                Test.startTest();
                System.enqueueJob(new GC_CVA_AR_VertexAPIJob(opp));
                Test.stopTest();
            } catch (Exception ex) {
                System.debug(ex.getMessage());
            }
        }
    }
}