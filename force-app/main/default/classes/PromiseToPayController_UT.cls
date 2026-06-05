@istest(seeAllData=false)
public class PromiseToPayController_UT{

    public static testMethod void testMethod1(){ 
                
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newContract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD',Promise_to_Pay__c=System.today());
        insert newContract;
               
        CaseContract__c cc = new CaseContract__c(contract__c = newContract.Id,case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test',Promise_to_Pay_Date__c = System.today(),Collection_Notes__c = 'test',PTP_Payment_Type__c = null);
        insert cc;  
            
        Task task = new Task(Collection_Contact_Outcome__c =  'test',Call_Status__c = 'test',ActivityDate = System.today(),OwnerID  = UserInfo.getUserId(),priority= 'test',status = 'test',WhatId = newCase.Id);
        insert task;
        
        Test.StartTest();
            PromiseToPayController  ptpc = new PromiseToPayController();
            ptpc.Submit();
            ptpc.Cancel();
            ptpc.ApplyAll();
            ptpc.createCall = true;
            ptpc.Submit();
        ptpc.cc = cc;
        ptpc.ApplyAll();
        System.assertEquals(NULL, ptpc.ApplyAll());
        ptpc.caseconid = 'test';
        List<string>strlist = new List<String>();
        strlist.add('test');
        ptpc.caseconids= strlist;
        Test.StopTest();
    }
	
	public static testMethod void testMethod2(){ 
                
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newContract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD',Promise_to_Pay__c=System.today());
        insert newContract;
        
         
        CaseContract__c cc = new CaseContract__c(contract__c = newContract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test',Promise_to_Pay_Date__c = System.today(),Collection_Notes__c = 'test');
        insert cc;  
            
        Task task = new Task(Collection_Contact_Outcome__c =  'test',Call_Status__c = 'test',ActivityDate = null,OwnerID  = UserInfo.getUserId(),priority= 'test',status = 'test',WhatId = newCase.Id);
        insert task;
      	
        Test.StartTest();
            PromiseToPayController  ptpc = new PromiseToPayController();
            ptpc.Submit();
            ptpc.Cancel();
            ptpc.ApplyAll();
         System.assertEquals(NULL, ptpc.ApplyAll());
        Test.StopTest();
    }

	public static testMethod void testMethod3(){ 
                
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newContract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD',Promise_to_Pay__c=System.today());
        insert newContract;
        
         
        CaseContract__c cc = new CaseContract__c(contract__c = newContract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = system.today(),Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test',Promise_to_Pay_Date__c = System.today(),Collection_Notes__c = 'test');
        insert cc;  
            
        Task task = new Task(Collection_Contact_Outcome__c =  'test',Call_Status__c = 'test',ActivityDate = System.today(),OwnerID  = UserInfo.getUserId(),priority= 'test',status = 'test',WhatId = newCase.Id);
        insert task;
      	 
        List<CaseContract__c> acc = new List<CaseContract__c>();
        acc.add(cc); 

        Test.StartTest();
            PromiseToPayController  ptpc = new PromiseToPayController();
            ptpc.Submit();
            ptpc.Cancel();
            ptpc.acc = acc;
        try{
            	ptpc.ApplyAll();
        }catch(Exception e){
            
        }   
        Test.StopTest();
    }
	
	public static testMethod void testMethod4(){ 
                
        Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
        insert newAccount ;
        
        Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
        insert newCase;
        
        Contract_c__c newContract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD',Promise_to_Pay__c=System.today());
        insert newContract;
        
         
        CaseContract__c cc = new CaseContract__c(contract__c = newContract.Id, case__c = newCase.Id,Account__c = newAccount.Id,Payment_Date__c = null,Payment_Amount__c = 500, SP_Payment_Type__c = 'test',Check_Conf__c = 'test',Reason_for_Non_Payment__c='test',Payment_Type__c='test',Promise_to_Pay_Date__c = System.today(),Collection_Notes__c = 'test');
        insert cc;  
            
        Task task = new Task(Collection_Contact_Outcome__c =  'test',Call_Status__c = 'test',ActivityDate = System.today(),OwnerID  = UserInfo.getUserId(),priority= 'test',status = 'test',WhatId = newCase.Id);
        insert task;
      	 
        List<CaseContract__c> acc = new List<CaseContract__c>();
        acc.add(cc); 

        Test.StartTest();
            PromiseToPayController  ptpc = new PromiseToPayController();
            ptpc.Submit();
            ptpc.Cancel();
            ptpc.acc = acc;
        try{
            ptpc.cc = cc;	
            ptpc.ApplyAll();
        }catch(Exception e){
            
        }   
        Test.StopTest();
    }
}