@isTest
private class CustomMetadataRecordsControllerTest {
    @isTest
    static void testGetMetadataRecords_Success() {
        Test.startTest();
        List<EBS_Instance__mdt> result = CustomMetadataRecordsController.getMetadataRecords();
        Test.stopTest();
        System.assertNotEquals(null, result, 'Expected non-null list from metadata controller');
    }
    
    @isTest
    static void testGetMetadataRecords_Exception() {
        Test.startTest();
        Boolean exceptionThrown = false;
        
        try {
            new CustomMetadataRecordsControllerWithError().getMetadataRecordsInternal();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            System.assertNotEquals(null, e.getMessage(), 'Exception message should not be null');
            System.assert(!String.isBlank(e.getMessage()), 'Exception message should not be blank');
        }
        
        Test.stopTest();
        System.assert(exceptionThrown, 'AuraHandledException was expected but not thrown');
    }


    // Subclass overrides the method to simulate failure
    private class CustomMetadataRecordsControllerWithError extends CustomMetadataRecordsController {
        public override List<EBS_Instance__mdt> doGetMetadataRecords() {
            throw new QueryException('Simulated exception');
        }
    }
}