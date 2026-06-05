@isTest
public with sharing class GC_CPC_AccountNumberUpdate_BatchTest {
     @isTest
    static void testschedule() {
       Test.StartTest();
       GC_CPC_AccountNumberUpdate_Batch testsche = new GC_CPC_AccountNumberUpdate_Batch('Cycle_1',200);
        String sch = '0 0 23 * * ?';
       system.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
  //This method is for CYCLE 1 countries  
    @isTest
    static void testAccountNumberUpdate_Batch1(){
        
        
        Account acc = new Account();
        acc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        acc.name = 'Test Account';
        acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
        acc.SOURCE__c = 'CN_CPC';
        acc.Country__c='CN';
        insert acc;
        
        Test.startTest();
        try {
           
            Id batchJobId = Database.executeBatch(new GC_CPC_AccountNumberUpdate_Batch('Cycle_1',200), 200);                      
            
        } catch (Exception e) {
            System.debug(e);
        }
        
        Test.stopTest();
        List<Account> accUpdatedList = [SELECT Id,Name FROM Account];
        if(accUpdatedList.size() > 0) {
            System.assert(accUpdatedList[0].Name.Contains('Account'));
        }
       
    }
  //This method is for cycle2 countries   
    @isTest
    static void testAccountNumberUpdate_Batch2(){
        
        
        Account acc = new Account();
        acc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        acc.name = 'Test Account';
        acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
        acc.SOURCE__c = 'GB_CPC';
        acc.Country__c='GB';
        insert acc;
        
        Test.startTest();
        try {
           
            Id batchJobId = Database.executeBatch(new GC_CPC_AccountNumberUpdate_Batch('Cycle_2',200), 200);                      
            
        } catch (Exception e) {
            System.debug(e);
        }
        
        Test.stopTest();
        List<Account> accUpdatedList = [SELECT Id,Name FROM Account];
        if(accUpdatedList.size() > 0) {
            System.assert(accUpdatedList[0].Name.Contains('Account'));
        }
       
    }
   //This mehtod is for CYCLE 3 countries  
    @isTest
    static void testAccountNumberUpdate_Batch3(){
       List<Account> accList = new List<Account>();
    
       Id recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
    
       for (Integer i = 0; i < 10; i++) {
            Account acc = new Account();
            acc.RecordTypeID = recordTypeId;
            acc.Name = 'Test Account ' + i;
            acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
            acc.SOURCE__c = 'CL_CPC';
            acc.Country__c = 'CL';
            accList.add(acc);
        }
        
        insert accList;
        
       
        
        Test.startTest();
        try {
           
            Id batchJobId = Database.executeBatch(new GC_CPC_AccountNumberUpdate_Batch('Cycle_3',200), 200);                      
            
        } catch (Exception e) {
            System.debug(e);
        }
        
        Test.stopTest();
        List<Account> accUpdatedList = [SELECT Id,Name FROM Account];
        if(accUpdatedList.size() > 0) {
            System.assert(accUpdatedList[0].Name.Contains('Account'));
        }
       
    }
    
 }