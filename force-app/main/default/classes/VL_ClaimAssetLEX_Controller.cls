public class VL_ClaimAssetLEX_Controller {

    @auraEnabled
    public static void callVLClaimAsset(Id theId){
        
        //call the existing code
        System.debug('Here\'s the Id to call VL_ClaimAsset with: ' + theId);
        VL_ClaimAsset.createVisionHistory(theId);
        
        List<Asset__c> listToUpdate = new List<Asset__c>();
        String vlRecTypeId = vl_utility.getVisionLinkRecordTypeId();
        List<Asset__c> assetList = [SELECT Id, module_type__c, SIM_Number__c, RecordTypeId
                                       FROM Asset__c
                                       WHERE Asset__c.Id =: theId];
        for(Asset__c a: assetList){
            //change the recordtype
            if(a.RecordTypeId != vlRecTypeId){
                a.RecordTypeId = vlRecTypeId;
            }
            
            //set the module 
            if(a.SIM_Number__c != null && a.SIM_Number__c.length() > 2){
                a.Module_Type__c = a.SIM_Number__c.substring(2);
            }
            
            listToUpdate.add(a);
        }
        
        Database.update(listToUpdate);
    }
}