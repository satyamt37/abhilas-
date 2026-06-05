//35550 Release Start 
global with sharing class GC_CVA_AftermarketProspectCleanupBatch implements Database.Batchable<String>, Database.Stateful {
	private Integer batchSizeDefault = 200;
	private List<String> duplicateCCANs = new List<String>();
	private List<String> duplicateRegistryIds = new List<String>();
	private List<String> duplicateCsIds = new List<String>();
	private String aftermarketProspectAccountType = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
	private List<String> sourceDBs = GC_CVA_Utilities.getSettingList('Source Database', 'Aftermarket Prospect', 'GC_CVA_QuoteUtility');

    global GC_CVA_AftermarketProspectCleanupBatch() {
		this.getDuplicates();
    }

	global Iterable<String> start(Database.BatchableContext bc){
		List<String> dupes = new List<String>();
		if(!this.duplicateCCANs.isEmpty()){
			dupes = this.duplicateCCANs;
		} else if(!this.duplicateRegistryIds.isEmpty()){
			dupes = this.duplicateRegistryIds;
		} else if(!this.duplicateCsIds.isEmpty()){
			dupes = this.duplicateCsIds;
		}
		return dupes;
	}
 
	global void execute(Database.BatchableContext BC, List<String> scope) {
		String param;
		Boolean useStagings = false;
		String selectString = 'SELECT Id, CCAN__c, Registry_ID__c, (SELECT Id, AccountId, FirstName, LastName, Contact_Type__c, ' +
		' Title, Phone, MobilePhone, Email, MailingStreet, MailingCity, MailingState, MailingCountry, ' + 
		' MailingPostalCode FROM Contacts)';
		String queryString = ' FROM Account WHERE ' + 
							 ' RecordType.DeveloperName = \'' + String.escapeSingleQuotes(aftermarketProspectAccountType) + '\'' +
							 ' AND SOURCE__c IN (' + this.escapeList(this.sourceDBs) + ')';
		if(!this.duplicateCCANs.isEmpty()){
			queryString += ' AND CCAN__c IN (' + this.escapeList(scope) + ')';
			param = 'CCAN__c';
		} else if(!this.duplicateRegistryIds.isEmpty()){
			queryString += ' AND Registry_ID__c IN (' + this.escapeList(scope) + ')';
			param = 'Registry_ID__c';
		} else if(!this.duplicateCsIds.isEmpty()){
			selectString += ', (SELECT Id, CS_ID__c FROM CVA_EBS_Stagings__r)';
			queryString += ' AND Id IN (SELECT Account_Name__c FROM CVA_EBS_Staging__c WHERE CS_ID__c IN (' + this.escapeList(scope) + '))';
			param = 'CS_ID__c';
			useStagings = true;
		}
		if(param!=null){
			Map<String, List<Account>> results = new Map<String, List<Account>>();
			Map<String, Account> accMap = new Map<String, Account>();
			Map<String, String> accToParentMap = new Map<String, String>();
			List<Contact> contactsToAdd = new List<Contact>();
			List<Account> accsToRemove = new List<Account>();
			List<CVA_EBS_Staging__c> stagingRecordsToUpdate = new List<CVA_EBS_Staging__c>();
			for(Account acc : (List<Account>) database.query(selectString + queryString + ' WITH USER_MODE ORDER BY Id')){
				String key;
				if(useStagings){
					for(CVA_EBS_Staging__c obj : acc.CVA_EBS_Stagings__r){
						key = (String) obj.get(param);
						break;
					}
				} else {
					key = (String) acc.get(param);
				}
				if(key!=null){
					List<Account> accs = results.get(key);
					if(accs==null){
						accs = new List<Account>();
					}
					accs.add(acc);
					results.put(key, accs);
					accMap.put(acc.Id, acc);
				}
			}
			for(String key : results.keySet()){
				List<Account> accs = results.get(key);
				Account mainAcc = accs.remove(0);
				for(Account acc : accs){
					accToParentMap.put(acc.Id, mainAcc.Id);
					accsToRemove.add(new Account(Id=acc.Id));
					for(Contact cont : acc.Contacts){
						GC_CVA_CreateOKSStage_Models.PartyContact pCont = new GC_CVA_CreateOKSStage_Models.PartyContact();
						pCont.contactEmail = cont.Email;
						pCont.contactFirstName = cont.FirstName;
						pCont.contactLastName = cont.LastName;
						pCont.contactMobile = cont.MobilePhone;
						pCont.contactPhone = cont.Phone;
						if(! GC_CVA_CreateOKSStage.duplicateContactFound(pCont, mainAcc.Contacts)){
							Contact contactToAdd = cont.clone(false, true, false, false);
							contactToAdd.AccountId = mainAcc.Id;
							contactsToAdd.add(contactToAdd);
						}
					}
				}
			}
			for(CVA_EBS_Staging__c record : [
				SELECT Id, Account_Name__c
				FROM CVA_EBS_Staging__c
				WHERE Account_Name__c IN :accToParentMap.keySet()
			]){
				record.Account_Name__c = accToParentMap.get(record.Account_Name__c);
				stagingRecordsToUpdate.add(record);
			}
			if(!stagingRecordsToUpdate.isEmpty()){
				Database.update(stagingRecordsToUpdate, false, System.AccessLevel.SYSTEM_MODE);
			}
			if(!contactsToAdd.isEmpty()){
				Database.insert(contactsToAdd, false, System.AccessLevel.SYSTEM_MODE);
			}
			if(!accsToRemove.isEmpty()){
				Database.delete(accsToRemove, false, System.AccessLevel.SYSTEM_MODE);
			}
		}
	}
 
	global void finish(Database.BatchableContext BC){
		this.duplicateCCANs = new List<String>();
		this.duplicateRegistryIds = new List<String>();
		this.getDuplicates();
		if(!this.duplicateCCANs.isEmpty() || !this.duplicateRegistryIds.isEmpty() || !this.duplicateCsIds.isEmpty()){
			List<String> statusList = new List<String>{'Holding','Queued','Preparing','Processing'};
			List<AsyncApexJob> alreadyScheduledJobs = [SELECT Id FROM AsyncApexJob
									WHERE JobType='BatchApex'
									AND ApexClass.Name = 'GC_CVA_AftermarketProspectCleanupBatch'
									AND Status IN :statusList];
			if(alreadyScheduledJobs.isEmpty()) {
				Integer jobCount = (Integer) [SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = :GC_CVA_CreateOKSStage.aftermarketProspectCleanupScheduleName];
				if (jobCount == 0) {
					GC_CVA_AftermarketProspectCleanupBatch mybatch = new GC_CVA_AftermarketProspectCleanupBatch();
					Database.executeBatch(mybatch, mybatch.maxBatchSize());
				}
			}
		}
	}

	public Integer maxBatchSize(){
		Integer maxBatchSize;
		String maxBatch = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_AftermarketProspectCleanupBatch');
		if(maxBatch!=null){
			maxBatchSize = Integer.valueOf(maxBatch);
		}
		if(maxBatchSize==null){
			maxBatchSize = this.batchSizeDefault;
		}
		return maxBatchSize;
	}
 
	@TestVisible 
	private String escapeList(List<String> items){
		String result = '';
		for(String item : items){
			if(String.isNotBlank(item)){
				if(!String.isEmpty(result)){
					result += ',';
				}
				result += '\'' + String.escapeSingleQuotes(item) + '\'';
			}
		}
		return result;
	}
 
	@TestVisible 
	private void getDuplicates(){
		for(AggregateResult ar : [
			SELECT COUNT(Id), CCAN__c
			FROM Account
			WHERE RecordType.DeveloperName = :aftermarketProspectAccountType
			AND SOURCE__c IN :sourceDBs
			AND CCAN__c!=null 
			GROUP BY CCAN__c HAVING COUNT(Id) > 1
		]){
			this.duplicateCCANs.add((String) ar.get('CCAN__c'));
		}
		if(this.duplicateCCANs.isEmpty()){
			for(AggregateResult ar : [
				SELECT COUNT(Id), Registry_ID__c
				FROM Account
				WHERE RecordType.DeveloperName = :aftermarketProspectAccountType
				AND SOURCE__c IN :sourceDBs
				AND Registry_ID__c!=null
				GROUP BY Registry_ID__c HAVING COUNT(Id) > 1
			]){
				duplicateRegistryIds.add((String) ar.get('Registry_ID__c'));
			}
		}
		if(this.duplicateCCANs.isEmpty() && this.duplicateRegistryIds.isEmpty()){
			for(AggregateResult ar : [
				SELECT COUNT(Id), COUNT_DISTINCT(Account_Name__c), CS_ID__c
				FROM CVA_EBS_Staging__c
				WHERE Account_Name__r.RecordType.DeveloperName = :aftermarketProspectAccountType
				AND Account_Name__r.SOURCE__c IN :sourceDBs 
				AND CS_ID__c!=null
				GROUP BY CS_ID__c
				HAVING COUNT_DISTINCT(Account_Name__c) > 1
			]){
				duplicateCsIds.add((String) ar.get('CS_ID__c'));
			}
		}
	}
}//35550 Release end