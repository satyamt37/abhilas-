public class SubordinationTriggerHandler {
    public void populateAccount(List<Subordination__c> subs){
        if (subs.size()>0){
            list<Id> caseIds = new List<Id>();
            list<Case> cases = new list<case>();       
			Map<Id,Id> IdMap = new Map<Id,Id>();
            for(Subordination__c sub:subs){
                if(sub.Case__c== null){
                    sub.addError('Subordination must be related to a Case');
                }
                else if (sub.Case__c != null){
                    caseIds.add(sub.Case__c);
                }
            }
            if (!caseIds.isEmpty() || caseIds.size()>0){
                cases = [select id, AccountId from Case where id IN: caseIds];
                for (Case c: cases){
                    if (c.AccountId != null){
                        IdMap.put(c.Id, c.AccountId);
                    }
                }
                for(Subordination__c sub:subs){
                    if(IdMap.get(sub.Case__c)!=null){
                        sub.Account__c = IdMap.get(sub.Case__c);
                    }
                }
            }
        }
    }
}