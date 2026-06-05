@isTest(seeAllData = true)
public class TA_Cls_Web_insertAccount_Test{

    static Account a;
    static Account a2;
    static Account a3;
    static Contact testContact;
    static Contact testContact1;
    static map<String,String> mpRType;
    static{
      //setting up Account
      insertAccount();                    
      //inserting a contact
      insertContact(); 
      //insertRtypeSettings();    
    }
    
     static void insertAccount(){
         String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Prospect_Account_Type' LIMIT 1].Id;
           a= new Account();
           a.Name='testDealer';
           a.CurrencyIsoCode='USD';
           a.RecordTypeId = accrecordtypeId;
           a.Dealer_Parent_Dealer_Code__c= 'parentDealer';           
           insert a;          
           System.debug('*****Inserted Account:'+a);
           
           a2 = new Account();
           a2.Name = 'ParentTestDealer';
           a2.CurrencyIsoCode = 'USD';
           a2.RecordTypeId = accrecordtypeId;
           a2.Dealer_Parent_Dealer_Code__c= 'parentDealer';           
           a2.ParentId = a.Id;
           
           insert a2;
           System.debug('****inserted second account:'+a2);
           
           a3 = new Account();
           a3.Name = 'ParentTestDealer';
           //a3.CurrencyIsoCode = 'USD';
           a3.RecordTypeId = accrecordtypeId;
           a3.Dealer_Parent_Dealer_Code__c= 'parentDealer';           
          
           
           insert a3;
           System.debug('****inserted second account:'+a3);    
       }
 
       static void insertContact() {
           testContact = new Contact(FirstName='Test',LastName= 'Contact',AccountId = a.Id);
           //contacts.add(testContact);
           insert testContact;
           System.debug('***Inserted Contacts:'+testContact);
    
           testContact1 = new Contact(FirstName='Test1',LastName= 'Contact1',AccountId = a3.Id);
           //contacts.add(testContact);
           insert testContact1;
            System.debug('***Inserted Contacts:'+testContact1);
       }       
       
       public static testMethod void testNotinsertAccount(){
   //TA_Cls_REST_insertAccounts_Test test = new TA_Cls_REST_insertAccounts_Test();                           
          
          //FPD-Dealer Partner
                    
          Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
                    User u = new User(Alias = 'standt',Email='standarduser@testorg.com', 
                    EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', contactId =testContact.Id,
                    LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', 
                    UserName='TestUser123@TestClass.com');
          insert u;
        
        /*
        TA_Country__c vCountry = new TA_Country__c();
        vCountry.Name = 'US';
        vCountry.Country_Code__c = 'US';
        insert vCountry;
              
        CP_Properties__c vCP = new CP_Properties__c();
        vCP.Name = 'Dealer Logged-In Profile ID';
        vCP.Long_Value__c = p.id;
        insert vCP;   
        */  
               
        System.runAs(u){
   
            Test.startTest();     
            TA_Cls_Web_insertAccount.Request newAccountdetail = new TA_Cls_Web_insertAccount.Request(); 
            newAccountdetail.firstName= 'Test';
            newAccountdetail.lastName = 'Data';           
            newAccountdetail.accountName = 'testAccount';
            newAccountdetail.billingStreet= 'Park Street';
            newAccountdetail.billingCity = 'New York';
            newAccountdetail.billingPostalCode ='100001';
            newAccountdetail.billingCountry = 'US';
            newAccountdetail.businessType = 'Individual';
            newAccountdetail.DBA = 'true';
            newAccountdetail.Phone = '9555901544';
            newAccountdetail.mobilePhone = '0124579631';
            newAccountdetail.email= 'test@insertAccount.com';            
            
            List<TA_Cls_Web_insertAccount.Request> newAccountdetaillist = new List<TA_Cls_Web_insertAccount.Request>();
            newAccountdetaillist.add(newAccountdetail);
        
                   RestRequest request = new RestRequest();
                   RestResponse response = new RestResponse();
                   request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
                   request.httpMethod = 'GET'; //HTTP Request Type
                   RestContext.request = request;
                   RestContext.response = response ;                      
       List<TA_Cls_Web_insertAccount.Response> insertProspectAccount = TA_Cls_Web_insertAccount.insertAccount(newAccountdetaillist);
           System.debug('insertProspectAccount1---------->' + insertProspectAccount);
           String p2='9555901544', p1='testAccount';
       List<Account> acc = [SELECT Id, Name,CurrencyIsoCode,RecordTypeId FROM Account where name=:p1 and Phone =:p2 limit 1];
      
       Test.stopTest();
   } 
  }
  
  public static testMethod void testNotinsertAccount2(){
   //TA_Cls_REST_insertAccounts_Test test = new TA_Cls_REST_insertAccounts_Test();                           
      Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
                User u = new User(Alias = 'standt',Email='standarduser@testorg.com', 
                EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', contactId =testContact.Id,
                LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', 
                UserName='TestUser321@TestClass.com');
      insert u;
      /*
      TA_Country__c vCountry = new TA_Country__c();
      vCountry.Name = 'US';
      vCountry.Country_Code__c = 'US';
      insert vCountry;
              
      CP_Properties__c vCP = new CP_Properties__c();
      vCP.Name = 'Dealer Logged-In Profile ID';
      vCP.Long_Value__c = p.id;
      insert vCP;
      */     
      System.runAs(u){
   
            Test.startTest();     
            TA_Cls_Web_insertAccount.Request newAccountdetail = new TA_Cls_Web_insertAccount.Request(); 
            newAccountdetail.firstName= 'Test';
            newAccountdetail.lastName = 'Data';           
            newAccountdetail.accountName = 'testAccount';
            newAccountdetail.billingStreet= 'Park Street';
            newAccountdetail.billingCity = 'New York';
            newAccountdetail.billingPostalCode ='100001';
            newAccountdetail.billingCountry = 'US';
            newAccountdetail.businessType = 'Individual';
            newAccountdetail.DBA = 'true';
            newAccountdetail.Phone = '9555901544';
            newAccountdetail.mobilePhone = '0124579631';
            newAccountdetail.email= 'test@insertAccount.com';
    
            List<TA_Cls_Web_insertAccount.Request> newAccountdetaillist = new List<TA_Cls_Web_insertAccount.Request>();
            newAccountdetaillist.add(newAccountdetail);
        
           RestRequest request = new RestRequest();
           RestResponse response = new RestResponse();
           request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
           request.httpMethod = 'GET'; //HTTP Request Type
           RestContext.request = request;
           RestContext.response = response ;             
          
       List<TA_Cls_Web_insertAccount.Response> insertProspectAccount = TA_Cls_Web_insertAccount.insertAccount(newAccountdetaillist );                             
       System.debug('insertProspectAccount2===========>' + insertProspectAccount);    
       Test.stopTest();
   }
  }
  
  public static testMethod void testNotinsertAccount3(){
   //TA_Cls_REST_insertAccounts_Test test = new TA_Cls_REST_insertAccounts_Test();                           
      Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
                User u = new User(Alias = 'standt',Email='standarduser@testorg.com', 
                EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', contactId =testContact.Id,
                LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', 
                UserName='TestUser321@TestClass.com');
      insert u;
       System.runAs(u){
   
            Test.startTest();     
            TA_Cls_Web_insertAccount.Request newAccountdetail = new TA_Cls_Web_insertAccount.Request(); 
            /*newAccountdetail.Phone = '1231231231';
  newAccountdetail.mobilePhone = '0124579631';
            newAccountdetail.email= 'test@insertAccount.com';*/
    newAccountdetail.firstName= 'Test';
            newAccountdetail.lastName = 'Data';            
                       
            List<TA_Cls_Web_insertAccount.Request> newAccountdetaillist = new List<TA_Cls_Web_insertAccount.Request>();
            newAccountdetaillist.add(newAccountdetail);
        
           RestRequest request = new RestRequest();
           RestResponse response = new RestResponse();
           request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
           request.httpMethod = 'GET'; //HTTP Request Type
           RestContext.request = request;
           RestContext.response = response ;             
          
       List<TA_Cls_Web_insertAccount.Response> insertProspectAccount = TA_Cls_Web_insertAccount.insertAccount(newAccountdetaillist );                             
       System.debug('insertProspectAccount2===========>' + insertProspectAccount);    
       Test.stopTest();
   }
  }
  
  
  public static testMethod void testNotinsertAccount4(){
   //TA_Cls_REST_insertAccounts_Test test = new TA_Cls_REST_insertAccounts_Test();                           
      Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
                User u = new User(Alias = 'standt',Email='standarduser@testorg.com', 
                EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', contactId =testContact.Id,
                LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', 
                UserName='TestUser321@TestClass.com');
      insert u;
       System.runAs(u){
   
            Test.startTest();     
            TA_Cls_Web_insertAccount.Request newAccountdetail = new TA_Cls_Web_insertAccount.Request(); 
            newAccountdetail.Phone = 'qrwrjh';
  newAccountdetail.mobilePhone = '0124579631';
            newAccountdetail.email= 'test@insertAccount.com';
    newAccountdetail.firstName= null;
            newAccountdetail.lastName = 'Data';            
                       
            List<TA_Cls_Web_insertAccount.Request> newAccountdetaillist = new List<TA_Cls_Web_insertAccount.Request>();
            newAccountdetaillist.add(newAccountdetail);
        
           RestRequest request = new RestRequest();
           RestResponse response = new RestResponse();
           request.requestURI = '/services/apexrest/getQuoteTemplate/';  //Request URL
           request.httpMethod = 'GET'; //HTTP Request Type
           RestContext.request = request;
           RestContext.response = response ;             
          
       List<TA_Cls_Web_insertAccount.Response> insertProspectAccount = TA_Cls_Web_insertAccount.insertAccount(newAccountdetaillist );                             
       System.debug('insertProspectAccount2===========>' + insertProspectAccount);    
       Test.stopTest();
   }
  }
  
   static void insertRtypeSettings(){
        List<TA_Sobject__c> sobjLst = new List<TA_Sobject__c>(); 
        mpRType = new map<String,String>();
        for(RecordType r : [SELECT Id,name from RecordType WHERE SobjectType = 'Account']){
            mpRType.put(r.Name,r.Id);
        }
        TA_Sobject__c t1 = new TA_Sobject__c(Name = 'Prospect Account Type',Sobject__c = 'Account',
                                             Sobject_Field__c = 'RecordTypeId',Value__c = mpRType.get('Prospect Account Type'));
        sobjLst.add(t1);
        TA_Sobject__c t2 = new TA_Sobject__c(Name = 'Customer Account Type',Sobject__c = 'Account',
                                             Sobject_Field__c = 'RecordTypeId',Value__c = mpRType.get('Customer Account Type'));
        sobjLst.add(t2);
       
        TA_Sobject__c t3 = new TA_Sobject__c(Name = 'Dealer Account Type',Sobject__c = 'Account',
                                            Sobject_Field__c = 'RecordTypeId',Value__c = mpRType.get('Dealer Account Type'));
        sobjLst.add(t3);
       
        insert sobjLst;
        
    }

}