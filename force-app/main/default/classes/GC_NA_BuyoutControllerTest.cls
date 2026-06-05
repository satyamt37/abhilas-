/**
 * @author  dbacher, salesforce.com
 * @date    1/3/19
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 1/3/19      dbacher     
 */

@isTest
private class GC_NA_BuyoutControllerTest {

	static String CONTRACT_NUMBER = '123-456-789';

	@testSetup
	static void setupTestData(){
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();
		CP_TestData.addCountrySettingsForTests();
	}

	static testMethod void testRequestBuyoutForTradeIn() {
		Contract_c__c contract = new  Contract_c__c();
		contract.Source__c = 'US';
		contract.Name = CONTRACT_NUMBER;
		insert contract;

		Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
		Test.startTest();
		Contract_c__c testContract = GC_NA_BuyoutController.getContract(contract.Id);
		GC_NA_BuyoutController.DataWrapper dataWrapper = GC_NA_BuyoutController.sendRequest(String.valueOf(System.today().addDays(1)), 'Trading In', contract);
		System.assert(dataWrapper.isSuccess);
		Test.stopTest();
	}

	static testMethod void testRequestBuyoutForTradeInBadDate() {
		Contract_c__c contract = new  Contract_c__c();
		contract.Source__c = 'US';
		contract.Name = CONTRACT_NUMBER;
		insert contract;

		Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
		Test.startTest();
		Contract_c__c testContract = GC_NA_BuyoutController.getContract(contract.Id);
		GC_NA_BuyoutController.DataWrapper dataWrapper = GC_NA_BuyoutController.sendRequest(String.valueOf(System.today().addDays(31)), 'Trading In', contract);
		System.assert(!dataWrapper.isSuccess);
		Test.stopTest();
	}

	static testMethod void testRequestBuyoutForTradeInError() {
		Contract_c__c contract = new  Contract_c__c();
		contract.Source__c = 'ERROR';
		contract.Name = CONTRACT_NUMBER;
		insert contract;

		Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
		insert new CP_CountrySettings__c(name='ERROR',WU_Speedpay_URL__c = 'https://www.test.com',security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=', CP_WU_SpeedPay_Services__c = true);

		Test.startTest();
		Contract_c__c testContract = GC_NA_BuyoutController.getContract(contract.Id);
		try{
			GC_NA_BuyoutController.DataWrapper dataWrapper = GC_NA_BuyoutController.sendRequest(String.valueOf(System.today().addDays(1)), 'Trading In', contract);
		}
		catch(Exception e) {
			System.assertEquals('System.AuraHandledException', e.getTypeName());
		}
		Test.stopTest();
	}

	static testMethod void testRequestBuyoutForTradeInBlank() {
		Contract_c__c contract = new  Contract_c__c();
		contract.Source__c = 'BLANK';
		contract.Name = CONTRACT_NUMBER;
		insert contract;

		Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
		insert new CP_CountrySettings__c(name='BLANK',WU_Speedpay_URL__c = 'https://www.test.com',security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=', CP_WU_SpeedPay_Services__c = true);

		Test.startTest();
		Contract_c__c testContract = GC_NA_BuyoutController.getContract(contract.Id);
		try{
			GC_NA_BuyoutController.DataWrapper dataWrapper = GC_NA_BuyoutController.sendRequest(String.valueOf(System.today().addDays(1)), 'Trading In', contract);
		}
		catch(Exception e) {
			System.assertEquals('System.AuraHandledException', e.getTypeName());
		}
		Test.stopTest();
	}
}