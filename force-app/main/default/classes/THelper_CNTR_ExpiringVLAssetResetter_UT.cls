@IsTest
public class THelper_CNTR_ExpiringVLAssetResetter_UT {
    @TestSetup
    public static void setup() {
        Profile adminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User user1 = new User(LastName = 'Test',
                            FirstName='User',
                            Alias = 'TEST',
                            Email = 'test.user@asdf.com',
                            Username = 'test.user@asdf.com',
                            ProfileId = adminProfileId.id,
                            TimeZoneSidKey = 'GMT',
                            LanguageLocaleKey = 'en_US',
                            EmailEncodingKey = 'UTF-8',
                            LocaleSidKey = 'en_US',
                            Country__c='US',
                            FPD_Office__c='NABC',
                            Business_Division__c='Legal'
                            );
        insert user1;
    }
   @IsTest
   public static void test() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount123');
            insert a;
            Contract_c__c c = buildContract(a.ID);
            insert c;
            Asset__c asset =  buildAsset(a.ID, c.ID);
            insert asset;

            c.Contract_Status__c = 'Expired';
            VisionLink_Properties__c v = new VisionLink_Properties__c (
                name = 'Environment', 
                Text_value__c = 'TOMASJ1'
            );

            VisionLink_Properties__c v2 = new VisionLink_Properties__c (
                name = 'Admin Emails', 
                Text_value__c = 'test@email.com'
            );

            VisionLink_Properties__c v3 = new VisionLink_Properties__c (
                name = 'Send Exception Emails', 
                Text_value__c = 'test2@email.com'
            );

            VisionLink_Properties__c v4 = new VisionLink_Properties__c (
                name = 'Send Logging Emails', 
                Text_value__c = 'test3@email.com'
            );

            insert v;
            insert v2;
            insert v3;
            insert v4;
            update c;
        }
   }

   private static Contract_c__c buildContract(ID accountId) {
        return new Contract_c__c(
            Account__c = accountId,
            Contract_Status__c = 'NotExpired',
            Source__c = 'CN_CCFL_OU'
        );
   }

   private static Asset__c buildAsset(ID accountId, ID contractId) {
        return new Asset__c(
            Account__c = accountId,
            Contract_Number__c = contractId,
            RecordTypeId = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('VisionLink').getRecordTypeId(),
            Control_Flag__c = 'CCFL'
        );
    }  
}