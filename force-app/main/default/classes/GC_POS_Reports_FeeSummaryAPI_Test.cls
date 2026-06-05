@isTest
public class GC_POS_Reports_FeeSummaryAPI_Test {
	@TestSetup
    static void makeData(){
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_POS_Daily_Fee_Summary', Long_Value__c = 'getdailyfundingsummary')); //'/getdailyfundingsummary'
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_POS_Monthly_Fee_Summary', Long_Value__c = 'getmonthlyfeesummaryr'));//'/getmonthlyfeesummary'
        insert gpProperties;
        
        List<POS_Dealer_Locations__c> dealerLocation = new List<POS_Dealer_Locations__c>();
        insert dealerLocation;
    }
    
    static GC_POS_Reports_GenerateJSON.WebRequest buildRequest() {
        String transactionId = '000007777';
        String dateStr = Date.today().format();
        String feeItemName = 'testFee';
        String bankId = '12345';
        String dwhInstance = '';
        List<POS_Dealer_Locations__c> dealerLocations = [SELECT 
                           Id, Dealer_Association_Id__c 
                           FROM 
                           POS_Dealer_Locations__c WITH USER_MODE];
        
        list<string> associationIds = new list<string>();
        for(POS_Dealer_Locations__c dealerLocation : dealerLocations){
            associationIds.add(dealerLocation.Dealer_Association_Id__c);
        }
        GC_POS_Reports_GenerateJSON.WebRequest request = new GC_POS_Reports_GenerateJSON.WebRequest();
        request.transactionId = '000007777';
        request.startDate = dateStr;
        request.endDate = dateStr+5;
        request.feeItemName = feeItemName;
        request.bankId = bankId;
        request.dwhInstance = dwhInstance;
        request.associationIds = associationIds;
        return request;
    }
    
    @isTest
    static void testPOSFeeSummary_Success() {
        Boolean isDaily = false;
        
        Test.startTest();
        GC_POS_Reports_GenerateJSON.WebRequest ReportsRequest = buildRequest();
        GC_POS_Reports_GenerateJSON.WebResponse response = GC_POS_Reports_FeeSummaryAPI.POSFeeSummary(ReportsRequest,isDaily);
        
        isDaily = true;
        GC_POS_Reports_GenerateJSON.WebResponse response2 = GC_POS_Reports_FeeSummaryAPI.POSFeeSummary(ReportsRequest,isDaily);
        Test.stopTest();
    }
}