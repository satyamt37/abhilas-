@isTest
private class GC_CA_DirectDebitEnrollCaseCreationTest {

    @isTest
    static void testHandleCaseCreation() {
        Account acc=new Account(
            Name='Test Account 1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Legal__c=true
        );
        insert acc;

        String caseType = 'Manage';
        String caseDetails = '{"subject":"Manage Direct Debit","accountId":"[{\\"accountId\\":\\"' + String.valueOf(acc.Id) + '\\"}]","accountName":"Test Account 1","paymentOption":"Go Broke","accountNumber":"12345678","bankName":"Test Bank","bsbNumber":"123456"}';
        System.debug(caseDetails);
        Test.startTest();
        Boolean result = GC_CA_DirectDebitEnrollmentCaseCreation.handleCaseCreation(caseType, caseDetails);
        Test.stopTest();
        System.assertEquals(false, result);
    }
}