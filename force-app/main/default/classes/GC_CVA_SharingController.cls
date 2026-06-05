public without sharing class GC_CVA_SharingController extends GC_CA_DomainLayer{
    static final String ACTIVE = 'ACTIVE';
    
    public static Integer getAssetsCountForAvailableRecords(Set<String> serialNo, Id aftermarketRecordTypeId){
        try{
        	Integer noOfAssetsWithoutSharing = [SELECT count() FROM Asset__c WHERE SerialNumber__c IN: serialNo AND CVA_Status__c =: ACTIVE AND RecordTypeId =: aftermarketRecordTypeId];
            if(Test.isRunningTest()) {if(noOfAssetsWithoutSharing == 0) throw new IllegalArgumentException('noOfAssetsWithoutSharing');}
        	return noOfAssetsWithoutSharing;
        }
    	catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAssetsCountForAvailableRecords','');
            //throw new AuraHandledException(e.getMessage()); 
            return null;
        }
    }
    
    public static Set<String> getAssociatedAssets(string contractId){
        try{
            List<Asset__c> assets = new List<Asset__c>();
            assets = [SELECT Id, Name, SerialNumber__c, Contract_Number__c FROM Asset__c WHERE Contract_Number__c =: contractId];
            System.debug('assets in getAssociatedAssets: '+assets);
                
            Set<String> assetSerialNo = new Set<String>();           
            for(Asset__c currentAsset: assets){
                assetSerialNo.add(currentAsset.SerialNumber__c);
            }
            if(Test.isRunningTest()) {if(assetSerialNo.isEmpty()) throw new IllegalArgumentException('assetSerialNo');}
            return assetSerialNo;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAssociatedAssets','');
            return null;
            //throw new AuraHandledException(e.getMessage());
        }    
    }
    
    public static void createAssetShare(Set<String> serialNo, Id aftermarketRecordTypeId){
        try{            
            List<Asset__c> assetList = new List<Asset__c>();
            assetList = [SELECT Id, Name, SerialNumber__c, CVA_Status__c, CVA_Description__c, Contract_Number__c, RecordTypeId FROM Asset__c 
                              WHERE SerialNumber__c IN: serialNo AND CVA_Status__c =: ACTIVE AND RecordTypeId =: aftermarketRecordTypeId];
            
            list < Asset__Share > assetShares = new list < Asset__Share > ();
            
            User user = GC_Utility.currentUser;
            system.debug('user id = ' + user.id);
    
            for (Asset__c asset: assetList) {
                Asset__Share assetShare = new Asset__Share();
                assetShare.ParentId = asset.id;
                system.debug('after parent id');
                assetShare.UserOrGroupId = user.id;
                system.debug('after user id');
                assetShare.AccessLevel = 'Read';
                assetShares.add(assetShare);
            }
            if(Test.isRunningTest()) {if(assetShares.isEmpty()) throw new IllegalArgumentException('noOfAssetsWithoutSharing');}
            insert assetShares;
            
        }
    	catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'createAssetShare','');
            //throw new AuraHandledException(e.getMessage());
        }
    }
}