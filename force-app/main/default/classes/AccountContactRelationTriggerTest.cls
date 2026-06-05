// Test class for AccountContact_Trigger_Utilty

@isTest
public class AccountContactRelationTriggerTest {
    
     @isTest
    public static Void createAccDataTestSharing(){  
        
        GP_TEstdata.addPortalManagerOverageIDForTests();    
        Account acct1 = GP_TEstdata.createTestAccount('Commercial_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct1.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
      
	     Account acct2 = new Account(
            Name = 'Test Commercial Account 2',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_132456',
            SIC_Code__c = 'IBU'
        );
        insert acct2;
        AccountShare manualShare = new AccountShare(
        AccountId           = acct2.Id,
        UserOrGroupId       = user.Id,
        AccountAccessLevel  = 'Read',
        OpportunityAccessLevel = 'None',
        RowCause            = 'Manual');
        insert manualShare;
        Test.startTest();
        System.runAs(user) {
        AccountContactRelation relation = new AccountContactRelation(
            AccountId = acct2.id,
            ContactId = contact.id,
            IsActive = true,
            enddate = system.today().adddays(5),
            StartDate = system.today()
        );

        insert relation;

        List<AccountShare> acctShare1 = [Select id from AccountShare where UserOrGroupId =:user.Id  ];
        
        System.assertequals(acctShare1.size() , 1);
        }
        Test.stopTest();
    }
    
    @isTest
    public static Void deleteAccDataTestSharing(){  
        
        GP_TEstdata.addPortalManagerOverageIDForTests();    
        Account acct1 = GP_TEstdata.createTestAccount('Commercial_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct1.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user2 = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = profileId,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user2;
	     Account acct2 = new Account(
            Name = 'Test Commercial Account 2',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_132456',
            SIC_Code__c = 'IBU'
        );
        insert acct2;
        AccountShare manualShare = new AccountShare(
        AccountId           = acct2.Id,
        UserOrGroupId       = user2.Id,
        AccountAccessLevel  = 'Read',
        OpportunityAccessLevel = 'None',
        RowCause            = 'Manual');
        insert manualShare;
        AccountContactRelation relation;
        System.runAs(user2) {
        relation = new AccountContactRelation(
            AccountId = acct2.id,
            ContactId = contact.id,
            IsActive = true,
            enddate = system.today().adddays(5),
            StartDate = system.today()
        );

        insert relation;
        }
        Test.startTest();
        delete relation;
        Test.stopTest();
        /*List<AccountShare> shares = [SELECT Id FROM AccountShare 
                                     WHERE AccountId = :acct2.Id 
                                       AND UserOrGroupId = :user2.Id 
                                       AND RowCause = 'Manual'];
        System.assertEquals(0, shares.size(), 'Manual share should be removed when ACR is deleted by internal user');*/
    }
}