@IsTest
public class THelper_Case_ReopenedCaseConUpdate_UT {

    @testSetup
    private static void testSetup() { 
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

            TriggerBase.bypass('Case');
            List<Case> casesSetup = new List<Case>();
            //Pre-existing case for create CaseContract__c record
            Case case1 = new Case(subject='case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Repossession', Contract__c=contract1.id);
            casesSetup.add(case1);
            insert casesSetup;

            CaseContract__c caseContract = new CaseContract__c(case__c=case1.id, Contract__c=contract1.Id);
            insert caseContract;

            case1.Status='Closed';
            update case1;
            TriggerBase.clearBypass('Case');
        }
        
    }
        
    @IsTest
    public static void afterUpdateTest() {        
     	User usr = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(usr){   
            Test.startTest();
            Case case1 = [SELECT Id FROM Case WHERE subject='case1'];
            case1.Status='Open';
            update case1;
            Contract_c__c contract1 = [SELECT Id, Repossession__c FROM contract_c__c WHERE Name='01'];
            Assert.isTrue(contract1.Repossession__c);
            Test.stopTest(); 

        }    
    }

}