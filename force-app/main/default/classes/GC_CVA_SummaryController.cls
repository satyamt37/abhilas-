public with sharing class GC_CVA_SummaryController {

    @AuraEnabled(cacheable=true)
	public static List<assetWrapper> getAsset(String recordId){
		try {
            List<assetWrapper> wraplist = new List<assetWrapper>();
            List<Asset__c> assestlist = [SELECT Id, Name, Effective_Date__c, CVA_Years__c, CVA_Hours__c, CVA_Status__c, Account__c, Account__r.Name, Preventative_Maintenance__c, Model__c, SerialNumber__c, Digital_Services__c, PL_Machine_Status_TimeStamp__c, Current_Hours__c, (SELECT id, Interval_Sequence__c, Completed__c from Preventative_Maintenances__r order by Interval_Sequence__c asc) FROM Asset__c WHERE Id =: recordId WITH USER_MODE];
            for(Asset__c a: assestlist) {
                assetWrapper wrap = new assetWrapper();
                wrap.lastProductLinkConnection = a.PL_Machine_Status_TimeStamp__c;
                wrap.currentHours = a.Current_Hours__c;
                wrap.effectiveDate = a.Effective_Date__c;
                wrap.digitalServices = a.Digital_Services__c;
                wrap.term = a.CVA_Years__c + 'm/' + a.CVA_Hours__c +'h';
                wrap.preventativeMaintenance = a.Preventative_Maintenance__c;
                wrap.model = a.Model__c;
                wrap.serial = a.SerialNumber__c;
                wrap.status = a.CVA_Status__c;
                wrap.accountName = a.Account__r.Name;

                list<PMWrapper> futurePmList=new list<PMWrapper>();
                list<PMWrapper> pastPmList=new list<PMWrapper>();
                for (Preventative_Maintenance__c pm: a.Preventative_Maintenances__r){
                    PMWrapper p = new PMWrapper(integer.valueof(pm.Interval_Sequence__c));
                    if (pm.Completed__c == 'YES'){
                        pastPmList.add(p);
                    }else{
						futurePmList.add(p);
                    }
                }
				wrap.pastPmList=pastPmList;
				wrap.futurePmList=futurePmList;
                if(wrap.futurePmList.size()>0){
                    wrap.nextInterval = string.valueof(wrap.futurePmList[0].intervalSequence);
                }
                else if (wrap.pastPmList.size()!=0 || wrap.futurePmList.size()!= 0){
                    wrap.nextInterval = System.Label.GC_CVA_PM_Completed;
                }
                wraplist.add(wrap);
            }
            return wraplist;
        } catch(Exception e){
            System.debug('Error-->'+e.getMessage());
            return null;
        }
	}

    public class assetWrapper{
        @AuraEnabled public DateTime lastProductLinkConnection;
        @AuraEnabled public Decimal currentHours;
        @AuraEnabled public DateTime effectiveDate;
        @AuraEnabled public String digitalServices;
        @AuraEnabled public String term;
        @AuraEnabled public String nextInterval;
        @AuraEnabled public String preventativeMaintenance;
        @AuraEnabled public String model;
        @AuraEnabled public String serial;
        @AuraEnabled public String status;
        @AuraEnabled public String accountName;
        @AuraEnabled public list<PMWrapper> futurePmList;
        @AuraEnabled public list<PMWrapper> pastPmList;
    }

    public class PMWrapper {
        @AuraEnabled 
        public integer intervalSequence;
        public PMWrapper(integer interval) {
            this.intervalSequence = interval;
        }
    }
}