/*<!--
- @author  CAT FI Perficient
- @date    11 MAY 2022
- @group 
-
- @description
- This controller is used for gc_Contract_CVA_Card lwc component.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 11 MAY 2022     CAT FI Perficient(Prajakta Themdeo)          Initial Creation 
-->*/
public with sharing class GC_ContractCVAController extends GC_CA_DomainLayer {
    //static final String assetQueryFields = ' Id, Name, CVA_Status__c, CVA_Hours__c, Preventative_Maintenance__c, Digital_Services__c, EPP_Hours__c, Contract_Number__c';
    static final String YEARS = ' Years';
    static final String HOURS = ' Hours';
    static final String AFTERMARKET = 'Aftermarket';
    static final String ACTIVE = 'ACTIVE';
    
    @AuraEnabled
    public static List<AssetsInfoWrapper> getAssetsForContract(string contractId){
        try{
            string conId = String.escapeSingleQuotes(contractId);
            list<sobject> conRecs = AccessControllUtil.AccessCheck(conId);
            if (conRecs.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
            Id aftermarketRecordTypeId = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get(AFTERMARKET).getRecordTypeId();
            Set<String> assetSerialNo = new Set<String>();
            assetSerialNo = GC_CVA_SharingController.getAssociatedAssets(conRecs[0].Id);
                
            Integer noOfSharedAssets = getAssetsCountForSharedRecords(assetSerialNo,aftermarketRecordTypeId);
            
            Integer noOfAvailableAssets = GC_CVA_SharingController.getAssetsCountForAvailableRecords(assetSerialNo,aftermarketRecordTypeId);
            
            if(noOfSharedAssets != noOfAvailableAssets){
                GC_CVA_SharingController.createAssetShare(assetSerialNo,aftermarketRecordTypeId);
            }
            
            List<AssetsInfoWrapper> assetsForCVA = getAssetsForCVA(assetSerialNo,aftermarketRecordTypeId);
            return assetsForCVA;
            
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAssetsForContract','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static Integer getAssetsCountForSharedRecords(Set<String> serialNo, Id aftermarketRecordTypeId){
        try{
        	Integer assetCount = [SELECT count() FROM Asset__c WHERE SerialNumber__c IN: serialNo AND CVA_Status__c =: ACTIVE AND RecordTypeId =: aftermarketRecordTypeId WITH USER_MODE];
        	return assetCount;
        }
    	catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAssetsCountForSharedRecords','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static List<AssetsInfoWrapper> getAssetsForCVA(Set<String> serialNo, Id aftermarketRecordTypeId){
        try{
            List<Asset__c> finalAssetList = new List<Asset__c>();
            finalAssetList = [SELECT Id, Name, SerialNumber__c, CVA_Status__c, CVA_Description__c, Model__c, Expected_Termination_Date__c, Contract_Number__c, RecordTypeId FROM Asset__c 
                              WHERE SerialNumber__c IN: serialNo AND CVA_Status__c =: ACTIVE AND RecordTypeId =: aftermarketRecordTypeId WITH USER_MODE];
            
            Set<Id> assetIds = new Set<Id>();
            for(Asset__c mAsset: finalAssetList){
                assetIds.add(mAsset.Id);
            }

            Map<Id,List<Preventative_Maintenance__c>> mAssetIdVsPreMaintenanceListMap = new Map<Id,List<Preventative_Maintenance__c>>();
            if(!assetIds.isEmpty()){
                for(Preventative_Maintenance__c uPreventativeMaintenance: [SELECT Id,Hours__c,Interval_Sequence__c,Completed__c,Asset__c FROM Preventative_Maintenance__c  WHERE Asset__c in: assetIds AND Completed__c = 'NO' WITH USER_MODE ORDER BY Interval_Sequence__c]){
                    if(!mAssetIdVsPreMaintenanceListMap.containsKey(uPreventativeMaintenance.Asset__c)){
                        mAssetIdVsPreMaintenanceListMap.put(uPreventativeMaintenance.Asset__c,new List<Preventative_Maintenance__c>());
                    }
                    mAssetIdVsPreMaintenanceListMap.get(uPreventativeMaintenance.Asset__c).add(uPreventativeMaintenance);
                }
            }

            List<AssetsInfoWrapper> finalAssets = new List<AssetsInfoWrapper>();
            if(!finalAssetList.isEmpty()){
                for(Asset__c currentAsset: finalAssetList){
                    AssetsInfoWrapper assetInfoWrapper = new AssetsInfoWrapper();
                    String assetInfo = currentAsset.CVA_Description__c;
                    String label;
                    
                    if(!String.isEmpty(currentAsset.Model__c) & !String.isEmpty(currentAsset.SerialNumber__c)){
                        label = currentAsset.Model__c + ' - ' + currentAsset.SerialNumber__c;
                    }
                    
                    //To remove the first occurence of / when CVA_Years__c is blank
                    if(!String.isEmpty(assetInfo)){
                        String firstLetter = assetInfo.subString(0,1);
                        if(firstLetter == '/'){
                            assetInfo = assetInfo.substring(1);
                        }
                    }   
                    assetInfoWrapper.info = assetInfo;
                    assetInfoWrapper.status = currentAsset.Expected_Termination_Date__c <= Date.today().addDays(60) ? System.Label.GC_CVA_EXPIRING_SOON : currentAsset.CVA_Status__c;
                    assetInfoWrapper.label = label;
                    assetInfoWrapper.Id = currentAsset.id;
                    assetInfoWrapper.isExpiringSoon = currentAsset.Expected_Termination_Date__c <= Date.today().addDays(60);
                    
                    Map<Id,Preventative_Maintenance__c> preventativeMaintenanceMap = mAssetIdVsPreMaintenanceListMap.get(currentAsset.Id) != null ? new Map<Id,Preventative_Maintenance__c>(mAssetIdVsPreMaintenanceListMap.get(currentAsset.Id)) : new Map<Id,Preventative_Maintenance__c>();
                    Decimal intervalSequences;
                    for(Id preventativeMaintenanceId: preventativeMaintenanceMap.keySet()){
                        Preventative_Maintenance__c mPreventativeMaintenance = preventativeMaintenanceMap.get(preventativeMaintenanceId);
                        if(intervalSequences == null){
                            intervalSequences = mPreventativeMaintenance.Interval_Sequence__c;
                        }else{
                            if(mPreventativeMaintenance.Interval_Sequence__c < intervalSequences){
                                intervalSequences = mPreventativeMaintenance.Interval_Sequence__c;
                            }
                        }
                    }
                    assetInfoWrapper.intervalSequences = intervalSequences != null ? intervalSequences : 0;
                    finalAssets.add(assetInfoWrapper);
                }
            }
            System.debug('finalAssets: '+finalAssets);
            finalAssets.sort();
            return finalAssets;

        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getAssetsForCVA','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    public class AssetsInfoWrapper implements Comparable  {
        @AuraEnabled public String Id;
        @AuraEnabled public String status;
        @AuraEnabled public String label;
        @AuraEnabled public String info;
        @AuraEnabled public Decimal intervalSequences;
        @AuraEnabled public Boolean isExpiringSoon;
        //Added logic for CVA user story 13344
        @AuraEnabled public Boolean hasZeroHours{
            get{ 
                if(hasZeroHours == null){  
                    hasZeroHours = this.intervalSequences == 0; 
                } 
                return hasZeroHours; 
            }set; 
        }
        public Integer compareTo(Object objToCompare) {
            return status.compareTo(((AssetsInfoWrapper)objToCompare).status);
        }
    }
}