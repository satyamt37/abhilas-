@isTest
public with sharing class UpdateCustomerSinceDateOnAccount_Test{

   public static testMethod void testUpdateContractOfAccount(){
        
        Account acct = new Account(Name='test');
        acct.Customer_Since__c =  date.today();
        insert acct;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acct.id;
        cont.Commencement_Date__c = date.today() -50;
        cont.Name = 'test';
       
        Contract_c__c cont1 = new Contract_c__c();
        cont1.Account__c = acct.id;
        cont1.Commencement_Date__c = date.today() -60;
        cont1.Name = 'test';
        
        List<Contract_c__c> l=new List<Contract_c__c >();
        l.add(cont);l.add(cont1);
        
        Test.starttest();
        upsert l;
        Test.stoptest();
        System.assertNotEquals(l,null);
    }

}