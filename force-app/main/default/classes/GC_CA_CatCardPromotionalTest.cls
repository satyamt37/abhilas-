/*<!--
- @author  CAT FI Perficient
- @date    20 NOV 2020
- @group 
-
- @description
- It is test class for  GC_CA_CatCardPromotionalController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 20 NOV 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@isTest 
public class GC_CA_CatCardPromotionalTest {
    @TestSetup
    static void createPrepaidAccounts(){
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
            FPD_Office__c='Support',
            Country__c = 'US',
            IsActive=true
        );
        insert usercheck;
        //User standardUser = new User(Id = UserInfo.getUserId());
        //standardUser.Country__c = 'US';
        //standardUser.Portal_Country__c = 'US';
        //standardUser.LocaleSidKey = 'en_US';
        //standardUser.Portal_Locale__c ='en_US';
        //update standardUser;
        
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = 'US';
        unitedStatesSettings.Country_Code__c =usercheck.Portal_Country__c;
        unitedStatesSettings.CatCardPromoPageNewView__c=true;
        Insert unitedStatesSettings;
    }
    
    //Test method for getCatCardPromotionalUrl()
    @isTest 
    static void testCaseOne() {
        Test.startTest();
        User usr = [SELECT Id, Name FROM User WHERE  IsActive=true LIMIT 1];
        System.runAs(usr){
            GC_CA_CatCardPromotionalController.CatCardPromotionalWrapper myCardUrlObj = GC_CA_CatCardPromotionalController.getCatCardPromotionalUrl();
            Test.stopTest();
            System.assert(myCardUrlObj!=null);
        }
    } 
    @isTest 
    static void testCaseGetCatCardPromoView() {
        Test.startTest();
        User usr = [SELECT Id, Name FROM User WHERE  email= 'bob@example.com' LIMIT 1];
        system.runAs(usr){
            TA_Country__c countryRecord=[Select Id,Name,CatCardPromoPageNewView__c,Country_Code__c from TA_Country__c where Country_Code__c ='US'];
            Boolean resultView=GC_CA_CatCardPromotionalController.getCatCardPromoView();
            System.assertEquals(resultView,true);
        }
        Test.stopTest();
        //}
    }
    @isTest 
    static void testGetIsGuestUser() {
        User guestUser = [SELECT Id,Name,IsActive FROM User WHERE  FirstName = 'bob' AND IsActive = true LIMIT 1];
        guestUser.LastName ='MyCATFinancial Site Guest User';
        update guestUser;
        Test.startTest();
        Boolean resultView=GC_CA_CatCardPromotionalController.isGuestUser();
        System.assertEquals(resultView,false);
        Test.stopTest();
        
        //User guestUser = [SELECT Id,Name,IsActive FROM User WHERE Name = 'MyCATFinancial Site Guest User' AND IsActive = true];
        
    }
}