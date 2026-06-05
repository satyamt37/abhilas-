@IsTest
public class TA_Cls_Web_saveQuote_UT {

 static Account acc1;
 static Opportunity opp;
 static OpportunityLineItem oppIL;
 static IST__SuperTRUMP_Pricing_Quote__c pq;
 static Product2 prod;
 static PricebookEntry pbe;
 static IST__SuperTRUMP_Template__c TT;
 static TA_QuoteTemplate__c QT;
 static TA_QuoteDetails__c QD;
 static TA_Products__c PR1;
 static TA_merchandisePrograms__c MP1;
 static Lead l1;

 @isTest
 static void myTest11() {

 CP_testData.addPortalManagerOverageIDForTests();

 Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];

 User u = new User(
 Alias = 'standt',
 Email='standarduser@testorg.com', 
 EmailEncodingKey='UTF-8',
 LastName='TestClassUser',
 LanguageLocaleKey='en_US', 
 LocaleSidKey='en_US',
 ProfileId = p.Id, 
 TimeZoneSidKey='America/Los_Angeles',
 UserName='TestClassUser@TestClass.com',
 FederationIdentifier='abc'
 );
 insert u;

 CP_Properties__c cp = new CP_Properties__c(
 Name = 'Dealer Logged-In Profile ID',
 value__c = '00eF0000001IUBO'
 );
 insert cp;

 insertAccount();
 insertOppportunity();
 insertProduct2();
 pricebook();
 oppLineItem();
 insertPricingQuote();
 insertTrumpTemplate();
 insertQuoteDetails();
 insertPR1();
 insertMP1();
 insertLead();

 
 TA_Cls_Web_saveQuote.Request req1 = buildRequest(acc1.Id, opp.Id);
 List<TA_Cls_Web_saveQuote.Request> reqList = new List<TA_Cls_Web_saveQuote.Request>{ req1 };
 List<TA_Cls_Web_saveQuote.Response> resList = TA_Cls_Web_saveQuote.createQuote(reqList);

 
 TA_Cls_Web_saveQuote.Request req2 = buildRequest(l1.Id, null);
 reqList = new List<TA_Cls_Web_saveQuote.Request>{ req2 };
 resList = TA_Cls_Web_saveQuote.createQuote(reqList);

 
 TA_Cls_Web_saveQuote.Request req3 = buildRequest(acc1.Id, null);
 reqList = new List<TA_Cls_Web_saveQuote.Request>{ req3 };
 resList = TA_Cls_Web_saveQuote.createQuote(reqList);

 
 System.runAs(u){
 TA_Cls_Web_saveQuote.deleteSuperTrumpPrcngQuotes(opp.Id);
 TA_Cls_Web_saveQuote.deleteOpportunityProducts(opp.Id);
 }
 }

 
 private static TA_Cls_Web_saveQuote.Request buildRequest(Id acctId, Id oppIdVal){
 TA_Cls_Web_saveQuote.Request r = new TA_Cls_Web_saveQuote.Request();
 r.accountId = acctId;
 r.oppId = oppIdVal;
 r.expirationDate='2000-02-12';
 r.downPayment='0';
 r.physicalDamageInsurance='test';
 r.SkipMonthsPayment='test,test';
 r.tax1='test'; r.tax2='test'; r.tax3='test';
 r.additionalCosts='test';
 r.additionalFees='test';
 r.nonFinanceableFees='test';
 r.nonFinanceableCosts='test';
 r.dealerSpecificTax1='test'; r.dealerSpecificTax2='test'; r.dealerSpecificTax3='test';
 r.SkipMonthsInterest='test,test';
     r.quoteCurrency='USD';

 r.quoteName='test';
 r.quotes = new List<TA_QuoteDetails__c>{ QD };
 r.products = new List<TA_Products__c>{ PR1 };
 r.merchandisePrograms = new List<TA_merchandisePrograms__c>{ MP1 };
 r.dealerSpecificAdditionalFees = '2';
 r.dealerSpecificAdditionalCosts = '2';
 r.dealerSpecificNonFinanceableFees = '2';
 r.dealerSpecificNonFinanceableCosts = '2';
 r.NonFinancedFee2 = '2';
 r.NonFinancedTax1 ='2';
 r.NonFinancedTax2 = '2';
 r.gracePeriod = '2';
 r.downPayment = '2%';
 return r;
 }

 static testmethod void myTest101()
{
     CP_testData.addPortalManagerOverageIDForTests();
Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
       
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='ja', 
                     LocaleSidKey='ja_JP', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestClassUser@TestClass.com', FederationIdentifier='abc');
        insert u;
        
        CP_Properties__c cp=new CP_Properties__c();
        cp.Name='Dealer Logged-In Profile ID';//kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        cp.value__c='00eF0000001IUBO';
        insert cp;
        
insertAccount();
 insertOppportunity();
 insertProduct2();
 pricebook();
 oppLineItem();
 insertPricingQuote();
 insertTrumpTemplate();
 insertQuoteDetails();
 insertPR1();
 insertMP1();
 insertLead();

TA_Cls_Web_saveQuote.Request r1= new TA_Cls_Web_saveQuote.Request();
r1.accountId=acc1.id;
r1.oppId=opp.id;
r1.expirationDate='2000-02-12';
r1.downPayment = '0';
r1.physicalDamageInsurance = 'test';
r1.SkipMonthsPayment = 'test,test';
r1.tax1= 'test';
r1.tax2= 'test';
r1.tax3= 'test';
r1.additionalCosts= 'test';
r1.additionalFees= 'test';
r1.nonFinanceableFees= 'test';
r1.nonFinanceableCosts= 'test';
r1.dealerSpecificTax1= 'test';
r1.dealerSpecificTax2= 'test';
r1.dealerSpecificTax3= 'test';

r1.nonFinanceableFees= 'test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.quoteName = 'test';


r1.quotes = new List<TA_QuoteDetails__c>();
r1.quotes.add(QD);
r1.products = new List<TA_Products__c>();
r1.products.add(PR1);
r1.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r1.merchandisePrograms.add(MP1);
list<TA_Cls_Web_saveQuote.Request> r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r1);
list<TA_Cls_Web_saveQuote.response> tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);

TA_Cls_Web_saveQuote.Request r21= new TA_Cls_Web_saveQuote.Request();
r21.accountId=l1.id;
r21.oppId=null;
r21.expirationDate='2000-02-12';
r21.downPayment = '0';
r21.physicalDamageInsurance = 'test';
r21.SkipMonthsPayment = 'test,test';
r21.tax1= 'test';
r21.tax2= 'test';
r21.tax3= 'test';
r21.additionalCosts= 'test';
r21.additionalFees= 'test';
r21.nonFinanceableFees= 'test';
r21.nonFinanceableCosts= 'test';
r21.dealerSpecificTax1= 'test';
r21.dealerSpecificTax2= 'test';
r21.dealerSpecificTax3= 'test';
r21.quoteName = 'test';
r21.quoteCurrency='USD';
r21.nonFinanceableFees= 'test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';


r21.quotes = new List<TA_QuoteDetails__c>();
r21.quotes.add(QD);
r21.products = new List<TA_Products__c>();
r21.products.add(PR1);
r21.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r21.merchandisePrograms.add(MP1);
r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r21);
tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);
TA_Cls_Web_saveQuote.Request r2= new TA_Cls_Web_saveQuote.Request();
r2.accountId=acc1.id;
r2.oppId=null;
r2.expirationDate='2000-02-12';
r2.downPayment = '0';
r2.physicalDamageInsurance = 'test';
r2.SkipMonthsPayment = 'test,test';
r2.tax1= 'test';
r2.tax2= 'test';
r2.tax3= 'test';
    r2.quoteCurrency='USD';

r2.quoteName = 'test';
r2.additionalCosts= 'test';
r2.additionalFees= 'test';
r2.nonFinanceableFees= 'test';
r2.nonFinanceableCosts= 'test';
r2.dealerSpecificTax1= 'test';
r2.dealerSpecificTax2= 'test';
r2.dealerSpecificTax3= 'test';

r2.nonFinanceableFees= 'test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';


r2.quotes = new List<TA_QuoteDetails__c>();
r2.quotes.add(QD);
r2.products = new List<TA_Products__c>();
r2.products.add(PR1);
r2.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r2.merchandisePrograms.add(MP1);
r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r2);
tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);
}

static testmethod void myTest10()
{
     CP_testData.addPortalManagerOverageIDForTests();
Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
       
        User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
                     EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                     LocaleSidKey='en_US', ProfileId = p.Id, 
                     TimeZoneSidKey='America/Los_Angeles', UserName='TestClassUser@TestClass.com', FederationIdentifier='abc');
        insert u;
        
        CP_Properties__c cp=new CP_Properties__c();
        cp.Name='Dealer Logged-In Profile ID';//kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        cp.value__c='00eF0000001IUBO';
        insert cp;
        
insertAccount();
 insertOppportunity();
 insertProduct2();
 pricebook();
 oppLineItem();
 insertPricingQuote();
 insertTrumpTemplate();
 insertQuoteDetails();
 insertPR1();
 insertMP1();
 insertLead();

TA_Cls_Web_saveQuote.Request r1= new TA_Cls_Web_saveQuote.Request();
r1.accountId=acc1.id;
r1.oppId=opp.id;
r1.expirationDate='2000-02-12';
r1.downPayment = '0';
r1.physicalDamageInsurance = 'test';
r1.SkipMonthsPayment = 'test,test';
r1.tax1= 'test';
r1.tax2= 'test';
r1.tax3= 'test';
r1.additionalCosts= 'test';
r1.additionalFees= 'test';
r1.nonFinanceableFees= 'test';
r1.nonFinanceableCosts= 'test';
r1.dealerSpecificTax1= 'test';
r1.dealerSpecificTax2= 'test';
r1.dealerSpecificTax3= 'test';

r1.nonFinanceableFees= 'test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.SkipMonthsInterest = 'test,test';
r1.quoteName = 'test';


r1.quotes = new List<TA_QuoteDetails__c>();
r1.quotes.add(QD);
r1.products = new List<TA_Products__c>();
r1.products.add(PR1);
r1.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r1.merchandisePrograms.add(MP1);
list<TA_Cls_Web_saveQuote.Request> r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r1);
list<TA_Cls_Web_saveQuote.response> tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);

TA_Cls_Web_saveQuote.Request r21= new TA_Cls_Web_saveQuote.Request();
r21.accountId=l1.id;
r21.oppId=null;
r21.expirationDate='2000-02-12';
r21.downPayment = '0';
r21.physicalDamageInsurance = 'test';
r21.SkipMonthsPayment = 'test,test';
r21.tax1= 'test';
r21.tax2= 'test';
r21.tax3= 'test';
r21.additionalCosts= 'test';
r21.additionalFees= 'test';
r21.nonFinanceableFees= 'test';
r21.nonFinanceableCosts= 'test';
r21.dealerSpecificTax1= 'test';
r21.dealerSpecificTax2= 'test';
r21.dealerSpecificTax3= 'test';
r21.quoteName = 'test';
r21.quoteCurrency='USD';
r21.nonFinanceableFees= 'test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';
r21.SkipMonthsInterest = 'test,test';


r21.quotes = new List<TA_QuoteDetails__c>();
r21.quotes.add(QD);
r21.products = new List<TA_Products__c>();
r21.products.add(PR1);
r21.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r21.merchandisePrograms.add(MP1);
r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r21);
tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);
TA_Cls_Web_saveQuote.Request r2= new TA_Cls_Web_saveQuote.Request();
r2.accountId=acc1.id;
r2.oppId=null;
r2.expirationDate='2000-02-12';
r2.downPayment = '0';
r2.physicalDamageInsurance = 'test';
r2.SkipMonthsPayment = 'test,test';
r2.tax1= 'test';
r2.tax2= 'test';
r2.tax3= 'test';
    r2.quoteCurrency='USD';

r2.quoteName = 'test';
r2.additionalCosts= 'test';
r2.additionalFees= 'test';
r2.nonFinanceableFees= 'test';
r2.nonFinanceableCosts= 'test';
r2.dealerSpecificTax1= 'test';
r2.dealerSpecificTax2= 'test';
r2.dealerSpecificTax3= 'test';

r2.nonFinanceableFees= 'test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';
r2.SkipMonthsInterest = 'test,test';


r2.quotes = new List<TA_QuoteDetails__c>();
r2.quotes.add(QD);
r2.products = new List<TA_Products__c>();
r2.products.add(PR1);
r2.merchandisePrograms = new List<TA_merchandisePrograms__c>();
r2.merchandisePrograms.add(MP1);
r1111= new list<TA_Cls_Web_saveQuote.Request>();
r1111.add(r2);
tempres= new list<TA_Cls_Web_saveQuote.Response>();
tempres=TA_Cls_Web_saveQuote.createQuote(r1111);
}

 static void insertAccount(){  
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD';
        
        insert acc1;  
    }
    
    static void insertLead(){  
        
        l1=new Lead();
        l1.CurrencyIsoCode='USD';
        l1.LastName = 'test';
        l1.Company = 'test';
        l1.Accounts_Name__c = acc1.Id;
        insert l1;  
    }
    
    
      static void insertOppportunity(){
        opp= new Opportunity();
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer_specific_Additional_Fees__c='100';
        insert opp;
    }
    
    static void oppLineItem(){
        oppIL = new OpportunityLineItem();
        oppIL.OpportunityId = opp.Id;
        oppIL.PricebookEntryId=pbe.Id;
        oppIL.Quantity=100;
        oppIL.TotalPrice=100;
        insert oppIL;
    }
    
    static void pricebook(){
        Id pb = Test.getStandardPricebookId();
        pbe = new PricebookEntry();
        pbe.Pricebook2Id = pb;
        pbe.Product2Id = prod.Id;
        pbe.UnitPrice = 100;
        pbe.IsActive = true;
        pbe.CurrencyIsoCode='USD';
        pbe.UseStandardPrice = false;

        insert pbe;
    }
     Static void insertPricingQuote(){
     
        pq = new  IST__SuperTRUMP_Pricing_Quote__c();
        pq.IST__FinanceType__c = 'Loan';
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        pq.put(opportunityField,opp.Id);
        //pq.Opportunity__c = opp.id;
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
          
        insert pq;
 }
   static void insertproduct2(){  
        prod=new product2(); 
        prod.Name = 'test';
       prod.ProductCode ='NCE1';
        prod.isActive = true;
        prod.Family = 'test';
        prod.Residual_Forty_Eight__c = 10;
        prod.Residual_Sixty__c = 60;
        prod.Residual_Thirty_Six__c =36;
        prod.Residual_Twelve__c = 12;
        prod.Residual_Twenty_Four__c =24;
        prod.PRODUCT_EXT_ID__c = 'abs123';
       prod.VMT_Asset_Id__c ='VMT123213';
       
             
       
        insert prod;  
    }
    
 Static void insertTrumpTemplate(){
        TT = new IST__SuperTRUMP_Template__c();
        TT.Name='Loan';
        TT.IsActive__c=true;
        insert TT;
 }
 
 Static void insertPR1(){
     PR1 = new TA_Products__c();
     PR1.Family__c = 'test';
     PR1.Name = 'test';
     PR1.model__c = 'test';
     PR1.Quote_Type__c='Equipment Purchase';
     insert PR1;
 }
 
 
  Static void insertMP1(){
     MP1 = new TA_merchandisePrograms__c();
     MP1.gcssProgramCode__c = 'test';
     MP1.Name = 'test';

     insert MP1;
 }
 
 Static void insertQuoteDetails(){
        QD = new TA_QuoteDetails__c();
        QD.Name = 'New Opportunity';
        QD.quoteSendEmail__c = true;
        QD.QuoteMerchandisingDiscount__c = '2';
        QD.QuoteNetFinancedAmount__c = '3';
        QD.quoteTerm__c = '4';
        QD.quoteAPRUK__c = '3%';
        QD.quoteCISOvrPymntRate__c = '5%';
        QD.quotecustRate__c = '2%';
        QD.quoteMiddleEastRate__c = '2%';
        QD.quoteMiddleEastRedRate__c = '3%';
        QD.quotePayment__c = '2';
        QD.quoteBalloonPymnt__c = '2';
        QD.quoteResidualVal__c = '2';
        QD.quoteStdRate__c = '3%';
        QD.quoteHrlyPymnt__c = '4';
        QD.quoteWeeklyPymnt__c = '3';
        QD.quoteTotalinterestPaid__c = '3';
        QD.quoteAnnualFlatRate__c = '3%';
        QD.quoteDealerDiscount__c = '3';
        QD.quoteType__c = 'Loan';
        QD.finalQuote__c = 'Final';
        QD.paywithCtax__c = '2';
        QD.NewTransactionState__c ='12312321313';
        QD.QuoteNetFinancedAmountLoan__c = '2';
        QD.QuoteNetFinancedAmountLease__c = '2';
      insert QD;
       
 }

}