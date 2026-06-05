@IsTest
public class THelper_Case_AccountFlagUpdater_UT {
        
    @TestSetup
    static void makeData(){
        //Record type id for End_Of_term
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();       
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to validate that the account's fields Bankruptcy_Case_Open__c and Default_Flag__c will be updated to true
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Default', Sub_Status__c='Conditioned', Sub_Type__c='Bankruptcy');
        casesSetup.add(case1);
        //Pre-existing case to validate that the account's field Legal_Action_Case_Open__c will be updated to true
        Case case2 = new Case(subject='case2', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Legal Action', Sub_Status__c='Conditioned', Sub_Type__c='Bankruptcy');
        casesSetup.add(case2);
        //Pre-existing case to validate that the account's field Mod_Flag__c will be updated to true
        Case case3 = new Case(subject='case3', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Contract Modification', Sub_Status__c='Conditioned', Sub_Type__c='Bankruptcy');
        casesSetup.add(case3);
        //Pre-existing case to validate that the account's field Repossession__c will be updated to true
        Case case4 = new Case(subject='case4', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Repossession', Sub_Status__c='Conditioned', Sub_Type__c='Bankruptcy');
        casesSetup.add(case4);
        //Pre-existing case to validate that the account's field Unapplied_Suspense__c will be updated to true
        Case case5 = new Case(subject='case5', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Unapplied Suspense Item', Sub_Status__c='Conditioned', Sub_Type__c='Bankruptcy');
        casesSetup.add(case5);
        insert casesSetup;
    }

    @IsTest
    public static void afterInsertTest() {
        List<Case> cases = [Select id, Type, AccountId from Case];
        THelper_Case_AccountFlagUpdater helper = new THelper_Case_AccountFlagUpdater();
        helper.afterInsert(cases);
        Account relatedAccount = [SELECT id, Bankruptcy_Case_Open__c, Default_Flag__c, Legal_Action_Case_Open__c, Mod_Flag__c, Repossession__c, Unapplied_Suspense__c FROM Account WHERE Name = 'Account1'];
        Assert.isTrue(relatedAccount.Bankruptcy_Case_Open__c);
        Assert.isTrue(relatedAccount.Default_Flag__c);
        Assert.isTrue(relatedAccount.Legal_Action_Case_Open__c);
        Assert.isTrue(relatedAccount.Mod_Flag__c);
        Assert.isTrue(relatedAccount.Repossession__c);
        Assert.isTrue(relatedAccount.Unapplied_Suspense__c);
    }
}