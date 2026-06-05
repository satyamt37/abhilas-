@isTest
public class THelper_Case_KCPInfoUpdater_UT {
    @IsTest
    public static void AfterInsertTest() {
        User currentUser = [SELECT ID, FPD_Office__c, FPD_Division__c, Name FROM User WHERE ID = :UserInfo.getUserId() LIMIT 1];
            currentUser.Country__c = 'US'; 
			currentUser.FPD_Office__c = 'Support'; 
            currentUser.Business_Division__c = 'Contract Modifications';
        update(currentUser);
        Test.startTest(); 
        Id caseModificationRecordTypeID = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Customer Services').getRecordTypeId();
               
        List<Account> accountsToCreate = new List<Account>();
        Account account1 = new Account(name='Account1');
        insert account1;
        
        List<Case> casesSetup = new List<Case>();
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=caseModificationRecordTypeID, Type='Contract Modification',Enforce_Validation_Rules__c=false);
        casesSetup.add(case1);
        Case case2 = new Case(subject='case2', AccountId=account1.id, status='Open', recordTypeID=caseModificationRecordTypeID, Type='Other',Enforce_Validation_Rules__c=false);
        casesSetup.add(case2);
        
        insert casesSetup;
        system.runAs(currentUser){
            case1 = [SELECT Id, FPD_Division__c, FPD_Office__c,Type, FPD_Department__c FROM Case WHERE Type ='Contract Modification'];
            if(case1.Type == 'Contract Modification'){
                System.assertEquals('Nth Am',case1.FPD_Division__c);
                System.assertEquals('Contract Modifications', case1.FPD_Department__c);
                System.assertEquals('Support',case1.FPD_Office__c);
            }
        }
        Test.stopTest();                
    }

}