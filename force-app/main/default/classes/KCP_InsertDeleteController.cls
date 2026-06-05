public with sharing class KCP_InsertDeleteController {
	public Plan_Activities__c kcpPlan {get; set;}
	string parentId {get; set;}
	
	public KCP_InsertDeleteController(ApexPages.StandardController controller){
		kcpPlan = (Plan_Activities__c) controller.getRecord();
		parentId = ApexPages.currentPage().getParameters().get('parentid');
		system.debug('parent id = ' + parentId);
	}
	
	public PageReference GoToKCP(){
		if (parentId != null && parentId != ''){
			pagereference p1 = new PageReference('/' + parentId); 
		p1.setRedirect(true);
		return p1;
		}else{
			pagereference p1 = new PageReference('/' + kcpPlan.KCP_Activity_Plan__c); 
			p1.setRedirect(true);
			return p1;
		}
		
	}
    
	public pageReference Save(){
		system.debug('kcp name = ' + kcpPlan.Activity_Name__c);
		system.debug('kcp sequence = ' + kcpPlan.Activity_Sequence__c);
		if (kcpPlan.Activity_Sequence__c == null || kcpPlan.Activity_Name__c == null){
			this.addMessage(ApexPages.Severity.ERROR, 'Please Enter all fields');
			return ApexPages.currentPage();
		}
		
		this.insertNewKCP();
		Plan_Activities__c insertedplan = [select id from Plan_Activities__c where Name =: kcpPlan.Name and KCP_Activity_Plan__c =: kcpPlan.KCP_Activity_Plan__c];
		return new PageReference('/'+insertedplan.Id);
	}
    
	public pageReference SaveAndNew(){
		system.debug('kcp name = ' + kcpPlan.Activity_Name__c);
		system.debug('kcp sequence = ' + kcpPlan.Activity_Sequence__c);
		if (kcpPlan.Activity_Sequence__c == null || kcpPlan.Activity_Name__c == null){
			this.addMessage(ApexPages.Severity.ERROR, 'Please Enter all fields');
			return ApexPages.currentPage();
		}
				
		this.insertNewKCP();
		string s = '/' + ('' + kcpPlan.Id).subString(0, 3) + '/e?parentid=' + kcpPlan.KCP_Activity_Plan__c;
		return new Pagereference(s);
	}
    
    public void insertNewKCP(){
		list<Plan_Activities__c> subsiquentPlans = [select Id, Activity_Sequence__c from Plan_Activities__c where Activity_Sequence__c >=: kcpPlan.Activity_Sequence__c
														and KCP_Activity_Plan__c =: kcpPlan.KCP_Activity_Plan__c];
		for(Plan_Activities__c p: subsiquentPlans){
			p.Activity_Sequence__c = p.Activity_Sequence__c + 1;
		}
		update subsiquentPlans;
		
		system.debug('parent id = ' + parentId);
		if (parentId != null && parentId != ''){
			kcpPlan.KCP_Activity_Plan__c = parentId;
		}
		kcpPlan.Name = kcpPlan.Activity_Name__c;
		
		system.debug('Plan to be inserted = ' + kcpPlan.Activity_Name__c + ' and sequece is ' + kcpPlan.Activity_Sequence__c);
		insert kcpPlan;
	}
	
	public pagereference deleteKCP(){
		Plan_Activities__c backURLId = [select id, KCP_Activity_Plan__c, Activity_Sequence__c from Plan_Activities__c where id =: kcpPlan.Id];
		pageReference result = new PageReference('/'+backURLId.KCP_Activity_Plan__c);
		
		list<Plan_Activities__c> subsiquentPlans = [select Id, Activity_Sequence__c from Plan_Activities__c where Activity_Sequence__c >=: backURLId.Activity_Sequence__c 
														and KCP_Activity_Plan__c =: backURLId.KCP_Activity_Plan__c];
		for(Plan_Activities__c p: subsiquentPlans){
			p.Activity_Sequence__c = p.Activity_Sequence__c - 1;
		}
		update subsiquentPlans;
		
		delete kcpPlan;
		
		return result;
	}
	
	private void addMessage(ApexPages.Severity severity,String message)
	{
		ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
		ApexPages.addMessage(myMsg);
	}
}