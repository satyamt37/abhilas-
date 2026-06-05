@isTest
private class GC_OCA_UpdateEncryptedStringHandlerTest {
    @TestSetup
    static void testSetup(){
        Product2 pro2 = new Product2(Name='BXCDXXX', isActive=true);
        insert pro2;
        
          GP_Properties__c GPPropertiesObj = new GP_Properties__c();
        GPPropertiesObj.name = 'OCA_Email_Link';
        GPPropertiesObj.long_value__c = '/RelatedParty';
        INSERT GPPropertiesObj;
        
        GP_Properties__c GPPropertiesObj2 = new GP_Properties__c();
        GPPropertiesObj2.name = 'GC_MyCATFinancial_Base_Url';
        GPPropertiesObj2.long_value__c = '/mycat.example';
        INSERT GPPropertiesObj2;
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

    @IsTest
    static void testUpdateEncryptedString() {
        User testUser = [SELECT Id from User where LastName = 'McTesty678OCATest'];
        System.runAs(testUser) {
            User currentUser =  GC_Utility.currentUser;
        }
        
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
        oca.Dealer_Name__c = testAcc.Id;
		insert oca;

        Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(oca.Id,testCont.Id,false);
        owner.Online_Credit_Application__c = oca.Id;
        owner.Is_Primary__c = false;
        owner.Related_Party_Type__c = 'Test';
        owner.Encrypted_String__c = GC_OCA_ApplicantInformationController.getEncryptedStringLink('abcd', 'em');
        
        update owner;

        // Call the method
        Test.startTest();
        GC_OCA_UpdateEncryptedStringHandler.updateEncryptedString(new List<Online_Credit_Application_Owner__c>{owner});
        Test.stopTest();

        // Verify the results
        owner = [SELECT Encrypted_String__c, Primary_Applicant_Name__c,Encrypted_String_Link__c FROM Online_Credit_Application_Owner__c WHERE Id = :owner.Id];
        System.assertNotEquals(null, owner.Encrypted_String__c, 'Expected Encrypted_String__c to be populated');
    }
}