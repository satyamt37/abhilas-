@isTest
public class KCP_Clone_UT {
	static testmethod void testSuperClone(){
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
		
		ApexPages.standardController sc = new ApexPages.standardController(newKCP);
		KCP_SuperCloneController controller = new KCP_SuperCloneController(sc);	
		
		list<SelectOption> caseList = controller.getCaseType();
		system.assertnotequals(0,caseList.size());
		controller.newKCPName = 'cloned KCP';
		
		pagereference pageref = controller.SuperCloneKCP();
		integer clonedPlanListCount = [select count() from Plan_Activities__c where KCP_Activity_Plan__r.Name = 'cloned KCP'];
		system.assertequals(5,clonedPlanListCount);
		pagereference pagerefBack = controller.GoToKCP();
	}
	
}