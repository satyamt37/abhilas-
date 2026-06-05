@isTest
private class GC_OCA_Dealer_Model_AppendExtensionTest {
    @TestSetup
    static void testSetup(){
        Product2 pro2 = new Product2(Name='BXCDXXX', isActive=true);
        insert pro2;
        
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact testContact =  GC_OCA_TestDataGenerator.createContact(acc);
        User testUser = new User(
            Username = System.now().millisecond() + 'ttest12345@test.com',
            ContactId = testContact.Id,
            ProfileId = p.Id,
            Alias = 'ttest123',
            Email = 'ttestxyz@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'McTesty678OCATest',
            CommunityNickname = 'akttest12345',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = 'ttestxyz@test.com'
        );
        Database.insert(testUser);

        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        insert countryRec;

        // Create State record for US
        State_or_Territory__c state = new State_or_Territory__c(
            Name = 'TestState',
            Abbreviation__c = 'MX-TEST',
            Bureau_Abbreviation__c = 'MX-TEST',
            Country__c = countryRec.Id
        );
        insert state;
    }

    @isTest
    static void testGetContentVersionIdNull() {
        PageReference pageRef = Page.GC_OCA_Dealer_Model_Append;
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController controller = new ApexPages.StandardController(new Online_Credit_Application__c());
        GC_OCA_Dealer_Model_AppendExtension extension = new GC_OCA_Dealer_Model_AppendExtension(controller);

        Test.startTest();
        extension.getContentVersionId();
        Test.stopTest();
        System.assertEquals(null, extension.currentOCA.Name, 'currentOCA should be null');
    }

    @isTest
    static void testGetContentVersionId() {
        PageReference pageRef = Page.GC_OCA_Dealer_Model_Append;
        Test.setCurrentPage(pageRef);

        TA_Country__c countryRec = new TA_Country__c(
            Name='MEXICO',
            Country_Code__c='MEXICO',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            OCA_Industry__c = 'AGRICULTURE;COMMERCIAL SERVICES;EQUIPMENT SERVICES;FORESTRY;GENERAL CONSTRUCTION'
        );
        
        Account testAcc =  [SELECT Id from Account LIMIT 1];
        Contact testCont =  [Select Id FROM Contact LIMIT 1];

        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        if (dealerRecordTypeId == null) {
            List<RecordType> recordTypes = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND (DeveloperName LIKE '%Dealer%' OR Name LIKE '%Dealer%') AND IsActive = true LIMIT 1];
            if (!recordTypes.isEmpty()) {
                dealerRecordTypeId = recordTypes[0].Id;
            }
        }
        Account testDealer = new Account(
            Name = 'Test Dealer',
            RecordTypeId = dealerRecordTypeId,
            Enabled_for_OCA__c = true,
            Type = 'Dealer Account Type'
        );
        insert testDealer;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = testAcc.Id;
        oca.Business_Contact__c = testCont.Id;
        oca.CurrencyIsoCode='USD';
        oca.Are_you_oca_owner__c=true;
        oca.Owner_Type__c='Owner';
        oca.Credit_Amount__c=10000;
        oca.Invoice_Requested__c=false;
        oca.Prior_Bankruptcy__c='';
        oca.Status__c='Submitted';
        oca.Sales_Tax_Exempt__c=false;
        oca.Submitter_is_Owner__c=false;
        oca.PO_Required__c=false;
        oca.Business_Type__c='Sole Proprietor';
        oca.IsReviewed__c=true;
        oca.Last_Saved_Step__c='Review';
        oca.Dealer_Email__c='dealer@testmail.com';
        oca.Dealer__c='Dealer test Santoshi';
        oca.Primary_Contact_Name__c='US PDF Test User';
        oca.OCA_Locale__c='es_MX';
        oca.Primary_Applicant_Email__c='tonype.us@cat.com.fake';
        oca.Dealer_Contact__c=true;
        oca.PayNet_Time_on_File__c = '445';
        oca.OCA_Saved_State_Index_Number__c=6;
        oca.Product_Price__c=0.00;
        oca.isJointApp__c=false;
        oca.RecordTypeId=  GC_OCA_TestDataGenerator.getCatRecordTypeId();
        oca.Billing_Preference__c='Statement Billing';
        oca.Business_Phone__c='(233) 455-6775';
        oca.Business_Phone_Country_Code__c='US (+1)';
        oca.OCA_Submitted_Date__c = Date.today();
        oca.Dealer_Name__c = testDealer.Id;
		insert oca;
        
        Terms_and_Agreement__c termsAgreement = new Terms_and_Agreement__c(
            Account__c = testDealer.Id,
            Is_Active__c = true
        );
        insert termsAgreement;
        
        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Is_Primary__c = true,
            Signed__c = true
        );
        insert ocaOwner;
        
        ContentVersion cv = new ContentVersion(
            Title = 'Test Dealer Terms',
            PathOnClient = 'TestDealerTerms.pdf',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        
        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        Signed_Agreement__c sag = new Signed_Agreement__c(
            Name = 'Dealer Terms Accepted',
            Online_Credit_Application__c = oca.Id,
            Dealer_Agreement__c	= termsAgreement.Id
        );
        insert sag;
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = sag.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        ApexPages.StandardController controller = new ApexPages.StandardController(oca);
        GC_OCA_Dealer_Model_AppendExtension extension = new GC_OCA_Dealer_Model_AppendExtension(controller);

        Test.startTest();
        extension.getContentVersionId();
        Test.stopTest();

        ContentDistribution cd = [SELECT Id, ContentVersionId FROM ContentDistribution WHERE Name = 'AgreementAccepted' LIMIT 1];
        System.assertNotEquals(null, cd, 'ContentDistribution should not be null');
    }
}