@isTest
public class GC_CA_AccountTaxInformationTest {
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
            SIC_Code__c = 'IBU',
            CurrencyIsoCode = 'USD',
            Prior_Interest_Charged_YTD__c =123.45,
            Prior_Interest_Charges_Paid_YTD__c=12.46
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
                                      LastName = 'McTesty1',
                                      CommunityNickname = 'test12345',
                                      TimeZoneSidKey = 'America/Los_Angeles',
                                      LocaleSidKey = 'en_US',
                                      FederationIdentifier = username,
                                      LanguageLocaleKey = 'en_US',
                                      Portal_Country__c = 'US',
                                      Portal_Locale__c = 'en_US',
                                      Country__c = 'US');
        insert new List<User>{testUser1};
            GP_TestData.addPortalManagerOverageIDForTests();    
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        
        Contact contactInternal = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com'
        );
        insert contactInternal;
        
        User userInternal = new User(
            ContactId = contactInternal.Id,
            Username = 'fpdportaltest1112@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'CustomerPortal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'US', 
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US'
        );
        insert userInternal;
         User internalUser = new User();
        internalUser.Username = ' internalUser@cat.com';
        internalUser.Email = 'internalUser@cat.com';
                internalUser.FederationIdentifier = 'internalUser@cat.com';
                internalUser.FirstName = 'Standard';
                internalUser.LastName = 'User';
                internalUser.Alias = 'stdtestt';
                internalUser.CommunityNickname = 'internalUser@cat.com';
                internalUser.ProfileID = [Select id from Profile WHERE Name = 'OEBS Standard Users' limit 1].id;
                internalUser.FPD_Division__c = 'FPD';
                internalUser.LocaleSidKey = 'zh_CN';
                internalUser.LanguageLocaleKey = 'zh_CN';
                internalUser.TimeZoneSidKey = 'America/Los_Angeles';
                internalUser.EmailEncodingKey='UTF-8';
                internalUser.Country__c = 'United States';
                internalUser.Portal_Country__c ='US';
                internalUser.Portal_Locale__c ='en_US';
        insert internalUser;
        //List<Account> accountList = new List<Account>();
        GP_Properties__c prop = new GP_Properties__c();
        prop.Name = 'GC_CA_DOCAPI_Letter';
        prop.Long_Value__c = '/test';
        insert prop;
    }
    static testMethod void testGetAccountDataWithpdf() {
        Account accList=[Select Name,AccountNumber,Available_Credit__c,CurrencyIsoCode,CCAN__c,
                         BillingStreet,BillingCity,BillingState,BillingPostalCode,
                         BillingCountry,Prior_Interest_Charged_YTD__c,Prior_Interest_Charges_Paid_YTD__c,
                         Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        GC_CA_AccountTaxInformation taxInfo = new GC_CA_AccountTaxInformation();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            try{  
                String docId =  taxInfo.getTaxInfoLetter('AU - Cat Card - Statement Letter',accList);
                //taxInfo.generatePdfurl(docId);
                System.assert(docId!=null);
            }catch(Exception e){
                System.debug(e);
            }
            Test.stopTest();
        }
    }
    static testMethod void testGetAccountDataWithpdfNull() {
        Account accList=[Select Name,AccountNumber,Available_Credit__c,CurrencyIsoCode,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        GC_CA_AccountTaxInformation taxInfo = new GC_CA_AccountTaxInformation();
        User usr = [SELECT Id, Name FROM User WHERE Email = 'test12345@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            try{  
                String docId =  taxInfo.getTaxInfoLetter('xyz',accList);
                //taxInfo.generatePdfurl(docId);
                //System.assert(docId!=null);
            }catch(Exception e){
                System.debug(e);
            }
            Test.stopTest();
        }
    }
    static testMethod void testgeneratePdfurlNonInternalUser(){
        GC_CA_AccountTaxInformation taxInfo = new GC_CA_AccountTaxInformation();
        String docId = '000111';
        String pdfurlgenerate;
        User usr = [SELECT Id, Name FROM User WHERE Email = 'testemail@cat.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            pdfurlgenerate = taxInfo.generatePdfurl(docId);
            System.debug('pdfurlgenerate >>' + pdfurlgenerate);
            Test.stopTest();
        }
        System.assert(pdfurlgenerate!=null);
    }
     static testMethod void testgeneratePdfurlInternalUser(){
        GC_CA_AccountTaxInformation taxInfo = new GC_CA_AccountTaxInformation();
        String docId = '000111';
        String pdfurlgenerate;
        User usr = [SELECT Id, Name FROM User WHERE Email = 'internalUser@cat.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
            Test.startTest();
            pdfurlgenerate = taxInfo.generatePdfurl(docId);
            System.debug('pdfurlgenerate >>' + pdfurlgenerate);
            Test.stopTest();
        }
        System.assert(pdfurlgenerate!=null);
    }
    
}