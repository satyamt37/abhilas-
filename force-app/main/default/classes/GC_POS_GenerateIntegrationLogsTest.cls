@isTest
public class GC_POS_GenerateIntegrationLogsTest {
	@TestSetup
    static void setup() {
        POS_Transactions__c tran1 = new POS_Transactions__c(
            Dealer_Code__c = 'DL1124'
        );
        insert tran1;

        TA_Country__c TEST_COUNTRY = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US',
            TA_Locale__c = 'en_US'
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
            CurrencyIsoCode = 'USD',
            Start_Date__c  = system.today().addDays(5),
            End_Date__c = system.today().addDays(30)
        );
        insert testMerchandiseProgram;

        Account TEST_ACCOUNT = new Account(
            Name = 'Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE),
            Source__c = 'TSYS_MX',
            AccountNumber = '8401010303050512',
            Account_Country__c = 'MX',
            CCAN__c = '1234730543270074',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL
        );
        insert TEST_ACCOUNT;

        POS_Transaction_Details__c posTransaction1 = new POS_Transaction_Details__c(
            Batch_Status__c = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c,
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Dealer_Name__c = 'SOTREQ',
            Dealer_Code__c = 'DL1123',
            POS_Transaction_Number__c = tran1.Id,
            Transacting_Account_Number__c = '8401010303050512',
            Transaction_Date__c = DateTime.newInstance(2024, 01, 9, 1, 1, 1),
            Transacting_Account_Name__c = 'Test Account',
            Approval_Code__c = 'test',
            Account__c = TEST_ACCOUNT.Id,
            Sub_Account_Name__c = 'sub test123',
            Sub_Account_Number__c = '12345',
            Financing_Offer__c = testMerchandiseProgram.Id
        );
        insert posTransaction1;
    }

    @isTest
    static void testGenerateIntegrationLog_Success() {
        POS_Transaction_Details__c trx = [SELECT Id FROM POS_Transaction_Details__c LIMIT 1];

        Test.startTest();
        GC_POS_GenerateIntegrationLogs.generateIntegrationLog(
            'POS System',
            'Transaction completed',
            'No errors',
            trx.Id,
            true,
            'https://api.example.com/pos'
        );
        Test.stopTest();
		Integration_Logs__c log = [SELECT Id, Status__c, Source__c, POS_Transaction_Detail__c FROM Integration_Logs__c WHERE POS_Transaction_Detail__c = :trx.Id LIMIT 1];
        System.assertNotEquals(null, log.Id, 'Log ID should not be null');
        System.assertEquals('SUCCESS', log.Status__c);
        System.assertEquals('POS System', log.Source__c);
        System.assertEquals(trx.Id, log.POS_Transaction_Detail__c);
    }

    @isTest
    static void testGenerateIntegrationLog_Failure() {
        POS_Transaction_Details__c trx = [SELECT Id FROM POS_Transaction_Details__c LIMIT 1];

        Test.startTest();
        gc_POS_GenerateIntegrationLogs.generateIntegrationLog(
            'POS System',
            'Transaction failed',
            'Timeout error',
            trx.Id,
            false,
            'https://api.example.com/pos'
        );
        Test.stopTest();
		Integration_Logs__c log = [SELECT Id, Status__c, Source__c, POS_Transaction_Detail__c FROM Integration_Logs__c WHERE POS_Transaction_Detail__c = :trx.Id LIMIT 1];
        System.assertNotEquals(null, log.Id, 'Log ID should not be null');
        System.assertEquals('FAILURE', log.Status__c);
    }
    
     @isTest
    static void testGenerateIntegrationLog_Error() {
        String source = 'ValidSource';
        String posTRXId = '';
        try {
            gc_POS_GenerateIntegrationLogs.generateIntegrationLog(source, 'OK', 'msg', posTRXId, true, 'ep');
            System.assert(false, 'Exception should have been thrown');
        } catch (gc_POS_GenerateIntegrationLogs.IntegrationLogException ex) {
            System.assertEquals(Label.gc_CPC_POS_TransactionIdRequired, ex.getMessage());
        }
    }
    
     @isTest
    static void testGenerateIntegrationLog_CatchBlock() {
        // Arrange: Insert Validation rule or use invalid data to force exception
        // (Assume POS_RECORD_TYPE and STATUS_SUCCESS/FAILURE are accessible static variables/constants)
        String source = 'TestSourceCatch';
        String statusMessage = 'Status OK';
        String message = 'Test Exception';
        String posTRXId = 'TRX_FOR_CATCH';
        Boolean isSuccess = true;
        String endPoint = 'test/endpoint';

        // Simulate missing RecordType by temporarily removing it (or manipulate data to ensure DML fails)
        // Here, provide invalid value for a required field to force DML exception

        Test.startTest();
        try {
            // BAD DATA: Assuming Endpoint__c has field length limit, force error
            gc_POS_GenerateIntegrationLogs.generateIntegrationLog(
                source,
                statusMessage,
                message,
                posTRXId,
                isSuccess,
                'x'.repeat(500)
            );
        } catch (Exception e) {
            // Optionally, you can assert that no uncaught exceptions are thrown.
            System.assert(false, 'No exception should propagate');
        }
        Test.stopTest();

    }
}