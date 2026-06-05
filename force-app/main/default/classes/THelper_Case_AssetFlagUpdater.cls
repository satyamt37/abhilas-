// ???: Does almost the same thing as Case_TH_AssetFlagUpdater2,
// but not quite; candidate to be consolidated/refactored later?
public class THelper_Case_AssetFlagUpdater implements TriggerAction.afterUpdate{
    @TestVisible
    private static Q.Filter caseFilter = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.IsClosed).isChanging(),
        Q.schemaField(Schema.Case.Type).isOneOf(new List<String> {
            'Legal Action',
            'Repossession'
        })
    });

    public static void updateObjects(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Asset__c> assets = getAssets(newCases, oldCasesById);
        if (assets.isEmpty()) {
            return;
        }
        System.debug('UPDATE OBJECTS');
        for (Asset__c asset : assets) {
            if (asset.CaseAssets__r.isEmpty()) {
                asset.Repossession__c = false;
                asset.Legal_Flag__c = false;
                continue;
            }

            CaseAssets__c caseAsset = asset.CaseAssets__r[0];
            if (caseAsset.Case__r.Type == 'Legal Action') {
                asset.Legal_Flag__c = true;
                continue;
            }
            
            if (caseAsset.Case__r.Type == 'Repossession') {
                asset.Repossession__c = true;
                continue;
            }
        }

        update assets;
    }

    private static List<Asset__c> getAssets(
        List<Case> newCases,
        Map<ID, Case> oldCasesById
    ) {
        List<Asset__c> emptyAssetList = new List<Asset__c>();

        List<Case> relevantCases = Q.selectFrom(newCases, oldCasesById)
            .matching(caseFilter);
        if (relevantCases.isEmpty()) {
            return emptyAssetList;
        }

        List<CaseAssets__c> caseAssets = [
            SELECT
                Asset__c,
                Case__c,
                Case_Closed__c
            FROM CaseAssets__c
            WHERE Case__c IN :relevantCases
        ];
        if (caseAssets.isEmpty()) {
            return emptyAssetList;
        }

        Set<ID> assetIds = new Set<ID>();
        for (CaseAssets__c caseAsset : caseAssets) {
            assetIds.add(caseAsset.Asset__c);
        }

        return new List<Asset__c>([
            SELECT
                Legal_Flag__c,
                Repossession__c,
                (
                    SELECT
                        Asset__c,
                        Case__c,
                        Case_Closed__c,
                        Case__r.Type
                    FROM CaseAssets__r
                    WHERE Case_Closed__c = false
                )
            FROM Asset__c
            WHERE ID IN :assetIds
        ]);
    }
    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {
        System.debug('UPDATE OBJECTS');

        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          updateObjects((List<Case>)newList,
                oldCasesMap
            );
        }
}