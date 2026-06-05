@isTest
public class TA_Cls_Web_getAccounts_Test{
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
        //setting up Account
        insertAccount();
        insertLead();             
        insertProperties();       
    }
    static void insertAccount(){
           acc= new Account();
           acc.Name='testDealer';
           acc.CurrencyIsoCode='USD';
           acc.Phone='4564564566';
           acc.Customer_Contact_Name__c='John Sinha';
           acc.BillingState='Ohio';
           acc.BillingCity='Columbus';
           acc.BillingCountry='US';
           acc.BillingPostalCode='1666';
           acc.Customer_Contact_Phone__c='9999966666';
           acc.Contact_Email__c='test@abc.com';
           acc.Account_Plan_Last_modified__c=System.Now();           

           acct= new Account();
           acct.Name='testDealer1';
           acct.CurrencyIsoCode='USD';
           acct.Phone='9555555555';
           acct.Customer_Contact_Name__c='Jim Kerry';
           acct.BillingState='Ohio';
           acct.BillingCity='Columbus';
           acct.BillingCountry='US';
           acct.BillingPostalCode='165656';
           acct.Customer_Contact_Phone__c='999995555';
           acct.Contact_Email__c='test1@abc.com';
           acct.Account_Plan_Last_modified__c=System.Now();           
                      
           accList= new List<Account>();
           accList.add(acc);
           accList.add(acct);
           insert accList;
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
         
       static void insertLead(){
           leadObj= new Lead();
           //leadObj.Name='mish';
           leadObj.FirstName='Try';
           leadObj.LastName='ToTrade';
           leadObj.Company='Final';
           leadObj.email='test@lead.com';
           leadObj.phone='6743920217';
           leadObj.mobilePhone='9988776611';
           leadObj.city='Columbus';
           leadObj.state='Ohio';
           leadObj.country='US';
           leadObj.Status='Open';
           leadObj.Disqual_Reason__c='Rate';  
           leadObj.LeadSource='Eloqua';
           
           insert leadObj;       
        } 
        
         static void insertOpportunity(){
          Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity; 
    Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
    Id rtId = AccountRecordTypeInfo.get('Partner Opportunity').getRecordTypeId();                          

           opp= new Opportunity();
           opp.RecordTypeId = rtId;
           opp.Name='QuoteClose';
           opp.currencyisocode= acc.CurrencyIsoCode;
           //opp.CurrencyIsoCode='USD';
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
             opp.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
           //insert opp; 
           
           opp1= new Opportunity();
           opp1.RecordTypeId = rtId;
           opp1.Name='QuoteActive';
           opp1.CurrencyIsoCode= acc.CurrencyIsoCode;
           opp1.Account=acc;
           opp1.AccountId = acc.Id;
           opp1.CloseDate=System.Today()+1;
           opp1.Amount=600.00;
           opp1.NextStep='Next';
           opp1.StageName='Approved';
           opp1.ForecastCategoryName='Best Case';
           opp1.Detailed_Reason_for_Loss__c='DelayInInvoice';
           opp1.Description='Active';
             opp1.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
           //insert opp1; 
           
           opp2= new Opportunity();
           opp2.RecordTypeId = rtId;
           opp2.Name='QuoteActive2';
           opp2.CurrencyIsoCode=acc.CurrencyIsoCode;
           opp2.Account=acc;
           opp2.AccountId = acc.Id;
           opp2.CloseDate=System.Today()+1;
           opp2.Amount=600.00;
           opp2.NextStep='Next';
           opp2.StageName='Abandoned';
           opp2.ForecastCategoryName='Pipeline';
           opp2.Detailed_Reason_for_Loss__c='DelayInInvoice';
           opp2.Description='Win-Win';
             opp2.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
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
           
           /*oppLI1= new OpportunityLineItem();
           oppLI1.OpportunityId=opp1.Id;
           oppLI1.Quantity=600.00;
           oppLI1.TotalPrice=100.00;
           oppLI1.PricebookEntryId=priceBE.Id;                  
           //insert oppLI1;
           
           oppLI2= new OpportunityLineItem();
           oppLI2.OpportunityId=opp2.Id;
           oppLI2.Quantity=600.00;
           oppLI2.TotalPrice=100.00;
           oppLI2.PricebookEntryId=priceBE.Id;                  
           //insert oppLI2;
           
           ListoppLI=new list<OpportunityLineItem>();
           ListoppLI.add(oppLI);
           ListoppLI.add(oppLI1);
           ListoppLI.add(oppLI1);
           insert ListoppLI;*/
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
    
    static testMethod void RESTtestgetAccounts(){
               CP_TestData.addPortalManagerOverageIDForTests();


        //setting up Opportunity
        insertOpportunity();
        //setting up PRoduct
        insertProduct(); 
        //setting up PriceBook2
        insertPriceBook2();
        //setting up PriceBook
        insertPriceBookEntry();
        //setting up OpportunityLineItems
        insertOpportunityLineItems();
        insertOpportunityLineItems1();
        insertOpportunityLineItems2(); 
 
        TA_Cls_Web_getAccounts.Request accRequest= new TA_Cls_Web_getAccounts.Request();
        accRequest.AccountId=acc.Id; 
        
        String JsonMsg=JSON.serialize(accRequest);
        
        List<TA_Cls_Web_getAccounts.Request> accRequestlist= new List<TA_Cls_Web_getAccounts.Request>();
        accRequestlist.add(accRequest);  
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
         
        request.requestURI = '/services/apexrest/getMerchPrograms/';  //Request URL
        request.httpMethod = 'POST'; //HTTP Request Type
        request.requestBody = Blob.valueof(JsonMsg);      
        RestContext.request = request;
        RestContext.response= response;
        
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
        
        List<TA_Products__c> equip= new List<TA_Products__c>();
        //equip=accResponseObj.Equipment;
        for(TA_Products__c eq: equip){            
            eq.family__c='BACKHOE LOADERS';
            eq.model__c='424D';            
        }  
        
        List<TA_Cls_Web_getAccounts.Response> accResponseObjlist=TA_Cls_Web_getAccounts.getAccountDetails(accRequestlist);
        for(TA_Cls_Web_getAccounts.Response accResponseObj:accResponseObjlist){
            //System.assertEquals(accResponseObj.success,false);
            System.assertEquals(accResponseObj.success,true);        
            /*System.assertEquals(accResponseObj.Company,'testDealer');
            System.assertEquals(accResponseObj.Phone,'4564564566');
            System.assertEquals(accResponseObj.firstName,'John');
            System.assertEquals(accResponseObj.billingState,'Ohio');
            System.assertEquals(accResponseObj.billingCity,'Columbus'); 
            System.assertEquals(accResponseObj.Country,'US');
            System.assertEquals(accResponseObj.PostalCode,'1666');
            System.assertEquals(accResponseObj.mobilePhone,'9999966666');
            System.assertEquals(accResponseObj.email,'test@abc.com');   */   
        }
   }
   
   static testMethod void RESTtestgetAccounts1(){
              CP_TestData.addPortalManagerOverageIDForTests();

        //setting up PRoduct
        insertProduct(); 
        //setting up PriceBook2
        insertPriceBook2();
        //setting up PriceBook
        insertPriceBookEntry();
        //setting up OpportunityLineItems
        /*insertOpportunityLineItems();
        insertOpportunityLineItems1();
        insertOpportunityLineItems2();*/ 
 
        TA_Cls_Web_getAccounts.Request accRequest= new TA_Cls_Web_getAccounts.Request();
        accRequest.AccountId=acc.Id; 
        
        String JsonMsg=JSON.serialize(accRequest);
        
        List<TA_Cls_Web_getAccounts.Request> accRequestlist= new List<TA_Cls_Web_getAccounts.Request>();
        accRequestlist.add(accRequest);  
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
         
        request.requestURI = '/services/apexrest/getMerchPrograms/';  //Request URL
        request.httpMethod = 'POST'; //HTTP Request Type
        request.requestBody = Blob.valueof(JsonMsg);      
        RestContext.request = request;
        RestContext.response= response;
        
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
        
        List<TA_Products__c> equip= new List<TA_Products__c>();
        //equip=accResponseObj.Equipment;
        for(TA_Products__c eq: equip){            
            eq.family__c='BACKHOE LOADERS';
            eq.model__c='424D';            
        }  
        
        List<TA_Cls_Web_getAccounts.Response> accResponseObjlist=TA_Cls_Web_getAccounts.getAccountDetails(accRequestlist);
        for(TA_Cls_Web_getAccounts.Response accResponseObj:accResponseObjlist){
            //System.assertEquals(accResponseObj.success,false);
            System.assertEquals(accResponseObj.success,true);                
        }
  
       
           Account acc1= new Account();
           acc1.Name='testDealer';
           acc1.CurrencyIsoCode=acc1.CurrencyIsoCode;
           acc1.Phone='4564564566';
           acc1.Customer_Contact_Name__c='John';           
           insert acc1;
              
        accRequest.AccountId=acc1.Id; 
        accRequestlist.add(accRequest);
        accResponseObjlist=TA_Cls_Web_getAccounts.getAccountDetails(accRequestlist);      
   }      
   static testMethod void RESTtestgetleads(){
       CP_TestData.addPortalManagerOverageIDForTests();
        
        //setting up Opportunity
        insertOpportunity();
        //setting up PRoduct
        insertProduct(); 
        //setting up PriceBook2
        insertPriceBook2();
        //setting up PriceBook
        insertPriceBookEntry();
        //setting up OpportunityLineItems
        insertOpportunityLineItems(); 

        
        
        TA_Cls_Web_getAccounts.Request accRequest= new TA_Cls_Web_getAccounts.Request();
        accRequest.AccountId=leadObj.Id;   
        
        String JsonMsg=JSON.serialize(accRequest);
        
        List<TA_Cls_Web_getAccounts.Request> accRequestlist= new List<TA_Cls_Web_getAccounts.Request>();
        accRequestlist.add(accRequest);  
        
        RestRequest request = new RestRequest();
        RestResponse response = new RestResponse();
         
        request.requestURI = '/services/apexrest/getMerchPrograms/';  //Request URL
        request.httpMethod = 'POST'; //HTTP Request Type
        request.requestBody = Blob.valueof(JsonMsg);      
        RestContext.request = request;
        RestContext.response= response;
            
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
        
         List<TA_Cls_Web_getAccounts.Response> accResponseObj=TA_Cls_Web_getAccounts.getAccountDetails(accRequestlist); 
        
   }  
}