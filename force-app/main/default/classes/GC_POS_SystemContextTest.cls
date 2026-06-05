@isTest
public class GC_POS_SystemContextTest {
    
    @testSetup
    static void setupTestData() {
        // Create one test Account
        insert new Account(Name = 'Test Account');
    }
    
    @isTest
    static void testInsertSingleRecord() {
        Account acc = new Account(Name = 'Inserted Account');
        Test.startTest();
        Account insertedAcc = (Account) GC_POS_SystemContext.executeDML(acc, false, true, false);
        Test.stopTest();
        
        System.assertNotEquals(null, insertedAcc.Id, 'Account should be inserted successfully');
    }
    
    @isTest
    static void testUpdateSingleRecord() {
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        acc.Name = 'Updated Account';
        
        Test.startTest();
        Account updatedAcc = (Account) GC_POS_SystemContext.executeDML(acc, false, false, true);
        Test.stopTest();
        
        Account fetched = [SELECT Id, Name FROM Account WHERE Id = :updatedAcc.Id];
        System.assertEquals('Updated Account', fetched.Name, 'Account name should be updated');
    }
    
    @isTest
    static void testUpsertSingleRecord() {
        Account acc = new Account(Name = 'Upserted Account');
        
        Test.startTest();
        Account upsertedAcc = (Account) GC_POS_SystemContext.executeDML(acc, true, false, false);
        Test.stopTest();
        
        System.assertNotEquals(null, upsertedAcc.Id, 'Account should be upserted successfully');
    }
    
    @isTest
    static void testInsertListOfRecords() {
        List<Account> accList = new List<Account>{
            new Account(Name = 'List Insert 1'),
            new Account(Name = 'List Insert 2')
        };
        
        Test.startTest();
        List<SObject> insertedList = GC_POS_SystemContext.executeDML(accList, false, true, false);
        Test.stopTest();
        
        System.assertEquals(2, insertedList.size(), 'Two accounts should be inserted');
        for(SObject sobj : insertedList) {
            System.assertNotEquals(null, ((Account)sobj).Id, 'Each Account should have an Id');
        }
    }
    
    @isTest
    static void testUpdateListOfRecords() {
        List<Account> accList = [SELECT Id, Name FROM Account LIMIT 2];
        for(Account acc : accList) {
            acc.Name = acc.Name + ' Updated';
        }
        
        Test.startTest();
        List<SObject> updatedList = GC_POS_SystemContext.executeDML(accList, false, false, true);
        Test.stopTest();
        
        for(SObject sobj : updatedList) {
            Account updated = [SELECT Id, Name FROM Account WHERE Id = :((Account)sobj).Id];
            System.assert(updated.Name.contains('Updated'), 'Name should contain Updated');
        }
    }
    
    @isTest
    static void testUpsertListOfRecords() {
        List<Account> accList = new List<Account>{
            new Account(Name = 'List Upsert 1'),
            new Account(Name = 'List Upsert 2')
        };
        
        Test.startTest();
        List<SObject> upsertedList = GC_POS_SystemContext.executeDML(accList, true, false, false);
        Test.stopTest();
        
        System.assertEquals(2, upsertedList.size(), 'Two accounts should be upserted');
    }
}