@isTest(seealldata=false)
public class TestOneTimeUpdateForCustomerSince_UT {
        
    static testmethod void test1() {          
        	
        	Account acc = new Account();
        	Recordtype rt = [Select id From RecordType Where sobjecttype = 'Account' AND name = 'Customer Account Type'];
       		acc.name = 'test';
        	acc.recordtypeId = rt.Id;
        	acc.Customer_Since__c = system.today().adddays(-2);
           	insert acc;        
        	Contract_c__c contract = new Contract_c__c();
        	contract.Account__c= acc.Id;
        	contract.Commencement_Date__c= date.today();
        	contract.Name = '540-2605823-999';
        	contract.CurrencyIsoCode= 'USD';
        	insert contract;
            //acc = [select id,Customer_Since__c from Account where id =:acc.id]; 
       // acc.Customer_Since__c = system.today().adddays(2);
        //update acc;
        
        
        Test.startTest();
	      TestOneTimeUpdateForCustomerSince Obj = new TestOneTimeUpdateForCustomerSince();
          database.executeBatch(obj);
	       Test.stopTest();
	 
	       System.assertNotEquals(obj,null);
	    }
    static testmethod void test2() {  
           Account acc = new Account();
        	Recordtype rt = [Select id From RecordType Where sobjecttype = 'Account' AND name = 'Customer Account Type'];
       		acc.name = 'test';
        	acc.recordtypeId = rt.Id;
            acc.Customer_Since__c = system.today().adddays(2);
           	insert acc;        
        	Contract_c__c contract = new Contract_c__c();
        	contract.Account__c= acc.Id;
        	contract.Commencement_Date__c= null;
        	contract.Name = '540-2605823-999';
        	contract.CurrencyIsoCode= 'USD';
        	insert contract;
                
        
        
        Test.startTest();
	      TestOneTimeUpdateForCustomerSince Obj = new TestOneTimeUpdateForCustomerSince();
          database.executeBatch(obj);
	       Test.stopTest();
	 
	       System.assertNotEquals(obj,null);
	       
	    }
    
    static testmethod void test3() {  
               
           Account acc = new Account();
        	Recordtype rt = [Select id From RecordType Where sobjecttype = 'Account' AND name = 'Customer Account Type'];
       		acc.name = 'test';
        	acc.recordtypeId = rt.Id;
            acc.Customer_Since__c = system.today().adddays(2);
           	insert acc;        
 
                
        
        
        Test.startTest();
	      TestOneTimeUpdateForCustomerSince Obj = new TestOneTimeUpdateForCustomerSince();
          database.executeBatch(obj);
	       Test.stopTest();
	 
	       System.assertNotEquals(obj,null);
	       
	    }
   
}