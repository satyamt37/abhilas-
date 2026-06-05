@isTest
private class GP_CaseFromPortal_UT {
    //  Variables declaration.
    static User user1 ;


    static testMethod void CaseFromPortal_UT() {
        //  Call method to insert test data.     
        //user1 = utilTestCRMService.createPortalUser('FPD-Portal Partner');
         User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
         Group gp;
        
        gp = GP_TestData.insertnewGroup();
        GP_TestData.createCountrySettingsForChina();
        user1 = GP_TestData.createTestPortalUser();
        
        System.runAs ( thisUser ) {
        GP_TestData.updateSeuportedObjectForQueue(gp);  
        }

        //  Execute test as Admin user.  
        System.runAs(user1){
            Test.startTest();
            GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
            GP_CaseFromPortal.createNewCase('Subject', 'Buyout', null, null, 'Description Test', 'TEST-TEST', 'Cont-0001', '1 23434', 'CN');
            Test.stopTest();    
        }
    }
    
    static testMethod void CaseFromPortal_UT1() {
         User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
         Group gp;
        
        gp = GP_TestData.insertnewGroup();
        GP_TestData.createCountrySettingsForChina();
        user1 = GP_TestData.createTestPortalUser();
        
        System.runAs ( thisUser ) {
        GP_TestData.updateSeuportedObjectForQueue(gp);  
        }

        //  Execute test as Admin user.  
        System.runAs(user1){
            Test.startTest();
            try{
            
            GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
            GP_CaseFromPortal.createNewCase('Subject', 'Buyout', null, null, 'Description Test', 'TEST-TEST', 'Cont-0001', '1 23434', 'CNB');
            }catch(Exception e){
                System.debug('e.getTypeName():'+e.getTypeName());
                Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
                System.assertEquals(true, expectedExceptionThrown);
            }
            
            Test.stopTest();    
        }
    }

	 static testMethod void createNewCVADealerCase() {
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        Group gp;
        gp = GP_TestData.insertnewGroup();
        GP_TestData.createCountrySettingsForChina();
        Account testAccount = GC_TestUtil.createDealerAccount('00Z56700000');
        Contact testContact = GC_TestUtil.createContact(testAccount);
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
        Id FPDDealerPartnerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'].Id;
        user1 = new User(
				ContactId = testContact.Id,
				Username ='testDealerzOPfqKz5NSh3sJfMLLqiKaVLEZof8cJJ@fpd.cat.com',
				Email = 'test@gmail.com',
				FederationIdentifier ='1234',
				FirstName = 'Test',
				LastName = 'Dealer',
				Alias = 'testd',
				CommunityNickname = '1234',
				ProfileId = FPDDealerPartnerProfileId,
				Portal_Country__c = 'CN',
				PortalRole = 'Manager',
				LocaleSidKey = 'en_US',
				LanguageLocaleKey = 'en_US',
				TimeZoneSidKey = 'America/Los_Angeles',
				EmailEncodingKey='UTF-8'
			);
		insert user1;
        Contract_c__Share share = new Contract_c__Share(ParentId=contract.Id, UserOrGroupId=user1.Id, AccessLevel='Edit');
        insert share;
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(user1.Id);
        System.runAs ( thisUser ) {
            GP_TestData.updateSeuportedObjectForQueue(gp);  
        }
        System.runAs (user1) {
        Test.startTest();
        GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
        String response = GP_CaseFromPortal.createNewCase('Subject', System.Label.GC_CVA_Dealer_CVA_Request, System.Label.GC_CVA_Quotes_SubType, null, 'Description Test', 'TEST-TEST',contract.Name, '1 23434', 'CN');
        Test.stopTest();
        System.assertEquals('success', response.toLowerCase());
        }
    }


	static testMethod void createNewCaseForAccountTest() {
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
		Group gp;
	   
	   gp = GP_TestData.insertnewGroup();
	   GP_TestData.createCountrySettingsForChina();
	   List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
	   user1 = dealers[0];
	   System.runAs ( thisUser ) {
		   user1.Country = 'CN';
		   update user1;
		   GP_TestData.updateSeuportedObjectForQueue(gp);  
	   }
	   user1 = [SELECT Id, Country, AccountId FROM User WHERE Id = :user1.Id];

	   //  Execute test as Admin user.  
	   System.runAs(user1){
		   Test.startTest();
		   GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
		   String response = GP_CaseFromPortal.createNewCaseForAccount(user1.AccountId, 'Subject', System.Label.GC_CVA_Dealer_CVA_Request, System.Label.GC_CVA_Quotes_SubType, null, 'Description Test', 'TEST-TEST', 'Cont-0001', 'CN');
		   Test.stopTest();
		   System.assertEquals('success', response.toLowerCase());
	   }
   }

   static testMethod void createNewCaseForAccountExceptionTest() {
	User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
	Group gp;
   
   gp = GP_TestData.insertnewGroup();
   GP_TestData.createCountrySettingsForChina();
   user1 = GP_TestData.createTestPortalUser();
   
   System.runAs ( thisUser ) {
	GP_TestData.updateSeuportedObjectForQueue(gp);  
   }
   user1 = [SELECT Id, Country, AccountId FROM User WHERE Id = :user1.Id];

   //  Execute test as Admin user.  
   System.runAs(user1){
	   Test.startTest();
	   try{
	   
	   GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
	   GP_CaseFromPortal.createNewCaseForAccount(user1.AccountId, 'Subject', 'Buyout', null, null, 'Description Test', 'TEST-TEST', 'Cont-0001', 'CNB');
	   }catch(Exception e){
		   System.debug('e.getTypeName():'+e.getTypeName());
		   Boolean expectedExceptionThrown =  e.getTypeName().equals('System.EmailException') ? true : false;
		   System.assertEquals(true, expectedExceptionThrown);
	   }
	   
	   Test.stopTest();    
   }
}
   
    static testMethod void CaseFromPortal_InvoiceDeliveryOption() {
        //  Call method to insert test data.     
        //user1 = utilTestCRMService.createPortalUser('FPD-Portal Partner');
         User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
         Group gp;
        
        gp = GP_TestData.insertnewGroup();
        GP_TestData.createCountrySettingsForChina();
        Account testAccount = GC_TestUtil.createCustomerAccount('00Z56700000');
            testAccount.CCAN__c='1 23434';
            update testAccount;
            system.debug('testAccount:::' +testAccount);
            Contact testContact = GC_TestUtil.createContact(testAccount);
            Contract_c__c contract = GC_TestUtil.createContract(testAccount);
            user user1 = GC_TestUtil.createUser(testAccount);
        
        System.runAs ( thisUser ) {
        GP_TestData.updateSeuportedObjectForQueue(gp);  
        }

        //  Execute test as Admin user.  
        System.runAs(user1){
            Test.startTest();
            GP_CaseFromPortal gp1 = new GP_CaseFromPortal();    //  Create Customer Portal user.
            String response = GP_CaseFromPortal.createNewCase('Subject', 'Invoice Delivery Option', null, null, 'Description Test', 'TEST-TEST', 'Cont-0001', '1 23434', 'CN');
            Test.stopTest();    
            System.assertEquals('success', response.toLowerCase());
        }
    }
}