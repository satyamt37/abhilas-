@isTest
public with sharing class GC_RR_YTD_Cat_Rewards_Reset_Test {
    @TestSetup
    static void setup() {
        //Lists to store records
        List<Account> loyaltyAccounts = new List<Account>();
        Integer year = Date.today().year() - 1;
        String lastYear = String.valueOf(year);

        for (Integer i = 0; i < 40; i++) { //Generate Loyalty Accounts
            loyaltyAccounts.add(new Account(
                Name = 'Test LTY Account ' + i,
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
                SOURCE__c = 'US_LTY',
                CurrencyIsoCode = 'USD',
                RR_Loyalty_Account_Status__c = 'Active',
                RR_Year_to_Date_Cat_Rewards_Earned__c = 50.50,
                AccountNumber = '1234567' + i,
                RR_YTD_Reset_Last_Run__c = lastYear
            ));
        }

        if(!loyaltyAccounts.isEmpty()){
            try{
                insert loyaltyAccounts;
            } catch(Exception e){
                System.debug('Catch Exception');
                /*System.debug('caught exception \n'
                        + 'Exception Message: ' + e.getMessage() + '\n'
                        + 'Exception Cause: ' + e.getCause() + '\n'
                        + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                        + 'Exception TypeName: ' + e.getTypeName() + '\n'
                    );*/
            }
        }
    }

    @IsTest
    static void testBatchJob() {
        Test.startTest();
        GC_RR_YTD_Cat_Rewards_Reset_Batch batch = new GC_RR_YTD_Cat_Rewards_Reset_Batch('Cycle_3');
        Database.executeBatch(batch, 50);
        System.assert(batch!=null, 'Batch did not run');
        Test.stopTest();
        List<Account> ltyAccounts = new List<Account>([
            SELECT Id
            FROM Account 
            WHERE RecordType.DeveloperName = 'Loyalty_Account_Type'  AND RR_Year_to_Date_Cat_Rewards_Earned__c = 0.00 AND  RR_Prev_Year_Cat_Rewards_Earned__c = 50.50 ORDER BY CreatedDate
        ]);
        System.assertEquals(ltyAccounts.size(), 40);
    }
    public static testMethod void testschedule() {
        Test.StartTest();
		String sch = '0 0 0 ? * * *';
        System.schedule('YTD Cat Rewards Reset Cycle', sch, new GC_RR_YTD_Cat_Rewards_Reset_Scheduler('Cycle_3'));
		Test.stopTest();
    }
}