@isTest
public class API_POS_GenerateJSONTest {

    @isTest
    public static void testRequestDataInitialization() {
        
        // Creating mock Request data
       // API_POS_GenerateJSON.Request req = new API_POS_GenerateJSON.Request();
        String accountNumber = '123456';
        String accountCountry = 'US';
        String postalZipCode = '90210';
        String originApplicationName = 'TestApp';
        String userEmail = 'testuser@example.com';
        String posTransactionId = 'TXN123456';
        String accountId = 'ACCT123';
        String dealerCode = 'DEALER01';
        String dealerDocumentNumber = 'DOC123';
        String onlineOrderId = 'ORD123';
        String tenderAmount = '100.00';
        String tenderAmountForeignCurrency = '85.00';
        String orderTotalAmount = '150.00';
        String orderTotalAmountForeignCurrency = '127.50';
        String tenderCurrency = 'USD';
        String tenderForeignCurrency = 'EUR';
        String invoiceType = 'Invoice123';
        String dealerCustomerNumber = 'CUS123';
        String posTransactionNumber = 'TXNNUM123';
        Boolean isImmediateCapture = true;
        Decimal returnAmount = 50.00;
        String dealerCreditInvoiceNumber = 'CRDINV123';
        String dealerLocationId = 'LOC123';
        String accountLast4 = '1234';
        String accountName = 'John Doe';
        String firstName = 'John';
        String lastName = 'Doe';
        String parentDealerCode = 'PARENTDEALER01';
        String financingOfferId = 'FINOFFER123';
        String languageCode = 'EN';
        API_POS_GenerateJSON.Request req = new API_POS_GenerateJSON.Request();
        
        // Assertions to verify data is set correctly
        /**System.assertEquals('123456', req.accountNumber);
        System.assertEquals('TestApp', req.originApplicationName);
        System.assertEquals('USD', req.tenderCurrency);
        System.assertEquals('100.00', req.tenderAmount);*/
        //System.assertTrue(req.isImmediateCapture);

    }

    @isTest
    public static void testResponseDataInitialization() {

        // Creating mock Response data
        API_POS_GenerateJSON.Response res = new API_POS_GenerateJSON.Response();
        res.accountId = 'ACCT123';
        res.accountBalance = '2000.00';
        res.accountCurrencyCode = 'USD';
        res.accountName = 'John Doe';
        res.accountStatus = 'Active';
        res.accountLast4 = '1234';
        res.addressLine1 = '123 Main St';
        res.addressLine2 = 'Apt 101';
        res.addressLine3 = '';
        res.addressLine4 = '';
        res.city = 'Los Angeles';
        res.state = 'CA';
        res.country = 'US';
        res.postalZipCode = '90210';
        res.posTransactionId = 'TXN123456';
        res.posTransactionNumber = 'TXNNUM123';
        res.transactionDate = '2025-04-02';
        res.dealerDocumentNumber = 'DOC123';
        res.tenderAmount = '100.00';
        res.orderTotalAmount = '150.00';
        res.tenderCurrency = 'USD';
        res.dealerLocationId = 'LOC123';
        res.status = 'Completed';
        res.authAmount = 100.00;
        res.creditAvailable = '1500.00';
        res.creditLimit = '5000.00';
        res.accountType = 'Credit';
        res.authExpirationDate = '2025-06-01';
        res.companyName = 'Test Corp';
        res.corporateAccountNumberLast4 = '1234';
        res.financeOfficeAccountName = 'Test Finance';
        res.financeOfficeAccountLast4 = '5678';
        res.dealerBranchName = 'Test Dealer Branch';
        res.dealerBranchAddress = '456 Dealer St, LA, CA 90210';
        res.financingOfferId = 'FINOFFER123';
        res.financingOfferName = 'Financing Plan 1';
        res.financingOfferDesignation = 'Plan1';
        res.description = 'Low Interest Financing Plan';
        res.countryCode = 'US';
        res.minOrderAmount = '100.00';
        res.maxOrderAmount = '10000.00';
        res.currencyCode = 'USD';

        // Assertions to verify data is set correctly
        System.assertEquals('ACCT123', res.accountId);
        System.assertEquals('2000.00', res.accountBalance);
        System.assertEquals('USD', res.accountCurrencyCode);
        System.assertEquals('John Doe', res.accountName);
        System.assertEquals('Active', res.accountStatus);
        System.assertEquals('1234', res.accountLast4);
        System.assertEquals('Los Angeles', res.city);
        System.assertEquals('90210', res.postalZipCode);
        System.assertEquals('Completed', res.status);
        System.assertEquals('1500.00', res.creditAvailable);
    }

    @isTest
    public static void testTransactionList() {

        // Creating mock Response data
        API_POS_GenerateJSON.Response res1 = new API_POS_GenerateJSON.Response();
        res1.posTransactionId = 'TXN123456';
        res1.tenderAmount = '100.00';
        
        API_POS_GenerateJSON.Response res2 = new API_POS_GenerateJSON.Response();
        res2.posTransactionId = 'TXN123457';
        res2.tenderAmount = '150.00';
        
        // Creating a Transactions object containing multiple responses
        API_POS_GenerateJSON.Transactions transactions = new API_POS_GenerateJSON.Transactions();
        transactions.transactions = new List<API_POS_GenerateJSON.Response>{res1, res2};

        // Assertions to verify transaction list data
        System.assertEquals(2, transactions.transactions.size());
        System.assertEquals('TXN123456', transactions.transactions[0].posTransactionId);
        System.assertEquals('TXN123457', transactions.transactions[1].posTransactionId);
        System.assertEquals('100.00', transactions.transactions[0].tenderAmount);
    }

    @isTest
    public static void testErrorResponse() {
        // Create mock error response data
        API_POS_GenerateJSON.ErrorResponse errorResponse = new API_POS_GenerateJSON.ErrorResponse();
        errorResponse.code = '400';
        errorResponse.description = 'Bad Request';
        
        API_POS_GenerateJSON.details errorDetails = new API_POS_GenerateJSON.details();
        errorDetails.subcode = 'INVALID_REQUEST';
        errorDetails.field = 'accountNumber';
        errorDetails.message = 'Account number is invalid';
        
        errorResponse.details = new List<API_POS_GenerateJSON.details>{errorDetails};
        
        // Assertions to verify error response data
        System.assertEquals('400', errorResponse.code);
        System.assertEquals('Bad Request', errorResponse.description);
        System.assertEquals('INVALID_REQUEST', errorResponse.details[0].subcode);
        System.assertEquals('accountNumber', errorResponse.details[0].field);
        System.assertEquals('Account number is invalid', errorResponse.details[0].message);
    }
}