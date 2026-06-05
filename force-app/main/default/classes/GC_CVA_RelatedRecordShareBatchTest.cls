@isTest
private class GC_CVA_RelatedRecordShareBatchTest {
    
    public static String testGroupName;
	public static Boolean holdForTesting = true;
    @TestSetup
	static void makeData(){
        Integer dealerCount = 1;
		Integer accountsPerDealer = 2;
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(dealerCount);
		List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, accountsPerDealer);
		List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
	}
    
    @IsTest
	static void testProcessShareRecord() {
		holdForTesting = true;
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		List<Account> dealers = [
			SELECT Id, Dealer_Code_del__c
			FROM Account
			WHERE RecordTypeId = :unisonDealerAccountTypeId
			AND Name LIKE 'Test Dealer%'
		];
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		String dealerCode;
		String groupName;
		for(String dc : dealerCodeMap.keySet()){
			Set<String> codes = dealerCodeMap.get(dc);
			if(!codes.isEmpty()){
				for(String code : codes){
					dealerCode = code;
					groupName = dc;
					break;
				}
			}
			if(dealerCode!=null && groupName!=null){
				break;
			}
		}
		Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
		Account dealer = dealers[0];
		dealer.Dealer_Code_del__c = dealerCode;
		
		Test.startTest();
		update dealer;
		List<Case> cases = [
			SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, Dealer_Name__r.Dealer_Code_del__c, IsClosed 
			FROM Case WHERE Dealer_Name__c = :dealer.Id
		];
		Case testCase = cases[0];
        testCase.AccountId = dealer.Id;
		testCase.CVA_Dealer_Code__c = dealerCode;
		update testCase;

		Case testCase2 = testCase.clone(true, true);
		testCase2.CVA_Dealer_Code__c = '0055';
		testCase2.Dealer_Name__r.Dealer_Code_del__c = '0055';

		List<CaseAssets__c> caseAssets = [
			SELECT Id, Case__c, Asset__c FROM CaseAssets__c
			WHERE Case__c = :testCase.Id
		];

		CaseAssets__c caseAsset = caseAssets[0];
        
        GC_CVA_Record_Share__e shareRecord = new GC_CVA_Record_Share__e();
        
        shareRecord.Parameters__c = 
    '{"model":{' +
        '"childObjectName":"CaseAssets__c",' +
        '"parentObjectField":"Case__c",' +
        '"dealerCodeField":"CVA_Dealer_Code__c",' +
        '"parentObjectName":"Case",' +
        '"typeField":"RecordTypeId",' +
        '"typeValue":"' + testCase.RecordTypeId + '",' +
        '"hasJoinedObjectField":true,' +
        '"isValid":true,' +
        '"hasJoinedObjectShare":true,' +
        '"hasChildObjectShare":false,' +
        '"joinedObjectName":"Asset__c",' +
        '"joinedObjectField":"Asset__c",' +
        '"conditionals":"RecordTypeId => ' + testCase.RecordTypeId + '"' +
    '},' +
    '"context":"UpdateDealerGroups",' +
    '"ParentId":"' + testCase.Id + '",' +
    '"conditionals":"RecordTypeId => ' + testCase.RecordTypeId + '",' +
    '"oldGroups":["Body","Portal_Carter"],' +
    '"newGroups":["Portal_Battlefield","Portal_Cashman"],' +
    '"RecordId":"' + caseAsset.Id + '",' +
    '"recordTypeId":"' + testCase.RecordTypeId + '"}';

        

		shareRecord.Context__c = 'RelatedRecord';	
        
        GC_CVA_RelatedRecordShareBatch batch = new GC_CVA_RelatedRecordShareBatch(new List<GC_CVA_Record_Share__e>{shareRecord});
        Database.executeBatch(batch, 1);
        Test.stopTest();
	}
    
    @isTest
    static void testWithMockedMetadata() {
       holdForTesting = true;
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		List<Account> dealers = [
			SELECT Id, Dealer_Code_del__c
			FROM Account
			WHERE RecordTypeId = :unisonDealerAccountTypeId
			AND Name LIKE 'Test Dealer%'
		];
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		String dealerCode;
		String groupName;
		for(String dc : dealerCodeMap.keySet()){
			Set<String> codes = dealerCodeMap.get(dc);
			if(!codes.isEmpty()){
				for(String code : codes){
					dealerCode = code;
					groupName = dc;
					break;
				}
			}
			if(dealerCode!=null && groupName!=null){
				break;
			}
		}
		Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
		Account dealer = dealers[0];
		dealer.Dealer_Code_del__c = dealerCode;
		
		Test.startTest();
		update dealer;
		List<Case> cases = [
			SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, Dealer_Name__r.Dealer_Code_del__c, IsClosed 
			FROM Case WHERE Dealer_Name__c = :dealer.Id
		];
		Case testCase = cases[0];
        testCase.AccountId = dealer.Id;
		testCase.CVA_Dealer_Code__c = dealerCode;
		update testCase;

		Case testCase2 = testCase.clone(true, true);
		testCase2.CVA_Dealer_Code__c = '0055';
		testCase2.Dealer_Name__r.Dealer_Code_del__c = '0055';

		List<CaseAssets__c> caseAssets = [
			SELECT Id, Case__c, Asset__c FROM CaseAssets__c
			WHERE Case__c = :testCase.Id
		];

		CaseAssets__c caseAsset = caseAssets[0];
        
        
        GC_CVA_Record_Share__e shareRecord = new GC_CVA_Record_Share__e();
        shareRecord.Parameters__c = '{"model":{"childObjectName":"CaseAssets__c","parentObjectField":"Case__c","dealerCodeField":"CVA_Dealer_Code__c","parentObjectName":"Case","typeField":"RecordType.DeveloperName","typeValue":"Dealer","hasJoinedObjectField":false,"isValid":true, "hasChildObjectShare": true},"context":"AddDealerGroups","ParentId":"'+ testCase.id + '","oldGroups":["Body","Portal_Carter"],"newGroups":["Portal_Battlefield","Portal_Cashman"],"RecordId":"'+caseAsset.Id+'"}';
		shareRecord.Context__c = 'RelatedRecord';
        System.debug('LOG:: ' + shareRecord.Parameters__c);
        
        GC_CVA_RelatedRecordShareBatch batch = new GC_CVA_RelatedRecordShareBatch(new List<GC_CVA_Record_Share__e>{shareRecord});
        Database.executeBatch(batch, 1);
        Test.stopTest();
    }
    @IsTest
	static void testProcessShareRecordChild() {
		holdForTesting = true;
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		List<Account> dealers = [
			SELECT Id, Dealer_Code_del__c
			FROM Account
			WHERE RecordTypeId = :unisonDealerAccountTypeId
			AND Name LIKE 'Test Dealer%'
		];
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		String dealerCode;
		String groupName;
		for(String dc : dealerCodeMap.keySet()){
			Set<String> codes = dealerCodeMap.get(dc);
			if(!codes.isEmpty()){
				for(String code : codes){
					dealerCode = code;
					groupName = dc;
					break;
				}
			}
			if(dealerCode!=null && groupName!=null){
				break;
			}
		}
		Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Id groupBoydId = [SELECT Id FROM Group WHERE DeveloperName = 'Portal_Carter'].Id;
		Account dealer = dealers[0];
		dealer.Dealer_Code_del__c = dealerCode;
		
		Test.startTest();
		update dealer;
		List<Case> cases = [
			SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, Dealer_Name__r.Dealer_Code_del__c, IsClosed 
			FROM Case WHERE Dealer_Name__c = :dealer.Id
		];
		Case testCase = cases[0];
        testCase.AccountId = dealer.Id;
        testCase.Dealer_Name__c = dealer.Id;
		testCase.CVA_Dealer_Code__c = dealerCode;
		update testCase;

		Case testCase2 = testCase.clone(true, true);
		testCase2.CVA_Dealer_Code__c = '0055';
        testCase.AccountId = dealer.Id;
        testCase.Dealer_Name__c = dealer.Id;
		testCase2.Dealer_Name__r.Dealer_Code_del__c = 'D100';
        update testCase2;
        
        insert new CaseShare(CaseId = testCase2.Id, UserOrGroupId = groupBoydId, RowCause = 'Manual', CaseAccessLevel = 'Edit');
        
        GC_CVA_Record_Share__e shareRecord = new GC_CVA_Record_Share__e();
        
        shareRecord.Parameters__c = 
        '{"model":{' +
            '"childObjectName":"Case",' +
            '"parentObjectField":"AccountId",' +
            '"dealerCodeField":"Dealer_Code__c",' +
            '"parentObjectName":"Account",' +
            '"typeField":"RecordTypeId",' +
            '"typeValue":"' + testCase.RecordTypeId + '",' +
            '"hasJoinedObjectField":false,' +
            '"isValid":true,' +
            '"hasJoinedObjectShare":false,' +
            '"hasChildObjectShare":true,' +
            '"accessLevel":"Edit",'+
            '"rowCause":"Manual",'+
            '"conditionals":"RecordTypeId => ' + testCase.RecordTypeId + '"' +
        '},' +
        '"context":"UpdateDealerGroups",' +
        '"ParentId":"' + dealer.Id + '",' +
        '"conditionals":"RecordTypeId => ' + testCase.RecordTypeId + '",' +
        '"oldGroups":["Body","Portal_Carter"],' +
        '"newGroups":["Portal_Battlefield","Portal_Cashman"],' +
        '"RecordId":"' + testCase.Id + '",' +
        '"accessLevel":"Edit",'+
            '"rowCause":"Manual",'+
        '"recordTypeId":"' + testCase.RecordTypeId + '"}';

        

		shareRecord.Context__c = 'RelatedRecord';	
        
        GC_CVA_RelatedRecordShareBatch batch = new GC_CVA_RelatedRecordShareBatch(new List<GC_CVA_Record_Share__e>{shareRecord});
        Database.executeBatch(batch, 1);
        Test.stopTest();
	}
}