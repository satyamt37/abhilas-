@IsTest
public class THelper_Case_CollectionsCaseLimiter_UT {
        
    @TestSetup
    static void makeData(){
        //Record type id for collections
        String collectionsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Collections').getRecordTypeId();
        //Record type id for End_Of_term
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();
        //Record type id for Portfolio_Management
        String portfolioRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        //Account for use in test
        Account account2 = new Account(name='Account2');
        accountsToCreate.add(account2);        
        insert accountsToCreate;

        //Contract for relate with pre-existing case
        contract_c__c contract1 = new contract_c__c(Name='01');
        insert contract1;

        //Contract for use in test
        contract_c__c contract2 = new contract_c__c(Name='02');
        insert contract2;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to validate that an account related with an open case throws an error
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        casesSetup.add(case1);
        //Pre-existing case to validate that an option Resolution contract related with an open case throws an error
        Case case2 = new Case(subject='Case2', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contract1.Id);
        casesSetup.add(case2);
        //Pre-existing case to validate that an Inventory contract related with an open case throws an error
        Case case3 = new Case(subject='case3', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Inventory', Contract__c=contract1.Id);
        casesSetup.add(case3);

        //Cases for tests over after insert methods
        Case case4 = new Case(subject='Case4', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contract1.id);
        casesSetup.add(case4);
        Case case5 = new Case(subject='Case5', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contract1.id);
        casesSetup.add(case5);
        Case case6 = new Case(subject='Case6', AccountId=account1.id, status='Open', recordTypeID=portfolioRecordTypeID, Type='Inventory', Contract__c=contract1.id);
        casesSetup.add(case6);
        Case case7 = new Case(subject='Case7', AccountId=account1.id, status='Open', recordTypeID=portfolioRecordTypeID, Type='Inventory', Contract__c=contract1.id);
        casesSetup.add(case7);       

        insert casesSetup;

        Asset__c assetTest = new Asset__c(Contract_Number__c=contract1.ID);
        insert assetTest;
    }

    @IsTest
    public static void limitObjectsTest() {

        //Record type id for collections
        String collectionsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Collections').getRecordTypeId();

        Account accountTest = [Select ID From Account Where Name='Account2'];
        //The case related with this account should throw an exception
        Account accountTestFail = [Select ID From Account Where Name='Account1'];

        List<Case> newCases = new List<Case>();
        Case case2 = new Case(subject='Case2', AccountId=accountTest.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        newCases.add(case2);
        Case case3 = new Case(subject='Case3', AccountId=accountTest.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        newCases.add(case3);
        Case case4 = new Case(subject='Case4', AccountId=accountTestFail.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        newCases.add(case4);

        THelper_Case_CollectionsCaseLimiter thelper = new THelper_Case_CollectionsCaseLimiter();
        thelper.beforeInsert(newCases);
        //Case 2 should not have errors
        Assert.isTrue(case2.getErrors().isEmpty());
        //Case 3 should not have errors
        Assert.isTrue(case3.getErrors().isEmpty());
        //Case 4 should have errors
        Assert.isFalse(case4.getErrors().isEmpty());
    }   

    @IsTest
    public static void checkForOpenEndofTermCaseTest() {

        //Record type id for collections
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();

        //Account for test
        Account accountTest = [Select ID From Account Where Name='Account2'];
        //The case related with this account should throw an exception
        Account accountTestFail = [Select ID From Account Where Name='Account1'];

        //Contract related with pre existing case
        contract_c__c contractTestFail = [Select ID from contract_c__c where Name='01'];
        //Contract for test  
        contract_c__c contractTest = [Select ID from contract_c__c where Name='02'];

        List<Case> newCases = new List<Case>();
        Case case2 = new Case(subject='Case2', AccountId=accountTest.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contractTest.id);
        newCases.add(case2);
        Case case3 = new Case(subject='Case3', AccountId=accountTest.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contractTest.id);
        newCases.add(case3);
        Case case4 = new Case(subject='Case4', AccountId=accountTest.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contractTestFail.id);
        newCases.add(case4);

        THelper_Case_CollectionsCaseLimiter.checkForOpenEndofTermCase(newCases);
        //All cases should have errors added
        Assert.isFalse(case2.getErrors().isEmpty());
        Assert.isFalse(case3.getErrors().isEmpty());
        Assert.isFalse(case4.getErrors().isEmpty());
    }

    @IsTest
    public static void checkForOpenInventoryCaseTest() {
        //Record type id for Portfolio_Management
        String portfolioRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Portfolio_Management').getRecordTypeId();

        //Account for test
        Account accountTest = [Select ID From Account Where Name='Account2'];
        //The case related with this account should throw an exception
        Account accountTestFail = [Select ID From Account Where Name='Account1'];

        //Contract related with pre existing case
        contract_c__c contractTestFail = [Select ID from contract_c__c where Name='01'];
        //Contract for test  
        contract_c__c contractTest = [Select ID from contract_c__c where Name='02'];

        List<Case> newCases = new List<Case>();
        Case case2 = new Case(subject='Case2', AccountId=accountTest.id, status='Open', recordTypeID=portfolioRecordTypeID, Type='Option Resolution', Contract__c=contractTest.id);
        newCases.add(case2);
        Case case3 = new Case(subject='Case3', AccountId=accountTest.id, status='Open', recordTypeID=portfolioRecordTypeID, Type='Option Resolution', Contract__c=contractTest.id);
        newCases.add(case3);
        Case case4 = new Case(subject='Case4', AccountId=accountTest.id, status='Open', recordTypeID=portfolioRecordTypeID, Type='Option Resolution', Contract__c=contractTestFail.id);
        newCases.add(case4);

        THelper_Case_CollectionsCaseLimiter.checkForOpenEndofTermCase(newCases);
        //All cases should have errors added
        Assert.isFalse(case2.getErrors().isEmpty());
        Assert.isFalse(case3.getErrors().isEmpty());
        Assert.isFalse(case4.getErrors().isEmpty());
    }

    @IsTest
    public static void insertCaseContractAndAssetRecordsTest() {
        List<Case> cases = [Select id, Status, Type, RecordTypeId, contract__c FROM Case where Subject IN ('Case4','Case5')];
        List<ID> casesId = new List<ID>();
        for (Case item : cases) {
            casesId.add(item.Id);
        }
        
        THelper_Case_CollectionsCaseLimiter.insertCaseContractAndAssetRecords(cases);
        
        List<CaseContract__c> caseContracts = [Select id from CaseContract__c where case__c IN :casesId];
        Assert.isTrue(caseContracts.size()>=2);
        List<CaseAssets__c> caseAssets = [Select id from CaseAssets__c where case__c IN :casesId];
        Assert.isTrue(caseAssets.size()>=2);

    }

    @IsTest
    public static void insertCaseContractAndAssetRecordsforInventoryTest() {
        List<Case> cases = [Select id, Status, Type, RecordTypeId, contract__c FROM Case where Subject IN ('Case6','Case7')];
        List<ID> casesId = new List<ID>();
        for (Case item : cases) {
            casesId.add(item.Id);
        }
        
        THelper_Case_CollectionsCaseLimiter.insertCaseContractAndAssetRecordsforInventory(cases);
        
        List<CaseContract__c> caseContracts = [Select id from CaseContract__c where case__c IN :casesId];
        Assert.isTrue(caseContracts.size()>=2);
        List<CaseAssets__c> caseAssets = [Select id from CaseAssets__c where case__c IN :casesId];
        Assert.isTrue(caseAssets.size()>=2);

    }
}