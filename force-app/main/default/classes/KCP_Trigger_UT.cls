@isTest
private class KCP_Trigger_UT {

    static testMethod void TestKCPTrigger() {
		case newCase = insertTestData();
		KCP_Activities__c bookContract = [select id, actual_start__c, actual_completion__c from KCP_Activities__c 
											where Case__c =: newCase.Id
												and KCP_Activity_Name__c = 'Update/Book Contract'];
		test.startTest();
		bookContract.actual_start__c = system.now();
		update bookContract;
		bookContract.actual_completion__c = system.now();
		update bookContract;
		test.stopTest();
		Account testAccount = [select Last_Financial_Modification_Date__c from Account where Id =: newCase.AccountId];
		Date kcpDate = date.newinstance(bookContract.Actual_Completion__c.year(), 
    						bookContract.Actual_Completion__c.month(),bookContract.Actual_Completion__c.day());
		system.assertEquals(kcpDate, testAccount.Last_Financial_Modification_Date__c);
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
		return newCase;
	}
}