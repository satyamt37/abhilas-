/**
* @author  dbacher, salesforce.com
* @date    1/28/19
* @group   
*
* @description
* Summary:      
* Test Class:   
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 1/28/19      dbacher     
*/

@isTest
private class TA_MQA_QAppControllerTest {
    public static IST__SuperTRUMP_Pricing_Quote__c pricingQuote ;
    public static User u ;
    @TestSetup
    static void setupTestData() {
        // Creating TA_LanguageCode__c
        TA_LanguageCode__c lCode = new TA_LanguageCode__c();
        lCode.Name='en_US';
        lCode.Language__c='English';
        Insert lCode;
        
        insert new TA_CountryCode__c(Name = 'US',Country_Code__c = 'US');
        
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
        TA_Country__c usSettings = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'];
        
        GC_TestUtil.createQuoteSettings(usSettings.Id);
        
        Account customerAccount = GC_TestUtil.createCustomerAccount('CustomerAccount');
        
        Product2 product = GC_TestUtil.newProduct('PMP 34567', 'BACKHOE LOADERS', '424D');
        insert product;
        
        Pricebook2 pricebook = GC_TestUtil.createPricebook();
        PricebookEntry productPBE = GC_TestUtil.newPricebookEntry(product.Id);
        insert productPBE;
        
        Opportunity opp = newPartnerOpportunity('Test Opp', customerAccount.Id, 1, 'Proposal/Quote', 'Closed');
        insert opp;
        
        OpportunityLineItem oli = GC_TestUtil.newOpportunityLineItem(opp.Id, productPBE.Id);
        insert oli;
        
        pricingQuote = GC_TestUtil.newPricingQuote(opp.Id);
        insert pricingQuote;

        GC_CVA_Feature_Active__c features = new GC_CVA_Feature_Active__c();
        features.Name = 'QQ_ContentVersion';
        features.Active__c = true;
    	insert features;

        IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
        suprTemp.CurrencyIsoCode='USD';
        suprTemp.isActive__c = TRUE;
        suprTemp.Name =  'Lease';
        insert suprTemp;
    }
    
    
    
    
    static Opportunity newPartnerOpportunity(String name, Id accountId, Integer expirationOffset, String stageName, String forecastCategoryName){
        Id oppRecType = Schema.SObjectType.Opportunity.getrecordtypeinfosbydevelopername().get('Standard_Opportunity_Record_Type').getRecordTypeId();
        
        
        Opportunity opp = new Opportunity();
        opp.Name = name;
        opp.CurrencyIsoCode = 'USD';
        opp.AccountId = accountId;
        opp.RecordTypeId = oppRecType;
        opp.CloseDate = System.today().addDays(expirationOffset);
        opp.Expiration_Date__c = System.today().addDays(expirationOffset);
        opp.Amount = 600.00;
        opp.NextStep = 'Next';
        opp.StageName = stageName;
        opp.ForecastCategoryName = forecastCategoryName;
        opp.Detailed_Reason_for_Loss__c = 'DelayInInvoice';
        opp.Description = 'test description';
        opp.is_Competitive_Data_Available__c ='No';//Udhay
        opp.LeadSource ='Mobile Quote App';
        return opp;
    }
    
    @future
    private static void createRelationship(Id vendorUserId, Id prepaidCreditMaster){
        PermissionSetAssignment vendorUserPermission = new PermissionSetAssignment(
            AssigneeId = vendorUserId,
            PermissionSetId = prepaidCreditMaster
        );
        
        insert vendorUserPermission;
    }
    
    static testMethod void testGetQuoteConfig_Internal() {
        User u = GC_TestUtil.createOEBSUser('mqaInternal');
        
        String permissionSetDeveloperName = 'Financial_Quote_Super_User_Permission';
        
        
        Id pp = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        createRelationship(u.Id, pp);
        
        IST__SuperTRUMP_Pricing_Quote__c pricingQuote1 = [SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c LIMIT 1];
        Account dealerAccount = GC_TestUtil.createDealerAccount('Test Dealer 1');
        GC_TestUtil.createAccountTeamMember(dealerAccount.Id, u.Id);
        delete [SELECT Id FROM TA_QuoteSetting__c WHERE Database_Field__c = 'CS Function'];
        TA_MQA_QuoteSettingWrapper ta = new TA_MQA_QuoteSettingWrapper();
        
        Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings  = new Map<String, TA_MQA_QuoteSettingWrapper>();
        quoteInputSettings.put('QuoteDuration',ta);
        Account customerAccount1 = GC_TestUtil.createCustomerAccount('CustomerAccount');
        
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        insert new OpportunityShare(
            OpportunityId = o.Id,
            OpportunityAccessLevel = 'Edit',
            RowCause = 'Manual',
            UserOrGroupId = u.Id
        );

        Test.startTest();
        System.runAs(u) {
            system.debug('############################'+pricingQuote1);
            TA_MQA_QAppController.QuoteConfig response = TA_MQA_QAppController.getQuoteConfig(null, null);
            
            if(pricingQuote1 != null){
                TA_MQA_QAppController.finalizeQuoteQApp(pricingQuote1.Id);
                TA_MQA_QAppController.finalizeQuoteQApp(pricingQuote1.Id+'');
            }
            TA_MQA_QAppController.getAccountInfo(dealerAccount.Id);
            
            response = TA_MQA_QAppController.getQuoteConfig(o.Id, null);
            System.assertEquals(o.Id, response.quoteWrapper.oppId);
            System.assertNotEquals(0, response.quoteInputSettings.size());
            System.assertNotEquals(0, response.quoteResultFinancialProducts.size());
            System.assertNotEquals(0, response.quoteResultOutputs.size());
            System.assertNotEquals(0, response.dealerList.size());
            
            System.assertEquals('Internal', TA_MQA_QAppController.getUserType());
        }
        Test.stopTest();
    }
    
    static testMethod void testGetQuoteConfig_Dealer() {
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        List<Product2> products = [SELECT Id FROM Product2 LIMIT 5];
        List<TA_QuoteTemplate__c> quoteTemplates = GC_TestUtil.createQuoteTemplates(4, testAccount.Id, products);
        
        Test.startTest();
        System.runAs(u) {
            List<GC_Utility.PicklistOption> options = TA_MQA_QAppController.getTemplates();
            System.assertEquals(5, options.size()); //+1 for new quote (no template)
            
            TA_MQA_QAppController.QuoteConfig response = TA_MQA_QAppController.getQuoteConfig(null, options[1].value);
            System.assertEquals(options[1].value, response.quoteWrapper.quoteTemplateId);
            System.assertNotEquals(0, response.quoteInputSettings.size());
            System.assertNotEquals(0, response.quoteResultFinancialProducts.size());
            System.assertNotEquals(0, response.quoteResultOutputs.size());
            
            System.assertEquals('Dealer', TA_MQA_QAppController.getUserType());
        }
        Test.stopTest();
    }
    
    static testMethod void testCalculateQuotes_success() {
        User u = GC_TestUtil.createOEBSUser('mqaInternal');
        String permissionSetDeveloperName = 'Financial_Quote_Super_User_Permission';
        Id pp = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        createRelationship(u.Id, pp);
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        insert new OpportunityShare(
            OpportunityId = o.Id,
            OpportunityAccessLevel = 'Edit',
            RowCause = 'Manual',
            UserOrGroupId = u.Id
        );
        
        Test.startTest();
        TA_MQA_QAppController.QuoteConfig config;
        System.runAs(u) {
            config = TA_MQA_QAppController.getQuoteConfig(o.Id, null);
            setQuoteWrapper(config);
        }
        
        // delete the quote settings so we can get through the calc function
        delete [SELECT Id From TA_QuoteSetting__c];
        
        Test.setMock(HttpCalloutMock.class, new TA_Cls_Web_calculateQuote_UT.SuperTrumpHttpResponseGenerator());
        TA_Cls_Web_calculateQuote.mock = new TA_Cls_Web_calculateQuote_UT.SuperTrumpHttpResponseGenerator();
        
        System.runAs(u) {
            List<TA_QuoteDetails__c> quoteDetails = TA_MQA_QAppController.calculateQuotes(config.quoteWrapper, config.quoteInputSettings);
            System.assertNotEquals(0, quoteDetails.size());
        }
        Test.stopTest();
    }
    
    static testMethod void testCalculateQuotes_failure() {
        User u = GC_TestUtil.createStandardUSUser('mqaInternal');
        Opportunity o = [SELECT Id FROM Opportunity LIMIT 1];
        
        Test.startTest();
        TA_MQA_QAppController.QuoteConfig config;
        System.runAs(u) {
            try{
                config = TA_MQA_QAppController.getQuoteConfig(o.Id, null);
                setQuoteWrapper(config);
            }catch(Exception e){}
        }
        
        // delete the quote settings so we can get through the calc function
        delete [SELECT Id From TA_QuoteSetting__c];
        
        Test.setMock(HttpCalloutMock.class, new TA_Cls_Web_calculateQuote_UT.SuperTrumpHttpFailedResponseGenerator());
        TA_Cls_Web_calculateQuote.mock = new TA_Cls_Web_calculateQuote_UT.SuperTrumpHttpFailedResponseGenerator();
        
        System.runAs(u) {
            try {
                List<TA_QuoteDetails__c> quoteDetails = TA_MQA_QAppController.calculateQuotes(config.quoteWrapper, config.quoteInputSettings);
                System.assertNotEquals(0, quoteDetails.size());
            }
            catch(Exception e){
                System.assertNotEquals(null, e.getMessage());
                System.assertNotEquals('System.AuraHandledException', e.getTypeName());
            }
        }
        Test.stopTest();
    }
    
    
    static testMethod void testSaveOpportunity(){
        
        Account prospectAccount = GC_TestUtil.createProspectAccount('New Prospect');
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        GC_TestUtil.shareAccountWithUser(prospectAccount.Id,u.Id);// Added by Shashi P
        //GC_TestUtil.createTestDataCountry();
        String permissionSetDeveloperName = 'Dealer_Financial_Quote_Standard_Portal_User_Permission';
        
        Id ps = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        
        /* PermissionSetAssignment UserPermission = new PermissionSetAssignment(
AssigneeId = u.Id,
PermissionSetId = ps
);

insert UserPermission;

*/
        
        
        Test.startTest();
        // createRecord();  
        System.runAs(new User(Id=u.Id)){
            insert new PermissionsetAssignment(PermissionSetId=ps,AssigneeId=u.Id);
            //insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        
        System.runAs(u) {
            TA_MQA_QAppController.QuoteConfig response = TA_MQA_QAppController.getQuoteConfig(null, null);
            setQuoteWrapper(response);
            response.quoteWrapper.accountId = prospectAccount.Id;
            
            /*Id oppId = */TA_MQA_QAppController.saveOpportunity(response.quoteWrapper, response.quoteInputSettings, false);
        }
        
        Test.stopTest();
    }
    
    static testMethod void testSaveTemplate(){
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        
        Test.startTest();
        System.runAs(u) {
            TA_MQA_QAppController.QuoteConfig response = TA_MQA_QAppController.getQuoteConfig(null, null);
            setQuoteWrapper(response);
            
            TA_MQA_QAppController.saveTemplate(response.quoteWrapper, response.quoteInputSettings);
        }
        Test.stopTest();
    }
    
    private static void setQuoteWrapper(TA_MQA_QAppController.QuoteConfig config){
        config.quoteWrapper.products = new List<TA_Products__c>{
            new TA_Products__c(
                Name = 'Test',
                family__c = 'NCE',
                model__c = '424D',
                year__c = '2015',
                quantity__c = 100,
                salePrice__c = 5000,
                status__c = 'Waiting',
                productId__c = 'product1'
            )
                };
                    config.quoteWrapper.balloonPayment='100';
        config.quoteWrapper.commencementDate=null;
        config.quoteWrapper.customerRate='5.2';
        config.quoteWrapper.EPP_ESC='0';
        config.quoteWrapper.expirationDate=System.today().addDays(7);
        config.quoteWrapper.NewTransactionState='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';
        config.quoteWrapper.option=null;
        config.quoteWrapper.physicalDamageInsurance=null;
        config.quoteWrapper.quoteDate=null;
        config.quoteWrapper.quoteStandardRate='5.2';
        config.quoteWrapper.residualValue=null;
        config.quoteWrapper.riskRating=null;
        config.quoteWrapper.skipMonthsInterest=null;
        config.quoteWrapper.skipMonthsPayment=null;
        config.quoteWrapper.tax1='0';
        config.quoteWrapper.tax2=null;
        config.quoteWrapper.tax3=null;
        config.quoteWrapper.termInMonths='24';
        config.quoteWrapper.transactionAmount=null;
        config.quoteWrapper.transactionStartDate=null;
        config.quoteWrapper.additionalCosts='0';
        config.quoteWrapper.additionalFees='0';
        config.quoteWrapper.dealerDiscount='100';
        config.quoteWrapper.dealerNotes='Test';
        config.quoteWrapper.dealerSpecificAdditionalCosts=null;
        config.quoteWrapper.dealerSpecificAdditionalFees=null;
        config.quoteWrapper.dealerSpecificNonFinanceableCosts=null;
        config.quoteWrapper.dealerSpecificNonFinanceableFees=null;
        config.quoteWrapper.dealerSpecificTax1=null;
        config.quoteWrapper.dealerSpecificTax2=null;
        config.quoteWrapper.dealerSpecificTax3=null;
        config.quoteWrapper.downPayment='0%';
        config.quoteWrapper.gracePeriod=null;
        config.quoteWrapper.nonFinanceableCosts=null;
        config.quoteWrapper.nonFinanceableFees=null;
        config.quoteWrapper.partnershipLevel='Diamond';
        config.quoteWrapper.paymentFrequency='Monthly';
        config.quoteWrapper.paymentTiming='Arrears';
        config.quoteWrapper.quoteCurrency='USD';
        config.quoteWrapper.quoteDescription='Test';
        config.quoteWrapper.quoteName='Test';
        config.quoteWrapper.quoteType='Loan';
        config.quoteWrapper.startDate=System.today();
        config.quoteWrapper.tradeIn='0';
        config.quoteWrapper.tradeInPayoff='0';
        config.quoteWrapper.quoteTemplateStartDate=System.today();
        config.quoteWrapper.quoteTemplateExpirationDate=System.today().addDays(7);
    }
}