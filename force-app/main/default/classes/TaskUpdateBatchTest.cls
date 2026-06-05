@isTest
public with sharing class TaskUpdateBatchTest {

     static testMethod void test_TaskUpdateBatch()
     {
        
        
        Account testAcc = new Account(Name = 'Test Account For Batch');
        insert testAcc; 
        
        Case cas = new Case(AccountId=testAcc.Id);
        insert cas;
        
        List<Task> taskLst = new List<Task>();
        taskLst.add(new Task(ActivityDate = Date.today().addDays(7),Subject='Sample Task1',WhatId = testAcc.Id,OwnerId = UserInfo.getUserId(),Status='In Progress',IsRecurrence = false));
        taskLst.add(new Task(ActivityDate = Date.today().addDays(7),Subject='Sample Task2',WhatId = cas.Id,OwnerId = UserInfo.getUserId(),Status='In Progress',IsRecurrence = false));
        insert taskLst;

        for(Task task: taskLst)
        {
            System.assertEquals(null,task.Account_ID__c);
        }

        Test.startTest();
        TaskUpdateBatch ce = new TaskUpdateBatch();
        database.executeBatch(ce, 10);
        Test.stopTest();
        
        for(Task task: taskLst)
        {
            String AccountID = [select Account_ID__c from Task where id=:task.Id].get(0).Account_ID__c;
            System.assertEquals(testAcc.Id,AccountID);
        }
     }
}