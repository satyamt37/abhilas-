@IsTest
public class THelper_Case_CreditToCashCloseChecker_UT {
    
    @IsTest
    public static void afterUpdateTest() {
        //Custom setting to enable/disable the old framework is inserted
        insert new ENABLE_TRIGGERS__c(Disable__c = false, Name='CaseTrigger_New');
        insert new ENABLE_TRIGGERS__c(Disable__c = false, Name='CaseTrigger');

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
            //Case to close
            Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Credit to Cash');
            casesSetup.add(case1);
            
            insert casesSetup;
            String errorMessage='';
            Test.startTest();        
            try {
                Case caseToclose = [SELECT Id, type, Subject FROM Case WHERE Subject = 'case1' and Type='Credit to Cash'];
                caseToclose.status='Closed';
                update caseToclose;
            }
            catch (Exception ex) {
                system.debug(ex.getMessage());
                errorMessage=ex.getMessage();
            }
            Assert.isTrue(errorMessage.contains('Cannot close a Credit to Cash case that is related to an open Credit Application, Doc Prep, or Funding case.'));
            Test.stopTest();    
        }  
    }

}