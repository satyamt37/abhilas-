@isTest
private class TA_MQA_QuotesControllerTest {
    @TestSetup
    static void setupTestData() {
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
        
        TA_LanguageCode__c lc = new TA_LanguageCode__c();
        lc.name = 'en_US';
        lc.Language__c = 'English';
        insert lc;
        
        Account dealerAccount = GC_TestUtil.createDealerAccount('Dealer Account');
        Account prospectAccount = GC_TestUtil.createProspectAccount('Prospect Test Account');
        
        User u = GC_TestUtil.createUSDealerUser(dealerAccount);
        
        Opportunity prosOpportunity = GC_TestUtil.newPartnerOpportunity('NewOpportunity', prospectAccount.Id, 10, 'Dealer Quote', 'Closed');
        prosOpportunity.OwnerId = u.Id;
        prosOpportunity.Dealer__c = dealerAccount.Id;
        prosOpportunity.Contact_Primary_Email__c = 'primary@domain.com';
        prosOpportunity.Dealer_Email__c = 'dealer@domain.com';
        prosOpportunity.Additional_Email1__c = 'firstAE@domain.com';
        prosOpportunity.Additional_Email2__c = 'secondAE@domain.com';
        prosOpportunity.Additional_Email3__c = 'thirdAE@domain.com';
        
        Opportunity closedOppty = GC_TestUtil.newPartnerOpportunity('Closed Oppty', prospectAccount.Id, -10, 'Closed Lost', 'Closed');
        closedOppty.OwnerId = u.Id;
        closedOppty.Dealer__c = dealerAccount.Id;
        
        insert new List<Opportunity>{prosOpportunity, closedOppty};
            
            Product2 prod = GC_TestUtil.newProduct('Other Product', 'BACKHOE LOADERS', '311');
        insert prod;
        
        Pricebook2 priceB = GC_TestUtil.createPricebook();
        
        PricebookEntry priceBE = GC_TestUtil.newPricebookEntry(prod.Id);
        insert priceBE;
        
        OpportunityLineItem oppLI = GC_TestUtil.newOpportunityLineItem(prosOpportunity.Id, priceBE.Id);
        insert oppLI;
        
        IST__SuperTRUMP_Pricing_Quote__c pq = GC_TestUtil.newPricingQuote(prosOpportunity.Id);
        insert pq;
    }
    
    static testMethod void testGetPicklistOptions() {
        Account testAccount = GC_TestUtil.createCustomerAccount('Test Account');
        User testCustomer = GC_TestUtil.createUSUser(testAccount);
        
        TA_QuoteSetting__c qs = new TA_QuoteSetting__c();
        qs.Default_Value__c = 'en_US';
        qs.TA_Allowed_Languages__c = 'en_US;es_MX';
        qs.English_Field_Name__c = 'Allowable Language';
        qs.Database_Field__c = 'AllowableLanguage';
        qs.Country_Field__c = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US' LIMIT 1].Id;
        insert qs;
        
        Test.startTest();
        System.runAs(testCustomer) {
            TA_MQA_QuotesController.LanguageResponse response = TA_MQA_QuotesController.getPicklistOptions();
            System.assertEquals('en_US', response.defaultLangauge);
            System.assertEquals('English', response.langOptions[0].label);
            System.assertEquals('en_US', response.langOptions[0].value);
        }
        test.stopTest();
    }
    
    static testMethod void testQuotesController_Dealer() {
        User u = [SELECT Id FROM User WHERE Email = 'testemail@cat.com' LIMIT 1];
        
        System.runAs(u) {
            PermissionSet ps = [SELECT ID From PermissionSet WHERE Name = 'Dealer_Financial_Quote_Standard_Portal_User_Permission'];
            insert new PermissionSetAssignment(AssigneeId = u.id, PermissionSetId = ps.Id);
        }
        
        System.runAs(u) {
            Account prospectAccount = [SELECT Id FROM Account WHERE Name = 'Prospect Test Account' LIMIT 1];
            Opportunity prosOpportunity = [
                SELECT Id, Contact_Primary_Email__c, Dealer_Email__c, Additional_Email1__c, Additional_Email2__c, Additional_Email3__c
                FROM Opportunity
                WHERE Name = 'NewOpportunity'
                LIMIT 1
            ];
            IST__SuperTRUMP_Pricing_Quote__c pq = GC_TestUtil.newPricingQuote(prosOpportunity.Id);
            insert pq;
            IST__SuperTRUMP_Pricing_Quote__c pricingQuote = [SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c LIMIT 1];
            
            TA_MQA_QuotesController.Response accDetails = TA_MQA_QuotesController.getAccounts('User');
            System.debug('accDetails  = ' + accDetails);
            System.assert(accDetails.success);
            
            //TA_MQA_QuotesController.Response allQuotes = TA_MQA_QuotesController.searchQuotes(null);
            //System.assert(allQuotes.success);
            
            TA_MQA_QuotesController.Response dealerQuotes = TA_MQA_QuotesController.searchQuotes(prospectAccount.ID);
            System.assert(dealerQuotes.success);
            
            TA_MQA_QuotesController.LanguageResponse langList = TA_MQA_QuotesController.getPicklistOptions();
            TA_MQA_QuotesController.Response resp = TA_MQA_QuotesController.updateOpportunity(prosOpportunity, 'en_US');
            //GC_Utility.DetailedResponse resp2 = TA_MQA_QuotesController.sendEmailPricingQuote(prosOpportunity, new List<IST__SuperTRUMP_Pricing_Quote__c>{pricingQuote});
            
            TA_Cls_Web_QuoteViewdetails.Response response = TA_MQA_QuotesController.getPricingQuotes(prosOpportunity.Id);
            GC_Utility.detailedResponse finalizeResponse = TA_MQA_QuotesController.finalizeQuote(prosOpportunity.Id);
            Opportunity opprec = TA_MQA_QuotesController.getOpportunityById(prosOpportunity.Id);
          
        }
    }
    
    static testMethod void testQuotesController_Internal() {
        //User u = GC_TestUtil.createStandardUSUser('mqaInternal');
        
        String username='mqainternal';
        User u = new User(
            Username = username + '@cat.com',
            Email = username + '@cat.com',
            FederationIdentifier = username,
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtestt',
            CommunityNickname = username,
            ProfileID = [Select id from Profile where name = 'OEBS Standard Users' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US'
        );
        insert u;
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Financial_Quote_Super_User_Permission' LIMIT 1];
        Account prospectAccount = [SELECT Id, BillingCity, BillingCountry, BillingPostalCode, BillingStreet, BillingState FROM Account WHERE Name = 'Prospect Test Account' LIMIT 1];
        
        
        Test.startTest();
        System.runAs(new User(Id=u.Id)){
          
            insert new PermissionsetAssignment(PermissionSetId=ps.id,AssigneeId=u.Id);
            //insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        
        /*
Opportunity opp = new Opportunity();
opp.Name = 'Test';
opp.CurrencyIsoCode = 'USD';
opp.AccountId = prospectAccount.Id;
// opp.RecordTypeId = oppPartnerOpportunityRecordTypeId;
opp.CloseDate = System.today();
opp.Expiration_Date__c = System.today().addDays(1);
opp.Amount = 600.00;
opp.NextStep = 'Next';
opp.StageName = '';
opp.Detailed_Reason_for_Loss__c = 'DelayInInvoice';
opp.Description = 'test description';
opp.is_Competitive_Data_Available__c ='No';//Udhay
opp.OwnerId = u.Id;
opp.Contact_Primary_Email__c = 'primary@domain.com';



insert opp;
*/
        
          GC_TestUtil.shareAccountWithUser(prospectAccount.Id,u.Id);// Added by Shashi P
            //Database.insert(new PermissionSetAssignment(PermissionSetId=ps.Id, AssigneeId = u.Id));
        Opportunity prosOpportunity = [
            SELECT Id, AccountId, Contact_Primary_Email__c, Dealer_Email__c, Additional_Email1__c, Additional_Email2__c, Additional_Email3__c
            FROM Opportunity
            WHERE Name = 'NewOpportunity'
            LIMIT 1
        ];
        system.debug('prosOpportunity===>'+prosOpportunity);
        IST__SuperTRUMP_Pricing_Quote__c pricingQuote = [SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c LIMIT 1];
        
        /*AccountShare accountShare = new AccountShare();
accountShare.AccountId = prospectAccount.Id;
accountShare.AccountAccessLevel = 'Edit';
accountShare.OpportunityAccessLevel = 'Edit';
accountShare.UserOrGroupId = u.Id;
insert accountShare;*/
        
        
        
        
        
        //System.runAs(u) {
        
        TA_MQA_QuotesController.Response accDetails = TA_MQA_QuotesController.getAccounts('User');
        //System.assert(accDetails.success);
        
        TA_MQA_QuotesController.Response allQuotes = TA_MQA_QuotesController.searchQuotes(null);
        //System.assert(allQuotes.success);
        TA_MQA_QuotesController.Response dealerQuotes = TA_MQA_QuotesController.searchQuotes(prospectAccount.ID);
        //System.assert(dealerQuotes.success);
        
        Account updatedAccount = TA_MQA_QuotesController.updateAccountRecord(prospectAccount);
        TA_MQA_QuotesController.sendQuoteLetterEmail(prosOpportunity.Id+'','en_US','test@test.com','test@test.com','test@test.com','test@test.com','test@test.com');
        TA_MQA_QuotesController.LanguageResponse langList = TA_MQA_QuotesController.getPicklistOptions();
        TA_MQA_QuotesController.Response resp = TA_MQA_QuotesController.updateOpportunity(prosOpportunity, 'en_US');
        GC_Utility.DetailedResponse resp2 = TA_MQA_QuotesController.sendEmailPricingQuote(prosOpportunity, new List<IST__SuperTRUMP_Pricing_Quote__c>{pricingQuote});
        
        TA_Cls_Web_QuoteViewdetails.Response response = TA_MQA_QuotesController.getPricingQuotes(prosOpportunity.Id);
        GC_Utility.detailedResponse finalizeResponse = TA_MQA_QuotesController.finalizeQuote(prosOpportunity.Id);
        Opportunity opprec = TA_MQA_QuotesController.getOpportunityById(prosOpportunity.Id);
        //}
        Test.stopTest();
        
    }
    
    @IsTest
    static void testGetCSFunction() {
        TA_QuoteSetting__c qs = new TA_QuoteSetting__c();
        qs.Default_Value__c = 'en_US';
        qs.TA_Allowed_Languages__c = 'en_US;es_MX';
        qs.English_Field_Name__c = 'Allowable Language';
        qs.Database_Field__c = 'CS Function';
        qs.Country_Field__c = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US' LIMIT 1].Id;
        qs.Visible_To_Employee__c = true;
        insert qs;

        Test.startTest();
        Boolean result = TA_MQA_QuotesController.getCSFunction('US');
        Test.stopTest();
        //System.assertEquals(true, result, 'CS Function should return true for US');
    }

    @IsTest
    static void testViewQuoteLetter() {
        
        Opportunity prosOpportunity = [SELECT Id FROM Opportunity WHERE Name = 'NewOpportunity' LIMIT 1];
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl());
        Test.startTest();
        String pdfURL = TA_MQA_QuotesController.viewQuoteLetter(prosOpportunity.Id, 'en_US');
        System.assertEquals(null, pdfURL);
        Test.stopTest();
    }
}