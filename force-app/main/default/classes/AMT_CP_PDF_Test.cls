@isTest
private class AMT_CP_PDF_Test {

    static testMethod void TestCPConstructor() {
        String username = 'anondup' + Math.random() + '@testt.COM';
    	Call_Plan__c testCP = new Call_Plan__c();
        // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName = label.OEBS_Standard_Users;
    	List<Profile> profId = [select Id from Profile where Name = :ProfileName]; //'Unison Standard User (Sales & Service)'];
		// end changes by Chetts1 ALM 2613
		User testTM = new User(Username = username,
							LastName = 'test5last',
							Email = 'test5@testt.com',
							Alias = 'testa5',
							CommunityNickname = 'testnick5',
							TimeZoneSidKey = 'Europe/Amsterdam',
							EmailEncodingKey = 'UTF-8',
							ProfileId = profId[0].Id,
							FederationIdentifier = 'test4',
							LanguageLocaleKey = 'en_US',
							LocaleSidKey = 'nl_NL');
		insert testTM;
		
		Account testAcct = new Account(Name = 'Test Account', Account_Manager__c = testTM.Id, 
    									Cust_Number_of_Contracts__c = 3,
    									Cust_Type_of_Business__c = 'test', 
    									Website = 'testweb',
    									Total_Active_Assets__c = 3,
    									Total_Net_Investment__c = 30000,
    									phone = '88838271',
    									Description = 'test'
    									);
    	insert testAcct;
    	Contact testcontact = new Contact(LastName = 'test', FirstName = 'test', Phone = '8888888', AccountId = testAcct.Id, Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',Contact_Type__c ='Customer',Country_of_Residence__c ='Australia',Contact_Source__c ='Online');
		insert testcontact;
		insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');
		testCP.Account__c = testAcct.Id;
		testCP.CP_Call_Purpose__c = 'test';
		testCP.Name = 'test';
		testCP.CP_Primary_Stakeholder_Participant__c = testcontact.Id;
		testCP.CP_Meeting_Date_Time__c = datetime.now();
		testCP.CP_Meeting_Location__c = 'test';
		testCP.CP_Primary_Objective1__c = 'test';
		testCP.CP_Primary_Objective2__c = 'test';
		testCP.CP_Primary_Objective3__c = 'test';
		testCP.CP_Primary_Objective4__c = 'test';
		testCP.CP_Primary_Objective5__c = 'test';
		testCP.CP_Cat_Team_Participants__c = 'test';
		testCP.CP_Phone_Number__c = '111666';
		testCP.Document_Language__c = 'English';
		insert testCP;
		Admin_Setting__c cs1 = new Admin_Setting__c();
    	cs1.name = 'WPS URL';
    	cs1.text_value__c ='http://foo.bar/';
    	insert cs1;
    	Admin_Setting__c cs2 = new Admin_Setting__c();
    	cs2.name = 'Att URL';
    	cs2.text_value__c ='http://foo.bar/';
    	insert cs2;
    	insert new SB_Ref_Table__c(Name = 'test letter type', Country_Code__c = 'test', Object__c = 'Call_Plan', Language__c = 'English',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'test', Class__c = 'test');
    	ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testCP);
    	PageReference ref = new PageReference ('AMT_Generate_CP_PDF?callplanId='
    													+testCP.Id);
    	Test.setCurrentPageReference(ref);
		AMT_CallPlan_PDF_Controller controller = new AMT_CallPlan_PDF_Controller(ctrl);
		Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
		User u1 = new User(Alias = 'standt', Email='standardnondup@test.com', 
						EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
						LocaleSidKey='en_US', ProfileId = p.Id, FederationIdentifier = 'lalala', 
						TimeZoneSidKey='America/Los_Angeles', UserName= 'nondup@k.com');
		Test.setMock(WebServiceMock.class, new AMT_CPServiceCallMock());
		System.runAs(u1){
			test.startTest();
			controller.selectedLanguage = 'English';
			controller.generatePDF();
			List<SelectOption> langList = controller.getLanguageList();
			Boolean containsData = controller.getContainsAttachments();
			Blob valueBlob = Blob.valueOf('Testing');
			String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
			controller.cpId = testCP.Id;
			controller.saveAttachment(att);
			List<AMT_CallPlan_PDF_Controller.AttachmentVO> attList = controller.getAttachmentList();
			PageReference r1 = controller.GoToCP();
			test.stopTest();
		}
    }
    
    public static testMethod void testAttachmentVO(){
		AMT_CallPlan_PDF_Controller.AttachmentVO attVO = new AMT_CallPlan_PDF_Controller.AttachmentVO ();
	}
}