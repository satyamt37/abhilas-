@isTest
public with sharing class GC_LMP_UpdateDealerInfoFromCVR_Test {
    
@isTest
    static void testBatchExecution() {
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DC123', Dealer_Code__c = 'DC123', Country__c = 'MX', Name = 'DC123', Dealer_location_Name__c = 'DLN123', API_User_Credentials__c='xxxxx-yyyy-DLC123');
        insert testDealerLocation;
       Id prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        Account loyaltyAcct = new Account(
            Name='testLtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
           	SOURCE__c='MX_LTY',
            Account_Country__c='MX',
            AccountNumber='908767890',
            CurrencyIsoCode = 'MXN',
            RR_Total_Cat_Rewards_Balance__c = 500,
           	ACCOUNT_EXT_ID__c='908767890_US_LTY',
           	RR_Loyalty_Account_Status__c='Active',
            Dealer_Code_del__c = testDealerLocation.Dealer_Code__c,
            Dealer_Name__c = 'Dealer Test',
            DCN__c = 'DCN001'
        );
        insert loyaltyAcct;

         Account accToUpdate = new Account(
            RR_Loyalty_Account_ID__C = loyaltyAcct.Id,
            Name='Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = loyaltyAcct.CurrencyIsoCode,
            Dealer_Code_del__c = null,
            Dealer_Name__c = null,
            DCN__c = null
        );
        Insert accToUpdate;

        Test.startTest();
        GC_LMP_UpdateDealerInfoFromCVR batch = new GC_LMP_UpdateDealerInfoFromCVR(200);
        Database.executeBatch(batch, 200);
        Test.stopTest();
        Account updatedAcc = [SELECT Dealer_Code_del__c, Dealer_Name__c, DCN__c FROM Account WHERE Id = :accToUpdate.Id];
        System.assertEquals('DC123', updatedAcc.Dealer_Code_del__c);
        System.assertEquals('Dealer Test', updatedAcc.Dealer_Name__c);
        System.assertEquals('DCN001', updatedAcc.DCN__c);
    }

    @isTest
    static void testScheduledExecution() {
        Test.startTest();
        String jobId = System.schedule('Test Scheduled Job', '0 0 1 * * ?', new GC_LMP_UpdateDealerInfoFromCVR(200));
        Test.stopTest();

        System.assertNotEquals(null, jobId, 'The ID Should be not Null');
    }


}