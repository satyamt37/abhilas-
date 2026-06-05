@isTest
private class GC_InvoicePDFTest {

	static testMethod void testInvoicePDFOffSystem() {
		GC_TestUtil.createTestDataCountry();
		GC_TestUtil.createTetsGPCountrySettings();
		GP_TestData.addAllowedBranchCodesForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addLVLSettingsForTests();

		Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        String formattedDate = ('2025-10-10');
		Date dueDate = Date.valueOf(formattedDate);
		Contract_c__c cont = GP_TestData.createTestPortalContract();
		//cont.name = '001-15345-000';
		cont.Next_Due_Date__c = date.today().addDays(-1);
		cont.source__c = 'FCC';
        cont.Next_Invoice_Date__c = dueDate;
		cont.Account__c = acct.Id;
		update cont;
        
		User standardUser = new User(Id = UserInfo.getUserId());
		standardUser.Country__c = 'BR';
		standardUser.Portal_Country__c = 'BR';
		update standardUser;

		String response = '{"transactionId":"12345678945","Invoice":"JVBERi0xLjQNCjUgMCBvYmoNCjw8DQovVHlwZSAvUGFn=","status":{"statusCode":"200","message":"Invoice image returned successfully.","severity":"INFO"}}';
		test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
		Test.startTest();
		System.runAs(standardUser) {
			PageReference pageRef = Page.GC_InvoicePDF;
			pageRef.getParameters().put('contractId', cont.Id);
            pageRef.getParameters().put('recordid', cont.Id);
			pageRef.getParameters().put('isOffSystem', 'true');
			Test.setCurrentPage(pageRef);
			GC_InvoicePDF controller = new GC_InvoicePDF();
			controller.getPDFLightning();

			String response1 = '{"transactionId":"12345678945","Invoice":"","status":{"statusCode":"500","message":"Invoice image returned successfully.","severity":"INFO"}}';
			test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response1,500));
			controller.getPDFLightning();		
		}
		Test.stopTest();	
	}

	static testMethod void testInvoicePDFOnSystem() {
		GC_TestUtil.createTestDataCountry();
		GC_TestUtil.createTetsGPCountrySettings();
		GP_TestData.addAllowedBranchCodesForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addLVLSettingsForTests();

		Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
		Contract_c__c cont = GP_TestData.createTestPortalContract();
		//cont.name = '001-15345-000';
		cont.Next_Due_Date__c = date.today().addDays(-1);
		cont.source__c = 'US_CFSC_OU';
		cont.Account__c = acct.Id;
		update cont;

		User standardUser = new User(Id = UserInfo.getUserId());
		standardUser.Country__c = 'US';
		standardUser.Portal_Country__c = 'US';
		update standardUser;

		Test.setMock(WebServiceMock.class, new GP_HOVMock());
		Test.startTest();
		System.runAs(standardUser) {
			PageReference pageRef = Page.GC_InvoicePDF;
			pageRef.getParameters().put('isOffSystem', 'false');
			pageRef.getParameters().put('invoiceNum', '12345');
            pageRef.getParameters().put('recordid', cont.Id);
			pageRef.getParameters().put('source', cont.source__c);
			Test.setCurrentPage(pageRef);

			GC_InvoicePDF controller = new GC_InvoicePDF();
			controller.getPDFLightning();
		}
		Test.stopTest();
	}
	static testMethod void testInvoicePDFOnSystemCanada() {
		GC_TestUtil.createTestDataCountry();
		GC_TestUtil.createTetsGPCountrySettings();
		GP_TestData.addAllowedBranchCodesForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addLVLSettingsForTests();

		Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
		Contract_c__c cont = GP_TestData.createTestPortalContract();
		//cont.name = '001-15345-000';
		cont.Next_Due_Date__c = date.today().addDays(-1);
		cont.source__c = 'CA_CFSL_OU';
		cont.Account__c = acct.Id;
		update cont;

		User standardUser = new User(Id = UserInfo.getUserId());
		standardUser.Country__c = 'CA';
		standardUser.Portal_Country__c = 'CA';
		update standardUser;

		Test.setMock(WebServiceMock.class, new GP_HOVMock());
		Test.startTest();
		System.runAs(standardUser) {
			PageReference pageRef = Page.GC_InvoicePDF;
			pageRef.getParameters().put('isOffSystem', 'false');
			pageRef.getParameters().put('invoiceNum', '12345');
            pageRef.getParameters().put('recordid', cont.Id);
			pageRef.getParameters().put('source', cont.source__c);
			Test.setCurrentPage(pageRef);

			GC_InvoicePDF controller = new GC_InvoicePDF();
			controller.getPDFLightning();
		}
		Test.stopTest();
	}
}