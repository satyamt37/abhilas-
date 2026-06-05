@isTest
private class GC_PaperlessBillingEnrollControllerTest {
    @TestSetup
    static void setupTestData() {
        GC_TestUtil.createTestDataCountry();
        TA_Country__c country = [SELECT Id, Name FROM TA_Country__c WHERE Country_Code__c = 'CN' LIMIT 1];
        country.GC_CA_Paperless_Billing_Enrollment_Queue__c = 'CPF End of Term';
        update country;
    }

    @isTest
    static void testEnrollmentController() {
        User testUser = GC_TestUtil.createStandardUser('PBECTestUser2025');
        Contact testContact = [SELECT Id, AccountId FROM Contact WHERE Id = :testUser.ContactId LIMIT 1];
        Test.startTest();
        Boolean result = GC_PaperlessBillingEnrollmentController.enrollInPaperlessBilling(testContact.Id, testContact.AccountId);
        System.assert(result);
        Test.stopTest();
    }
}