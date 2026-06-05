/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-12
 *  Description     :   This is a test class for the Apex class API_POS_Card_Dealer_TransactionsReturn.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-12
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
@isTest
public with sharing class API_POS_Card_Dealer_TransactionsRetrnTst {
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
        
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DN123', Dealer_Code__c = 'DC123', Country__c = 'MX', Name = 'DLC123', Dealer_location_Name__c = 'DLN123', API_User_Credentials__c='xxxxx-yyyy-111');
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
        System.debug('Request Body:' + jsonBody);
        req.httpMethod = 'POST';
        req.addHeader('x-cat-consumer-key','xxxxx-yyyy-111'); 
        return req;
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

    static API_POS_GenerateJSON.Response buildTransactionReturnResponsePayload(POS_Transaction_Details__c posTransactionDetails) {
        API_POS_GenerateJSON.Response transactionsReturnResp = new API_POS_GenerateJSON.Response ();
        
        transactionsReturnResp.posTransactionId = posTransactionDetails.Id;
        transactionsReturnResp.posTransactionNumber = posTransactionDetails.Name;
        transactionsReturnResp.status = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('API_Enum_Transaction_Returned').API_Enum_Value__c;

        System.debug('Transaction Return Response Payload:' + transactionsReturnResp);
        return transactionsReturnResp;
    }

    static void verifyAPISuccessResponse(API_POS_GenerateJSON.Response expectedAPIResponse, RestResponse actualAPIResponse) {
        System.assertEquals(200, actualAPIResponse.statusCode);
        System.assertEquals(JSON.serialize( expectedAPIResponse ,true ) , actualAPIResponse.responseBody.toString());
    }

    @isTest
    static void testHappyCaseWithPOSTransactionIdIsNotBlank() {
        Account testIndividualAccount = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = :API_POS_Constants.INDIVIDUAL LIMIT 1];
        POS_Transaction_Details__c testPosTransactionDetails = [SELECT Id, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Batch_Status__c = :API_POS_Constants.CAPTURED LIMIT 1];
        Dealer_Location__c testDealerLocation = [SELECT Id FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        
        // Create request
        String accountId = testIndividualAccount.Id;
        String posTransactionId = testPosTransactionDetails.Id;
        String accountCountry = 'MX';
        String returnAmount = '8130.60';
        String invoiceCurrency = 'MXN';
        String dealerCreditInvoiceNumber = 'CIN123';
        String dealerLocationId = testDealerLocation.Id;
        String originApplicationName = API_POS_Constants.ERP;
        
        RestRequest req = generateRequest(accountId, posTransactionId, accountCountry, returnAmount, invoiceCurrency, dealerCreditInvoiceNumber, dealerLocationId, originApplicationName);

                            
        Test.startTest();
        RestContext.request = req;
        RestResponse actualResponse = new RestResponse();
        RestContext.response = actualResponse;
        API_POS_Card_Dealer_TransactionsReturn.run();
        Test.stopTest();

        List<POS_Transaction_Details__c> actualData = [SELECT Id, Source_Database__c, Credit_Invoice_Number__c, Transaction_Type__c, Transaction_Status__c, Batch_Status__c, Origination_System__c, Transaction_Date__c, Tender_Amount__c, POS_Transaction_Number__c, Dealer_Name__c, Dealer_Location_Code__c, Dealer_Location_Name__c, Name FROM POS_Transaction_Details__c WHERE Transaction_Type__c = :API_POS_Constants.RETURNC];
        Map<String, String> expectedDataMap = getExpectedDataMap(testPosTransactionDetails);
        
        // Verify Newly Created POS Transaction Details Data
        verifyTransactionDetailsData(expectedDataMap, actualData[0]);
        API_POS_GenerateJSON.Response expectedAPIResponse = buildTransactionReturnResponsePayload(actualData[0]);

        // Verify API Success Response
        verifyAPISuccessResponse(expectedAPIResponse, actualResponse);
    }
}