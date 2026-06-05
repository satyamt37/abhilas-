public with sharing class PublicNoteControler {
    
    public Public_Note__c note { get; set; }
    
    public static boolean isPNCreatedForEvent = false;
    
    public Boolean isShowPage
    {
        get;
        private set;
    }
    
    public PublicNoteControler(){}
    
    public static void setIsPNCreatedForEvent(){
        isPNCreatedForEvent = true;
    }
    
    public void loadData()
    {
        this.isShowPage = true;
        if(note.CaseContract__c != null && note.Account__c == null)
        {
            try{
                CaseContract__c cc = [select id, Case__c,Account__c,Contract__c from CaseContract__c where id=:note.CaseContract__c and Account__c != null WITH USER_MODE LIMIT 1].get(0);
                note.Account__c = cc.Account__c;
                note.Case__c = cc.Case__c;
                note.Contract__c = cc.Contract__c;
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
        
        if(note.Contract__c != null && note.Account__c == null)
        {
            try{
                Contract_c__c c = [select id, Account__c from Contract_c__c where id=:note.Contract__c  and Account__c != null WITH USER_MODE LIMIT 1].get(0);
                note.Account__c = c.Account__c;
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
        
        if(note.FPD_Asset__c != null && note.Account__c == null)
        {
            try{
                Asset__c asset = [select id, Account__c  from Asset__c where id=:note.FPD_Asset__c  and Account__c != null WITH USER_MODE LIMIT 1].get(0);
                if(asset != null)
                    note.Account__c = asset.Account__c;
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
        
        if(note.case__c != null && note.Account__c == null)
        {
            try{
                Case  cs = [select id,AccountId from Case where id =:note.case__c and AccountId != null WITH USER_MODE LIMIT 1].get(0);
                if(cs!= null)
                    note.Account__c = cs.AccountID;
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
        
        if(note.Opportunity__c != null && note.Account__c == null)
        {
            try{
                Opportunity  op = [select id,AccountId from Opportunity where id =:note.Opportunity__c and AccountId != null WITH USER_MODE LIMIT 1].get(0);
                if(op!= null)
                    note.Account__c = op.AccountID;
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
        
        if(note.Customer_Survey__c != null && note.Account__c == null)
        {
            try{
                VOC__c  cs = [select id,Account__c from VOC__c where id =:note.Customer_Survey__c and Account__c != null WITH USER_MODE LIMIT 1].get(0);
                if(cs!= null)
                    note.Account__c = cs.Account__c;
                note.Note_Type__c = 'Customer Survey';
            }catch(Exception e){
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Customer / Account is required to create a Public Note'));
                this.isShowPage = false;
            }
        }
    }
    
    public PublicNoteControler(ApexPages.StandardController stdController) {
        this.isShowPage = true;
        this.note = (Public_Note__c)stdController.getRecord();
        
    }
    public PageReference save() {
        System.debug('note:'+note);
        insert as user note;
        return (new ApexPages.StandardController(note)).view();
    }
    
    
    public void insertPublicNoteForSchedulePayment(CaseContract__c ccon,String caseid,String accId,String conNameStr,boolean isAllContracts){
        
        List<Public_Note__c> pnotes = new List<Public_Note__c>();
        List<String> caseLst = new List<String>();
        Public_Note__c newpnote;
        String comments='';
        
        //if(ccon.Payment_Date__c != null)
        //    comments = comments + '<b>'+System.Label.SP_Payment_Date+':</b>'+formatDate(ccon.Payment_Date__c.addDays(3))+ '<br/>';
        if(ccon.Payment_Date__c != null)
            comments = comments + '<b>'+System.Label.SP_Customer_Requested_Payment_Date+':</b>'+formatDate(ccon.Payment_Date__c)+ '<br/>';      
        if(ccon.Payment_Amount__c != null)
            comments = comments + '<b>'+System.Label.SP_Payment_Amount+':</b>'+ ccon.Payment_Amount__c + '<br/>';   
        if(ccon.SP_Payment_Type__c != null)
            comments = comments + '<b>'+System.Label.SP_Payment_Type+':</b>' + ccon.SP_Payment_Type__c + '<br/>';
        if(ccon.Check_Conf__c != null)
            comments = comments + '<b>'+System.Label.SP_Cheque_Conf+':</b>' + ccon.Check_Conf__c + '<br/>';
        if(ccon.Reason_for_Non_Payment__c != null)
            comments = comments + '<b>'+System.Label.SP_Reason_for_Non_Payment+':</b>' + ccon.Reason_for_Non_Payment__c + '<br/>';
        
        if(comments !=''){
            newpnote = new Public_Note__c();
            if(isAllContracts){
                newpnote.Comments__c = comments + '<br/>' + System.Label.Contract_Numbers_Updated +':'+ System.Label.TP_All_Contracts;
                newpnote.Subject__c=System.Label.Schedule_Payment_For_All_Contracts;
            }
            else{
                newpnote.Comments__c = comments + '<br/>' + System.Label.Contract_Numbers_Updated +':'+ conNameStr;
                newpnote.Subject__c=System.Label.Schedule_Payment;  
            }
            newpnote.case__c = caseid;
            newpnote.Note_Type__c=FPD_CommonConstants.PB_NOTE_TYPE_PAYMENT_INFORMATION;
            
            newpnote.Account__c = accId;
            
            if(Schema.sObjectType.Public_Note__c.isCreateable()) insert newpnote;
        }
    }  
    
    public void insertPublicNoteForPromiseToPay(CaseContract__c ccon,String caseid,String accId,String conNameStr,boolean isAllContracts){
        
        List<Public_Note__c> pnotes = new List<Public_Note__c>();
        List<String> caseLst = new List<String>();
        Public_Note__c newpnote;
        String comments='';
        
        if(ccon.Promise_to_Pay_Date__c != null)
            comments = '<b>'+System.Label.PP_Promise_to_Pay_Date +':</b>'+ formatDate1(ccon.Promise_to_Pay_Date__c) + '<br/>';
        if(ccon.Reason_for_Non_Payment__c != null)
            comments = comments + '<b>'+System.Label.PP_Reason_for_Non_Payment+':</b>'+ ccon.Reason_for_Non_Payment__c + '<br/>';
        if(ccon.Payment_Amount__c != null)
            comments = comments + '<b>'+System.Label.PP_Payment_Amount+':</b>'+ ccon.Payment_Amount__c + '<br/>';   
        if(ccon.PTP_Payment_Type__c != null)
            comments = comments + '<b>'+System.Label.PP_Payment_Type+':</b>' + ccon.PTP_Payment_Type__c + '<br/>';
        if(ccon.Check_Conf__c != null)
            comments = comments + '<b>'+System.Label.PP_Cheque_Conf+':</b>' + ccon.Check_Conf__c + '<br/>';
        
        if(comments !=''){
            newpnote = new Public_Note__c();
            if(isAllContracts){
                newpnote.Comments__c = comments + '<br/>' + System.Label.Contract_Numbers_Updated +':'+ System.Label.TP_All_Contracts;
                newpnote.Subject__c=System.Label.Promise_To_Pay_For_All;
            }
            else{
                newpnote.Comments__c = comments + '<br/>' + System.Label.Contract_Numbers_Updated +':'+ conNameStr;
                newpnote.Subject__c=System.Label.Promise_to_Pay;    
            }
            newpnote.case__c = caseid;
            newpnote.Note_Type__c=FPD_CommonConstants.PB_NOTE_TYPE_PROMISE_TO_PAY;
            
            newpnote.Account__c = accId;
            
            if(Schema.sObjectType.Public_Note__c.isCreateable()) insert newpnote;
        }
    }  
    
    public void addPublicNote(List<Task> newTasks){
        
        if(!newTasks.isEmpty() && newTasks.size()>0){
            Map<Id, RecordType> rtpesMap = new Map<id, RecordType>([SELECT Id,DeveloperName FROM RecordType Where DeveloperName IN (:FPD_RecordTypeConstants.COLLECTIONS_CALL_WRAP_UP,:FPD_RecordTypeConstants.CUSTOMER_SERVICE_CALL_WRAP_UP,:FPD_RecordTypeConstants.STANDARD_TASK_RECORD_TYPE,:FPD_RecordTypeConstants.General_Note)]);
            Id standardRecordType;
            for(Id stdRecId: rtpesMap.keySet()){
                //system.debug('****rtpesMap.get(stdRecId).DeveloperName: '+rtpesMap.get(stdRecId).DeveloperName + '***FPD_RecordTypeConstants.STANDARD_TASK_RECORD_TYPE: '+FPD_RecordTypeConstants.STANDARD_TASK_RECORD_TYPE);
                if(rtpesMap.get(stdRecId).DeveloperName == FPD_RecordTypeConstants.STANDARD_TASK_RECORD_TYPE){
                    standardRecordType = stdRecId;
                }
            }
            
            List<Id> caseLst = new List<Id>();
            List<Task> wrapUpTaskList = new List<Task>();
            List<Public_Note__c> pnotes = new List<Public_Note__c>();
            List<Public_Note__c> validpnotes = new List<Public_Note__c>();
            Public_Note__c note;
            for(Task task:newTasks){
                note = new Public_Note__c();
                //system.debug('****task.RecordTypeId: '+task.RecordTypeId +'****standardRecordType: '+standardRecordType);
                if(task.WhatId != null && task.Description != null && rtpesMap.containsKey(task.RecordTypeId) && (task.status == 'Completed' || task.RecordTypeId == standardRecordType)){  //create PN for standard task irrespective of status
                    if(task.WhatId !=null && task.WhatId.getSObjectType() == Account.sObjectType){
                        note.Account__c = task.WhatId;
                    }
                    else if (task.WhatId !=null && task.WhatId.getSObjectType() == Case.sObjectType){
                        note.Case__c = task.WhatId;
                        caseLst.add(task.WhatId);
                    }
                    note.Comments__c = task.Description;
                    if((rtpesMap.get(task.RecordTypeId)).DeveloperName == FPD_RecordTypeConstants.COLLECTIONS_CALL_WRAP_UP){
                        wrapUpTaskList.add(task);
                        note.Note_Type__c = FPD_CommonConstants.PB_NOTE_TYPE_COLLECTION_CALL;
                    }else if((rtpesMap.get(task.RecordTypeId)).DeveloperName == FPD_RecordTypeConstants.CUSTOMER_SERVICE_CALL_WRAP_UP){
                        note.Comments__c = 'Comment: ' + note.Comments__c;
                        
                        if(task.Primary_Category__c <> null)
                            note.Comments__c = note.Comments__c + '<br/> First: ' + task.Primary_Category__c + ' & ' +  task.Primary_Reason__c ;
                        
                        if(task.Secondary_Category__c <> null)
                            note.Comments__c = note.Comments__c + '<br/> Second: ' + task.Secondary_Category__c + ' & ' +  task.Secondary_Reason__c ;
                        
                        if(task.Tertiary_Category__c <> null)
                            note.Comments__c = note.Comments__c + '<br/> Third: ' + task.Tertiary_Category__c + ' & ' +  task.Tertiary_Reason__c ;
                        
                        note.Note_Type__c = FPD_CommonConstants.PB_NOTE_TYPE_CALL_WRAP_UP_NOTE;
                    }else if((rtpesMap.get(task.RecordTypeId)).DeveloperName == FPD_RecordTypeConstants.STANDARD_TASK_RECORD_TYPE){
                        note.Note_Type__c = FPD_CommonConstants.PB_NOTE_TYPE_TASK_NOTE;
                    }else if((rtpesMap.get(task.RecordTypeId)).DeveloperName == FPD_RecordTypeConstants.GENERAL_NOTE){
                        note.Note_Type__c = FPD_CommonConstants.PB_NOTE_TYPE_GENERAL_NOTE;
                    }
                    note.Subject__c=task.subject;
                    pnotes.add(note);
                }
                
            }
            if(!caseLst.isEmpty() && caseLst.size()>0)
            {
                Map<Id,String> accDtlsMap = new Map<Id, String>();    
                for (Case cs : [select id, AccountId from Case where id in :caseLst and AccountId != null WITH USER_MODE]) {
                    accDtlsMap.put(cs.Id, cs.AccountId);
                }
                for(Public_Note__c notes:pnotes){
                    if(accDtlsMap.containsKey(notes.Case__c)){
                        notes.Account__c = accDtlsMap.get(notes.Case__c);
                        
                    }
                }
            }
            if(!pnotes.isEmpty() && pnotes.size()>0)
            {
                for(Public_Note__c pnote:pnotes){
                    if(pnote.Account__c!=null){
                        validpnotes.add(pnote);
                    }
                }
                
                if(!validpnotes.isEmpty() && validpnotes.size()>0 && Schema.SObjectType.Public_Note__c.isCreateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, validpnotes);
                    insert securityDecision.getRecords();    
                    //insert validpnotes;
                }
            }
        }
        
    }
    
    
    public void addPublicNoteForEvent(List<Event> newEvents, map<id,Event>oldEventsMap,boolean isInsert,boolean isUpdate){
        
        if(!newEvents.isEmpty() && newEvents.size()>0){
            //id standardEvent = UtilityCRMService.getRecordTypeIdByName(Event.SObjectType, 'Standard Event Record Type');
            id standardEvent = UtilityCRMService.getRecordTypeBySobjAndDevName('Event', 'Standard_Event_Record_Type').id;
            
            List<Id> caseLst = new List<Id>();
            List<Event> wrapUpEventList = new List<Event>();
            List<Public_Note__c> pnotes = new List<Public_Note__c>();
            List<Public_Note__c> validpnotes = new List<Public_Note__c>();
            Public_Note__c note;
            for(Event eventObj:newEvents){
                note = new Public_Note__c();
                if(eventObj.WhatId != null && eventObj.Description != null && standardEvent == eventObj.RecordTypeId && (isInsert || (isUpdate && eventObj.Description != oldEventsMap.get(eventObj.id).Description))){
                    if(eventObj.WhatId !=null && eventObj.WhatId.getSObjectType() == Account.sObjectType){
                        note.Account__c = eventObj.WhatId;
                    }
                    else if (eventObj.WhatId !=null && eventObj.WhatId.getSObjectType() == Case.sObjectType){
                        note.Case__c = eventObj.WhatId;
                        caseLst.add(eventObj.WhatId);
                    }
                    note.Comments__c = eventObj.Description;
                    note.Note_Type__c = eventObj.type;
                    note.Subject__c = eventObj.Subject;
                    pnotes.add(note);
                }
                
            }
            if(!caseLst.isEmpty() && caseLst.size()>0)
            {
                Map<Id,String> accDtlsMap = new Map<Id, String>();    
                for (Case cs : [select id, AccountId from Case where id in :caseLst and AccountId != null WITH USER_MODE]) {
                    accDtlsMap.put(cs.Id, cs.AccountId);
                }
                for(Public_Note__c notes:pnotes){
                    if(accDtlsMap.containsKey(notes.Case__c)){
                        notes.Account__c = accDtlsMap.get(notes.Case__c);
                    }
                }
            }
            if(!pnotes.isEmpty() && pnotes.size()>0)
            {
                for(Public_Note__c pnote:pnotes){
                    if(pnote.Account__c!=null){
                        validpnotes.add(pnote);
                    }
                }
                
                if(!validpnotes.isEmpty() && validpnotes.size()>0 && Schema.SObjectType.Public_Note__c.isCreateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, validpnotes);
                    insert securityDecision.getRecords();
                    //insert validpnotes;
                }
                    
            }
        }
    }
    
    
    public void addPublicNotes(String csId,String accId,List<String> conNames){
        System.debug('conNames:'+conNames);
        Public_Note__c newpnote = new Public_Note__c();
        newpnote.Account__c = accId;
        newpnote.Case__c = csId;
        newpnote.Subject__c = 'Scheduled Payment Cleared';
        newpnote.Comments__c= 'Scheduled Payment Cleared for '+ String.join(conNames,',');
        if(Schema.sObjectType.Public_Note__c.isCreateable()) insert newpnote;
    }
    @future
    public Static void addPublicNote(List<Id> newTasksId){
        List<Task> taskList = [SELECT id,WhatId,Subject,Description,RecordTypeId,status,Primary_Category__c,Secondary_Category__c,Tertiary_Category__c,Primary_Reason__c,Secondary_Reason__c,Tertiary_Reason__c
                               FROM Task
                               WHERE Id IN :newTasksId WITH USER_MODE];
        PublicNoteControler cont = new PublicNoteControler();
        cont.addPublicNote(taskList);
        
    }
    
    private String formatDate(DateTime dt){
        if(dt != null)
            return dt.format();
        else
            return null;
    }
    
    private String formatDate1(Date dt){
        if(dt != null)
            return dt.format();
        else
            return null;
    }
    
    
}