@isTest
public class GC_CA_TaxInformationTest extends GC_CA_DomainLayer{
    private static final String testString = 'JVBERi0xLjcKCjEgMCBvYmogICUgZW50cnkgcG9pbnQKPDwKICAvVHlwZSAvQ2F0YWxvZwog' +
        'IC9QYWdlcyAyIDAgUgo+PgplbmRvYmoKCjIgMCBvYmoKPDwKICAvVHlwZSAvUGFnZXMKICAv' +
        'TWVkaWFCb3ggWyAwIDAgMjAwIDIwMCBdCiAgL0NvdW50IDEKICAvS2lkcyBbIDMgMCBSIF0K' +
        'Pj4KZW5kb2JqCgozIDAgb2JqCjw8CiAgL1R5cGUgL1BhZ2UKICAvUGFyZW50IDIgMCBSCiAg' +
        'L1Jlc291cmNlcyA8PAogICAgL0ZvbnQgPDwKICAgICAgL0YxIDQgMCBSIAogICAgPj4KICA+' +
        'PgogIC9Db250ZW50cyA1IDAgUgo+PgplbmRvYmoKCjQgMCBvYmoKPDwKICAvVHlwZSAvRm9u' +
        'dAogIC9TdWJ0eXBlIC9UeXBlMQogIC9CYXNlRm9udCAvVGltZXMtUm9tYW4KPj4KZW5kb2Jq' +
        'Cgo1IDAgb2JqICAlIHBhZ2UgY29udGVudAo8PAogIC9MZW5ndGggNDQKPj4Kc3RyZWFtCkJU' +
        'CjcwIDUwIFRECi9GMSAxMiBUZgooSGVsbG8sIHdvcmxkISkgVGoKRVQKZW5kc3RyZWFtCmVu' +
        'ZG9iagoKeHJlZgowIDYKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDEwIDAwMDAwIG4g' +
        'CjAwMDAwMDAwNzkgMDAwMDAgbiAKMDAwMDAwMDE3MyAwMDAwMCBuIAowMDAwMDAwMzAxIDAw' +
        'MDAwIG4gCjAwMDAwMDAzODAgMDAwMDAgbiAKdHJhaWxlcgo8PAogIC9TaXplIDYKICAvUm9v' +
        'dCAxIDAgUgo+PgpzdGFydHhyZWYKNDkyCiUlRU9G';
    @TestSetup
    static void setupTestData() {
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
        Invoice_Bill_Charges_Detail__c invoiceObj=new Invoice_Bill_Charges_Detail__c();
        invoiceObj.Open_Amount_TSYS__c=3;
        invoiceObj.Account__c=accList[0].Id;
        insert invoiceObj;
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
    static testMethod void testGetAccountData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            accountList = GC_CA_TaxInformation.getAccountData(accList[0].id);
            System.assert(accountList!=null);
        }
        Test.stopTest();
    }
    static testMethod void testGetTaxData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            String Response = GC_CA_TaxInformation.getTaxLetter(accList[0].id);
            System.assert(Response!=null);
        }
        Test.stopTest();
    }
    static testMethod void testGetAccountDataWithNullAccId() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            try{  
                accountList = GC_CA_TaxInformation.getAccountData(null);
                System.assert(accountList==null);
            }catch(Exception e){
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void testGetAccountDataWithEmptyAccId() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            try{  
                accountList = GC_CA_TaxInformation.getAccountData(' ');
                System.assert(accountList!=null);
            }catch(Exception e){
                System.debug(e);
            }
            Test.stopTest();
        }
    }
    static testMethod void testGetTaxDataWithEmptyAccount() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        //List<Account> accountList = new List<Account>();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            String Response = GC_CA_TaxInformation.getTaxLetter(' ');
            System.assert(Response!=null);
            Test.stopTest();
        }
    }
}