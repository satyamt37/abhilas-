@isTest
private class GC_OCA_DealerSearchControllerTest {
    
    @testsetup
    static void testSetup(){
      //  Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        Id dealerRecordTypeId =  AdminUtility.getAccountRecordTypeId('Dealer_Account_Type');
        Account dealer = new Account(Name = 'Quinn Dealer', RecordTypeId = dealerRecordTypeId);
        dealer.source__c = 'UK';
        dealer.Account_Country__c = 'UK';
        dealer.Country__c = 'UK';
        dealer.Enabled_for_OCA__c = true;
        dealer.supplier_number__c = 'M610';
        dealer.Dealer_Code_del__c = 'M610';
        dealer.BillingStreet = '123 Main St';
        dealer.BillingCity = 'Houston';
        dealer.BillingState = 'TX';
        dealer.BillingPostalCode = '77001';
        dealer.Phone = '1234567890';
        dealer.Enrolled_in_Pilot_Program__c = true;
        insert dealer;
        
        // Additional dealer for SOSL search
        Account dealer2 = new Account(Name = 'Tester Dealer', RecordTypeId = dealerRecordTypeId);
        dealer2.source__c = 'US';
        dealer2.Account_Country__c = 'US';
        dealer2.Country__c = 'US';
        dealer2.Enabled_for_OCA__c = true;
        dealer2.supplier_number__c = 'M610';
        dealer2.Dealer_Code_del__c = 'M610';
        dealer2.BillingStreet = '456 Oak Ave';
        dealer2.BillingCity = 'Dallas';
        dealer2.BillingState = 'TX';
        dealer2.BillingPostalCode = '75001';
        dealer2.Phone = '9876543210';
        dealer2.Enrolled_in_Pilot_Program__c = false;
        insert dealer2;
        
        Account dealer1 = new Account(Name = 'Quinn Dealer', RecordTypeId = dealerRecordTypeId);
        dealer1.source__c = 'UK';
        dealer1.Account_Country__c = 'UK';
        dealer1.Country__c = 'UK';
        dealer1.Enabled_for_OCA__c = true;
        dealer1.supplier_number__c = 'M610';
        dealer1.Dealer_Code_del__c = 'M610';
        dealer1.BillingStreet = '123 Main St';
        dealer1.BillingCity = 'Houston';
        dealer1.BillingState = 'TX';
        dealer1.BillingPostalCode = '77001';
        dealer1.Phone = '1234567890';
        dealer1.Enrolled_in_Pilot_Program__c = true;
        insert dealer1;
        
      /*  User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US'
        );
        Database.insert(testUser); */
        
        insert new GP_Properties__c(
            Name = 'GC_OCA_DealerLocatorAPIToken',
            long_value__c = 'Basic bhdkdkuj'
        );  
        
        insert new GP_Properties__c(
           Name = 'GC_OCA_DL_URI',
            long_value__c = '/catDigital/dealerLocator/v4/masterCountries/search'
       	);
    }
    
    @IsTest
    static void testDealerSearchAlphaSpace() {
       // User testUser = [SELECT Id from User where LastName = 'McDealerTesty678OCATest'];
		Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@cat.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = 'dealertest_alpha'
        );
        
        System.runas(testUser){
            Test.startTest();
            
            Test.setFixedSearchResults(new List<Id>{
                [SELECT Id FROM Account WHERE Name = 'Tester Dealer' LIMIT 1].Id
                    });
            
            // Encrypt payload matching SIT method signature: searchDealer(String token)
            String payload = JSON.serialize(new Map<String, String>{'searchTerm' => 'Tester'});
            String token = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(payload)));
            String nameResponse = GC_OCA_DealerSearchController.searchDealer(token);
            
            Test.stopTest();
            
            System.assertNotEquals(null, nameResponse);
            
            OCA_DealerLocatorAPI.Response parsedResponse = 
                (OCA_DealerLocatorAPI.Response)JSON.deserialize(nameResponse, OCA_DealerLocatorAPI.Response.class);
            
            System.assertNotEquals(null, parsedResponse.dealers);
            System.assert(parsedResponse.dealers.size() > 0, 'Should have at least one dealer in response');
            
            // Verify the first dealer's data
            // OCA_DealerLocatorAPI.responseDealer firstDealer = parsedResponse.dealers[0];
            // System.assertEquals('Tester Dealer', firstDealer.dealerName);
        }
    }
    
    @IsTest
    static void testDealerSearchInUK() {
      /*  User testUser = [SELECT Id from User where LastName = 'McDealerTesty678OCATest'];
        testUser.Portal_Country__c = 'GB';
        update testUser; */
        Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
                User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@cat.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'GB',
            Portal_Locale__c = 'en_US',
            Country__c = 'GB',
            FederationIdentifier = 'dealertest_uk'
        );
        
        System.runas(testUser){
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE2));
            String payload = JSON.serialize(new Map<String, String>{'searchTerm' => 'SW1A 1AA'});
            String token = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(payload)));
            String ukResponse = GC_OCA_DealerSearchController.searchDealer(token);
            System.assertNotEquals(null, ukResponse);
            
            Test.stopTest();
        }
    }

    /**
     * Test searchDealer with empty API response (null guard).
     * Verifies the null guard returns an empty response instead of NullPointerException.
     */
    @IsTest
    static void testDealerSearchEmptyApiResponse() {
        Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@cat.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'AU',
            Portal_Locale__c = 'en_US',
            Country__c = 'AU',
            FederationIdentifier = 'dealertest_emptyapi'
        );

        System.runas(testUser){
            Test.startTest();
            // Empty JSON response — no locations key → getDealerData returns empty dealers
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp('{}'));
            String payload = JSON.serialize(new Map<String, String>{'searchTerm' => '85000'});
            String token = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(payload)));
            String emptyResponse = GC_OCA_DealerSearchController.searchDealer(token);
            Test.stopTest();

            System.assertNotEquals(null, emptyResponse, 'Should return a response, not throw an exception');
            OCA_DealerLocatorAPI.Response parsed = 
                (OCA_DealerLocatorAPI.Response)JSON.deserialize(emptyResponse, OCA_DealerLocatorAPI.Response.class);
            System.assert(parsed.dealers == null || parsed.dealers.isEmpty(),
                'Dealers should be empty for empty API response');
        }
    }

    /**
     * Test searchDealer v4 fallback — when API returns dealers that don't match Account records.
     * Verifies dealers are still returned using API data directly.
     */
    @IsTest
    static void testDealerSearchV4Fallback() {
        Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@cat.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'GB',
            Portal_Locale__c = 'en_US',
            Country__c = 'GB',
            FederationIdentifier = 'dealertest_v4fallback'
        );

        System.runas(testUser){
            Test.startTest();
            // SUCCESS_RESPONSE1 has GB dealers — the mock dealers have dealerCodes that
            // may not all match Account records, exercising the v4 fallback path
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(OCA_DealerLocatorAPIMockHttp.SUCCESS_RESPONSE1));
            String payload = JSON.serialize(new Map<String, String>{'searchTerm' => 'WS11 1TE'});
            String token = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(payload)));
            String response = GC_OCA_DealerSearchController.searchDealer(token);
            Test.stopTest();

            System.assertNotEquals(null, response);
            OCA_DealerLocatorAPI.Response parsed = 
                (OCA_DealerLocatorAPI.Response)JSON.deserialize(response, OCA_DealerLocatorAPI.Response.class);
            System.assertNotEquals(null, parsed.dealers, 'Should have dealers');
            System.assert(parsed.dealers.size() > 0, 'Should return dealers via fallback or Account match');
        }
    }

    /**
     * Test searchDealer with empty/null search term.
     */
    @IsTest
    static void testDealerSearchEmptyTerm() {
        Profile p = [SELECT Id FROM profile WHERE Name ='System Administrator' LIMIT 1];
        User testUser = new User(
            Username = System.now().millisecond() + 'dealerttest12345@test.com',
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@cat.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McDealerTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = 'dealertest_emptyterm'
        );

        System.runas(testUser){
            Test.startTest();
            String emptyPayload = JSON.serialize(new Map<String, String>{'searchTerm' => ''});
            String emptyToken = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(emptyPayload)));
            String emptyTermResponse = GC_OCA_DealerSearchController.searchDealer(emptyToken);
            String nullPayload = JSON.serialize(new Map<String, String>());
            String nullToken = MCF_EncryptionUtility.getsignedEncryption(EncodingUtil.base64Encode(Blob.valueOf(nullPayload)));
            String nullTermResponse = GC_OCA_DealerSearchController.searchDealer(nullToken);
            Test.stopTest();

            System.assertNotEquals(null, emptyTermResponse);
            System.assertNotEquals(null, nullTermResponse);
        }
    }
}