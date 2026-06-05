@isTest
public class CreditDecisionTrigger_Test {
    
    public id creditAppIds{get;set;}
    
    
    static testMethod void testInserts() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
        if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
        if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            
    }
    
    
    static testMethod void testInserts1() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
        if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
        if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
        	System.assertNotEquals(NULL, creditDecision);
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
        	System.assertNotEquals(NULL, creditDecision1);
          
        
        
    }
    static testMethod void testInserts2() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes1 = [SELECT Name, id FROM RecordType WHERE sObjectType='Case' and isActive=true and Name='NABC Origination' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
        if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
        if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
          // insert cases
            
           Case cas = new Case();
           cas.Credit_App__c=creditApp.id;
        if (rtypes1!=null && rtypes1.size()>0)
           cas.RecordTypeId=rtypes1[0].id;
           cas.Status='Open';
           cas.Type='Credit Rehash';
           insert cas;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
      
                      
    }
    
    static testMethod void testInserts3() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes1 = [SELECT Name, id FROM RecordType WHERE sObjectType='Case' and isActive=true and Name='NABC Origination' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
        if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
        if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
        Case cas = new Case();
           cas.Credit_App__c=creditApp.id;
        if (rtypes1!=null && rtypes1.size()>0)
           cas.RecordTypeId=rtypes1[0].id;
           cas.Status='Open';
           cas.Type='Credit Rehash';
           insert cas;
           KCP_Activities__c k1 = new KCP_Activities__c();
           k1.Case__c=cas.Id;
           k1.Actual_Start__c=system.now();
           insert k1;
           KCP_Activities__c k2 = new KCP_Activities__c();
           k2.Case__c=cas.Id;
           insert k2;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
        // insert cases
            
           
            
    }
      static testMethod void testInserts4() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes1 = [SELECT Name, id FROM RecordType WHERE sObjectType='Case' and isActive=true and Name='NABC Origination' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
          if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
          if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
          // insert cases
            
           Case cas = new Case();
           cas.Credit_App__c=creditApp.id;
           if (rtypes1!=null && rtypes1.size()>0)
           cas.RecordTypeId=rtypes1[0].id;
           cas.Status='Open';
           cas.Type='Credit Rehash';
           insert cas;
           KCP_Activities__c k1 = new KCP_Activities__c();
           k1.Case__c=cas.Id;
           k1.KCP_Activity_Name__c='Risk Management Review';
           
           insert k1;
           KCP_Activities__c k2 = new KCP_Activities__c();
           k2.Case__c=cas.Id;
           k2.KCP_Activity_Name__c='Risk Management Review';
           k2.Actual_Start__c = system.now()-10;
           k2.Actual_Completion__c=system.now();
           insert k2;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
        
            
    }
    static testMethod void testInserts5() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes1 = [SELECT Name, id FROM RecordType WHERE sObjectType='Case' and isActive=true and Name='NABC Origination' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];  
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
        if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
        if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
        // insert cases
            
           Case cas = new Case();
           cas.Credit_App__c=creditApp.id;
        if (rtypes1!=null && rtypes1.size()>0)
           cas.RecordTypeId=rtypes1[0].id;
           cas.Status='Open';
           cas.Type='Credit Rehash';
           insert cas;
           Case cas1 = new Case();
           cas1.Credit_App__c=creditApp.id;
           cas1.RecordTypeId=rtypes1[0].id;
           cas1.Status='Open';
           cas1.Type='Credit Rehash';
           insert cas1;
           KCP_Activities__c k1 = new KCP_Activities__c();
           k1.Case__c=cas1.Id;
           k1.KCP_Activity_Name__c='Risk Management Review';
           insert k1;
           KCP_Activities__c k2 = new KCP_Activities__c();
           k2.Case__c=cas.Id;
           k2.KCP_Activity_Name__c='Risk Management Review';
           k2.Actual_Start__c = system.now()-10;
           k2.Actual_Completion__c=system.now();
           insert k2;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
        
            
    }
      static testMethod void testInserts6() {
        
        //Insert Customer Account            
            Account a = new Account ();
            a.Name = 'TestAcct';
            a.CurrencyIsoCode = 'USD';
            a.Dealer_Account_Type__c = 'Customer Account Type';
            insert a;
         //Id recId =[select id from RecordType where name='Dealer Account Type'];
        List<RecordType> rtypes = [SELECT Name, id FROM RecordType WHERE sObjectType='Account' and isActive=true and Name='Dealer Account Type' Limit 1];
        List<RecordType> rtypes1 = [SELECT Name, id FROM RecordType WHERE sObjectType='Case' and isActive=true and Name='NABC Origination' Limit 1];
        List<RecordType> rtypes2 = [SELECT Name, id FROM RecordType WHERE sObjectType='Credit_App__c' and isActive=true and Name='Credit App' Limit 1];    
        //Insert Dealer Account 
            Account d = new Account ();
            d.Name = 'TestDealer';
            d.CurrencyIsoCode = 'USD';
            d.Dealer_Account_Type__c = 'Dealer Account Type';
          if (rtypes!=null && rtypes.size()>0)
            d.RecordTypeId=rtypes[0].Id;
            insert d;
        //Insert Credit App
            Credit_App__c creditApp = new Credit_App__c();
          if (rtypes2!=null && rtypes2.size()>0)
            creditApp.RecordTypeId =rtypes2[0].id;
            creditApp.Dealer_Name__c = d.id;
            creditApp.Source_System__c= 'Infolease';
            creditApp.Credit_App_Request_Received__c =system.now();
            creditApp.FE_Credit_App_Created_Date__c =system.now() + 1;
            creditApp.Amount_Requested__c = decimal.valueOf(100);
            creditApp.Sale_Price__c=decimal.valueOf(150);
            creditApp.Term__c=double.valueOf(10);
            creditApp.Finance_Type__c='CSC';
            creditApp.Industry_Type__c='Forestry';
            creditApp.CurrencyIsoCode = 'USD';
            insert creditApp;
          // insert cases
            
           Case cas = new Case();
           cas.Credit_App__c=creditApp.id;
          if (rtypes1!=null && rtypes1.size()>0)
           cas.RecordTypeId=rtypes1[0].id;
           cas.Status='Open';
           cas.Type='Credit Rehash';
           insert cas;
           KCP_Activities__c k1 = new KCP_Activities__c();
           k1.Case__c=cas.Id;
           k1.KCP_Activity_Name__c='Risk Management Review';
           
           insert k1;
           KCP_Activities__c k2 = new KCP_Activities__c();
           k2.Case__c=cas.Id;
           k2.KCP_Activity_Name__c='Risk Management Review';
           insert k2;
        //Insert Credit Decision
            Credit_Decision__c creditDecision = new Credit_Decision__c();
            creditDecision.Credit_App__c = creditApp.Id;
            creditDecision.Credit_Decision__c='Pended';
            creditDecision.Finance_Type__c='CSC';
            creditDecision.Lien_search_Required__c='Yes';
            creditDecision.CurrencyIsoCode='USD';
            creditDecision.FE_Auto_Decision__c=true;
            creditDecision.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision;
         //Insert Credit Decision
            Credit_Decision__c creditDecision1 = new Credit_Decision__c();
            creditDecision1.Credit_App__c = creditApp.Id;
            creditDecision1.Credit_Decision__c='Pended';
            creditDecision1.Finance_Type__c='CSC';
            creditDecision1.Lien_search_Required__c='Yes';
            creditDecision1.CurrencyIsoCode='USD';
            creditDecision1.FE_Auto_Decision__c=true;
            creditDecision1.Decision_Amount__c = decimal.valueOf(100);
            insert creditDecision1;
        
            
    }
    
}