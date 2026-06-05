@IsTest
public class THelper_Case_ClosedCaseUpdateChecker_UT {        

    @IsTest
    public static void afterInsertTest() {
        Profile adminProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Integration User' LIMIT 1];
        
     	User usr = new User(LastName = 'Test',
                           FirstName='User',
                           Alias = 'TEST',
                           Email = 'test.user@asdf.com',
                           Username = 'test.user@asdf.com',
                           ProfileId = adminProfileId.id,
                           TimeZoneSidKey = 'GMT',
                           LanguageLocaleKey = 'en_US',
                           EmailEncodingKey = 'UTF-8',
                           LocaleSidKey = 'en_US',
                           Country__c='US',
                           FPD_Office__c='NABC',
                           Business_Division__c='Legal'
                           );
        insert usr;
        System.runAs(usr){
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
            //Pre-existing case for create CaseContract__c record
            Case case1 = new Case(subject='case1', AccountId=account1.id, status='Closed', recordTypeID=endOfTermRecordTypeID, Type='Option Resolution', Contract__c=contract1.id);
            casesSetup.add(case1);
            insert casesSetup;
            
            
            Test.startTest();
            case1=[SELECT id, isClosed, status, Current_Contracts__c, type FROM Case WHERE subject='case1'];
            List<Case> oldCases = new List<Case>();
            oldCases.add(case1);
            List<Case> newCases = new List<Case>();
            Case newCase = case1.clone(true,true,true,true);
            newCase.Subject='changed';
            newCases.add(newCase);
            //Calling Helper Directly
            THelper_Case_ClosedCaseUpdateChecker helper = new THelper_Case_ClosedCaseUpdateChecker();
            helper.afterUpdate(newCases,oldCases);
            Assert.isFalse(newCase.getErrors().isEmpty());
            Assert.isTrue(newCase.getErrors().get(0).getMessage().contains('Cannot modify a closed case. You must re-open the case.'));
            Test.stopTest(); 

        }        
              
    }
}