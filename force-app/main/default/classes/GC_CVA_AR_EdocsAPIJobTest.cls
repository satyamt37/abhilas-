@isTest
public class GC_CVA_AR_EdocsAPIJobTest {
    public class GC_CVA_pdfControllerMock implements WebServiceMock{
		public void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
			String requestName, String responseNS, String responseName, String responseType)
		{
			 SFWSSFrequestOppletter.OpportunityLetterResponse respElement =
	
			   new SFWSSFrequestOppletter.OpportunityLetterResponse();
			String mockResponse = '<xml><documentResponse><pdfRequest>' + 'testString' + '</pdfRequest></documentResponse>';
		   respElement.DocumentResponse = mockResponse;
			
		response.put('response_x', respElement);}
    }
    
    
    public class GC_CVA_pdfControllerMockError implements WebServiceMock{
		public void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
			String requestName, String responseNS, String responseName, String responseType)
		{
			 SFWSSFrequestOppletter.OpportunityLetterResponse respElement =
	
			   new SFWSSFrequestOppletter.OpportunityLetterResponse();
			String mockResponse = '<xml><documentResponse><Error><ErrorCode>1234</ErrorCode><DisplayMessage>Error Message</DisplayMessage></Error></documentResponse>';
		   respElement.DocumentResponse = mockResponse;
			
		response.put('response_x', respElement);}
    }

    
    @isTest 
    static void  testEdocsAPIJob(){
        Account newAccount = new Account(Name = 'Test Account',
                                         RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                                         Source__c = 'US',
                                         Account_Country__c = 'US'
                                        );
        insert newAccount;
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        opp.CVA_Contract_Type__c='Auto Quote';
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
        
        
        
        try{
            Test.setMock(WebServiceMock.class, new GC_CVA_pdfControllerMock());
            Test.startTest();
            System.enqueueJob(new GC_CVA_AR_EdocsAPIJob(opp));            
            Test.stopTest();
        }catch(Exception e){}   
    }
    
    
    @isTest 
    static void  testEdocsAPIJobError(){
        Account newAccount = new Account(Name = 'Test Account',
                                         RecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId(),
                                         Source__c = 'US',
                                         Account_Country__c = 'US'
                                        );
        insert newAccount;
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        Opportunity opp = GC_TestUtil.newPartnerOpportunity('Test Opp', newAccount.Id, 1, 'Proposal/Quote', 'Closed');
        opp.CVA_Contract_Type__c='Auto Quote';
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
        
        
        
        try{
            Test.setMock(WebServiceMock.class, new GC_CVA_pdfControllerMockError());
            Test.startTest();
            System.enqueueJob(new GC_CVA_AR_EdocsAPIJob(opp));            
            Test.stopTest();
        }catch(Exception e){}   
    }
}