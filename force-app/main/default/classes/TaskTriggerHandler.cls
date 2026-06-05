/***********************************************
* Created By  : Infosys Limited
* Description : Controller Class to Handle the Task object related Logic
* Modification  Log
* Date          Name         Description         
* 12-Aug-2014   Ankit G      Added the logic to populate two fields Last_CollectionCall_Status__c,
*                            Last_Collection_Outcome__c on Case from Task. 
*                            Added New Lines : 49,53,57,61
*                            Modified Line 33: Queried two more fields Last_CollectionCall_Status__c,Last_Collection_Outcome__c    
/************************************************/

public class TaskTriggerHandler {

    public static boolean executeOnce = false;
    
    public static boolean getExecuteOnce(){
        return executeOnce;
    }
    
    public static void setExecuteOnce(){
        executeOnce = true;
    }
    
    public boolean checkError(Task newTask, Task oldTask){
        boolean isError= false;
        set<string> updatedFields = new set<string>();
        Map<String, Schema.SObjectField> schemaFieldMap = Schema.SObjectType.Task.fields.getMap();
        
        for (String fieldName : schemaFieldMap.keySet()) {
            Schema.SObjectField field = schemaFieldMap.get(fieldName);
            
            Schema.Describefieldresult fieldDesc = field.getDescribe();
            boolean isCalculated = fieldDesc.isCalculated();
            
            if(newTask.get(fieldName) != oldTask.get(fieldName) && !isCalculated){   //field is changed and its not formula field
                 updatedFields.add(fieldName); 
            }    
        }
        system.debug('*******updatedFields: '+updatedFields + '***updatedFields.size(): '+updatedFields.size());
        if(updatedFields != null && updatedFields.size() > 0){
            if(!updatedFields.contains('wrap_up_start__c') && !updatedFields.contains('wrap_up_complete__c'))
                isError = true;
                
            else if(updatedFields.contains('wrap_up_start__c') && !updatedFields.contains('wrap_up_complete__c') && updatedFields.size() > 1)
                isError = true;
                
            else if(!updatedFields.contains('wrap_up_start__c') && updatedFields.contains('wrap_up_complete__c') && updatedFields.size() > 1)
                isError = true;  
                
            else if(updatedFields.contains('wrap_up_start__c') && updatedFields.contains('wrap_up_complete__c') && updatedFields.size() > 2)
                isError = true;      
        }
        system.debug('******isError: '+isError);           
        return isError;
    }
    
    
    public void rollUpCallWrapUp(List<Task> callWrapUps, String operation){
        if(!callWrapUps.isEmpty() && callWrapUps.size()>0){
            List<Id> callIds = new List<Id>();
            RecordType collRT = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collections_Call_Wrap_Up'].get(0);
            RecordType custServRT = [SELECT Id FROM RecordType WHERE DeveloperName = 'Customer_Service_Call_Wrap_Up'].get(0);
            RecordType collCaseRT = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collections'].get(0);
            for(Task t:callWrapUps){
                String tId = String.valueOf(t.WhatId);
                if(tId!=null){   // ALM 2189
                    if(t.RecordTypeId == collRT.Id && tId.startsWith('001')){
                        t.addError('Collection Call Wrap Ups can only be created on Collection Cases');
                    }
                    else if(t.RecordTypeId == custServRT.Id && tId.startsWith('500')){
                        t.addError('Customer Service Call Wrap Ups can only be created on an Account');
                    }
                    else{
                        callIds.add(t.WhatId);
                    }
                 }
            }
            if(!callIds.isEmpty() && callIds.size()>0){
                List<Case> cases = [SELECT id, IsClosed, Last_Collection_Status__c,Last_CollectionCall_Status__c, RecordTypeId, Call_Back_Date__c,Last_Call_Date__c, Last_Collection_Call_Outcome__c,Last_Collection_Outcome__c, AccountId FROM Case Where Id IN :callIds];
                List<Case> casestoUpdate = new List<Case>();
                list<Task> translatedWrapUps = [select id, WhatId, Call_Status__c, Collection_Contact_Outcome__c, RecordTypeId, Call_Date__c, ActivityDate from Task where id IN:callWrapUps];
                system.debug ('translated tasks = ' + translatedWrapUps[0].Call_Status__c + ' and ' + translatedWrapUps[0].Collection_Contact_Outcome__c);
                //  List<Id> acctIds = new List<Id>();
                if(!cases.isEmpty() && cases.size()>0){
                    for(Case c:cases){
                        //  callIds.add(c.AccountId);
                        for(Task t:translatedWrapUps){
                            if(t.WhatId == c.Id){
                                if(c.IsClosed == TRUE){
                                    Trigger.newMap.get(t.id).addError('Cannot Create Calls or Tasks on Closed Cases.');
                                }
                                else{
                                    if(t.RecordTypeId == collRT.Id && c.RecordTypeId != collCaseRT.Id){
                                       Trigger.newMap.get(t.id).addError('Collection Call Wrap Ups can only be created on Collection Cases');
                                    }
                                    if(t.RecordTypeId == collRT.Id && c.RecordTypeId == collCaseRT.Id){
                                        if(t.Collection_Contact_Outcome__c != null){
                                            c.Last_Collection_Call_Outcome__c = t.Collection_Contact_Outcome__c;
                                            c.Last_Collection_Outcome__c = t.Collection_Contact_Outcome__c; 
                                        }
                                        else{
                                            c.Last_Collection_Call_Outcome__c = '';
                                            c.Last_Collection_Outcome__c = '';
                                        }
                                        if(t.Call_Status__c != null){
                                            c.Last_Collection_Status__c = t.Call_Status__c;
                                            c.Last_CollectionCall_Status__c = t.Call_Status__c;
                                        }
                                        else{
                                            c.Last_Collection_Status__c = '';
                                            c.Last_CollectionCall_Status__c = '';
                                        }
                                        if(t.Call_Date__c != null){
                                            c.Call_Back_Date__c = t.Call_Date__c.Date();
                                        }
                                        else{
                                            c.Call_Back_Date__c = null;
                                        }
                                        if(t.ActivityDate !=null){
                                            c.Last_Call_Date__c = t.ActivityDate;
                                        }
                                        else{
                                            c.Last_Call_Date__c = null;
                                        }
                                    }
                                }
                            }
                        }
                        casestoUpdate.add(c);
                    }
                    update casestoUpdate;
                }
            }

            //Update Account Level Roll Ups
            /*  if(operation == 'Insert'){
                List<Account> accounts = [SELECT Id, Account_Month_Call_Count__c, Account_Month_Contacts_Made_Count__c, Total_Call_Attempts__c, Total_Contacts_Made__c, Broken_Promises1__c FROM Account Where Id IN :callIds];
                List<Account> accountsToUpdate = new List<Account>();

                for(Account a:accounts){
                    for(Task t:callWrapUps){
                    if(t.RecordTrypeId == collRT){
                        t.addError('Collection Call Wrap Ups can only be created on Collection Cases');
                    }
                    /*Decimal bp = a.Broken_Promises1__c;
                    Decimal monthCallCount = a.Account_Month_Call_Count__c;
                    Decimal monthContactMade = a.Account_Month_Contacts_Made_Count__c;
                    Decimal totalCallAtt = a.Total_Call_Attempts__c;
                    Decimal totalContactMade = a.Total_Contacts_Made__c;
                    for(Task t:callWrapUps){

                        //Increment the total number of Call Attempts on the Account
                        if(a.Total_Call_Attempts__c != null){
                            a.Total_Call_Attempts__c = a.Total_Call_Attempts__c + 1;
                        }
                        else{
                            a.Total_Call_Attempts__c = 1;
                        }
                        //Increment the total number of Call Attempts this month on the Account
                        if(a.Account_Month_Call_Count__c != null){
                            a.Account_Month_Call_Count__c = a.Account_Month_Call_Count__c + 1;
                        }
                        else{
                            a.Account_Month_Call_Count__c = 1;
                        }
                        //Increment the total number of Broken Promises on the Account
                        if(t.Broken_Promise__c == TRUE){
                            if(a.Broken_Promises1__c != null){
                                a.Broken_Promises1__c = a.Broken_Promises1__c + 1;
                            }
                            else{
                                a.Broken_Promises1__c = 1;
                            }
                        }
                        //Increment the total number of Contacts Made on the Account
                        if(t.Collection_Contact_Outcome__c == 'Contact Made' || t.Collection_Contact_Outcome__c == 'Call Received' || t.Collection_Contact_Outcome__c == 'Customer Visit'){
                            if(a.Total_Contacts_Made__c != null){
                                a.Total_Contacts_Made__c = a.Total_Contacts_Made__c + 1;
                            }
                            else{
                                a.Total_Contacts_Made__c = 1;
                            }
                            if(a.Account_Month_Contacts_Made_Count__c != null){
                                a.Account_Month_Contacts_Made_Count__c = a.Account_Month_Contacts_Made_Count__c + 1;
                            }
                            else{
                                a.Account_Month_Contacts_Made_Count__c = 1;
                            }
                        }
                    }
                    accountsToUpdate.add(a);
                }
            //  update accountsToUpdate;
            }*/
        }
    }
    
     public void updateAccountDetails(List<Task> newTasks){

        if(!newTasks.isEmpty() && newTasks.size()>0){
            List<Id> caseLst = new List<Id>();
            for(Task task:newTasks){
                if(task.WhatId != null)
                {
                    if(task.WhatId.getSObjectType() == Account.sObjectType){
                        task.Account_ID__c = task.WhatId; 
                        
                    }
                    else if (task.WhatId.getSObjectType() == Case.sObjectType){
                        caseLst.add(task.WhatId);
                    }
                }
            }
            
            if(!caseLst.isEmpty() && caseLst.size()>0)
            {
                Map<Id,String> accDtlsMap = new Map<Id, String>();    
                for (Case cs : [select id, AccountId from Case where id in :caseLst and AccountId != null]) {
                    accDtlsMap.put(cs.Id, cs.AccountId);
                }
                for(Task newTsk:newTasks){
                    if(accDtlsMap.containsKey(newTsk.WhatId)){
                        newTsk.Account_ID__c = accDtlsMap.get(newTsk.WhatId);
                        
                    }
                }
            }
        }
        
    }
}