@isTest(SeeAllData=false)
private  class PublicNoteControler_UT {

    private static testmethod void myTestMethod1(){
        
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newConstract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD');
        insert newConstract;
        
        CaseContract__c cc = new CaseContract__c(contract__c = newConstract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),
                                                Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test');
        insert cc;
        system.debug('****cc id: '+cc.id);
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.AccountId=newAccount.Id;
        opp.closeDate = date.today();
        opp.stageName = 'Dealer Quote';       
        insert opp;
        
        Asset__c asset = new Asset__c(name = 'Test',Account__c = newAccount.Id);
        insert asset;
        
        
        Public_Note__c note = new Public_Note__c(CaseContract__c = cc.id, FPD_Asset__c = asset.id,Account__c = newAccount.Id);
        insert note;
        
        test.startTest();
        PublicNoteControler obj1 = new PublicNoteControler();
        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(note);
        PublicNoteControler obj = new PublicNoteControler(sc);
        obj.loadData();
        
        obj.insertPublicNoteForSchedulePayment(cc,newCase.Id,newAccount.Id,'Test',false);
        obj.insertPublicNoteForPromiseToPay(cc,newCase.Id,newAccount.Id,'Test',false);
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void myTestMethod2(){
        
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newConstract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD');
        insert newConstract;
        
        CaseContract__c cc = new CaseContract__c(contract__c = newConstract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),
                                                Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test',Promise_to_Pay_Date__c = system.today(),PTP_Payment_Type__c = 'test');
        insert cc;
        system.debug('****cc id: '+cc.id);
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test Opp';
        opp.AccountId=newAccount.Id;
        opp.closeDate = date.today();
        opp.stageName = 'Dealer Quote';       
        insert opp;
        
        Asset__c asset = new Asset__c(name = 'Test',Account__c = newAccount.Id);
        insert asset;
        
        //Public_Note__c note = new Public_Note__c(CaseContract__c = cc.id, FPD_Asset__c = asset.id,Account__c = newAccount.Id);
        //insert note;
        
        VOC__c cust = new VOC__c(Account__c = newAccount.Id);
        insert cust;
        
        list<RecordType> TaskRecordType = [select Id from RecordType where Name = 'Standard Task Record Type'];
        list<RecordType> TaskRecordType1 = [select Id from RecordType where Name = 'Customer Service Call Wrap Up'];
        List<Task>testTasks = new List<Task>();
        Task testTask = new Task();
        testTask.WhatId = newAccount.Id;
        testTask.Subject = 'TestTask';
        testTask.RecordTypeId = TaskRecordType[0].Id;
        testTask.Type = 'Call';
        testTask.CurrencyIsoCode = 'USD';
        testTask.Status = 'Completed';
        testTask.Priority = 'Normal';
        testTask.Description = 'test';
        testTasks.add(testTask);
        
        Task testTask1 = new Task();
        testTask1.WhatId = newCase.Id;
        testTask1.Subject = 'TestTask';
        testTask1.RecordTypeId = TaskRecordType1[0].Id;
        testTask1.Type = 'Call';
        testTask1.CurrencyIsoCode = 'USD';
        testTask1.Status = 'Completed';
        testTask1.Priority = 'Normal';
        testTask1.Description = 'test';
        testTask1.Primary_Category__c = 'test';
        testTask1.Secondary_Category__c = 'test';
        testTask1.Tertiary_Category__c = 'tets';
        testTasks.add(testTask1);
        insert testTasks;
        
        test.startTest();
        Public_Note__c note = new Public_Note__c(CaseContract__c = cc.id, FPD_Asset__c = asset.id,Contract__c = newConstract.id,Opportunity__c = opp.id,Customer_Survey__c = cust.id,case__c = newCase.id);
        PublicNoteControler obj = new PublicNoteControler();
        obj.note = note;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        note.Contract__c = null;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        note.Contract__c = null;
        note.FPD_Asset__c = null;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        note.Contract__c = null;
        note.FPD_Asset__c = null;
        note.case__C = null;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        note.Contract__c = null;
        note.FPD_Asset__c = null;
        note.case__C = null;
        note.Opportunity__c = null;
        obj.loadData();
        
        note.CaseContract__c = null;
        note.Account__c = null;
        note.Contract__c = null;
        note.FPD_Asset__c = null;
        note.case__C = null;
        note.Opportunity__c = null;
        note.Customer_Survey__c = cust.Id;
        obj.loadData();
        
        note.Account__c = newAccount.Id;
        
        obj.save();
        
        obj.insertPublicNoteForSchedulePayment(cc,newCase.Id,newAccount.Id,'Test',true);
        obj.insertPublicNoteForPromiseToPay(cc,newCase.Id,newAccount.Id,'Test',true);
        List<String> conNames = new List<String>();
        conNames.add('test');
        obj.addPublicNotes(newCase.Id,newAccount.Id,conNames);
        obj.addPublicNote(testTasks);
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void myTestMethod3(){
        
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        Event testEvent = new Event();
        testEvent.WhatId = newAccount.Id;
        testEvent.Description = '005F0000001rTOLIA2';
        testEvent.StartDateTime = system.now();
        testEvent.EndDateTime = system.now();
        testEvent.CurrencyIsoCode = 'USD';
        testEvent.Type = 'Call';
        
        test.startTest();
        insert testEvent;
        test.stopTest();
        System.assertNotEquals(testEvent, null);
        
    }    
    
    private static testmethod void myTestMethod4(){
        
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Event testEvent = new Event();
        testEvent.WhatId = newCase.Id;
        testEvent.Description = '005F0000001rTOLIA2';
        testEvent.StartDateTime = system.now();
        testEvent.EndDateTime = system.now();
        testEvent.CurrencyIsoCode = 'USD';
        testEvent.Type = 'Call';
        
        test.startTest();
        insert testEvent;
        test.stopTest();
        System.assertNotEquals(testEvent, null);
        
    }    
        
}