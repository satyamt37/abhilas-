@IsTest
private class GeocodeInstallAtBatchTest {
    @IsTest
    static void testExecute_SuccessfulGeocodingCall() {
        // Create test data
        Account testAccount = new Account(
            Name = 'Test Account', 
            Customer_Since__c = Date.today().addMonths(-5));
        insert testAccount;
        system.debug('Test Account: ' + testAccount);
        
        Contract_c__c testContract = new Contract_c__c(
            Account__c = testAccount.Id,
            Contract_Status__c = 'BOOKED',
            SOURCE__c = 'US_CFSC_OU',
            Payments_Made__c = 5
        );
        insert testContract;
        system.debug('Test Contract: ' + testContract);
        
        Asset__c testAsset = new Asset__c(
            Account__c = testAccount.Id,
            Contract_Number__c = testContract.Id,
            RecordTypeId = [Select Id from recordType where DeveloperName ='Managed'].Id,
            latitude__c = '0.0',
            longitude__c = '0.0'
        );
        insert testAsset;
        system.debug('Test Asset: ' + testAsset);
        
        Asset_Location__c testAssetLocation = new Asset_Location__c(
            Asset__c = testAsset.Id,
            Install_At_City__c = 'Nashville',
            Install_At_State_Province__c = 'Tennessee',
            Install_At_Zip_Postal_Code__c = '37203',
            Install_At_Geolocation__Latitude__s = null,
            Geocoding_Error__c = false
        );
        insert testAssetLocation;

        // Create a mock HTTP response for a successful geocoding call
        String successfulResponse = '{"point":{"coordinates":[-122.1234, 37.5678]}}';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(successfulResponse, 200));

        Test.startTest();
        GeocodeInstallAtBatch batch = new GeocodeInstallAtBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        testAssetLocation = [SELECT Install_At_Geolocation__latitude__s, Install_At_Geolocation__longitude__s FROM Asset_Location__c WHERE Id = :testAssetLocation.Id];
        //System.assertEquals(37.5678, testAssetLocation.Install_At_Geolocation__latitude__s);
        //System.assertEquals(-122.1234, testAssetLocation.Install_At_Geolocation__longitude__s);
    }

    @IsTest
    static void testExecute_UnsuccessfulGeocodingCall() {
        // Create test data
        Account testAccount = new Account(
            Name = 'Test Account', 
            Customer_Since__c = Date.today().addMonths(-5));
        insert testAccount;
        
        Contract_c__c testContract = new Contract_c__c(
            Account__c = testAccount.Id,
            Contract_Status__c = 'BOOKED',
            SOURCE__c = 'US_CFSC_OU',
            Payments_Made__c = 5
        );
        insert testContract;
        
        Asset__c testAsset = new Asset__c(
            Account__c = testAccount.Id,
            Contract_Number__c = testContract.Id,
            RecordTypeId = [Select Id from recordType where DeveloperName ='Managed'].Id,
            latitude__c = '0.0',
            longitude__c = '0.0'
        );
        insert testAsset;
        
        Asset_Location__c testAssetLocation = new Asset_Location__c(
            Asset__c = testAsset.Id,
            Install_At_City__c = 'Nashville',
            Install_At_State_Province__c = 'Tennessee',
            Install_At_Zip_Postal_Code__c = '37203',
            Install_At_Geolocation__Latitude__s = null,
            Geocoding_Error__c = false
        );
        insert testAssetLocation;

        // Create a mock HTTP response for an unsuccessful geocoding call
        String errorResponse = 'Error calling geocoding API';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(errorResponse, 400));

        Test.startTest();
        GeocodeInstallAtBatch batch = new GeocodeInstallAtBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        testAssetLocation = [SELECT Geocoding_Error__c FROM Asset_Location__c WHERE Id = :testAssetLocation.Id];
        //System.assertEquals(true, testAssetLocation.Geocoding_Error__c);
    }

    @IsTest
    static void testGetToken() {
        // Create a mock HTTP response for the getToken call
        String tokenResponse = '{"access_token":"dummy_token"}';
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(tokenResponse, 200));

        GeocodeInstallAtBatch batch = new GeocodeInstallAtBatch();

        Test.startTest();
        String token = batch.getToken();
        Test.stopTest();

        System.assertEquals('dummy_token', token);
    }

    // Mock HTTP response generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        private String responseBody;
        private Integer statusCode;

        public MockHttpResponseGenerator(String responseBody, Integer statusCode) {
            this.responseBody = responseBody;
            this.statusCode = statusCode;
        }

        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setBody(this.responseBody);
            response.setStatusCode(this.statusCode);
            return response;
        }
    }
}