@IsTest
public class THelper_Case_ApproverUpdater_UT {
        
    @TestSetup
    static void makeData(){
        //Record type id for End_Of_term
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();       
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to validate that the account's field Repossession__c will be updated to true
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Repossession');
        casesSetup.add(case1);        
        insert casesSetup;
    }

    @IsTest
    public static void afterInsertTest() {
        Test.startTest();
        Case caseOld = [Select id, Type, AccountId, Status, Approval_Status__c from Case limit 1];
        Case caseNew = caseOld.clone(true, false, true, true);
        caseNew.Status='Pended';
        List<Case> newCases = new List<Case>();
        newCases.add(caseNew);
        List<Case> oldCases = new List<Case>();
        oldCases.add(caseOld);
        THelper_Case_ApproverUpdater helper = new THelper_Case_ApproverUpdater();
        helper.afterUpdate(newCases, oldCases);
        Test.stopTest();        
    }
}