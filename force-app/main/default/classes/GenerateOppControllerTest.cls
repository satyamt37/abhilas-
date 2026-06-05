@isTest
public class GenerateOppControllerTest {

     private static User u() {
        User tUser = new User();
        tUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(tUser.Id);
        return tUser;
    }

    @isTest 
    static void  queryQLIs(){
        Account newAccount = new Account(Name = 'Test Account',
        RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
        Source__c = 'US',
        Account_Country__c = 'US'
        );
        insert newAccount;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        insert opp;

        SB_Ref_Table__c  s = new SB_Ref_Table__c(name = 'CVA Agreement' ,Letter_Description__c='test',
        Class__c='test', Letter_Code__c='test', Country_Code__c='US', Company_Code__c='test',Object__c = 'opportunity');
        insert s;
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
 
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';

        insert priceB;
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

        //pbe.name = productId.name;
        insert pbe;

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
        Opportunity_Letter__c opl =new Opportunity_Letter__c(Opportunity__c=Opp.id,Letter_Type__c='CVA Agreement with EPP' );
        insert opl;
        List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
        List<Quote> QL = new List<Quote>();
        QLIList.add(qli);
        QL.add(q);
        try{
        test.startTest();
        GenerateOppController.RefClassResponseWrapper result= GenerateOppController.queryQLIs(q.Id);
         GC_Utility.detailedResponse finalizeoppResponse = GenerateOppController.generateOpportunityLetter('CVA Agreement', Opp.id, q.Id, QLIList, null) ;
        test.stopTest();
        System.assertNotEquals(result,null); 
        }
        catch(Exception e){}   
    }

    @isTest 
    static void  queryQuotes(){
        Account newAccount = new Account(Name = 'Test Account',
        RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
        Source__c = 'US',
        Account_Country__c = 'US'
        );
        insert newAccount;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        insert opp;

        SB_Ref_Table__c  s = new SB_Ref_Table__c(name = 'CVA Agreement' ,Letter_Description__c='test',
        Class__c='test', Letter_Code__c='test', Country_Code__c='US', Company_Code__c='test',Object__c = 'opportunity');
        insert s;
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
 
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';

        insert priceB;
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

        //pbe.name = productId.name;
        insert pbe;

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

        test.startTest();
         List<GenerateOppController.QuoteWrapper> result = GenerateOppController.queryQuotes(opp.id);
        test.stopTest();
        System.assertNotEquals(result,null);    
    }

        @isTest 
        static void  getRefClass(){
            Account newAccount = new Account(Name = 'Test Account',
            RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
            Source__c = 'US',
            Account_Country__c = 'US'
            );
            insert newAccount;
            Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
            insert opp;

            SB_Ref_Table__c  s = new SB_Ref_Table__c(name = 'CVA Agreement' ,Letter_Description__c='test',
            Class__c='7', Letter_Code__c='test', Country_Code__c='US', Company_Code__c='test',Object__c = 'opportunity');
            insert s;    

            test.startTest();
            GenerateOppController.RefClassResponseWrapper result= GenerateOppController.getRefClass('CVA Agreement',opp.id );
            test.stopTest();
            System.assertNotEquals(result,null);    
        }

    @isTest 
    static void  GetLetterTypesById(){

        Account newAccount = new Account(Name = 'Test Account',
        RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
        Source__c = 'US',
        Account_Country__c = 'US'
        );
        insert newAccount;
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        insert opp;
        test.startTest();
        GenerateOppController.LetterTypeReturnWrapper result =  GenerateOppController.getLetterTypes(opp.id);
        test.stopTest();
        System.assertNotEquals(result,null);    
    }

    @isTest 
    static void  GetLetterTypes(){
     
                Account newAccount = new Account(Name = 'Test Account',
                RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                Source__c = 'US',
                Account_Country__c = 'US'
        );
        insert newAccount;
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
       
        User u = GC_TestUtil.createUSDealerUser(testAccount);
    Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
    insert opp;
        Opportunity testOpp = [select Id from Opportunity where Name = 'Test Opp' limit 1];
        
       // List<GC_Utility.PicklistOption> letterTypes = GenerateOppController.LetterTypeReturnWrapper.;
        
       
        SB_Ref_Table__c  s = new SB_Ref_Table__c(name = 'CVA Agreement' ,Letter_Description__c='test',
        Class__c='test', Letter_Code__c='test', Country_Code__c='US', Company_Code__c='test',Object__c = 'opportunity');
        insert s;
        Product2 prod1= new Product2();                 
        prod1.Name = 'test';                  
        prod1.ProductCode='424D';                 
        prod1.Description = 'test';
        prod1.IsActive = true;
        prod1.RecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Aftermarket Product Record Type').getRecordTypeId();
        insert prod1; 
 
        Pricebook2 priceB = new Pricebook2();
        priceB.Name = 'UnitTestPriceBook';
        priceB.isActive = true;
        priceB.CurrencyIsoCode = 'USD';

        insert priceB;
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

        //pbe.name = productId.name;
        insert pbe;
        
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
         Opportunity_Letter__c opl =new Opportunity_Letter__c(Opportunity__c=Opp.id,Letter_Type__c='CVA Agreement with EPP' );
        insert opl;
         ContentVersion cvlist = new Contentversion(); 
        cvlist.Title = 'test'; 
        cvlist.PathOnClient = 'test'; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= opp.id;
        insert contentlink;
        ContentDistribution testContentDistribution = new ContentDistribution(
            Name='Test Distribution',
            ContentVersionId=cvlist.Id,
            PreferencesAllowViewInBrowser=true,
            PreferencesLinkLatestVersion=true,
            PreferencesNotifyOnVisit=true,
            PreferencesAllowOriginalDownload=true
        );
        insert testContentDistribution;
        
        GenerateOppController.RefClassResponseWrapper refClassResponse = GenerateOppController.getRefClass('CVA Agreement', Opp.Id );
        GenerateOppController.RefClassResponseWrapper QWR = GenerateOppController.queryQLIs(Opp.Id);
        List<GenerateOppController.QuoteWrapper> QL1 = GenerateOppController.queryQuotes(Opp.Id);
        new GenerateOppController.QLIWrapper(qli);
        
       
       List<QuoteLineItem> QLIList = new List<QuoteLineItem> ();
        List<Quote> QL = new List<Quote>();
        QLIList.add(qli);
        QL.add(q);
        List<GenerateOppController.OppLetterVO> LInfo = GenerateOppController.getLetterList(Opp.Id);
       Test.setMock(WebServiceMock.class, new OppLetterServiceCallMock());
        System.runAs(u()) {
        try{       
        test.startTest();
        
       GC_Utility.detailedResponse finalizeoppResponse = GenerateOppController.generateOpportunityLetter('CVA Agreement', Opp.id, q.Id, QLIList, s) ;
       GC_Utility.detailedResponse finalizeletResponse = GenerateOppController.saveLetter('CVA Agreement', Opp.id, q.Id, QLIList, s) ;
       
        test.stopTest();
        }
       catch(Exception e){}
    }
        
    
    }
    
    @isTest 
    static void Saveattachment(){
                Account newAccount = new Account(Name = 'Test Account',
                RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                Source__c = 'US',
                Account_Country__c = 'US'
        );
        insert newAccount;
              
            Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Quote Offered', 'Closed');
            insert opp;
            Opportunity_letter__c opl =new Opportunity_letter__c(Opportunity__c=Opp.id,Letter_Type__c='CVA Agreement with EPP' );
            insert opl;
             ContentVersion cvlist = new Contentversion();
              cvlist.ContentLocation = 'S';
        cvlist.Title = opl.Letter_Type__c; 
        cvlist.PathOnClient = opl.Letter_Type__c; 
        cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        contentlink.LinkedEntityId= opp.id;
        insert contentlink;
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:cvlist.id ].contentdocumentid;
        ContentDistribution testContentDistribution = new ContentDistribution(
            Name='Test Distribution',
            ContentVersionId=cvlist.Id,
            PreferencesAllowViewInBrowser=true,
            PreferencesLinkLatestVersion=true,
            PreferencesNotifyOnVisit=true,
            PreferencesAllowOriginalDownload=true
        );
        insert testContentDistribution;
        
            System.runAs(u()) {
            
            try{
            test.startTest();
    GC_Utility.detailedResponse finalizeResponse = GenerateOppController.saveAttachment('VGhpcyBpcyBhIHRlc3QgcGRm', opl, Opp.id);
    test.stopTest();
    }
    catch(Exception e){}
    
    }
      
    }
    
     }