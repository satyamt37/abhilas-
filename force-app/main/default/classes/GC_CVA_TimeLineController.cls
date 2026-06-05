public with sharing class GC_CVA_TimeLineController {
    
    @AuraEnabled(cacheable=true)
	public static AssetWrapper getAsset(Id recordId){
        try{
            AssetWrapper wrap = new assetWrapper();
            Decimal overdueSequence = 0;
            Decimal nextInterval = 0;
            List<Asset__c> assetlist = 
                [SELECT Id,
                    Name,
                    Effective_Date__c,
                    PL_Machine_Status_TimeStamp__c,
                    Expected_Termination_Date__c,
                    Current_Hours__c,
                        (SELECT id,
                        Interval_Sequence__c,
                        Completed__c 
                        FROM Preventative_Maintenances__r 
                        WHERE Completed__c != 'YES'
                        ORDER BY Interval_Sequence__c ASC
                        ) 
                FROM Asset__c 
                WHERE Id =: recordId 
                WITH USER_MODE];

                if (assetlist.size() > 0) {
                    Asset__c a = assetlist.get(0);
                    if (a.Preventative_Maintenances__r.size() > 0) {
                        for( Preventative_Maintenance__c pm : a.Preventative_Maintenances__r){
                            if(pm.Interval_Sequence__c < a.Current_Hours__c){
                                overdueSequence = pm.Interval_Sequence__c;
                            } else if(pm.Interval_Sequence__c >= a.Current_Hours__c){
                                nextInterval = pm.Interval_Sequence__c;
                                break;
                            }
                        } 
                    }
                    wrap.effectiveDate = a.Effective_Date__c;
                    wrap.machineStatusTimeStamp = a.PL_Machine_Status_TimeStamp__c;
                    wrap.expectedTerminationDate = a.Expected_Termination_Date__c;
                    wrap.currentHours = a.Current_Hours__c;
                    wrap.overdueSequence = overdueSequence != null ? overdueSequence : 0;
                    wrap.nextInterval = nextInterval != null ? nextInterval : 0;
                }
                return wrap;   
        } catch(Exception e){
            System.debug('Error in CVA TimeLine Controller --> ' + e.getMessage());
            return null;
        }
    }

    public class AssetWrapper{
        @AuraEnabled public DateTime effectiveDate;
        @AuraEnabled public DateTime machineStatusTimeStamp;
        @AuraEnabled public DateTime expectedTerminationDate;
        @AuraEnabled public Decimal currentHours;
        @AuraEnabled public Decimal nextInterval;
        @AuraEnabled public Decimal overdueSequence;
    }
   
}