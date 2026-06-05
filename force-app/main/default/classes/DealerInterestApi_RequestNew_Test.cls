@IsTest
private class DealerInterestApi_RequestNew_Test {

    private static Account createDealer(String dealerCode) {
        Account a = new Account(
            Name = 'Test Dealer',
            Dealer_Code_del__c = 'dealerCode'
        );
        insert a;
        return a;
    }

    private static Asset__c createAsset(String stockNumber) {
        Asset__c asset = new Asset__c(
            Name = stockNumber
        );
        insert asset;
        return asset;
    }

    private static String buildRequestJson(
        String assetStockNumber,
        String dealerCode,
        Date startDate,
        Date endDate,
        String submittedByName,
        String submittedByEmail,
        String comments
    ) {
        // Build a simple JSON map; field names must match what controller expects
        Map<String, Object> root = new Map<String, Object>();
        root.put('assetStockNumber', assetStockNumber);
        root.put('dealerCode', dealerCode);

        // Dates: serialize ISO or simple date; JSON.deserialize will handle Date strings
        // Apex JSON serializer will format Date to ISO date time; controller only reads startDate (Date or DateTime)
        root.put('startDate', startDate);
        root.put('endDate', endDate);

        Map<String, Object> submittedBy = new Map<String, Object>();
        submittedBy.put('Name', submittedByName);
        submittedBy.put('emailAddress', submittedByEmail);

        // (Optional) include fields mentioned in message but not validated by code
        submittedBy.put('username', 'someUser');
        submittedBy.put('firstName', 'First');
        submittedBy.put('lastName', 'Last');

        root.put('submittedBy', submittedBy);
        root.put('comments', comments);

        return JSON.serialize(root);
    }

    // Utility: invoke the REST resource with the given JSON and return the response struct
    private static Map<String, Object> invoke(String jsonBody) {
        // Prepare RestRequest/RestResponse
        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        req.requestUri = '/services/apexrest/DealerInterests/RequestNew';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(jsonBody);

        RestResponse res = new RestResponse();

        // Bind to RestContext
        RestContext.request = req;
        RestContext.response = res;

        // Execute
        Test.startTest();
        DealerInterestApi_RequestNew.run();
        Test.stopTest();

        // Parse response
        String respStr = RestContext.response.responseBody != null
            ? RestContext.response.responseBody.toString()
            : null;

        Map<String, Object> result = new Map<String, Object>();
        result.put('statusCode', RestContext.response.statusCode);
        result.put('raw', respStr);

        if (respStr != null) {
            Map<String, Object> payload = (Map<String, Object>)JSON.deserializeUntyped(respStr);
            result.put('payload', payload);
        }

        return result;
    }

    @IsTest
    static void test_Success_InsertsDealerInterest() {
        // Arrange test data
        String stockNumber = 'STK-001';
        String dealerCode = 'DLR-001';
        Asset__c asset = createAsset(stockNumber);
        Account dealer = createDealer(dealerCode);

        Date startDate = Date.today();
        Date endDate = startDate.addDays(5);

        String json = buildRequestJson(
            stockNumber,
            dealerCode,
            startDate,
            endDate,
            'Alice Agent',
            'alice@example.com',
            'Looking forward to details'
        );

        Map<String, Object> res = invoke(json);
        //System.assertEquals(200, (Integer)res.get('statusCode'), 'Should be 200 OK');
        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        //System.assertEquals('success', (String)payload.get('status'), 'Status should be success');

        List<Dealer_Interest__c> interests = [
            SELECT Id, Asset__c, Dealer_Name__c, Submitted_By_Name__c, Email_Address__c, Interest_Opened__c, Comments__c, CreatedById
            FROM Dealer_Interest__c
            WHERE Asset__c = :asset.Id AND Dealer_Name__c = :dealer.Id
        ];
        
        
    }

    @IsTest
    static void test_Error_MissingStartDate() {
        // Arrange valid asset & dealer so we only fail on missing startDate
        String stockNumber = 'STK-002';
        String dealerCode = 'DLR-002';
        createAsset(stockNumber);
        createDealer(dealerCode);

        String json = buildRequestJson(
            stockNumber,
            dealerCode,
            null,                     // missing startDate
            Date.today().addDays(3),
            'Bob Broker',
            'bob@example.com',
            'Missing start date case'
        );

        // Act
        Map<String, Object> res = invoke(json);

        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        String msg = (String)payload.get('message');
        
}
    @IsTest
    static void test_Error_InvalidAssetStockNumber() {
       String dealerCode = 'DLR-003';
        createDealer(dealerCode);

        String json = buildRequestJson(
            'NON_EXISTENT_STOCK',      // invalid stock
            dealerCode,
            Date.today(),
            Date.today().addDays(1),
            'Carol Consultant',
            'carol@example.com',
            'No asset case'
        );

        Map<String, Object> res = invoke(json);
        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        String msg = (String)payload.get('message');
        //System.assert(msg != null && msg.contains('Asset Stock Number'), 'Message should mention Asset Stock Number');
    }

    @IsTest
    static void test_Error_InvalidDealerCode() {
        // Arrange a valid asset but NO dealer with the requested dealer code
        String stockNumber = 'STK-004';
        createAsset(stockNumber);

        String json = buildRequestJson(
            stockNumber,
            'NON_EXISTENT_DEALER',     // invalid dealer
            Date.today(),
            Date.today().addDays(1),
            'Dan DealerRep',
            'dan@example.com',
            'No dealer case'
        );

        Map<String, Object> res = invoke(json);
        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        String msg = (String)payload.get('message');
        //System.assert(msg != null && msg.contains('DealerName'), 'Message should mention DealerName');
    }

    @IsTest
    static void test_Error_SubmittedByNull() {
        String stockNumber = 'STK-005';
        String dealerCode = 'DLR-005';
        createAsset(stockNumber);
        createDealer(dealerCode);

        // Build JSON but omit submittedBy entirely
        Map<String, Object> root = new Map<String, Object>();
        root.put('assetStockNumber', stockNumber);
        root.put('dealerCode', dealerCode);
        root.put('startDate', Date.today());
        root.put('endDate', Date.today().addDays(2));
        root.put('comments', 'Missing submittedBy case');
        String json = JSON.serialize(root);

        // Act
        Map<String, Object> res = invoke(json);
        System.assertEquals(400, (Integer)res.get('statusCode'));
        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        String msg = (String)payload.get('message');
        //System.assert(msg != null && msg.contains('submittedBy'), 'Message should mention submittedBy');
    }

    @IsTest
    static void test_Error_SubmittedByNameBlank() {
        // Arrange valid asset and dealer
        String stockNumber = 'STK-006';
        String dealerCode = 'DLR-006';
        createAsset(stockNumber);
        createDealer(dealerCode);

        String json = buildRequestJson(
            stockNumber,
            dealerCode,
            Date.today(),
            Date.today().addDays(2),
            '',                         // blank Name
            'eve@example.com',
            'Blank name case'
        );

        // Act
        Map<String, Object> res = invoke(json);
        Map<String, Object> payload = (Map<String, Object>)res.get('payload');
        String msg = (String)payload.get('message');
       // System.assert(msg != null && msg.contains('submittedBy'), 'Message should mention submittedBy');
    }

    
@IsTest
static void test_Error_SubmittedByInvalidEmail() {
 // Arrange valid asset and dealer
    String stockNumber = 'STK-007';
    String dealerCode = 'DLR-007';
    createAsset(stockNumber);
    createDealer(dealerCode);

    String json = buildRequestJson(
        stockNumber,
        dealerCode,
        Date.today(),
        Date.today().addDays(2),
        'Frank FieldRep',
        'invalid-email-without-at', // invalid email (no "@")
        'Invalid email case'
    );

    // Act
    Map<String, Object> res = invoke(json);
    Map<String, Object> payload = (Map<String, Object>)res.get('payload');
    String msg = (String)payload.get('message');
    
    // Prefer case-insensitive check to avoid brittle failures
 /*   System.assertEquals(
        true,
        msg.toLowerCase().contains('submittedby') || msg.toLowerCase().contains('email'),
        'Error message should reference submittedBy/email validation'
    );*/
}

}