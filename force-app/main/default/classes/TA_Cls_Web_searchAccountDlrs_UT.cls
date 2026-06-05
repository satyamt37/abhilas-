@isTest //(SeeAllData=true)
public class TA_Cls_Web_searchAccountDlrs_UT {
    static Account prospectAccount;
    static Account prospectAccount1;
    static Account custAccount;
    static Account custAccount1;
    static Account dealerAccount;
    static Opportunity prosOpportunity;
    static Opportunity custOpportunity;
    static Lead l;
    static User u;
    static Contract_c__c custContract;
    static Asset__c asset;
    static map < String, String > mpRType;
    static TA_Accounts__c TA;
    static TA_Accounts__c TA1;
    static TA_Accounts__c TA2;

    Static {
        insertRtypeSettings();
        insertAccount();
        insertOppportunity();
        insertLead();
        insertProperties();
        insertContract();
        insertAsset();
        insertTAaccount();
        insertTAaccount1();
        insertTAaccount2();
    }


    static testMethod void testSearchAccountQuick1() {


        //Recordtype ProspectRecordTypeId = [select Id,developername from RecordType where Name = 'Prospect Account Type' Limit 1];
        Recordtype ProspectRecordTypeId = [select Id, developername from RecordType where Name = 'Customer Account Type'
            Limit 1
        ];
        ProspectAccount1 = new Account();
        ProspectAccount1.Name = 'Prospect Test Account1';
        ProspectAccount1.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount1.Account_Country__C = 'US';
        ProspectAccount1.ParentId = dealerAccount.id;
        ProspectAccount1.Dealer_Account__c = dealerAccount.id;

        insert ProspectAccount1;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = ProspectAccount1.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;


        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;
        // Recordtype ProspectRecordTypeId11 = [select Id,developername from RecordType where Name = 'Prospect Account Type' Limit 1];

        Recordtype ProspectRecordTypeId11 = [select Id, developername from RecordType where Name = 'Customer Account Type'
            Limit 1
        ];
        Account ProspectAccount2 = new Account();
        ProspectAccount2.Name = 'Prospect Test Account1';
        ProspectAccount2.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount2.Account_Country__C = 'US';
        ProspectAccount2.ParentId = dealerAccount.id;
        ProspectAccount2.ownerid = u.id;
        ProspectAccount2.RecordTypeId = ProspectRecordTypeId11.id;
        ProspectAccount2.Dealer_Account__c = dealerAccount.id;
        insert ProspectAccount2;

        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID = ProspectAccount2.Id;
        prosOpportunity.CloseDate = System.Today() + 10;
        prosOpportunity.StageName = 'Dealer Quote';
        prosOpportunity.ownerid = u.id;
        prosOpportunity.Dealer__c = dealerAccount.id;
        prosOpportunity.CreatedById = u.id;

        insert prosOpportunity;
        //Suprotim
        Contract_c__c cont = new Contract_c__c();
        cont.Name = '123456789';

        cont.Account__c = ProspectAccount2.Id;
        insert cont;
        //Opportunity p0 = [select id,createdByid from Opportunity where id =: prosOpportunity.id];

        System.runAs(u) {

            Test.startTest();
            TA_Cls_Web_searchAccountDlrs SAD = new TA_Cls_Web_searchAccountDlrs();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            //Id [] fixedSearchResults = new Id[]{prospectAccount.Id};
            //Test.setFixedSearchResults(fixedSearchResults);

            //list<Account> acc = [Find 'Prospect Test Account' in Name fields returning Account (id, Name,Customer_contact_Name__C)][0];      
            r1.searchType = 'Quick';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;

            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res.success = true;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            System.assertEquals('No matching records found', res.message);

            System.assertEquals(0, res.size);
            r1.searchType = 'All';
            TA_Cls_Web_searchAccounts.response res1 = new TA_Cls_Web_searchAccounts.response();
            res1.success = true;
            res1 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res1=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Prospects';
            TA_Cls_Web_searchAccounts.response res2 = new TA_Cls_Web_searchAccounts.response();
            res2.success = true;
            res2 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res2=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Customers';
            TA_Cls_Web_searchAccounts.response res3 = new TA_Cls_Web_searchAccounts.response();
            res3.success = true;
            res3 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res3=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Specific';
            TA_Cls_Web_searchAccounts.response res4 = new TA_Cls_Web_searchAccounts.response();
            res4.success = true;
            res4 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            // res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.accDetails = TA1;
            res4 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.accDetails = TA2;
            res4 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchString = u.id + '';
            r1.searchType = 'User';
            TA_Cls_Web_searchAccounts.response res5 = new TA_Cls_Web_searchAccounts.response();
            res5.success = true;
            res5 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res5=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            /*r1.searchString='';
            r1.searchType='';
            TA_Cls_Web_searchAccounts.response res6=new TA_Cls_Web_searchAccounts.response();
            res6.success=true;
            res6=TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            res6=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);*/

            Test.stopTest();
        }

    }

    static {


    }


    static testMethod void testSearchAccountQuick2() {
        //insertUser();
        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'

        Recordtype ProspectRecordTypeId = [select Id, developername from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ];
        System.debug('ProspectRecordTypeId------->' + ProspectRecordTypeId);
        ProspectAccount1 = new Account();
        ProspectAccount1.Name = 'Prospect Test Account1';
        ProspectAccount1.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount1.Account_Country__C = 'US';
        ProspectAccount1.ParentId = dealerAccount.id;
        ProspectAccount1.Dealer_Account__c = dealerAccount.id;

        insert ProspectAccount1;
        Contact con = new Contact(AccountId = ProspectAccount1.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;


        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;

        Account ProspectAccount2 = new Account();
        ProspectAccount2.Name = 'Prospect Test Account1';
        ProspectAccount2.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount2.Account_Country__C = 'US';
        ProspectAccount2.ParentId = dealerAccount.id;
        ProspectAccount2.ownerid = u.id;
        ProspectAccount2.Dealer_Account__c = dealerAccount.id;
        insert ProspectAccount2;

        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID = ProspectAccount2.Id;
        prosOpportunity.CloseDate = System.Today() + 10;
        prosOpportunity.StageName = 'Dealer Quote';
        prosOpportunity.Dealer__c = dealerAccount.id;
        prosOpportunity.CreatedById = u.id;

        insert prosOpportunity;


        System.runAs(u) {


            PermissionSet ps = [
                select Id
                from PermissionSet
                where Name = 'Dealer_Financial_Admin_Permissions'
            ];

            PermissionSetAssignment assignment = new PermissionSetAssignment(

                AssigneeId = u.Id,

                PermissionSetId = ps.Id
            );
            insert assignment;

            Test.startTest();
            TA_Cls_Web_searchAccountDlrs SAD = new TA_Cls_Web_searchAccountDlrs();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            //Id [] fixedSearchResults = new Id[]{prospectAccount.Id};
            //Test.setFixedSearchResults(fixedSearchResults);

            //list<Account> acc = [Find 'Prospect Test Account' in Name fields returning Account (id, Name,Customer_contact_Name__C)][0];      
            r1.searchType = 'Quick';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;

            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res.success = true;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'All';
            TA_Cls_Web_searchAccounts.response res1 = new TA_Cls_Web_searchAccounts.response();
            res1.success = true;
            res1 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res1=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Prospects';
            TA_Cls_Web_searchAccounts.response res2 = new TA_Cls_Web_searchAccounts.response();
            res2.success = true;
            res2 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res2=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Customers';
            TA_Cls_Web_searchAccounts.response res3 = new TA_Cls_Web_searchAccounts.response();
            res3.success = true;
            res3 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res3=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Specific';
            TA_Cls_Web_searchAccounts.response res4 = new TA_Cls_Web_searchAccounts.response();
            res4.success = true;
            res4 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.accDetails = TA1;
            res4 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            // res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            /*r1.accDetails=TA2;
            res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            res4=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);
            */
            Test.stopTest();
        }

    }

    static testMethod void testSearchAccountSpecific() {

        Recordtype ProspectRecordTypeId = [select Id, developername from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ];
        ProspectAccount1 = new Account();
        ProspectAccount1.Name = 'Prospect Test Account1';
        ProspectAccount1.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount1.Account_Country__C = 'US';
        ProspectAccount1.ParentId = dealerAccount.id;
        ProspectAccount1.Contact_Email__c = 'test@gmail.com';
        ProspectAccount1.Dealer_Account__c = dealerAccount.id;

        insert ProspectAccount1;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = ProspectAccount1.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;


        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;

        Account ProspectAccount2 = new Account();
        ProspectAccount2.Name = 'Prospect Test Account1';
        ProspectAccount2.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount2.Account_Country__C = 'US';
        ProspectAccount2.ParentId = dealerAccount.id;
        ProspectAccount2.Dealer_Account__c = dealerAccount.id;
        ProspectAccount2.ownerid = u.id;
        ProspectAccount2.Contact_Email__c = 'test@gmail.com';
        ProspectAccount2.CreatedById = u.id;

        insert ProspectAccount2;

        System.runAs(u) {
            Test.startTest();

            TA_Cls_Web_searchAccountDlrs SAD = new TA_Cls_Web_searchAccountDlrs();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            r1.searchType = 'Specific';

            TA_Accounts__c TA4 = new TA_Accounts__c();
            TA4.Name = 'Test';
            TA4.companyName__c = 'Cat';
            TA4.firstName__c = '';
            TA4.lastName__c = 'ke';
            TA4.contractNum__c = '';
            TA4.serialNum__c = 'AS0001';
            TA4.phoneNum__c = '9934569078';
            TA4.lastActivityDate__c = String.valueof(prospectAccount.lastmodifiedDate);
            TA4.emailAddr__c = 'test@gmail.com';
            insert TA4;

            r1.accDetails = TA4;
            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);


            TA_Accounts__c TA5 = new TA_Accounts__c();
            TA5.Name = 'US';
            TA5.companyName__c = 'US';
            insert TA5;
            r1.accDetails = TA5;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            TA_Accounts__c TA6 = new TA_Accounts__c();
            TA6.Name = 'Test';
            TA6.phoneNum__c = '9934569078';
            insert TA6;
            r1.accDetails = TA6;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            TA_Accounts__c TA7 = new TA_Accounts__c();
            TA7.Name = 'Test';
            TA7.emailAddr__c = 'test@gmail.com';
            insert TA7;
            r1.accDetails = TA7;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            TA_Accounts__c TA8 = new TA_Accounts__c();
            TA8.Name = 'Test';
            TA8.lastActivityDate__c = String.valueof(system.now()); //String.valueof(prospectAccount.lastmodifiedDate);
            insert TA8;
            r1.accDetails = TA8;
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            Test.stopTest();
        }
    }

    static testMethod void testSearchAccountProspects() {

        Recordtype ProspectRecordTypeId = [select Id, developername from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ];
        ProspectAccount1 = new Account();
        ProspectAccount1.Name = 'Prospect Test Account1';
        ProspectAccount1.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount1.Account_Country__C = 'US';
        ProspectAccount1.ParentId = dealerAccount.id;
        ProspectAccount1.Dealer_Account__c = dealerAccount.id;
        //ProspectAccount1.CreatedById=u.id;

        insert ProspectAccount1;

        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = ProspectAccount1.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;


        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;


        Account ProspectAccount2 = new Account();
        ProspectAccount2.Name = 'Prospect Test Account1';
        ProspectAccount2.RecordTypeId = ProspectRecordTypeId.id;
        ProspectAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        ProspectAccount2.Account_Country__C = 'US';
        ProspectAccount2.ParentId = dealerAccount.id;
        ProspectAccount2.Dealer_Account__c = dealerAccount.id;
        ProspectAccount2.CreatedById = u.id;

        insert ProspectAccount2;

        System.runAs(u) {

            Test.startTest();
            TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            r1.searchType = 'Prospects';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;
            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            Id[] fixedSearchResults = new Id[] {
                prospectAccount.Id
            };
            Test.setFixedSearchResults(fixedSearchResults);

            list < Account > acc = [Find 'Prospect Test Account' in Name fields returning Account(id, Name, Customer_contact_Name__C)][0];
            r1.searchType = 'Quick';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;

            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            Test.stopTest();
        }
    }


    static testMethod void testSearchAccountCustomers() {

        Recordtype customerRecordTypeId = [select Id, developername from RecordType where Name = 'Customer Account Type'
            Limit 1
        ];
        Account CustomerAccount1 = new Account();
        CustomerAccount1.Name = 'Customer Test Account1';
        CustomerAccount1.RecordTypeId = customerRecordTypeId.id;
        CustomerAccount1.Customer_Contact_Name__c = 'Jim Thomas';
        CustomerAccount1.Account_Country__C = 'US';
        CustomerAccount1.ParentId = dealerAccount.id;
        CustomerAccount1.Dealer_Account__c = dealerAccount.id;
        //ProspectAccount1.CreatedById=u.id;

        insert CustomerAccount1;

        Contract_c__c c = new Contract_c__c();
        c.Name = '01111';
        c.account__c = CustomerAccount1.id;
        c.Dealer_Name__c = dealerAccount.id;
        insert c;
        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = CustomerAccount1.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;


        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestUser@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;


        Account CustomerAccount2 = new Account();
        CustomerAccount2.Name = 'Customer Test Account';
        CustomerAccount2.RecordTypeId = customerRecordTypeId.id;
        CustomerAccount2.Customer_Contact_Name__c = 'Jim Thomas';
        CustomerAccount2.Account_Country__C = 'US';
        CustomerAccount2.ParentId = dealerAccount.id;
        CustomerAccount2.Dealer_Account__c = dealerAccount.id;
        CustomerAccount2.CreatedById = u.id;

        insert CustomerAccount2;

        System.runAs(u) {

            Test.startTest();
            TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            r1.searchType = 'Customers';
            r1.searchString = 'Customer Test Account';
            r1.accDetails = TA;
            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            r1.searchType = 'Quick';
            r1.searchString = 'Customer Test Account';
            r1.accDetails = TA;
            TA_Cls_Web_searchAccounts.response res1 = new TA_Cls_Web_searchAccounts.response();
            res1 = TA_Cls_Web_searchAccountDlrs.getDealerUserAccounts(r1);
            //res1=TA_Cls_Web_searchAccountDlrs.getDealerUserAccountsTestUsr(r1);

            Test.stopTest();
        }
    }

    static void insertAccount() {
        //insert prospect account

        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ].Id;

        prospectAccount = new Account();
        prospectAccount.Name = 'Prospect Test Account';
        prospectAccount.RecordTypeId = prospectRecordTypeId;
        prospectAccount.Customer_Contact_Name__c = 'Tim kantor';
        prospectAccount.Customer_Contact_Phone__c = '231341';
        prospectAccount.Account_Country__C = 'US';


        insert prospectAccount;

        //insert customer Account

        Id custRecordTypeId = [select Id from RecordType where Name = 'Customer Account Type'
            Limit 1
        ].Id;

        custAccount = new Account();
        custAccount.Name = 'Customer Test Account';
        custAccount.RecordTypeId = custRecordTypeId;
        custAccount.Customer_Contact_Name__c = 'kim karry';
        custAccount.Account_Country__C = 'US';

        insert custAccount;

        Id dealerRecordTypeId = [select Id from RecordType where Name = 'Dealer Account Type'
            Limit 1
        ].Id;

        dealerAccount = new Account();
        dealerAccount.Name = 'Dealer Test Account';
        dealerAccount.RecordTypeId = dealerRecordTypeId;
        dealerAccount.Customer_Contact_Name__c = 'Jomy';
        dealerAccount.Account_Country__C = 'US';

        insert dealerAccount;
    }

    static void insertOppportunity() {
        prosOpportunity = new Opportunity();
        prosOpportunity.Name = 'New Opportunity';
        prosOpportunity.AccountID = prospectAccount.Id;
        prosOpportunity.CloseDate = System.Today() + 10;
        prosOpportunity.StageName = 'Dealer Quote';

        insert prosOpportunity;

        custOpportunity = new Opportunity();
        custOpportunity.Name = 'New Opportunity';
        custOpportunity.AccountID = custAccount.Id;
        custOpportunity.CloseDate = System.Today() + 10;
        custOpportunity.StageName = 'Dealer Quote';

        insert custOpportunity;
    }

    static void insertTAaccount() {
        TA = new TA_Accounts__c();
        TA.Name = 'Test';
        TA.companyName__c = 'Cat';
        TA.firstName__c = 'Jim';
        TA.lastName__c = 'ke';
        TA.contractNum__c = '01111';
        TA.serialNum__c = 'AS0001';
        TA.phoneNum__c = '9934569078';
        TA.lastActivityDate__c = String.valueof(prospectAccount.lastmodifiedDate);
        TA.emailAddr__c = 'test@gmail.com';
        insert TA;
    }
    static void insertTAaccount1() {
        TA1 = new TA_Accounts__c();
        TA1.Name = 'Test1';
        TA1.companyName__c = 'Cat';
        //TA1.firstName__c=null;
        TA1.lastName__c = 'ke';
        //TA1.contractNum__c=null;
        TA1.serialNum__c = 'AS0001';
        TA1.phoneNum__c = '9934569078';
        TA1.emailAddr__c = 'test@gmail.com';
        insert TA1;
    }

    static void insertTAaccount2() {
        TA2 = new TA_Accounts__c();
        TA2.Name = 'Test2';
        TA2.companyName__c = 'Cat';
        TA2.firstName__c = 'Jim';
        TA2.lastName__c = 'ke';
        TA2.lastActivityDate__c = String.valueof(prospectAccount.lastmodifiedDate);
        //TA.contractNum__c='01313';
        //TA.serialNum__c='AS0001';
        TA2.phoneNum__c = '9934569078';
        TA2.emailAddr__c = 'test@gmail.com';
        insert TA2;
    }
    static void insertAsset() {
        asset = new Asset__c();
        asset.Name = 'AS0001';
        asset.serialNumber__c = 'AS0001';
        asset.Account__c = dealerAccount.Id;
        asset.Dealer_Name__c = dealerAccount.Id;
        insert asset;
    }

    static void insertLead() {
        l = new Lead();
        l.FirstName = 'Katty';
        l.LastName = 'Kan';
        l.Company = 'Finance Ltd';
        l.email = 'test@lead.com';
        l.phone = '6743920217';
        l.mobilePhone = '9988776611';
        l.city = 'Columbus';
        l.state = 'Ohio';
        l.country = 'US';
        l.Status = 'Open';
        l.Dealer_Name__c = custAccount.Id;

        insert l;
    }

    static void insertProperties() {
        ///Get the profile id for 'FPD-Dealer Partner'
        id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //kjhb 6/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c properties = new CP_Properties__c();
        properties.Name = 'Dealer Logged-In Profile ID'; //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner Id' to 'Dealer Logged-In Profile ID'
        properties.value__c = profileId;
        insert properties;

        //Insert CP_Properties Portal Manager Overage ID 

        id prId = [select id from profile where Name = 'FPD-Portal Manager Overage'].id;
        CP_Properties__c prop = new CP_Properties__c();
        prop.Name = 'Portal Manager Overage ID';
        prop.value__c = prId;
        insert prop;
    }

    static void insertContract() {
        custContract = new contract_c__c();
        custContract.Name = '01111';
        custContract.Account__c = custAccount.Id;
        custContract.dealer_name__c = dealerAccount.id;
        insert custContract;
    }


    static void insertRtypeSettings() {
        List < TA_Sobject__c > sobjLst = new List < TA_Sobject__c > ();
        mpRType = new map < String, String > ();
        for (RecordType r: [SELECT Id, name from RecordType WHERE SobjectType = 'Account']) {
            mpRType.put(r.Name, r.Id);
        }
        TA_Sobject__c t1 = new TA_Sobject__c(Name = 'Prospect Account Type', Sobject__c = 'Account',
            Sobject_Field__c = 'RecordTypeId', Value__c = mpRType.get('Prospect Account Type'));
        sobjLst.add(t1);
        TA_Sobject__c t2 = new TA_Sobject__c(Name = 'Customer Account Type', Sobject__c = 'Account',
            Sobject_Field__c = 'RecordTypeId', Value__c = mpRType.get('Customer Account Type'));
        sobjLst.add(t2);

        TA_Sobject__c t3 = new TA_Sobject__c(Name = 'Dealer Account Type', Sobject__c = 'Account',
            Sobject_Field__c = 'RecordTypeId', Value__c = mpRType.get('Dealer Account Type'));
        sobjLst.add(t3);

          insert sobjLst;

    }
}