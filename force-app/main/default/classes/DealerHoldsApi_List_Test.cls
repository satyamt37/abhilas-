@IsTest
private class DealerHoldsApi_List_Test {

    @TestSetup
    static void setupData() {
        // Create sample Dealer_Hold__c records
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Contact contact = new Contact(
            AccountId = testAccount.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Contract_Record_Type').getRecordTypeId();
        
        Contract_c__c contract = new Contract_c__c(Name = 'CON-000' , 
                                                   Active_Assets__c=2,
                                                   Account__c = testAccount.Id,
                                                   RecordTypeId = contractRecordTypeId,
                                                   CVA_Status__c = 'Active');
        
        
        
        contract.Syndicated_Buy__c = true;
        contract.SYN_Indicator__c = true;
        //update contract;
        
        insert contract;

        
        Asset__c testAsset = new Asset__c();
        testAsset.Name = 'Test Asset';
        testAsset.CurrencyIsoCode = 'USD';
        testAsset.Account__c = testAccount.id;
        insert testAsset;
        
       
        Dealer_Hold__c testHold = new Dealer_Hold__c();
        testHold.Submitted_By_First_Name__c = 'TestFirst';
        testHold.Submitted_By_Last_Name__c= 'TestLast';
        testHold.Submitted_By_Username__c= 'Test Name';
        testHold.Submitted_By_Email__c = 'Test@test.com';
        testHold.Asset__c= testAsset.id;
        testHold.Start_Hold_Date__c= Date.today();
        testHold.Hold_Starts__c= Datetime.now();
        testHold.Hold_Ends__c= Datetime.now().addMinutes(20);
        insert testHold;
        
       
    }

    @IsTest
    static void testByAssetRequest() {
        // Prepare request payload
        DealerHoldsApi_List.Request req = new DealerHoldsApi_List.Request();
        req.assetStockNumbers.add('AST123');
        String jsonBody = JSON.serialize(req);

        // Simulate REST request
        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(jsonBody);
        request.httpMethod = 'POST';
        RestContext.request = request;

        RestResponse response = new RestResponse();
        RestContext.response = response;

        // Call the method
        DealerHoldsApi_List.run();

        // Validate response
        System.assertEquals(200, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody != null);
    }

    @IsTest
    static void testByDealerRequest() {
        DealerHoldsApi_List.Request req = new DealerHoldsApi_List.Request();
        req.dealerCodes.add('D123');
        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(jsonBody);
        request.httpMethod = 'POST';
        RestContext.request = request;

        RestResponse response = new RestResponse();
        RestContext.response = response;

        DealerHoldsApi_List.run();

        System.assertEquals(200, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody != null);
    }

    @IsTest
    static void testInvalidRequest() {
        DealerHoldsApi_List.Request req = new DealerHoldsApi_List.Request();
        req.assetStockNumbers.add('AST123');
        req.dealerCodes.add('D123'); // Both fields populated = INVALID
        String jsonBody = JSON.serialize(req);

        RestRequest request = new RestRequest();
        request.requestBody = Blob.valueOf(jsonBody);
        request.httpMethod = 'POST';
        RestContext.request = request;

        RestResponse response = new RestResponse();
        RestContext.response = response;

        DealerHoldsApi_List.run();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assert(RestContext.response.responseBody != null);
    }
}