/*
    @Author Thomas McCoy

    Part of the FPDAsset trigger process
    Runs in context of beforeUpdate
    Uses PL_Utility & PL_AssetHandler classes

    Class checks recordType and convert_to_managed boolean field 
    to determine which assets to either "start" or "expire".
    After looping through each asset assuming an asset meets the reqirements
    a job is run for either list to "start" or "expire", utilizing
    the PL_AssetHandler class.  

    Class was re-made from a code previously in another class/trigger 
    for the FPDAsset trigger modernization. 
*/

public with sharing class THelper_FPDAsset_PLOperator implements TriggerAction.BeforeUpdate {
    public void beforeUpdate(List<Asset__c> newList, List<Asset__c> oldList)
    {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_PLOperator');

        // List for non recursion records to still run for trigger. 
        List<Asset__c> nonRecList = new List<Asset__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_PLOperator Recursion Record ' + a.id);
            } else {
                nonRecList.add(a);
            }
        }

        if(nonRecList.isEmpty()) return;
        
        String managedRecType = PL_Utility.getManagedRecordTypeId();
        String unManagedRecType = PL_Utility.getUnManagedRecordTypeId();
        Map<ID, Asset__c> oldMap = new Map<ID, Asset__c>(oldList);
        List<Asset__c> startAsstList = new List<Asset__c>();
        List<Asset__c> expireAsstList = new List<Asset__c>();
        Asset__c oldAsst = new Asset__c();

        /*  List<PL_MMT_Setting__mdt> settings = [
            SELECT DisableConvertToManagedTrigger__c, DisableExpireAssetTrigger__c 
            FROM PL_MMT_Setting__mdt 
            WHERE DeveloperName='Default_MMT_Setting'
            WITH User_mode
            LIMIT 1
        ]; */

        PL_MMT_Setting__mdt setting = PL_MMT_Setting__mdt.getInstance('Default_MMT_Setting');

        for(Asset__c asst : nonRecList){
            oldAsst = oldMap.get(asst.Id);
            system.debug('NewAssetCtM: ' + asst.Convert_to_Managed__c + ' -- OldAssetCTM: ' + oldAsst.Convert_to_Managed__c);
            system.debug('NewAssetDD: ' + asst.Disposition_Date__c + ' -- OldAssetDD: ' + oldAsst.Disposition_Date__c);
            if(asst.RecordTypeId != managedRecType && asst.RecordTypeId != unManagedRecType){
                if(asst.Convert_to_Managed__c == true && (asst.Convert_to_Managed__c != oldAsst.Convert_to_Managed__c)){
                    // we only care to check against the old asset when we're otherwise going to work on this asset
                    // catch the update where the 'convert' checkbox changed. Otherwise, we would try all the time
                    startAsstList.add(asst);
                }  
            } else {
                if(asst.Disposition_Date__c != null && (asst.Disposition_Date__c != oldAsst.Disposition_Date__c)){
                    // catch the update where the disposition date changed. Otherwise, we would try all the time
                    // release the asset, how to separate from start financing..?
                    expireAsstList.add(asst);
                }
            }
        }

        if(!setting.DisableConvertToManagedTrigger__c && !startAsstList.isEmpty() ){
            PL_AssetHandler pla1 = new PL_AssetHandler(startAsstList);
            pla1.operationMode = 'startFinancing';
            Id jobId = System.enqueueJob(pla1);
            System.debug('Calling PL_AssetHandler with jobId: ' + jobId);
        }

        if(!setting.DisableExpireAssetTrigger__c && !expireAsstList.isEmpty() ){
            PL_AssetHandler pla2 = new PL_AssetHandler(expireAsstList);
            pla2.operationMode = 'expireAsset';
            Id jobId = System.enqueueJob(pla2); 
            System.debug('Calling PL_AssetHandler with jobId: ' + jobId);
        }
    }
}