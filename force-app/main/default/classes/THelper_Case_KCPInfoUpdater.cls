public class THelper_Case_KCPInfoUpdater implements TriggerAction.AfterInsert {
/*****************************************************************************************************
 *  Name: THelper_Case_KCPInfoUpdater
 *  Description: Created to update KCP information on 'Contract Modification' or 'Unapplied Suspense Item' Cases only. 
 *  Created By: Dipeeka Tangde 12/07/2024 
 *******************************************************************************************************/
    public void AfterInsert(List<SObject> newList)
    {
      	handleAfterInsert((List<Case>) newList);
	}
	public static void handleAfterInsert(List<Case> newCases) {
        List<Case> casesToUpdate = new List<Case>();
        
        for (Case c : newCases) {
            Case caseToUpdate = new Case(Id = c.Id);
            if ((c.Type == 'Contract Modification' && c.Origin =='Portal') || (c.Type == 'Unapplied Suspense Item' && c.Origin =='Portal')) {
                caseToUpdate.FPD_Division__c = 'NA';
            	caseToUpdate.FPD_Department__c = 'Contract Modification';
            	caseToUpdate.FPD_Office__c = 'NABC';
                casesToUpdate.add(caseToUpdate);
            } 
        }
        // Update Contract Modification cases
        if (!casesToUpdate.isEmpty()) {
            update casesToUpdate;
        }
    }
}