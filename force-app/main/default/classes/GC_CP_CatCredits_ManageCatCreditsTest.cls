@isTest
public with sharing class GC_CP_CatCredits_ManageCatCreditsTest {
    @TestSetup
    static void makeData(){
        List<Account> accList=new List<Account>();
        
        TA_Country__c countryRec=new TA_Country__c(
            Name = 'MEXICO',
            Country_Code__c = 'MX',
            //GC_CA_PaymentSideBarMenuOptions__c = 'Card Summary;Transactions;Payment History;Statements;Pending Transaction Details;Rewards;Tax Information;Payment Options',
            GC_RR_Cat_Vantage_Support_Phone_Number__c = '800 263 2250',
            GC_CP_CatCredits_Intl__c = true
        );
        insert countryRec;
        
        TA_Country__c countryRecUS = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US',
            //GC_CA_PaymentSideBarMenuOptions__c = 'Card Summary;Transactions;Payment History;Statements;Pending Transaction Details;Rewards;Tax Information;Payment Options',
            GC_RR_Cat_Vantage_Support_Phone_Number__c = '800 263 2359',
            GC_CP_CatCredits_Intl__c = true
        );
        insert countryRecUS;
        
        Account cpcAccount = new Account(
            Name = 'PCC TEST ACCOUNT MX 40',
            AccountNumber = '7484100000000400',
            RecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId(),
            GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
            RR_CCID__c = '2969504605',
            CurrencyIsoCode = 'MXN',
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_CPC'
        );
        insert cpcAccount;
        //////////////
         Contact conRewards = new Contact(
            FirstName = 'RewardsContact',
            LastName = 'Test',
            Email = 'rewardscontact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English'
        );
        insert conRewards;
        // CCC Account
        Account cpcAccNA = new Account(
            Name = 'Test Cat Prepaid MX#test',
            Customer_Contact_Name__c = conRewards.Name,
            Email_to_send_Certificate__c = conRewards.Email,
            CurrencyIsoCode = 'USD',
            SOURCE__c = 'TSYS_VPP_US',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today().addDays(365),
            Program_Name__c = 'Cat Vantage Rewards Program',
            Prepaid_Credit_Amount__c = 150, 
            recordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
        );  
       	insert cpcAccNA;
        
        Account VirtualAccount = new Account(
            Name = 'PCC TEST ACCOUNT US 40',
            AccountNumber = '7484100000000401',
            RecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Virtual_Account_Type').getRecordTypeId(),
            GC_Record_Type__c = 'Virtual_Account_Type',
            RR_CCID__c = '297200000',
            CurrencyIsoCode = 'USD',
            Account_Country__c = 'US',
            SOURCE__c = 'TSYS_VPP_US',
            Credit_Type__c = 'Misc. Prepaids',
            VAN__c = '7484100000000401',
            Cat_Credit_Account_ID__c = cpcAccNA.Id
        );
        insert VirtualAccount;
        
        Account unisonCustomerAccount = new Account(
            Name = 'GLUYAS CONSTRUCCIONES, S.A. DE C.V. Test',
            CCAN__c = '319839',
            RecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Unison_Customer_Account_Type').getRecordTypeId(),
            GC_Record_Type__c = 'Unison_Customer_Account_Type',
            CurrencyIsoCode = 'USD',
            SOURCE__c = 'MX_CFMS_OU'
        );
        insert unisonCustomerAccount;
        
        Contact testContact  = new Contact(
            AccountId = unisonCustomerAccount.Id,
            FirstName = 'Ms mx', 
            LastName = 'Mexico Tester',
            Email = 'mxtestuser8@gmail.com.test',
            Reason_for_No_Mobile_Number__c ='Refused to provide.',
            Contact_Type__c ='Customer',
            Role__c = 'Other'    
        );
        insert testContact;
        Contact testContactNA  = new Contact(
            AccountId = unisonCustomerAccount.Id,
            FirstName = 'NA user', 
            LastName = 'NA Tester',
            Email = 'UtestuserNA@gmail.com',
            Reason_for_No_Mobile_Number__c ='Refused to provide.',
            Contact_Type__c ='Customer',
            Role__c = 'Other'    
        );
        insert testContactNA;
        
        User testUser = [SELECT Id, ProfileID FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        
        User user = new User(
            ContactId = testContact.Id,
            Username = 'mxtestuser8@gmail.com.test',
            Email = 'mxtestuser8@gmail.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Ms mx',
            LastName = 'Mexico Tester',
            Alias = 'mmexi',
            CommunityNickname = 'fpdporttest1',
            ProfileID = testUser.ProfileID,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'LatAm',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'NRLA', 
            Country__c = 'Mexico',
            Portal_Country__c ='MX',
            Portal_Locale__c ='es_MX'
        );
        insert user;
        User userNa = new User(
            ContactId = testContactNA.Id,
            Username = 'UtestuserNA@gmail.com.test',
            Email = 'UtestuserNA@gmail.com',
            FederationIdentifier = 'fpdportaltest2',
            FirstName = 'en_US',
            LastName = 'NA Tester',
            Alias = 'mmexi',
            CommunityNickname = 'fpdporttest2',
            ProfileID = testUser.ProfileID,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'LatAm',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'NRLA', 
            Country__c = 'United States',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US',
            Cat_Affiliation_Org_Code__c = '297200000'  
        );
        insert userNa;
    }
    
    @isTest
    public static void isInternationalEnabledTest(){
        Boolean isINTLActive;
        User testUser = [SELECT Id FROM User WHERE Username = 'mxtestuser8@gmail.com.test'];
        //tokenization is not needed for country here, testclass fix
        //String tokenData = '{"countryCode":"MX"}'; 
        //String resString = GC_RR_RewardsSummaryControllerTest.prepareEncodedData(tokenData);
        //String base64Token = EncodingUtil.base64Encode(Blob.valueOf(tokenData));
        //String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        Test.startTest();
        System.RunAs(testUser){
            isINTLActive = GC_CP_CatCredits_ManageCatCredits.isInternationalEnabled('MX');
        }
        Test.stopTest();
        
        System.AssertEquals(true, isINTLActive);
    }
    
    @isTest
    public static void linkCatCreditTest(){
        Boolean successResponse;
        User testUser = [SELECT Id FROM User WHERE Username = 'mxtestuser8@gmail.com.test'];
        Account cpcAccData = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'PCC TEST ACCOUNT MX 40' LIMIT 1];
        //String cpcAccNumber = cpcAccData.AccountNumber;
        //String cpcAccName = cpcAccData.Name;
        String mapData='{"cpcAccNumber":"'+cpcAccData.AccountNumber+'","cpcAccName":"'+cpcAccData.Name+'"}';
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(mapData));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        Test.startTest();
        System.RunAs(testUser){
            successResponse = GC_CP_CatCredits_ManageCatCredits.linkCatCredit(encryptedToken).isSuccess;
        }
        Test.stopTest();
        
        System.AssertEquals(true, successResponse);
    }
    @isTest
    public static void linkCatCreditTestNA(){
        Boolean successResponse;
        User testUser = [SELECT Id FROM User WHERE Username = 'UtestuserNA@gmail.com.test'];
        Account cpcAccData = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'PCC TEST ACCOUNT US 40' LIMIT 1];
        //String cpcAccNumber = cpcAccData.AccountNumber;
        //String cpcAccName = cpcAccData.Name;
        String mapData='{"cpcAccNumber":"'+cpcAccData.AccountNumber+'","cpcAccName":"'+cpcAccData.Name+'"}';
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(mapData));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        Test.startTest();
        System.RunAs(testUser){
            successResponse = GC_CP_CatCredits_ManageCatCredits.linkCatCredit(encryptedToken).isSuccess;
        }
        Test.stopTest();
        
        System.AssertEquals(true, successResponse);
    }
    @IsTest
    static void testLinkCatCreditWithInvalidToken() {
        Test.startTest();
        String invalidToken = 'invalidjsontoken';
        Account cpcAccData = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'PCC TEST ACCOUNT MX 40' LIMIT 1];
        //String mapData='{"cpcAccNumbe4r":"'+cpcAccData.AccountNumber+'","cpcAccName4":"'+cpcAccData.Name+'"}';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(invalidToken));
        //Test.setMock(HttpCalloutMock.class, new MockEncryptionUtility(invalidToken)); 
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        GC_Utility.DetailedResponse response = GC_CP_CatCredits_ManageCatCredits.linkCatCredit(encryptedToken);
        System.assertEquals(false, response.isSuccess, 'Expected failure due to invalid JSON token');
        Test.stopTest();
    }
    
}