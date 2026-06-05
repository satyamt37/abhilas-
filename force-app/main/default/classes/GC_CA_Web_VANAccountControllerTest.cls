@isTest
private class GC_CA_Web_VANAccountControllerTest {
    @TestSetup
    static void setupTestData() {
        CP_TestData.addCountrySettingsForTests();
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        countryUS.ProcessingModel__c = 'Model1';
        countryUS.Processing_Id__c = 'Proc1';
        countryUS.FinanceId__c = 'Fin1';
        insert countryUS;

        TA_Country__c countryMX = new TA_Country__c();
        countryMX.Name = 'Mexico';
        countryMX.Country_Code__c = 'MX';
        countryMX.GP_Currency_Code__c = 'MEX';
        countryMX.GC_RR_Enable_PCC_Enrollment_API__c = false;
        countryMX.ProcessingModel__c = 'Model2';
        countryMX.Processing_Id__c = 'Proc2';
        countryMX.FinanceId__c = null;
        insert countryMX;
        
        TA_Country__c countryCA = new TA_Country__c();
        countryCA.Name = 'Canada';
        countryCA.Country_Code__c = 'CA';
        countryCA.GP_Currency_Code__c = 'CA';
        countryCA.GC_RR_Enable_PCC_Enrollment_API__c = true;
        countryCA.ProcessingModel__c = 'Model3';
        countryCA.Processing_Id__c = 'Proc3';
        countryCA.FinanceId__c = 'Fin3';
        insert countryCA;
    }

    @isTest
    static void myUnitTest() {
        Account acc1 = new Account(Name='Test Account 1', Account_AR_Country__c='US', Credit_Expiration_Date__c=Date.today().addDays(10), Account_Status__c='Active', VAN__c='12345');
        Account acc2 = new Account(Name='Test Account 2', Account_AR_Country__c='CA', Credit_Expiration_Date__c=null, Account_Status__c=null, VAN__c=null);
        insert new List<Account>{acc1, acc2};

        List<Account> testAccounts = [SELECT Id, Name, Account_AR_Country__c, Credit_Expiration_Date__c, Account_Status__c, VAN__c FROM Account WHERE Id IN :new List<Id>{acc1.Id, acc2.Id}];

        Test.startTest();
        String jsonResponse = GC_CA_Web_VANAccountController.getAccounts(testAccounts);
        System.assertNotEquals(null, jsonResponse);
        Test.stopTest();
    }
}