@isTest
private class KCP_TriggerHandlerTest {

    @isTest
    static void testCreateEnforcementRec() {
        Case newCase = insertTestData();
		KCP_Activities__c bookContract = [SELECT Id, actual_start__c, actual_completion__c, Case__c, KCP_Activity_Name__c, Name
                                            FROM KCP_Activities__c 
											WHERE Case__c =: newCase.Id
											AND KCP_Activity_Name__c = 'Enforcement Transmittal to OC --- Enforcement Application'];
        Test.startTest();
        bookContract.actual_start__c = system.now();
		update bookContract;
		bookContract.actual_completion__c = system.now();
		update bookContract;
        KCP_TriggerHandler kcpTH = new KCP_TriggerHandler();
        kcpTH.CreateEnforcementRec(new List<KCP_Activities__c>{bookContract});
        Test.stopTest();
        List<Enforcement_Gate_Review__c> enforcementRecords = [SELECT Id, Name FROM Enforcement_Gate_Review__c];
		System.assertNotEquals(null, enforcementRecords);
    }

    @isTest
    static void testUpdateLFMdate() {
        Account testAccount = new Account(Name = 'Test Account');
		insert testAccount;
		Id caseRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Customer_Services').Id;
		Case newCase = new Case(recordtypeid = caseRecordTypeId, Type = 'Contract Modification', 
						accountId = testAccount.Id, status = 'Open', Origin = 'Call');
		insert newCase;
		Id contractRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('contract_c__c', 'Unison_Contract_Record_Type').Id;
		list<Contract_c__c> newContractList = new list<Contract_c__c>();
		list<CaseContract__c> newCCList = new list<CaseContract__c>();
		list<string> ccListName = new list<string>();
		for (Integer i = 0; i< 20; i++){
			contract_c__c c = new contract_c__c(recordtypeid = contractRecordTypeId, Name = 'test contract ' + string.valueof(i),
												account__c = testAccount.Id);
			newContractList.add(c);
			if (i < 10){
				ccListName.add(c.Name);
			}
		}
		insert newContractList;
		list<contract_c__c> insertedContractList = [select id from contract_c__c where name IN: ccListName];
		for (contract_c__c c: insertedContractList){
			CaseContract__c cc = new CaseContract__c(case__c = newCase.Id, contract__c = c.Id);
			newCCList.add(cc);
		}
		insert newCCList;
		KCP_Activities__c bookContract = new KCP_Activities__c (case__c = newCase.Id, KCP_Activity_Name__c = 'Update/Book Contract');
		insert bookContract;
        test.startTest();
		bookContract.actual_start__c = system.now();
		update bookContract;
		bookContract.actual_completion__c = system.now();
		update bookContract;
		test.stopTest();
		Account resultAcc = [select Last_Financial_Modification_Date__c from Account where Id =: newCase.AccountId];
		Date kcpDate = date.newinstance(bookContract.Actual_Completion__c.year(), 
    						bookContract.Actual_Completion__c.month(),bookContract.Actual_Completion__c.day());
		system.assertEquals(kcpDate, resultAcc.Last_Financial_Modification_Date__c);
		contract_c__c kcpContract = [select Last_Financial_Modification_Date__c from contract_c__c
										where name = 'test contract 1'];
		contract_c__c nonKcpContract = [select Last_Financial_Modification_Date__c from contract_c__c
										where name = 'test contract 15'];
		system.assertEquals(kcpDate,kcpContract.Last_Financial_Modification_Date__c);
		system.assertEquals(null,nonKcpContract.Last_Financial_Modification_Date__c);
    }

    public static case insertTestData(){
		Account testAccount = new Account(Name = 'Test Account');
		insert testAccount;
		Id caseRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Legal_Department').Id;
		Case newCase = new Case(recordtypeid = caseRecordTypeId, Type = 'Contract Modification', 
						accountId = testAccount.Id, status = 'Open', Origin = 'Call');
		insert newCase;
		Id contractRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('contract_c__c', 'Unison_Contract_Record_Type').Id;
		list<Contract_c__c> newContractList = new list<Contract_c__c>();
		list<CaseContract__c> newCCList = new list<CaseContract__c>();
		list<string> ccListName = new list<string>();
		for (Integer i = 0; i< 20; i++){
			contract_c__c c = new contract_c__c(recordtypeid = contractRecordTypeId, Name = 'test contract ' + string.valueof(i),
												account__c = testAccount.Id);
			newContractList.add(c);
			if (i < 10){
				ccListName.add(c.Name);
			}
		}
		insert newContractList;
		list<contract_c__c> insertedContractList = [select id from contract_c__c where name IN: ccListName];
		for (contract_c__c c: insertedContractList){
			CaseContract__c cc = new CaseContract__c(case__c = newCase.Id, contract__c = c.Id);
			newCCList.add(cc);
		}
		insert newCCList;
		KCP_Activities__c bookContract = new KCP_Activities__c (
            case__c = newCase.Id, 
            KCP_Activity_Name__c = 'Enforcement Transmittal to OC --- Enforcement Application'
        );
		insert bookContract;
		return newCase;
	}
}