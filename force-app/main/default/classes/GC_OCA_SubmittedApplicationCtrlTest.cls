/**
 * @description  Test class for GC_OCA_SubmittedApplicationController
 * @author
 * @date        2026-01-12
 * @version     1.0
 */
@IsTest
private class GC_OCA_SubmittedApplicationCtrlTest {
    @TestSetup
    static void setupData() {
        User portalOwner = createPortalAccountOwner();  
		User u = createCommunityUser(portalOwner);  
        System.runAs(u) {
            createDealersAndApplications(u.contactId);
            
            TA_Country__c us = new TA_Country__c();
            us.Name = 'US';
            us.Country_Code__c = 'US';
            us.GC_CA_Commercial_Account_Phone__c = '1-877-373-9510';
            us.GP_SupportPhone__c = '1-800-651-0567';
            insert us;
        }
 
    }

    @IsTest
    static void CheckForSubmittedApplicationTest() {
		User u = [select id, lastname from user where LastName = 'GC_OCA_SubmittedApplicationCtrlTest'];  
        Test.startTest();
        System.runAs(u) {
            GC_OCA_SubmittedApplicationController.uiDesignCheckWrapper designCheck = GC_OCA_SubmittedApplicationController.checkForSubmittedApplication();
            //System.assertEquals(true, hasSubmitted, 'Should be true when at least one submitted OCA exists');
        }
        Test.stopTest();
    }
    
    @IsTest
    static void getMyDealerCardInfoTest() {
		User u = [select id, lastname from user where LastName = 'GC_OCA_SubmittedApplicationCtrlTest'];  
        Test.startTest();
        System.runAs(u) {
            Account acc = GC_OCA_SubmittedApplicationController.getMyDealerCardInfo();
            System.assertNotEquals(NULL, acc);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void getSubmittedOCATest() {
        User u = [select id, lastname from user where LastName = 'GC_OCA_SubmittedApplicationCtrlTest'];  
        Test.startTest();
        System.runAs(u) {
            List<GC_OCA_SubmittedApplicationController.ocaWrapper> ocaList = GC_OCA_SubmittedApplicationController.getSubmittedOCA();
            System.assertNotEquals(NULL, ocaList);
        }
        Test.stopTest();
    }
    
    @isTest
    static void getCatSupportPhoneNumberTest() {
        GC_OCA_SubmittedApplicationController.catSupportWrapper check = GC_OCA_SubmittedApplicationController.getCatSupportPhoneNumber('US');
        System.assertNotEquals(NULL, check);
    }
    
    public static void createDealersAndApplications(Id contactId) {
      	Account dealer1 = new Account(Name = 'Dealer One', Enabled_for_OCA__c = true);
       	Account acc1 = new Account(Name = 'Acc One');
        insert new List<Account>{ dealer1, acc1 };
 		List<Online_Credit_Application__c> ocaList = new List<Online_Credit_Application__c>();
        
        ocaList.add(new Online_Credit_Application__c(
                Business_Contact__c = contactId,
                Account__c = acc1.id,
                Application_Type__c = 'OCA',
                Status__c = 'Submitted',
            	Last_Saved_Step__c = 'Sign and Submit',
                OCA_Submitted_Date__c = Date.today().addDays(-3),
                Dealer_Name__c = dealer1.Id
     	));
        insert ocaList;
      
    }
    
	private static User createPortalAccountOwner() {  
     	UserRole portalRole = new UserRole(DeveloperName = 'MyCustomRole', Name = 'My Role', PortalType='None' );  
     	insert portalRole;   
     	Profile sysProfile = [Select Id from Profile where name = 'System Administrator'];  
     	User portalOwnerusr = new User(  
         	Firstname='Demo',  
         	Lastname='PortalOwner',  
			UserRoleId = portalRole.Id,  
         	Email='demo.portalowner@cat.com',
            FederationIdentifier = 'demo.portalowner@cat.com',
         	Username = 'demo.portalOwner' + System.currentTimeMillis() + '@test.com',  
         	ProfileId = sysProfile.Id,  
         	Alias = 'demalss',  
         	EmailEncodingKey='UTF-8',  
         	LanguageLocaleKey='en_US',  
         	LocaleSidKey='en_US',  
         	TimeZoneSidKey = 'America/Los_Angeles'  
     	);  
     	Database.insert(portalOwnerusr);  
     	return portalOwnerusr;  
	}  
    
    private static User createCommunityUser(User portalOwner) {  
    	User communityUser ;
        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' WITH SYSTEM_MODE LIMIT 1];
     	System.runAs ( portalOwner ) {  
       		//Create account  
       		Account acc = new Account(  
           		Name = 'acc',  
           		OwnerId = portalOwner.Id,
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type')
       		);  
       		Database.insert(acc);  
       		//Create contact  
       		Contact con = new Contact(  
           		FirstName = 'conFirst',  
           		Lastname = 'conLast',  
           		AccountId = acc.Id,  
           		Email = 'con' + System.currentTimeMillis() + '@test.com'  
      	 	);  
       		Database.insert(con);  
       		communityUser = new User(  
           		Alias = 'tuser',
            	Email = 'tuser@example.com',
            	EmailEncodingKey = 'UTF-8',
            	LastName = 'GC_OCA_SubmittedApplicationCtrlTest',
            	LanguageLocaleKey = 'en_US',
            	LocaleSidKey = 'en_US',
            	TimeZoneSidKey = 'America/Los_Angeles',
            	Username = 'tuser-' + System.currentTimeMillis() + '@example.com',
            	ProfileId = p.Id,
           		ContactId = con.id,
            	FederationIdentifier = 'test@example.com',
            	Portal_Locale__c = 'en_US',
            	Portal_Country__c = 'US',
            	Country__c = 'US'  
       		);  
       		Database.insert(communityUser);  
     	}  
     	return communityUser;
	}
}