// batch to associate proper PM records with matching SI cases when PM records are mass deleted and then re-inserted by the nightly job stream
// should only be needed one time, but might be good to keep around in case another mass cleanup is ever needed

global with sharing class GC_CVA_PMToCaseCleanupBatch implements Database.Batchable<SObject>, Database.Stateful {
    public Integer batchSizeLimit = 50;
	private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
	// running in system mode to ensure records get updated properly
	global GC_CVA_PMToCaseCleanupBatch(){}

	global Database.QueryLocator start(Database.BatchableContext bc){
		String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
		Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecordTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();

		return Database.getQueryLocator([
			SELECT Id, SerialNumber__c, Agreement_Type__c, CVA_Hours__c, CVA_Years__c, 
				(SELECT Id, Asset__c, Case__c, Case__r.Subject, Case__r.Sub_Type_1__c , Case__r.Sub_Type__c
					FROM CaseAssets__r 
					WHERE Case__r.Preventative_Maintenance__c = null AND Case__r.RecordTypeId = :customerServicesRecordTypeId AND Case__r.Type = :TYPE AND Case__r.IsClosed = false
				), 
				(SELECT Id, Interval_Name__c, Interval_Sequence__c FROM Preventative_Maintenances__r)
			FROM Asset__c
			WHERE Contract_Number__r.RecordTypeId = :aftermarketContractRecordTypeId
			AND Id IN (
					SELECT Asset__c FROM CaseAssets__c 
					WHERE Case__r.Preventative_Maintenance__c = null AND Case__r.RecordTypeId = :customerServicesRecordTypeId AND Case__r.Type = :TYPE AND Case__r.IsClosed = false
				)
			AND Id IN (SELECT Asset__c FROM Preventative_Maintenance__c)
		]);
	}
	global void execute(Database.BatchableContext BC, List<SObject> scope) {
        List<Case> casesToUpdate = new List<Case>();
		for(Asset__c asst : (List<Asset__c>) scope){
			for(CaseAssets__c ca : asst.CaseAssets__r){
				Id pmId;
				for(Preventative_Maintenance__c pm : asst.Preventative_Maintenances__r){
					String PMIntervalName  = pm.Interval_Name__c;
					Double intervalSequence  = pm.Interval_Sequence__c;
					Integer intervalSequenceInteger= (intervalSequence==null) ? 0 : intervalSequence.intValue();
					String agreementType = asst.Agreement_Type__c;
					Integer pmHours = (asst.CVA_Hours__c==null) ? 0 : asst.CVA_Hours__c.intValue();
					Integer cvaMonths;
					String subType;
					String subType_1;
					if(agreementType.contains('New')){
						subType = 'New';
						subType_1 = String.valueOf(intervalSequenceInteger);
					} else if (agreementType.contains('Used')){
						subType = 'Used';
						subType_1 = PMIntervalName.substringAfter('Used').trim(); // 'Used PM 2' becomes 'PM 2'
						subType_1 = subType_1.replaceAll('[^a-zA-Z0-9]','').toUpperCase(); // 'PM 2' becomes 'PM2'
						if(subType_1=='PM2'){
							try{
								cvaMonths = Integer.valueOf(asst.CVA_Years__c);
							} catch(Exception e){
								// not numeric
							}
							if((pmHours==1000 && cvaMonths==24) || Math.mod(intervalSequenceInteger,1500)==0){
								subType_1 = 'PM2+PM1500';
							}
						}
					}
					if(ca.Case__r.Sub_Type__c==subType && ca.Case__r.Sub_Type_1__c.replaceAll('[^a-zA-Z0-9+]','').toUpperCase()==subType_1){
						pmId = pm.Id;
						break;
					}
				}
				if(pmId!=null){
					casesToUpdate.add(new Case(Id = ca.Case__c, Preventative_Maintenance__c = pmId));
				}
			}
		}
		if(!casesToUpdate.isEmpty()){
			ssv.doUpdate(casesToUpdate);
		}
	}
	global void finish(Database.BatchableContext BC){}
}