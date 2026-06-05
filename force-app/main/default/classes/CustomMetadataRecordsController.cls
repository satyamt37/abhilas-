/**
* @File Name : CustomMetadataRecordsController.cls
* @Description : This class is to display EBS instance custom metadata on sales&Service Side
* @Author :Dinesh Pasam
* @Last Modified By :
* @Last Modified On : May 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 9, 2025 |   | Initial Version
**/

public virtual class CustomMetadataRecordsController {
    
    @AuraEnabled(cacheable=true)
    public static List<EBS_Instance__mdt> getMetadataRecords() {
        return new CustomMetadataRecordsController().getMetadataRecordsInternal();
    }
    
    // Instance method with try/catch logic, now virtual so test subclasses can override
    public virtual List<EBS_Instance__mdt> getMetadataRecordsInternal() {
        try {
            return doGetMetadataRecords();
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching metadata: ' + e.getMessage());
        }
    }
    
    public virtual List<EBS_Instance__mdt> doGetMetadataRecords() {
        return [SELECT MasterLabel, EBS_Instance__c, DWH_Instance__c FROM EBS_Instance__mdt];
    }
}