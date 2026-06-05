@isTest
public class KCP_InsertDelete_UT {
    static testmethod void testInsert(){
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
		Plan_Activities__c newPlan = new Plan_Activities__c();
		ApexPages.standardController sc = new ApexPages.standardController(newPlan);
		KCP_InsertDeleteController controller = new KCP_InsertDeleteController(sc);
		
		controller.kcpPlan.Activity_Name__c = 'test insert';
		controller.kcpPlan.Activity_Sequence__c = 3;
		controller.kcpPlan.KCP_Activity_Plan__c = newKCP.Id;
		pagereference pageref = controller.Save();
		pagereference pagerefBack = controller.GoToKCP();
		Plan_Activities__c oldPlan5 = [select id, Activity_Sequence__c from Plan_Activities__c where name = 'Test5'];
		system.assertequals(6, oldPlan5.Activity_Sequence__c);
    }
    
    static testmethod void testInsertandNew(){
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
		Plan_Activities__c newPlan = new Plan_Activities__c();
		ApexPages.currentPage().getParameters().put('parentId', newKCP.Id);
		ApexPages.standardController sc = new ApexPages.standardController(newPlan);
		KCP_InsertDeleteController controller = new KCP_InsertDeleteController(sc);
		
		controller.kcpPlan.Activity_Name__c = 'test insert';
		controller.kcpPlan.Activity_Sequence__c = 3;
		controller.kcpPlan.KCP_Activity_Plan__c = newKCP.Id;
		pagereference pageref = controller.SaveAndNew();
		pagereference pagerefBack = controller.GoToKCP();
		Plan_Activities__c oldPlan5 = [select id, Activity_Sequence__c from Plan_Activities__c where name = 'Test5'];
		system.assertequals(6, oldPlan5.Activity_Sequence__c);
    }
    
    static testmethod void testDelete(){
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
		Plan_Activities__c deletePlan = [select id from Plan_Activities__c where name = 'Test3'];
		ApexPages.standardController sc = new ApexPages.standardController(deletePlan);
		KCP_InsertDeleteController controller = new KCP_InsertDeleteController(sc);
		
		pagereference pageref = controller.deleteKCP();
		Plan_Activities__c oldPlan5 = [select id, Activity_Sequence__c from Plan_Activities__c where name = 'Test5'];
		system.assertequals(4, oldPlan5.Activity_Sequence__c);
    }
    
}