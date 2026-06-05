@isTest
public class GC_OCA_OppLetterQueryUtillTest {
     
     public static testMethod void Test_getDateFormatted(){
     Date input = date.newInstance(2022, 09, 29);      
     string result =  GC_OCA_OppLetterQueryUtil.getDateFormatted(input);  
     System.assertEquals(result, '09/29/2022');
    }   
    
    public static testMethod void Test_populatePrimeApplicantFromOwner(){
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
    Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
    Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id,true);
    SFWSSFrequestOppletter.PrimaryApplicant  res = new GC_OCA_OppLetterQueryUtil().populatePrimeApplicantFromOwner(owner);
    System.assertNotEquals(res, null);
}
    
    public static testMethod void Test_getPrimeOwner(){
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    Online_Credit_Application_Owner__c primeOwner = new GC_OCA_OppLetterQueryUtil().getPrimeOwner(oca.id);
    System.assertNotEquals(primeOwner, null);
}
    public static testMethod void Test_SFWSSFrequestOppletter(){
     Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
     Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
     Contact con =  GC_OCA_TestDataGenerator.createContact(acc); 
     SFWSSFrequestOppletter.OCA res1 = new GC_OCA_OppLetterQueryUtil().populateOCAinfo(oca);  
    }
    
    public static testMethod void Test_populatePrimeApplicantFromContact(){
     Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
     Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
     Contact con =  GC_OCA_TestDataGenerator.createContact(acc); 
     SFWSSFrequestOppletter.PrimaryApplicant res2 = new GC_OCA_OppLetterQueryUtil().populatePrimeApplicantFromContact(con,oca.Id);
    }
    
    public static testMethod void Test_populateCoApplicant(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc); 
        Online_Credit_Application_Owner__c owners = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id);
        SFWSSFrequestOppletter.CoApplicant res3 = new GC_OCA_OppLetterQueryUtil().populateCoApplicant(owners);
    }
    
    public static testMethod void Test_getCoAppList(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc); 
        list<Online_Credit_Application_Owner__c> res4 = new GC_OCA_OppLetterQueryUtil().getCoAppList(oca.Id);
    }
    
    public static testMethod void Test_populateToClass(){
        Id CatCardRecordType = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByName().get('Cat Card Record Type').getRecordTypeId();
        Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US'
            );
            insert newAccount;
          Contact testContact = new Contact(LastName = 'Test', AccountId = newAccount.Id);
            insert testContact;  
            
        SB_Ref_Table__c table = new SB_Ref_Table__c();
            table.Company_Code__c='CFSC';
            table.Country_Code__c='USSF';
            table.CurrencyIsoCode='USD';        
            table.Is_Audit__c=false;
            table.Is_Monthly_Audit__c=false;
            table.Is_Repo__c=false;
            table.Language__c='English';
            table.Letter_Code__c='USCOMMFINFORM';
            table.Letter_Description__c='OCA_First_Financial_Disclosure_en_US';
            table.Manual_Fields_Type__c='None';
            table.Name='Dealer ltr';
            table.Object__c='Opportunity';
            insert table;
            
          Pricebook2 priceB = new Pricebook2();
            priceB.Name = 'UnitTestPriceBook';
            priceB.isActive = true;
            priceB.CurrencyIsoCode = 'USD';
            insert priceB;
    
            Product2 prod1= new Product2();                 
            prod1.Name = 'test';                  
            prod1.ProductCode='424D';                 
            prod1.Description = 'test';
            prod1.IsActive = true;
            prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
            insert prod1; 
              PricebookEntry pbe1 = new PricebookEntry();
            pbe1.Pricebook2Id = Test.getStandardPricebookId();
            pbe1.Product2Id =prod1.id;
            pbe1.UnitPrice = 10000;
            pbe1.IsActive = false;
            pbe1.UseStandardPrice = false;
            pbe1.CurrencyIsoCode = 'USD';
    
            //pbe.name = productId.name;
            insert pbe1;
            PricebookEntry pbe = new PricebookEntry();
            pbe.Pricebook2Id = priceB.id;//Test.getStandardPricebookId();
            pbe.Product2Id =prod1.id;
            pbe.UnitPrice = 10000;
            pbe.IsActive = true;
            pbe.UseStandardPrice = false;
            pbe.CurrencyIsoCode = 'USD';
            insert pbe;
             Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;
    
            Quote q = new Quote(); 
            String hashString =  String.valueOf(Datetime.now().formatGMT('yyyyMMddHHmmss'));
            q.name = 'CVA-'+hashString+'';
            q.Product__c   =prod1.id;
            q.opportunityId = opp.id;
            q.Scenarios__c = 1;
            q.CVA_Serial_Number__c ='12345678';
            q.PriceBook2Id  = priceB.Id;
            q.RecordTypeid = [SELECT Id from RecordType WHERE Name = 'Aftermarket Quote Type' and SobjectType = 'Quote'].id;
            insert q;
    
                  QuoteLineItem qli = new QuoteLineItem(
                                QuoteId = q.Id,
                                //PriceBookEntryId =priceBookList[0].id,
                                PriceBookEntryId =pbe.id,
                                product2Id = prod1.id,
                                UnitPrice=100, 
                                digital__c= '100',
                                terms__c= '100',
                                hours__c= '100',
                                epp__c= 'DESC',
                                prevmainparts__c= 'DESC',
                                  Quantity=1);
                 insert qli;
               List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
            List<Quote> QL = new List<Quote>();
            QLIList.add(qli);
            QL.add(q);
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
      
     SB_Ref_Table__c ocaLetter = [select Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
              Letter_Description__c, Manual_Fields__c from SB_Ref_Table__c where Letter_Description__c ='OCA_First_Financial_Disclosure_en_US'];
              Opportunity_Letter__c ol = new  Opportunity_Letter__c();
              ol.Letter_Type__c = 'Cat Internal OCA CA PDF US English';
              ol.Opportunity__c = opp.id;
              insert ol;
              Test.startTest();
              SFWSSFrequestOppletter.OpportunityLetterRequestType res5 = new GC_OCA_OppLetterQueryUtil().populateToClass('OCA Customer Letter',oca.Id,q.Id,QLIList,table,ol);
              Test.stopTest();
    }
    
    
}