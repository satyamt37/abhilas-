/*****************************
Author: Twinkle Ambade (Perficient)
Date : 06/07/2022
Description : This is scheduled Batch class to expire opportunity which are greater than 119 days 
Test class : CVA_AftermarketOpportunityExpTest
*******************************/

global class CVA_AftermarketOppExpBatch implements Database.Batchable<SObject>, Database.Stateful {
	public Integer maxBatchSize;
	public Boolean forceRerun = false;

	global CVA_AftermarketOppExpBatch(){
		CVA_ServiceIntervalCaseExpirationSetting__mdt setting = CVA_ServiceIntervalCaseExpirationSetting__mdt.getInstance('MaxBatchSize');
		this.maxBatchSize = Integer.valueOf(setting.Value__c);
	}

	global Database.QueryLocator start(Database.BatchableContext bc){
		Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
		String oppQuery = 'Select id, StageName, Age__c, RecordType.name, IsClosed FROM Opportunity ' + 
						' WHERE RecordTypeId = :recordTypeId AND Age__c >= 120 AND IsClosed = FALSE ';
		return Database.getQueryLocator(oppQuery);
	}
	global void execute(Database.BatchableContext bc, List<SObject> recordsToProcess){
		if(recordsToProcess.size()>this.maxBatchSize){
			this.forceRerun = true;
		}
		if(!recordsToProcess.IsEmpty() && !this.forceRerun){
			List<opportunity> opportunityToUpdate = new List<opportunity>();
			
			for(SObject rec : recordsToProcess){
				opportunity opp = (opportunity)rec;
			    if(opp.Age__c >= 120 && !opp.IsClosed)
				{
                    System.debug(opp.Age__c);
					opp.StageName='Expired';
					opportunityToUpdate.Add(opp);
				}
			}
			if(!opportunityToUpdate.isEmpty()){
				//update opportunityToUpdate;
				Database.update(opportunityToUpdate,false);
			}
		}
	}
	global void finish(Database.BatchableContext bc){
		if(this.forceRerun) {
			CVA_AftermarketOppExpBatch rerunBatch = new CVA_AftermarketOppExpBatch();
			if(Test.isRunningTest()){
				CVA_AftermarketOppExpTest.nextBatch = rerunBatch;
			} else {
				Database.executeBatch(rerunBatch, this.maxBatchSize);
			}	
		}
	}
}