@isTest
public class GC_POS_Reports_Details_Test {  
    @testSetup
    static void setup() {
        // test data
        Account testAccount = new Account (
            Name = 'Test Individual Account',
            AccountNumber = '9876543210',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'MX',
            Account_Country__c = 'MX',
            SIC_Code__c = 'IBU'
        );
        insert testAccount;
        
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = testAccount.ID,
            Email = 'card_test@cat.com'      	
        );
        insert testContact;
        
        // User Profile
        String testuser = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User usercheck = new User(
            ContactId = testContact.Id,
            Username = testuser,
            Email = 'bob@example.com',
            FederationIdentifier = testuser,
            FirstName = 'bob',
            LastName = 'dealer',
            Alias = 'TestAlia',
            CommunityNickname = testuser,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_MX',
            LanguageLocaleKey = 'es_MX',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_MX',
            FPD_Division__c='Support',
            FPD_Office__c='Support'
            
        );
        insert usercheck;
        
        // Dealer Location
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name = 'DC123',
            Address_Line_1__c = 'Test Line 1',
            Address_Line_2__c = 'Test Line 2',
            City__c = 'Test City 1',
            State__c = 'Test State 1',
            Postal_Code__c = '45678',
            Country__c = 'MX',
            Dealer_Code__c = 'DC123',
            Dealer_Location_Name__c = 'DLC123',
            API_User_Credentials__c = 'xxxxx-yyyy-111',
            Association_Id__c = '12345'
        );
        insert location1;
        
        // POS Access
        POS_Dealer_Locations__c posDealerLoc = new POS_Dealer_Locations__c(
            Contact__c = testContact.Id,
            Dealer_Location__c = location1.Id
        );
        insert posDealerLoc;
        
        // Country
        TA_Country__c testCountry = createCountry('MX', 'MX', 'es_MX', 1.5);
        insert testCountry;
        
        // Property Setting
        list<GP_Properties__c> propLst = new list<GP_Properties__c>();
        GP_Properties__c propertySetting = new GP_Properties__c();
        propertySetting.Name = 'GC_CA_POS_Daily_Fee_Summary';
        propertySetting.long_value__c = '/endpoint'; //actual endpoint doesn't matter since callouts can't happen in a test
        propertySetting.value__c = 'FPDWPP';
        propLst.add(propertySetting);
        
        GP_Properties__c propertySetting1 = new GP_Properties__c();
        propertySetting1.Name = 'GC_CA_POS_Monthly_Fee_Summary';
        propertySetting1.long_value__c = '/endpoint'; //actual endpoint doesn't matter since callouts can't happen in a test
        propertySetting1.value__c = 'FPDWPP';
        propLst.add(propertySetting1);
        insert propLst;
    }
    
    @isTest
    static void testGetReportsData() {
        String jsonResponse = '{"transactionId": "12345", "monthlyFeeSummary": [{"assocID": "assoc123", "processingDate": "2024-01-01", "feeItemName": "Monthly Fee", "incomeAmount": "100.00"}], "dailyFundingSummary": [{"achPostingDate": "2024-01-02", "assocID": "assoc123", "NetDesposit": "500.00"}], "status": {"statusCode": "200", "message": "Success", "severity": "info"}}';
        User testUser = [SELECT Id FROM User WHERE (Alias = 'TestAlia' AND Email = 'bob@example.com') LIMIT 1];
        List<POS_Dealer_Locations__c> dealerInfo = [SELECT id,Name, Dealer_Code__c,Dealer_Location_Code__c FROM POS_Dealer_Locations__c WHERE Dealer_Location_Code__c ='DC123' LIMIT 1];
        System.debug('dealerInfo'+dealerInfo);
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = testUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse,200));
        System.runAs(testUser) {
            try{
                GC_POS_Reports_Details.ReportsDetails reportsDetails = GC_POS_Reports_Details.getReportsData();
                System.assertNotEquals(null, reportsDetails, 'ReportsDetails should not be null');
            }
            Catch(Exception e){
                system.debug(e);
            }
        }
        Test.stopTest();
    }
    
    @isTest
    static void testNoDealerLocations() {
        Dealer_Location__c testDealer = [SELECT Id, Association_Id__c FROM Dealer_Location__c LIMIT 1];
        testDealer.Association_Id__c = null;
        update testDealer;
        
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        Test.startTest();
        
        System.runAs(testUser) {
            try{
                GC_POS_Reports_Details.ReportsDetails reportsDetails = GC_POS_Reports_Details.getReportsData();
            }
            Catch(Exception e){
                system.debug(e);
            }
        }
        Test.stopTest();
    } 
    
    @isTest
    static void testAPIIntegration() {
        String jsonResponse = '{"transactionId": "12345", "monthlyFeeSummary": [{"assocID": "assoc123", "processingDate": "2024-01-01", "feeItemName": "Monthly Fee", "incomeAmount": "100.00"}], "dailyFundingSummary": [{"achPostingDate": "2024-01-02", "assocID": "assoc123", "NetDesposit": "500.00"}], "status": {"statusCode": "200", "message": "Success", "severity": "info"}}';
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = testUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse,200));
        System.runAs(testUser) {
            
            try{
                GC_POS_Reports_Details.ReportsDetails rdResponse = GC_POS_Reports_Details.getReportsData();
                
                // Assertions to validate expected outcomes
                System.assertNotEquals(null, rdResponse, 'RDResponse should not be null');
            }
            Catch(Exception e){
                system.debug(e);
            }
            
            Test.stopTest();
        }
    }
    @isTest
    static void testDailyFundingErrorHandling() {
        // Create a mock response with a non-empty status message
        String jsonResponse = '{"transactionId": "12345", "monthlyFeeSummary": [{"assocID": "assoc123", "processingDate": "2024-01-01", "feeItemName": "Monthly Fee", "incomeAmount": "100.00"}], "dailyFundingSummary": [], "status": {"statusCode": "500", "message": "Daily funding error occurred", "severity": "error"}}';
        
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = testUser.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse, 200));
        System.runAs(testUser) {
            try {
                GC_POS_Reports_Details.ReportsDetails rdResponse = GC_POS_Reports_Details.getReportsData();
                
                // Assert that the daily funding call error is set to true
                System.assert(rdResponse.dailyFundingCallError, 'dailyFundingCallError should be true');          
            } catch (Exception e) {
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    
    //61674 -  Test methods for Fiserv GetFiservAccountSummaries functionality
    static void setupTestDataForAU(){
        // test data
        Account testAccount = [SELECT Id, Source__c, Account_Country__c FROM Account WHERE AccountNumber = '9876543210'];
        testAccount.Source__c = 'AU';
        testAccount.Account_Country__c = 'AU';
        update testAccount;

        Contact testContact = [SELECT Id FROM Contact WHERE AccountId =: testAccount.Id];
        
        // Then handle setup objects (User) in a separate transaction using System.runAs
        User adminUser = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = true LIMIT 1];
        System.runAs(adminUser) {
            // User
            User testuser = [SELECT Id, LocaleSidKey, LanguageLocaleKey, TimeZoneSidKey, Portal_Country__c, Portal_Locale__c FROM User WHERE ContactId =: testContact.Id LIMIT 1];
            testuser.LocaleSidKey = 'en_AU';
            testuser.LanguageLocaleKey = 'en_AU';
            testuser.Portal_Locale__c = 'en_AU';
            testuser.TimeZoneSidKey = 'Australia/Sydney';
            testuser.Portal_Country__c = 'AU';
            update testuser;

            PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
            PermissionSetAssignment psa = new PermissionSetAssignment();
            psa.AssigneeId = testUser.Id;
            psa.PermissionSetId = ps.Id;
            insert psa;
        }
        
        // Dealer Location
        Dealer_Location__c location1 = [SELECT Id, Country__c FROM Dealer_Location__c WHERE Name = 'DC123'];
        location1.Merchant_ID__c = '016020';
        location1.Country__c = 'AU';
        update location1;
        
        // POS Access
        POS_Dealer_Locations__c posDealerLoc = [SELECT Id, Dealer_Location__c FROM POS_Dealer_Locations__c WHERE Contact__c =: testContact.Id];
        posDealerLoc.Dealer_Location__c = location1.Id;
        update posDealerLoc;
        
        // AU Country
        TA_Country__c testAUCountry = createCountry('AU', 'AU', 'en_AU', 1.5);
        testAUCountry.GP_Currency_Code__c = 'AUD';
        insert testAUCountry;

        // Property Setting
        list<GP_Properties__c> propLst = new list<GP_Properties__c>();
        GP_Properties__c propertySetting = new GP_Properties__c();
        propertySetting.Name = 'GC_CA_POS_Reports_DWH_Fiserv_Prod';
        propertySetting.value__c = 'FPDWP';
        propLst.add(propertySetting);
        
        GP_Properties__c propertySetting1 = new GP_Properties__c();
        propertySetting1.Name = 'GC_CA_POS_Reports_DWH_Fiserv_Non_Prod';
        propertySetting1.value__c = 'FPDWD';
        propLst.add(propertySetting1);
        insert propLst;
    }
    
    @isTest
    static void testGetFiservAccountSummaries_Success() {
        // Setup test data for AU
        setupTestDataForAU();
        
        // Create a mock response for Fiserv API
        String jsonResponse = '{"transactionId": "test", "transactionType": "Funding Summary", "accountSummary": [{"merchantNumber": "016020", "achEffectiveDate": "2024-05-30", "settlementAmount": "500.00"}], "status": {"statusCode": "200", "message": "SUCCESS", "severity": "INFO"}}';
        
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse, 200));
        System.runAs(testUser) {
            GC_POS_Reports_Details.ReportsDetails result = GC_POS_Reports_Details.getFiservAccountSummaries();
            
            // Assertions
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assertEquals('500.00', result.fundingTotalAmount, 'Funding amount should match');
            System.assertNotEquals(null, result.fundingTotalDate, 'Funding date should not be null');
            System.assertEquals(false, result.dailyFundingCallError, 'No error should be reported');
            System.assertEquals(false, result.dailyFundingCallFail, 'No failure should be reported');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetFiservAccountSummaries_Error() {
        // Setup test data for AU
        setupTestDataForAU();
        
        // Create a mock error response
        String jsonResponse = '{"transactionId": "test", "status": {"statusCode": "500", "message": "ERROR", "severity": "ERROR"}}';
        
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse, 200));
        System.runAs(testUser) {
            GC_POS_Reports_Details.ReportsDetails result = GC_POS_Reports_Details.getFiservAccountSummaries();
            
            // Assertions
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assertEquals('--', result.fundingTotalAmount, 'Funding amount should be --');
            System.assertEquals('--', result.fundingTotalDate, 'Funding date should be --');
            System.assertEquals(true, result.dailyFundingCallError, 'Error should be reported');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetFiservAccountSummaries_NoMerchantIds() {
        // Setup test data for AU
        setupTestDataForAU();

        Dealer_Location__c testDealer = [SELECT Id FROM Dealer_Location__c LIMIT 1];
        testDealer.Merchant_ID__c = null;
        update testDealer;

        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        
        // Delete POS_Dealer_Locations__c records to simulate no merchant IDs
        delete [SELECT Id FROM POS_Dealer_Locations__c WHERE Contact__r.Email = 'card_test@cat.com'];
        
        Test.startTest();
        System.runAs(testUser) {
            GC_POS_Reports_Details.ReportsDetails result = GC_POS_Reports_Details.getFiservAccountSummaries();
            
            // Assertions
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assertEquals(null, result.fundingTotalAmount, 'Funding amount should be null');
            System.assertEquals(null, result.fundingTotalDate, 'Funding date should be null');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetFiservAccountSummaries_FeeSummary() {
        // Setup test data for AU
        setupTestDataForAU();
        
        // Create a mock response for fee summary
        String jsonResponse = '{"transactionId": "test", "transactionType": "Fee Summary", "accountSummary": [{"merchantNumber": "016020", "achEffectiveDate": "2024-05-30", "settlementAmount": "25.00"}], "status": {"statusCode": "200", "message": "SUCCESS", "severity": "INFO"}}';
        
        User testUser = [SELECT Id FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(jsonResponse, 200));
        System.runAs(testUser) {
            GC_POS_Reports_Details.ReportsDetails result = GC_POS_Reports_Details.getFiservAccountSummaries();
            
            // Assertions
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assertEquals('25.00', result.transactionFeeTotalAmount, 'Fee amount should match');
            System.assertNotEquals(null, result.transactionFeeDate, 'Fee date should not be null');
            System.assertEquals(false, result.transactionFeeCallError, 'No error should be reported');
            System.assertEquals(false, result.transactionFeeCallFail, 'No failure should be reported');
        }
        Test.stopTest();
    }
    //61674 Chanes Ends
    
    private static TA_Country__c createCountry(String name, String countryCode, String taLocale, Decimal dealerTransactionFee) {
        return new TA_Country__c(
            Name = name,
            Country_Code__c = countryCode,
            TA_Locale__c = taLocale,
            Dealer_Transaction_Fee__c = dealerTransactionFee
        );
    }
    @isTest
    static void testGetCountryDetailsWithMatch() {
        TA_Country__c country = new TA_Country__c(
            Country_Code__c = 'US',
            GC_POS_Reports_Available__c = 'Funding Total'
        );
        insert country;
        Test.startTest();
        TA_Country__c result = GC_POS_Reports_Details.getCountryDetails('US');
        Test.stopTest();
        System.assertEquals(country.Id, result.Id);
    }
    @isTest
    static void testGetCountryDetailsWithNoMatch() {
        TA_Country__c country = new TA_Country__c(
            Country_Code__c = 'US',
            GC_POS_Reports_Available__c = 'Funding Total'
        );
        insert country;
        Test.startTest();
        TA_Country__c result = GC_POS_Reports_Details.getCountryDetails('XY');
        Test.stopTest();
        System.assertEquals(null, result, 'Expected null when no country record matches');
    }
    
}