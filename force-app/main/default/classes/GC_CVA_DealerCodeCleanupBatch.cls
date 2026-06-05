global with sharing class GC_CVA_DealerCodeCleanupBatch implements Database.Batchable<sObject>, Database.Stateful{
    public Map<String, GC_CVA_DealerCodeCleanup__mdt> contexts = new Map<String, GC_CVA_DealerCodeCleanup__mdt>();
	public Integer maxBatchSize;
	public Id dealerId;
	public GC_CVA_DealerCodeCleanup__mdt context;
	public String exceptionString = 'Please provide a valid context for your batch.';
	public Map<String, Set<String>> sourceDatabaseMap;
	public Map<String, Schema.SObjectType> sObjectMap = Schema.getGlobalDescribe();
	public Boolean forceRerun = false;
	public static Boolean hasRunBatch = false;

	global GC_CVA_DealerCodeCleanupBatch(String contextName){
		for(GC_CVA_DealerCodeCleanup__mdt cntxt : [
			SELECT Id, MasterLabel, DeveloperName, Object__c, RecordTypeDeveloperName__c, Dealer_Field__c, Dealer_Code_Field__c, Additional_Conditionals__c
			FROM GC_CVA_DealerCodeCleanup__mdt
			ORDER BY Id
		]){
			contexts.put(cntxt.DeveloperName, cntxt);
			if(this.context==null){
				this.context = cntxt;
			}
		}
		CVA_ServiceIntervalCaseExpirationSetting__mdt setting = CVA_ServiceIntervalCaseExpirationSetting__mdt.getInstance('MaxBatchSize');
		this.maxBatchSize = Integer.valueOf(setting.Value__c);
		if(contexts.containsKey(contextName)){
			this.context = this.contexts.get(contextName);
		} else {
			throw new GC_CVA_DealerCodeCleanupBatchException(this.exceptionString);
		}
	}

	global GC_CVA_DealerCodeCleanupBatch(Id accountId, String contextName){
		this(contextName);
		this.dealerId = accountId;
	}

	global Database.QueryLocator start(Database.BatchableContext BC){
	    return Database.getQueryLocator(generateQuery(this));
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> scope){
		if(scope.size()>this.maxBatchSize){
			this.forceRerun = true;
		}
		if(this.context!=null && !this.forceRerun){
			updateDealerCodes(scope, this);
		}
    }
    
    global void finish(Database.BatchableContext BC){
        handleRerun(this.context, this.forceRerun);
	}
    
    @TestVisible private static void handleRerun(GC_CVA_DealerCodeCleanup__mdt context, Boolean forceRerun){
        if(context!=null && forceRerun){
			GC_CVA_DealerCodeCleanupBatch rerunBatch = new GC_CVA_DealerCodeCleanupBatch(context.DeveloperName);
			if(Test.isRunningTest()){
				GC_CVA_DealerCodeCleanupBatchTest.nextBatch = rerunBatch;
			} else {
				Database.executeBatch(rerunBatch, rerunBatch.maxBatchSize);
			}
		}
    }

	@TestVisible private static String generateQuery(GC_CVA_DealerCodeCleanupBatch bc){
		String queryString = 'SELECT Id FROM Contact WHERE Id=null '; // query will return no results
		if(bc.context!=null){
			Schema.SObjectType currentType = bc.sObjectMap.get(bc.context.Object__c);
			if(currentType!=null){
				Schema.SObjectField dealerCodeField;
				Id recordTypeId = currentType.getDescribe().getRecordTypeInfosByDeveloperName().get(bc.context.RecordTypeDeveloperName__c).getRecordTypeId();
				Map<String, Schema.SObjectField> fields = currentType.getDescribe().fields.getMap();
				String dealerCodeFieldName = String.escapeSingleQuotes(bc.context.Dealer_Code_Field__c);
				if(dealerCodeFieldName.contains('.')){
					String fieldNameToQuery = dealerCodeFieldName.substringAfter('.');
					dealerCodeFieldName = dealerCodeFieldName.substringBefore('.');
					dealerCodeFieldName = (dealerCodeFieldName.endsWith('__r')) ? dealerCodeFieldName.replace('__r', '__c') : dealerCodeFieldName + 'Id';
					Schema.SObjectField field = fields.get(dealerCodeFieldName);
					if(field!=null){
						try {
							Schema.SObjectType objTypeToQuery = field.getDescribe().getReferenceTo()[0];
							if(objTypeToQuery!=null){
								dealerCodeField = objTypeToQuery.getDescribe().fields.getMap().get(fieldNameToQuery);
							}
						} catch(Exception e){
							System.debug('not valid');
						}
					}
				} else {
					dealerCodeField = fields.get(dealerCodeFieldName.toLowerCase());
				}
				if(recordTypeId!=null && dealerCodeField!=null){
					List<String> fieldsToQuery = new List<String>{'Id', 'CreatedDate', 'CVA_Dealer_Code__c', String.escapeSingleQuotes(bc.context.Dealer_Code_Field__c)};
					if(bc.context.Object__c=='Case'){
						fieldsToQuery.add('CVA_Interval_Expiration_Date__c');
					}
					List<String> conditionals = new List<String>{
						'RecordTypeId = \'' + recordTypeId + '\''
					};
					if(bc.dealerId!=null){
						conditionals.add(bc.context.Dealer_Field__c + ' = \'' + String.escapeSingleQuotes(bc.dealerId) + '\'');
					}
					if(bc.context.Object__c=='Case'){
						conditionals.add('IsClosed = false');
					}
					if(bc.context.Object__c=='Opportunity'){
						conditionals.add('IsClosed = false');
					}
					if(String.isNotBlank(bc.context.Additional_Conditionals__c) && bc.context.Additional_Conditionals__c.contains('=>')){
						for(String conditional : bc.context.Additional_Conditionals__c.split(';')){
							if(conditional.contains('=>')){
								String field = conditional.substringBefore('=>').trim();
								String value = conditional.substringAfter('=>').trim();
								if(fields.containsKey(field.toLowerCase()) && String.isNotBlank(value)){
									String condition = GC_CVA_Utilities.generateConditional(field, fields.get(field.toLowerCase()).getDescribe().getType().name().toLowerCase(), value);
									if(String.isNotBlank(condition)){
										conditionals.add(condition);
									}
								}
							}
						}
					}
					queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + bc.context.Object__c;
					queryString += ' WHERE ' + String.join(conditionals, ' AND ');
				}
			}
		}
		return queryString;
	}

	@TestVisible private static void updateDealerCodes(List<SObject> scope, GC_CVA_DealerCodeCleanupBatch bc){
		SObjectType currentType = bc.sObjectMap.get(bc.context.Object__c);
		if(currentType!=null){
			List<SObject> updateList = new List<SObject>();
			for(SObject record : scope){
				String dealerCode;
				String objRef;
				String objRefFieldName;
				Schema.SObjectField objRefField;
				SObject rec = record;
				String fieldName = bc.context.Dealer_Code_Field__c;
				while(fieldName.contains('.')){
					objRef = fieldName.substringBefore('.');
					fieldName = fieldName.substringAfter('.');
					objRefFieldName = (objRef.endsWith('__r')) ? objRef.replace('__r', '__c') : objRef + 'Id';
					try{
						objRefField = rec.getSObjectType().getDescribe().fields.getMap().get(objRefFieldName);
						rec = rec.getSobject(objRefField);
					} catch(Exception e){
						fieldName = '';
					}
				}
				if(String.isNotBlank(fieldName)){
					try{
						dealerCode = (String) rec.get(fieldName);
					} catch(Exception e){
						dealerCode = null;
					}
				}
				
				SObject instance = currentType.newSObject(record.Id);
				Boolean updateMe = false;
				if(bc.context.Object__c=='Case' && bc.dealerId==null){
					if(record.get('CVA_Interval_Expiration_Date__c')==null){
						Datetime createdDate = (Datetime) record.get('CreatedDate');
						Date expirationDate = Date.newInstance(createdDate.year(), createdDate.month(), createdDate.day());
						instance.put('CVA_Interval_Expiration_Date__c', expirationDate.addDays(90));
						updateMe = true;
					}
				}
				if((bc.dealerId!=null||String.isNotBlank(dealerCode)) && (String) record.get('CVA_Dealer_Code__c')!=dealerCode){
					instance.put('CVA_Dealer_Code__c', dealerCode);
					updateMe = true;
				}
				if(updateMe){
					updateList.add(instance);
				}
			}
			if(!updateList.isEmpty()){
				List<Database.SaveResult> sr = Database.update(updateList, false);
			}
		}
	}

	/**
	 * invocable method used to pass an account record Id in from a record-triggered flow
	 * used to handle CVA_Dealer_Code__c update when an account's dealer code changes without bumping into SOQL governor limits
	 * 
	 * @param accountIds - a list of accountIds
	*/
	@InvocableMethod(label='GC_CVA_Dealer_Code_Cleanup' description='method used to handle CVA_Dealer_Code__c updates')
	public static void gcCvaDealerCodeCleanup(List<Id> accountIds){
		CleanUpDealerCodesQueue cleanedUpCodes = new CleanUpDealerCodesQueue(accountIds);
		if(!Test.isRunningTest() || !GC_CVA_DealerCodeCleanupBatchTest.holdForTesting){
			System.enqueueJob(cleanedUpCodes);
		}
	}

	 
	private class CleanUpDealerCodesQueue implements Queueable, Database.AllowsCallouts {
		private List<Id> dealerIds = new List<String>();
		private String UnisonDealer = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE;

		public CleanUpDealerCodesQueue(List<Id> accountIds) {
            dealerIds = accountIds;
        }

		public void execute(QueueableContext context) {
			if(!dealerIds.isEmpty() && !hasRunBatch){
				List<GC_CVA_DealerCodeCleanup__mdt> contexts = GC_CVA_DealerCodeCleanup__mdt.getAll().values();
				hasRunBatch = true;
				Integer i = 0;
				for(Account acc : [
					SELECT Id FROM Account WHERE Id IN :dealerIds AND RecordType.DeveloperName = :UnisonDealer
				]){
					for(GC_CVA_DealerCodeCleanup__mdt cntxt : contexts){
						GC_CVA_DealerCodeCleanupBatch myBatch = new GC_CVA_DealerCodeCleanupBatch(acc.Id, cntxt.DeveloperName);
						if(!Test.isRunningTest()){
							Database.executeBatch(myBatch, myBatch.maxBatchSize);
						} else {
							GC_CVA_DealerCodeCleanupBatchTest.nextBatch = myBatch;
						} 
						i += 1;
					}
				}
			}
		}
	}

	public class DealerCodeCleanupRecord{
		Id accountId;
		String context;
	}

	public class GC_CVA_DealerCodeCleanupBatchException extends Exception{}

}