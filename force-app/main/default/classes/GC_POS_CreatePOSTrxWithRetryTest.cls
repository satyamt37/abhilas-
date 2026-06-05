@isTest
private class GC_POS_CreatePOSTrxWithRetryTest {   
    @isTest
    static void setup() {
        Account TEST_ACCOUNT = new Account(
            Name = 'Test Account',
            AccountNumber = '8401010303050512',
            CurrencyIsoCode = 'MXN',
            Source__c = 'TSYS_MX',
            Account_Country__c='MX',
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
        );
        insert TEST_ACCOUNT;
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Code__c = 'DL1124'
        );
        insert tran1;
        TA_Country__c TEST_COUNTRY = new TA_Country__c(
            Name = 'MX',
            Country_Code__c = 'MX',
            TA_Locale__c = 'es_MX'
        );
        insert TEST_COUNTRY;
        TA_MerchandiseProgram__c testMerchandiseProgram = new TA_MerchandiseProgram__c(
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Cat_Card_Financing_Offer'),
            Description__c = 'This is a test description!',
            Offer_Designation__c = '',
            Disclaimer__c = '',
            Country__c = TEST_COUNTRY.Id,
            Minimum_Cost__c = 1,
            Maximum_Cost__c = 10000,
            CurrencyIsoCode = 'MXN',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;
        Dealer_Location__c location1 = new Dealer_Location__c(
            Name='Test Location 1',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='14567',
            Country__c='MX',
            Dealer_Code__c='DL1123',
            Dealer_Name__c = 'SOTREQ',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c = 'CAT_Credit_Mgmt_DL1123_cc_client',
            Merchant_ID__c='020010000',
            Merchant_Category_Code__c='2345'
        );
        insert location1;
        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c='',
            Transaction_Status__c=API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tran1.Id,
            Transacting_Account_Number__c ='8401010303050512',
            Transaction_Date__c=Date.newInstance(2024, 01, 9),
            Transacting_Account_Name__c='Test Account',
            Approval_Code__c ='048785',
            Auth_ID__c='6789',
            // Account__c = TEST_ACCOUNT.Id,
            Sub_Account_Name__c='sub test123',
            Sub_Account_Number__c='12345',
            CurrencyIsoCode='MXN',
            Financing_Offer__c=testMerchandiseProgram.ID,
            Country__c=TEST_COUNTRY.ID,
            Dealer_Location_Code__c='DL1123',
            Dealer_Location__c=location1.Id,
            Transaction_Type__c = 'Sale',
            Tender_Amount__c=9.00,
            Dealer_Customer_Number__c = 'Entering a long text string as this field cannot store more than 80 characters. Used for negative testing.'
        );

        Test.startTest();
        List<POS_Transaction_Details__c> retryResultWithSuccess = GC_POS_CreatePOSTransactionsWithRetry.insertTrxDetails(new List<POS_Transaction_Details__c>{posTransaction1});
        Test.stopTest();

        System.assertEquals(1, retryResultWithSuccess.size(), 'All valid records should be inserted successfully');

        // Create invalid record to test retry logic
        List<POS_Transaction_Details__c> invalidTrxList = new List<POS_Transaction_Details__c>();
        POS_Transaction_Details__c invalidTrx = posTransaction1;
        
        invalidTrxList.add(invalidTrx);

        /*Test.startTest();
        List<POS_Transaction_Details__c> retryResult = GC_POS_CreatePOSTransactionsWithRetry.getTrxDetailsList(new List<POS_Transaction_Details__c>{posTransaction1});
        Test.stopTest();*/

       // System.assertEquals(0, retryResult.size(), 'No records should succeed insertion because of invalid data');
    }
}