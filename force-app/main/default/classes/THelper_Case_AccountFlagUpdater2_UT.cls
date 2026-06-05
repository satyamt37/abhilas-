@IsTest
public class THelper_Case_AccountFlagUpdater2_UT {
        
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
        //Pre-existing case to validate that the account's field Legal__c will be updated to true
        Case case2 = new Case(subject='case2', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Legal');
        casesSetup.add(case2);
        insert casesSetup;
    }

    @IsTest
    public static void afterInsertTest() {
        List<Case> cases = [Select id, Type, AccountId, Status from Case];
        THelper_Case_AccountFlagUpdater2 helper = new THelper_Case_AccountFlagUpdater2();
        helper.afterInsert(cases);
        Account relatedAccount = [SELECT id, Legal__c, Repossession__c FROM Account WHERE Name = 'Account1'];
        Assert.isTrue(relatedAccount.Legal__c);
        Assert.isTrue(relatedAccount.Repossession__c);
    }

    @IsTest
    public static void afterUpdateTest() {
        List<Case> cases = [Select id, Type, AccountId, Status from Case];
        THelper_Case_AccountFlagUpdater2 helper = new THelper_Case_AccountFlagUpdater2();
        helper.afterInsert(cases);
        Account relatedAccount = [SELECT id, Legal__c, Repossession__c FROM Account WHERE Name = 'Account1'];
        Assert.isTrue(relatedAccount.Legal__c);
        Assert.isTrue(relatedAccount.Repossession__c);
    }
}