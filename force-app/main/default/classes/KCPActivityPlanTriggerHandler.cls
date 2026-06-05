public with sharing class KCPActivityPlanTriggerHandler {


	public void checkDupCaseType(List<KCP_Activity_Plan__c> kcpPlans){
	
		
		List<KCP_Activity_Plan__c> allKCPPlans = [Select Case_Type__c From KCP_Activity_Plan__c];
		
		Map<String,KCP_Activity_Plan__c> kcpMap = new Map<String,KCP_Activity_Plan__c>();
     	for(KCP_Activity_Plan__c ap:allKCPPlans){
     		kcpMap.put(ap.Case_Type__c, ap);
     	}
		
		for(KCP_Activity_Plan__c kcpPlan:kcpPlans){
        		KCP_Activity_Plan__c plan = kcpMap.get(kcpPlan.Case_Type__c);
        		if(plan != null){
        			kcpPlan.addError('Only One KCP Activity Plan can be created for each Case Type');
        		}
        		
        	}
	}
}