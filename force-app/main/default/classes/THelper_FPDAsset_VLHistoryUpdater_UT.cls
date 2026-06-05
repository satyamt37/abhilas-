/*
    @Author Thomas
 */
@isTest
private class THelper_FPDAsset_VLHistoryUpdater_UT {
    @TestSetup
    static void makeData(){
        List<Asset__c> aList = new List<Asset__c>();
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
        Asset__c asst1 = new Asset__c();
        asst1.name = 'Asst API Test1';
        asst1.Contract_Number__c = cont.id;
        asst1.Source__c = 'CN_CCFL_OU';
        asst1.Account__c = acct.id;               
        asst1.serialNumber__c = 'vltest1';
        asst1.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst1.Current_Tamper_Level__c = 'TamperLevel1';
        asst1.Exception_from_Disable__c = false;
        
        aList.add(asst1);

        //Normal Asset__c for status update
        Asset__c asst2 = new Asset__c();
        asst2.name = 'Asst API Test2';
        asst2.Contract_Number__c = cont.id;
        asst2.Source__c = 'CN_CCFL_OU';
        asst2.Account__c = acct.id;               
        asst2.serialNumber__c = 'vltest1';
        asst2.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst2.Current_Tamper_Level__c = 'TamperLevel1';
        asst2.Exception_from_Disable__c = true;
        asst2.Disable_Derate_Exception_Reason__c = 'REASON';
        aList.add(asst2);

        insert aList;
    }
    @isTest
    static void checkVLHistoryTrue() {
        Asset__c asst = [SELECT id, Exception_from_Disable__c, Disable_Derate_Exception_Reason__c FROM Asset__c where name = 'Asst API Test1'];

        Test.startTest();
        asst.Exception_from_Disable__c = true;
        asst.Disable_Derate_Exception_Reason__c = 'TEST';
        update asst;
        Test.stopTest();

        Visionlink_History__c hist = [SELECT id, Command_Value__c, Command_Type__c FROM Visionlink_History__c WHERE Asset_ID__c =: asst.id LIMIT 1];
        System.assert(hist.Command_Value__c == 'TEST');
        System.assert(hist.Command_Type__c == 'Exception');
    }

    @isTest 
    static void checkVLHistoryFalse() {
        Asset__c asst = [SELECT id, Exception_from_Disable__c, Disable_Derate_Exception_Reason__c FROM Asset__c where name = 'Asst API Test2'];

        Test.startTest();
        asst.Exception_from_Disable__c = false;
        update asst;
        Test.stopTest();

        Visionlink_History__c hist = [SELECT id, Command_Value__c, Command_Type__c FROM Visionlink_History__c WHERE Asset_ID__c =: asst.id LIMIT 1];
        System.assert(hist.Command_Value__c == 'Cleared');
        System.assert(hist.Command_Type__c == 'Exception');
    }
}