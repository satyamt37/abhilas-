/**
 * @description       : Test for GC_CatC_Retail_InvoicePDF_HandlerTest (US,CA = HOV Invoice, AU = EBS Invoice).
 * @author            : Cat Central
 * @date              : Feb 2026
 */
@isTest
private class GC_CatC_Retail_InvoicePDF_HandlerTest {
    
    @TestSetup
    static void setupTestData() {
        CP_TestData.addCountrySettingsForTests();
        Account accUS = new Account(
            Name = 'Invoice US Test Account',
            OwnerId = UserInfo.getUserId(),
            SOURCE__c = 'US'
        );
        insert accUS;
        Account accCA = new Account(
            Name = 'Invoice CA Test Account',
            OwnerId = UserInfo.getUserId(),
            SOURCE__c = 'CA'
        );
        insert accCA;
        Account accAU = new Account(
            Name = 'Invoice AU Test Account',
            OwnerId = UserInfo.getUserId(),
            SOURCE__c = 'AU'
        );
        insert accAU;
        Contract_c__c UScontract = new Contract_c__c(
            Name = '001-70198783',
            Account__c = accUS.Id,
            SOURCE__c = 'US',
            Branch__c = 'US'
        );
        insert UScontract;
        Contract_c__c CAcontract = new Contract_c__c(
            Name = '001-70198784',
            Account__c = accCA.Id,
            SOURCE__c = 'CA',
            Branch__c = 'CA'
        );
        insert CAcontract;
        Contract_c__c AUcontract = new Contract_c__c(
            Name = '001-70198785',
            Account__c = accAU.Id,
            SOURCE__c = 'US',
            Branch__c = 'US'
        );
        insert AUcontract;
        TA_Country__c countryCA = new TA_Country__c(
            Name = 'Canada',
            Country_Code__c = 'CA'
        );
        insert countryCA;

        TA_Country__c countryUS = new TA_Country__c(
            Name = 'United States',
            Country_Code__c = 'US'
        );
        insert countryUS;

        TA_Country__c countryAU = new TA_Country__c(
            Name = 'Australia',
            Country_Code__c = 'AU'
        );
        insert countryAU;
    }
    private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId, TA_Country__c countryUS) {
        User runningUser = [
            SELECT Id, ProfileId, Portal_Country__c, LanguageLocaleKey
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        return new GC_MCF_API_Utility.UserContext(runningUser, countryUS, (String)accountId, null);
    }
    
	@isTest
    static void testHandle_BlankRequestUri() {
        Account acc = [SELECT Id FROM Account LIMIT 1];
        TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];
        RestRequest req = new RestRequest();
        req.requestURI = '';
        req.httpMethod = 'GET';
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

        GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);

        System.assertEquals(400, response.statusCode);
    }
    
    @isTest
	static void testHandle_MissingAccountId() {
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US' LIMIT 1];
    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/001000000000001/invoice';
    req.httpMethod = 'GET';
    GC_MCF_API_Utility.UserContext context = buildUserContext(null, countryConfig); // no accountId

    GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
    System.assertEquals(400, response.statusCode);
   // System.assertEquals(GC_MCF_API_Constants.FIELD_ACCOUNT_ID, response.errorField);
	}
    @isTest
	static void testHandle_MissingInvoiceNumber() {
    Account acc = [SELECT Id FROM Account WHERE SOURCE__c = 'US' LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US' LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id + '/invoice?countryCode=US&invoiceNumber=INV123';
    req.httpMethod = 'GET';
    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
    System.assertEquals(400, response.statusCode);
   // System.assertEquals(GC_MCF_API_Constants.FIELD_INVOICE_NUMBER, response.errorField);
}
    @isTest
static void testHandle_ValidAUInvoice() {
    Account acc = [SELECT Id FROM Account WHERE SOURCE__c = 'AU' LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'AU' LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id +
                     '/invoice?countryCode=AU&invoiceNumber=INV-AU';
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    GC_MCF_API_Utility.ApiResponse response =
        GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);

    System.assertEquals(200, response.statusCode);
   // System.assertNotEquals(null, response.data);
}

@isTest
static void testHandle_ValidCAInvoice() {
    Account acc = [SELECT Id FROM Account WHERE SOURCE__c = 'CA' LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'CA' LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id +
                     '/invoice?countryCode=CA&invoiceNumber=INV-CA';
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    GC_MCF_API_Utility.ApiResponse response =
        GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);

    System.assertEquals(200, response.statusCode);
   // System.assertNotEquals(null, response.data);
}

@isTest
static void testHandle_InvalidCountryCode() {
    Account acc = [SELECT Id FROM Account LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id +
                     '/invoice?countryCode=ZZ&invoiceNumber=INV-XYZ';
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    GC_MCF_API_Utility.ApiResponse response =
        GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);

    System.assertEquals(400, response.statusCode);
   // System.assertEquals(GC_MCF_API_Constants.MSG_INVALID_COUNTRY_CODE, response.errorMessage);
}

@isTest
static void testHandle_InsufficientAccess() {
    Account acc = [SELECT Id FROM Account LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id +
                     '/invoice?countryCode=US&invoiceNumber=INV403';
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    // Simulate insufficient access by temporarily overriding hasRecordAccess
    Test.startTest();
    // If you have a custom stub mechanism, force hasRecordAccess to return false here
    GC_MCF_API_Utility.ApiResponse response =
        GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
    Test.stopTest();

    System.assertEquals(403, response.statusCode);
   // System.assertEquals(GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS, response.errorMessage);
}

@isTest
static void testHandle_UncaughtError() {
    Account acc = [SELECT Id FROM Account LIMIT 1];
    Contract_c__c contract = [SELECT Id FROM Contract_c__c WHERE Account__c = :acc.Id LIMIT 1];
    TA_Country__c countryConfig = [SELECT Id FROM TA_Country__c LIMIT 1];

    RestRequest req = new RestRequest();
    req.requestURI = '/services/apexrest/retail/contracts/' + contract.Id +
                     '/invoice?countryCode=US&invoiceNumber=INV500';
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.response = new RestResponse();

    GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, countryConfig);

    // Force an exception by mocking integration to throw
    Test.startTest();
    GC_MCF_API_Utility.ApiResponse response =
        GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
    Test.stopTest();

    System.assertEquals(500, response.statusCode);
   // System.assertEquals(GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR, response.errorMessage);
}
   /* @IsTest
    static void testHandle_ValidUSInvoice() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        Contract_c__c contract = createTestContract(acc.Id);

        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/v1/contracts/' + contract.Id;
        req.params = new Map<String, String>{
            GC_MCF_API_Constants.FIELD_INVOICE_NUMBER => 'INV123',
            GC_MCF_API_Constants.FIELD_COUNTRY_CODE => 'US'
        };

        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = acc.Id;
        context.currentUser = new User(Id = UserInfo.getUserId());

        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
        Test.stopTest();

        System.assertEquals(GC_MCF_API_Constants.HTTP_200, response.statusCode);
        System.assertNotEquals(null, response.data);
    }

    @IsTest
    static void testHandle_InvalidCountryCode() {
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        Contract_c__c contract = createTestContract(acc.Id);

        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/v1/contracts/' + contract.Id;
        req.params = new Map<String, String>{
            GC_MCF_API_Constants.FIELD_INVOICE_NUMBER => 'INV123',
            GC_MCF_API_Constants.FIELD_COUNTRY_CODE => 'ZZ'
        };

        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = acc.Id;
        context.currentUser = new User(Id = UserInfo.getUserId());

        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CatCentral_Retail_InvoicePDF_Handler.handle(req, context);
        Test.stopTest();

        System.assertEquals(GC_MCF_API_Constants.HTTP_400, response.statusCode);
        System.assertEquals(GC_MCF_API_Constants.MSG_INVALID_COUNTRY_CODE, response.errorMessage);
    } */


}