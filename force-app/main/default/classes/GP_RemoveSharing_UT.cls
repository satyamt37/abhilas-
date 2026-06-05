@isTest
public class GP_RemoveSharing_UT {
    
    static testMethod void testNormalContract(){
        
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.addLVLSettingsForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c  = acct.Id;
        update cont;
        insert new AccountShare (accountId = acct.Id, UserOrGroupId = user.Id, AccountAccessLevel  = 'Read',OpportunityAccessLevel ='Read');
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        Test.startTest();
        System.RunAs(user)
        {
            
            GP_RemoveSharing removeshare = new GP_RemoveSharing();
            list<Contract_c__c> conlist1 = [select id from Contract_c__c];
            System.debug('conlist1.size():'+conlist1.size());
            System.assertEquals(1,conlist1.size());
            removeshare.removeAccount(acct.id,user.id);
            list<Contract_c__c> conlist = [select id from Contract_c__c];
            System.debug('conlist.size():'+conlist.size());
            System.assertEquals(0,conlist.size());
        }
        Test.stopTest();
    }
}