/*
    @Author Thomas McCoy
    Part of the FPDAsset trigger modernization
    Creates VL Histories on assets before each update on the asset.
*/
public with sharing class THelper_FPDAsset_VLHistoryUpdater implements TriggerAction.beforeUpdate{
    public void beforeUpdate(List<Asset__c> newList, List<Asset__c> oldList) {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_VLHistoryUpdater');

        // List for non recursion records to still run for trigger. 
        List<Asset__c> nonRecList = new List<Asset__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_VLHistoryUpdater Recursion Record ' + a.id);
            } else {
                nonRecList.add(a);
            }
        }

        Map<ID, Asset__c> oldMap = new Map<ID, Asset__c>(oldList);

        for (Asset__c asst : nonRecList) {
            Asset__c oldAsset = oldMap.get(asst.ID);
            if (asst.source__c != 'CN_CCFL_OU') continue; // Only want China machines

            list<Visionlink_History__c> vlHistoryList = new list<Visionlink_History__c>();
            
            //If user has marked the machine to be excepted from disabling, write this to history       
            if (asst.Exception_from_Disable__c == true
                && asst.Exception_from_Disable__c != oldAsset.Exception_from_Disable__c) {
                system.debug('Inserting history entry for Disable/Derate Exception');
                Visionlink_History__c history = new Visionlink_History__c();
                history.Asset_ID__c = asst.id;
                history.Command_Type__c = 'Exception';
                history.Command_Value__c = asst.Disable_Derate_Exception_Reason__c;
                history.User__c = Userinfo.getFirstName() + ' ' + Userinfo.getLastName();
                history.Date__c = datetime.now();
                vlHistoryList.add(history);
            }
            
            //If user has marked the machine not to be excepted from disabling, write this to history       
            if (asst.Exception_from_Disable__c == false
                && asst.Exception_from_Disable__c != oldAsset.Exception_from_Disable__c) {
                system.debug('Inserting history entry for Cancel Disable/Derate Exception');
                Visionlink_History__c history = new Visionlink_History__c();
                history.Asset_ID__c = asst.id;
                history.Command_Type__c = 'Exception';
                history.Command_Value__c = 'Cleared';
                history.User__c = Userinfo.getFirstName() + ' ' + Userinfo.getLastName();
                history.Date__c = datetime.now();
                
                //Override user with SYSTEM if this was done by the scheduler           
                if (Userinfo.getProfileId() == '00eA0000000WhE0IAK') {
                    history.User__c = 'System';
                }
                vlHistoryList.add(history);
            }
            if(!vlHistoryList.isEmpty()){
                insert as user vlHistoryList;
            }
        }
    }
}