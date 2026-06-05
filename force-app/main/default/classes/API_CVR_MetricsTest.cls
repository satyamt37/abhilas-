@isTest
private  class API_CVR_MetricsTest {
    @isTest
    static void testExecuteCreatesMetrics() {
        
        List<Integration_Logs__c> logs = new List<Integration_Logs__c>();

        for (Integer i = 0; i < 30; i++) {
            String status = (Math.mod(i, 2) == 0) ? '200' : '500';
            logs.add(new Integration_Logs__c(
                Timestamp__c = Datetime.now().addMinutes(-i),
                Status_Code__c = status,
                Response_Time__c = 150 + i
            ));
        }
        insert logs;

        Test.startTest();
        API_CVR_Metrics job = new API_CVR_Metrics();
        String jobId = System.schedule('Test API CVR Metrics', '0 0 0 1 1 ? 2050', job);
        Test.stopTest();

        List<API_Metrics__c> metrics = [SELECT Id, Status_Code__c, Request_Count__c, Average_Response_Time__c FROM API_Metrics__c];
        System.assert(metrics.size() > 0);
    }

}