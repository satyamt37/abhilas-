public class oppTriggerHelper {
    
    public static void updateOCAStatus(List<Id> opps) {
        //grab list of all credit apps where the associated oppty changed status in CapitalStream
        List<Online_Credit_Application__c> OCAforUpdate = [select Id, Status__c, Opportunity__c from Online_Credit_Application__c where Opportunity__c in :opps];
        Map<Id, Opportunity> oppsWithTransStatus = new Map<ID, Opportunity>([select Id, Transaction_Decision_Type__c, Transaction_Status__c from Opportunity where Id in :opps]);
        
        for(Online_Credit_Application__c oca : OCAforUpdate) {
            //grab the updated oppty where the CapitalStream status changed
            Opportunity updatedOpp = oppsWithTransStatus.get(oca.Opportunity__c);
            if(updatedOpp != null && String.isNotBlank(updatedOpp.Transaction_Decision_Type__c)){
                if(updatedOpp.Transaction_Decision_Type__c.equalsIgnoreCase('Approved as Submitted'))
                    oca.Status__c = 'Approved';
                else if(updatedOpp.Transaction_Decision_Type__c.equalsIgnoreCase('Approved with Conditions'))
                    oca.Status__c = 'Approved with Conditions';
                else if(updatedOpp.Transaction_Decision_Type__c.equalsIgnoreCase('Declined'))
                    oca.Status__c = 'Declined';
            }
        }
        update OCAforUpdate;
    }
    
}