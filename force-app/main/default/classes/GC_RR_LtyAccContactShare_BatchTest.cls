@isTest
public with sharing class GC_RR_LtyAccContactShare_BatchTest {
    @TestSetup
    static void setup() {
        //Lists to store records
        List<Account> loyaltyAccounts = new List<Account>();
        List<Account> commercialAccounts = new List<Account>();
        List<Contact> rewardsContacts = new List<Contact>();
        Integer Accountnumber =   566363258;
        for (Integer i = 0; i < 40; i++) { //Generate Loyalty Accounts
            loyaltyAccounts.add(new Account(
                Name = 'Test LTY Account ' + i,
                AccountNumber = String.valueOf(Accountnumber + i),
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
                SOURCE__c = 'US_LTY',
                CurrencyIsoCode = 'USD',
                RR_Loyalty_Account_Status__c = 'Active'
            ));
        }

        insert loyaltyAccounts;
           
        
        Integer i = 0;
        for (Account ltyAcc : loyaltyAccounts) {//Generate Commercial Accounts with the Loyalty Account relationship
            commercialAccounts.add(new Account(
                Name = 'Test Comm Account ' + i,
                RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId(),
                Account_Classification_TSYS__c = 'Corporate',
                Closed_TSYS__c = false,
                RR_Loyalty_Account_ID__c = ltyAcc.Id,
                Product_Type_TSYS__c = 'Statement Bill',
                SOURCE__c = 'US',
                Dealer_Code_del__c = '123456',
                CurrencyIsoCode = 'USD'
             ));
             i++;
        }

        insert commercialAccounts;
         
        integer y = 0;
        for (Account commAcc : commercialAccounts) {//Generate Rewards Contacts with the Commercial Account Relationship
            rewardsContacts.add(new Contact(
                LastName = 'Test rewards Contact ' + y,
                AccountId = commAcc.Id,
                Contact_Type__c = 'Other',
                Role__c = 'Rewards' ,
                email = 'testEmail' + y + '@cat.com',
                Inactive__c = false,
                GC_MCF_Created_Contact__c = false
             ));
             y++;
        }

        insert rewardsContacts;
         
    }

    @IsTest
    static void testBatchJob() {
        Test.startTest();
        GC_RR_LtyAccContactShare_Batch batch = new GC_RR_LtyAccContactShare_Batch();
        Database.executeBatch(batch, 50);
        System.assert(batch!=null, 'Batch did not run');
        Test.stopTest();
        List<Contact> rewContacts = new List<Contact>([
            SELECT Id, Account.Id, Account.RR_Loyalty_Account_ID__c 
            FROM Contact 
            WHERE Account.RecordType.DeveloperName = 'Commercial_Account_Type' AND Account.RR_Loyalty_Account_ID__c <> null AND Contact_Type__c = 'Other'AND Role__c = 'Rewards' AND email <> null AND Inactive__c = false AND GC_MCF_Created_Contact__c = false AND id not in (Select contactid from AccountContactRelation where Account.RecordType.DeveloperName = 'Loyalty_Account_Type')  ORDER BY CreatedDate
        ]);
        System.assertEquals(rewContacts.size(),0);
    }
    public static testMethod void testschedule() {
        Test.StartTest();
		GC_RR_LtyAccContactShare_Scheduler testsche = new GC_RR_LtyAccContactShare_Scheduler();
		String sch = '0 0 0 ? * * *';
		system.schedule('Test status Check', sch, testsche );
		Test.stopTest();
    }
}