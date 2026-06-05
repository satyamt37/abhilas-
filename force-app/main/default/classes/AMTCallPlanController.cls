public with sharing class AMTCallPlanController {
    public Call_Plan__c callPlan {get; set;}
    public Account currentAccount {get; set;}
    public Contact selectedContact {get; set;}
    public ID accountId;
    public ID callplanId {get; set;}
    public String opType {get; set;}
    public Map<String, Schema.SObjectField> fldObjMap = schema.SObjectType.Call_Plan__c.fields.getMap();
    public List<Schema.SObjectField> fldObjMapValues = fldObjMap.values();
         
    
    public AMTCallPlanController (ApexPages.StandardController controller){
        accountId = ApexPages.currentPage().getParameters().get('accountId');
        opType = ApexPages.currentPage().getParameters().get('optype');
        if (optype == 'new'){
        	currentAccount = [select Id, Name, Account_Manager__c, Phone
        		                from Account where Id =: accountId];        
        	callPlan = new Call_Plan__c (Account__c = accountId);  
        	callPlan.CP_Cat_Team_Participants__c  = UserInfo.getFirstName() +' '+ UserInfo.getLastName();
        } 
        if (optype == 'edit' || optype == 'clone'){
        	callplanId = ApexPages.currentPage().getParameters().get('cpId');
            String theQuery = 'SELECT ';
            for(Schema.SObjectField s : fldObjMapValues)
            {
                String theName = s.getDescribe().getName();
                theQuery = theQuery + theName + ',';
            }
            theQuery = theQuery.subString(0, theQuery.length() - 1);
            theQuery = theQuery + ' FROM Call_Plan__c WHERE Id =:callplanId';
            callplan = Database.query(theQuery);
        }         
    }

    public void getPhone(){
        
        selectedContact = [select Id, Name, Phone from Contact where Id =: callPlan.CP_Primary_Stakeholder_Participant__c];
        system.debug ('phone should be ' + selectedContact.Phone);
        callPlan.CP_Phone_Number__c = selectedContact.Phone;  
        system.debug ('phone should be ' + callPlan.CP_Phone_Number__c);
                      
    }

public PageReference SaveCallPlan()
    {
        PageReference pageref  = null;
        List<RecordType> callPlanType = [select Id from RecordType where Name = 'Call Plan'];
        try
        {
        	if (optype == 'new'){
        		callPlan.RecordTypeId = callPlanType[0].Id;
            	insert callPlan;
            	pageref = new PageReference('/'+callPlan.Id);
        	}
        	if (optype == 'edit'){
        		update callPlan;
        		pageref = new PageReference('/'+callPlan.Id);
        	}
        	if (optype == 'clone'){
				Call_Plan__c clone = new Call_Plan__c();            
				clone = callPlan.clone(false, true);
				insert clone;
				pageref = new PageReference('/'+clone.Id);
        	}
        }
        catch(Exception e)
       {
                ApexPages.addMessage(new ApexPages.message(ApexPages.Severity.ERROR, e.getMessage()));
                
       
        }
        
        return pageref;
    }
    
    public PageReference Cancel ()
    {
        PageReference pageref  = null;
        if (optype == 'new')
        {
            pageref = new PageReference('/'+ accountId);
        }
        if (optype == 'edit' || optype == 'clone')
        {
            pageref = new PageReference('/'+ callplanId);
        }
        return pageref;
    }
    
}