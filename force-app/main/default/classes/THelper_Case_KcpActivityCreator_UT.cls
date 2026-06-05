@IsTest
public class THelper_Case_KcpActivityCreator_UT {
    @testSetup
    private static void testSetup() {
        KCP_Activity_Plan__c kcpPlan = new KCP_Activity_Plan__c(Case_Type__c='Country Proposals');
        insert kcpPlan;
        List<Plan_Activities__c> planActivities = new List<Plan_Activities__c>();
        Plan_Activities__c planActivity = new Plan_Activities__c(Name='Plan1', Activity_Name__c='Analyst Activity', 
                                                                    Activity_Description__c='Description', Activity_Sequence__c=12345, Activity_Type__c='Type 1',
                                                                    KCP_Activity_Plan__c = kcpPlan.id);
        planActivities.add(planActivity);
        insert planActivities;        
    }
    
    @IsTest
    public static void afterInsertTest() {
        
        Test.startTest();    
        //Record type id for NABC_Origination
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('NABC_Origination').getRecordTypeId();       
            
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        //Contract for relate with pre-existing case
        contract_c__c contract1 = new contract_c__c(Name='01');
        insert contract1;

        List<Case> casesSetup = new List<Case>();
        //pre-existing case to test
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Country Proposals');
        casesSetup.add(case1);
        
        insert casesSetup;  
        
        try {
            KCP_Activities__c activityCreated=[SELECT Id FROM KCP_Activities__c LIMIT 1];
        }
        catch (Exception ex) {
            Assert.isTrue(false);
        }
        Assert.isTrue(true);
        
        Test.stopTest();    
    }

}