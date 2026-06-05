public with sharing class GC_CVA_StagingGenerationCallout {
    @AuraEnabled
    public static void updateCVAEBSStaging(String serialNumber, Id recordId) {
        List<sobject> stagingRec = AccessControllUtil.AccessCheck(recordId);
        if (stagingRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        
        CVA_Generation_Table__c genRecord = new CVA_Generation_Table__c(); 
        try{
            String prefix = serialNumber.substring(0, 3);
            genRecord = [SELECT Serial_Prefix__c, Gen_1__c, Gen_2__c, Gen_3__c, Gen_4__c FROM CVA_Generation_Table__c WHERE Serial_Prefix__c = :prefix WITH USER_MODE LIMIT 1];
            String generationField = getGenerationField(genRecord, serialNumber);
            CVA_EBS_Staging__c CVAEbsStaging = new CVA_EBS_Staging__c();
            CVAEbsStaging.Id = recordId;
            CVAEbsStaging.Generation__c = generationField;
            Database.Update(CVAEbsStaging, AccessLevel.USER_MODE);
        }catch(Exception e){
            CVA_EBS_Staging__c CVAEbsStaging = new CVA_EBS_Staging__c();
            CVAEbsStaging.Id = recordId;
            CVAEbsStaging.Generation__c = 'Gen 1';
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
            List<Database.SaveResult> updateResult = ssv.doUpdate(
                CVAEbsStaging
            );
        }
        
    }
    
    private static String getGenerationField(CVA_Generation_Table__c genRecord, String serialNumber) {
        List<sobject> genRecords = AccessControllUtil.AccessCheck(genRecord.Id);
        if (genRecords.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        String gen1 = genRecord.Gen_1__c;
        String gen2 = genRecord.Gen_2__c;
        String gen3 = genRecord.Gen_3__c;
        String gen4 = genRecord.Gen_4__c;
        
        String remainingNumber = serialNumber.substring(3);
        Integer genValue = Integer.valueOf(remainingNumber); 
        
        
        
        if (genValue >= getRangeStart(gen1) && genValue < getRangeStart(gen2)) {
            return 'Gen 1';
        } else if (genValue >= getRangeStart(gen2) && genValue < getRangeStart(gen3)) {
            return 'Gen 2';
        } else if (genValue >= getRangeStart(gen3) && genValue < getRangeStart(gen4)) {
            return 'Gen 3';
        } else if (genValue >= getRangeStart(gen4)) {
            return 'Gen 4';
        }  
        return remainingNumber;
    }
    
    private static Integer getRangeStart(String genField) {
        String[] range = genField.split('-');
        return Integer.valueOf(range[0].trim());
    }
    
    
    
}