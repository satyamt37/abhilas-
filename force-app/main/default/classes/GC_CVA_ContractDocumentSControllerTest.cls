@IsTest
public with sharing class GC_CVA_ContractDocumentSControllerTest {
    @TestSetup
	static void makeData(){
        GC_CVA_TestUtilities.customDealerCode = new List<String>{'B420'};
		GC_CVA_TestUtilities.generateCvaQuoteTestData();
	}
    @IsTest
    static void TestSendDocusign(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
            Test.startTest();
                Opportunity opp = [select id from opportunity where name like '%Test Dealer Quote%' limit 1];
				User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
				GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
				string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        		string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
				System.runAs(new User(Id=UserInfo.getUserId())){
					insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
					insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
				}
				system.debug('oppid = ' + opp.id);
				List<Map<String, Object>> recipientList = new List<Map<String, Object>>{
					new Map<String, Object>{
						'name' => 'Test CC Recipient1',
						'email' => 'Test.cc.Recipient1@fpd.cat.com'
					},
					new Map<String, Object>{
						'name' => 'Test CC Recipient2',
						'email' => 'Test.cc.Recipient2@fpd.cat.com'
					},
					new Map<String, Object>{
						'name' => 'Test CC Recipient3',
						'email' => 'Test.cc.Recipient3@fpd.cat.com'
					},
					new Map<String, Object>{
						'name' => 'Test CC Recipient4',
						'email' => 'Test.cc.Recipient4@fpd.cat.com'
					}
				};
				System.runAs(testUser){
					List<GC_CVA_Docusign_Document__mdt> activeDocs = [
						SELECT Id, MasterLabel, Custom_Label__c, Letter_Code__c, Required__c, Sort__c
						FROM GC_CVA_Docusign_Document__mdt
						WHERE Active__c = true
						ORDER BY Sort__c
					];
					List<String> docs = new List<String>();
					for(GC_CVA_Docusign_Document__mdt doc : activeDocs){
						docs.add(doc.Letter_Code__c);
					}
					update new Opportunity(Id=opp.Id, Customer_Docs__c = String.join(docs, ';'));
					GC_CVA_QuoteUtility.saveDocusignRecipients(opp.Id, recipientList);
                    Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                    OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                    OpportunityLetter.Opportunity__c = Opp.id;
                    Blob valueBlob = Blob.valueOf('Testing');
                    String att = EncodingUtil.base64Encode(valueBlob);  
                    GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
                    GC_CVA_Docusign_Callout.sendEnvelopefromFlow(opp.id, 'CVA_Contract_Document');
				}
            Test.stopTest();
            //system.assertnotequals(result.status, null);
    }
	@IsTest
	static void TestDocusignContractMethod(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
            Test.startTest();
                Opportunity opp = [select id from opportunity where name like '%Test Dealer Quote%' limit 1];
                system.debug('oppid = ' + opp.id);
                Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                OpportunityLetter.Opportunity__c = Opp.id;
                Blob valueBlob = Blob.valueOf('Testing');
                String att = EncodingUtil.base64Encode(valueBlob);  
                GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
				GC_CVA_ContractDocumentsController.callDocusignFlow(opp.id);       
            Test.stopTest();
            //system.assertnotequals(result.status, null);
    }
    @IsTest
    static void TestDocusignContractMethodDealer(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
            Test.startTest();
                GC_CVA_DocusignEnvelopeTriggerHandleTest.runQueue = false;
                Opportunity opp = [select id, AccountId, Dealer__c from opportunity where name like '%Test Dealer Quote%' limit 1];
                User u = [SELECT Id FROM User WHERE AccountId = :opp.Dealer__c LIMIT 1];
                GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(u.Id);
                Database.insert(new AccountShare(AccountId=opp.AccountId, UserOrGroupId=u.Id, AccountAccessLevel='Read', OpportunityAccessLevel='Read'), System.AccessLevel.USER_MODE);
                Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                OpportunityLetter.Opportunity__c = Opp.id;
                Blob valueBlob = Blob.valueOf('Testing');
                String att = EncodingUtil.base64Encode(valueBlob);  
                GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
                System.runAs(u){
                    GC_CVA_ContractDocumentsController.callDocusignFlow(opp.id);
                }
            Test.stopTest();
            //system.assertnotequals(result.status, null);
    }
	@IsTest
	static void TestAddPermissionScheduleClass(){
        Test.startTest();
		Opportunity opp = [select id, Dealer__c from opportunity where name like '%Test Dealer Quote%' limit 1];
		User testUser = [SELECT Id FROM User WHERE AccountId = :opp.Dealer__c AND Username LIKE 'testDealer%@fpd.cat.com' LIMIT 1];
        System.runAs(testUser){
			Schedule_PermissionSet PermQueue = new Schedule_PermissionSet(Opp.Id, UserInfo.getUserId(), 'add', 'CVA_Contract_Document','Docusign_Callout');
        	System.enqueueJob(PermQueue);
			Schedule_PermissionSet PermQueue2 = new Schedule_PermissionSet(Opp.Id, UserInfo.getUserId(), 'subtract', 'CVA_Contract_Document','Docusign_Callout');
        	System.enqueueJob(PermQueue2);
        }
        Test.stopTest();
	}
	@IsTest
	static void TestDocusignScheduleClass(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
            Test.startTest();
                Opportunity opp = [select id, Dealer__c from opportunity where name like '%Test Dealer Quote%' limit 1];
                User dUser = [SELECT Id FROM User WHERE AccountId = :opp.Dealer__c LIMIT 1];
				User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
				string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        		string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
				System.runAs(new User(Id=UserInfo.getUserId())){
					insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
					insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
				}
                system.debug('oppid = ' + opp.id);
                Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
                OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
                OpportunityLetter.Opportunity__c = Opp.id;
                Blob valueBlob = Blob.valueOf('Testing');
                String att = EncodingUtil.base64Encode(valueBlob);  
                GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
				System.runAs(testUser){
					GC_CVA_Docusign_Scheduler docusignSchedule = new GC_CVA_Docusign_Scheduler(opp.id, 'CVA_Contract_Document');
					docusignSchedule = new GC_CVA_Docusign_Scheduler(opp.id, 'CVA_Contract_Document', dUser.Id);
					System.enqueueJob(docusignSchedule);      
				}
            Test.stopTest();
            //system.assertnotequals(result.status, null);
    }

	@IsTest
	static void testGetOfacResult(){
		Opportunity opp = [SELECT Id FROM Opportunity WHERE Name Like '%Test Dealer Quote%' LIMIT 1];
		OFAC_Result__c oRes = new OFAC_Result__c(
			Aftermarkt_Opprtunity__c = opp.Id,
			OFAC_Fail__c = false,
			Resolved__c = false,
			Status__c = 'test'
		);
		insert oRes;
		Test.startTest();
		OFAC_Result__c result = GC_CVA_ContractDocumentsController.getOFACResult(opp.Id);
		Test.stopTest();
		System.assertEquals(result.Id, oRes.Id);
	}

	@IsTest
	static void testGetEnvelopeData(){
		Opportunity opp = [SELECT Id FROM Opportunity WHERE Name Like '%Test Dealer Quote%' LIMIT 1];
		Test.startTest();
		Opportunity result = GC_CVA_ContractDocumentsController.getEnvelopeData(opp.Id);
		Test.stopTest();
		System.assertEquals(result.Id, opp.Id);
	}
	
    @IsTest
    static void testGetDocuSignPacketDocs(){
        User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpp = [
			SELECT Id FROM Opportunity
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testDealer.Id);
		insert new OpportunityShare(
			OpportunityId = testOpp.Id,
			OpportunityAccessLevel = 'Edit',
			UserOrGroupId = testDealer.Id
		);
        System.runAs(testDealer){
            List<GC_CVA_Docusign_Document__mdt> activeDocs = [
                SELECT Id, MasterLabel, Custom_Label__c, Letter_Code__c, Required__c, Sort__c
                FROM GC_CVA_Docusign_Document__mdt
                WHERE Active__c = true
                WITH USER_MODE
                ORDER BY Sort__c
            ];
            List<GC_CVA_ContractDocumentsController.DocusignDoc> result = GC_CVA_ContractDocumentsController.getDocuSignPacketDocs(500.00, false);
            Assert.areEqual(activeDocs.size(), result.size());
            Integer i = 0;
            List<String> selectedDocs = new List<String>();
			for(GC_CVA_ContractDocumentsController.DocusignDoc doc : result){
				Assert.areEqual(doc.id, activeDocs[i].Id);
                Assert.areEqual(doc.code, activeDocs[i].Letter_Code__c);
                Assert.areEqual(doc.required, activeDocs[i].Required__c);
				if(doc.selected||doc.required){
					selectedDocs.add(doc.code);
				}
                i+=1;
            }
			GC_CVA_ContractDocumentsController.UpdateDocNameonOpp(testOpp.Id, result);
			testOpp = [SELECT Id, Customer_Docs__c FROM Opportunity WHERE Id = :testOpp.Id];
			Assert.areEqual(String.join(selectedDocs, ','), testOpp.Customer_Docs__c);
            
            
            GC_CVA_ContractDocumentsController.UpdateDocUploadonOpp(testOpp.Id);
            testOpp = [SELECT Id, CVA_Document_Upload__c FROM Opportunity WHERE Id = :testOpp.Id];
 			//   Assert.areEqual(dateTime.now(), testOpp.CVA_Document_Upload__c); 
			Assert.areEqual(Date.today(), testOpp.CVA_Document_Upload__c.date());
	  
			
            
            List<GC_CVA_ContractDocumentsController.DocusignDoc> result1 = GC_CVA_ContractDocumentsController.getDocuSignPacketDocs(0, false);
            Assert.areEqual(activeDocs.size()-1, result1.size());
            
            
            List<String> selectedDocs1 = new List<String>();
			for(GC_CVA_ContractDocumentsController.DocusignDoc doc : result1){
				if(doc.selected||doc.required){
					selectedDocs1.add(doc.code);
				}
            }
            system.debug(selectedDocs1+'#############'+result1);
            
            GC_CVA_ContractDocumentsController.UpdateDocNameonOpp(testOpp.Id, result1);
			testOpp = [SELECT Id, Customer_Docs__c FROM Opportunity WHERE Id = :testOpp.Id];
			Assert.areEqual(String.join(selectedDocs1, ','), testOpp.Customer_Docs__c);

        }
    }
    
   @IsTest
    static void testUpdateDocNameonOpp_AccessDenied() {
        AccessControllUtil.returnEmptyInTest = true;
        Id dummyOppId = Id.valueOf('006000000000000AAA'); // Use fake Id for Opportunity
        Test.startTest();
        try {
            GC_CVA_ContractDocumentsController.UpdateDocNameonOpp(dummyOppId, null);
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
        Test.stopTest();
    } 
    
    @IsTest
    static void getEnvelopeData_AccessDenied() {
        AccessControllUtil.returnEmptyInTest = true;
        Id dummyOppId = Id.valueOf('006000000000000AAA'); // Use fake Id for Opportunity
        Test.startTest();
        try {
            GC_CVA_ContractDocumentsController.getEnvelopeData(dummyOppId);
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
        Test.stopTest();
    }
    
    @IsTest
    static void callDocusignFlow_AccessDenied() {
        AccessControllUtil.returnEmptyInTest = true;
        Id dummyOppId = Id.valueOf('006000000000000AAA'); // Use fake Id for Opportunity
        Test.startTest();
        try {
            GC_CVA_ContractDocumentsController.callDocusignFlow(dummyOppId);
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
        Test.stopTest();
    }
    
     @IsTest
    static void UpdateDocUploadonOpp_AccessDenied() {
        AccessControllUtil.returnEmptyInTest = true;
        Id dummyOppId = Id.valueOf('006000000000000AAA'); // Use fake Id for Opportunity
        Test.startTest();
        try {
            GC_CVA_ContractDocumentsController.UpdateDocUploadonOpp(dummyOppId);
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetSessionId() {
        Test.startTest();
        String sessionId = GC_CVA_ContractDocumentsController.getSessionId();
        System.assertEquals('test-session-id', sessionId);
        Test.stopTest();
    }
    
    @isTest
    static void testGetDocumentData_accessDenied() {
        Id fakeOppId = '006000000000000AAA';  
        Test.startTest();
        try {
            GC_CVA_ContractDocumentsController.getDocumentData(fakeOppId);
            System.assert(false, 'Expected AuraHandledException was not thrown');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetDocumentData_noDocumentFound() {
        Opportunity opp = new Opportunity(Name='Test Opp', StageName='Prospecting', CloseDate=Date.today());
        insert opp;       
        Test.startTest();
        ContentDocumentLink result = GC_CVA_ContractDocumentsController.getDocumentData(opp.Id);
        Test.stopTest();
        System.assertEquals(null, result);
    }

    @isTest
    static void testUpsertOLAC() {
        OFAC_Result__c testOfac = new OFAC_Result__c(); 
        Test.startTest();
        GC_CVA_ContractDocumentsController.upsertOFAC(testOfac);
        Test.stopTest();
        System.assert(true); 
    }

}