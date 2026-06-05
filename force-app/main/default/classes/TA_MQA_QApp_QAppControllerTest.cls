@isTest
private class TA_MQA_QApp_QAppControllerTest {
@TestSetup
	static void setupTestData() {
		CP_TestData.addPortalManagerOverageIDForTests();
		GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();

		TA_CountryCode__c countryCode = new TA_CountryCode__c(
				Name = 'United States',
				Country_Code__c = 'US'
		);
		insert countryCode;
        
        Account dealerAccount = GC_TestUtil.createDealerAccount('XX Dealer Account');
		User u = GC_TestUtil.createDealerUser(dealerAccount);
        String permissionSetDeveloperName = 'Dealer_Financial_Quote_Standard_Portal_User_Permission';
        Id dealerPSId = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        assignPS(u.Id, dealerPSId);

        TA_Country__c usSettings = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'];
        GC_TestUtil.createQuoteSettings(usSettings.Id);
    }

@future
    private static void assignPS(Id dealerUserId, Id dealerPSId){
        PermissionSetAssignment dealerUserPermission = new PermissionSetAssignment(
        AssigneeId = dealerUserId,
        PermissionSetId = dealerPSId
        );
        insert dealerUserPermission;
    }

@IsTest
    public static void testInsertAccount(){
        Account dealerAccount = [SELECT Id FROM Account WHERE dealer_code_del__c = 'XX Dealer Account' LIMIT 1];
        User u = [SELECT Id FROM User WHERE Email = 'testemail@cat.com' LIMIT 1];
		GC_TestUtil.shareAccountWithUser(dealerAccount.Id, u.Id);
        Account acc = new Account(
            Name = 'Test Account',
            Customer_Contact_Name__c = 'Test Tester',
            Business_Type__c = 'Business',
            Doing_Business_As_if_any__c = 'Unit Test Account',
            BillingStreet = '123 Street',
            BillingCity = 'City',
            BillingState = 'CA',
            BillingPostalCode = '55555',
            BillingCountry = 'US',
            Phone = '555-555-5555',
            Customer_Contact_Phone__c = '555-555-5555',
            Contact_Email__c = 'test@test.test'
        );
        Test.startTest();
        Id result;
        System.runAs(u){
            result = TA_MQA_QApp_QuoteApplicationController.insertAccount(acc);
        }
        Test.stopTest();
        Account insertedAccount = [SELECT Id, Name FROM Account WHERE Id = :result];
        System.assertEquals('Test Account', insertedAccount.Name, 'The account name should match the inserted value');
    }

@IsTest
    public static void testGetUserInfo(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        Account acc1 = new Account();
        acc1.Name = 'Test Account 1';
        insert acc1;
        Test.startTest();
        TA_MQA_QApp_QuoteApplicationController.UserInfoWrapper user = TA_MQA_QApp_QuoteApplicationController.getUserInfo(acc.Id, acc1.Id);
        Test.stopTest();
        System.assertNotEquals(null, user.startDate);
    }

@IsTest
    public static void testCalculateQuotes() {
        Account dealerAccount = [SELECT Id FROM Account WHERE dealer_code_del__c = 'XX Dealer Account' LIMIT 1];
        User u = [SELECT Id FROM User WHERE Email = 'testemail@cat.com' LIMIT 1];

        List<TA_QuoteSetting__c> quoteSettings = [
                SELECT Id, Database_Field__c, Field_Type__c, Default_Value__c, Sequence_Number__c,
                        English_Field_Name__c, Choices__c, TA_Allowed_Languages__c,
                        BOR_Field_Type__c, BOR_Default_Value__c, Default_Payment_Time_Frame__c, Available_Payment_Time_Frame__c,
                        Variance_Calculation__c, Max_Length__c,
                        Visible_to_Dealer__c, Visible_To_Employee__c, Override__c, Show_in_Quote_Letter__c,
                (
                        SELECT Id, QuoteSetting__c, English_Field_Name__c, Translated_Value__c, Translated_Choices__c
                        FROM QuoteTranslations__r
                        WHERE Language__c = 'en_US'
                )
                FROM TA_QuoteSetting__c
                WHERE Country_Field__c = :[SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'].Id
                AND RecordType.DeveloperName = 'TA_RT_Quote_Input_Record_Type'
                ORDER BY Sequence_Number__c
        ];

        Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings = new Map<String, TA_MQA_QuoteSettingWrapper>();
        
        TA_QuoteTranslation__c qt = new TA_QuoteTranslation__c();
//        qt.name='Test';
  //      insert qt;
        
        for (TA_QuoteSetting__c qs : quoteSettings) {
            quoteInputSettings.put(qs.Database_Field__c, new TA_MQA_QuoteSettingWrapper(qs,qt));
        }
        
  	IST__SuperTRUMP_Template__c suprTemp= new IST__SuperTRUMP_Template__c();
      suprTemp.CurrencyIsoCode='USD';
      suprTemp.isActive__c = TRUE;
      suprTemp.Name =  'Lease';
      insert suprTemp;
        
         Attachment attc = new Attachment();
      attc.ParentId = suprTemp.id;
      attc.body = blob.valueof('testing');
      attc.name ='Lease';
      insert attc;
        
      GC_CVA_Feature_Active__c features = new GC_CVA_Feature_Active__c();
      features.Name = 'QQ_ContentVersion';
      features.Active__c = true;
    	insert features;
      
      
         ContentVersion cvlist = new Contentversion(); 
         cvlist.Title = 'Lease'; 
         cvlist.PathOnClient = 'Lease'; 
         cvlist.VersionData = EncodingUtil.base64Decode('Unit Test Attachment Body'); 
        insert cvlist;
         
         ContentDocumentLink contentlink = new ContentDocumentLink();
         contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: cvlist.id].contentdocumentid;
         contentlink.ShareType = 'V';
         contentlink.Visibility = 'AllUsers'; 
         contentlink.LinkedEntityId= suprTemp.id;
         insert contentlink;

        // Create a test quote wrapper
        TA_MQA_QuoteWrapper quoteWrapper = new TA_MQA_QuoteWrapper();
        setQuoteWrapper(quoteWrapper);

        // Define other necessary input parameters
        Decimal dealerDiscount = 1;
        Decimal quoteStandardRate = 2;
        Decimal customerRate = 3;
        String realCustomerRate = '1.1';
        Decimal balloonPayment = 4;
        Decimal quoteOptions = 5;
        String newTransactionState = '';
        String quoteType = 'Lease';
        String quoteTerm = '60';
        String residualAmt = '1';
        String paymentTiming = 'Advance';
        String quoteMerchandisingDiscount = '';

        // Call the calculateQuotes method
        Test.startTest();
        System.runAs(u) {
            List<TA_QuoteDetails__c> quoteDetails = TA_MQA_QApp_QuoteApplicationController.calculateQuotes(
                quoteWrapper,
                quoteInputSettings,
                dealerDiscount,
                quoteStandardRate,
                customerRate,
                realCustomerRate,
                balloonPayment,
                quoteOptions,
                newTransactionState,
                quoteType,
                quoteTerm,
                residualAmt,
                paymentTiming,
                quoteMerchandisingDiscount
            );
            
            // Assert the results
            System.assertEquals(null, quoteDetails);
        }  
        Test.stopTest();
    }

    private static void setQuoteWrapper(TA_MQA_QuoteWrapper quoteWrapper){        
        quoteWrapper.products = new List<TA_Products__c>{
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
        quoteWrapper.quoteType='Lease';
        quoteWrapper.balloonPayment='100';
        quoteWrapper.commencementDate=null;
        quoteWrapper.customerRate='5.2';
        quoteWrapper.EPP_ESC='0';
        quoteWrapper.expirationDate=System.today().addDays(7);
        quoteWrapper.NewTransactionState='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';
        quoteWrapper.option=null;
        quoteWrapper.physicalDamageInsurance=null;
        quoteWrapper.quoteDate=null;
        quoteWrapper.quoteStandardRate='5.2';
        quoteWrapper.residualValue=null;
        quoteWrapper.riskRating=null;
        quoteWrapper.skipMonthsInterest=null;
        quoteWrapper.skipMonthsPayment=null;
        quoteWrapper.tax1='0';
        quoteWrapper.tax2=null;
        quoteWrapper.tax3=null;
        quoteWrapper.termInMonths='24';
        quoteWrapper.transactionAmount=null;
        quoteWrapper.transactionStartDate=null;
        quoteWrapper.additionalCosts='0';
        quoteWrapper.additionalFees='0';
        quoteWrapper.dealerDiscount='100';
        quoteWrapper.dealerNotes='Test';
        quoteWrapper.dealerSpecificAdditionalCosts=null;
        quoteWrapper.dealerSpecificAdditionalFees=null;
        quoteWrapper.dealerSpecificNonFinanceableCosts=null;
        quoteWrapper.dealerSpecificNonFinanceableFees=null;
        quoteWrapper.dealerSpecificTax1=null;
        quoteWrapper.dealerSpecificTax2=null;
        quoteWrapper.dealerSpecificTax3=null;
        quoteWrapper.downPayment='50';
        quoteWrapper.gracePeriod=null;
        quoteWrapper.nonFinanceableCosts=null;
        quoteWrapper.nonFinanceableFees=null;
        quoteWrapper.partnershipLevel='Diamond';
        quoteWrapper.paymentFrequency='Monthly';
        quoteWrapper.paymentTiming='Arrears';
        quoteWrapper.quoteCurrency='USD';
        quoteWrapper.quoteDescription='Test';
        quoteWrapper.quoteName='Test1';
        quoteWrapper.startDate=System.today();
        quoteWrapper.tradeIn='0';
        quoteWrapper.tradeInPayoff='0';
        quoteWrapper.quoteTemplateStartDate=System.today();
        quoteWrapper.quoteTemplateExpirationDate=System.today().addDays(7);
    }
}