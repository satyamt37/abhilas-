trigger FieldUpdate on Contact(after insert, after update,before insert, before update) {
    
    
    
    Set < Id > accIdList = new Set < id > ();
    //Map<Id,Contact> contMap = new Map<Id,Contact>();
    
    for (Contact c: Trigger.new) {
        if (c.accountId != null) {
            accIdList.add(c.accountId);
            //contMap.put(c.id,c);  
        }
    }
    
    
    
    List < contact > conList = [select id, Accountid, Opt_In_Data_Transfer_Consent_CAT_Ent__c, Opt_In_Data_Transfer_Consent_Dealers__c from Contact where accountId IN: accIdList];
    
    if (!accIdList.isempty()) {
        
        List < Account > acList = [select id, Opt_In_Data_Transfer_Consent_Dealers__c, Opt_In_Data_Transfer_Consent_CAT_Ent__c from Account where id IN: accIdList];
        Map < id, Account > acc_update = new map < id, Account > ();
        for (Account a: acList) {
            a.Opt_In_Data_Transfer_Consent_CAT_Ent__c = false;
            a.Opt_In_Data_Transfer_Consent_Dealers__c = false;
            for (Contact c: conList) {
                
                if (a.id.equals(c.Accountid)) {
                    
                    system.debug('Debug1' + c.Opt_In_Data_Transfer_Consent_CAT_Ent__c);
                    if (c.Opt_In_Data_Transfer_Consent_CAT_Ent__c) {
                        system.debug('Debug2' + c.Opt_In_Data_Transfer_Consent_CAT_Ent__c);
                        a.Opt_In_Data_Transfer_Consent_CAT_Ent__c = c.Opt_In_Data_Transfer_Consent_CAT_Ent__c;
                    }
                    system.debug('Debug4' + c.Opt_In_Data_Transfer_Consent_Dealers__c);
                    if (c.Opt_In_Data_Transfer_Consent_Dealers__c) {
                        system.debug('Debug5' + c.Opt_In_Data_Transfer_Consent_Dealers__c);
                        a.Opt_In_Data_Transfer_Consent_Dealers__c = c.Opt_In_Data_Transfer_Consent_Dealers__c;
                    }
                    acc_update.put(a.id, a);
                }
                
            }
        }
        
        if (!acc_update.isEmpty()) {
            update acc_update.values();
        }
        
        
        
        if (PC_UserHandler.executeTrigger()) {
            if (Trigger.isAfter && Trigger.isUpdate) {                
                PC_UserHandler.LastmodifiedValuesToContact(Trigger.newMap, Trigger.oldMap); // ALMxxxx for Preference Center project                 
            }
            //SP ALM 2946
            if (Trigger.isAfter && Trigger.isInsert) { 
                for(contact newCon: trigger.new){
                    //ALM3454 - Keith Baker 5/22
                    //Added PC_Text_Alert_4__c - Past Due Text Alert
                    if((newCon.PC_Text_Alert_1__c || newCon.PC_Text_Alert_4__c) && newCon.MobilePhone != Null){
                        if(!Test.isRunningTest())
                        PC_UserHandler.callOptInAPI(newCon.Id, newCon.MobilePhone);
                    }
                }
            }//SP ALM 2946
        }      
        
        //Added by Asha K as part of 3478
        if (Trigger.isBefore && (Trigger.isInsert)) {// || Trigger.isUpdate)) { 
            PC_UserHandler.updateContactFields(Trigger.new);
        }
    }    
    
}