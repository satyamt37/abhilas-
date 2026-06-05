@isTest
public class GC_PreferencesCenterTest {

    @testSetup
    private static void setup(){
        List<Account> acctList = new List<Account>{};
        List<Contact> ctList = new List<Contact>{};
        Map<String, Contact> ctMap = new Map<String, Contact>{};
        List<User> usrList = new List<User>{};
        Account acct;
        Contact ct;
        User usr;		
        
        GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();
        
        acct = new Account(
            Name = 'pcTestAccount0',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'FCC',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Dealer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount2',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US_CFSC_OU',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount3',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        insert acctList;
        
        ct = new Contact(
            AccountId = acctList[0].id,
            FirstName = 'Customer',
            LastName = acctList[0].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
        	CRMi_Contact_Id__c = 'fake000' + 1,
            PC_Text_Alert_1__c = TRUE,  // test an already subscribed customer
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = FALSE
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[1].id,
            FirstName = 'Dealer',
            LastName = acctList[1].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Dealer',		// test a dealer
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
            CRMi_Contact_Id__c = 'fake000' + 1,
            //PC_Text_Alert_1__c = FALSE,
            PC_Email_Alert_10__c = FALSE,	// test a dealer
            dealer_unsubscribe__c = TRUE	// test an unsubscribed dealer
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[2].id,
            FirstName = 'Customer',
            LastName = acctList[2].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = null,
            CRMi_Contact_Id__c = 'fake000' + 1,
            PC_Text_Alert_1__c = FALSE, 
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = TRUE		// test an unsubscribed customer
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[3].id,
            FirstName = 'Customer',
            LastName = acctList[3].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
            CRMi_Contact_Id__c = null,	// test a null crmi id / subscriber id
            PC_Text_Alert_1__c = FALSE,
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = TRUE		// test an unsubscribed customer
        );
        ctList.add(ct);
        insert ctList;
        
        for(Contact cti : [SELECT Id, FirstName, LastName, MobilePhone, Email FROM Contact WHERE LastName like 'pcTestAccount%']){
            ctMap.put(cti.LastName, cti);
        }        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        usr = new User(
            ContactId = ctMap.get('pcTestAccount0').Id,
            MobilePhone = ctMap.get('pcTestAccount0').MobilePhone,
            Username = ctMap.get('pcTestAccount0').Email,
            Email = ctMap.get('pcTestAccount0').Email,
            FederationIdentifier = ctMap.get('pcTestAccount0').Email,
            FirstName = ctMap.get('pcTestAccount0').FirstName,
            LastName = ctMap.get('pcTestAccount0').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount0').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount1').Id,
            MobilePhone = ctMap.get('pcTestAccount1').MobilePhone,
            Username = ctMap.get('pcTestAccount1').Email,
            Email = ctMap.get('pcTestAccount1').Email,
            FederationIdentifier = ctMap.get('pcTestAccount1').Email,
            FirstName = ctMap.get('pcTestAccount1').FirstName,
            LastName = ctMap.get('pcTestAccount1').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount1').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount2').Id,
            MobilePhone = ctMap.get('pcTestAccount2').MobilePhone,
            Username = ctMap.get('pcTestAccount2').Email,
            Email = ctMap.get('pcTestAccount2').Email,
            FederationIdentifier = ctMap.get('pcTestAccount2').Email,
            FirstName = ctMap.get('pcTestAccount2').FirstName,
            LastName = ctMap.get('pcTestAccount2').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount2').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount3').Id,
            MobilePhone = ctMap.get('pcTestAccount3').MobilePhone,
            Username = ctMap.get('pcTestAccount3').Email,
            Email = ctMap.get('pcTestAccount3').Email,
            FederationIdentifier = ctMap.get('pcTestAccount3').Email,
			FirstName = ctMap.get('pcTestAccount3').FirstName,
            LastName = ctMap.get('pcTestAccount3').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount3').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        insert usrList;
    }
    
    @isTest
    public static void getcontactInfo_shouldGetInfo(){
        User u1 = [SELECT Id FROM User WHERE lastName like 'pcTestAccount%' LIMIT 1];
        Test.startTest();
        System.runAs(u1) {
            GC_PreferencesCenter.ResponseWrapper wr = GC_PreferencesCenter.getcontactInfo();
            System.assertNotEquals(null, wr);
        }
        Test.stopTest();
    }
    
    @isTest
    public static void getAccountTypes_shouldGetInfo(){
        User u1 = [SELECT Id FROM User WHERE lastName like 'pcTestAccount%' LIMIT 1];
        Test.startTest();
        System.runAs(u1) {
            GC_PreferencesCenter.UsrAcctTypesItem ati = GC_PreferencesCenter.getAccountTypes();
            System.assertNotEquals(null, ati.hasCatCard);
        }
        Test.stopTest();
    }
    
    @isTest
    public static void updateUserData_shouldSaveVals(){
        User u1 = [SELECT Id, ContactId, Username, Email FROM User WHERE lastName like 'pcTestAccount%' LIMIT 1];
        String val = 'updateUserData@cat.com.test';
        String jsonStr =
            '{"usrRec":{"Id":"'+ u1.Id +'","Username":"'+ u1.Username +'",'+
            '"ContactId":"'+ u1.ContactId +'","Contact":{"PC_Email_Alert_1__c":false,'+
            '"Id":"'+ u1.ContactId +'"}},"userEmail":"'+ val +'","AlertsEmail1":false,'+
            '"AlertsEmail2":false,"AlertsEmail3":true,"AlertsEmail4":false,"AlertsEmail5":false,"AlertsEmail6":false,"AlertsEmail7":false,'+
            '"AlertsEmail8":false,"AlertsEmail9":false,"AlertsEmail10":false,"AlertsEmail11":false, "AlertsEmail12":false,"AlertsEmail13":true,"AlertsText1":false,"AlertsText2":false,"AlertsText3":false,'+
            '"AlertsText4":false,"AlertsText5":false,"AlertsText6":false,"AlertsText7":false,"AlertsText8":false,"AlertsText9":false,"AlertsText10":false,"AlertsText11":false,"AlertsText12":false}';
        Test.startTest();
        System.runAs(u1) {
            GC_Utility.DetailedResponse dresp = GC_PreferencesCenter.updateUserData(jsonStr);
        }
        Test.stopTest();
        User u1after = [SELECT Id, ContactId, Email FROM User WHERE Id =: u1.Id LIMIT 1];
        System.assert(val.equalsIgnoreCase(u1after.Email));
    }
    
    @isTest
    public static void initInnerClasses(){
        GC_PreferencesCenter.PreferencesObject p = new GC_PreferencesCenter.PreferencesObject();
    }
    //Start new added for cover get Dependent picklist value
    static testmethod void testGetDependentPicklist() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
				 Map<String, List<String>> data = GC_PreferencesCenter.getDependentPicklist();
                System.assert(data != null);
		}

	}
    // end new added for cover get Dependent picklist value
    
    static testmethod void testGetDependentPicklistValues() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
				Map<String, List<GC_CA_Utility.RolePick>> data = GC_PreferencesCenter.getDependentPicklistValues();
                System.assert(data != null);
		}

	}

}