@IsTest 
public class GC_CVA_Account_Summary_Contoller_Test {
    
    @testSetup
    static void setupTestData(){
        GC_TestUtil.createTestDataCountry();

        GC_TestUtil.createGPProperties();

        //create test account 
        Account acc = GC_TestUtil.createTestAccount('Unison_Customer_Account_Type');

        //create test user
        User user = GC_TestUtil.createUser(acc);

        System.runAs(user){
            Account acc1 = GC_TestUtil.createTestAccount('Unison_Customer_Account_Type');
            Contract_c__c contract = GC_TestUtil.createContract(acc1);
            Id contractrecordtype = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
            contract.RecordTypeId = contractrecordtype;
            update contract;
        }


        GC_TestUtil.createTetsGPCountrySettings();
        
    }
    
    @IsTest
    static void testgetAccountDetails(){
        Account testAccount = [Select id from Account limit 1];

        User testUSer = [Select Id, ContactId from user where AccountId =: testAccount.Id limit 1];     

        System.runAs(testUSer){
            Account acc2 = GC_TestUtil.createAccount('Sort Account','Unison_Customer_Account_Type');
            insert acc2;
            Contract_c__c contract = GC_TestUtil.createContract(acc2);
            
             Account acc3 = GC_TestUtil.createAccount('Tummy Account', 'Unison_Customer_Account_Type');
            insert acc3;
            Contract_c__c contract1 = GC_TestUtil.createContract(acc3);
            
            AccountContactRelation acr = new AccountContactRelation(
                AccountId = acc2.Id,
                ContactId = testUSer.ContactId
            );
            insert acr;
            
            AccountContactRelation acr1 = new AccountContactRelation(
                AccountId = acc3.Id,
                ContactId = testUSer.ContactId
            );
            insert acr1;
            
            Id contractrecordtype = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
            contract.RecordTypeId = contractrecordtype;
            update contract;
            
            contract1.RecordTypeId = contractrecordtype;
            update contract1;

            List<GC_CVA_Account_Summary_Contoller.accountWrap> accwraplist = GC_CVA_Account_Summary_Contoller.getAccountDetails();
            System.assert(true,accwraplist.size()>0);
        }
    }
}