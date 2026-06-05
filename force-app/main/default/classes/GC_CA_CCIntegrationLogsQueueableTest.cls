/**
 * Owner        : Anupam Shrivastava
 * @description : Test class for GC_CA_CatCentralIntegrationLogsQueueable class.
 */
@isTest
private class GC_CA_CCIntegrationLogsQueueableTest {

    @isTest
    static void testFullConstructorExecution() {
        Test.startTest();
        IllegalArgumentException ex = new IllegalArgumentException('Test exception');
        GC_CA_CatCentralIntegrationLogsQueueable queueableJob = new GC_CA_CatCentralIntegrationLogsQueueable(
            'TestApi',
            'TestHandler',
            'POST',
            'https://test.endpoint.com',
            '001000000000000',
            'pay_123',
            'TEST_SOURCE',
            'track_456',
            '{"req":"body"}',
            '{"res":"body"}',
            'No Error',
            true,
            ex,
            'Test message'
        );
        System.enqueueJob(queueableJob);
        Test.stopTest();

        List<Integration_Logs__c> logs = [SELECT Id, Endpoint__c, Status__c, Source__c, TrackingId__c, Search_Identifier__c, Request__c, Response__c, Exception_Message__c, Validation_Reason__c FROM Integration_Logs__c];
        System.assertEquals(1, logs.size(), 'One integration log should be created');
        System.assertEquals('https://test.endpoint.com', logs[0].Endpoint__c, 'Endpoint should match');
        System.assertEquals('SUCCESS', logs[0].Status__c, 'Status should be SUCCESS');
        System.assertEquals('TEST_SOURCE', logs[0].Source__c, 'Source should match');
        System.assertEquals('track_456', logs[0].TrackingId__c, 'TrackingId should match');
        System.assertEquals('001000000000000', logs[0].Search_Identifier__c, 'Search_Identifier__c should be accountId');
        System.assertEquals('Test message', logs[0].Validation_Reason__c, 'Validation Reason should match');
        System.assertNotEquals(null, logs[0].Exception_Message__c, 'Exception Message should not be null');
    }

    @isTest
    static void testConvenienceConstructorExecution() {
        Test.startTest();
        GC_CA_CatCentralIntegrationLogsQueueable queueableJob = new GC_CA_CatCentralIntegrationLogsQueueable(
            'TestApi2',
            'TestHandler2',
            'GET',
            'https://test.endpoint2.com',
            '',
            'pay_789',
            null,
            'track_789',
            '{"req":"another_body"}',
            '{"res":"another_body"}',
            'No Error',
            true,
            'Another test message'
        );
        System.enqueueJob(queueableJob);
        Test.stopTest();

        List<Integration_Logs__c> logs = [SELECT Id, Endpoint__c, Status__c, Source__c, TrackingId__c, Search_Identifier__c, Request__c, Response__c, Exception_Message__c, Validation_Reason__c FROM Integration_Logs__c];
        System.assertEquals(1, logs.size(), 'One integration log should be created');
        System.assertEquals('https://test.endpoint2.com', logs[0].Endpoint__c, 'Endpoint should match');
        System.assertEquals('SUCCESS', logs[0].Status__c, 'Status should be SUCCESS');
        System.assertEquals('CAT_CENTRAL', logs[0].Source__c, 'Source should default to CAT_CENTRAL');
        System.assertEquals('track_789', logs[0].TrackingId__c, 'TrackingId should match');
        System.assertEquals('pay_789', logs[0].Search_Identifier__c, 'Search_Identifier__c should be paymentId');
        System.assertEquals('Another test message', logs[0].Validation_Reason__c, 'Validation Reason should match');
    }

    @isTest
    static void testCatchBlockExecution() {
        Test.startTest();
        String impossiblyLargeEndpoint = 'a'.repeat(135000);
        
        GC_CA_CatCentralIntegrationLogsQueueable queueableJob = new GC_CA_CatCentralIntegrationLogsQueueable(
            'TestApiCatch', 
            'TestHandlerCatch', 
            'POST', 
            impossiblyLargeEndpoint,
            '001000000000000', 
            'pay_catch', 
            'TEST_CATCH_SOURCE', 
            'track_catch_1', 
            null, 
            null, 
            null, 
            false, 
            null, 
            'Testing exception block' 
        );
        System.enqueueJob(queueableJob);
        Test.stopTest();

        List<Integration_Logs__c> logs = [SELECT Id, Status__c, Source__c, TrackingId__c, Status_Message__c, Exception_Message__c FROM Integration_Logs__c];
        System.assertEquals(1, logs.size(), 'One fallback integration log should be created');
        System.assertEquals('FAILURE', logs[0].Status__c, 'Status should map to IS_FAILURE');
        System.assertEquals('TEST_CATCH_SOURCE', logs[0].Source__c, 'Source should match');
        System.assertEquals('track_catch_1', logs[0].TrackingId__c, 'TrackingId should match');
        System.assertEquals('EXCEPTION', logs[0].Status_Message__c, 'Status_Message__c should mark an exception');
        System.assertNotEquals(null, logs[0].Exception_Message__c, 'Exception Message should be populated by the DmlException message');
    }
}