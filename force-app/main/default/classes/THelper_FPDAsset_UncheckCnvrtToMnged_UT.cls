/*
    @Author Thomas McCoy
 */
@isTest
private class THelper_FPDAsset_UncheckCnvrtToMnged_UT {
    @isTest
    static void checkConvertToManaged() {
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

        Test.startTest();
        asst.Convert_to_Managed__c = true;
        insert asst;
        asst = [SELECT id, Convert_to_Managed__c FROM asset__c where name = 'Asst API Test'];
        Test.stopTest();
        System.assert(asst.Convert_to_Managed__c == false); 
    }
}