@IsTest
public class THelper_Case_ContractFlagUpdater_UT {
        
    @TestSetup
    static void makeData(){
        //Record type id for End_Of_term
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();       
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        //Contract for relate with pre-existing case
        contract_c__c contract1 = new contract_c__c(Name='01');
        insert contract1;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to relate with a contract
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Contract Modification');
        casesSetup.add(case1);
        //Pre-existing case to relate with a contract
        Case case2 = new Case(subject='case2', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Default');
        casesSetup.add(case2);
        //Pre-existing case to relate with a contract
        Case case3 = new Case(subject='case3', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Legal Action');
        casesSetup.add(case3);
        //Pre-existing case to relate with a contract
        Case case4 = new Case(subject='case4', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Repossession');
        casesSetup.add(case4);    
        //Pre-existing case to relate with a contract
        Case case5 = new Case(subject='case5', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Unapplied Suspense Item');
        casesSetup.add(case5);
        insert casesSetup;
    }

    @IsTest
    public static void afterInsertModflagTest() {
        Case caseContractModification = [SELECT Id FROM Case WHERE subject='Case1' LIMIT 1];
        contract_c__c contract = [SELECT Id FROM contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = new CaseContract__c();
        caseContract.case__c=caseContractModification.Id;
        caseContract.Contract__c=contract.Id;
        insert caseContract;

        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        THelper_Case_ContractFlagUpdater helper = new THelper_Case_ContractFlagUpdater();
        //Old list is not used by the helper
        helper.afterUpdate(cases, cases);

        contract = [SELECT id, Mod_Flag__c FROM contract_c__c WHERE Name='01' LIMIT 1];
        Assert.isTrue(contract.Mod_Flag__c);       

        Test.stopTest();        
              
    }

    @IsTest
    public static void afterInsertDefaultFlagTest() {
        Case caseContractModification = [SELECT Id FROM Case WHERE subject='case2' LIMIT 1];
        contract_c__c contract = [SELECT Id FROM contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = new CaseContract__c();
        caseContract.case__c=caseContractModification.Id;
        caseContract.Contract__c=contract.Id;
        insert caseContract;

        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        THelper_Case_ContractFlagUpdater helper = new THelper_Case_ContractFlagUpdater();
        //Old list is not used by the helper
        helper.afterUpdate(cases, cases);

        contract = [SELECT id, Default_Flag__c FROM contract_c__c WHERE Name='01' LIMIT 1];
        Assert.isTrue(contract.Default_Flag__c);

        Test.stopTest();        
              
    }

    @IsTest
    public static void afterInsertLegalFlagTest() {
        Case caseContractModification = [SELECT Id FROM Case WHERE subject='case3' LIMIT 1];
        contract_c__c contract = [SELECT Id FROM contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = new CaseContract__c();
        caseContract.case__c=caseContractModification.Id;
        caseContract.Contract__c=contract.Id;
        insert caseContract;

        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        THelper_Case_ContractFlagUpdater helper = new THelper_Case_ContractFlagUpdater();
        //Old list is not used by the helper
        helper.afterUpdate(cases, cases);

        contract = [SELECT id, Legal_Case_Open__c FROM contract_c__c WHERE Name='01' LIMIT 1];
        Assert.isTrue(contract.Legal_Case_Open__c);
        Test.stopTest();        
              
    }

    @IsTest
    public static void afterInsertRepossessionFlagTest() {
        Case caseContractModification = [SELECT Id FROM Case WHERE subject='case4' LIMIT 1];
        contract_c__c contract = [SELECT Id FROM contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = new CaseContract__c();
        caseContract.case__c=caseContractModification.Id;
        caseContract.Contract__c=contract.Id;
        insert caseContract;

        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        THelper_Case_ContractFlagUpdater helper = new THelper_Case_ContractFlagUpdater();
        //Old list is not used by the helper
        helper.afterUpdate(cases, cases);

        contract = [SELECT id, Repossession__c, Repo_Case_Open__c FROM contract_c__c WHERE Name='01' LIMIT 1];
        Assert.isTrue(contract.Repossession__c);
        Assert.isTrue(contract.Repo_Case_Open__c);

        Test.stopTest();        
              
    }

    @IsTest
    public static void afterInsertUnappliedFlagTest() {
        Case caseContractModification = [SELECT Id FROM Case WHERE subject='case5' LIMIT 1];
        contract_c__c contract = [SELECT Id FROM contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = new CaseContract__c();
        caseContract.case__c=caseContractModification.Id;
        caseContract.Contract__c=contract.Id;
        insert caseContract;

        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        THelper_Case_ContractFlagUpdater helper = new THelper_Case_ContractFlagUpdater();
        //Old list is not used by the helper
        helper.afterUpdate(cases, cases);

        contract = [SELECT id, Unapplied_Suspense__c FROM contract_c__c WHERE Name='01' LIMIT 1];
        Assert.isTrue(contract.Unapplied_Suspense__c);       

        Test.stopTest();        
              
    }
}