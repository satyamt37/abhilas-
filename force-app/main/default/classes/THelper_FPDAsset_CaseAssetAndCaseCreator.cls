/*
    @Author Thomas McCoy
    Part of the FPDAsset trigger modernization
    Class runs in two contexts, after insert and after update
    Class checks if drop off dealer inspection cancelled field is true
    if yes it creates a case and caseAsset that are connected. 

    This process doesn't seem to be used currently. 
*/
public with sharing class THelper_FPDAsset_CaseAssetAndCaseCreator implements TriggerAction.AfterInsert, TriggerAction.AfterUpdate{
    public void afterInsert(List<Asset__c> newList) {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_CaseAssetAndCaseCreator -- After Insert');
        createCaseAndCaseAsset(newList, null);
    }

    public void afterUpdate(List<Asset__c> newList, List<Asset__c> oldList) {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_CaseAssetAndCaseCreator -- After Update');
        List<Asset__c> nonRecList = new List<Asset__c>();
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_NonCompliantUpdater Recursion Record ' + a.id);
            } else {
                nonRecList.add(a);
            }
        }
        createCaseAndCaseAsset(nonRecList, oldList);
    }

    public void createCaseAndCaseAsset(List<Asset__c> newList, List<Asset__c> oldList) {
        Map<ID, Asset__c> oldMap = new Map<ID, Asset__c>();
        if(Trigger.isUpdate) oldMap = new Map<ID, Asset__c>(oldList);
        List<Case> caseList = new List<Case>();
        List<CaseAssets__c> caseAssetList = new List<CaseAssets__c>();

        Id rTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();

        for (Asset__c a : newList) {
            // Filter to assets that are either inserted or have a field change to true on DODIC field
            if (a.Drop_off_Dealer_Inspection_Cancelled__c == false) continue;
            if (Trigger.isUpdate) {
                if (a.Drop_off_Dealer_Inspection_Cancelled__c == true 
                    && oldMap.get(a.id).Drop_off_Dealer_Inspection_Cancelled__c == true) {
                    continue;
                }
            }
             System.debug('Record Tye Id:'+ rTypeId);
            Case c = new Case();
            c.AccountId = a.Account__c;
            c.RecordTypeId = rTypeId;
            c.Type = 'Inventory';
            c.Sub_Type__c = 'Full Term Contract';
            c.Sub_Type_1__c = 'Non-Compliant';
            c.CurrencyIsoCode = 'USD';
            caseList.add(c);
            
            CaseAssets__c caseAsset = new CaseAssets__c();
            caseAsset.Asset__c = a.id;          
            caseAssetList.add(caseAsset);
        }
        insert as user caseList;

        // Need the caseAssets to be tied to case; ids don't exist until after and insert. 
        Integer i = 0;
        for (Case c : caseList) {
            caseAssetList[i].Case__c = c.id;
            i++;
        }
        insert as user caseAssetList;   
    }
}