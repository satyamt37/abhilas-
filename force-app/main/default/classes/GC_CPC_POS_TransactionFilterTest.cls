@isTest
public with sharing class GC_CPC_POS_TransactionFilterTest {
    
    @isTest
    static void getTransactionTypeTest(){
        List<Map<String,String>> result = GC_CPC_POS_TransactionFilterController.getTransactionType();
        
        Test.startTest();
            List<Schema.PicklistEntry> entries = POS_Transaction_Details__c.Transaction_Type__c.getDescribe().getPicklistValues();
			List<Map<String, String>> values = new List<Map<String, String>>();
            for (Schema.PicklistEntry entry : entries) {
                Map<String, String> valueMap = new Map<String, String>();
                valueMap.put('label', entry.getLabel());
                valueMap.put('value', entry.getValue());
                values.add(valueMap);
            }
        Test.stopTest();

        System.assert(result!=null);
    }
    
    @isTest
    static void getTransactionStatusTest(){
        List<Map<String,String>> result = GC_CPC_POS_TransactionFilterController.getTransactionStatus();
        
        Test.startTest();
            List<Schema.PicklistEntry> entries = POS_Transaction_Details__c.Transaction_Status__c.getDescribe().getPicklistValues();
            List<Map<String, String>> values = new List<Map<String, String>>();
            for (Schema.PicklistEntry entry : entries) {
                Map<String, String> valueMap = new Map<String, String>();
                valueMap.put('label', entry.getLabel());
                valueMap.put('value', entry.getValue());
                values.add(valueMap);
            }
        Test.stopTest();

        System.assert(result!=null);
    }
    
    @isTest
    static void testGetValuesForPicklist() {
        String contactId;
        List<POS_Dealer_Locations__c> testPOSDL = [SELECT Contact__c FROM POS_Dealer_Locations__c WHERE Contact__c <> '' WITH SECURITY_ENFORCED LIMIT 1];
        if(testPOSDL.size() > 0) {
            contactId = testPOSDL[0].Contact__c;
        }
        
        Test.startTest();
        List<POS_Dealer_Locations__c> result = GC_CPC_POS_TransactionFilterController.getValuesForPicklist();
        Test.stopTest();
        
        System.assert(result!=null);
    }
    
    @isTest
    static void testGetTransactionDetails() {
        User usr = [SELECT Id, Name, ContactId FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        Contact con = [Select Id, Name FROM Contact WHERE LastName = 'Test Contact' and Email = 'card_test@cat.com.invalid'LIMIT 1];
        POS_Dealer_Locations__c posAccess = [SELECT Id, Name, Dealer_Code__c, Contact__c, Dealer_Location_Code__c, Dealer_Name__c, Dealer_Location__c, Dealer_Location_Name__c FROM POS_Dealer_Locations__c WHERE (Contact__c =:con.Id AND Dealer_Location_Code__c = 'DC123') LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        List<String> type = new List<String>{API_POS_Constants.SALE, API_POS_Constants.FINANCING_OFFER};
        List<String> status = new List<String>{API_POS_Constants.OPEN_AUTH, API_POS_Constants.APPROVED};
        //List<String> dealerNames = new List<String>{'Dealer1', 'Dealer2'};
        //List<String> dealerLocations = new List<String>{'Location1', 'Location2'};
        
        List<String> dealerNames = new List<String>{posAccess.Dealer_Name__c};
        List<String> dealerLocations = new List<String>{posAccess.Dealer_Location_Code__c};
        Date startDate = Date.today();
        Date endDate = startDate.addDays(7);
		System.runAs(usr){
        Test.startTest();
        List<POS_Transaction_Details__c> result = GC_CPC_POS_TransactionFilterController.getTransactionDetails(type, status, dealerNames, dealerLocations, startDate, endDate);
        System.assert(result!=null);
        Test.stopTest();
        }
    }
    
    @testSetup
    static void setup() {
        //Create test Account
        Account acc = new Account (
            Name = 'Test Individual Account',
            AccountNumber = '9876543210',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'MX',
        	Account_Country__c = 'MX',
            SIC_Code__c = 'IBU'
        );
        insert acc;
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = acc.ID,
            Email = 'card_test@cat.com.invalid'      	
        );
        insert testContact;
        
         String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        User usercheck = new User(
                    ContactId = testContact.Id,
                    Username = username,
                    Email = 'bob@example.com',
                    FederationIdentifier = username,
                    FirstName = 'bob',
                    LastName = 'example',
                    Alias = 'Bob',
                    CommunityNickname = username,
                    ProfileID = profileId,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'es_MX',
                    LanguageLocaleKey = 'es_MX',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'MX',
                    Portal_Locale__c = 'es_MX',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheck;
     
        //Dealer Location
         Dealer_Location__c location1 = new Dealer_Location__c(
            Name='DC123',
            Address_Line_1__c='Test Line 1',
            Address_Line_2__c='Test Line 2',
            City__c='Test City 1',
            State__c='Test State 1',
            Postal_Code__c='45678',
            Country__c='MX',
            Dealer_Code__c='DC123',
            Dealer_Location_Name__c='DLNM1',
            API_User_Credentials__c='xxxxx-yyyy-111',
            Dealer_Name__c = 'DC123'
        );
        insert location1;
        
        //POS Dealer Location
        POS_Dealer_Locations__c posDealerLoc = new POS_Dealer_Locations__c(
        	
            Contact__c = usercheck.ContactId,
            Dealer_Location__c = location1.Id
       		
        );
        insert posDealerLoc;

        
        
    }
}