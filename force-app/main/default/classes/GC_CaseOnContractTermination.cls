global with sharing class GC_CaseOnContractTermination implements Database.Batchable<sObject>, Schedulable {
    
    // Declare your instance variables
    public Map<String, GC_CaseOnContractTerminationQuery__mdt> metadataMap;
    public Set<String> sourcesSet = new Set<String>();
    public Set<String> productsSet = new Set<String>();
    public Date dtAfterNumOfDays;
    public String status;
    public Decimal amount;
    public List<String> queueNameList = new List<String>();
    public Map<String, String> sourceToQueueMap = new Map<String, String>();
    public Map<String, Id> queueNameToIdMap = new Map<String, Id>();
    public Id endOfTermRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();
    
    global void execute(SchedulableContext SC) {
        Database.executeBatch(new GC_CaseOnContractTermination(),2000);
    }
    
    // Constructor to cache data
    public GC_CaseOnContractTermination() {
        // Fetch and cache all metadata records
        metadataMap = GC_CaseOnContractTerminationQuery__mdt.getAll();
        
        if (!metadataMap.isEmpty()) {
            for (GC_CaseOnContractTerminationQuery__mdt mdt : metadataMap.values()) {
                // Using ternary operator for conditional assignment
                sourcesSet.addAll(mdt.SOURCE__c != null ? new Set<String>(mdt.SOURCE__c.split(',')) : new Set<String>());
                productsSet.addAll(mdt.Book_Classification__c != null ? new Set<String>(mdt.Book_Classification__c.split(',')) : new Set<String>());
                status = mdt.Contract_Status__c != null ? mdt.Contract_Status__c : status;
                amount = mdt.Purchase_Option_Amount__c != null ? mdt.Purchase_Option_Amount__c : amount;
                dtAfterNumOfDays = Date.today().addDays(Integer.valueOf(mdt.NumberOfDays__c));
                
                // Add to queueNameList for later query
                if (mdt.Case_Queue__c != null) {
                    queueNameList.add(mdt.Case_Queue__c);
                }
                if(mdt.SOURCE__c.contains(',')){
                    for(String s : new Set<String>(mdt.SOURCE__c.split(','))){
                        sourceToQueueMap.put(s,mdt.Case_Queue__c);
                    }
                } else {
                    sourceToQueueMap.put(mdt.SOURCE__c,mdt.Case_Queue__c);
                }                
            }
        }
        
        // Fetch and cache all queues
        for (Group queue : [SELECT Id, Name FROM Group WHERE Type = 'Queue' AND Name IN :queueNameList WITH USER_MODE]) {
            queueNameToIdMap.put(queue.Name, queue.Id);
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        String query = 'SELECT Id, Account__c, Transaction_ID__c, SOURCE__c, ' +
            '(SELECT Id,Contract_Number__c FROM Assets2__r WHERE Purchase_Option_Amount__c >= :amount) ' +
            'FROM Contract_c__c ' +
            'WHERE Termination_Date__c = :dtAfterNumOfDays ' +
            'AND Contract_Status__c = :status ' +
            'AND SOURCE__c IN :sourcesSet ' +
            'AND Purchase_Option_Amount__c >= :amount ' +
            'AND Book_Classification__c IN :productsSet'+ ' WITH USER_MODE';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext ctx, List<sObject> scope) {
        system.debug('Scope::'+scope.size());
        List<Case> casesToInsert = new List<Case>();
        List<CaseContract__c> caseContractsToInsert = new List<CaseContract__c>();
        List<CaseAssets__c> caseAssetsToInsert = new List<CaseAssets__c>();
        List<Contract_c__c> contracts = (List<Contract_c__c>)scope;
        Map<Id, Case> contractCaseMap = new Map<Id, Case>();        
        
        // Process contracts and map data
        for (Contract_c__c contract : contracts) {
            String queueName = sourceToQueueMap.containsKey(contract.SOURCE__c) ? sourceToQueueMap.get(contract.SOURCE__c) : null;
            Id queueId = queueName != null && queueNameToIdMap.containsKey(queueName) ? queueNameToIdMap.get(queueName) : UserInfo.getUserId();
            
            if (contract.Account__c != null) {
                Case newCase = new Case();
                newCase.Type = 'Option Resolution';
                newCase.AccountId = contract.Account__c;
                newCase.Status = 'Open';
                newCase.RecordTypeId = endOfTermRecordTypeId;
                newCase.OwnerId = queueId;
                newCase.CS_Transaction_ID__c = contract.Transaction_ID__c;
                contractCaseMap.put(contract.Id, newCase);
            }
        }
        
        if (!contractCaseMap.isEmpty() && Schema.SObjectType.Case.isCreateable()) {
            Database.SaveResult[] caseInsertResults = Database.insert(contractCaseMap.values(), AccessLevel.User_mode);
            for (Database.SaveResult result : caseInsertResults) {
                if (!result.isSuccess()) {
                    for (Database.Error err : result.getErrors()) {
                        System.debug('Error inserting Case: ' + err.getMessage());
                    }
                }
            }
            
            // Ensure contract exists before creating CaseContract
            for (Contract_c__c contract : contracts) {
                if(contractCaseMap.get(contract.Id) != null){
                    CaseContract__c caseContract = new CaseContract__c();
                    caseContract.Case__c = contractCaseMap.get(contract.Id).Id;
                    caseContract.Contract__c = contract.Id;
                    caseContract.Termination_Date__c = dtAfterNumOfDays;
                    caseContractsToInsert.add(caseContract);
                }
                
                // Handle Assets processing for each contract, ensuring no duplicate assets are processed
                if (contract.Assets2__r != null) {
                    for (Asset__c asset : contract.Assets2__r) {
                        if (asset.Contract_Number__c == contract.Id) {
                            CaseAssets__c caseAsset = new CaseAssets__c();
                            caseAsset.Case__c = contractCaseMap.get(contract.Id).Id;
                            caseAsset.Asset__c = asset.Id;
                            caseAssetsToInsert.add(caseAsset);
                            
                            //processedAssetIds.add(asset.Id);  
                        }
                    }
                }
            }
        }
        
        // Insert CaseContract records
        if (!caseContractsToInsert.isEmpty() && Schema.SObjectType.CaseContract__c.isCreateable()) {
            Database.SaveResult[] caseContractResults = Database.insert(caseContractsToInsert, AccessLevel.User_mode);
            for (Database.SaveResult result : caseContractResults) {
                if (!result.isSuccess()) {
                    for (Database.Error err : result.getErrors()) {
                        System.debug('Error inserting CaseContract: ' + err.getMessage());
                    }
                }
            }
        }
        
        // Insert CaseAssets records
        if (!caseAssetsToInsert.isEmpty() && Schema.SObjectType.CaseAssets__c.isCreateable()) {
            Database.SaveResult[] caseAssetResults = Database.insert(caseAssetsToInsert, AccessLevel.User_mode);
            for (Database.SaveResult result : caseAssetResults) {
                if (!result.isSuccess()) {
                    for (Database.Error err : result.getErrors()) {
                        System.debug('Error inserting CaseAsset: ' + err.getMessage());
                    }
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext ctx) {
        
    }
}