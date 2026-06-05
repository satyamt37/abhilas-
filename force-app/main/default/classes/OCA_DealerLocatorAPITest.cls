/**
 * Test class for OCA_DealerLocatorAPI
 * Covers v4 API response parsing, country filtering, distance sorting, and dealer data retrieval.
 */
@isTest
private class OCA_DealerLocatorAPITest {

    @testSetup
    static void testSetup() {
        insert new GP_Properties__c(
            Name = 'GC_OCA_DealerLocatorAPIToken',
            long_value__c = 'Basic testtoken123'
        );
        insert new GP_Properties__c(
            Name = 'GC_OCA_DL_URI',
            long_value__c = '/catDigital/dealerLocator/v4/masterCountries/search'
        );
    }

    /**
     * Helper: create a test user with specified Portal_Country__c
     */
    private static User createTestUser(String portalCountry) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        return new User(
            Username = System.now().millisecond() + 'dltest' + portalCountry + '@test.com',
            ProfileId = p.Id,
            Alias = 'dltest',
            Email = 'dltest@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'DealerLocAPITest',
            CommunityNickname = 'dltest' + portalCountry + System.now().millisecond(),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = portalCountry,
            Portal_Locale__c = 'en_US',
            Country__c = portalCountry
        );
    }

    /**
     * Test getDealerData with v4 mock response (GB country).
     * Verifies parsing, country filtering, distance sorting, and dealer list population.
     */
    @isTest
    static void testGetDealerData_V4_GB() {
        User testUser = createTestUser('GB');

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp());

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('WS11 1TE');

            Test.stopTest();

            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assertNotEquals(null, resp.dealers, 'Dealers list should not be null');
            System.assert(resp.dealers.size() > 0, 'Should return at least one dealer');
            System.assertEquals('SUCCESS', resp.message, 'Response message should be SUCCESS');

            // Verify first dealer is the closest (distance sorted)
            OCA_DealerLocatorAPI.responseDealer firstDealer = resp.dealers[0];
            System.assertNotEquals(null, firstDealer.dealerName, 'Dealer name should be populated');
            System.assertEquals('GB', firstDealer.countryCode, 'Country code should be GB');
            System.assertNotEquals(null, firstDealer.siteAddress, 'Address should be populated');
            System.assertNotEquals(null, firstDealer.siteCity, 'City should be populated');
            System.assertNotEquals(null, firstDealer.sitePostal, 'Postal should be populated');

            // Verify distance sorting — first dealer should have smallest distance
            // Distance format includes unit suffix (e.g. "1.1 km"), extract numeric part
            if (resp.dealers.size() > 1) {
                Decimal dist1 = Decimal.valueOf(resp.dealers[0].distance.split(' ')[0]);
                Decimal dist2 = Decimal.valueOf(resp.dealers[1].distance.split(' ')[0]);
                System.assert(dist1 <= dist2, 'Dealers should be sorted by distance ascending');
            }
        }
    }

    /**
     * Test getDealerData where no dealers match the user's country.
     * Should result in an exception caught internally (empty dealerMap).
     */
    @isTest
    static void testGetDealerData_NoMatchingCountry() {
        User testUser = createTestUser('AU');

        // Mock returns GB dealers — AU user should get no matches
        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp());

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('2000');

            Test.stopTest();

            // The country filter excludes all GB dealers for an AU user,
            // dealerMap will be empty and code returns early with message
            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assert(resp.dealers == null || resp.dealers.size() == 0,
                'Dealers should be empty when no country match');
            System.assertEquals('No dealers found for the given postal code and country.', resp.message,
                'Should return descriptive message when no dealers match country');
        }
    }

    /**
     * Test getDealerData with null/empty API response.
     */
    @isTest
    static void testGetDealerData_EmptyResponse() {
        User testUser = createTestUser('GB');

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp('{}'));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('WS11 1TE');

            Test.stopTest();

            System.assertNotEquals(null, resp, 'Response should not be null');
            // Empty JSON with no "locations" key — parseV4Response returns empty list
            System.assert(resp.dealers == null || resp.dealers.size() == 0,
                'Dealers should be empty for empty API response');
        }
    }

    /**
     * Test getDealerData with a response that has locations but empty array.
     */
    @isTest
    static void testGetDealerData_EmptyLocations() {
        User testUser = createTestUser('GB');

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp('{"locations":[]}'));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('WS11 1TE');

            Test.stopTest();

            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assert(resp.dealers == null || resp.dealers.size() == 0,
                'Dealers should be empty for empty locations array');
        }
    }

    /**
     * Test getDealerData with a single-dealer v4 response to verify all fields map correctly.
     */
    @isTest
    static void testGetDealerData_SingleDealer_FieldMapping() {
        User testUser = createTestUser('US');

        // 5 US dealers to satisfy numOfDealer default (first dealer has fields we verify)
        String singleDealerResponse = '{"locations":['
            + '{"dealerLocationId":99999,"territoryName":"TEST DEALER","dealerCode":"TD01","parentDealerCode":"PTD01","locationDealerCode":"TD01","distance":5.75,"phone":"555-123-4567","address":{"countryCode":"US","streetAddress1":"100 Test Blvd","city":"Testville","state":"TX","postalCode":"75001","country":"United States"}},'
            + '{"dealerLocationId":99998,"territoryName":"FILLER 2","dealerCode":"FD02","parentDealerCode":"PF02","locationDealerCode":"FD02","distance":10.0,"phone":"555-0002","address":{"countryCode":"US","streetAddress1":"2 St","city":"C2","state":"TX","postalCode":"75002"}},'
            + '{"dealerLocationId":99997,"territoryName":"FILLER 3","dealerCode":"FD03","parentDealerCode":"PF03","locationDealerCode":"FD03","distance":15.0,"phone":"555-0003","address":{"countryCode":"US","streetAddress1":"3 St","city":"C3","state":"TX","postalCode":"75003"}},'
            + '{"dealerLocationId":99996,"territoryName":"FILLER 4","dealerCode":"FD04","parentDealerCode":"PF04","locationDealerCode":"FD04","distance":20.0,"phone":"555-0004","address":{"countryCode":"US","streetAddress1":"4 St","city":"C4","state":"TX","postalCode":"75004"}},'
            + '{"dealerLocationId":99995,"territoryName":"FILLER 5","dealerCode":"FD05","parentDealerCode":"PF05","locationDealerCode":"FD05","distance":25.0,"phone":"555-0005","address":{"countryCode":"US","streetAddress1":"5 St","city":"C5","state":"TX","postalCode":"75005"}}'
            + ']}';

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(singleDealerResponse));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('75001');

            Test.stopTest();

            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assertEquals('SUCCESS', resp.message);
            System.assert(resp.dealers.size() >= 1, 'Should have at least 1 dealer');

            OCA_DealerLocatorAPI.responseDealer d = resp.dealers[0];
            System.assertEquals('TEST DEALER', d.dealerName, 'Dealer name should map from territoryName');
            System.assertEquals('US', d.countryCode, 'Country code should map from address.countryCode');
            System.assertEquals('100 Test Blvd', d.siteAddress, 'Address should map from streetAddress1');
            System.assertEquals('Testville', d.siteCity, 'City should map from address.city');
            System.assertEquals('TX', d.siteState, 'State should map from address.state');
            System.assertEquals('75001', d.sitePostal, 'Postal should map from address.postalCode');
            System.assertEquals('TD01', d.dealerCode, 'Dealer code should map from locationDealerCode');
            System.assertEquals('PTD01', d.parentDealerCode, 'Parent dealer code should map from territoryDealerCode fallback');
            System.assert(d.distance.startsWith('5.8'), 'Distance should be formatted with scale 1: ' + d.distance);
            System.assertEquals('555-123-4567', d.phone, 'Phone should map from location phone fallback');
            System.assertEquals('99999', d.id, 'Id should map from dealerLocationId');
        }
    }

    /**
     * Test getDealerData with multiple dealers in different countries — verify only matching country returned.
     */
    @isTest
    static void testGetDealerData_MixedCountries() {
        User testUser = createTestUser('US');

        // 5 US dealers + 1 GB dealer to test country filtering; GB should be excluded
        String mixedResponse = '{"locations":['
            + '{"dealerLocationId":1,"territoryName":"US Dealer","dealerCode":"US01","parentDealerCode":"PUS01","locationDealerCode":"US01","distance":2.5,"phone":"111","address":{"countryCode":"US","streetAddress1":"1 US St","city":"Dallas","state":"TX","postalCode":"75001"}},'
            + '{"dealerLocationId":2,"territoryName":"GB Dealer","dealerCode":"GB01","parentDealerCode":"PGB01","locationDealerCode":"GB01","distance":1.0,"phone":"222","address":{"countryCode":"GB","streetAddress1":"1 UK Rd","city":"London","state":"England","postalCode":"SW1A"}},'
            + '{"dealerLocationId":3,"territoryName":"US Dealer 2","dealerCode":"US02","parentDealerCode":"PUS02","locationDealerCode":"US02","distance":8.3,"phone":"333","address":{"countryCode":"US","streetAddress1":"2 US Ave","city":"Houston","state":"TX","postalCode":"77001"}},'
            + '{"dealerLocationId":4,"territoryName":"US Dealer 3","dealerCode":"US03","parentDealerCode":"PUS03","locationDealerCode":"US03","distance":12.0,"phone":"444","address":{"countryCode":"US","streetAddress1":"3 US Blvd","city":"Austin","state":"TX","postalCode":"78001"}},'
            + '{"dealerLocationId":5,"territoryName":"US Dealer 4","dealerCode":"US04","parentDealerCode":"PUS04","locationDealerCode":"US04","distance":18.0,"phone":"555","address":{"countryCode":"US","streetAddress1":"4 US Rd","city":"SA","state":"TX","postalCode":"78201"}},'
            + '{"dealerLocationId":6,"territoryName":"US Dealer 5","dealerCode":"US05","parentDealerCode":"PUS05","locationDealerCode":"US05","distance":25.0,"phone":"666","address":{"countryCode":"US","streetAddress1":"5 US Ln","city":"ElPaso","state":"TX","postalCode":"79901"}}'
            + ']}';

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(mixedResponse));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('75001');

            Test.stopTest();

            System.assertNotEquals(null, resp);
            System.assertEquals('SUCCESS', resp.message);
            // Only US dealers should be in the result (GB dealer filtered out)
            System.assert(resp.dealers.size() >= 2, 'Should have at least 2 US dealers, got: ' + resp.dealers.size());
            for (OCA_DealerLocatorAPI.responseDealer d : resp.dealers) {
                System.assertEquals('US', d.countryCode, 'All returned dealers should be US');
            }
            // Verify distance ordering — distance format includes unit suffix (e.g. "2.5 km")
            Decimal dist1 = Decimal.valueOf(resp.dealers[0].distance.split(' ')[0]);
            Decimal dist2 = Decimal.valueOf(resp.dealers[1].distance.split(' ')[0]);
            System.assert(dist1 <= dist2, 'Dealers should be sorted by distance ascending');
        }
    }

    /**
     * Test getDealerData with zipcode containing spaces (whitespace stripping).
     */
    @isTest
    static void testGetDealerData_ZipcodeWithSpaces() {
        User testUser = createTestUser('GB');

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp());

            // Zipcode with spaces — should be cleaned by getDealerLocator
            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('WS11  1TE');

            Test.stopTest();

            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assert(resp.dealers.size() > 0, 'Should return dealers even with spaced zipcode');
        }
    }

    /**
     * Test that wrapper classes can be instantiated and fields set.
     */
    @isTest
    static void testWrapperClasses() {
        // responseDealer
        OCA_DealerLocatorAPI.responseDealer rd = new OCA_DealerLocatorAPI.responseDealer();
        rd.dealerName = 'Test';
        rd.parentDealerCode = 'P001';
        rd.dealerCode = 'D001';
        rd.countryCode = 'US';
        rd.siteAddress = '123 St';
        rd.siteCity = 'City';
        rd.siteState = 'ST';
        rd.sitePostal = '12345';
        rd.phone = '555-0000';
        rd.distance = '10.5';
        rd.unit = 'km';
        rd.id = 'abc123';
        rd.enrolledPilot = true;
        System.assertEquals('Test', rd.dealerName);
        System.assertEquals(true, rd.enrolledPilot);

        // Response
        OCA_DealerLocatorAPI.Response resp = new OCA_DealerLocatorAPI.Response();
        resp.dealers = new List<OCA_DealerLocatorAPI.responseDealer>{ rd };
        resp.message = 'SUCCESS';
        System.assertEquals(1, resp.dealers.size());

        // dealerInformationWrapper
        OCA_DealerLocatorAPI.dealerInformationWrapper diw = new OCA_DealerLocatorAPI.dealerInformationWrapper();
        diw.distance = '5.0';
        diw.dealerName = 'Wrap Test';
        diw.dealerCode = 'W001';
        diw.parentDealerCode = 'PW001';
        diw.countryCode = 'GB';
        diw.siteAddress = '456 Rd';
        diw.siteCity = 'Town';
        diw.siteState = 'England';
        diw.sitePostal = 'AB1 2CD';
        diw.locationPhone = '020-1234';
        diw.dealerLocationId = '12345';
        diw.stores = new List<OCA_DealerLocatorAPI.storeWrapper>();
        System.assertEquals('Wrap Test', diw.dealerName);

        // storeWrapper + phoneNumberWrapper
        OCA_DealerLocatorAPI.phoneNumberWrapper pnw = new OCA_DealerLocatorAPI.phoneNumberWrapper();
        pnw.phoneNumber = '555-9999';
        pnw.phoneNumberType = 'Main';
        pnw.phoneNumberTypeId = 2;
        System.assertEquals(2, pnw.phoneNumberTypeId);

        OCA_DealerLocatorAPI.storeWrapper sw = new OCA_DealerLocatorAPI.storeWrapper();
        sw.phoneNumbers = new List<OCA_DealerLocatorAPI.phoneNumberWrapper>{ pnw };
        System.assertEquals(1, sw.phoneNumbers.size());
    }

    /**
     * Test getDealerData with dealer that has store phone numbers (phoneNumberTypeId = 2).
     */
    @isTest
    static void testGetDealerData_WithStorePhoneNumbers() {
        User testUser = createTestUser('US');

        // 5 US dealers — first one tests phone fallback to locationPhone (stores not parsed in v4)
        String responseWithPhone = '{"locations":['
            + '{"dealerLocationId":555,"territoryName":"PHONE TEST DEALER","dealerCode":"PH01","parentDealerCode":"PPH01","locationDealerCode":"PH01","distance":3.14,"phone":"800-555-1234","address":{"countryCode":"US","streetAddress1":"789 Phone Ave","city":"Phoneville","state":"CA","postalCode":"90001"}},'
            + '{"dealerLocationId":554,"territoryName":"FILLER 2","dealerCode":"FL02","parentDealerCode":"PFL02","locationDealerCode":"FL02","distance":10.0,"phone":"555-0002","address":{"countryCode":"US","streetAddress1":"2 St","city":"C2","state":"CA","postalCode":"90002"}},'
            + '{"dealerLocationId":553,"territoryName":"FILLER 3","dealerCode":"FL03","parentDealerCode":"PFL03","locationDealerCode":"FL03","distance":15.0,"phone":"555-0003","address":{"countryCode":"US","streetAddress1":"3 St","city":"C3","state":"CA","postalCode":"90003"}},'
            + '{"dealerLocationId":552,"territoryName":"FILLER 4","dealerCode":"FL04","parentDealerCode":"PFL04","locationDealerCode":"FL04","distance":20.0,"phone":"555-0004","address":{"countryCode":"US","streetAddress1":"4 St","city":"C4","state":"CA","postalCode":"90004"}},'
            + '{"dealerLocationId":551,"territoryName":"FILLER 5","dealerCode":"FL05","parentDealerCode":"PFL05","locationDealerCode":"FL05","distance":25.0,"phone":"555-0005","address":{"countryCode":"US","streetAddress1":"5 St","city":"C5","state":"CA","postalCode":"90005"}}'
            + ']}';

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(responseWithPhone));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('90001');

            Test.stopTest();

            System.assert(resp.dealers.size() >= 1, 'Should have at least 1 dealer');
            // Phone falls back to locationPhone since stores is null in v4 parsing
            System.assertEquals('800-555-1234', resp.dealers[0].phone);
        }
    }

    /**
     * Test that v4 response with dealerName field takes priority over territoryName.
     */
    @isTest
    static void testGetDealerData_DealerNamePriority() {
        User testUser = createTestUser('US');

        // 5 US dealers — first one has dealerName to test priority over territoryName
        String responseWithDealerName = '{"locations":['
            + '{"dealerLocationId":777,"dealerName":"ACTUAL DEALER NAME","territoryName":"TERRITORY NAME","dealerCode":"DN01","parentDealerCode":"PDN01","locationDealerCode":"DN01","distance":1.0,"phone":"555-0001","address":{"countryCode":"US","streetAddress1":"1 St","city":"C","state":"S","postalCode":"10001"}},'
            + '{"dealerLocationId":776,"territoryName":"FILLER 2","dealerCode":"FN02","parentDealerCode":"PFN02","locationDealerCode":"FN02","distance":5.0,"phone":"555-0002","address":{"countryCode":"US","streetAddress1":"2 St","city":"C2","state":"S2","postalCode":"10002"}},'
            + '{"dealerLocationId":775,"territoryName":"FILLER 3","dealerCode":"FN03","parentDealerCode":"PFN03","locationDealerCode":"FN03","distance":10.0,"phone":"555-0003","address":{"countryCode":"US","streetAddress1":"3 St","city":"C3","state":"S3","postalCode":"10003"}},'
            + '{"dealerLocationId":774,"territoryName":"FILLER 4","dealerCode":"FN04","parentDealerCode":"PFN04","locationDealerCode":"FN04","distance":15.0,"phone":"555-0004","address":{"countryCode":"US","streetAddress1":"4 St","city":"C4","state":"S4","postalCode":"10004"}},'
            + '{"dealerLocationId":773,"territoryName":"FILLER 5","dealerCode":"FN05","parentDealerCode":"PFN05","locationDealerCode":"FN05","distance":20.0,"phone":"555-0005","address":{"countryCode":"US","streetAddress1":"5 St","city":"C5","state":"S5","postalCode":"10005"}}'
            + ']}';

        System.runAs(testUser) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new OCA_DealerLocatorAPIMockHttp(responseWithDealerName));

            OCA_DealerLocatorAPI.Response resp = OCA_DealerLocatorAPI.getDealerData('10001');

            Test.stopTest();

            System.assert(resp.dealers.size() >= 1, 'Should have at least 1 dealer');
            System.assertEquals('ACTUAL DEALER NAME', resp.dealers[0].dealerName,
                'dealerName should take priority over territoryName');
        }
    }
}