@IsTest
public class GC_AmortizationControllerTest {

    @testSetup
    static void setupTestData() {
        Account testAccount = GC_TestUtil.createCustomerAccount('test');
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);
    }

    static TestMethod Void testGetContractDetails() {

        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];

        Contract_c__c testContract = GC_AmortizationController.getContractDetails(contract.Id);
        system.assertEquals(testContract.Id, contract.Id);
        system.assertEquals(testContract.Name, contract.Name);
        system.assertEquals(testContract.Account__r.Name, contract.Account__r.Name);
    }
    //SP 10_01 Begins
    static testMethod Void getCustomerInvoiceTest(){
		String userLanguage = GC_Utility.getLanguageStr(UserInfo.getLocale());
        TA_Country__c country = new TA_Country__c();
        User  u = [SELECT Id, Portal_Country__c FROM User Where Id =: UserInfo.getUserId() LIMIT 1];
        country.Name = u.Portal_Country__c;
        country.Country_Code__c = u.Portal_Country__c;
		List<String> documents = new List<String>{
			u.Portal_Country__c + '_gc-amortization_test1-' + userLanguage + '.pdf',
			u.Portal_Country__c + '_gc-amortization_test2-' + userLanguage
		};
		country.Message_Box_Documents__c = String.join(documents,';');
		insert country;
		List<ContentVersion> cvList = new List<ContentVersion>();
		for(String doc : documents){
			Blob bodyBlob=Blob.valueOf('Unit Test TestGetDocumentData'); 
			cvList.add(
				 new ContentVersion(
					Title = doc,
					PathOnClient='/' + doc + '.pdf',
					VersionData = bodyBlob,
					Origin = 'H'
				)
			);
		}
        insert cvList;
		List<ContentDocumentLink> cdLinks = new List<ContentDocumentLink>();
		for(ContentVersion cv : [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :cvList]){
			cdLinks.add(
				new ContentDocumentLink(
					LinkedEntityId = country.Id,
					ShareType = 'I',
					Visibility = 'AllUsers',
					ContentDocumentId = cv.ContentDocumentId
				)
			);
		}
        insert cdLinks;
		Test.startTest();
		List<ContentDocumentLink> result = GC_AmortizationController.getCustomerInvoice();
        test.stopTest();
		Assert.areEqual(cdLinks.size(), result.size());
    }
    //SP 10_01 ends
    
    static testMethod void testGetPathPrefix() {
        String pathPrefix;
        Test.startTest();
        pathPrefix = GC_AmortizationController.getPathPrefix();
        System.assertNotEquals(null, pathPrefix);
        Test.stopTest();
    }
    
    static testMethod void testGetUrlToRedirect() {
        insert new GP_Properties__c(name = 'MCF_AmortErrorPageURL', Long_Value__c = 'test');
        String redirectUrl;
        Test.startTest();
        redirectUrl = GC_AmortizationController.getUrlToRedirect();
        System.assertNotEquals(null, redirectUrl);
        Test.stopTest();
    }
    

    @IsTest
    public static void testGetNLCustomerInvoice() {
        
         User testUser = createTestPortalUserNL();

        System.runAs(testUser) {
            Contract_c__c testContract = new Contract_c__c(Name = '10411',SOURCE__c = 'NL_CFSN_OU',Country_Code__c = 'US');
            insert testContract;
            
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName = 'Customer_Statement'].EBS_Instance__c; //SP2
            
            TA_Country__c testCountry = new TA_Country__c(Country_Code__c = 'NL');
            insert testCountry;
            
            GP_Properties__c testProperties = new GP_Properties__c(Name = 'GC_CustomerStatementList', long_value__c = 'https://example.com/error');
            insert testProperties;
            String transResponse = '{"transactionId":"'+testContract.Name+'","ebsResponse":"SUCCESS","customerStatementPDF":"JVBERi0xLjQNCiXi48+DQpzdGFydHhyZWYNCjYwMzY3NA0KJSVFT0YNCg==","status":{"statusCode":"GCS-500000","message":"SUCCESS","severity":"INFO"}}';
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(transResponse));
        
            Test.startTest();
            String result = GC_AmortizationController.getNLCustomerInvoice(testContract.Id);
    
            Test.stopTest();
        }

        
    }

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private String mockResponse;

        public MockHttpResponseGenerator(String mockResponse) {
            this.mockResponse = mockResponse;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(200);
            res.setBody(mockResponse);
            return res;
        }
    }

    @IsTest
    public static void testGetCountrySettings() {
       
        TA_Country__c testCountry = new TA_Country__c(Country_Code__c = 'US');
        insert testCountry;
        
        User testUser = createTestPortalUser();

        System.runAs(testUser) {
            Test.startTest();
            TA_Country__c result = GC_AmortizationController.getCountrySettings();
            Test.stopTest();
            System.assertNotEquals(null, result);
        }
    }
    
    public static User createTestPortalUser(){  
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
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
            Username = 'fpdportaltest2@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest2',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'portest2',
            CommunityNickname = 'fpdporttest2',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'CFAS', 
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US '
        );
        insert user;
        return user;
    }
        
    public static User createTestPortalUserNL(){  
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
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
            Username = 'fpdportaltest2@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest2',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'portest2',
            CommunityNickname = 'fpdporttest2',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'CFAS', 
            Country__c = 'NL',
            Portal_Country__c ='NL',
            Portal_Locale__c ='en_US '
        );
        insert user;
        return user;
    }
    
    public static void addPortalManagerOverageIDForTests(){
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); // deys2 changed according to Train profile id 
        insert new GP_Properties__c(name = 'Admin Profile ID', value__c = '00eA0000000WhE0');
        insert new GP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FYdTIAW');
        insert new GP_Properties__c(name = 'Global_CWS_Login_URL', Long_Value__c = 'CWS URL');
        insert new GP_Properties__c(name = 'Global_DW_Calls', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_Cat.comURL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_logouturl', Long_Value__c = 'REG URL');
        
        if (AdminUtility.getEnvironmentByUser() == 'Prod' ||
            AdminUtility.getEnvironmentByUser() == 'TRAIN' ||
            AdminUtility.getEnvironmentByUser() == 'PREPROD'){
            insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
            insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
            insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');// Added profile id - deys2
        }
    }
    
    public static Account createTestAccount(string recordType){
        if (recordType != 'Commercial_Account_Type'){
            Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
        else{
            Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
            //Account_Country__c = 'CN'
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
    }

    
}