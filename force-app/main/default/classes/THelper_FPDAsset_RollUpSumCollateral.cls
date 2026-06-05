public with sharing class THelper_FPDAsset_RollUpSumCollateral implements TriggerAction.AfterUpdate, TriggerAction.AfterDelete  {
    private static List<Asset__c> aList = new List<Asset__c>(); 
    
    public void afterUpdate(List<Asset__c> newList, List<Asset__c> oldList) {
        System.debug('FPDAsset Trigger Modernization -- THelper_FPDAsset_RollUpSumCollateral');
        filterList(newList, new Map<Id, Asset__c>(oldList));
        if(aList.isEmpty()) return;
        rollUpTrigger(aList);
    }
    
    public void afterDelete(List<Asset__c> oldList) {
        System.debug('FPDAsset Trigger Modernization -- THelper_FPDAsset_RollUpSumCollateral');
        rollUpTrigger(oldList);
    }
    
    private void filterList(List<Asset__c> newList, Map<Id, Asset__c> oldMap) {
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_RollUpCollateralUpdater Recursion Record ' + a.id);
            } else if (a.Collateral_Value__c != oldMap.get(a.id).Collateral_Value__c) {
                aList.add(a);
            }
        }
    }

    private void rollUpTrigger(List<Asset__c> aList) {
        List<Id> cIds = new List<Id>();
        for (Asset__c a : aList) cIds.add(a.Contract_Number__c);

        List<Contract_c__c> cList = new List<Contract_c__c>();
        // aggregate asset collateral values and group by contract id 
        List<AggregateResult> contractTotalCollateral = new List<AggregateResult>([
            SELECT Contract_Number__c, SUM(Collateral_Value__c) TotalCollateral
            FROM Asset__c 
            WHERE Contract_Number__c IN : cIds
            GROUP BY Contract_Number__c
        ]);

        Map<Id, Decimal> totCollateralMap = new Map<Id, Decimal>();
        // map aggregate result
        for (AggregateResult ar : contractTotalCollateral) {
            totCollateralMap.put((Id)ar.get('Id'), (Decimal)ar.get('TotalCollateral'));
        }

        // get the list of contracts that is tied to our asset list. 
        cList = [
            SELECT id, Total_Collateral__c 
            FROM Contract_c__c 
            WHERE id IN : totCollateralMap.keyset()
        ];

        for (Contract_c__c c : cList) {
            c.Total_Collateral__c = totCollateralMap.get(c.id);
        }

        update as user cList;
    }
}