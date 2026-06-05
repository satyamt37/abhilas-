@IsTest
public class THelper_Case_CreditAppCreator_UT {
    @testSetup
    private static void testSetup() {
        //Custom setting to enable/disable the old framework is inserted
        insert new ENABLE_TRIGGERS__c(Disable__c = true, Name='CaseTrigger_New');
        insert new ENABLE_TRIGGERS__c(Disable__c = true, Name='CaseTrigger');
        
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
        //Pre-existing case to relate with an contact
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Credit to Cash');
        casesSetup.add(case1);
        TriggerBase.bypass('Case');
        insert casesSetup;
    }

    @IsTest
    public static void afterInsertTestCloseCase() {

        Test.startTest();        
        List<Case> newCases = [SELECT Id, type, AccountId, Approved_Credit__c, Business_Division__c, Country__c, CS_Transaction_ID__c, CurrencyISOCode, Customer_Request_Open_Date__c, 
                                        Dealer_Name__c, First_Credit_Decision_Date__c, First_Interaction_Date__c, FPD_Division__c, FPD_Office__c, FPD_Department__c,
                                        Opportunity__c, Origination_System__c, OwnerId, RecordTypeId, RM_Approval_Level_Required__c, RM_Customer_Type__c,
                                        RM_Requested_Amount__c, RM_Total_Potential_Exposure__c, Subject, Transaction_Status__c FROM Case WHERE Subject = 'case1' and type='Credit to Cash'];        
        THelper_Case_CreditAppCreator helper = new THelper_Case_CreditAppCreator();
        THelper_Case_CreditAppCreator.closeCase = true;
        helper.AfterInsert(newCases);
        Test.stopTest();      

        List<Case> cases = [SELECT Id, type, Subject, status FROM Case WHERE Subject = 'case1'];        
        Assert.isTrue(cases.size()==2);
        boolean creditToCashProcessed=false;
        boolean creditApplicationProcessed = false;
        for (Case item : cases) {
            //Should have only one case1 with Credit to cash type
            if(item.Subject=='case1' && item.type=='Credit to Cash'){
                //if one record already was processed Assert fails
                if(!creditToCashProcessed){
                    creditToCashProcessed=true;
                    continue;
                }               
                
            }else if(item.Subject=='case1' && item.type=='Credit Application' && item.status=='Closed'){
                //Should have only one case1 with Credit Application type
                //if one record already was processed Assert fails
                if(!creditApplicationProcessed){
                    creditApplicationProcessed=true;
                    continue;
                }               
            }else{
                //if there is some different record assert fails
                Assert.isTrue(false);
            }
        }  
        Assert.isTrue(creditToCashProcessed);
        Assert.isTrue(creditApplicationProcessed);
    }

    @IsTest
    public static void afterInsertTest() {

        Test.startTest();        
        List<Case> newCases = [SELECT Id, type, AccountId, Approved_Credit__c, Business_Division__c, Country__c, CS_Transaction_ID__c, CurrencyISOCode, Customer_Request_Open_Date__c, 
                                        Dealer_Name__c, First_Credit_Decision_Date__c, First_Interaction_Date__c, FPD_Division__c, FPD_Office__c, FPD_Department__c,
                                        Opportunity__c, Origination_System__c, OwnerId, RecordTypeId, RM_Approval_Level_Required__c, RM_Customer_Type__c,
                                        RM_Requested_Amount__c, RM_Total_Potential_Exposure__c, Subject, Transaction_Status__c FROM Case WHERE Subject = 'case1' and type='Credit to Cash'];        
        THelper_Case_CreditAppCreator helper = new THelper_Case_CreditAppCreator();
        helper.AfterInsert(newCases);
        Test.stopTest();      

        List<Case> cases = [SELECT Id, type, Subject FROM Case WHERE Subject = 'case1'];        
        Assert.isTrue(cases.size()==2);
        boolean creditToCashProcessed=false;
        boolean creditApplicationProcessed = false;
        for (Case item : cases) {
            //Should have only one case1 with Credit to cash type
            if(item.Subject=='case1' && item.type=='Credit to Cash'){
                //if one record already was processed Assert fails
                if(!creditToCashProcessed){
                    creditToCashProcessed=true;
                    continue;
                }               
                
            }else if(item.Subject=='case1' && item.type=='Credit Application'){
                //Should have only one case1 with Credit Application type
                //if one record already was processed Assert fails
                if(!creditApplicationProcessed){
                    creditApplicationProcessed=true;
                    continue;
                }               
            }else{
                //if there is some different record assert fails
                Assert.isTrue(false);
            }
        }  
        Assert.isTrue(creditToCashProcessed);
        Assert.isTrue(creditApplicationProcessed);
    }
}