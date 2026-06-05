@isTest
private class GP_SiebelServiceRequest_UT {
    
   static testMethod void testContactSR()
   {
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
        User user = GP_Testdata.createTestPortalUser();
        
        //Set<String> cont = new Set<String>{'12345', '678910'};
        System.RunAs(user){
        String name='Bob Jones';
        String email='test@example.com';
        String phone='216-555-1234';
        String message='Test Message';
        String reason='Because';
        String Account = 'This Account';
        String cont='001-1223-11111';
        String addressType='BUSINESS';
        String street1 = '123 Maine St.';
        String street2 = 'Floor 12345';
        String city = 'Cityville';
        String state = 'OH';
        String zip = '12345';
        String country = 'CN';
        String countryCode = '1';
        String actualDescription = sr.createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
        
        sr.contactSR(name, email, phone, reason, message,  country, Account, cont);
        system.assertNotEquals(sr, null);
        } 
   }
   
   static testMethod void testaddressChangeSR()
   {
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
        User user = GP_Testdata.createTestPortalUser();
        //Set<String> cont = new Set<String>{'12345', '678910'};
        System.RunAs(user){
        String name='Bob Jones';
        String email='test@example.com';
        String phone='216-555-1234';
        String message='Test Message';
        String reason='Because';
        String Account = 'This Account';
        String cont='001-1223-11111';
        String addressType='BUSINESS';
        String street1 = '123 Maine St.';
        String street2 = 'Floor 12345';
        String city = 'Cityville';
        String state = 'OH';
        String zip = '12345';
        String country = 'CN';
        String locale = 'zh_CN';
        String countryCode = '1';
        
        String[] contracts=new String[]{'12345', '678910'};
        
        sr.addressChangeSR(contracts,name, email, phone, addressType,street1,street2,city,state,zip,country,locale);
        
        system.assertNotEquals(sr, null);
        } 
   }

   static testMethod void testaddressChangeSR2()
   {
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
		User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
		Group gp = GP_TestData.insertnewGroup();
		TA_Country__c country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'CN'];
		country.GC_CA_AddressChangeQueue__c = 'TEST-TEST';
		update country;
		System.runAs ( thisUser ) {
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
        User user1 = GP_Testdata.createTestPortalUser();
		user1 = [SELECT Id, AccountId, Account.Name FROM User WHERE Id = :user1.Id];
        //Set<String> cont = new Set<String>{'12345', '678910'};
        System.RunAs(user1){
			String name='Bob Jones';
			String email='test@example.com';
			String phone='216-555-1234';
			String message='Test Message';
			String reason='Because';
			String Account = 'This Account';
			String cont='001-1223-11111';
			String addressType='BUSINESS';
			String street1 = '123 Maine St.';
			String street2 = 'Floor 12345';
			String city = 'Cityville';
			String state = 'OH';
			String zip = '12345';
			String countryName = 'CN';
			String locale = 'zh_CN';
			String countryCode = '1';
			String[] contracts=new String[]{'12345', '678910'};
			
			GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
			sr.addressChangeSR(user1.AccountId, name, new List<String>{user1.Account.Name, Account}, email, phone, addressType,street1,street2,city,state,zip,countryName,locale);
			
			system.assertNotEquals(sr, null);
        } 
   }
   
   
   static testMethod void testinvoiceDeliverySR()
   {
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
        User user = GP_Testdata.createTestPortalUser();
        //Set<String> cont = new Set<String>{'12345', '678910'};
        System.RunAs(user){
        String name='Bob Jones';
        String email='test@example.com';
        String phone='216-555-1234';
        String message='Test Message';
        String reason='Because';
        String Account = 'This Account';
        String cont='001-1223-11111';
        String addressType='BUSINESS';
        String street1 = '123 Maine St.'; 
        String street2 = 'Floor 12345';
        String city = 'Cityville';
        String state = 'OH';
        String zip = '12345';
        String country = 'CN';
        String locale = 'zh_CN';
        
        String[] contracts=new String[]{'12345', '678910'};
        
        sr.invoiceDeliverySR(contracts,'001-10000-000','Email','cDeliveryEmail','CN');
        //sr.invoiceDeliverySR(contracts,'001-10000-000','Both','cDeliveryEmail','CN');
        //sr.invoiceDeliverySR(contracts,'001-10000-000','test','cDeliveryEmail','CN');
        
        system.assertNotEquals(sr, null);
        } 
   }
   
   
   
   static testMethod void testaddressChangeByCCANSR()
   {
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
        User user = GP_Testdata.createTestPortalUser();
        System.RunAs(user){
        Set<String> ccans = new Set<String>{'12345', '678910'};
        String firstContract = '12345';    
        String name='Bob Jones';
        String email='test@example.com';
        String phone='216-555-1234';
        String message='Test Message';
        String reason='Buyout';
        String Account = 'This Account';
        String addressType='BUSINESS';
        String street1 = '123 Maine St.';
        String street2 = 'Floor 12345';
        String city = 'Cityville';
        String state = 'OH';
        String zip = '12345';
        String country = 'CN';
        String locale = 'en_US';
        String countryCode = '1';
        String actualDescription = sr.createAddressChangeDescription(name, email, phone, addressType, street1, street2, city, state, zip, country);
        
        sr.addressChangeByCCANSR(ccans,  firstContract,  name,  email,  phone,  addressType,  street1,  street2,  city,  state,  zip,  country,  locale);
        system.assertNotEquals(sr, null); 
        }
   }
 
    //kjhb
    //
    static testMethod void testCreateAddressChangeDescription(){
    GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
    String name='Bob Jones';
    String email='test@example.com';
    String phone='216-555-1234';
    String addressType='BUSINESS';
    String street1 = '123 Maine St.';
    String street2 = 'Floor 12345';
    String city = 'Cityville';
    String state = 'OH';
    String zip = '12345';
    String country = 'CN';
    String countryCode = '1';
    String actualDescription = sr.createAddressChangeDescription(name, email, '+'+ countryCode + ' ' + phone, addressType, street1, street2, city, state, zip, country);
    String expectedDescription = addressType +'\n'+
                  street1 +'\n'+
                  street2 +'\n'+
                  city +', ' + state +', ' + zip + ' ' + country +'\n' +
                  '\n'+
                  name +'\n' +
                  '+'+countryCode + ' '+phone +'\n' +
                  email +'\n';
        system.debug('expected::>:>'+expectedDescription);
        system.debug('Actual message::>:'+actualDescription);
    system.assertEquals(expectedDescription, actualDescription);
  }

   static testMethod void testGetContractsPartOfDescription(){
    GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
    String[] contracts = new String[]{'12345', '678910'};
    String actualDescription = sr.getContractsPartOfDescription(contracts);
    String expectedDescription = 'Contracts to change: \n'+
                  '12345\n'+
                  '678910\n';
    system.assertEquals(expectedDescription, actualDescription);
  }

   static testMethod void testGetCCANPartOfDescription(){
    GP_SiebelServiceRequest sr = new GP_SiebelServiceRequest();
    Set<String> ccans = new Set<String>{'12345', '678910'};
    String actualDescription = sr.getCCANPartOfDescription(ccans);
    String expectedDescription = 'CCANs to change: \n'+
                  '678910\n'+
                  '12345\n';
    system.assertNotEquals(sr, null);
  }

  	static testMethod void testCvaDealerContactSR_GCCA(){
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
		Group gp;
		User user1;
		gp = GP_TestData.insertnewGroup();
		GP_TestData.createCountrySettingsForChina();
		TA_Country__c country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'CN'];
		country.GC_CVA_Quotes_Queue__c = 'TEST-TEST';
		update country;
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		user1 = dealers[0];
		System.runAs ( thisUser ) {
			user1.Country = 'CN';
			user1.Portal_Country__c = 'CN';
			update user1;
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
		user1 = [SELECT Id, Name, Contact.Email, Country, Portal_Country__c, AccountId FROM User WHERE Id = :user1.Id];
		Case sr = new Case(
			Subject = System.Label.GC_CVA_Quotes_Inquiry_Subject,
			SuppliedName = user1.Name,
			SuppliedPhone = '555-555-5555', 
			SuppliedEmail = user1.Contact.Email, 
			Description = 'Testing',
            Type = GP_Utility.getCaseType(System.Label.GC_CVA_Quotes_Inquiry_Subject),
            Sub_Type__c = System.Label.GC_CVA_Quotes_SubType
		);
        insert sr;
		String testSubject = System.Label.GC_CVA_Quotes_Inquiry_Subject;
		String testSubType = System.Label.GC_CVA_Quotes_SubType;
		String testType = GP_Utility.getCaseType(sr.Subject);

		//  Execute test as Admin user.  
		System.runAs(user1){
			Test.startTest();
			GP_SiebelServiceRequest gp1 = new GP_SiebelServiceRequest();    //  Create Customer Portal user.
			gp1.contactSR_GCCA(sr, GC_Utility.CVA_INQTYPE, 'CN', user1.AccountId, 'Cont-0001');
			Test.stopTest();
		}
        sr.OwnerId = gp.Id;
        update sr;
	   	List<Case> testCases = [
			SELECT Id FROM Case 
			WHERE Subject = :testSubject AND Type = :testType AND Sub_Type__c = :testSubType AND OwnerId = :gp.Id
		];
		System.assertEquals(1, testCases.size());
  	}

	
  	static testMethod void testCvaDealerContactSR_GCCA2(){
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
		Group gp;
		User user1;
		gp = GP_TestData.insertnewGroup();
		GP_TestData.createCountrySettingsForChina();
		TA_Country__c country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'CN'];
		country.GC_CVA_Fulfillment_Queue__c = 'TEST-TEST';
		update country;
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		user1 = dealers[0];
		System.runAs ( thisUser ) {
			user1.Country = 'CN';
			user1.Portal_Country__c = 'CN';
			update user1;
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
		user1 = [SELECT Id, Name, Contact.Email, Country, Portal_Country__c, AccountId FROM User WHERE Id = :user1.Id];
		Case sr = new Case(
			Subject = System.Label.GC_CVA_Fulfillment_Inquiry_Subject,
			SuppliedName = user1.Name,
			SuppliedPhone = '555-555-5555', 
			SuppliedEmail = user1.Contact.Email, 
			Description = 'Testing',
            Type = GP_Utility.getCaseType(System.Label.GC_CVA_Fulfillment_Inquiry_Subject),
            Sub_Type__c = System.Label.GC_CVA_Fulfillment_SubType
		);
		String testSubject = System.Label.GC_CVA_Fulfillment_Inquiry_Subject;
		String testSubType = System.Label.GC_CVA_Fulfillment_SubType;
		String testType = GP_Utility.getCaseType(sr.Subject);
		insert sr;
		//  Execute test as Admin user.  
		System.runAs(user1){
			Test.startTest();
			GP_SiebelServiceRequest gp1 = new GP_SiebelServiceRequest();    //  Create Customer Portal user.
			gp1.contactSR_GCCA(sr, GC_Utility.CVA_INQTYPE, 'CN', user1.AccountId, 'Cont-0001');
			Test.stopTest();
		}
        sr.OwnerId = gp.Id;
        update sr;
	   	List<Case> testCases = [
			SELECT Id FROM Case 
			WHERE Subject = :testSubject AND Type = :testType AND Sub_Type__c = :testSubType AND OwnerId = :gp.Id
		];
		System.assertEquals(1, testCases.size());
  	}
}