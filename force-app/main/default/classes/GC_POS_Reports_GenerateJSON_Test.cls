@isTest
public class GC_POS_Reports_GenerateJSON_Test {
    
    @isTest
    static void testProcessResponse() {
        Test.startTest();
        String jsonResponse = '{"transactionId": "12345", "monthlyFeeSummary": [{"assocID": "assoc123", "processingDate": "2024-01-01", "feeItemName": "Monthly Fee", "incomeAmount": "100.00"}], "dailyFundingSummary": [{"achPostingDate": "2024-01-02", "assocID": "assoc123", "NetDesposit": "500.00"}], "status": {"statusCode": "200", "message": "Success", "severity": "info"}}';
        
        GC_POS_Reports_GenerateJSON.WebResponse webResponse = new GC_POS_Reports_GenerateJSON.WebResponse();
        
        webResponse = GC_POS_Reports_GenerateJSON.processResponse(jsonResponse, webResponse);
        
        // Validate the response data
        System.assertEquals('12345', webResponse.transactionId);
        System.assertNotEquals(0, webResponse.monthlyFeeSummary.size());
        System.assertNotEquals(0, webResponse.dailyFundingSummary.size());
        System.assertEquals('200', webResponse.status.statusCode);
        System.assertEquals('Success', webResponse.status.message);
        System.assertEquals('info', webResponse.status.severity);
        
        // Validate monthly fee summary data
        GC_POS_Reports_GenerateJSON.monthlyFeeSummary monthlyFee = webResponse.monthlyFeeSummary[0];
        System.assertEquals('assoc123', monthlyFee.assocID);
        System.assertEquals('2024-01-01', monthlyFee.processingDate);
        System.assertEquals('Monthly Fee', monthlyFee.feeItemName);
        System.assertEquals('100.00', monthlyFee.incomeAmount);
        
        // Validate daily funding summary data
        GC_POS_Reports_GenerateJSON.dailyFundingSummary dailyFunding = webResponse.dailyFundingSummary[0];
        System.assertEquals('2024-01-02', dailyFunding.achPostingDate);
        System.assertEquals('assoc123', dailyFunding.assocID);
        System.assertEquals('500.00', dailyFunding.NetDesposit);
        
       Test.stopTest();
    }
}