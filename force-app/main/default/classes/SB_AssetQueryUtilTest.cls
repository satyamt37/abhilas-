/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
/********************************************************************************************
 * Modification Details: Added system.assert method - 5th April, 2018.
 ********************************************************************************************/
@isTest
private class SB_AssetQueryUtilTest {

    static testMethod void testFunctions() {
        SB_TestData.generateAssetData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
        SB_Asset_Letter__c testLetter = new SB_Asset_Letter__c (Asset__c = testAsset.Id, Letter_Type__c = 'test letter type', Name = 'test letter name');
        SB_AssetQueryUtil queryUtil = new SB_AssetQueryUtil();
        Asset__c testGetAsset = queryUtil.getAsset(testLetter);
        list<Payables__c> testGetPayables = queryUtil.getPayables(testGetAsset);
		list<Remarketing_CAT_Used__c> testGetCATUList = queryUtil.getRemarketing(testGetAsset);
		list<Notice_of_Sale__c> testGetNOSList = queryUtil.getNOS(testGetAsset);
		list<Notice_of_Sale_Letter__c> testGetNOSLetterList = queryUtil.getNOSLetters(testGetNOSList);
		
		salesforcerequestdocumentSfassetrequest.Asset testAssetVO = queryUtil.populateAssetInfo(testGetAsset);
		salesforcerequestdocumentSfassetrequest.NoticeOfSale testNOSVO = queryUtil.populateNOSInfo(testGetNOSList[0]);
		salesforcerequestdocumentSfassetrequest.RemarketingCatUsed testCATUVO = queryUtil.populateRCUInfo(testGetCATUList[0]);
        salesforcerequestdocumentSfassetrequest.NOSLetter testNOSLetterVO = queryUtil.populateNOSLetterInfo(testGetNOSLetterList[0]);
        salesforcerequestdocumentSfassetrequest.Payable testPayableVO = queryUtil.populatePayableInfo(testGetPayables[0]);
        
        salesforcerequestdocumentSfassetrequest.Asset testBuilder = queryUtil.BuildAssets(testLetter);
        salesforcerequestdocumentSfassetrequest.SFLetters testRequestVO = new salesforcerequestdocumentSfassetrequest.SFLetters();
        salesforcerequestdocumentSfassetrequest.ManualFields testManualfields = queryUtil.PopulateManualFields(testLetter);//ALM_2516_2517
        queryUtil.populateAssetClass(testLetter, testRequestVO);
		System.assert(queryUtil.populateAssetClass(testLetter, testRequestVO) == NULL);
    }
}