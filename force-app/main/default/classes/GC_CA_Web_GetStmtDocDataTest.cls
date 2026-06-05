@IsTest
private class GC_CA_Web_GetStmtDocDataTest {
    private static final String STATEMENT_ID = '9999999991';
    private static final String CARD_NUMBER = '123456789';

    @TestSetup
    static void setup() {
        // Minimal Account to satisfy GC_CA_pdfController user mode query and any downstream logic
        Account testAccountCommercial = new Account(
            Name = 'Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            Status__c = 'BK',
            SIC_Code__c = 'IBU',
            Cust_Type_of_Business__c = 'C',
            Legal__c = false,
            CCAN__c = CARD_NUMBER,
            AccountNumber = '1234730543270000',
            Outstanding_Balance__c = 25000,
            Credit_Limit__c = 40000,
            Minimum_Payment_Date__c = Date.today(),
            Available_Credit__c = 23344,
            Past_Due_Total__c = 12300,
            Minimum_Payment_Due__c = 1300,
            Next_Due_Date__c = Date.today(),
            Previous_Balance__c = 4335,
            Product_Type_TSYS__c = 'Statement Bill',
            Account_Classification_TSYS__c = 'Corporate',
            Direct_Debit__c = false
        );
        insert testAccountCommercial;

        // Insert GP_Properties used to build endpoint
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        propLst.add(prop1);

        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtDataByIdURL';
        prop2.Long_Value__c = '/getstatementbystatementid';
        propLst.add(prop2);

        insert propLst;
    }

    // Success path: 200 with SUCCESS payload containing pdfBytes and result
    @IsTest
    static void test_getStmtDocDataById_success() {
        // Load large success payload from Static Resource
        // Create an instance of StaticResourceCalloutMock
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('GC_CA_GetStmtDocData_Success');
        mock.setStatus('OK');
        mock.setStatusCode(200);

        // Set the mock as the HttpCalloutMock for the test context
        Test.setMock(HttpCalloutMock.class, mock);

        Map<String, Object> params = new Map<String, Object>{
            'cardNumber' => CARD_NUMBER,
            'statementId' => STATEMENT_ID
        };

        Test.startTest();
        String pdfBytes = GC_CA_Web_GetStmtDocData.getStmtDocDataById(params);
        Test.stopTest();

        Assert.isNotNull(pdfBytes, 'pdfBytes should be parsed from response payload and it should not be null');
    }

    // Error path: Non-200 status code from gateway
    @IsTest
    static void test_getStmtDocDataById_http_error_status() {
        String stmtResp = '{"any":"payload"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp, 400));

        Map<String, Object> params = new Map<String, Object>{
            'cardNumber' => CARD_NUMBER,
            'statementId' => STATEMENT_ID
        };

        Test.startTest();
        String pdfBytes = GC_CA_Web_GetStmtDocData.getStmtDocDataById(params);
        Test.stopTest();

        Assert.isNull(pdfBytes, 'pdfBytes should be null');
    }

    // Error payload path: 200 but JSON contains "status" indicating error object (smaller payload with/without errors list)
    @IsTest
    static void test_getStmtDocDataById_business_error_with_errors_array() {
        String stmtResp = '{"detail":"The content you have sent contains 1 validation errors.","typev":"VALIDATION_FAILED","title":"Validation Failed","errors":[{"field":"accountNumber","rejected":"123456789123456789123456789","message":"Value exceeded the maximum length allowed."}],"status":422}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp, 200));

        Map<String, Object> params = new Map<String, Object>{
            'cardNumber' => CARD_NUMBER,
            'statementId' => STATEMENT_ID
        };

        Test.startTest();
        String pdfBytes = GC_CA_Web_GetStmtDocData.getStmtDocDataById(params);
        Test.stopTest();

        Assert.isNull(pdfBytes, 'pdfBytes should be null');
    }

}