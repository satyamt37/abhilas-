/********************************************************************************* 
* Included System.assert method and increased coverage to 100% from 86% - Suprotim.
**********************************************************************************/

@isTest
public class EarlyOptionsTrigger_Test {
    
    public id Contractid{get;set;}
    
    
    static testMethod void testInserts() {
        
        
        
        //Insert Account            
        Account a = new Account ();
        a.Name = 'Flex Reporting TEST ACCOUNT';
        a.CurrencyIsoCode = 'USD';
        a.Dealer_Account_Type__c = 'Customer Account Type';                       
        
        insert a ;
        
        //Insert Contract1
        Contract_c__c c = new Contract_c__c();
        c.Account__c = a.Id;
        c.CurrencyIsoCode = 'USD';
        c.Name = '1002';
        c.Promotion__c = 'FL1';
        c.Commencement_Date__c = date.today() ;
        c.Advance_or_Arrears__c = 'Advance';
        
        insert c;
        
        //Insert Early Option 
        Early_Option__c earlyOption = new Early_Option__c();
        earlyOption.Contract__c=c.Id;
        earlyOption.Term__c=10;
        earlyOption.Fee__c =250;
        earlyOption.Amount__c = 300;
        
        insert earlyOption;
        // Included assert - Suprotim.
        Early_Option__c res = [SELECT Name, Term__c, Due_Date__c FROM Early_Option__c LIMIT 1];
        System.assertEquals(date.today().addMonths(earlyOption.Term__c.intValue()), res.Due_Date__c);
        
        //Insert Contract2 
        
        Contract_c__c c2 = new Contract_c__c();
        c2.Account__c = a.Id;
        c2.CurrencyIsoCode = 'USD';
        c2.Name = '1003';
        c2.Promotion__c = 'WIN';
        c2.Commencement_Date__c = date.today();
        c2.Advance_or_Arrears__c ='Arrears';
        insert c2;
        
        //Insert Early Option 
        Early_Option__c earlyOption2 = new Early_Option__c();
        earlyOption2 .Contract__c=c2.Id;
        earlyOption2 .Term__c=10;
        earlyOption2 .Fee__c =250;
        earlyOption2 .Amount__c = 300;
        insert earlyOption2;
        
        // Included assert to check updates CurrencyIsoCode of Early_Option__c object - Suprotim.
        Early_Option__c res1 = [SELECT Name, Term__c, Due_Date__c,CurrencyIsoCode FROM Early_Option__c WHERE Contract__c=:c2.Id];
        System.assertEquals('USD', res1.CurrencyIsoCode);
        
        //Inserted negative test data to improve coverage - Suprotim.
        Contract_c__c c3 = new Contract_c__c();
        c3.Account__c = a.Id;
        c3.CurrencyIsoCode = 'USD';
        c3.Name = '1003';
        c3.Promotion__c = 'FL2';
        //c.Commencement_Date__c = Null ;
        c3.Advance_or_Arrears__c = 'Advance';            
        Database.insert(c3, false);
        
        Early_Option__c earlyOption3 = new Early_Option__c();
        earlyOption3 .Contract__c=c3.Id;
        earlyOption3 .Term__c=08;
        earlyOption3 .Fee__c =200;
        earlyOption3 .Amount__c = 400;            
        Database.SaveResult result = Database.insert(earlyOption3, false);
        // Included assert - Suprotim.
        System.assertEquals('Commencement Date field on Contract cannot be null', result.getErrors()[0].getMessage());        	                  	        
    }
}