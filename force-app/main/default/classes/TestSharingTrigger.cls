/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestSharingTrigger {

    
  /*  static testMethod void testAccountUpdate() {
        
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
                
        Account testAccount = new Account();
        testAccount.RecordTypeId =  AccountRecordType[0].Id; //customer account type
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        system.debug ('test account id = ' + testAccount.Id);
        
        Account testDealer = new Account();
        testDealer.RecordTypeId =  DealerRecordType[0].Id; //Dealer account type
        testDealer.Name = 'Test Dealer';
        testDealer.CurrencyIsoCode = 'USD';
        insert testDealer;
                
        List<Opportunity> testOpps = new List<Opportunity>();
        for(Integer i = 0; i < 200; i++)
        {
            Opportunity testOpp = new Opportunity (Name = 'Test Opp '+ i);
            testOpp.AccountId = testAccount.Id;
            testOpp.RecordTypeId = OpportunityRecordType[0].Id;//standard Opportunity Record Type
            testOpp.Amount = 300;
            testOpp.CloseDate = Date.TODAY();
            testOpp.CurrencyIsoCode = 'USD';
            testOpp.StageName = 'Opportunity';
            //testOpp.ForecastCategory = 'Pipeline';
            testOpp.Dealer__c = testDealer.Id;
            testOpp.Opportunity_External_ID__c = '1234'+i;
            testOpps.add(testOpp);
        }
        insert testOpps;

        list <OpportunityLineItem> testOppProds = new List<OpportunityLineItem>();
        for(Integer i = 0; i < 200; i++)
        {
            OpportunityLineItem testOppProd = new OpportunityLineItem (OpportunityId = testOpps[0].Id);
            testOppProd.PricebookEntryId = '01uA0000000dUL0IAM';
            testOppProd.Quantity = 2;
            testOppProd.UnitPrice = 300;
            testOppProds.add(testOppProd);
        }
        insert testOppProds;
        
        
        List <Task> testTasks = new List<Task>();
        for(Integer i = 0; i < 200; i++)
        {
            Task testTask = new Task();
            testTask.WhatId = testAccount.Id;
            testTask.OwnerId = '005F0000001rTOLIA2';
            testTask.RecordTypeId = TaskRecordType[0].Id;
            testTask.Subject = 'TestTask';
            testTask.Type = 'Call';
            testTask.CurrencyIsoCode = 'USD';
            testTask.Status = 'Not Started';
            testTask.Priority = 'Normal';
            testTasks.add(testTask);
        }
        insert testTasks;
        
        List<Event> testEvents = new List<Event>();
        for(Integer i = 0; i < 200; i++)
        {
            Event testEvent = new Event();
            testEvent.WhatId = testAccount.Id;
            testEvent.OwnerId = '005F0000001rTOLIA2';
            testEvent.StartDateTime = system.now();
            testEvent.EndDateTime = system.now();
            testEvent.CurrencyIsoCode = 'USD';
            testEvent.Type = 'Call';
            testEvents.add(testEvent);
        }
        insert testEvents;
        
        test.startTest();
        update testAccount;
        test.stopTest();
    }
    */
    
    static testMethod void testNewTasksAndEvents(){
            
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> EventRecordType = [select Id from RecordType where Name = 'Standard Event Record Type'];
        Account testAccount = new Account();
        testAccount.RecordTypeId =  AccountRecordType[0].Id; //customer account type
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        List <Task> testTasks = new List<Task>();
        for(Integer i = 0; i < 200; i++)
        {
            Task testTask = new Task();
            testTask.WhatId = testAccount.Id;
            testTask.OwnerId = '005F0000001rTOLIA2';
            testTask.RecordTypeId = TaskRecordType[0].Id;
            testTask.Subject = 'TestTask';
            testTask.Type = 'Call';
            testTask.CurrencyIsoCode = 'USD';
            testTask.Status = 'Not Started';
            testTask.Priority = 'Normal';
            testTasks.add(testTask);
        }   
        
        List<Event> testEvents = new List<Event>();
        for(Integer i = 0; i < 200; i++)
        {
            Event testEvent = new Event();
            testEvent.WhatId = testAccount.Id;
            testEvent.OwnerId = '005F0000001rTOLIA2';
            testEvent.StartDateTime = system.now();
            testEvent.EndDateTime = system.now();
            testEvent.CurrencyIsoCode = 'USD';
            testEvent.Type = 'Call';
            testEvents.add(testEvent);
        }
        
        Test.startTest();
        insert testTasks;
        insert testEvents;
        Event events = [SELECT WhatId,OwnerId FROM Event LIMIT 1];
        System.assertNotEquals(NULL, events);
        Test.stopTest();
    }
    
    static testMethod void testIsUpdateAccount (){
        
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> EventRecordType = [select Id from RecordType where Name = 'Standard Event Record Type'];
         List<Account> testAccounts = new List<Account>();
         for (Integer i = 0; i < 200; i++)
         {
             Account acct = new Account (Name = 'Test Account ' + i);
             acct.RecordTypeId = AccountRecordType[0].Id;
             acct.CurrencyIsoCode = 'USD';
             testAccounts.add(acct);
         }
         insert testAccounts;
         Integer i = 0;
         for (Account acct: testAccounts)
         {
            acct.CCAN__c = 'CCAN'+i;
            i++;
         }
         test.startTest();
         update testAccounts;
         test.stopTest();        
    }
 /*   static testMethod void testIsUpdateOpportunity (){
         
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> EventRecordType = [select Id from RecordType where Name = 'Standard Event Record Type'];
        
        Account testAccount = new Account();
        testAccount.RecordTypeId =  AccountRecordType[0].Id; //customer account type
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        Account testDealer = new Account();
        testDealer.RecordTypeId = DealerRecordType[0].Id; //customer account type
        testDealer.Name = 'Test Dealer';
        testDealer.CurrencyIsoCode = 'USD';
        insert testDealer;
        
        List<Opportunity> testOpportunity = new List<Opportunity>();
        for (Integer i = 0; i < 200; i++)
        {
            Opportunity testOpp = new Opportunity (Name = 'Test Opp '+ i);
            testOpp.AccountId = testAccount.Id;
            testOpp.RecordTypeId = OpportunityRecordType[0].Id;//standard Opportunity Record Type
            testOpp.Amount = 300;
            testOpp.CloseDate = Date.TODAY();
            testOpp.CurrencyIsoCode = 'USD';
            testOpp.StageName = 'Opportunity';
            //testOpp.ForecastCategory = 'Pipeline';
            testOpp.Dealer__c = testDealer.Id;
            testOpp.Opportunity_External_ID__c = '1234'+i;
            testOpportunity.add(testOpp);       
        }
        insert testOpportunity;
        list <OpportunityLineItem> testOppProds = new List<OpportunityLineItem>();
        for(Integer i = 0; i < 200; i++)
        {
            OpportunityLineItem testOppProd = new OpportunityLineItem (OpportunityId = testOpportunity[0].Id);
            testOppProd.PricebookEntryId = '01uA0000000dUL0IAM';
            testOppProd.Quantity = 2;
            testOppProd.UnitPrice = 300;
            testOppProds.add(testOppProd);
        }
        insert testOppProds;
        
        Integer i = 0;
        
        for (Opportunity opp: testOpportunity)
        {
            opp.Deal_Score__c = '20';
        }
        
        for (OpportunityLineItem oppProd: testOppProds)
        {
            oppProd.Quantity = 4;
        }
        
        test.startTest();
        update testOpportunity;
        update testOppProds;
        test.stopTest();
    }*/
    
    static testMethod void testIsUpdateTask (){
        
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> EventRecordType = [select Id from RecordType where Name = 'Standard Event Record Type'];
        Account testAccount = new Account();
        testAccount.RecordTypeId =  AccountRecordType[0].Id; //customer account type
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        List<Task> testTasks = new List<Task>();
        for (Integer i = 0; i < 200; i++)
        {
            Task testTask = new Task();
            testTask.WhatId = testAccount.Id;
            testTask.OwnerId = '005F0000001rTOLIA2';
            testTask.RecordTypeId = TaskRecordType[0].Id;
            testTask.Subject = 'TestTask';
            testTask.Type = 'Call';
            testTask.CurrencyIsoCode = 'USD';
            testTask.Status = 'Not Started';
            testTask.Priority = 'Normal';
            testTasks.add(testTask);
        }
        insert testTasks;
        Integer i = 0;
        for (Task task: testTasks)
        {
            task.ActivityDate = Date.today();
        }
        test.startTest();
        update testTasks;
        System.assertNotEquals(NULL, testTasks);
        test.stopTest();
    }
    static testMethod void testIsUpdateEvent (){
        
        list<RecordType> AccountRecordType = [select Id from RecordType where Name = 'Customer Account Type'];
        list<RecordType> DealerRecordType = [Select Id from RecordType where Name = 'Dealer Account Type'];
        list<RecordType> OpportunityRecordType = [select Id from RecordType where Name = 'Standard Opportunity Record Type'];
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> EventRecordType = [select Id from RecordType where Name = 'Standard Event Record Type'];
        Account testAccount = new Account();
        testAccount.RecordTypeId = AccountRecordType[0].Id; //customer account type
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        insert testAccount;
        
        List<Event> testEvents = new List<Event>();
        for (Integer i = 0; i < 200; i++)
        {
            Event testEvent = new Event();
            testEvent.WhatId = testAccount.Id;
            testEvent.OwnerId = '005F0000001rTOLIA2';
            testEvent.StartDateTime = system.now();
            testEvent.EndDateTime = system.now();
            testEvent.CurrencyIsoCode = 'USD';
            testEvent.Type = 'Call';
            testEvents.add(testEvent);
        }
        insert testEvents;
        Integer i = 0;
        for (Event event: testEvents)
        {
            event.ActivityDate = Date.today();
        }
        test.startTest();
        update testEvents;
        test.stopTest();
    }
}