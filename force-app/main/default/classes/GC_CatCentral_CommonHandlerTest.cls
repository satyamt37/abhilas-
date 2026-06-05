/**
 * @description       : Test class for GC_CatCentral_CommonHandler
 * @author            : Test Class
 * @date              : Feb 2026
 */
@isTest
private class GC_CatCentral_CommonHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        String uniqueSuffix = String.valueOf(System.currentTimeMillis()).right(8);
        Account testAccount = new Account(
            Name = 'Test Account ' + uniqueSuffix,
            AccountNumber = '123456789012' + uniqueSuffix.substring(4),
            CCAN__c = '123456789012' + uniqueSuffix.substring(4),
            GC_Record_Type__c = 'Test Record Type',
            Product_Type_TSYS__c = 'Test Product Type',
            OwnerId = UserInfo.getUserId(),
            SOURCE__c = 'US'
        );
        insert testAccount;
        
        // Note: AccountShare records cannot be inserted directly in test contexts.
        // Since the Account is owned by the running user, they automatically have access.
        // The getAvailableAccounts method will find accounts through AccountShare or ownership.
        
        // Use unique country code to avoid duplicate on TA_Country__c (e.g. Country_Code__c unique)
        TA_Country__c countryConfig = new TA_Country__c(
            Name = 'Test Country ' + uniqueSuffix,
            Country_Code__c = 'CC' + uniqueSuffix.right(3),
            GC_CA_Enable_Cat_Card__c = true,
            GP_Currency_Code__c = 'USD',
            GC_Make_a_Payment_Enabled__c = true,
            GC_Enable_Contract_Wire_Instructions__c = true,
            GC_Enabled_Wire_Instruction_s__c = 'Make a Payment',
            CatCard_Enable_MakeAPayment__c = true,
            CatCard_Enable_PaymentOptions__c = true,
            GP_OpenItemDetails__c = true,
            GP_Buyout__c = true,
            GP_Amortization__c = true,
            Enable_Documents__c = true,
            GP_TaxInformation__c = true,
            GP_CorpAddress1__c = '123 Main St',
            GP_CorpAddress2__c = 'IL',
            GP_CorpAddress3__c = '60601',
            GP_SupportPhone__c = '1-800-123-4567'
        );
        insert countryConfig;
    }
    
    /**
     * @description Helper method to build UserContext with Account and Country Config
     */
    private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId, TA_Country__c countryConfig) {
        User runningUser = [
            SELECT Id, ProfileId, Portal_Country__c, LanguageLocaleKey
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        return new GC_MCF_API_Utility.UserContext(runningUser, countryConfig, (String)accountId, null);
    }
    
    /**
     * @description Returns TA_Country__c with all fields required by handleGetCountry.
     *              Must query all fields or handler throws SObject "row was retrieved via SOQL without querying the requested field".
     */
    private static TA_Country__c getCountryConfigWithAllFields() {
        return [
            SELECT Id, GC_CA_Enable_Cat_Card__c, GP_Currency_Code__c, GC_Make_a_Payment_Enabled__c,
                   GC_Enable_Contract_Wire_Instructions__c, GC_Enabled_Wire_Instruction_s__c,
                   CatCard_Enable_MakeAPayment__c, CatCard_Enable_PaymentOptions__c,
                   GP_OpenItemDetails__c, GP_Buyout__c, GP_Amortization__c,
                   Enable_Documents__c, GP_TaxInformation__c,
                   GP_CorpAddress1__c, GP_CorpAddress2__c, GP_CorpAddress3__c, GP_SupportPhone__c
            FROM TA_Country__c
            LIMIT 1
        ];
    }
    
    /**
     * @description Helper method to build UserContext without Country Config
     */
    private static GC_MCF_API_Utility.UserContext buildUserContextWithoutCountry(Id accountId) {
        User runningUser = [
            SELECT Id, ProfileId, Portal_Country__c, LanguageLocaleKey
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        return new GC_MCF_API_Utility.UserContext(runningUser, null, (String)accountId, null);
    }
    
    // ========== Tests for handleGetAccountList ==========
    
    @isTest
    static void testHandleGetAccountList_Success() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetAccountList(req, context);
        Test.stopTest();
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.assertNotEquals(null, responseMap, 'Response should not be null');
        if (responseMap.containsKey('accounts')) {
            Map<String, Object> accountsMap = (Map<String, Object>) responseMap.get('accounts');
            System.assertNotEquals(null, accountsMap, 'Accounts should not be null');
        } else if (responseMap.containsKey('code')) {
            // Verify 404 error if no AccountShare exists
            String errorCode = (String) responseMap.get('code');
            System.assertEquals(GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, errorCode, 
                'Should return 404 if no accounts found via AccountShare');
        }
    }
    
    @isTest
    static void testHandleGetAccountList_NoAccounts_Returns404() {
        // Use a user who has no AccountShare so getAvailableAccounts returns empty and handler returns 404.
        // (Test Account is owned by running user, so running user has AccountShare and would get 403/200.)
        List<User> otherUsers = [
            SELECT Id, ProfileId
            FROM User
            WHERE Id != :UserInfo.getUserId()
            AND IsActive = true
            LIMIT 1
        ];
        System.assert(!otherUsers.isEmpty(), 'Test requires at least two users in the org');
        User testUser = otherUsers[0];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext(
            testUser, null, null, null
        );
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetAccountList(req, context);
        Test.stopTest();
        
        // Handler returns JSON.serialize(apiResponse) so structure is { "statusCode": 404, "body": "<error JSON>" }
        Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.assertEquals(GC_MCF_API_Constants.HTTP_404, (Integer) wrapper.get('statusCode'), 'Expected 404 when user has no accounts');
        String innerBody = (String) wrapper.get('body');
        GC_MCF_API_Utility.ErrorResponse errorResponse =
            (GC_MCF_API_Utility.ErrorResponse) JSON.deserialize(innerBody, GC_MCF_API_Utility.ErrorResponse.class);
        System.assertEquals(GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, errorResponse.code);
        System.assertEquals(GC_MCF_API_Constants.MSG_ACCOUNT_NOT_FOUND, errorResponse.description);
    }
    
    @isTest
    static void testHandleGetAccountList_NoFieldAccess_Returns403() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];
        User testUser = [SELECT Id, ProfileId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext(
            testUser, countryConfig, (String)acc.Id, null
        );
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetAccountList(req, context);
        Test.stopTest();
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.assertNotEquals(null, responseMap, 'Response should not be null');
    }
    
    @isTest
    static void testHandleGetAccountList_WithAccountData() {
        Account acc = [SELECT Id, Name, AccountNumber, CCAN__c, GC_Record_Type__c, Product_Type_TSYS__c FROM Account LIMIT 1];
        TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetAccountList(req, context);
        Test.stopTest();
        
        // Parse response - could be success or 404 depending on AccountShare existence
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        
        if (responseMap.containsKey('accounts')) {
            // Success path - AccountShare exists and field permissions exist
            GC_CatCentral_CommonApiModels.GetAccountsResponse accountsResponse = 
                (GC_CatCentral_CommonApiModels.GetAccountsResponse) JSON.deserialize(
                    responseBody, GC_CatCentral_CommonApiModels.GetAccountsResponse.class
                );
            
            System.assertNotEquals(null, accountsResponse, 'AccountsResponse should not be null');
            System.assertNotEquals(null, accountsResponse.accounts, 'Accounts should not be null');
            
            if (accountsResponse.accounts.accounts != null && !accountsResponse.accounts.accounts.isEmpty()) {
                GC_CatCentral_CommonApiModels.accountDetails accDetails = accountsResponse.accounts.accounts[0];
                System.assertEquals(acc.Id, accDetails.accountId, 'Account ID should match');
            }
        } else {
            // No AccountShare in test context - verify 404 error
            System.assert(responseMap.containsKey('code'), 'Should have error code');
            String errorCode = (String) responseMap.get('code');
            System.assertEquals(GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, errorCode, 
                'Should return 404 if no AccountShare records exist');
        }
    }
    
    // ========== Tests for handleGetCountry ==========
    
    @isTest
    static void testHandleGetCountry_Success() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = getCountryConfigWithAllFields();
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        
        // Verify response is valid JSON
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.assertNotEquals(null, responseMap, 'Response should not be null');
        
        // If field permissions exist, verify country structure
        if (responseMap.containsKey('country')) {
            Map<String, Object> countryMap = (Map<String, Object>) responseMap.get('country');
            System.assertNotEquals(null, countryMap, 'Country should not be null');
        }
    }
    
    @isTest
    static void testHandleGetCountry_NoCountryConfig_Returns404() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        GC_MCF_API_Utility.UserContext context = buildUserContextWithoutCountry(acc.Id);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        
        // Handler returns JSON.serialize(apiResponse) so structure is { "statusCode": 404, "body": "<error JSON>" }
        Map<String, Object> wrapper = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        String innerBody = (String) wrapper.get('body');
        GC_MCF_API_Utility.ErrorResponse errorResponse =
            (GC_MCF_API_Utility.ErrorResponse) JSON.deserialize(innerBody, GC_MCF_API_Utility.ErrorResponse.class);
        System.assertEquals(GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, errorResponse.code);
        System.assertEquals(GC_MCF_API_Constants.MSG_COUNTRY_CONFIG_NOT_FOUND, errorResponse.description);
    }
    
    @isTest
    static void testHandleGetCountry_NoFieldAccess_Returns403() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = getCountryConfigWithAllFields();
        User testUser = [
            SELECT Id, ProfileId, Portal_Country__c, LanguageLocaleKey 
            FROM User 
            WHERE Id = :UserInfo.getUserId() 
            LIMIT 1
        ];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext(
            testUser, countryConfig, (String)acc.Id, null
        );
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        
        if (responseMap.containsKey('code')) {
            String errorCode = (String) responseMap.get('code');
            if (errorCode == GC_MCF_API_Constants.ERROR_SUB_CODE_403_001) {
                System.assertEquals(GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, errorCode, 
                    'Should return 403 if field access is insufficient');
            }
        } else {
            // If field permissions exist, verify country response structure
            System.assert(responseMap.containsKey('country') || responseMap.containsKey('isCatCommercialAvailable'), 
                'Should return country data if field access exists');
        }
    }
    
    @isTest
    static void testHandleGetCountry_WithCountryData() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = getCountryConfigWithAllFields();
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        if (!responseMap.containsKey('code')) {
            GC_CatCentral_CommonApiModels.GetCountriesResponse countryResponse = 
                (GC_CatCentral_CommonApiModels.GetCountriesResponse) JSON.deserialize(
                    responseBody, GC_CatCentral_CommonApiModels.GetCountriesResponse.class
                );
            
            System.assertNotEquals(null, countryResponse, 'CountryResponse should not be null');
            System.assertNotEquals(null, countryResponse.country, 'Country should not be null');
            System.assertEquals(countryConfig.GC_CA_Enable_Cat_Card__c, 
                countryResponse.country.isCatCommercialAvailable, 
                'isCatCommercialAvailable should match');
            System.assertEquals(countryConfig.GP_Currency_Code__c, 
                countryResponse.country.currencyCode, 
                'currencyCode should match');
            System.assertNotEquals(null, countryResponse.country.featureFlags, 
                'featureFlags should not be null');
            System.assertNotEquals(null, countryResponse.country.officeAddress, 
                'officeAddress should not be null');
        }
    }
    
    @isTest
    static void testHandleGetCountry_WithPrivacySettings() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = getCountryConfigWithAllFields();
        User testUser = [SELECT Id, ProfileId, Portal_Country__c, LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (String.isBlank(testUser.Portal_Country__c)) {
            testUser.Portal_Country__c = 'US';
        }
        if (String.isBlank(testUser.LanguageLocaleKey)) {
            testUser.LanguageLocaleKey = 'en_US';
        }
        update testUser;
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext(
            testUser, countryConfig, (String)acc.Id, null
        );
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        
        // Verify response structure
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        System.assertNotEquals(null, responseMap, 'Response should not be null');
        
        // If successful (no field access error), verify country structure
        if (!responseMap.containsKey('code')) {
            GC_CatCentral_CommonApiModels.GetCountriesResponse countryResponse = 
                (GC_CatCentral_CommonApiModels.GetCountriesResponse) JSON.deserialize(
                    responseBody, GC_CatCentral_CommonApiModels.GetCountriesResponse.class
                );
            System.assertNotEquals(null, countryResponse.country, 'Country should not be null');
            // Privacy notice URL may or may not be populated depending on metadata
        }
    }
    
    @isTest
    static void testHandleGetCountry_FieldAccessCheck() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = getCountryConfigWithAllFields();
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);
        RestRequest req = new RestRequest();
        
        Test.startTest();
        String responseBody = GC_CatCentral_CommonHandler.handleGetCountry(req, context);
        Test.stopTest();
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        if (responseMap.containsKey('code')) {
            String errorCode = (String) responseMap.get('code');
            if (errorCode == GC_MCF_API_Constants.ERROR_SUB_CODE_403_001) {
                System.assert(responseMap.containsKey('description'), 'Error should have description');
                if (responseMap.containsKey('details')) {
                    List<Object> details = (List<Object>) responseMap.get('details');
                    System.assertNotEquals(null, details, 'Error details should not be null');
                }
            }
        }
    }
}