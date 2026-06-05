public with sharing class SchedulePaymentController
{    
    public List<CaseContract__c> acc {get;set;}
    public CaseContract__c cc {get;set;}  
    public Task task {get;set;}
    public String caseconid {get;set;}  
    public String caseid {get;set;}
    public String accountId {get;set;}
    public List<String> caseconids {get;set;}
    public boolean isAllContracts {get;set;}
    public boolean isApplyAll {get;set;}
    public List<String> contractnamesList;
    public Boolean createCall {get;set;}
    public Boolean conDisplay {get;set;}
    public List<SelectOption> collectionContactOutcome {get;set;}
    
    public SchedulePaymentController()
    {
      cc =new CaseContract__c();
      createCall = false;
      conDisplay = true;
      task =new Task();
      task.Collection_Contact_Outcome__c = 'Contact Made';
      task.Call_Status__c = 'Payment Scheduled';
      task.ActivityDate = System.today();
      
      collectionContactOutcome = new List<SelectOption>();
      collectionContactOutcome.add(new SelectOption('Contact Made','Contact Made'));
      collectionContactOutcome.add(new SelectOption('Call Received','Call Received'));
      collectionContactOutcome.add(new SelectOption('Customer Visit','Customer Visit'));
      
        
        if((ApexPages.CurrentPage().getparameters().get('Display') != null) && (ApexPages.CurrentPage().getparameters().get('Display') == 'console')){
          conDisplay = false;
        }
        
        if(ApexPages.CurrentPage().getparameters().get('CaseId') != null){
          caseid = ApexPages.CurrentPage().getparameters().get('CaseId');
        }
        
        if(ApexPages.CurrentPage().getparameters().get('AccId') != null){
          accountId = ApexPages.CurrentPage().getparameters().get('AccId');
        }
    
        if(ApexPages.CurrentPage().getparameters().get('casecon') == null || ApexPages.CurrentPage().getparameters().get('casecon') == '')
        {
            isAllContracts = true;
        }
        else
        {
            caseconid = ApexPages.CurrentPage().getparameters().get('casecon');
            caseconids = caseconid.split(',');
            isAllContracts = false;
        }
        
        if(isAllContracts)
        {
          acc = [SELECT ID, Name, Contract__r.Id,Contract__r.Scheduled_Payment_Date__c,Contract__r.Reportable_Collection_Status__c, Case_Closed__c, Check_Conf__c, Payment_Date__c,Promise_to_Pay_Date__c,SP_Payment_Type__c,Payment_Amount__c,Contract__c, Contract__r.Name,Collection_Notes__c  FROM CaseContract__c WHERE Case__c =:caseid];
          caseconids = new List<String>();
          for(CaseContract__c cc: acc){
            caseconids.add(cc.Id);}
        }
        else
        {
          acc = [SELECT ID, Name,Contract__r.Id, Contract__r.Scheduled_Payment_Date__c,Contract__r.Reportable_Collection_Status__c,Case_Closed__c, Check_Conf__c, Payment_Date__c,Promise_to_Pay_Date__c,SP_Payment_Type__c,Payment_Amount__c,Contract__c, Contract__r.Name,Collection_Notes__c  FROM CaseContract__c WHERE id IN :caseconids];
        }
    
    }
    public Pagereference Submit(){
        try{
            System.debug('task.Call_Status__c:'+task.Call_Status__c);
            if(createCall != false){
                task.OwnerID  = UserInfo.getUserId();
                task.WhatId = caseid;
                task.priority= 'Normal';
                task.status = 'Completed';
                task.RecordTypeId  = [select id from Recordtype where developerName='Collections_Call_Wrap_Up' LIMIT 1].get(0).Id;
                    if(task.ActivityDate == null){
                        task.ActivityDate = System.today();
                    }
                insert task;
                system.debug('******task inserted: '+task.Id);
            }
            update acc;
            
            map<id, CaseContract__c> ccmap = new map<id, CaseContract__c>();
            for(CaseContract__c cc :acc)
            {   
                if(cc.Case_Closed__c == TRUE){
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Cannot Record Payments from a Closed Case'));
                    return null;
                }
                System.debug('id1:'+cc.Contract__r.Id);
                ccmap.put(cc.Contract__r.Id,cc);
            }
            List<Contract_c__c> ContractsToUpdate = [SELECT Id,Name,Customer_Requested_Payment_Date__c,Scheduled_Payment_Date__c,Reportable_Collection_Status__c from Contract_c__c where Active_Assets__c >0 AND Reportable_Collection_Status__c != :FPD_CommonConstants.CURRENT_STS AND Id IN :ccmap.keySet()];
            contractnamesList = new List<String>();     
            for(Contract_c__c c:ContractsToUpdate)
            {
                c.CC_Payment_Date__c = ccmap.get(c.Id).Payment_Date__c.addDays(3);
                //for new collections impl
                c.Customer_Requested_Payment_Date__c = ccmap.get(c.Id).Payment_Date__c;
                c.Scheduled_Payment_Date__c = ccmap.get(c.Id).Payment_Date__c.addDays(3);
                c.Reportable_Collection_Status__c = FPD_CommonConstants.PAYMENT_SCHEDULE_STS;
                //c.Reason_for_Non_Payment__c = ccmap.get(c.Id).Reason_for_Non_Payment__c;
                contractnamesList.add(c.Name);
            }
            update ContractsToUpdate;
            
            
            PublicNoteControler pbcontroller = new PublicNoteControler(); 
            pbcontroller.insertPublicNoteForSchedulePayment(cc,caseid,accountId,String.join(contractnamesList,','),isAllContracts);
            
        }catch(Exception e){
            
        }
            PageReference newPage = new PageReference('/' + caseid);
            return newPage.setRedirect(true);   
    }
    
    public Pagereference Cancel(){
        PageReference newPage = new PageReference('/' + caseid);
       return newPage.setRedirect(true);
    }
    
    public Pagereference ApplyAll(){
          isApplyAll = true;
        if(cc.Payment_Date__c == null){
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,'Please select Payment Date'));
            isApplyAll = false;
            return null;
        }
        if(cc.Payment_Amount__c != null && cc.SP_Payment_Type__c == null){
               cc.SP_Payment_Type__c.addError(System.Label.Payment_Type_Option_Check);
               ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,System.Label.Payment_Type_Option_Check));
               isApplyAll = false;
               return null;
        }
        
        if(cc.Payment_Date__c > System.today().addDays(30)){
               cc.Payment_Date__c.addError(System.Label.Payment_Date_Limit);
               ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error,System.Label.Payment_Date_Limit));
               isApplyAll = false;
               return null;
        }  
            
        
          for(CaseContract__c c:acc){
            c.Payment_Date__c = cc.Payment_Date__c;
            c.Contract__r.Customer_Requested_Payment_Date__c = cc.Payment_Date__c;
            c.Contract__r.Scheduled_Payment_Date__c = cc.Payment_Date__c.addDays(3);
            c.SP_Payment_Type__c = cc.SP_Payment_Type__c;
            c.Check_Conf__c = cc.Check_Conf__c;
            c.Contract__r.Reportable_Collection_Status__c = FPD_CommonConstants.PAYMENT_SCHEDULE_STS;
            //c.Reason_for_Non_Payment__c  = cc.Reason_for_Non_Payment__c;
            c.Collection_Notes__c = task.Description;
        }
        return null;
    }
    
}