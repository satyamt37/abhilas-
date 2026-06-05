/**
 * @description       : 
 * @author            : Caterpilar
 * @group             : 
 * @last modified on  : 10-13-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
public class THelper_Case_CollectionsCaseLimiter implements TriggerAction.BeforeInsert, TriggerAction.AfterInsert{
 
    
 @TestVisible
    private static final String collectionCaseRecordTypeId =
        UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
            'Case',
            'Collections'
        );

    @TestVisible
    private static final Q.Filter isOpenCollections = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Status).isEqualTo('Open'),
        Q.schemaField(Schema.Case.Type).isEqualTo('Collections')
    });

    public void beforeInsert(List<SObject> newList){
        limitObjects((List<Case>)newList);
        //AnveshD: ALM:2559
        checkForOpenEndofTermCase((List<Case>)newList);
        checkForOpenInventoryCase((List<Case>)newList);
    }

    public void afterInsert(List<SObject> newList){
        insertCaseContractAndAssetRecords((List<Case>)newList);
        insertCaseContractAndAssetRecordsforInventory((List<Case>)newList);
    }

    public static void limitObjects(List<Case> cases) {
        //Filter Added to fix a dml in loop, Trigger modernization
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter isOpenCollectionNotChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID),isOpenCollections});

        List<Case> openCollectionsCases = Q.selectFrom(cases)
            .matching(isOpenCollectionNotChatType);

        if (openCollectionsCases.isEmpty()) {
            return;
        }
        
        // Get all the unique account IDs for these cases
        Set<ID> accountIds = new Set<ID>();
        for (Case c : openCollectionsCases) {
            accountIds.add(c.AccountId);
        }

        // Look for existing collections cases on all those accounts
        Map<ID, Account> collectionAccountsById = new Map<ID, Account>([
            SELECT
                ID,
                Name,
                (
                    SELECT ID, CaseNumber
                    FROM Cases
                    WHERE Type = 'Collections'
                    AND Status = 'Open'
                    AND RecordTypeId = :collectionCaseRecordTypeId
                )
            FROM Account
            WHERE ID IN :accountIds
        ]);

        // Only one open collections case is allowed per account;
        // if one already exists, add an error to that case
        for (Case c : openCollectionsCases) {
            Account parentAccount = collectionAccountsById.get(c.AccountId);
            if (parentAccount.Cases.isEmpty()) {
                continue;
            }

            String existingCaseNumber = parentAccount.Cases[0].CaseNumber;
            System.debug('adding error to case');
            c.addError(
                'One or more Contracts already has an open Collections Case. ' +
                'Only One Collections Case may be open on a Contract at a time. ' +
                'Case Number: ' + existingCaseNumber
            );
        }
    }
    //AnveshD ALM:2559 start
    //PERFICIENT: here is not necesary set filter by case recordType because already has a filter by End_of_term record type
    public static void checkForOpenEndofTermCase(List<Case> newCases){
        String caseEndofTermRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'End_of_Term');
        Map<Id, List<Case>> newOptnResCasesByContractId = new Map<Id, List<Case>>();
        for(Case c : newCases){
            if(c.Status == 'Open' && c.Type == 'Option Resolution' && c.Contract__c != null){
                if(!newOptnResCasesByContractId.containsKey(c.Contract__c)){
                    newOptnResCasesByContractId.put(c.Contract__c, new List<Case>());
                }
                newOptnResCasesByContractId.get(c.Contract__c).add(c);
            }
        }

        List<Case> optionResCases = [SELECT Id, CaseNumber,contract__c FROM Case WHERE Type = 'Option Resolution' AND Status = 'Open' AND RecordTypeId  = :caseEndofTermRecordTypeId AND contract__c IN : newOptnResCasesByContractId.keySet()];
        string existingCaseNumber = '';
        if(optionResCases.size() > 0)
        {
            existingCaseNumber = optionResCases[0].CaseNumber;
        }
        for(Case c : newCases){
            if(optionResCases.size() > 0 && newOptnResCasesByContractId.containsKey(c.contract__c))
             //   c.addError('Contract is already associated to another open Option Resolution case. CaseNumber: '+ existingCaseNumber);
            c.addError(system.label.CaseOptionResolutionError + existingCaseNumber);   
        }
    }
    
    public static void insertCaseContractAndAssetRecords(List<Case> newCases){
        String caseEndofTermRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'End_of_Term');
        Map<Id, Case> newOptnResCasesByContractId = new Map<Id, Case>();
        List<sObject> insertCaseContractAndAsset = new List<sObject>();
        for(Case c : newCases)
        {
            if(c.Status == 'Open' && c.Type == 'Option Resolution' && c.RecordTypeId == caseEndofTermRecordTypeId && c.Contract__c != null){
                newOptnResCasesByContractId.put(c.Contract__c,c);
                CaseContract__c caseContract = new CaseContract__c();
                caseContract.Contract__c = c.Contract__c;
                caseContract.Case__c = c.Id;
                insertCaseContractAndAsset.add(caseContract);
            }
        }
        List<Asset__c> assetList = [SELECT Id,Contract_Number__c FROM Asset__c where Contract_Number__c IN : newOptnResCasesByContractId.Keyset()];
        for(Asset__c ast : assetList)
        {
            for(Case cs : newCases)
            {
                if(newOptnResCasesByContractId.Containskey(cs.Contract__c) && newOptnResCasesByContractId.Containskey(ast.Contract_Number__c))
                {
                    system.debug('cs.Id==>'+cs.Id+'ast.Id'+ast.Id);
                    CaseAssets__c caseAsset = new CaseAssets__c();
                    caseAsset.Case__c = cs.Id;
                    caseAsset.Asset__c = ast.Id;
                    insertCaseContractAndAsset.add(caseAsset);
                }
            }
        }
        if(insertCaseContractAndAsset.size() > 0)
        {
            TriggerBase.bypass('Case');
            Insert insertCaseContractAndAsset;
            TriggerBase.clearBypass('Case');
        }
    }
    //AnveshD ALM:2559 End
    
    //ALM3049 Digvijay
    //PERFICIENT: here is not necesary set filter by case recordType because already has a filter by Portfolio_Management record type
    public static void checkForOpenInventoryCase(List<Case> newCasesinv){
        String casePortfolioRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'Portfolio_Management');
        Map<Id, List<Case>> newInventoryCasesByContractId = new Map<Id, List<Case>>();
        for(Case c : newCasesinv){
            if(c.Status == 'Open' && c.Type == 'Inventory' && c.Contract__c != null){
                if(!newInventoryCasesByContractId.containsKey(c.Contract__c)){
                    newInventoryCasesByContractId.put(c.Contract__c, new List<Case>());
                }
                newInventoryCasesByContractId.get(c.Contract__c).add(c);
            }
        }

        List<Case> inventroyCases = [SELECT Id, CaseNumber,contract__c FROM Case WHERE Type = 'Inventory' AND Status = 'Open' AND RecordTypeId  = :casePortfolioRecordTypeId AND contract__c IN : newInventoryCasesByContractId.keySet()];
        string existingCaseNumber = '';
        if(inventroyCases.size() > 0)
        {
            existingCaseNumber = inventroyCases[0].CaseNumber;
        }
        for(Case c : newCasesinv){
            if(inventroyCases.size() > 0 && newInventoryCasesByContractId.containsKey(c.contract__c))
             //   c.addError('Contract is already associated to another open Option Resolution case. CaseNumber: '+ existingCaseNumber);
            c.addError('Contract is already associated with Inventory case '  + + existingCaseNumber );   
        }
    }
    
    public static void insertCaseContractAndAssetRecordsforInventory(List<Case> newCasesinv){
        String caseInventoryRecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'Portfolio_Management');
        Map<Id, Case> newInventoryCasesByContractId = new Map<Id, Case>();
        List<sObject> insertCaseContractAndAsset = new List<sObject>();
        for(Case c : newCasesinv)
        {
            if(c.Status == 'Open' && c.Type == 'Inventory' && c.RecordTypeId == caseInventoryRecordTypeId && c.Contract__c != null){
                newInventoryCasesByContractId .put(c.Contract__c,c);
                CaseContract__c caseContract = new CaseContract__c();
                caseContract.Contract__c = c.Contract__c;
                caseContract.Case__c = c.Id;
                insertCaseContractAndAsset.add(caseContract);
            }
        }
        List<Asset__c> assetList = [SELECT Id,Contract_Number__c FROM Asset__c where Contract_Number__c IN : newInventoryCasesByContractId.Keyset()];
        for(Asset__c ast : assetList)
        {
            for(Case cs : newCasesinv)
            {
                if(newInventoryCasesByContractId.Containskey(cs.Contract__c) && newInventoryCasesByContractId.Containskey(ast.Contract_Number__c))
                {
                    system.debug('cs.Id==>'+cs.Id+'ast.Id'+ast.Id);
                    CaseAssets__c caseAsset = new CaseAssets__c();
                    caseAsset.Case__c = cs.Id;
                    caseAsset.Asset__c = ast.Id;
                    insertCaseContractAndAsset.add(caseAsset);
                }
            }
        }
        if(insertCaseContractAndAsset.size() > 0)
        {
            TriggerBase.bypass('Case');
            Insert insertCaseContractAndAsset;
            TriggerBase.clearBypass('Case');
        }
    }
    
}