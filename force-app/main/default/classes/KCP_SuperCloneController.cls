public with sharing class KCP_SuperCloneController {
	public string newKCPName {get; set;}	
	public KCP_Activity_Plan__c kcpPlan {get; set;}
	
	
	public KCP_SuperCloneController(ApexPages.StandardController controller){
		kcpPlan = (KCP_Activity_Plan__c) controller.getRecord();
	}
	
	public List<SelectOption> getCaseType()
    {
		list<SelectOption> result = new list<SelectOption>();
		result.add(new SelectOption('None','--' + Label.None + '--'));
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
				result.add(new SelectOption(p.getValue(), p.getValue()));
			}
		}
		system.debug('Final results from the picklist sections: ' + result);
		return result;
    }
	
	public pagereference SuperCloneKCP(){
		
		if(newKCPName == 'None')
		{
			this.addMessage(ApexPages.Severity.ERROR, 'Please Select a Case Type');
			return ApexPages.currentPage();
		}

		KCP_Activity_Plan__c clonedPlan = new KCP_Activity_Plan__c();
		clonedPlan.Name = newKCPName;
		clonedPlan.Case_Type__c = newKCPName;
		clonedPlan.CurrencyIsoCode = 'USD';
		try{
			insert clonedplan;
		}catch(Exception e)
		{
			this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
		}

		KCP_Activity_Plan__c insclonedPlan = [select id from KCP_Activity_Plan__c where name =: newKCPName limit 1];
		
		list<Plan_Activities__c> cloneActList = [select id, name, Activity_Name__c, Activity_Sequence__c from Plan_Activities__c where KCP_Activity_Plan__c =: kcpPlan.Id];
		list<Plan_Activities__c> newActList = new list<Plan_Activities__c>();
		if (cloneActList.size()>0){
		    for (Plan_Activities__c p: cloneActList){
		        Plan_Activities__c newPlan = new Plan_Activities__c();
		        newPlan.KCP_Activity_Plan__c = insclonedPlan.id;
		        newPlan.Activity_Name__c = p.Activity_Name__c;
		        newPlan.Activity_Sequence__c = p.Activity_Sequence__c;
		        newplan.Name = p.Name;
		        newActList.add(newPlan);
		    }
		}
		insert newActList;
		
		pagereference result = new PageReference('/'+insclonedPlan.id);
		return result;
	}
	
	public PageReference GoToKCP(){
		pagereference p1 = new PageReference('/' + kcpPlan.Id); 
		p1.setRedirect(true);
		return p1;
	}
	
	private void addMessage(ApexPages.Severity severity,String message)
	{
		ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
		ApexPages.addMessage(myMsg);
	}
	    
}