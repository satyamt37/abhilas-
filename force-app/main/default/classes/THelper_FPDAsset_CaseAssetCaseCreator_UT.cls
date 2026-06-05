/*
    @Author Thomas McCoy
 */
@isTest
private class THelper_FPDAsset_CaseAssetCaseCreator_UT {

    @TestSetup
    static void testSetup() {
        //Create contracts to work with
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;

        list<Contract_c__c> conts = new list<Contract_c__c>();
        
        //Create a 0-30 past due contract
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'cont1';
        cont.Pot_0_30_Rental__c = 100000;
        insert cont;

        //Normal Asset__c for status update
        Asset__c asst = new Asset__c();
        asst.name = 'Asst API Test';
        asst.Contract_Number__c = cont.id;
        asst.Source__c = 'CN_CCFL_OU';
        asst.Account__c = acct.id;               
        asst.serialNumber__c = 'vltest1';
        asst.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst.Current_Tamper_Level__c = 'TamperLevel1';
        asst.Drop_off_Dealer_Inspection_Cancelled__c = false;
        insert asst;
    }

    @isTest
    static void testInsert() {
        Test.startTest();
        Account acct = [SELECT id FROM Account WHERE name = 'Acct Test' LIMIT 1];
        Contract_c__c cont = [SELECT id FROM Contract_c__c WHERE Account__c =: acct.id LIMIT 1];

        Asset__c asst = new Asset__c();
        asst.name = 'Asst API Test2';
        asst.Contract_Number__c = cont.id;
        asst.Source__c = 'CN_CCFL_OU';
        asst.Account__c = acct.id;               
        asst.serialNumber__c = 'vltest1';
        asst.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst.Current_Tamper_Level__c = 'TamperLevel1';
        asst.Drop_off_Dealer_Inspection_Cancelled__c = true;
        insert asst;
        
        Case c = [SELECT id FROM Case WHERE AccountId =: acct.id AND Sub_Type__c = 'Full Term Contract' AND Sub_Type_1__c = 'Non-Compliant' LIMIT 1];
        CaseAssets__c caseAsset = [SELECT id FROM CaseAssets__c WHERE Case__c =: c.id LIMIT 1];
        Test.stopTest();
    }

    @isTest
    static void testUpdate() {
        Test.startTest();
        Asset__c asst = [SELECT id, Drop_off_Dealer_Inspection_Cancelled__c FROM Asset__c WHERE name = 'Asst API Test'];
        asst.Drop_off_Dealer_Inspection_Cancelled__c = true;
        update asst;

        Account acct = [SELECT id FROM Account WHERE name = 'Acct Test' LIMIT 1];
        Case c = [SELECT id FROM Case WHERE AccountId =: acct.id AND Sub_Type__c = 'Full Term Contract' AND Sub_Type_1__c = 'Non-Compliant' LIMIT 1];
        CaseAssets__c caseAsset = [SELECT id FROM CaseAssets__c WHERE Case__c =: c.id LIMIT 1];
        Test.stopTest();
    }
}