@IsTest
public class THelper_Case_PastDueContractUpdater_UT {
        
    @IsTest
    public static void afterInsertTest() {

        User currentUser = [SELECT ID, FPD_Office__c, FPD_Division__c, Name FROM User WHERE ID = :UserInfo.getUserId() LIMIT 1];
        
        Test.startTest();    
        //Record type id for NABC_Origination
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();       
        //Record type id for Dealer_Account_Type
        String dealerRecordTypeID = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case and credit app customer name
        Account account1 = new Account(name='Account1');
        accountsToCreate.add(account1);

        //Account to relate with credit app dealer name
        Account account2 = new Account(name='Account2', recordTypeID = dealerRecordTypeID);
        accountsToCreate.add(account2);
        
        insert accountsToCreate;

        Date dueDate = Date.newInstance(Date.today().year(), Date.today().month(), Date.today().day());

        //Contract for relate with pre-existing case
        contract_c__c contract1 = new contract_c__c(Name='01', Account__c=account1.Id, Reportable_Collection_Status__c='Past Due', Active_Assets__c=1,
                                                    Next_Due_Date__c=dueDate,
                                                    Balance_Remaining__c=5000,Past_Due_Total__c=4000, Collection_Case_Open__c=false);
        insert contract1;

        List<Case> casesSetup = new List<Case>();
        //pre-existing case to test
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Collections');
        casesSetup.add(case1);
        
        insert casesSetup;  
        
        case1 = [SELECT Id, AccountId, Dealer_Name__c, Prospect__c FROM Case WHERE subject='Case1'];
        contract1 = [SELECT Id, Collection_Case_Open__c, Active_Assets__c, Balance_Remaining__c FROM Contract_c__c WHERE Name='01'];
        CaseContract__c caseContract = [SELECT Id, Active_Assets__c, Balance_Remaining__c FROM CaseContract__c WHERE Case__c = :case1.Id];

        Assert.isTrue(caseContract.Active_Assets__c == contract1.Active_Assets__c);
        Assert.isTrue(caseContract.Balance_Remaining__c == contract1.Balance_Remaining__c);
        Assert.isTrue(contract1.Collection_Case_Open__c == true);
        
        Test.stopTest();    
    }

}