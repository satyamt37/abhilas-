/*
    @Author Thomas McCoy
    Part of the FPD Asset trigger modernization
    class sets a field to false if inserted as true
*/
public with sharing class THelper_FPDAsset_UncheckConvertToManaged implements TriggerAction.beforeInsert{
    public void beforeInsert(List<Asset__c> newList) {
        List<Asset__c> aList = new List<Asset__c>();
        // Uncheck field if inserted as true. This is a failsafe incase a outside process fails. 
        for (Asset__c a : newList) {
            if (a.Convert_to_Managed__c == true) { 
                a.Convert_to_Managed__c = false;
            } 
        }
    }
}