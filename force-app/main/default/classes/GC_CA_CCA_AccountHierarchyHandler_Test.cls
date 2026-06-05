@isTest
public class GC_CA_CCA_AccountHierarchyHandler_Test {
    @testSetup
    static void setup() {
        
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        Profile p2 = [SELECT Id FROM Profile WHERE Name ='Standard User' LIMIT 1];
        String uniqueVal = String.valueOf(DateTime.now().getTime());
        
        User testUser = new User(
            Alias = 'testUser', 
            Email = 'gc_test@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', 
            UserName = 'gc_test' + uniqueVal + '@testorg.com',
            FederationIdentifier = 'fedId_' + uniqueVal 
        );
        insert testUser;
        User testUser2 = new User(
            Alias = 'stdUser', 
            Email = 'stdUser@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing 2', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
             ProfileId = p2.Id,
            TimeZoneSidKey = 'America/Los_Angeles', 
            UserName = 'stdUser' + uniqueVal + '@testorg.com',
            FederationIdentifier = 'fedId__' + uniqueVal 
        );
        insert testUser2;
        //insert accounts 
        Account a = new Account();
        a.Name = 'Test Parent Account';
        insert a;
        Account a1 = new Account();
        a1.Name = 'Test Child Account 1';
        a1.ParentId = a.Id;
        Account a2 = new Account();
        a2.Name = 'Test Child Account 2';
        a2.ParentId = a.Id;
        insert a1;
        insert a2;
        Account a3 = new Account();
        a3.Name = 'Test Nested Child Account';
        a3.ParentId = a2.Id;
        a3.AccountNumber = '12335';
        a3.Account_Classification_TSYS__c = 'Test Classification';
        a3.Last_Payment_Date_AFI_TSYS__c = date.today();
        a3.Credit_Limit__c = 1000000;
        a3.Outstanding_Balance__c = 0;
        insert a3;
    }
    
    @IsTest
    static void testHierarchy() {
        Account testAcc = [select id from Account where name = 'Test Parent Account'];
        User testUser = [SELECT Id FROM User WHERE LastName = 'Testing' LIMIT 1];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = testUser;
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response;
        RestRequest req = new RestRequest();
        System.runAs(testUser) {
            response = GC_CA_CCA_AccountHierarchyHandler.handle(req, context);
        }
        Test.stopTest();
        System.assertNotEquals(null, response, 'The response should not be null.');
    }
    
    @IsTest
    static void testHierarchyInsufficientAccess() {
        Account testAcc = [select id from Account where name = 'Test Parent Account'];
        User testUser = [SELECT Id FROM User WHERE LastName = 'Testing 2' LIMIT 1];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = testUser;
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response;
        RestRequest req = new RestRequest();
        System.runAs(testUser) {
            response = GC_CA_CCA_AccountHierarchyHandler.handle(req, context);
        }
        Test.stopTest();
        System.assertNotEquals(null, response, 'The response should not be null.');
    }
}