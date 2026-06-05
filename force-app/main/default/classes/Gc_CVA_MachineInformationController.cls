public with sharing class Gc_CVA_MachineInformationController {

    @AuraEnabled(cacheable=true)
	public static List<assetWrapper> getAsset(String recordId){
		try {
            List<assetWrapper> wraplist = new List<assetWrapper>();
            List<Asset__c> assestlist = [SELECT Id, Name, 
                                            Effective_Date__c, 
                                            CVA_Years__c, 
                                            Location__c,
                                            CVA_Hours__c, 
                                            CVA_Status__c, 
                                            Account__c, 
                                            Account__r.Name, 
                                            Preventative_Maintenance__c, 
                                            Model__c, SerialNumber__c, 
                                            Digital_Services__c, 
                                            PL_Machine_Status_TimeStamp__c, 
                                            Current_Hours__c,
                                            Contract_Number__c,
                                            (SELECT id, Interval_Sequence__c, Completed__c from Preventative_Maintenances__r order by Interval_Sequence__c asc), 
                                            Account__r.Account_Ship_To_Address1__c,
                                            Account__r.Account_Ship_To_Address2__c,
                                            Account__r.Account_Ship_To_City__c,
                                            Account__r.Account_Ship_To_State_Province__c,
                                            Account__r.Account_Ship_To_Zip_Postal_Code__c,
                                            Account__r.Account_Ship_To_Country__c
                                            FROM Asset__c WHERE Id =: recordId WITH USER_MODE];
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
                wrap.contractId = a.Contract_Number__c;
                 

                // Location
                wrap.shipAdd1 = a.Account__r.Account_Ship_To_Address1__c;
                wrap.shipAdd2 = a.Account__r.Account_Ship_To_Address2__c;
                wrap.shipCity = a.Account__r.Account_Ship_To_City__c;
                wrap.shipState = a.Account__r.Account_Ship_To_State_Province__c;
                wrap.shipZip = a.Account__r.Account_Ship_To_Zip_Postal_Code__c;
                wrap.shipCou = a.Account__r.Account_Ship_To_Country__c;

                // AssestLocation
                List<String> locationList = a.Location__c != null ? a.Location__c.split(',') : new List<String>{};
                wrap.assestAdd1 = locationList.size() > 0 ? locationList[0] : null;
                wrap.assestCity = locationList.size() > 1 ? locationList[1] : null;
                wrap.assestState = locationList.size() > 2 ? locationList[2] : null;
                wrap.assestZip = locationList.size() > 3 ? locationList[3] : null;
                wrap.assestCou = locationList.size() > 4 ? locationList[4] : null;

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
        @AuraEnabled public String shipAdd1;
        @AuraEnabled public String shipAdd2;
        @AuraEnabled public String shipCity;
        @AuraEnabled public String shipState;
        @AuraEnabled public String shipZip;
        @AuraEnabled public String shipCou;
        @AuraEnabled public String assestAdd1;
        @AuraEnabled public String assestCity;
        @AuraEnabled public String assestState;
        @AuraEnabled public String assestZip;
        @AuraEnabled public String assestCou;
        @AuraEnabled public String contractId;
    }

    public class PMWrapper {
        @AuraEnabled 
        public integer intervalSequence;
        public PMWrapper(integer interval) {
            this.intervalSequence = interval;
        }
    }
}