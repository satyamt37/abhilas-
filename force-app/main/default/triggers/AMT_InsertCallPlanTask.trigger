trigger AMT_InsertCallPlanTask on Call_Plan__c (after insert, before delete, after update  ){

	public Account currentAccount {get; set;}
	List<Id> TasksToUpdate = new List<Id>{};
	List<Task> UpdateList = new list<Task>();
	List<Task> DeleteList = new list<Task>();
	List<Account> acctList = new list<Account>();
	List<Id> acctIDs = new List<Id>{};
	public ID accountId;
	public String DescriptionTxt = '';
	if (Trigger.isUpdate) {
		// Find Call Plan to update  
		for(Call_Plan__c o: Trigger.new)
		{    
			if (o.Id!= Null){
				TasksToUpdate.add(o.Id);  
				//System.debug('Call Plan Id = ' + o.Id);      
			}
		}    
		List<Call_Plan__c> callplans = [select Id, CP_Call_Purpose__c, CP_Primary_Objective1__c, 
											CP_Primary_Objective2__c, CP_Primary_Objective3__c,
											CP_Primary_Objective4__c, CP_Primary_Objective5__c,
											CP_Meeting_Date_Time__c
										from Call_Plan__c where Id IN: TasksToUpdate];
		// Update the TASK  
		Task[] taskUp = [SELECT Call_Plan_Id__c, OwnerId, Subject, Description, ActivityDate 
							FROM Task WHERE Call_Plan_Id__c IN :TasksToUpdate];        
		for (Call_Plan__c c: callplans){
			
			for(Task a: taskUp){
				//system.debug ('current call purpose is ' + a.Subject);
				// system.debug ('intended call purpose is ' + c.CP_Call_Purpose__c);
				a.Subject=c.CP_Call_Purpose__c;
				a.ActivityDate=c.CP_Meeting_Date_Time__c.date();            
				// Pipe delim
				//a.Description = c.CP_Primary_Objective1__c + ' | ' + c.CP_Primary_Objective2__c + ' | ' +  CP_Primary_Objective3__c + ' | ' + c.CP_Primary_Objective4__c + ' | ' +  CP_Primary_Objective5__c;
				// No delim
				if (c.CP_Primary_Objective1__c != null){               
					a.Description = c.CP_Primary_Objective1__c;           
				}
				if (c.CP_Primary_Objective2__c != null){
					a.Description =  a.Description + ' ' + c.CP_Primary_Objective2__c;
				}
				if (c.CP_Primary_Objective3__c != null){
					a.Description =  a.Description + ' ' + c.CP_Primary_Objective3__c;
				}
				if (c.CP_Primary_Objective4__c != null){
					a.Description =  a.Description + ' ' + c.CP_Primary_Objective4__c;           
				}
				if (c.CP_Primary_Objective5__c != null){
					a.Description =  a.Description + ' ' + c.CP_Primary_Objective5__c;           
				}
				//a.Description = c.CP_Primary_Objective1__c + ' ' + c.CP_Primary_Objective2__c + ' ' +  c.CP_Primary_Objective3__c + ' ' + c.CP_Primary_Objective4__c + ' ' +  c.CP_Primary_Objective5__c;
				UpdateList.add(a);    
			}
		}
			update UpdateList;
	}
	
	else  if (Trigger.isInsert) {
		List<Task> task = new List<Task>();
		for (Integer i = 0; i < Trigger.new.size(); i++) {
			{
				if (Trigger.new[i].CP_Primary_Objective1__c != null){
					DescriptionTxt = Trigger.new[i].CP_Primary_Objective1__c;
				}
				
				if (Trigger.new[i].CP_Primary_Objective2__c != null){
					DescriptionTxt =  DescriptionTxt + ' ' + Trigger.new[i].CP_Primary_Objective2__c;
				}  
				if (Trigger.new[i].CP_Primary_Objective3__c != null){
					DescriptionTxt =  DescriptionTxt + ' ' + Trigger.new[i].CP_Primary_Objective3__c;
				}   
				if  (Trigger.new[i].CP_Primary_Objective4__c != null){
					DescriptionTxt =  DescriptionTxt + ' ' + Trigger.new[i].CP_Primary_Objective4__c;
				}   
				if  (Trigger.new[i].CP_Primary_Objective5__c != null){
					DescriptionTxt =  DescriptionTxt + ' ' + Trigger.new[i].CP_Primary_Objective5__c;
				}
				
	            accountId = Trigger.new[i].Account__c;
				// System.debug('triggerfire');
				// System.debug('call plan external id will be = ' + Trigger.new[i].Id);
                List<RecordType> RType = [select Id from RecordType where Name = 'Standard Task Record Type'];
            	task.add(new Task(
							WhatId = Trigger.new[i].Account__c,
							Call_Plan_Id__c=Trigger.new[i].Id,
							OwnerId=UserInfo.getUserId(),
							Subject=Trigger.new[i].CP_Call_Purpose__c,
							ActivityDate = Trigger.new[i].CP_Meeting_Date_Time__c.date(),
							Description = DescriptionTxt,
							Type = 'Call',
							Priority = 'Normal',
							RecordTypeId = RType[0].Id, 
							CurrencyIsoCode = 'USD',
							Status = 'Not Started'));
			}
		}
		currentAccount = [select Id, Name, Account_Manager__c, Cust_Type_of_Business__c, Cust_Number_of_Contracts__c,
							Website, Total_Active_Assets__c, 
							Total_Net_Investment__c, phone, Description, Call_Plan__c
						from Account where Id =: accountId];
							
		currentAccount.Call_Plan__c = true;
		
		update currentAccount;
		insert task;
	}
	
	else  if (Trigger.isDelete) {
		// Find Call Plan to update
	    
		system.debug ('Start Delete'); 
		    
		for(Call_Plan__c o: Trigger.old)
		{
			if (o.Id!= Null) 
			{
				TasksToUpdate.add(o.Id);
				//system.debug ('CP Id delete =  ' + o.Id);
			}
		}
		List<Call_Plan__c> callplans = [select Id, Account__c, CP_Call_Purpose__c, CP_Primary_Objective1__c,
							CP_Primary_Objective2__c,CP_Primary_Objective3__c,
							CP_Primary_Objective4__c,CP_Primary_Objective5__c, CP_Meeting_Date_Time__c
						from Call_Plan__c where Id IN: TasksToUpdate];
		//system.debug ('CP Id delete =  ' + TasksToUpdate);
		system.debug ('callplans' + callplans);
		
		for (Call_Plan__c cp :callplans){
			system.debug ('account id is:' + cp.Account__c);
			acctIDs.add(cp.Account__c);
		}
		
		List<Account> accts = [select Id, Call_Plan__c from Account where Id IN: acctIDs];
		
		
		for (Account a: accts){
			List<Call_Plan__c> cp = [select Id from Call_Plan__c where Account__c =: a.Id];
			if (cp.size()==1)
			{
				a.Call_Plan__c = false;
				acctList.add(a);
			}
		}
		update acctList;
		Task[] taskUp = [SELECT Call_Plan_Id__c,Id FROM Task WHERE Call_Plan_Id__c IN :TasksToUpdate];                             
		for (Call_Plan__c c: callplans)
		{
			for(Task a: taskUp)
			{
				system.debug ('current call purpose is ' + a.Id);           
				DeleteList.add(a);     
			}
		}
		delete DeleteList;
	}
}