@IsTest
public class THelper_Case_AccCollxnStatusUpdater_UT {
    @TestSetup
    static void makeData(){
        //Record type id for collections
        String collectionsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Collections').getRecordTypeId();
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to validate that an account related with an open case throws an error
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        casesSetup.add(case1);
        //Pre-existing case to validate that an option Resolution contract related with an open case throws an error
        Case case2 = new Case(subject='Case2', AccountId=account1.id, status='Open', recordTypeID=collectionsRecordTypeID, Type='Collections');
        casesSetup.add(case2);

        insert casesSetup;
    }
    
    @IsTest
    public static void afterInsertTest() {
        
        List<Case> cases = [Select id, Type, AccountId from Case];
        THelper_Case_AccountCollxnStatusUpdater helper = new THelper_Case_AccountCollxnStatusUpdater();
        helper.afterInsert(cases);
        Account relatedAccount = [SELECT id, Is_Collection_Case_Open__c FROM Account WHERE Name = 'Account1'];
        Assert.isTrue(relatedAccount.Is_Collection_Case_Open__c);
    }

    
}