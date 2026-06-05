trigger AccountMonthCallNumberTrigger on Account_Call_History__c(after delete, after insert, after update) {

    List<account> accnts = new List<account>();
    List<Contract_c__c> cntrcts = new List<Contract_c__c>();

    if (Trigger.isInsert || Trigger.isUpdate) {
        for(Account_Call_History__c p : trigger.new) {
            Account a = new account(id=p.Account__c);
            a.Last_Note__c = p.Notes__c;
            if (p.Contract__c != null) {
                Contract_c__c c  = new Contract_c__c(id=p.Contract__c);
                c.Last_Note__c = p.Notes__c;
                c.Last_Collection_Call_Created_By__c = p.CreatedById;
                cntrcts.add(c);
            }
            accnts.add(a);
        }
    }
    
    for(account a : accnts) { 
        a.Account_Month_Call_Count__c = [Select count() from Account_Call_History__c where createddate =this_month AND account__c=:a.id];
        a.Account_Month_Contacts_Made_Count__c = [Select count() from Account_Call_History__c where createddate =this_month  AND Collection_Contact_Outcome__c IN ('Contact Made', 'Call Received', 'Customer Visit') AND account__c=:a.id];
    }
    for(Contract_c__c c : cntrcts) { 
        c.Month_Call_Count__c = [Select count() from Account_Call_History__c where createddate =this_month AND Contract__c=:c.id];
        c.Month_Contacts_Made_Count__c = [Select count() from Account_Call_History__c where createddate =this_month AND Collection_Contact_Outcome__c IN ('Contact Made', 'Call Received', 'Customer Visit') AND Contract__c=:c.id];
        c.Number_of_Call_Attempts__c = [Select count() from Account_Call_History__c where Contract__c=:c.id];
        c.Number_of_Contacts_Made__c = [Select count() from Account_Call_History__c where Collection_Contact_Outcome__c IN ('Contact Made', 'Call Received', 'Customer Visit') AND Contract__c=:c.id];
        c.Broken_Promises__c = [Select count() from Account_Call_History__c where Contract__c=:c.id AND Collection_Status__c = 'Broken Promise'];  
        List<AggregateResult> lst = [Select MAX(Call_Date__c) mv from Account_Call_History__c where Contract__c=:c.id];
        for (AggregateResult ar : lst){
           c.Last_Collection_Call_Date__c = Datetime.Valueof(ar.get('mv'));
        }    
        lst = [Select MAX(Call_Date__c) mv from Account_Call_History__c where Contract__c=:c.id AND Collection_Contact_Outcome__c IN ('Contact Made', 'Call Received', 'Customer Visit')];
        for (AggregateResult ar : lst){
           c.Last_Contact_Made_Date__c = Datetime.Valueof(ar.get('mv'));
        }  
    }
    update accnts;
    update cntrcts;

}