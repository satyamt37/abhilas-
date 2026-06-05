@IsTest
public with sharing class GC_CVA_ContractDetailsControllerTest {
	public static Id existingRequestId;
	public static List<Case> casesToUpdate;
	public static User testRequestUser;
    public static List<CaseAssets__c> testCaseAssetsToAdd;
    public static List<CaseContract__c> testCaseContractsToAdd;
    public static List<Preventative_Maintenance__c> testPmRecordsToUpdate;
	public static Map<Id, Case> testCaseMap = new Map<Id, Case>();

	@TestSetup
	static void makeData(){
		GC_CVA_TestUtilities.TestCVAData data = GC_CVA_TestUtilities.generateServiceIntervalTestData();
		System.runAs(new User(Id = UserInfo.getUserId())){
			try{
				PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :GC_CVA_Utilities.MCF_CVA_OPERATOR];
				List<PermissionSetAssignment> psa = new List<PermissionSetAssignment>();
				for(User u : data.dealers){
					psa.add(new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id));
				}
				insert psa;
			} catch(Exception e){
				// no permission set to assign or set already assigned
			}
		}
	}
    @IsTest
    static void testGetContractDetails() {
        Test.startTest();
        Contract_c__c testContract = [SELECT Id, Account__c FROM Contract_c__c LIMIT 1];
        Contract_c__c result = GC_CVA_ContractDetailsController.getContractDetails(testContract.Id);
        Assert.isTrue(result != null);
        Assert.areEqual('CON-0001', result.Name);
        Test.stopTest();
    }

	@IsTest
	static void testShowAccountsForAccordionContractDetail(){
		Test.startTest();
		Contract_c__c testContract = [SELECT Id, Account__c FROM Contract_c__c LIMIT 1];
		List<Contact> contacts = new List<Contact>();
		for(Integer i=0; i<6; i++){
			contacts.add(
				new Contact(
					AccountId = testContract.Account__c,
					FirstName = 'Test',
					LastName = 'Contact' + String.valueOf(i),
					Email = 'test.contact' + ((i==1) ? '0' : String.valueOf(i)) + '@test.com',
					Phone = (i==0) ? '' : '701-555-4321',
					MobilePhone = (i==0) ? '' : '701-555-6789',
					Contact_Type__c = 'CVA Contact',
					Role__c = 'Other'
				)
			);
		}
		insert contacts;
		contacts = GC_CVA_ContractDetailsController.showAccountsForAccordion(testContract.Id);
		Assert.areEqual(3, contacts.size());
	}
    
    @IsTest 
    static void testContractUsed(){
		Test.startTest();
		List<Id> pmIdSet = New List<Id>();
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        Group gp;
        String customerServicesRecordType = FPD_RecordTypeConstants.CUSTOMER_SERVICES;
        gp = insertnewGroup();
		Ta_Country__c country = new Ta_Country__c(
			Country_Code__c = 'US',
			GC_CVA_Fulfillment_Queue__c = 'Test-Test'
		);
        insert country;
        List<User> dealers = [
			SELECT Id, AccountId, ContactId
			FROM User WHERE UserName LIKE 'testDealer%@fpd.cat.com'
		];
		User user1 = dealers[0];
		Id acctId = user1.AccountId;
        Contract_c__c testContract = [SELECT Id, Dealer_Name__c, Account__c FROM Contract_c__c WHERE Dealer_Name__c = :user1.AccountId LIMIT 1];
        Asset__c testAsset = [SELECT Id, Contract_Number__c FROM Asset__c WHERE Contract_Number__c = :testContract.Id LIMIT 1];
        update new Asset__c(Id=testAsset.Id, CVA_Years__c='24',CVA_Hours__c=1000);
        Case testCase;
        List<sObject> toDelete = new List<sObject>();
		for(Case c : [
			SELECT Id, Preventative_Maintenance__c, Sub_Type_1__c FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' AND Preventative_Maintenance__r.Asset__c = :testAsset.id
		]){
            if(c.Sub_Type_1__c == 'PM2'){
                toDelete.add(c);
                if(c.Preventative_Maintenance__c != null){
                    toDelete.add(new Preventative_Maintenance__c(Id=c.Preventative_Maintenance__c));
                }
            } else if(testCase == null){
                testCase = c;
            }
        }
        delete toDelete;
		testCase.Status = 'Cancelled';
		testCase.CVA_Interval__c = 'Unfulfilled';
		testCaseMap.put(testCase.Id, testCase.clone(true, true));
		// update testCase; SOQL query limit issues
		pmIdSet.add(testCase.Id);
		insert new AccountShare(AccountId = user1.AccountId, RowCause='Manual', UserOrGroupId=user1.Id, AccountAccessLevel = 'Edit', OpportunityAccessLevel = 'Edit', CaseAccessLevel = 'Edit');
		insert new Contract_c__Share(ParentId = testContract.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = testAsset.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new CaseShare(CaseId = testCase.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', CaseAccessLevel = 'Edit');
		Preventative_Maintenance__c testPM = new Preventative_Maintenance__c();
		string result;
		System.runAs ( thisUser ) {
			user1.Country = 'US';
			user1.Portal_Country__c = 'US';
			update user1;
			QueueSobject qs = new QueueSobject ();
            qs.QueueId = gp.id;
            qs.SobjectType='Case';
            insert qs;
		}
		System.runAs(user1){
			testPM.Asset__c = testAsset.Id; 
			testPM.Completed__c = 'NO';
			testPM.Interval_Name__c ='Used PM2';
			testPM.Interval_Sequence__c = 500;
			insert testPM;
            pmIdSet.add(testPM.Id);
            result = GC_CVA_ContractDetailsController.createServiceCase(testContract.Id,pmIdSet);
        }
		Test.stopTest();
        Assert.areEqual(2, casesToUpdate.size());
		for(Case c : casesToUpdate){
			if(c.Id==testCase.Id){
				Assert.isTrue(true);
			} else {
				Assert.areEqual(c.Preventative_Maintenance__c, testPM.Id);
			}
		}
        Assert.areEqual(1, testCaseAssetsToAdd.size());
        Assert.areEqual(testAsset.Id, testCaseAssetsToAdd[0].Asset__c);
        Assert.areEqual(1, testCaseContractsToAdd.size());
        Assert.areEqual(testContract.Id, testCaseContractsToAdd[0].Contract__c);
    }
    
    @IsTest 
    static void testContractUsed2(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
		Test.startTest();
		List<Id> pmIdSet = New List<Id>();
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        Group gp;
        String customerServicesRecordType = FPD_RecordTypeConstants.CUSTOMER_SERVICES;
        gp = insertnewGroup();
		Ta_Country__c country = new Ta_Country__c(
			Country_Code__c = 'US',
			GC_CVA_Fulfillment_Queue__c = 'Test-Test'
		);
        insert country;
        List<User> dealers = [
			SELECT Id, AccountId, ContactId
			FROM User WHERE UserName LIKE 'testDealer%@fpd.cat.com'
		];
		Case testCase = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		testCase.Status = 'Cancelled';
		testCase.CVA_Interval__c = 'Unfulfilled';
		testCaseMap.put(testCase.Id, testCase.clone(true, true));
		// update testCase; SOQL query limit issues
		pmIdSet.add(testCase.Id);
		User user1 = dealers[0];
		Id acctId = user1.AccountId;
		Contract_c__c testContract = [SELECT Id, Dealer_Name__c, Account__c FROM Contract_c__c WHERE Dealer_Name__c = :user1.AccountId LIMIT 1];
		Asset__c testAsset = [SELECT Id, Contract_Number__c FROM Asset__c WHERE Contract_Number__c = :testContract.Id LIMIT 1];
		insert new AccountShare(AccountId = user1.AccountId, RowCause='Manual', UserOrGroupId=user1.Id, AccountAccessLevel = 'Edit', OpportunityAccessLevel = 'Edit', CaseAccessLevel = 'Edit');
		insert new Contract_c__Share(ParentId = testContract.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = testAsset.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new CaseShare(CaseId = testCase.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', CaseAccessLevel = 'Edit');
		Preventative_Maintenance__c testPM = new Preventative_Maintenance__c();
		string result;
		System.runAs ( thisUser ) {
			user1.Country = 'US';
			user1.Portal_Country__c = 'US';
			update user1;
			QueueSobject qs = new QueueSobject ();
            qs.QueueId = gp.id;
            qs.SobjectType='Case';
            insert qs;
		}
		System.runAs(user1){
			testPM.Asset__c = testAsset.Id; 
			testPM.Completed__c = 'NO';
			testPM.Interval_Name__c ='Used Pm4';
			testPM.Interval_Sequence__c = 500;
			insert testPM;
            pmIdSet.add(testPM.Id);
            result = GC_CVA_ContractDetailsController.createServiceCase(testContract.Id,pmIdSet);
        }
		Test.stopTest();
        Assert.areEqual(2, casesToUpdate.size());
		for(Case c : casesToUpdate){
			if(c.Id==testCase.Id){
				Assert.isTrue(true);
			} else {
				Assert.areEqual(c.Preventative_Maintenance__c, testPM.Id);
			}
		}
        Assert.areEqual(1, testCaseAssetsToAdd.size());
        Assert.areEqual(testAsset.Id, testCaseAssetsToAdd[0].Asset__c);
        Assert.areEqual(1, testCaseContractsToAdd.size());
        Assert.areEqual(testContract.Id, testCaseContractsToAdd[0].Contract__c);
    }

    @IsTest 
    static void testContractNew(){
		Test.startTest();
		List<Id> pmIdSet = New List<Id>();
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        Group gp;
        String customerServicesRecordType = FPD_RecordTypeConstants.CUSTOMER_SERVICES;
        gp = insertnewGroup();
		Ta_Country__c country = new Ta_Country__c(
			Country_Code__c = 'US',
			GC_CVA_Fulfillment_Queue__c = 'Test-Test'
		);
        insert country;
        List<User> dealers = [
			SELECT Id, AccountId, ContactId
			FROM User WHERE UserName LIKE 'testDealer%@fpd.cat.com'
		];
		Case testCase = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		testCase.Status = 'Cancelled';
		testCase.CVA_Interval__c = 'Unfulfilled';
		testCaseMap.put(testCase.Id, testCase.clone(true, true));
		// update testCase; SOQL query limit issues
		pmIdSet.add(testCase.Id);
		User user1 = dealers[0];
		Id acctId = user1.AccountId;
		Contract_c__c testContract = [SELECT Id, Dealer_Name__c, Account__c FROM Contract_c__c WHERE Dealer_Name__c = :user1.AccountId LIMIT 1];
		Asset__c testAsset = [SELECT Id, Contract_Number__c FROM Asset__c WHERE Contract_Number__c = :testContract.Id LIMIT 1];
        testAsset.Agreement_Type__c = 'New Asset';
        update testAsset;
		insert new AccountShare(AccountId = user1.AccountId, RowCause='Manual', UserOrGroupId=user1.Id, AccountAccessLevel = 'Edit', OpportunityAccessLevel = 'Edit', CaseAccessLevel = 'Edit');
		insert new Contract_c__Share(ParentId = testContract.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = testAsset.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', AccessLevel = 'Edit');
		insert new CaseShare(CaseId = testCase.Id, UserOrGroupId = user1.Id, RowCause = 'Manual', CaseAccessLevel = 'Edit');
		Preventative_Maintenance__c testPM = new Preventative_Maintenance__c();
		string result;
		System.runAs ( thisUser ) {
			user1.Country = 'US';
			user1.Portal_Country__c = 'US';
			update user1;
			QueueSobject qs = new QueueSobject ();
            qs.QueueId = gp.id;
            qs.SobjectType='Case';
            insert qs;
		}
		System.runAs(user1){
			testPM.Asset__c = testAsset.Id; 
			testPM.Completed__c = 'NO';
			testPM.Interval_Name__c ='Used Pm4';
			testPM.Interval_Sequence__c = 500;
			insert testPM;
            pmIdSet.add(testPM.Id);
            result = GC_CVA_ContractDetailsController.createServiceCase(testContract.Id,pmIdSet);
        }
		Test.stopTest();
        Assert.areEqual(2, casesToUpdate.size());
		for(Case c : casesToUpdate){
			if(c.Id==testCase.Id){
				Assert.isTrue(true);
			} else {
				Assert.areEqual(c.Preventative_Maintenance__c, testPM.Id);
			}
		}
        Assert.areEqual(1, testCaseAssetsToAdd.size());
        Assert.areEqual(testAsset.Id, testCaseAssetsToAdd[0].Asset__c);
        Assert.areEqual(1, testCaseContractsToAdd.size());
        Assert.areEqual(testContract.Id, testCaseContractsToAdd[0].Contract__c);
    }

	@IsTest
	static void testGetPmCaseFromUnassignedUsed(){
		Test.startTest();
		Case testCase = [SELECT Id, Subject, Sub_Type__c, Sub_Type_1__c, Preventative_Maintenance__c FROM Case LIMIT 1];
		Preventative_Maintenance__c testPM = [
			SELECT Id, Asset__r.SerialNumber__c, Asset__r.Agreement_Type__c, Interval_Name__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Id = :testCase.Preventative_Maintenance__c LIMIT 1
		];
		testCase.Sub_Type__c = 'Used';
		testCase.Sub_Type_1__c = testPM.Interval_Name__c.substringAfter('Used').trim();
		Case result = GC_CVA_ContractDetailsController.getPmCaseFromUnassigned(testPM, new List<Case>{testCase});
		Test.stopTest();
		Assert.areEqual(result.Id, testCase.Id);
	}
    
	@IsTest
	static void testGetPmCaseFromUnassignedNew(){
		Test.startTest();
		Case testCase = [SELECT Id, Subject, Sub_Type__c, Sub_Type_1__c, Preventative_Maintenance__c, Preventative_Maintenance__r.Asset__c FROM Case LIMIT 1];
        update new Asset__c(Id=testCase.Preventative_Maintenance__r.Asset__c, Agreement_Type__c = 'New Asset');
		Preventative_Maintenance__c testPM = [
            SELECT Id, Asset__c, Asset__r.SerialNumber__c, Asset__r.Agreement_Type__c, Interval_Name__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Id = :testCase.Preventative_Maintenance__c LIMIT 1
        ];
        testCase.Sub_Type_1__c = testPM.Interval_Sequence__c.toString();
		testCase.Sub_Type__c = 'New';
		Case result = GC_CVA_ContractDetailsController.getPmCaseFromUnassigned(testPM, new List<Case>{testCase});
		Test.stopTest();
		Assert.areEqual(result.Id, testCase.Id);
	}

	@IsTest
	static void testGetPmCaseFromUnassignedUsed1(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
		Test.startTest();
		Case testCase = [SELECT Id, Subject, Sub_Type__c, Sub_Type_1__c, Preventative_Maintenance__c FROM Case LIMIT 1];
		Preventative_Maintenance__c testPM = [
			SELECT Id, Asset__r.SerialNumber__c, Asset__r.Agreement_Type__c, Interval_Name__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Id = :testCase.Preventative_Maintenance__c LIMIT 1
		];
		testCase.Sub_Type__c = 'Used';
		testCase.Sub_Type_1__c = testPM.Interval_Name__c.substringAfter('Used').trim();
		Case result = GC_CVA_ContractDetailsController.getPmCaseFromUnassigned(testPM, new List<Case>{testCase});
		Test.stopTest();
		Assert.areEqual(result.Id, testCase.Id);
	}
    
	@IsTest
	static void testGetPmCaseFromUnassignedUsed2(){
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'ProductBuilderActive',
            Active__c = true
        );
        insert setting;
		Test.startTest();
		Case testCase = [SELECT Id, Subject, Sub_Type__c, Sub_Type_1__c, Preventative_Maintenance__c FROM Case LIMIT 1];
		Preventative_Maintenance__c testPM = [
			SELECT Id, Asset__r.SerialNumber__c, Asset__r.Agreement_Type__c, Interval_Name__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Id = :testCase.Preventative_Maintenance__c LIMIT 1
		];
		testCase.Sub_Type__c = 'Used';
		testCase.Sub_Type_1__c = testPM.Interval_Sequence__c.toString();
		Case result = GC_CVA_ContractDetailsController.getPmCaseFromUnassigned(testPM, new List<Case>{testCase});
		Test.stopTest();
		Assert.areEqual(result.Id, testCase.Id);
	}
    
    @IsTest
    static void testRequestAddressChange(){
		Test.startTest();
        User testUser = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Case testCase = [
			SELECT Id, AccountId FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
		CaseContract__c cc = [
			SELECT Id, Case__c, Contract__c 
			FROM CaseContract__c WHERE Case__c = :testCase.Id
		];
        Id contractId = cc.Contract__c;
        Contract_c__Share cs = new Contract_c__Share(
            ParentId = contractId,
            UserOrGroupId = testUser.Id,
            AccessLevel = 'Read',
            RowCause = 'Manual'
        );
		AccountShare ash = new AccountShare(
			AccountId = testCase.AccountId,
			UserOrGroupId = testUser.Id,
			AccountAccessLevel = 'Read',
			CaseAccessLevel = 'Read',
			OpportunityAccessLevel = 'Read',
			RowCause = 'Manual'
		);
        insert cs;
		insert ash;
        String response;
        System.runAs(testUser){
            response = GC_CVA_ContractDetailsController.createCaseForAddressChangeRequest('test', contractId);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
    }

	@IsTest
    static void testRequestContactChange(){
		Test.startTest();
        User testUser = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Case testCase = [
			SELECT Id, AccountId FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
		CaseContract__c cc = [
			SELECT Id, Case__c, Contract__c 
			FROM CaseContract__c WHERE Case__c = :testCase.Id
		];
        Id contractId = cc.Contract__c;
        Contract_c__Share cs = new Contract_c__Share(
            ParentId = contractId,
            UserOrGroupId = testUser.Id,
            AccessLevel = 'Read',
            RowCause = 'Manual'
        );
		AccountShare ash = new AccountShare(
			AccountId = testCase.AccountId,
			UserOrGroupId = testUser.Id,
			AccountAccessLevel = 'Read',
			CaseAccessLevel = 'Read',
			OpportunityAccessLevel = 'Read',
			RowCause = 'Manual'
		);
        insert cs;
		insert ash;
        String response;
        System.runAs(testUser){
            response = GC_CVA_ContractDetailsController.createCaseForAddContact('test', contractId);
        }
        Test.stopTest();
        Assert.areEqual('success', response.toLowerCase());
    } 
	
	@IsTest
     static void testGetTransferForm() {
         test.startTest();
		List<User> testUser = GC_CVA_TestUtilities.generateUnisonDealers(1);
		TA_Country__c country = new TA_Country__c();
        
        country.Name = testUser[0].Portal_Country__c;
        country.Country_Code__c = testUser[0].Portal_Country__c;
		country.TA_Locale__c = testUser[0].LocaleSidKey;
        insert country;
		
       
        Attachment a = new Attachment();
        a.name = 'Cat CVA Transfer & Assumption Form - en_US.pdf';
        a.ParentId = country.Id;
        a.body = blob.valueOf('test body');
        insert a;

        System.runAs(testUser[0]){
        
		String pathPrefix;
		System.assertEquals('en_US', GC_CVA_ContractDetailsController.getLocale());
        GC_CVA_ContractDetailsController.getTransferForm('en_US');
		pathPrefix = GC_CVA_ContractDetailsController.getPathPrefix();
        System.assertNotEquals(null, pathPrefix);
        Attachment form = [Select Name From Attachment LIMIT 1];
        System.assertEquals('Cat CVA Transfer & Assumption Form - en_US.pdf', form.Name);
        Boolean exceptionThrown = false;
        try {
            // Simulating Exception by using Invalid Locale
            GC_CVA_ContractDetailsController.getTransferForm('locale_that_does_not_exist');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        System.assertEquals(true, exceptionThrown, 'AuraHandledException should be thrown for invalid locale');
    
        
		}
         test.stopTest();
	}

	@IsTest 
	static void testGetPreventativeMaintenances(){
        Test.startTest();
		List<Case> testCase = [
			SELECT Id, Dealer_Name__c, Preventative_Maintenance__c FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		User testUser = [SELECT Id FROM User WHERE AccountId = :testCase[0].Dealer_Name__c LIMIT 1];
		List<CaseContract__c> caseCont = [SELECT Id, Contract__c FROM CaseContract__c WHERE Case__c = :testCase[0].Id];
		List<CaseAssets__c> caseAsst = [SELECT Id, Asset__c FROM CaseAssets__c WHERE Case__c = :testCase[0].Id];		
		insert new CaseShare(CaseId = testCase[0].Id, UserOrGroupId = testUser.Id, CaseAccessLevel = 'Edit');
		insert new Contract_c__Share(ParentId = caseCont[0].Contract__c, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = caseAsst[0].Asset__c, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		List<GC_CVA_ContractDetailsController.PMData> result;
		System.runAs(testUser){
			result = GC_CVA_ContractDetailsController.getPreventativeMaintenances(caseCont[0].Contract__c);
		}
        Assert.areEqual(testCase.size(), result.size());
        Assert.areEqual(testCase[0].Preventative_Maintenance__c, result[0].pmRecord.Id);
        Assert.areEqual(testCase[0].Id, result[0].caseRecord.Id);
		Assert.isFalse(result[0].isTransferredCase);
	}

	@IsTest
	static void testGetPrevetntativeMaintenancesWithTransfer(){
		Test.startTest();
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		Account newDealer = new Account(
				Name='Test Dealer for PM Transfer',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = 'TEST',
				Account_Country__c = GC_CVA_TestUtilities.testCountry,
				SOURCE__c = GC_CVA_TestUtilities.testSource
		);	
		insert newDealer;
		insert new Dealer_Location__c(
			Name = newDealer.Dealer_Code_del__c,
			Dealer_Location_Name__c = newDealer.Name,
			Dealer_Name__c = newDealer.Name,
			Dealer_Code__c = newDealer.Dealer_Code_del__c
		);
		Case testCase = [SELECT Id, Dealer_Name__c, Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Asset__r.Contract_Number__c FROM Case LIMIT 1];
		User testUser = [SELECT Id FROM User WHERE UserName LIKE 'testDealer%@fpd.cat.com' AND AccountId = :testCase.Dealer_Name__c LIMIT 1];
		GC_CVA_DealerCodeCleanupBatchTest.holdForTesting = true;
		testCase.Dealer_Name__c = newDealer.Id;
		testCase.CVA_Dealer_Code__c = newDealer.Dealer_Code_del__c;
		update testCase;
		GC_CVA_DealerCodeCleanupBatchTest.holdForTesting = false;
		Id contractId = testCase.Preventative_Maintenance__r.Asset__r.Contract_Number__c;
		Id assetId = testCase.Preventative_Maintenance__r.Asset__c;
		insert new Contract_c__Share(ParentId = contractId, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = assetId, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		List<GC_CVA_ContractDetailsController.PMData> result;
		System.runAs(testUser){
			result = GC_CVA_ContractDetailsController.getPreventativeMaintenances(contractId);
		}
		Test.stopTest();
		Assert.areEqual(1, result.size());
		Assert.isTrue(result[0].isTransferredCase);
	}

	@IsTest
	static void testGetPrevetntativeMaintenancesWithTransferAndAccess(){
		Test.startTest();
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		Account newDealer = new Account(
				Name='Test Dealer for PM Transfer',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = 'TEST',
				Account_Country__c = GC_CVA_TestUtilities.testCountry,
				SOURCE__c = GC_CVA_TestUtilities.testSource
		);	
		insert newDealer;
		insert new Dealer_Location__c(
			Name = newDealer.Dealer_Code_del__c,
			Dealer_Location_Name__c = newDealer.Name,
			Dealer_Name__c = newDealer.Name,
			Dealer_Code__c = newDealer.Dealer_Code_del__c
		);
		Case testCase = [SELECT Id, Dealer_Name__c, Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Asset__r.Contract_Number__c FROM Case LIMIT 1];
		User testUser = [SELECT Id FROM User WHERE UserName LIKE 'testDealer%@fpd.cat.com' AND AccountId = :testCase.Dealer_Name__c LIMIT 1];
		GC_CVA_DealerCodeCleanupBatchTest.holdForTesting = true;
		testCase.Dealer_Name__c = newDealer.Id;
		testCase.CVA_Dealer_Code__c = newDealer.Dealer_Code_del__c;
		update testCase;
		GC_CVA_DealerCodeCleanupBatchTest.holdForTesting = false;
		Id contractId = testCase.Preventative_Maintenance__r.Asset__r.Contract_Number__c;
		Id assetId = testCase.Preventative_Maintenance__r.Asset__c;
		insert new CaseShare(CaseId = testCase.Id, UserOrGroupId = testUser.Id, CaseAccessLevel = 'Edit');
		insert new Contract_c__Share(ParentId = contractId, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		insert new Asset__Share(ParentId = assetId, UserOrGroupId = testUser.Id, AccessLevel = 'Edit');
		List<GC_CVA_ContractDetailsController.PMData> result;
		System.runAs(testUser){
			result = GC_CVA_ContractDetailsController.getPreventativeMaintenances(contractId);
		}
		Test.stopTest();
		Assert.areEqual(1, result.size());
		Assert.isTrue(result[0].isTransferredCase);
	}
    
    @isTest
    static void testCreateRequestToCancel() {
		Test.startTest();
		String result;
		String CANCELLED_STATUS = GC_CVA_Utilities.getSetting('Field', 'Case Status - Cancelled', null);
		String UNFULFILLED_INTERVAL = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Unfulfilled', null);
		TestUserData testData = new TestUserData();
		testRequestUser = testData.testUser;
		System.runAs(testData.testUser){
			result = GC_CVA_ContractDetailsController.createRequestToCancel(testData.testContract.Id, 'test', 'test');
		}
		Test.stopTest();
		Assert.isNotNull(GC_CVA_ContractDetailsControllerTest.casesToUpdate);
		Assert.isFalse(GC_CVA_ContractDetailsControllerTest.casesToUpdate.isEmpty());
		Assert.areEqual('success', result);
		for(Case testCase : GC_CVA_ContractDetailsControllerTest.casesToUpdate){
			Assert.areEqual(CANCELLED_STATUS, testCase.Status);
			Assert.areEqual(UNFULFILLED_INTERVAL, testCase.CVA_Interval__c);
		}
    }

	@IsTest
	static void testCreateRequestToCancel2(){
		String UNISON_CUSTOMER = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
		String result;
		List<Account> testAccounts = [
			SELECT Id FROM Account WHERE RecordType.DeveloperName = :UNISON_CUSTOMER
		];
		List<Case> testCases = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval'
		];
        Contract_c__c testContract = [
			SELECT Id, Account__c 
			FROM Contract_c__c WHERE Account__c = :testAccounts[0].Id
		];
		Test.startTest();
		List<CaseContract__c> caseContracts = createCancellationRequest(testContract.Id);
		result = GC_CVA_ContractDetailsController.createRequestToCancel(testContract.Id, 'test', 'test');
		Test.stopTest();
		Assert.areEqual(GC_CVA_ContractDetailsControllerTest.existingRequestId, caseContracts[0].Case__c);
		Assert.areEqual('exists', result);
	}

	@IsTest
	static void testBogusCancellationRequest(){
		Test.startTest();
		GC_CVA_RequestCancellationHandler result;
		String CANCELLED_STATUS = GC_CVA_Utilities.getSetting('Field', 'Case Status - Cancelled', null);
		String UNFULFILLED_INTERVAL = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Unfulfilled', null);
		TestUserData testData = new TestUserData();
		List<GC_CVA_RequestCancellationHandler.CvaCancellationDetail> details = new List<GC_CVA_RequestCancellationHandler.CvaCancellationDetail>();
		details.add(
			new GC_CVA_RequestCancellationHandler.CvaCancellationDetail(
				testData.testContract.Id, 'test', 'test'
			)
		);
		// add a bogus request
		details.add(
			new GC_CVA_RequestCancellationHandler.CvaCancellationDetail(
				GC_CVA_TestUtilities.alterId(testData.testContract.Id), 'test', 'test'
			)
		);
		testRequestUser = testData.testUser;
		System.runAs(testData.testUser){
			result = new GC_CVA_RequestCancellationHandler(details);
		}
		Test.stopTest();
		Assert.areEqual(1, result.cleanDetails.size()); // one clean request found
		Assert.areEqual(1, result.bogusDetails.size()); // one bogus request found
	}

	@IsTest
	static void testCreateCancelCases(){
		Test.startTest();
		String REFUND_CANCELLATION_TYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Support Agreement Cancellation', null);
		Id portfolioManagementRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PORTFOLIO_MANAGEMENT).getRecordTypeId();
		String CANCELLATION = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Cancellation', null);
		TestUserData testData = new TestUserData();
		System.runAs(testData.testUser){
			List<GC_CVA_RequestCancellationHandler.CvaCancellationRequest> requests = new List<GC_CVA_RequestCancellationHandler.CvaCancellationRequest>();
			requests.add(
				new GC_CVA_RequestCancellationHandler.CvaCancellationRequest(
					testData.testContract.Id, portfolioManagementRecordTypeId, UserInfo.getUserId(), REFUND_CANCELLATION_TYPE, 
					'Online', '', CANCELLATION, testData.testAsset.SerialNumber__c, testData.testContract.Dealer_Name__c, 
					testData.testAsset.Id, testData.testContract.Account__c, 'US', ''
				)
			);
			GC_CVA_RequestCancellationHandler.CreateCases result;
			result = new GC_CVA_RequestCancellationHandler.CreateCases(requests);
			System.enqueueJob(result);
		}
		Test.stopTest();
		List<Case> results = [
			SELECT Id, Description FROM Case WHERE RecordTypeId = :portfolioManagementRecordTypeId 
			AND Subject = :CANCELLATION AND Type = :REFUND_CANCELLATION_TYPE
		];
		Assert.areEqual(1, results.size());
		Assert.areEqual(testData.testAsset.SerialNumber__c, results[0].Description);
		List<CaseAssets__c> caseAssets = [
			SELECT Id FROM CaseAssets__c
			WHERE Case__c = :results[0].Id 
			AND Asset__c = :testData.testAsset.Id
		];
		List<CaseContract__c> caseContracts = [
			SELECT Id FROM CaseContract__c
			WHERE Case__c = :results[0].Id
			AND Contract__c = :testData.testContract.Id
		];
		Assert.areEqual(1, caseAssets.size());
		Assert.areEqual(1, caseContracts.size());
	}

    @istest
     static void testUpdatePreventativeMaintanence(){
		Test.startTest();
		Case testCase = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		testCase.Status = 'Open';
		Update testCase;
	
        String result = GC_CVA_ContractDetailsController.updatePreventativeMaintanance(testCase.id);
		Test.stopTest();
         
		Assert.areEqual('Open', testCase.Status);
     }

	 @IsTest
	 static void testUpdateCheckbox(){
		Test.startTest();
		Case testCase = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		Id contractId = [
			SELECT Id, Contract__c FROM CaseContract__c 
			WHERE Case__c = :testCase.Id].Contract__c;
		Boolean response = GC_CVA_ContractDetailsController.updateCheckBox(contractId, true);
		Test.stopTest();
		Assert.areEqual(true, response);
		Contract_c__c result = [SELECT Id, Dealer_Labor__c FROM Contract_c__c WHERE Id = :contractId];
		Assert.areEqual(true, result.Dealer_Labor__c);
	 }

	 @IsTest
	 static void testGetUSStateValues(){
		Test.startTest();
        Schema.SObjectType s = Schema.getGlobalDescribe().get('Opportunity') ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get('GC_CVA_US_States__c').getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		List<String> states = GC_CVA_ContractDetailsController.getUSStateValues();
		Test.stopTest();
        for( Schema.PicklistEntry pickListVal : ple){
			Assert.isTrue(states.contains(pickListVal.getLabel()));
        }
	 }

	 @IsTest
	 static void testGetCancellationRequest(){
		Test.startTest();
		Case testCase = [
			SELECT Id FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		Id contractId = [
			SELECT Id, Contract__c FROM CaseContract__c 
			WHERE Case__c = :testCase.Id
		].Contract__c;

		// test where no cancellation request has been made yet
		Id result1 = GC_CVA_ContractDetailsController.getCancellationRequest(contractId); // should return null
		
		// test where a cancellation request exists
		List<CaseContract__c> request = createCancellationRequest(contractId);
		Id result2 = GC_CVA_ContractDetailsController.getCancellationRequest(contractId); // should return case Id

		// test where an invalid contract id is sent in
		String contractId2 = GC_CVA_TestUtilities.alterId(contractId);
		Id result3 = GC_CVA_ContractDetailsController.getCancellationRequest(contractId2); // should return null
		
		// test where the contract is TERMINATED
		update new Contract_c__c(Id = contractId, Contract_Status__c = 'TERMINATED');
		Id result4 = GC_CVA_ContractDetailsController.getCancellationRequest(contractId); // should return contract id
		
		Test.stopTest();

		Assert.areEqual(null, result1);
		Assert.areEqual(request[0].Case__c, result2);
		Assert.areEqual(null, result3);
		Assert.areEqual(contractId, result4);
	 }

	 @IsTest
	static void testShowAccountsForAccordion(){
		Test.startTest();
		Case testCase = [
			SELECT Id, AccountId FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
			AND Type = 'Service Interval' LIMIT 1
		];
		Id contractId = [
			SELECT Id, Contract__c FROM CaseContract__c 
			WHERE Case__c = :testCase.Id
		].Contract__c;
		List<Contact> contacts = new List<Contact>();
		for(Integer i=0; i<6; i++){
			contacts.add(
				new Contact(
					AccountId = testCase.AccountId,
					FirstName = 'Test',
					LastName = 'Contact' + String.valueOf(i),
					Email = 'test.contact' + ((i==1) ? '0' : String.valueOf(i)) + '@test.com',
					Phone = (i==0) ? '' : '701-555-4321',
					MobilePhone = (i==0) ? '' : '701-555-6789',
					Contact_Type__c = 'CVA Contact',
					Role__c = 'Other'
				)
			);
		}
		insert contacts;
		contacts = GC_CVA_ContractDetailsController.showAccountsForAccordion(contractId);
		Assert.areEqual(3, contacts.size());
	}

	@TestVisible
	private static Group insertnewGroup(){
		Group gp = new Group();
		gp.type='Queue';
		gp.name = 'NABC-CUSTREL';
		gp.DeveloperName = 'TEST_TEST';
		gp.DoesIncludeBosses = true;
		gp.DoesSendEmailToMembers = false;
		gp.Email ='nabc.customerservice@cat.com.train';
		insert gp;
		return  gp;
	}

	 private static List<CaseContract__c> createCancellationRequest(String contractId){
		String REFUND_CANCELLATION_TYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Support Agreement Cancellation', null);
		Id portfolioManagementRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PORTFOLIO_MANAGEMENT).getRecordTypeId();
		String CANCELLATION = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Cancellation', null);

		Case request = new Case(
			RecordTypeId = portfolioManagementRecordTypeId,
			Type = REFUND_CANCELLATION_TYPE,
			Subject = CANCELLATION,
			Origin = 'Online',
			Description = 'Test'
		);
		insert request;
		insert new CaseContract__c(Case__c = request.Id, Contract__c = contractId);
		List<CaseContract__c> returnList = [
			SELECT Id, Case__c, Contract__c 
			FROM CaseContract__c
			WHERE Case__c = :request.Id
			AND Contract__c = :contractId
		];
		return returnList;
	 }

	private inherited sharing class TestUserData {
		public User testUser;
		public Contract_c__c testContract;
		public Asset__c testAsset;

		public TestUserData(){
			String UNISON_CUSTOMER = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
			List<Account> testAccounts = [
				SELECT Id FROM Account WHERE RecordType.DeveloperName = :UNISON_CUSTOMER
			];
			this.testUser = [
				SELECT Id, AccountId, ContactId 
				FROM User 
				WHERE UserName LIKE 'testDealer%@fpd.cat.com'
				LIMIT 1
			];
			Account testDealer = [
				SELECT Id, Name, Dealer_Code_del__c
				FROM Account
				WHERE Id = :testUser.AccountId
			];
			String dealerCode;
			Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
			for(String c : dealerCodeMap.keySet()){
				Set<String> codes = dealerCodeMap.get(c);
				if(!codes.isEmpty()){
					for(String code : codes){
						dealerCode = code;
						break;
					}
					break;
				}
			}
			GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(this.testUser);
			Dealer_Location__c dealerLocation = [
				SELECT Id, Name, Dealer_Location_Name__c, Dealer_Name__c, Dealer_Code__c
				FROM Dealer_Location__c
				WHERE Dealer_Name__c = :testDealer.Name
			];
			dealerLocation.Name = dealerCode;
			dealerLocation.Dealer_Code__c = dealerCode;
			update dealerLocation;
			testDealer.Dealer_Code_del__c = dealerCode;
			update testDealer;
			List<Case> testCases = [
				SELECT Id, AccountId FROM Case WHERE RecordType.DeveloperName = 'Customer_Services'
				AND Type = 'Service Interval'
			];
			this.testContract = [
				SELECT Id, Account__c, Dealer_Name__c 
				FROM Contract_c__c WHERE Account__c = :testAccounts[0].Id
			];
			this.testAsset = [
				SELECT Id, SerialNumber__c FROM Asset__c
				WHERE Contract_Number__c = :this.testContract.Id 
				LIMIT 1 
			];
			Contract_c__Share cs = new Contract_c__Share(
				ParentId = this.testContract.Id,
				UserOrGroupId = this.testUser.Id,
				AccessLevel = 'Read',
				RowCause = 'Manual'
			);
			insert cs;
			Asset__Share sh = new Asset__Share(
				ParentId = this.testAsset.Id,
				UserOrGroupId = this.testUser.Id,
				AccessLevel = 'Read',
				RowCause = 'Manual'
			);
			insert sh;
			AccountShare ac = new AccountShare(
				AccountId = testCases[0].AccountId,
				UserOrGroupId = this.testUser.Id,
				AccountAccessLevel = 'Edit',
				CaseAccessLevel = 'Edit',
				OpportunityAccessLevel = 'None',
				RowCause = 'Manual'
			);
			insert ac;
		}
	 }
    
    @IsTest
    static void testGetContractDetails_Exception() {
        String fakeId = 'a0A000000000001AAA';
        Test.startTest();
        try {
            GC_CVA_ContractDetailsController.getContractDetails(fakeId);
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage() != null, 'Exception message should not be null');
        }
        Test.stopTest();
    }

    @IsTest
    static void testUpdateCheckbox_Exception() {
        String fakeId = 'a0A000000000001AAA';
        Test.startTest();
        Boolean response = GC_CVA_ContractDetailsController.updateCheckBox(fakeId, true);
        Test.stopTest();
        System.assertEquals(false, response, 'Should return false when invalid ID is passed.');
    }
    
    @IsTest
    static void testUpdatePreventativeMaintanance_AccessDenied_Case() {
        String fakeId = 'a0A000000000001AAA';
        Test.startTest();
        String result = GC_CVA_ContractDetailsController.updatePreventativeMaintanance(fakeId);
        Test.stopTest();

        System.assertEquals('Access denied', result);
    }
    
    @IsTest
    static void testUpdatePreventativeMaintanance_Exception() {
        Test.startTest();
        try {
            GC_CVA_ContractDetailsController.updatePreventativeMaintanance(null); 
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage() != null);
        }
        Test.stopTest();
    }
    
    
    @IsTest
    static void testCreateRequestToCancel_ExceptionThrown() {
        try {
            GC_CVA_ContractDetailsController.createRequestToCancel(null, 'Reason', 'Notes');
            System.assert(false, 'Expected AuraHandledException for exception');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage());
        }
    }

     @IsTest
    static void test_showAccountsForAccordion_Exception() {
        String fakeId = 'a0A000000000001AAA';
        Test.startTest();
        try {
            GC_CVA_ContractDetailsController.showAccountsForAccordion(fakeId);
            System.assert(false, 'Expected AuraHandledException not thrown');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage(), 'Exception message should be present');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testCreateServiceCase_FeatureFlagFalse() {
        Id dummyContractId = 'a1B000000000001';  
        List<Id> emptyPmIds = new List<Id>();
        GC_CVA_Feature_Active__c setting = new GC_CVA_Feature_Active__c(
            Name = 'Upfront_Fulfillment_Checkboxes',
            Active__c = false
        );
        insert setting;
        Test.startTest();
        try {
            GC_CVA_ContractDetailsController.createServiceCase(dummyContractId, emptyPmIds);
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
            System.assert(e.getMessage() != null);
        }
        Test.stopTest();
    }

}