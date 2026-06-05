@isTest
public class GC_CA_CCA_TaxLetterHandlerTest {
    
    @TestSetup
    static void createData() {
        GP_Properties__c prop = new GP_Properties__c();
        prop.Name = 'GC_CA_DOCAPI_Letter';
        prop.Long_Value__c = '/test';
        insert prop;
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '5614550028969260',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct1);
        insert accList;
        String username = 'a' + Math.random() + '@example.com';
        Profile p = [SELECT Id FROM profile WHERE Name ='FPD-Global Portal Manager Overage' LIMIT 1];
        Contact testContact1 = new Contact(LastName = 'Test1', AccountId = accList[0].Id);
        insert new List<Contact>{testContact1};
            User testUser1 = new User(Username = username,
                                      ContactId = testContact1.Id,
                                      ProfileId = p.Id,
                                      Alias = 'test123',
                                      Email = 'test12345@test.com',
                                      EmailEncodingKey = 'UTF-8',
                                      FederationIdentifier = username,
                                      LastName = 'McTesty1',
                                      CommunityNickname = 'test12345',
                                      TimeZoneSidKey = 'America/Los_Angeles',
                                      LocaleSidKey = 'en_US',
                                      LanguageLocaleKey = 'en_US',
                                      Portal_Country__c = 'US',
                                      Portal_Locale__c = 'en_US',
                                      Country__c = 'US');
        insert new List<User>{testUser1};
            }
    
    @isTest
    static void testTaxLetter() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = accList[0].Id;
        context.currentUser = usr;
        RestRequest req = new RestRequest();
        System.runAs(usr){
            GC_MCF_API_Utility.ApiResponse response;
            Test.startTest();
            Response = GC_CA_CCA_TaxLetterHandler.handle(req, context);
            System.assert(Response!=null);
        }
        Test.stopTest();
    }
    
    @isTest
    static void testTaxLetterInsufficientAccess() {
        Account acc = new Account();
        acc.Name = 'Test Acc';
        insert acc;
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = acc.Id;
        context.currentUser = usr;
        RestRequest req = new RestRequest();
        System.runAs(usr){
            GC_MCF_API_Utility.ApiResponse response;
            Test.startTest();
            Response = GC_CA_CCA_TaxLetterHandler.handle(req, context);
            System.assert(Response!=null);
        }
        Test.stopTest();
    }
}