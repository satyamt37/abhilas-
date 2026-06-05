@isTest
public class TA_Cls_Web_searchQuotes_Test{
    static Account prospectAccount;
    static Account prospectAccount1;
    static Account prospectAccount2;
    static Account custAccount;
    static Opportunity prosOpportunity;
    static Opportunity prosOpportunity3;
    static Opportunity custOpportunity;
    static Lead l;
    static User u;
    static Contract_c__c custContract;
    static Asset__c asset; 
    static map<String,String> mpRType;
    static Account acc;
    static Account acct;
    static Lead leadObj;    
    static List<Account> accList;
    static Opportunity opp;
    static Opportunity opp1;
    static Opportunity opp2;
    static List<Opportunity> oppList;
    static OpportunityLineItem oppLI;
    static OpportunityLineItem oppLI1;
    static OpportunityLineItem oppLI2;
    static List<OpportunityLineItem> ListoppLI;
    static Product2 prod;
    static PriceBookEntry priceBE;
    static PriceBook2 priceB;

    static{
       // insertRtypeSettings();
        insertAccount();
        insertOppportunity();
        insertOppportunity1();
        
        insertLead();
        insertProperties();
        insertContract();
        insertAsset();
         
    } 
    
       static void insertOpportunity(){
            Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity; 
            Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
            //Id rtId = AccountRecordTypeInfo.get('Partner Opportunity').getRecordTypeId();
            Id rtId = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
                
           opp= new Opportunity();
           opp.RecordTypeId = rtId;
           opp.Name='QuoteClose';
           opp.CurrencyIsoCode='USD';
           //opp.Account=acc;
           opp.AccountId = acc.Id;
           opp.CloseDate=System.Today();
           opp.Amount=600.00;
           opp.NextStep='Next';
           opp.StageName='Closed Lost';
           opp.ForecastCategoryName='Closed';
           opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
           opp.Description='testing';
           opp.Expiration_Date__c=System.Today();
           opp.LeadSource='Mobile Quote App';
           //insert opp; 
           
           opp1= new Opportunity();
           opp1.RecordTypeId = rtId;
           opp1.Name='QuoteActive';
           opp1.CurrencyIsoCode='USD';
           opp1.Account=acc;
           opp1.AccountId = acc.Id;
           opp1.CloseDate=System.Today()+1;
           opp1.Amount=600.00;
           opp1.NextStep='Next';
           opp1.StageName='Approved';
           opp1.ForecastCategoryName='Best Case';
           opp1.Detailed_Reason_for_Loss__c='DelayInInvoice';
           opp1.Description='Active';
           opp1.LeadSource='Mobile Quote App';
           //insert opp1; 
           
           opp2= new Opportunity();
           opp2.RecordTypeId = rtId;
           opp2.Name='QuoteActive2';
           opp2.CurrencyIsoCode='USD';
           opp2.Account=acc;
           opp2.AccountId = acc.Id;
           opp2.CloseDate=System.Today()+1;
           opp2.Amount=600.00;
           opp2.NextStep='Next';
           opp2.StageName='Abandoned';
           opp2.ForecastCategoryName='Pipeline';
           opp2.Detailed_Reason_for_Loss__c='DelayInInvoice';
           opp2.Description='Win-Win';
           opp2.LeadSource='Mobile Quote App';
           //insert opp2;    
           
           oppList= new List<Opportunity>();
           oppList.add(opp);
           oppList.add(opp1);
           oppList.add(opp2);
           insert oppList;
          
        }
        static void insertProduct(){
            prod= new Product2();           
            //prod.Name='testProd';
            prod.Name='Other Product';
            prod.Family='BACKHOE LOADERS';                   
            insert prod;       
        }
        static void insertPriceBook2(){
           priceB= new PriceBook2();
           priceB.Name='testPrice';
           priceB.isActive = true; 
           insert priceB;           
        }
    
        static void insertPriceBookEntry(){     
         priceBE= new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), Product2Id = prod.Id, UnitPrice = 10000, 
                                IsActive = true, UseStandardPrice = false);
        insert priceBE;                 
        }
        static void insertOpportunityLineItems(){
           oppLI= new OpportunityLineItem();
           oppLI.OpportunityId=opp.Id;
           oppLI.Quantity=600.00;
           oppLI.TotalPrice=100.00;
           oppLI.PricebookEntryId=priceBE.Id;                  
           insert oppLI;
           
            
        }
        
        static void insertOpportunityLineItems1(){
           oppLI1= new OpportunityLineItem();
           oppLI1.OpportunityId=opp1.Id;
           oppLI1.Quantity=600.00;
           oppLI1.TotalPrice=100.00;
           oppLI1.PricebookEntryId=priceBE.Id;                  
           insert oppLI1;
           }
           
           
        static void insertOpportunityLineItems2(){
           oppLI2= new OpportunityLineItem();
           oppLI2.OpportunityId=opp2.Id;
           oppLI2.Quantity=600.00;
           oppLI2.TotalPrice=100.00;
           oppLI2.PricebookEntryId=priceBE.Id;                  
           insert oppLI2;
           }
    
        
   static testMethod void RESTtestgetleads(){
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
         
        
        /*id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c cp=new CP_Properties__c();
        cp.Name='Portal Partner ID';
        cp.value__c=profileId;
        insert cp;*/
        
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName='Dealer Quote';
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        insert prosOpportunity;
            
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            taq.lastActivityDate__c = string.valueof(system.today());
            taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'Specific'; 
            accRequest.searchString = 'New Opportunity';
            accRequest.quoteDetails = taq;
            //accRequest.lastActivityDate__c 
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);
                          
        }
   } 
   
   static testMethod void RESTtestgetleads1(){
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Id prospectRecordTypeId2 = [select Id from RecordType where Name = 'Competitor Account Type' Limit 1].Id;
        prospectAccount2 = new Account();
        prospectAccount2.Name = 'Prospect Test Account1';
        prospectAccount2.RecordTypeId= prospectRecordTypeId2 ;
        prospectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount2.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount2;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
         
        
        /*id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c cp=new CP_Properties__c();
        cp.Name='Portal Partner ID';
        cp.value__c=profileId;
        insert cp;*/
        
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName= 'Closed Won';
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Competitor_Name__c = prospectAccount2.id;
        prosOpportunity.Competitor_Term__c = '0-12 Months';
        prosOpportunity.Competitor_Financial_Product__c = 'Loan / Conditional Sales';
        prosOpportunity.Competitor_Rate__c = 2.34;
       prosopportunity.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
        insert prosOpportunity;
            
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            taq.lastActivityDate__c = string.valueof(system.today());
            taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'Specific'; 
            accRequest.searchString = 'New Opportunity';
            accRequest.quoteDetails = taq;
            //accRequest.lastActivityDate__c 
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);
                          
        }
   }
   
   static testMethod void Allsearchmethod(){        
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName='Dealer Quote';
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        insert prosOpportunity;
    
          
          IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        pq.Opportunity__c = prosOpportunity.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
       
          
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            //taq.lastActivityDate__c = string.valueof(system.today());
            //taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'All'; 
            accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);              
       } 
   } 

       static testMethod void AllsearchmethodDealer(){        
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName='Dealer Quote';
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        insert prosOpportunity;
    
          
          IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        pq.Opportunity__c = prosOpportunity.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
       
          
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Quote_Standard_Portal_User_Permission'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            //taq.lastActivityDate__c = string.valueof(system.today());
            //taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'All'; 
            accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist); 
            
            TA_Cls_Web_searchQuotes.getMessage('Mobile Quote App');
            TA_Cls_Web_searchQuotes.getMessage('Pending');
            TA_Cls_Web_searchQuotes.getMessage('Credit App Initiated');
            TA_Cls_Web_searchQuotes.getMessage(null);
            TA_Cls_Web_searchQuotes.getMessage('');
            
       } 
   } 

   static testMethod void Allsearchmethod11(){        
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Id prospectRecordTypeId22 = [select Id from RecordType where Name = 'Competitor Account Type' Limit 1].Id;
        Account prospectAccount22 = new Account();
        prospectAccount22.Name = 'Prospect Test Account1';
        prospectAccount22.RecordTypeId= prospectRecordTypeId22 ;
        prospectAccount22.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount22.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount22;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName= 'Closed Won';
        //prosOpportunity3.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Competitor_Name__c = prospectAccount22.id;
        prosOpportunity.Competitor_Term__c = '0-12 Months';
        prosOpportunity.Competitor_Financial_Product__c = 'Loan / Conditional Sales';
        prosOpportunity.Competitor_Rate__c = 2.34;
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
       
        Id rtId = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
        prosOpportunity.RecordTypeId = rtId;
        prosOpportunity.LeadSource='Mobile Quote App';
       
       
        insert prosOpportunity;
              
        IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        pq.Opportunity__c = prosOpportunity.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
       
          
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            //taq.lastActivityDate__c = string.valueof(system.today());
            //taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'All'; 
            accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);              
       } 
   } 
   
   static testMethod void AllsearchmethodFail(){        
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                  
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
                            
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'All'; 
            accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);              
       } 
   } 
   
   
   
   
    static testMethod void testSearchAccountSpecific(){
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                 
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
          
          Test.startTest();          

            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            taq.lastActivityDate__c = string.valueof(system.today());
            taq.contract_number__c = '01111';
                 
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'Specific'; 
            //accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);              
         
          /////////////////////
            TA_Quotes__c  taq1 = new TA_Quotes__c();
            taq1.contract_number__c ='';
            taq1.serial_number__c='123';
            TA_Cls_Web_searchQuotes.Request accRequest1 = new TA_Cls_Web_searchQuotes.Request();
            accRequest1.searchType = 'Specific'; 
            //accRequest.searchString = 'Test';
            accRequest1.quoteDetails = taq1;
            
            JsonMsg=JSON.serialize(accRequest1);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist1= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist1.add(accRequest1);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist1);  
            /////////////////////
             TA_Quotes__c  taq2 = new TA_Quotes__c();
            taq2.contract_number__c ='';
            taq2.serial_number__c='';
            taq2.customername__c='';
            taq2.Phone__c='';
            taq2.Email__c='';
            taq2.contact_name__c ='';
            
            TA_Cls_Web_searchQuotes.Request accRequest2 = new TA_Cls_Web_searchQuotes.Request();
            accRequest2.searchType = 'Specific'; 
            //accRequest.searchString = 'Test';
            accRequest2.quoteDetails = taq2;
            
            JsonMsg=JSON.serialize(accRequest2);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist2= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist2.add(accRequest2);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist2);            
         
          
        Test.stopTest();
    }
}      
   
   
   static testMethod void quicksearchmethod(){
       CP_TestData.addPortalManagerOverageIDForTests();
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'NewOpportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName='Dealer Quote';
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        insert prosOpportunity;
            
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                             
            
            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
          
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'Quick'; 
            accRequest.searchString = 'NewOpportunity';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
              TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist); 
                      
         }   
   } 
   
    static void insertAccount(){
        //insert prospect account
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Tim kantor';
        prospectAccount.Customer_Contact_Phone__c= '231341';
        prospectAccount.Account_Country__C = 'US';
        
        insert prospectAccount;
        
        //insert customer Account
        
        Id custRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        
        custAccount= new Account();
        custAccount.Name = 'Customer Test Account';
        custAccount.RecordTypeId= custRecordTypeId ;
        custAccount.Customer_Contact_Name__c = 'kim karry';
        custAccount.Account_Country__C = 'US';
        
        insert custAccount;
        
        Id dealerRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        
        Account dealerAccount= new Account();
        dealerAccount.Name = 'Dealer Test Account';
        dealerAccount.RecordTypeId= dealerRecordTypeId ;
        dealerAccount.Customer_Contact_Name__c = 'Jomy';
        dealerAccount.Account_Country__C = 'US';
        
        insert dealerAccount;           
    }
    
    static void insertOppportunity(){
                        
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= custAccount.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName= 'Dealer Quote';
        //prosOpportunity3.ownerid= u.id;
       
        
        insert prosOpportunity;
      
    }
    
    static void insertOppportunity1(){
        
        Id prospectRecordTypeId22 = [select Id from RecordType where Name = 'Competitor Account Type' Limit 1].Id;
        Account prospectAccount22 = new Account();
        prospectAccount22.Name = 'Prospect Test Account1';
        prospectAccount22.RecordTypeId= prospectRecordTypeId22 ;
        prospectAccount22.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount22.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount22;
        
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= custAccount.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName= 'Closed Won';
        //prosOpportunity3.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Competitor_Name__c = prospectAccount22.id;
        prosOpportunity.Competitor_Term__c = '0-12 Months';
        prosOpportunity.Competitor_Financial_Product__c = 'Loan / Conditional Sales';
        prosOpportunity.Competitor_Rate__c = 2.34;
        prosOpportunity.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
        insert prosOpportunity;
               
    }
    
     
       static void insertAsset(){
        asset = new Asset__c();
        asset.Name = 'AS0001';
        asset.serialNumber__c = 'AS0001';
        asset.Account__c = custAccount.Id;        
        insert asset;
    }
    
      static void insertLead(){
        l = new Lead();
        l.FirstName='Katty';
        l.LastName='Kan';
        l.Company='Finance Ltd';
        l.email='test@lead.com';
        l.phone='6743920217';
        l.mobilePhone='9988776611';
        l.city='Columbus';
        l.state='Ohio';
        l.country='US';
        l.Status='Open';
        l.Dealer_Name__c = prospectAccount.Id;
        
        insert l;
    }
    
       static void insertProperties(){
        ///Get the profile id for 'FPD-Dealer Partner'
        id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id;//kjhb 6/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c properties = new CP_Properties__c();
        properties.Name = 'Dealer Logged-In Profile ID';//kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        properties.value__c = profileId;
        insert properties;
        
        //Insert CP_Properties Portal Manager Overage ID 
        
        id prId = [select id from profile where Name = 'FPD-Portal Manager Overage'].id;
        CP_Properties__c prop = new CP_Properties__c();
        prop.Name = 'Portal Manager Overage ID';
        prop.value__c = prId;
        insert prop; 
    }
    
     static void insertContract(){
        custContract = new contract_c__c();
        custContract.Name = '01111';
        custContract.Account__c = custAccount.Id;        
        insert custContract;
    }
    
     static testMethod void Allsearchmethod12(){        
        
         Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type' Limit 1].Id;
        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId= prospectRecordTypeId ;
        prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount;
        
        Id prospectRecordTypeId1 = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        prospectAccount1 = new Account();
        prospectAccount1.Name = 'Prospect Test Account1';
        prospectAccount1.RecordTypeId= prospectRecordTypeId1 ;
        prospectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount1.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount1;
        
        Id prospectRecordTypeId22 = [select Id from RecordType where Name = 'Competitor Account Type' Limit 1].Id;
        Account prospectAccount22 = new Account();
        prospectAccount22.Name = 'Prospect Test Account1';
        prospectAccount22.RecordTypeId= prospectRecordTypeId22 ;
        prospectAccount22.Customer_Contact_Name__c = 'Jim Thomas';
        prospectAccount22.Account_Country__C = 'US';
       // prospectAccount.ownerid= u.id;
        insert prospectAccount22;
        
        Contact con= new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert con;
        
        //Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type' Limit 1].Id;
        u = new User(Alias = 'standt', contactId =con.Id , Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
                
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID= prospectAccount1.Id;
        prosOpportunity.CloseDate=System.Today()+10;
        prosOpportunity.StageName= 'Approved';
        //prosOpportunity3.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Competitor_Name__c = prospectAccount22.id;
        prosOpportunity.Competitor_Term__c = '0-12 Months';
        prosOpportunity.Competitor_Financial_Product__c = 'Loan / Conditional Sales';
        prosOpportunity.Competitor_Rate__c = 2.34;
        prosOpportunity.ownerid= u.id;
        prosOpportunity.Dealer__c = prospectAccount.Id;
        prosOpportunity.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
       
         Id rtId = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
        prosOpportunity.RecordTypeId = rtId;
        prosOpportunity.LeadSource='Mobile Quote App';
       
       
        insert prosOpportunity;
              
        IST__SuperTRUMP_Pricing_Quote__c pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        pq.Opportunity__c = prosOpportunity.id;
        pq.IST_APR__c = 234;
        pq.IST__Balloon__c = 34;
        pq.CIS_Overpayment_Rate__c = 4.3;
        pq.IST__Cost__c = 2323;
        pq.IST_Customer_Rate__c = 3.2;
        pq.Discount_Amount__c = 234;
        pq.IST_Discount_Rate__c = 3.2;
        pq.IST__IRR_NPT__c  = 5.4;
        pq.Net_Financed_Amount__c = 34356;    
        pq.IST__Payment__c = 2345;
        pq.IST__Payment_Timing__c = 'Advance';
        pq.IST__Periodicity__c = 'Monthly'; 
        pq.IST_Standard_Rate__c = 7.2; 
        pq.Annual_Flat_Interest_Rate__c=3.032;
        pq.IST__Payment_Timing__c='20';
        //pq.Discount_Amount__c='100';
        pq.Hourly_Equivalent__c=20;
        pq.Total_Interest_Paid__c=100;
        pq.IST_Option__c='50';
        pq.IST__Residual__c=100;
        
        
        //pq.IST__Payment_Timing__c='Arrears';
        insert pq;
       
          
        System.runAs(u){
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Admin_Permissions'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id );  
                               
            


            List<TA_Quotes__c> closedQuoteList = new List<TA_Quotes__c>();
            for(TA_Quotes__c cq: closedQuoteList){            
                cq.QuoteName__c='QuoteClose';
                cq.Description__c='Win-Win';
                cq.QuoteStage__c='Closed Won'; 
                closedQuoteList.add(cq);           
            }
            
            List<TA_actQuotes__c> activeQuoteList= new List<TA_actQuotes__c>();
            for(TA_actQuotes__c aq: activeQuoteList){
                aq.actId__c=acc.Id;
                aq.actQuoteName__c='QuoteActive';
                aq.actDescription__c='Active';
                aq.actQuoteStage__c='Open';
            }
            
            TA_Quotes__c  taq = new TA_Quotes__c();
            //taq.lastActivityDate__c = string.valueof(system.today());
            //taq.contract_number__c = '01111';
            //taq.actId__c=acc.Id;
            //taq.actId__c=acc.Id;
            //taq.actQuoteName__c='QuoteActive';
            //taq.actDescription__c='Active';
            //taq.actQuoteStage__c='Open';
                
            TA_Cls_Web_searchQuotes.Request accRequest = new TA_Cls_Web_searchQuotes.Request();
            accRequest.searchType = 'All'; 
            accRequest.searchString = 'Test';
            accRequest.quoteDetails = taq;
            
            String JsonMsg=JSON.serialize(accRequest);
            
            List<TA_Cls_Web_searchQuotes.Request> accRequestlist= new List<TA_Cls_Web_searchQuotes.Request>();
            accRequestlist.add(accRequest);  
            
            TA_Cls_Web_searchQuotes.searchQuotes(accRequestlist);              
       } 
   } 
      
}