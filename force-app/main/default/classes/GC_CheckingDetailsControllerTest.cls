@IsTest
private class GC_CheckingDetailsControllerTest {
    @TestSetup
    static void setupTestData() {
    }

    @IsTest
    static void testEncryptAccount() {
        String testString = 'TESTTESTTEST';
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();

        User standardUser = new User(Id = UserInfo.getUserId());
        standardUser.Country__c = 'US';
        standardUser.Portal_Country__c = 'US';
        standardUser.LocaleSidKey = 'en_US';
        standardUser.Portal_Locale__c ='en_US';

        update standardUser;

        Test.startTest();
        System.runAs(standardUser) {
            GC_CheckingDetailsController.EncryptedAccountResponse response = GC_CheckingDetailsController.encrypt(testString);

            String decryptedString = GC_Utility.decryptParameters(response.encryptedAccountNumber);
            System.assertEquals(testString, decryptedString);
            System.assertEquals('XXXXXXXXTEST', response.maskedAccountNumber);
        }
        Test.stopTest();
    }
}