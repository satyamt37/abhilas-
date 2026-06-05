/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-12
 *  Description     :   This is a test class for the Apex class API_POS_TransactionsReturnHandler.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-12
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
@isTest
public class API_POS_TransactionsReturnHandlerTest {
    @TestSetup
    static void setupData() { 
        Account testCorpAccount = new Account(Name='Test Corp Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Source__c = 'TSYS_US', AccountNumber = '1234567890', Account_Country__c = 'MX', CCAN__c='1234730543270076', Account_Classification_TSYS__c = API_POS_Constants.CORPORATE
        );
        insert testCorpAccount;
        
        Account testSubAccount = new Account(Name='Test Sub Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Source__c = 'TSYS_US', AccountNumber = '0123456789', Account_Country__c = 'MX', CCAN__c='1234730543270075', Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT, ParentId = testCorpAccount.Id
        );
        insert testSubAccount;
        
        Account testIndividualAccount = new Account(Name='Test Individual Account', RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Source__c = 'TSYS_US', AccountNumber = '9876543210', Account_Country__c = 'MX', CCAN__c='1234730543270074', Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL, ParentId = testSubAccount.Id
        );
        insert testIndividualAccount;
        
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DN123', Dealer_Code__c = 'DC123', Country__c = 'MX', Name = 'DLC123',
                                                                       Dealer_location_Name__c = 'DLN123',API_User_Credentials__c='xxxxx-yyyy-333');
        insert testDealerLocation;
        
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'MXN', CPC_POS_Currency_Code__c = 'MXN', GP_Currency_Code__c = 'MXN', Country_Code__c = 'MX');
        insert testCountry;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;

        POS_Transaction_Details__c testPosTransactionDetails = new POS_Transaction_Details__c();
        testPosTransactionDetails.POS_Transaction_Number__c = posTransactions.Id;
        testPosTransactionDetails.Transaction_Type__c = API_POS_Constants.SALE;
        testPosTransactionDetails.Transaction_Status__c = API_POS_Constants.APPROVED;
        testPosTransactionDetails.Batch_Status__c = API_POS_Constants.CAPTURED;
        testPosTransactionDetails.Tender_Amount__c = 8130.60;
        testPosTransactionDetails.Dealer_Code__c = 'DC123';
        testPosTransactionDetails.Dealer_Location_Code__c = 'DLC123';
        insert testPosTransactionDetails;

        //AU Data
         List<TA_Country__c> testCountryAU = new List<TA_Country__c>();
        testCountryAU.add(new TA_Country__c(
            Name = 'AU',
            Country_Code__c = 'AU',
            CurrencyIsoCode = 'AUD',
            CPC_POS_Currency_Code__c = 'AUD',
            GP_Currency_Code__c = 'AUD',
            GC_CA_Cat_Card_Apply_Credits_isVisible__c = true//36989
        ));
        insert testCountryAU;

          // Test Corp Account
        Account AUtestCorpAccount = new Account(
            Name = 'AU Test Corp Account Name' + Math.random(),
            AccountNumber = '1234543211123456',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_AR_Country__c = 'AU',
            Account_Classification_TSYS__c = API_POS_Constants.CORPORATE,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Sub Account
        Account AUtestSubAccount = new Account(
            Name = 'AU Test Sub Account Name',
            AccountNumber = '123450123',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Individual Account
        Account AUtestIndividualAccount = new Account(
            Name = 'AU Test Indiv Account Name',
            AccountNumber = '123456789',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_AR_Country__c = 'AU',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        List<Account> acctsAU = new List<Account> {AUtestCorpAccount, AUtestSubAccount, AUtestIndividualAccount};
        insert acctsAU;

        AUtestSubAccount.ParentId = AUtestCorpAccount.Id;
        AUtestIndividualAccount.ParentId = AUtestSubAccount.Id;
        List<Account> updatedAcctsAU = new List<Account> {AUtestSubAccount, AUtestIndividualAccount};   
        update updatedAcctsAU; 
        
        Dealer_Location__c dealAU = new Dealer_Location__c(
            Name = 'T011',
            Dealer_Name__c = 'Test Dealer AU',
            Dealer_Location_Name__c = 'Test Dealer Loc AU',
            Dealer_Code__c = 'T011', 
            Merchant_Category_Code__c = '669911',
            Merchant_ID__c = '1234567811'
        );
        Contact ctAU = new Contact(lastname='testingAU',firstname='apex', AccountId = AUtestCorpAccount.ID,
            Email = 'card_test'+ Math.random() +'@cat.com.invalid' );
        insert ctAU;
        insert dealAU;
        POS_Dealer_Locations__c locAU = new POS_Dealer_Locations__c();
        locAU.Contact__c = ctAU.id;
        locAU.Dealer_Location__c = dealAU.id;
        insert locAU;
        
      /*     String usernameAU = 'aa' + Math.random() + '@example.com';
        String profileIdAU = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
      User usercheckAU = new User(
                    ContactId = ctAU.Id,
                    Username = usernameAU,
                    Email = 'bob@exampleau.com',
                    FederationIdentifier = usernameAU,
                    FirstName = 'bobAU',
                    LastName = 'example',
                    Alias = 'BobAU',
                    CommunityNickname = usernameAU,
                    ProfileID = profileIdAU,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'en_AU',
                    LanguageLocaleKey = 'en_AU',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'AU',
                    Portal_Locale__c = 'en_AU',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheckAU;*/
                 POS_Transactions__c posTransactionsAU = new POS_Transactions__c();
        posTransactionsAU.Source_Database__c = 'FISV_AU';
        posTransactionsAU.Transacting_Account_Number__c = '9876543211';
        posTransactionsAU.Transacting_Account_Name__c = 'Test Individual AccountAU';
        posTransactionsAU.Sub_Account_Number__c = '0123456788';
        posTransactionsAU.Sub_Account_Name__c = 'Test Sub AccountAU';
        insert posTransactionsAU;

        POS_Transaction_Details__c testPosTransactionDetailsAU = new POS_Transaction_Details__c();
        testPosTransactionDetailsAU.POS_Transaction_Number__c = posTransactionsAU.Id;
        testPosTransactionDetailsAU.Transaction_Type__c = API_POS_Constants.FINANCING_OFFER;
        testPosTransactionDetailsAU.Transaction_Status__c = API_POS_Constants.APPROVED;
        testPosTransactionDetailsAU.Batch_Status__c = API_POS_Constants.CAPTURED;
        testPosTransactionDetailsAU.Tender_Amount__c = 8100.60;
        testPosTransactionDetailsAU.Dealer_Code__c = 'T011';
        testPosTransactionDetailsAU.Dealer_Location_Code__c = 'T011';
        testPosTransactionDetailsAU.Source_Database__c='FISV_AU';
        insert testPosTransactionDetailsAU;
        

        
    }
    
    static RestRequest generateRequest(String accountId, String posTransactionId, String accountCountry, String returnAmount, String invoiceCurrency, String dealerCreditInvoiceNumber, String dealerLocationId, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/transactions/return';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
                              '  "accountId": "' + accountId + '",' +
                              '  "posTransactionId": "' + posTransactionId + '",' +
                              '  "accountCountry": "' + accountCountry + '",' +
                              '  "returnAmount": "' + returnAmount + '",' +
                              '  "invoiceCurrency": "' + invoiceCurrency + '",' +
                              '  "dealerCreditInvoiceNumber": "' + dealerCreditInvoiceNumber + '",' +
                              '  "dealerLocationId": "' + dealerLocationId + '",' +
                              '  "originApplicationName": "' + originApplicationName + '"' +
                              '}';

        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-333');
        return req;
    }
static RestRequest generateRequestAU(String accountId, String posTransactionId, String accountCountry, String returnAmount, String invoiceCurrency, String dealerCreditInvoiceNumber, String dealerLocationId, String originApplicationName) {
        // Create request
        RestRequest req = new RestRequest();
        req.requestURI = '/catCard/dealer/transactions/return';
        
        // Prepare the HTTP request body
        String jsonBody = '{' +
                              '  "accountId": "' + accountId + '",' +
                              '  "posTransactionId": "' + posTransactionId + '",' +
                              '  "accountCountry": "' + accountCountry + '",' +
                              '  "returnAmount": "' + returnAmount + '",' +
                              '  "invoiceCurrency": "' + invoiceCurrency + '",' +
                              '  "dealerCreditInvoiceNumber": "' + dealerCreditInvoiceNumber + '",' +
                              '  "dealerLocationId": "' + dealerLocationId + '",' +
                              '  "originApplicationName": "' + originApplicationName + '"' +
                              '}';

        req.requestBody = Blob.valueOf(jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','CAT_Credit_Mgmt_T011_cc_client');
        return req;
    }
    static API_POS_GenerateJSON.details buildErrorDetails(String field, String subCode, String message) {
        API_POS_GenerateJSON.details  detail = new API_POS_GenerateJSON.details();
        detail.field = field;
        detail.subcode = subCode;
        detail.message = message;
        return detail;
    }

    static API_POS_GenerateJSON.ErrorResponse buildErrorResponse(List<API_POS_GenerateJSON.details> details, String description, String code) {
        API_POS_GenerateJSON.ErrorResponse errResp = new API_POS_GenerateJSON.ErrorResponse();
        errResp.details = details;
        errResp.description = description;
        errResp.code = code;
        return errResp;
    }

    static API_POS_GenerateJSON.Response buildTransactionReturnResponsePayload(POS_Transaction_Details__c posTransactionDetails) {
        API_POS_GenerateJSON.Response transactionsReturnResp = new API_POS_GenerateJSON.Response ();
        
        transactionsReturnResp.posTransactionId = posTransactionDetails.Id;
        transactionsReturnResp.posTransactionNumber = posTransactionDetails.Name;
        transactionsReturnResp.status = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Returned').API_Enum_Value__c;
        return transactionsReturnResp;
    }

    static void verifyAPISuccessResponse(API_POS_GenerateJSON.Response expectedAPIResponse, RestResponse actualAPIResponse) {
        System.assertEquals(200, actualAPIResponse.statusCode);
        System.assertEquals(JSON.serialize( expectedAPIResponse ,true ) , actualAPIResponse.responseBody.toString());
    }
    
    static Map<String, String> getExpectedDataMap(POS_Transaction_Details__c testPosTransactionDetails) {
        Map<String, String> expectedDataMap = new Map<String, String> ();
        expectedDataMap.put('Transaction_Type__c' , API_POS_Constants.RETURNC);
        expectedDataMap.put('Transaction_Status__c' , API_POS_Constants.APPROVED);
        expectedDataMap.put('Batch_Status__c' , API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c);
        expectedDataMap.put('Origination_System__c' , API_POS_Constants.ERP);
        expectedDataMap.put('Transaction_Date__c' , System.today().format());// mm/dd/yyy string format
        expectedDataMap.put('Tender_Amount__c' , String.valueOf(-1 * 8130.60));
        expectedDataMap.put('POS_Transaction_Number__c' , testPosTransactionDetails.POS_Transaction_Number__c);
        expectedDataMap.put('Dealer_Name__c' , 'DN123');
        expectedDataMap.put('Dealer_Location_Code__c' , 'DLC123');
        expectedDataMap.put('Dealer_Location_Name__c' , 'DLN123');
        expectedDataMap.put('Credit_Invoice_Number__c' , 'CIN123');
        expectedDataMap.put('Source_Database__c', 'TSYS_US');
        
        return expectedDataMap;
    }
    
    static void verifyTransactionDetailsData(Map<String, String> expectedDataMap, POS_Transaction_Details__c actualData) {
        for(String key: expectedDataMap.keySet()) {
            if(key == 'Transaction_Date__c') {
                Date transactionDate = System.today();
                System.assertEquals(expectedDataMap.get(key), transactionDate.format());// mm/dd/yyy string format
            } else if(key == 'Tender_Amount__c') {
                System.assertEquals(expectedDataMap.get(key), String.valueOf(actualData.get(key)));
            } else {
                System.assertEquals(expectedDataMap.get(key), actualData.get(key));
            }
        }
    }

    @isTest
    static void testAllRequiredFieldsAreBlank() {
        // Create request
        String accountId = '';
        String posTransactionId = '';
        String accountCountry = '';
        String returnAmount = '';
        String invoiceCurrency = 'MXN';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = '';
        String originApplicationName = '';
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.Required__c) {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void testRequiredFieldAccountCountryIsBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = '';
        String returnAmount = '8,130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'accountCountry') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testRequiredFieldAccountCountryIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'INVALID';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'accountCountry') {
                details.add( buildErrorDetails('', errorSubCodeRec.Error_Code__c, API_POS_Utility.lstErrorMsgRec[0].Generic_Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testRequiredFieldAccountIdIsBlank() {
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = '';
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'accountId') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testRequiredFieldAccountIdIsInvalid() {
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = '01234567Invalid';
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'accountId') {
                details.add( buildErrorDetails('', errorSubCodeRec.Error_Code__c, API_POS_Utility.lstErrorMsgRec[0].Generic_Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void testRequiredFieldReturnAmountIsBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'returnAmount') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void testReturnAmountIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '10000.00';//Greater than Original Transaction Details Tender Amount
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'returnAmount') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + API_POS_Utility.IS_INVALID) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    @isTest
    static void testReturnAmountIsInvalidAU() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL AND  Source__c = 'FISV_AU' LIMIT 1];
         
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE  Dealer_Code__c = 'T011' LIMIT 1];
       
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Dealer_Code__c = 'T011' AND Source_Database__c='FISV_AU' LIMIT 1];
        testPosTransactionDetails.Source_Database__c='FISV_AU';
        testPosTransactionDetails.Transaction_Type__c = API_POS_Constants.FINANCING_OFFER;
        update testPosTransactionDetails;

        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'AU';
        String returnAmount = '10.00';//not equals to  Original Transaction Details spent Amount
        String invoiceCurrency = 'AUD';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequestAU(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'returnAmount') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + API_POS_Utility.IS_INVALID) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
    }


    @isTest
    static void testRequiredFieldDealerLocationIdIsBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = '';
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'dealerLocationId') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testRequiredFieldDealerLocationIdIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = '012345687Invalid';
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();
/*
        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'xCatConsumerKey') {
                details.add( buildErrorDetails('', errorSubCodeRec.Error_Code__c, API_POS_Utility.lstErrorMsgRec[0].Generic_Error_Message__c) );
            }
        }*/
        // Verify response
        System.assertEquals(400, res.statusCode);
       // System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testBatchStatusIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
		testPosTransactionDetails.Batch_Status__c = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c;//Should be Captured
        update testPosTransactionDetails;
        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'batchStatus') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, 'Unable to return transaction; Transaction Status of ' + API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c.deleteWhitespace() + ' is invalid.') );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

    @isTest
    static void transactionTypeIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
		testPosTransactionDetails.Transaction_Type__c = API_POS_Constants.RETURNC;//Should be Sale Or Financing Offer
        update testPosTransactionDetails;
        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'transactionType') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, 'Unable to return transaction: Transaction Type ' + API_POS_Constants.RETURNC.deleteWhitespace() + ' is invalid') );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testRequiredFieldOriginApplicationNameIsBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = '';
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'originApplicationName') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + errorSubCodeRec.Error_Message__c) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }
    
    @isTest
    static void testPOSTransactionIdIsInvalid() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
		                
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = '01234567890INVALID';
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        String errDescription = API_POS_Utility.lstErrorMsgRec[0].Error_Message__c;
        String errCode = String.valueOf(API_POS_Utility.lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        List<API_POS_GenerateJSON.details> details = new List<API_POS_GenerateJSON.details>();
        for(API_Error_Sub_Code__mdt errorSubCodeRec: API_POS_Utility.lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorSubCodeRec.nodeName__c == 'posTransactionId') {
                details.add( buildErrorDetails(errorSubCodeRec.nodeName__c, errorSubCodeRec.Error_Code__c, errorSubCodeRec.nodeName__c + ' ' + API_POS_Utility.IS_INVALID) );
            }
        }
        // Verify response
        System.assertEquals(400, res.statusCode);
        System.assertEquals(JSON.serialize( buildErrorResponse(details, errDescription, errCode) ,true ), res.responseBody.toString());
    }

	@isTest
    static void testHappyCaseWithPOSTransactionIdIsBlank() {
        Account testIndividualAccount = [SELECT Id, SOURCE__c, AccountNumber, Name FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL AND SOURCE__c='TSYS_US' LIMIT 1];
        Account testSubAccount = [SELECT Id, AccountNumber, Name FROM Account WHERE Account_Classification_TSYS__c =: API_POS_Constants.SUB_ACCOUNT AND Account_Country__c = 'MX' LIMIT 1];
        Account testCorpAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE AND Source__c = 'TSYS_US' LIMIT 1];
        TA_Country__c testCountry = [SELECT Id, CurrencyIsoCode, CPC_POS_Currency_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'MX' LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
                        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = '';
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = '';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

        Test.startTest();
        RestResponse res = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, res);
        Test.stopTest();

        

		//UnMatched Scenario Where Request does not have any POSTransactionId.
		List<POS_Transactions__c> actualPOSTransactionsData = [SELECT Id, Source_Database__c, Transacting_Account_Number__c, Transacting_Account_Name__c, Sub_Account_Name__c, Sub_Account_Number__c, Account__c, CurrencyIsoCode, Converted_Currency__c FROM POS_Transactions__c WHERE Source_Database__c = 'TSYS_US' AND CurrencyIsoCode = 'MXN'];
        System.assertEquals(testIndividualAccount.SOURCE__c, actualPOSTransactionsData[0].Source_Database__c);
        System.assertEquals(testIndividualAccount.AccountNumber, actualPOSTransactionsData[0].Transacting_Account_Number__c);
        System.assertEquals(testIndividualAccount.Name, actualPOSTransactionsData[0].Transacting_Account_Name__c);
        System.assertEquals(testCorpAccount.Id, actualPOSTransactionsData[0].Account__c);
        System.assertEquals(testSubAccount.AccountNumber, actualPOSTransactionsData[0].Sub_Account_Number__c);
        System.assertEquals(testSubAccount.Name, actualPOSTransactionsData[0].Sub_Account_Name__c);
        System.assertEquals(testCountry.GP_Currency_Code__c, actualPOSTransactionsData[0].CurrencyIsoCode);
        System.assertEquals(testCountry.CPC_POS_Currency_Code__c, actualPOSTransactionsData[0].Converted_Currency__c);
        
        List<POS_Transaction_Details__c> actualData = [SELECT Id, Source_Database__c, Credit_Invoice_Number__c, POS_Transaction_Number__c, Transacting_Account_Number__c, Transacting_Account_Name__c, Sub_Account_Name__c, Sub_Account_Number__c, Account__c FROM POS_Transaction_Details__c WHERE Transaction_Type__c = :API_POS_Constants.RETURNC LIMIT 1];
        System.assertEquals(testIndividualAccount.SOURCE__c, actualData[0].Source_Database__c);
        System.assertEquals(testIndividualAccount.AccountNumber, actualData[0].Transacting_Account_Number__c);
        System.assertEquals(testIndividualAccount.Name, actualData[0].Transacting_Account_Name__c);
        System.assertEquals(testCorpAccount.Id, actualData[0].Account__c);
        System.assertEquals(testSubAccount.AccountNumber, actualData[0].Sub_Account_Number__c);
        System.assertEquals(testSubAccount.Name, actualData[0].Sub_Account_Name__c);
        System.assertEquals(actualPOSTransactionsData[0].Id, actualData[0].POS_Transaction_Number__c);
        System.assertEquals('CIN123', actualData[0].Credit_Invoice_Number__c);
        
    }
    
   /** @isTest
    static void testHappyCaseWithPOSTransactionIdIsNotBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8,130.60';
        String invoiceCurrency = 'MXN';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

                            
        Test.startTest();
        RestResponse actualAPIResponse = new RestResponse();
        API_POS_TransactionsReturnHandler.handleDealerTransactionsReturnRequest(req, actualAPIResponse);
        Test.stopTest();

        List<POS_Transaction_Details__c> actualData = [SELECT Id, Source_Database__c, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Transaction_Type__c = :API_POS_Constants.RETURNC];
        Map<String, String> expectedDataMap = getExpectedDataMap(testPosTransactionDetails);
        
        // Verify Newly Created POS Transaction Details Data
        verifyTransactionDetailsData(expectedDataMap, actualData[0]);
        API_POS_GenerateJSON.Response expectedAPIResponse = buildTransactionReturnResponsePayload(actualData[0]);

        // Verify API Success Response
        verifyAPISuccessResponse(expectedAPIResponse, actualAPIResponse);
    }*/
}