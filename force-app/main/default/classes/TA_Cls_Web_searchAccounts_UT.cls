@isTest //(SeeAllData=true)
public class TA_Cls_Web_searchAccounts_UT {
    static Account prospectAccount;
    static Account custAccount;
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

    static {
        insertRtypeSettings();
        insertAccount();
        insertOppportunity();
        insertTAaccount();
        insertLead();
        insertProperties();
        insertContract();
        insertAsset();
        insertTAaccount1();
    }

    static testMethod void testSearchAccountQuick() {

        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;

        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ].Id;
        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;

        /*id profileId = [select id from profile where Name = 'FPD-Dealer Partner'].id; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        CP_Properties__c cp=new CP_Properties__c();
        cp.Name='Portal Partner ID';
        cp.value__c=profileId;
        insert cp;*/

        System.runAs(u) {

            prospectAccount = new Account();
            prospectAccount.Name = 'Prospect Test Account';
            prospectAccount.RecordTypeId = prospectRecordTypeId;
            prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
            prospectAccount.Account_Country__C = 'US';
            prospectAccount.ownerid = u.id;
            insert prospectAccount;

            prosOpportunity = new Opportunity();
            prosOpportunity.Name = 'New Opportunity';
            prosOpportunity.AccountID = prospectAccount.Id;
            prosOpportunity.CloseDate = System.Today() + 10;
            prosOpportunity.StageName = 'Dealer Quote';
            prosOpportunity.ownerid = u.id;
            insert prosOpportunity;

            //Test.startTest();
            TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            Id[] fixedSearchResults = new Id[] {
                prospectAccount.Id
            };
            Test.setFixedSearchResults(fixedSearchResults);

            list < Account > acc = [Find 'Prospect Test Account' in Name fields returning Account(id, Name, Customer_contact_Name__C)][0];
            r1.searchType = 'Quick';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;

            //TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

            list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
            r11.add(r1);
            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res.success = true;
            list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
            resList = TA_Cls_Web_searchAccounts.searchAccounts(r11);
            res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

            //Test.stopTest();
        }

    }

    static testMethod void testSearchAccountQuick1() {

        Profile p = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner']; //ss 13/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        Contact con = new Contact(AccountId = prospectAccount.id, lastname = 'lastname', Reason_for_No_Email__c = 'Does not have email address',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer', Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online');
        insert con;

        Id prospectRecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'
            Limit 1
        ].Id;
        u = new User(Alias = 'standt', contactId = con.Id, Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8', LastName = 'TestClassUser', LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', UserName = 'TestTestUser555@TestClass.com', FederationIdentifier = 'abcd'); //ss changed UserName='TestClassUser@TestClass.com' to UserName='TestTestUser555@TestClass.com'  //ss changed the FederationIdentifier='abc' to FederationIdentifier='abcd'
        insert u;

        System.runAs(u) {

            prospectAccount = new Account();
            prospectAccount.Name = 'Prospect Test Account';
            prospectAccount.RecordTypeId = prospectRecordTypeId;
            prospectAccount.Customer_Contact_Name__c = 'Jim Thomas';
            prospectAccount.Account_Country__C = 'US';
            prospectAccount.ownerid = u.id;
            insert prospectAccount;

            prosOpportunity = new Opportunity();
            prosOpportunity.Name = 'New Opportunity';
            prosOpportunity.AccountID = prospectAccount.Id;
            prosOpportunity.CloseDate = System.Today() + 10;
            prosOpportunity.StageName = 'Dealer Quote';

            insert prosOpportunity;

            //Test.startTest();
            TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
            TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

            list < Account > acc = [Find 'Prospect Test Account' in Name fields returning Account(id, Name, Customer_contact_Name__C)][0];
            r1.searchType = 'Quick';
            r1.searchString = 'Prospect Test Account';
            r1.accDetails = TA;

            //TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

            list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
            r11.add(r1);
            TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
            res.success = true;
            list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
            resList = TA_Cls_Web_searchAccounts.searchAccounts(r11);
            res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);
            //Test.stopTest();
        }

    }

    static testMethod void testSearchAccountAll() {

        Test.startTest();

        TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
        TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

        r1.searchType = 'All';
        //r1.searchString='Prospect Test Account';
        //r1.accDetails=TA;


        list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r11.add(r1);
        TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
        // resList=TA_Cls_Web_searchAccounts.searchAccounts(r11);
        res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);
        Test.stopTest();
    }

    static testMethod void testSearchAccountProspects() {
        Test.startTest();
        TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
        TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

        r1.searchType = 'Prospects';
        r1.searchString = 'Prospect Test Account';
        r1.accDetails = TA;


        list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r11.add(r1);
        TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList=TA_Cls_Web_searchAccounts.searchAccounts(r11);
        res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);
        Test.stopTest();



    }


    static testMethod void testSearchTypeUsers() {

        Test.startTest();
        TA_Cls_Web_searchAccounts SA1 = new TA_Cls_Web_searchAccounts();
        TA_Cls_Web_searchAccounts.Request r2 = new TA_Cls_Web_searchAccounts.Request();
        Opportunity p = [select id, createdByid from Opportunity where id =: prosOpportunity.id];
        r2.searchType = 'User';
        r2.searchString = p.createdByid + '';
        r2.accDetails = TA;


        list < TA_Cls_Web_searchAccounts.Request > r111 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r111.add(r2);
        TA_Cls_Web_searchAccounts.response res1 = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList1 = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList=TA_Cls_Web_searchAccounts.searchAccounts(r11);
        res1 = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r2);
        Test.stopTest();
    }

    static testMethod void testSearchAccountCustomers() {

        Test.startTest();

        TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
        TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

        r1.searchType = 'Customers';
        r1.searchString = 'Prospect Test Account';
        r1.accDetails = TA;


        list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r11.add(r1);
        TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
        // resList=TA_Cls_Web_searchAccounts.searchAccounts(r11);
        res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);
        Test.stopTest();
    }

    static testMethod void testSearchAccountSpecific() {
        insertTAaccount2();
        Test.startTest();

        TA_Cls_Web_searchAccounts SA = new TA_Cls_Web_searchAccounts();
        TA_Cls_Web_searchAccounts.Request r1 = new TA_Cls_Web_searchAccounts.Request();

        r1.searchType = 'Specific';
        //r1.searchString='Prospect Test Account';
        r1.accDetails = TA;

        list < TA_Cls_Web_searchAccounts.Request > r11 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r11.add(r1);
        TA_Cls_Web_searchAccounts.response res = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList=TA_Cls_Web_searchAccounts.searchAccounts(r11);
        res = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

        r1.accDetails = TA1;
        list < TA_Cls_Web_searchAccounts.Request > r1111 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r1111.add(r1);
        TA_Cls_Web_searchAccounts.response res1 = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList1 = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList1=TA_Cls_Web_searchAccounts.searchAccounts(r1111);
        res1 = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

        r1.accDetails = TA2;
        list < TA_Cls_Web_searchAccounts.Request > r4 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r4.add(r1);
        TA_Cls_Web_searchAccounts.response res2 = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList2 = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList2=TA_Cls_Web_searchAccounts.searchAccounts(r4);
        res2 = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

        TA2.firstName__c = null;
        r1.accDetails = TA2;
        list < TA_Cls_Web_searchAccounts.Request > r41 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r41.add(r1);
        TA_Cls_Web_searchAccounts.response res21 = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList21 = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList2=TA_Cls_Web_searchAccounts.searchAccounts(r4);
        res21 = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);


        TA2.companyName__c = null;
        r1.accDetails = TA2;
        list < TA_Cls_Web_searchAccounts.Request > r411 = new list < TA_Cls_Web_searchAccounts.Request > ();
        r411.add(r1);
        TA_Cls_Web_searchAccounts.response res211 = new TA_Cls_Web_searchAccounts.response();
        list < TA_Cls_Web_searchAccounts.response > resList211 = new list < TA_Cls_Web_searchAccounts.Response > ();
        //resList2=TA_Cls_Web_searchAccounts.searchAccounts(r4);
        res211 = TA_Cls_Web_searchAccounts.getInternalUserAccounts(r1);

        Test.stopTest();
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

        Account dealerAccount = new Account();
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
        TA1 = new TA_Accounts__c();
        TA1.Name = 'Test';
        TA1.companyName__c = 'Cat';
        TA1.firstName__c = 'Ron';
        TA1.lastName__c = 'ke';
        TA1.contractNum__c = '01111';
        TA1.serialNum__c = 'AS0001';
        TA1.phoneNum__c = '9934569078';
        TA1.emailAddr__c = 'test@gmail.com';
        insert TA1;
    }

    static void insertTAaccount1() {
        TA = new TA_Accounts__c();
        TA.Name = 'Test';
        TA.companyName__c = 'Cat';
        TA.firstName__c = 'Ron';
        TA.lastName__c = 'ke';
        //TA.contractNum__c='01313';
        TA.serialNum__c = 'AS0001';
        TA.phoneNum__c = '9934569078';
        TA.emailAddr__c = 'test@gmail.com';
        insert TA;
    }

    static void insertTAaccount2() {
        TA2 = new TA_Accounts__c();
        TA2.Name = 'Test';
        TA2.companyName__c = 'Cat';
        TA2.firstName__c = 'Ron';
        TA2.lastName__c = 'ke';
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
        asset.Account__c = custAccount.Id;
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
        l.Dealer_Name__c = prospectAccount.Id;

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