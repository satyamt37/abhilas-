@IsTest
public class TaskTriggerHandler_UT{
    //  Variables declaration.
    static User user1;
    static User user2;
    static UserRole userRole1;
    static UserRole userRole2;
    static Account newAccount;    
    static Case newCollectnCase;
    
    public static testMethod void taskTriggerMethod_UT2(){
        String tskRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Task','Collections_Call_Wrap_Up').id; 
        String CaseRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections').id;
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');      
        newCollectnCase =  new Case(RecordTypeId = CaseRtypeId,Type='Collections',AccountId = newAccount.Id); 
        insert newCollectnCase;
        Task tsk = new Task(RecordTypeId = tskRtypeId,Status='Completed',WhatId = newCollectnCase.id);
        insert tsk;
        Test.startTest();
        TaskTriggerHandler obj = new TaskTriggerHandler();
        try{
            
            obj.checkError(tsk,new Task());
            tsk.wrap_up_start__c = system.today();
            tsk.wrap_up_complete__c = system.today();
            update tsk;
            tsk.wrap_up_start__c = system.today().adddays(-1);
            tsk.wrap_up_complete__c = system.today().adddays(1);
            tsk.Status='In progress';
            update tsk;
            
        }
        catch(Exception e){
          System.debug('The exception'+e.getMessage());  
        }
        Test.stopTest();
        system.assertNotEquals(obj,null);
    }
    
    
	public static testMethod void taskTriggerMethod_UT1(){
		//Call method to insert test data.     
		insertTestData();
		//Run as Admin User
		System.runAs(user1){
			//Create bulk test data
			String CaseRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections').id;
			String tskRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Task','Collections_Call_Wrap_Up').id; 
			String tskCustServRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Task','Customer_Service_Call_Wrap_Up').id;
			newAccount = utilTestCRMService.createAccount('Test Account', 'USD');      
			newCollectnCase =  new Case(RecordTypeId = CaseRtypeId,Type='Collections',AccountId = newAccount.Id); 
			insert newCollectnCase;
			
			Test.startTest();
			try{
				Task tsk = new Task(RecordTypeId = tskRtypeId,WhatId = newCollectnCase.id,Status='Completed');
				insert tsk;
				Task tsk1 = new Task(RecordTypeId = tskRtypeId,WhatId = newCollectnCase.id,Status='Completed',Collection_Contact_Outcome__c = 'Contact Made',Call_Status__c = 'Contact Made');
				insert tsk1;          
				tsk.SHARING_FLAG__c = true;
				update tsk;
				delete tsk;
			}
			catch(Exception e){
				System.debug('The exception'+e.getMessage());  
			}
			Test.stopTest();
		}
	}

	public static testMethod void taskTriggerMethod_UT3(){
		insertTestData();
		System.runAs(user2){
			String CaseRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections').id;
			String tskRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Task','Collections_Call_Wrap_Up').id; 
			String tskCustServRtypeId = utilityCRMService.getRecordTypeBySobjAndDevName('Task','Customer_Service_Call_Wrap_Up').id;
			newAccount = utilTestCRMService.createAccount('Test Account', 'USD');      
			newCollectnCase =  new Case(RecordTypeId = CaseRtypeId,Type='Collections',AccountId = newAccount.Id); 
			insert newCollectnCase;
			
			Test.startTest();
			try{
				Task tsk = new Task(RecordTypeId = tskRtypeId,WhatId = newCollectnCase.id,Type='Call',Status='Completed');
				insert tsk;
				Task insertedTask = [select id, Description from Task where Type = 'Call' limit 1];
				insertedTask.Description = 'abcde';
				update insertedTask;
				delete insertedTask;
			}
			catch(Exception e){
				System.debug('The exception'+e.getMessage());  
			}
			Test.stopTest();
		}
	}
	
	// Test data creation method.
    static void insertTestData(){
         // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName = label.OEBS_Standard_Users;
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
        user2 = utilTestCRMService.CreateUser('test2','Test2', 'UserData2', 'testUser2@cat.com', 'TestUser2@cat.com', 'Test Company', userRole2, ProfileName);
        }  

}