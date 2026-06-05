@isTest
private class LEX_KCP_CloneControllerTest {
	
	@isTest 
	static void testcaseTypes() {
		list<GC_utility.PicklistOption> caseTypes = LEX_KCP_CloneController.getCaseTypes();
		System.assert(!caseTypes.isEmpty());
	}
	
	@isTest 
	static void testcloneWithActivities() {
		KCP_Activity_Plan__c newKCP = new KCP_Activity_Plan__c();
		newKCP.Name = 'Test';
		newKCP.Case_Type__c = 'Test';
		newKCP.CurrencyIsoCode = 'USD';
		insert newKCP;
		
		list<Plan_Activities__c> planList = new list<Plan_Activities__c>();
		for (Integer i = 1; i <= 5; i++){
			Plan_Activities__c p = new Plan_Activities__c();
			p.KCP_Activity_Plan__c = newKCP.Id;
			p.Activity_Name__c = 'Test' + i;
	        p.Activity_Sequence__c = i;
	        p.Name = 'Test' + i;
	        planList.add(p);
		}
		insert planList;

		GC_Utility.DetailedResponse response = LEX_KCP_CloneController.cloneWithActivities('cloned KCP', 
											newKCP.Id);

		System.assert(response.isSuccess);
	}
	
}