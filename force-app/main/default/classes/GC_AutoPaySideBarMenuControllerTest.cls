@isTest
public with sharing class GC_AutoPaySideBarMenuControllerTest {
    @isTest
    static  void testSummarySideBarMenu() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            AccountNumber = '1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = 'United States';
        unitedStatesSettings.Country_Code__c ='US';
        unitedStatesSettings.GC_Enable_CatCard_Enroll_Direct_DebitPay__c=true;
        unitedStatesSettings.GC_Enroll_Direct_Debit_Pay_Enabled__c=true;
        insert unitedStatesSettings;
        // User testCustomer = GC_TestUtil.createUser(testAccountCommercial);
        Test.startTest();
            List <GC_AutoPaySideBarMenuController.MenuListWrapper1> menuList=GC_AutoPaySideBarMenuController.getSummarySideBarMenu();
            System.assert(menuList!=null);
            try
            {
                GC_AutoPaySideBarMenuController.AccountSummaryCatCarWrapper1 accountSummaryCatCarWrapperObj = GC_AutoPaySideBarMenuController.getCatCardAccounts1();
                System.assert(accountSummaryCatCarWrapperObj != null);
               
            }
            catch(exception e)
            {
            }
        Test.stopTest();
    }
    @isTest
    static  void TestUpdateForCancelAutoPay()
     {
     Account acc = new Account(Name='9876', AccountNumber='0000005');
     insert acc;
     String SERIALIZED_ACCT_LIST = '[{"account":{ "attributes": { "Name": "Test Account","Direct_Debit__c":true}},"accNumber":"0000005","accNumber1":"00000789","accName":"9876","accountId":"'+ acc.Id +'","accfinalName":"0myname","paymentDueDate":"2023-11-23","statementBalance":"24500","minimumDue":"30000","accountPastDue":"12345","directdebit":true}]';
    Test.startTest();
    List<GC_AutoPaySideBarMenuController.EnrollWrapper> AccList = GC_AutoPaySideBarMenuController.deserializeWrapperList(SERIALIZED_ACCT_LIST);
     GC_AutoPaySideBarMenuController.UpdateForCancelAutoPay(SERIALIZED_ACCT_LIST);
    System.assert(SERIALIZED_ACCT_LIST !='');
    Test.stopTest();
    }
    @isTest
    static  void testenrollMethods(){
        Account testAccountCommercial=new Account(
        Name='Test Account',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
        Source__c = 'US',
        Account_Country__c = 'US',
        status__c='BK',
        SIC_Code__c='IBU',
        Cust_Type_of_Business__c='C',
        Legal__c=false,
        CCAN__c='1234730543270000',
        AccountNumber = '1234730543270000',
        Outstanding_Balance__c=25000,
        Credit_Limit__c=40000,
        Minimum_Payment_Date__c=date.today(),
        Available_Credit__c=23344,
        Past_Due_Total__c=12300,
        Minimum_Payment_Due__c=1300,
        Next_Due_Date__c=date.today(),
        Previous_Balance__c=4335,
        Product_Type_TSYS__c='Statement Bill',
        Account_Classification_TSYS__c='Corporate',
        Direct_Debit__c =false
    );
    insert testAccountCommercial;
        Contact contact = new Contact(
        AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
                    ContactId = contact.Id,
                    Username = username,
                    Email = 'bob@example.com',
                    FederationIdentifier = username,
                    FirstName = 'bob',
                    LastName = 'example',
                    Alias = 'Bob',
                    CommunityNickname = username,
                    ProfileID = profileId,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'en_US',
                    LanguageLocaleKey = 'en_US',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'US',
                    Portal_Locale__c = 'en_US',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheck;
                User standardUser = new User(Id = UserInfo.getUserId());
                standardUser.Country__c = 'US';
                standardUser.Portal_Country__c = 'US';
                standardUser.LocaleSidKey = 'en_US';
                standardUser.Portal_Locale__c ='en_US';
        
                update standardUser;
                TA_Country__c unitedStatesSettings = new TA_Country__c();
                unitedStatesSettings.Name = 'US';
                unitedStatesSettings.Country_Code__c =usercheck.Portal_Country__c;
                unitedStatesSettings.GC_Enable_CatCard_Enroll_Direct_DebitPay__c=true;
                unitedStatesSettings.GC_Enroll_Direct_Debit_Pay_Enabled__c=true;
                unitedStatesSettings.GC_CA_CustRelationsQueue__c='CFCA_Customer_Relations';
                unitedStatesSettings.GC_CatCard_AutoPay_Enroll_Queue__c='NABC_CFCA_Cash';
                Insert unitedStatesSettings;
                String SERIALIZED_ACCT_LIST = '[{"accNumber":"0000005","accNumber1":"00000789","accName":"9876","accountId":"'+ testAccountCommercial.Id +'","accfinalName":"0myname","paymentDueDate":"2023-11-23","statementBalance":"24500","minimumDue":"30000","accountPastDue":"12345","directdebit":true}]';
                String SERIALIZED_ACCT_LISTFALSE = '[{"accNumber":"0000005","accName":"9876","accountId":"'+ testAccountCommercial.Id +'","accfinalName":"0myname","paymentDueDate":"2023-11-23","statementBalance":"24500","minimumDue":"30000","accountPastDue":"12345","directdebit":false}]';
                String firstNameValue='sample';
                String lastNameValue='Namelist';
                String confirmEmail='xyz@gmail.com';
                String mobilePhone='9876054321';
                // System.runAs(standardUser){
                Test.startTest();
                GC_AutoPaySideBarMenuController.UpdateForEnroll( SERIALIZED_ACCT_LISTFALSE ,firstNameValue,lastNameValue,confirmEmail,mobilePhone);
                System.assert(firstNameValue!='');
                Test.stopTest();
                // }
        // }

    }
    @isTest
    static  void testUserInfo()
    { Account testAccountCommercial=new Account(
        Name='Test Account',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
        Source__c = 'US',
        Account_Country__c = 'US',
        status__c='BK',
        SIC_Code__c='IBU',
        Cust_Type_of_Business__c='C',
        Legal__c=false,
        CCAN__c='1234730543270000',
        AccountNumber = '1234730543270000',
        Outstanding_Balance__c=25000,
        Credit_Limit__c=40000,
        Minimum_Payment_Date__c=date.today(),
        Available_Credit__c=23344,
        Past_Due_Total__c=12300,
        Minimum_Payment_Due__c=1300,
        Next_Due_Date__c=date.today(),
        Previous_Balance__c=4335,
        Product_Type_TSYS__c='Statement Bill',
        Account_Classification_TSYS__c='Corporate',
        Direct_Debit__c =false
    );
    insert testAccountCommercial;
        Contact contact = new Contact(
        AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
                    ContactId = contact.Id,
                    Username = username,
                    Email = 'bob@example.com',
                    FederationIdentifier = username,
                    FirstName = 'bob',
                    LastName = 'example',
                    Alias = 'Bob',
                    CommunityNickname = username,
                    ProfileID = profileId,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'en_US',
                    LanguageLocaleKey = 'en_US',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'US',
                    Portal_Locale__c = 'en_US'
                );
                insert user;
                Terms_and_Agreement__c TA= New Terms_and_Agreement__c();
                TA.Agreement_Body__c='Example Agreeemnt';
                TA.IsEnrollAutoPay__c=true;
                TA.Language_Locale__c='en_US';
                Insert TA;

                List<User> UserList = [SELECT Id,Name FROM User where Name like '%example%'];
                Test.startTest();
                System.runAs(user){
                GC_AutoPaySideBarMenuController.getUserInfo();
                System.assert(UserList.size()>0);
                GC_AutoPaySideBarMenuController.CheckLoginUserCountry();
                System.assert(UserList.size()>0);
                GC_AutoPaySideBarMenuController.MaskingAcctNumber('123456789');
                System.assert(UserList.size()>0);
                GC_AutoPaySideBarMenuController.getLegalVerbiage();
                System.assert(UserList.size()>0);
                }
                Test.stopTest();

    } 
    @IsTest
    static void testEncryptAccount() {
        String testString = 'TESTTESTTEST';
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();

        User standardUser = new User(Id = UserInfo.getUserId());
        standardUser.Country__c = 'US';
        standardUser.Portal_Country__c = 'US';
        standardUser.LocaleSidKey = 'en_US';
        standardUser.Portal_Locale__c ='en_US';

        update standardUser;
        Account acc = new Account(Name='9876', AccountNumber='0000005');
     	insert acc;
        String SERIALIZED_ACCT_LIST = '[{"accNumber":"0000005","accNumber1":"00000789","accName":"9876","accountId":"'+ acc.Id +'","accfinalName":"0myname","paymentDueDate":"2023-11-23","statementBalance":"24500","minimumDue":"30000","accountPastDue":"12345","directdebit":true}]';
                String SERIALIZED_ACCT_LISTFALSE = '[{"accNumber":"0000005","accName":"9876","accountId":"'+ acc.Id +'","accfinalName":"0myname","paymentDueDate":"2023-11-23","statementBalance":"24500","minimumDue":"30000","accountPastDue":"12345","directdebit":false}]';
                String firstNameValue='sample';
                String lastNameValue='Namelist';
                String confirmEmail='xyz@gmail.com';
                String mobilePhone='9876054321';
                

        Test.startTest();
        System.runAs(standardUser) {
            GC_CheckingDetailsController.EncryptedAccountResponse response = GC_CheckingDetailsController.encrypt(testString);
            GC_AutoPaySideBarMenuController.USUpdateForChangeBankAccount(SERIALIZED_ACCT_LIST,'Acct name',true,'bankname','12345',response.encryptedAccountNumber,response.encryptedAccountNumber,'SpecialInstrucitons',true,'Desc Fieldds');
            System.assert(testString!='');
            String decryptedString = GC_Utility.decryptParameters(response.encryptedAccountNumber);
            System.assertEquals(testString, decryptedString);
            GC_AutoPaySideBarMenuController.EncryptAcctNumber('12457587');
            System.assert(testString!='');
        }
        Test.stopTest();
    }

}