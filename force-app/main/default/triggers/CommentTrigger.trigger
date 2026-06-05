trigger CommentTrigger on Comment__c (before insert, before update) {
    List<Contract_c__c> cntrcts = new List<Contract_c__c>();
    for(Comment__c p : trigger.new) {
        if (p.Contract__c != null) {
            cntrcts = [Select Account__c from Contract_c__c where id=:p.Contract__c];
            for (Contract_c__c cts : cntrcts){
                p.Account__c =cts.Account__c;
            }   
        }
    }
}