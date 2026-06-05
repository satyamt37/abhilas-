@isTest
public with sharing class AccountCallTests {

   public static testMethod void testTriggerAccountCall(){//test
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acct.id;
        cont.Name = 'test';
        insert cont;
        
        Account_Call_History__c accCallHist = new Account_Call_History__c(Contract__c = cont.id,
                                                                      Account__c = acct.id,
                                                                      Call_Back_PTP_date__c = System.now(),
                                                                      Call_Date__c = System.now(),
                                                                      Collection_Contact_Outcome__c = 'Call Received',
                                                                      Collection_Status__c= 'Payment made',
                                                                      Notes__c = 'This is for TestMethod',
                                                                      Payment_Amount__c = 300.20,
                                                                      Payment_Date__c = System.today(),
                                                                      Payment_Type__c= 'Direct Debit' );
        
        //insert accCallHist;
        //update accCallHist;
        //delete accCallHist;
        
        /*Contact[] contactsToCreate = new Contact[]{};
        for(Integer x=0; x<200;x++){
            Contact ct = new Contact(AccountId=acct.Id,lastname='testing',firstname='apex');
            contactsToCreate.add(ct);
        }
        
        //Now insert data causing an contact trigger to fire. 
        Test.startTest();
        insert contactsToCreate;
        Test.stopTest();*/
    }
    public static testMethod void testTriggerContractCall(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acct.id;
        cont.Name = 'test';
        insert cont;
        
        Account_Call_History__c contrCallHist = new Account_Call_History__c(Contract__c = cont.id,
                                                              Account__c = acct.id,
                                                              Call_Back_PTP_date__c = System.now(),
                                                              Call_Date__c = System.now(),
                                                              Collection_Contact_Outcome__c = 'Call Received',
                                                              Collection_Status__c= 'Payment made',
                                                              Notes__c = 'This is for TestMethod',
                                                              Payment_Amount__c = 300.20,
                                                              Payment_Date__c = System.today(),
                                                              Payment_Type__c= 'Direct Debit' );
        
        insert contrCallHist;
        update contrCallHist;
        delete contrCallHist;
    }
    
        public static testMethod void testTriggerComment(){
        
        Contract_c__c cont = new Contract_c__c(Name='testCont');
        
        Comment__c cmt = new Comment__c(Contract__c = cont.Id,Comment__c='TEST NOTE');
        insert cmt;
        delete cmt;
    }
    
    public static testMethod void testTriggeraccountpopulate(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Case cas = new Case(AccountId=acct.Id);
        insert cas;
    }

}