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
@isTest
private class SB_AssetLetterUtilTest {

    static testMethod void TestUtil() {
    SB_TestData.generateAssetData();
    Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
    SB_Asset_Letter__c testLetter =  new SB_Asset_Letter__c (Asset__c = testAsset.Id, Letter_Type__c = 'RMKT - Canada Bill of Sale', 
                      Name = 'RMKT - Canada Bill of Sale');              
    
    SB_AssetLetterUtil letterUtil = new SB_AssetLetterUtil();
    
    salesforcerequestdocumentSfassetrequest.SFAssetRequest testRequest = letterUtil.getXMLRequest(testLetter);
        //Included System.assert method - Suprotim
        System.debug('testRequest Result------->' + testRequest);        
        System.assertNotEquals(NULL, testRequest);
    }
}