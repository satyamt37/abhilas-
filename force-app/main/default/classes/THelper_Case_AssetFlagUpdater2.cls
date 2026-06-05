public class THelper_Case_AssetFlagUpdater2 implements TriggerAction.afterUpdate{
    @TestVisible
    private static Q.Filter notCreditToCashType = QFilters.except(
        Q.schemaField(Schema.Case.Type).isEqualTo('Credit to Cash')
    );

    private static Map<String, Schema.SObjectField> assetFieldsByCaseType =
        new Map<String, Schema.SObjectField> {
            'Legal Action' => Schema.Asset__c.Legal_Flag__c,
            'Repossession' => Schema.Asset__c.Repossession__c
        };

    public static void updateObjects(List<Case> cases) {
        List<Case> nonCreditToCashCases = Q.selectFrom(cases)
            .matching(notCreditToCashType);
        if (nonCreditToCashCases.isEmpty()) {
            return;
        }

        // Get all related assets for the cases we've been given,
        // where the case is closed and has a type we care about
        List<CaseAssets__c> caseAssets = new List<CaseAssets__c>([
            SELECT
                Case__r.Type,
                Asset__r.ID,
                Asset__r.Legal_Flag__c,
                Asset__r.Repossession__c
            FROM CaseAssets__c
            WHERE Case__r.ID IN :nonCreditToCashCases
            AND Case__r.IsClosed != true
            AND Case__r.Type IN :assetFieldsByCaseType.keySet()
        ]);

        if (caseAssets.isEmpty()) {
            return;
        }

        // For each asset we found, set the appropriate field to false
        // and add it to the list of asset records to update
        List<Asset__c> assetsToUpdate = new List<Asset__c>();
        for (CaseAssets__c caseAsset : caseAssets) {
            // NOTE: We only queried for cases with types we care about, so
            // this variable should never be null
            Schema.SObjectField assetField = assetFieldsByCaseType.get(caseAsset.Case__r.Type);

            caseAsset.Asset__r.put(assetField, false);
            assetsToUpdate.add(caseAsset.Asset__r);
        }

        update assetsToUpdate;
    }
    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          updateObjects((List<Case>)newList);
        }
}