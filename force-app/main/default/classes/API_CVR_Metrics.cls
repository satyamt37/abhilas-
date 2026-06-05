global class API_CVR_Metrics implements Schedulable {
    global void execute(SchedulableContext context) {
        Datetime lastHour = Datetime.now().addHours(-1);
        AggregateResult [] Results = [
            SELECT COUNT(Id) totalRequests, Status_Code__c, AVG (Response_Time__c) avgResponseTime
            FROM Integration_Logs__c
            WHERE Timestamp__c >= :lastHour
            GROUP BY Status_Code__c
        ];
        // Initialize a list to store API_Metrics__c records
        List<API_Metrics__c> metricsToInsert = new List<API_Metrics__c>();

        // Iterate through the aggregate results
        for (AggregateResult ar : results) {
            API_Metrics__c metrics = new API_Metrics__c();
            metrics.Date_Time__c = Datetime.now();
            metrics.Average_Response_Time__c = Integer.valueOf(ar.get('avgResponseTime'));
            metrics.Requests_Per_Minute__c = (Integer)ar.get('totalRequests') / 60;
            metrics.Status_Code__c = (string)ar.get('Status_Code__c');
            metrics.Request_Count__c = (integer)ar.get('totalRequests');
            metrics.Error_Rate__c = calculateErrorRate((string)ar.get('Status_Code__c'), (integer)ar.get('totalRequests'));

        // Create API_Metrics__c record
            metricsToInsert.add(metrics);
        }

        if (!metricsToInsert.isEmpty()) {
            insert metricsToInsert;
        }
    }

    // Helper method to calculate error rate
    private Decimal calculateErrorRate(String statusCode, Integer numRequests) {
            // Example logic: Count 4xx and 5xx as errors
            if (statusCode.startsWith('4') || statusCode.startsWith('5')) {
                return 100.0; // 100% of these are errors
            } else {
                return 0.0;
            }
        }
     
}

// String CRON_EXP = '0 0 * * * ?'; 
//API_CVR_Metrics sch = new API_CVR_Metrics(); 
//system.schedule('Hourly Example Batch Schedule job', CRON_EXP, sch);