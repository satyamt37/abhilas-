/*This is a controller class for LEX_KCP_Clone lightning component that is used to clone KCP Activity Plans with 
their associated activities.*/
public with sharing class LEX_KCP_CloneController {
	@Auraenabled
	public static GC_Utility.DetailedResponse cloneWithActivities(string newKCPName, string clonedFromId){
		GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
		try{
			KCP_Activity_Plan__c clonedPlan = new KCP_Activity_Plan__c();
			clonedPlan.Name = newKCPName;
			clonedPlan.Case_Type__c = newKCPName;
			clonedPlan.CurrencyIsoCode = 'USD';
			insert clonedplan;
			
			
			list<Plan_Activities__c> cloneActList = [select id, name, Activity_Name__c, Activity_Sequence__c 
				from Plan_Activities__c where KCP_Activity_Plan__c =: clonedFromId];
			list<Plan_Activities__c> newActList = new list<Plan_Activities__c>();
			if (cloneActList.size()>0){
			    for (Plan_Activities__c p: cloneActList){
			        Plan_Activities__c newPlan = new Plan_Activities__c();
			        newPlan.KCP_Activity_Plan__c = clonedplan.Id;
			        newPlan.Activity_Name__c = p.Activity_Name__c;
			        newPlan.Activity_Sequence__c = p.Activity_Sequence__c;
			        newplan.Name = p.Name;
			        newActList.add(newPlan);
			    }
			}
			insert newActList;
			response.isSuccess = true;
			response.message = clonedplan.Id;

		}
		catch(Exception ex){
			response.isSuccess = false;
			response.message = ex.getMessage();
		}

		return response;
	}

	@Auraenabled
	public static List<GC_utility.PicklistOption> getCaseTypes()
    {
		list<GC_utility.PicklistOption> result = new list<GC_utility.PicklistOption>();
		set<string> existingKCPlist = new set<string>();
		list<KCP_Activity_Plan__c> klist = [select Name from KCP_Activity_Plan__c];
		for (KCP_Activity_Plan__c k:klist){
			existingKCPlist.add(k.Name);
		}		
		
		Schema.DescribeFieldResult fieldResult = Case.Type.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			if(!existingKCPlist.contains(p.getValue()))
			{
				result.add(new GC_utility.PicklistOption(p.getValue(), p.getValue()));
			}
		}
		
		return result;
    }
}