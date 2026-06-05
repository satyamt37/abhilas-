@IsTest(SeeAllData=false)
public class TA_Cls_Web_saveQuoteTemplate_UT {
    static Account acc;
    static List<TA_QuoteTemplate__c> newQuoteTemplateList = new List<TA_QuoteTemplate__c>();
    static TA_QuoteTemplate__c newQuoteTemplate;
    static Product2 prod;
    static List<Product2> prodlist = new List<Product2>();
    static TA_merchandisePrograms__c merchProgram;
    static list<TA_merchandisePrograms__c> merchProgramList;
    static TA_Country__c  countr;
    //public TA_Products__c[]  prod;
    @TestSetup
    static void setupTestData(){
         insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW');
        insert new CP_Properties__c(name = 'Dealer RecordType', value__c = '00eF0000000FWu4');
        insert new CP_Properties__c(name = 'Customer Site Profile', value__c = '00eF0000000GiN4IAK');
    insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        insert new CP_Properties__c(name = 'Dealer Site Profile', value__c = '00eZ0000000Dh6IIAS');
        
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        insert new CP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FWu4');
         insertCountries();
                insertAccount();
       
        insertQuoteTemplate();
        insertProducts();
        insertMerchandisePrograms();
        insertMerchandiseProgram();
        insertTemplateProd();    
    }
    //Testmethod1
    private static void insertCountries(){
               countr = new TA_Country__c(name='United States',GP_Currency_Code__c = 'USD',Country_Code__c ='US');
        insert countr;
        
        
    }  
    static testmethod void myTest()
    {
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();
        
        Account a = new Account (Name = 'Test Account');
        accList.add(a);
        insert accList; 
        
         newQuoteTemplate = new TA_QuoteTemplate__c();
        newQuoteTemplate.CurrencyIsoCode='USD';
        newQuoteTemplate.Dealer_Account__c=accList[0].Id;
        newQuoteTemplate.Start_Date__c=System.Today();
        newQuoteTemplate.Expiration_Date__c=System.Today()+1;
        newQuoteTemplateList.add(newQuoteTemplate);
        
        insert newQuoteTemplateList;
        
         TA_QuoteDetails__c QD = new TA_QuoteDetails__c();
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
        QD.NewTransactionState__c ='12312321313';
      insert QD;
        
         TA_merchandisePrograms__c merchProgram= new TA_merchandisePrograms__c();           
        merchProgram.Description__c='Description';
        merchProgram.Disclaimer__c='Disclaimer';
        merchProgram.EndDate__c=System.Today()+1;           
        merchProgram.StartDate__c=System.Today();           
        merchProgram.Stackable__c=true;
        merchProgram.VariancePercent__c = '10';
        merchProgram.Name = 'New Merch PrgTest';
        merchProgram.productId__c='product1';
        // merchProgram.country__c = countr.Country_Code__c;
        
        merchProgramList = new list<TA_merchandisePrograms__c>();
        merchProgramList.add(merchProgram);         
        
        insert merchProgramList;  
        
        Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1', AccountId = accList[0].id, Reason_for_No_Email__c ='Does not have email address',
                                 Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
                                 Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
                                 Contact_Source__c ='Online' );
        insert c1;
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        User u = new User(Alias = 'standt', contactId =c1.Id,Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId =p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
        
        /*id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner' 
CP_Properties__c cp=new CP_Properties__c();
cp.Name='Portal Partner ID';
cp.value__c=profileId;
insert cp;*/
        
          
        
        System.runAs(u){
            Test.startTest();
            
            TA_Products__c eq=new TA_Products__c();
            List<TA_Products__c> prod1= new List<TA_Products__c>();
            //for(TA_Products__c eq: prod1){
            eq.Name='Test';            
            eq.family__c='NCE';
            eq.model__c='424D';
            eq.Quote_Type__c='Equipment Purchase';
            eq.year__c='2015';
            eq.quantity__c=100;
            eq.salePrice__c=5000;
            eq.status__c='Waiting';
            eq.productId__c='product1';          
            // }
            prod1.add(eq);
            insert prod1;
            
          
            
            
            
            TA_Cls_Web_saveQuoteTemplate.Request r1= new TA_Cls_Web_saveQuoteTemplate.Request();
            r1.products=prod1;
            r1.merchandisePrograms=merchProgramList;
            r1.partnershipLevel='partner';
            r1.paymentFrequency='200';
            r1.startDate = '2014-12-01';   
            r1.endDate = '2014-12-02';   
            r1.templateName = 'Template Name';   
            r1.description = 'Test Class Description';   
            r1.dealerNote = 'Test Dealer Note';       
            r1.TermInMonths = 'Default';       
            r1.tax1= '111';       
            r1.tax2 ='222';       
            r1.tax3 = '333';  
            r1.EPP_ESC = '20';    
            r1.physicalDamageInsurance = '52'; 
            r1.dealerDiscount = '154';
            r1.SkipMonthsPayment = 'jan';
            r1.SkipMonthsInterest = 'feb';
            r1.additionalCosts = '858';       
            r1.downPayment = '858';              
            r1.additionalFees = '858';      
            r1.nonFinanceableFees = '858';      
            r1.nonFinanceableCosts = '87';       
            r1.dealerSpecificTax1 = '858';      
            r1.dealerSpecificTax2 = '858';      
            r1.dealerSpecificTax3 = '858';      
            r1.dealerSpecificAdditionalFees = '858';
            r1.quoteTemplateIdFromRequest=newQuoteTemplateList[0].Id; 
            
r1.quotes = new List<TA_QuoteDetails__c>{QD};
            
            list<TA_Cls_Web_saveQuoteTemplate.Request> r1111= new list<TA_Cls_Web_saveQuoteTemplate.Request>();
            r1111.add(r1);
            list<TA_Cls_Web_saveQuoteTemplate.response> tempres= new list<TA_Cls_Web_saveQuoteTemplate.Response>();
            tempres=TA_Cls_Web_saveQuoteTemplate.createQuote(r1111);
            Test.stopTest();
        }
        
    }
    
    //testmethod2
    static testmethod void myTest1()
    {
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();
        
        Account a = new Account (Name = 'Test Account');
        accList.add(a);
        insert accList; 
        
        Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1', AccountId = accList[0].id, Reason_for_No_Email__c ='Does not have email address',
                                 Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
                                 Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
                                 Contact_Source__c ='Online' );
        insert c1;
        
         TA_QuoteDetails__c QD = new TA_QuoteDetails__c();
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
        QD.NewTransactionState__c ='12312321313';
      insert QD;
        
         TA_merchandisePrograms__c merchProgram= new TA_merchandisePrograms__c();           
        merchProgram.Description__c='Description';
        merchProgram.Disclaimer__c='Disclaimer';
        merchProgram.EndDate__c=System.Today()+1;           
        merchProgram.StartDate__c=System.Today();           
        merchProgram.Stackable__c=true;
        merchProgram.VariancePercent__c = '10';
        merchProgram.Name = 'New Merch PrgTest';
        merchProgram.productId__c='product1';
        // merchProgram.country__c = countr.Country_Code__c;
        
        merchProgramList = new list<TA_merchandisePrograms__c>();
        merchProgramList.add(merchProgram);         
        
        insert merchProgramList;  
        
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        User u = new User(Alias = 'standt', contactId =c1.Id,Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId =p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
        
        System.runAs(u){
            Test.startTest();
            
            TA_Products__c eq=new TA_Products__c();
            List<TA_Products__c> prod1= new List<TA_Products__c>();
            //for(TA_Products__c eq: prod1){
            eq.Name='Test';            
            eq.family__c='NCE';
            eq.model__c='424D';
            eq.year__c='2015';
            eq.quantity__c=100;
            eq.salePrice__c=5000;
            eq.status__c='Waiting';
            eq.productId__c='product1';          
            // }
            prod1.add(eq);
            insert prod1;
            
            TA_Cls_Web_saveQuoteTemplate.Request r1= new TA_Cls_Web_saveQuoteTemplate.Request();
            r1.products=prod1;
            r1.merchandisePrograms=merchProgramList;
            r1.partnershipLevel='partner';
            r1.paymentFrequency='200';
            r1.startDate = '2014-12-01';   
            r1.endDate = '2014-12-02';   
            r1.templateName = 'Template Name';   
            r1.description = 'Test Class Description';   
            r1.dealerNote = 'Test Dealer Note';       
            r1.TermInMonths = 'Default';       
            r1.tax1= '111';       
            r1.tax2 ='222';       
            r1.tax3 = '333';  
            r1.EPP_ESC = '20';    
            r1.physicalDamageInsurance = '52'; 
            r1.dealerDiscount = '154';
            r1.SkipMonthsPayment = 'jan';
            r1.SkipMonthsInterest = 'feb';
            r1.additionalCosts = '858';       
            r1.downPayment = '858';              
            r1.additionalFees = '858';      
            r1.nonFinanceableFees = '858';      
            r1.nonFinanceableCosts = '87';       
            r1.dealerSpecificTax1 = '858';      
            r1.dealerSpecificTax2 = '858';      
            r1.dealerSpecificTax3 = '858';      
            r1.dealerSpecificAdditionalFees = '858';     
            if(newQuoteTemplateList.size()>0)
            	r1.quoteTemplateIdFromRequest=newQuoteTemplateList[0].Id;
            
r1.quotes = new List<TA_QuoteDetails__c>{QD};            
            list<TA_Cls_Web_saveQuoteTemplate.Request> r1111= new list<TA_Cls_Web_saveQuoteTemplate.Request>();
            r1111.add(r1);
            list<TA_Cls_Web_saveQuoteTemplate.response> tempres= new list<TA_Cls_Web_saveQuoteTemplate.Response>();
            tempres=TA_Cls_Web_saveQuoteTemplate.createQuote(r1111);
             TA_Cls_Web_saveQuoteTemplate.SavingUtility su = new TA_Cls_Web_saveQuoteTemplate.SavingUtility();
          
            su.deletePricingQuotes(new List<QQ_Pricing_Quotes__c>());
            Test.stopTest();
        }
        
    }
    
    //Testmethod3
    static testmethod void myTest2()
    {
        String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;
        List<Account> accList = new List<Account>();
        
        Account a = new Account (Name = 'Test Account');
        accList.add(a);
        insert accList; 
         TA_Products__c eq=new TA_Products__c();
            List<TA_Products__c> prod1= new List<TA_Products__c>();
            //for(TA_Products__c eq: prod1){
            eq.Name='Test';            
            eq.family__c='NCE';
            eq.model__c='424D';
            eq.year__c='2015';
            eq.quantity__c=100;
            eq.salePrice__c=5000;
            eq.status__c='Waiting';
            eq.productId__c='product1';          
            // }
            prod1.add(eq);
            insert prod1;
        
        
         TA_QuoteDetails__c QD = new TA_QuoteDetails__c();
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
        QD.NewTransactionState__c ='12312321313';
      insert QD;
        
        TA_merchandisePrograms__c merchProgram= new TA_merchandisePrograms__c();           
        merchProgram.Description__c='Description';
        merchProgram.Disclaimer__c='Disclaimer';
        merchProgram.EndDate__c=System.Today()+1;           
        merchProgram.StartDate__c=System.Today();           
        merchProgram.Stackable__c=true;
        merchProgram.VariancePercent__c = '10';
        merchProgram.Name = 'New Merch PrgTest';
        merchProgram.productId__c='product1';
        // merchProgram.country__c = countr.Country_Code__c;
        
        merchProgramList = new list<TA_merchandisePrograms__c>();
        merchProgramList.add(merchProgram);         
        
        insert merchProgramList;   
        
        Contact c1 = new Contact(lastName = 'contact1' , firstName = 'Test1', AccountId = accList[0].id, Reason_for_No_Email__c ='Does not have email address',
                                 Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
                                 Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
                                 Contact_Source__c ='Online' );
        insert c1;
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        
        User u = new User(Alias = 'standt', contactId =c1.Id,Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId =p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser565@TestClass.com', FederationIdentifier='abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
        
        System.runAs(u){
            Test.startTest();
            
            //TA_Cls_Web_saveQuoteTemplate.Request r1= new TA_Cls_Web_saveQuoteTemplate.Request();
            //r1.partnershipLevel='partner';   
            TA_Cls_Web_saveQuoteTemplate.Request r1= new TA_Cls_Web_saveQuoteTemplate.Request();
            r1.products=prod1;
            r1.merchandisePrograms=merchProgramList;
            r1.partnershipLevel='partner';
            r1.paymentFrequency='200';
            r1.startDate = '2014-12-01';   
            r1.endDate = '2014-12-02';   
            r1.templateName = 'Template Name';   
            r1.description = 'Test Class Description';   
            r1.dealerNote = 'Test Dealer Note';       
            r1.TermInMonths = 'Default';       
            r1.tax1= '111';       
            r1.tax2 ='222';       
            r1.tax3 = '333';  
            r1.EPP_ESC = '20';    
            r1.physicalDamageInsurance = '52'; 
            r1.dealerDiscount = '154';
            r1.SkipMonthsPayment = 'jan';
            r1.SkipMonthsInterest = 'feb';
            r1.additionalCosts = '858';       
            r1.downPayment = '858';              
            r1.additionalFees = '858';      
            r1.nonFinanceableFees = '858';      
            r1.nonFinanceableCosts = '87';       
            r1.dealerSpecificTax1 = '858';      
            r1.dealerSpecificTax2 = '858';      
            r1.dealerSpecificTax3 = '858';      
            r1.dealerSpecificAdditionalFees = '858'; 
            
            r1.quotes = new List<TA_QuoteDetails__c>{QD}; 
            if(newQuoteTemplateList.size()>0)
            	r1.quoteTemplateIdFromRequest=newQuoteTemplateList[0].Id;
            
            list<TA_Cls_Web_saveQuoteTemplate.Request> r1111= new list<TA_Cls_Web_saveQuoteTemplate.Request>();
            r1111.add(r1);
            list<TA_Cls_Web_saveQuoteTemplate.response> tempres= new list<TA_Cls_Web_saveQuoteTemplate.Response>();
            tempres=TA_Cls_Web_saveQuoteTemplate.createQuote(r1111);
            TA_Cls_Web_saveQuoteTemplate.SavingUtility su = new TA_Cls_Web_saveQuoteTemplate.SavingUtility();
            su.deleteTemplateProduct(new List<TA_TemplateProduct__c>());
            
            Test.stopTest();
        }
    }
    
    static void insertAccount(){  
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc=new Account();
        acc.name='Test';
        //acc.CurrencyIsoCode='USD';
        
        insert acc;  
    }
    
    static void  insertQuoteTemplate(){
        
        
        newQuoteTemplate = new TA_QuoteTemplate__c();
        newQuoteTemplate.CurrencyIsoCode='USD';
        newQuoteTemplate.Dealer_Account__c=acc.Id;
        newQuoteTemplate.Start_Date__c=System.Today();
        newQuoteTemplate.Expiration_Date__c=System.Today()+1;
        newQuoteTemplateList.add(newQuoteTemplate);
        
        insert newQuoteTemplateList;
    }
    
    static void insertProducts(){
        prod = new Product2();
        prod.Name = 'PMP 34567';
        prod.ProductCode='424D';
        prod.Family='BACKHOE LOADERS';  
        prodlist.add(prod);    
        
    }
    
    static void insertMerchandisePrograms(){
        
        merchProgram= new TA_merchandisePrograms__c();           
        merchProgram.Description__c='Description';
        merchProgram.Disclaimer__c='Disclaimer';
        merchProgram.EndDate__c=System.Today()+1;           
        merchProgram.StartDate__c=System.Today();           
        merchProgram.Stackable__c=true;
        merchProgram.VariancePercent__c = '10';
        merchProgram.Name = 'New Merch PrgTest';
        merchProgram.productId__c='product1';
        // merchProgram.country__c = countr.Country_Code__c;
        
        merchProgramList = new list<TA_merchandisePrograms__c>();
        merchProgramList.add(merchProgram);         
        
        insert merchProgramList;     
    } 
    
    static void insertMerchandiseProgram(){
        
        TA_merchandiseProgram__c merchProgram1= new TA_merchandiseProgram__c();          
        merchProgram1.Description__c='Description';
        merchProgram1.Disclaimer__c='Disclaimer';
        merchProgram1.End_Date__c=System.Today()+1;           
        merchProgram1.Start_Date__c=System.Today();           
        merchProgram1.Stackable__c=true;
        merchProgram1.VariancePercent__c = 10.00;
        merchProgram1.Name = 'New Merch PrgTest';
        merchProgram1.country__c = countr.Id;
        list<TA_merchandiseProgram__c> merchProgramList1 = new list<TA_merchandiseProgram__c>();
        merchProgramList1.add(merchProgram1);         
        
        insert merchProgramList1;     
    } 
    
    static void insertTemplateProd(){
        
        TA_TemplateProduct__c TempProd = new TA_TemplateProduct__c ();
        TempProd.CurrencyIsoCode = 'USD';
        TempProd.Product__c = prodlist[0].id;
        TempProd.Quantity__c = 10;
        TempProd.Sale_Price__c = 5000;
        TempProd.Year__c = 5;
        TempProd.QuoteTemplate__c = newQuoteTemplateList[0].id;
        
        list<TA_TemplateProduct__c > newtempList =  new list<TA_TemplateProduct__c >();
        newtempList.add(TempProd);
        
        insert newtempList;
    }
    
}