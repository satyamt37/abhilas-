/*
 * This is for VAT Schedule 
*/
@isTest
public class GC_VAT_ScheduleControllerTest {
    static String CONTRACT_NUMBER = '123-456-789';
    
    @testSetup
    static void createTestData(){
        Contract_c__c contract = new Contract_c__c();
        contract.Source__c = 'US';
        contract.Country_Code__c = 'US';
        contract.Name = CONTRACT_NUMBER;
        contract.Contract_AR_Address__c = '123456 This Long Address Street Name Street Avenue Court';
        contract.Contract_AR_City__c = 'Some Super Very Long City Name';
        contract.Contract_AR_Zip_Postal_Code__c = '12345-1234';
        insert contract;
        
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name = 'GP VAT schedule url';
        properties.Long_Value__c ='/EBS/PRE/getvatschedulelettersfdc';
        insert properties;
        
        GP_Properties__c properties2 = new GP_Properties__c();
        properties2.Name = 'GP_Exception';
        properties2.Long_Value__c ='/mycatfinancial/s/exception';
        insert properties2;
        
        GP_CountrySettings__c countrySetting = new GP_CountrySettings__c(
                Name = 'United States',
                GP_Country_Code__c = 'US',
                QuickRemitAppName__c = 'appName',
                GP_LetterCode__c  = 'en_US~USOAMAMORTLTR;es_US~USESOAMAMORTLTR'
        );
        insert countrySetting;
    }
    
    @isTest
    static void testGetContract(){
        Contract_c__c contract = [SELECT Id FROM Contract_c__c LIMIT 1];
        
        Test.startTest();
        Contract_c__c testContract = GC_VAT_ScheduleController.getContract(contract.Id);
        Test.stopTest();
        System.assertNotEquals(null, testContract);
    }
    
    @isTest
    static void testGenerateLetter(){
        Contract_c__c contract = [SELECT Id FROM Contract_c__c LIMIT 1];
        GC_VAT_ScheduleMock.isSuccess = true;
        Test.setMock(WebServiceMock.class, new GC_VAT_ScheduleMock());
        Test.startTest();
        String letterURl = GC_VAT_ScheduleController.generateLetter(contract.Id);
        Test.stopTest();
        System.assertNotEquals(null, letterURl);
    }

    @isTest
    static void testGenerateLetterNeg(){
        Contract_c__c contract = [SELECT Id FROM Contract_c__c LIMIT 1];
        GC_VAT_ScheduleMock.isSuccess = false;
        Test.setMock(WebServiceMock.class, new GC_VAT_ScheduleMock());
        Test.startTest();
        String letterURl = GC_VAT_ScheduleController.generateLetter(contract.Id);
        Test.stopTest();
        System.assertNotEquals(null, letterURl);
    }

    static testMethod void testGetAccountInfo() {
		Account testAccount = GC_TestUtil.createCustomerAccount('ABC Test Account');
		User testCustomer = GC_TestUtil.createUSUser(testAccount);
		Contract_c__c contract = GC_TestUtil.createContract(testAccount);
		Contract_c__Share conshare = new Contract_c__Share();
        conshare.ParentId = contract.Id;
        conshare.AccessLevel = 'Read';
        conshare.UserOrGroupId = testCustomer.Id;
        insert conshare;
		Test.startTest();
		System.runAs(testCustomer) {
			GC_Utility.GtmAcctInfo result = GC_VAT_ScheduleController.getAccountInfo(contract.Id);
			System.Assert.areEqual('ABC Test Account', result.companyName);
            try {
                 GC_VAT_ScheduleController.doException('http://test', 'Test exception');
            } catch (Exception e) {
                System.debug('Exception caught as expected');
            }
		}
		Test.stopTest();
	}

}