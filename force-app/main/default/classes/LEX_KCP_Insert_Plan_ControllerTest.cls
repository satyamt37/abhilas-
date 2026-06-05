@isTest
private class LEX_KCP_Insert_Plan_ControllerTest {
	
	@isTest 
	static void testgetActivityNameTypes() {
		list<GC_utility.PicklistOption> activityTypes = LEX_KCP_Insert_Plan_Controller.getActivityNameTypes();
		System.assert(!activityTypes.isEmpty());
	}
	
	@isTest 
	static void testinsertNewKCP() {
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

		GC_Utility.DetailedResponse response = LEX_KCP_Insert_Plan_Controller.insertNewKCP(newKCP.Id, 'test activity', '3');
		System.assert(response.isSuccess); 
	}

	@isTest 
	static void testgetFieldLabels() {

		LEX_KCP_Insert_Plan_Controller.FieldLabels labels = LEX_KCP_Insert_Plan_Controller.getFieldLabels();
		System.assert(labels != null);
	}
	
}