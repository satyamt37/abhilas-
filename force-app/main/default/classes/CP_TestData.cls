@isTest
public with sharing class CP_TestData {
    public static final string chatterProfId = '00eF0000000FVvZ';   //Chatter external profile ID Used to throw exceptions 
    
    public static Id getTestContractId(){
        return CP_Properties__c.getInstance('Test Contract Id').value__c;
    }

    public static String getTestContractNumber(){
        Id id = getTestContractId();
        Contract_c__c contract = [select name from Contract_c__c where id = :id];
        return contract.name;
    }
        
    public static void addPortalManagerOverageIDForTests(){
        insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW');
        insert new CP_Properties__c(name = 'Dealer RecordType', value__c = '00eF0000000FWu4');
        insert new CP_Properties__c(name = 'Customer Site Profile', value__c = '00eF0000000GiN4IAK');
    insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        insert new CP_Properties__c(name = 'Dealer Site Profile', value__c = '00eZ0000000Dh6IIAS');
        
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        insert new CP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FWu4');
        insert new CP_Properties__c(name = 'CWS URL', value__c = 'cws.cat.com');
        insert new CP_Properties__c(name = 'CWS Basic Auth Key', value__c = '123456');
        insert new CP_Properties__c(name = 'CWS Client Cert', value__c = '123456');
        insert new CP_Properties__c(name = 'MktHeader1URL', value__c = 'link1');
        insert new CP_Properties__c(name = 'MktHeader2URL', value__c = 'link2');
        insert new CP_Properties__c(name = 'MktHeader3URL', value__c = 'link3');        
        insert new CP_Properties__c(name = 'Admin Emails', long_value__c = 'test@cat.com');
        insert new CP_Properties__c(name = 'Live Chat Server', value__c = 'la8cs');
        
        
        insert new CP_Properties__c(name = 'Send Exception Emails', checkbox_value__c = true);
        
        if (AdminUtility.getEnvironmentByUser() == 'Prod' ||
            AdminUtility.getEnvironmentByUser() == 'TRAIN' ||
            AdminUtility.getEnvironmentByUser() == 'PREPROD'){
            insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW');
        insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
            insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
            insert new CP_Properties__c(name = 'Dealer Site Profile', value__c = '00eF0000000FYVPIA4');
            insert new CP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FYwvIAG');
    }
    }
    
    public static void addWSSecurity_crenditials(){//kjhb ALM 653 GIS datapower integration Nov 2015
        WS_Security__c ws = new WS_Security__c();
        ws.User_Name__c = 'username';
        ws.Name = 'DataPower_GIS_HRD';
        ws.EndPoint__c = 'http_endpoint';
        insert ws;
    }
    
    public static void addAllowedBranchCodesForTests(){
        insert new CP_Properties__c(name = 'Allowed Branch Codes', long_value__c = '11,15,21,31,41,45,51,55,57,72,73,76,80,81,82,83,84,85,89,90,91,92,370');
        insert new CP_Properties__c(name = 'Allowed Legal Status', long_value__c = '1,2,3,4,5,6,7,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,39,43,44,47,48,49');
    }
    
    public static void addBlockedCommAcctStatuses(){
        insert new  CP_Properties__c(name = 'Blocked Comm Acct Statuses', value__c = 'CO,BK,FR.LG,PC,SF,CRA1,CRA2,CRA3,CRA4,CRA5,CRA6,CRA7,CRA8,CRA9,CRBD,CRDC,CRFR,CRST,CR07,CR09,CR11,CR12,CR13');
    }
    
    public static void addPageGroupsForTests(){
        insert new CP_Properties__c(name = 'Contract Pages', long_value__c = 'cp_amortization,cp_buyout,cp_buyoutredirect,cp_contractsummary,cp_interestletter,cp_invoicedetails,cp_makeapayment,cp_payhistory  ', value__c = 'cp_wu_deletebankinfo,cp_wu_managebankaccounts,cp_enrolldirectdebit_v1');
    }
    
    public static void addCountrySettingsForTests(){
        insert new CP_CountrySettings__c(name='US',
            amortization__c = true, 
            buyout__c = true, 
            contact_number__c = '1245',
            Corp_Address_1__c = 'add1',
            Corp_Address_2__c = 'add2',
            Corp_Address_3__c = 'add3',
            financialCorporationName__c = 'finName',
            HOVReportID__c = 'CAT3',
            Interest_Letter__c = true,
            Support_Phone__c = '12345',
            WireAddress__c = 'wireAdd',
            WU_Payment__c = true,
            WU_URL__c = 'wu.com',
            WU_Client_ID__c = '123US',
            Overnight_Address__c = 'overnightUS123',
            SiebelSubArea__c = 'US',
            SiebelOrgId__c = '0-R9NH',
            SiebelOwner__c = 'CBC-CUSTREL',
            WU_Speedpay_URL__c = 'https://www.test.com',
            security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=',
            CP_WU_SpeedPay_Services__c = true                             
        );
        
        insert new CP_CountrySettings__c(name='FCC',
            amortization__c = true, 
            buyout__c = true, 
            contact_number__c = '1245',
            Corp_Address_1__c = 'add1',
            Corp_Address_2__c = 'add2',
            Corp_Address_3__c = 'add3',
            financialCorporationName__c = 'finName',
            HOVReportID__c = 'CAT3',
            Interest_Letter__c = true,
            Support_Phone__c = '12345',
            WireAddress__c = 'wireAdd',
            WU_Payment__c = true,
            WU_URL__c = 'wu.com',
            WU_Client_ID__c = '123FCC',
            Overnight_Address__c = 'overnightFCC123',
			WU_Speedpay_URL__c = 'https://www.test.com',
            security_key__c = '8HPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Fake=',
            CP_WU_SpeedPay_Services__c = true                                         
        );
        
                 
    }
    
    public static void addWPSUrlForTests(){
        insert new Admin_Setting__c(name = 'WPS URL', text_value__c = 'http://foo.bar/');
        insert new CP_Properties__c(name = 'WPS Environment-InfoLease', value__c = 'http://foo.bar/');
        insert new CP_Properties__c(name = 'WPS Environment-QuickRemit', value__c = 'http://foo.bar/');
        insert new CP_Properties__c(name = 'WPS Environment-TSYS', value__c = 'http://foo.bar/');
        insert new CP_Properties__c(name = 'WPS Environment-Siebel', value__c = 'http://foo.bar/');
    }
    
    public static void addBranchCodesForTests(){
        insert new CP_Branches__c(name='',
            Country_Name__c = ''
        );
    }

    public static void addLVLSettingsForTests(){
        VL_CountrySettings__c chinaSettings = new VL_CountrySettings__c();
        chinaSettings.Name = 'cn';
        chinaSettings.Past_Due_Threshold__c = 1;
        chinaSettings.API_URL__c = 'https://www.myvisionlink.cn/APIService/SecurityService';
        chinaSettings.API_Password__c = 'FpdVL_1$';
        chinaSettings.API_Username__c = 'CCFLAPIProd';
        chinaSettings.Program_Type__c = 'CCFL.WH';
        chinaSettings.ConversionRate__c = 123.45;
        insert chinaSettings;
        
        insert new VisionLink_Properties__c( name = 'Environment', text_value__c = 'TRAIN');
    }
    
    public static Account createTestAccount(string recordType){
        if (recordType != 'Commercial_Account_Type'){
            Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US'
        );
        insert acct;
        return acct;
        }
        else{
            Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
        );
        insert acct;
        return acct;
        }
    }
    
    public static Account createTestCommercialAccount(){
        Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
        );
        insert acct;
        return acct;
    }
    
    public static Account createTestCommercialAccount_US(){
        Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '62805',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
        );
        insert acct;
        return acct;
    }
    
    public static Account createTestCommercialAccount_Canada(){
        Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '60515',
            dealer_code_del__c = '00140000',
            source__c = 'CA',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
        );
        insert acct;
        return acct;
    }   
    
    public static Contract_c__c createTestPortalContract(){     
     CP_TestData.addLVLSettingsForTests();
        Contract_c__c cont = new Contract_c__c(
            Name = '001-test-000',
            Source__c = 'US',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910'
        );
        insert cont;
        return cont;
    }
    
    public static User createTestPortalUser(){      
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'  
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            ProfileID = CP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            portal_country__c = 'US',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA'
        );
        insert user;
        return user;
    }
    
    public static Contract_c__c createTestPortalContract_US(){     
        Contract_c__c cont = new Contract_c__c(
            Name = '001-test-000',
            Source__c = 'US',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910'
        );
        insert cont;
        return cont;
    }
    
    public static Contract_c__c createTestPortalContract_Canada(){     
        Contract_c__c cont = new Contract_c__c(
            Name = '005-test-000',
            Source__c = 'US==CA',
            Branch__c = '11 CanadaTest',
            HOV_Invoices__c = '12345,678910'
        );
        insert cont;
        return cont;
    }
    
    public static User createTestLLUser(){
        User user = createTestPortalUser();
        Contract_c__c cont = createTestPortalContract();
        
        //Put contract under user's account
        Account acct = [select id from Account where id in (select accountId from contact where id = :user.ContactId)];
        cont.account__c = acct.Id;
        update cont;
        
        insert new Contract_c__Share (ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        return user;
    }
    
    public static User createTestCAUser(){
        User user = createTestPortalUser();
        Account acct = createTestAccount('Commercial_Account_Type');        
        Contact cont = [select id from Contact where id in (select ContactId from User where id = :user.Id)];
        cont.AccountId = acct.Id;
        update cont;
         
        insert new AccountShare (AccountId = acct.Id, UserOrGroupId = user.Id, AccountAccessLevel = 'Read', OpportunityAccessLevel='Read');
        return user;
    }
    
    public static User createTestLLCAUser(){
        User user = createTestPortalUser();
        Contract_c__c cont = createTestPortalContract();
        insert new Contract_c__Share (ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        Account acct = createTestAccount('Commercial_Account_Type'); 
        insert new AccountShare (AccountId = acct.Id, UserOrGroupId = user.Id, AccountAccessLevel = 'Read', OpportunityAccessLevel='Read');
        return user;
    }
    
    public static void setLLCustomer(){
       /* CP_SessionData__c userData = CP_SessionData__c.getInstance();
        userData.isLeaseLoanUser__c = true;
        userData.isCommAcctUser__c = false;
        upsert userData; */
    }
    
    public static void setCACustomer(){
      /*  CP_SessionData__c userData = CP_SessionData__c.getInstance();
        userData.isCommAcctUser__c = true;
        userData.isLeaseLoanUser__c = false;
        upsert userData; */
    }
    
    public static void setDualCustomer(){
       /* CP_SessionData__c userData = CP_SessionData__c.getInstance();
        userData.isCommAcctUser__c = true;
        userData.isLeaseLoanUser__c = true;
        upsert userData; */
    }
    
    public static void setLLCACustomer(){
      /*  CP_SessionData__c userData = CP_SessionData__c.getInstance();
        userData.isCommAcctUser__c = true;
        userData.isLeaseLoanUser__c = true;
        upsert userData;
        
        system.debug('User data isCAUser ' + userData.isCommAcctUser__c);
        system.debug('User data isLLUser ' + userData.isLeaseLoanUser__c);
        system.debug('User data Name ' + userData.Name);
        system.debug('User data id ' + userData.id);
        system.debug('User data last contract ' + userData.Last_Contract__c); */
        
    }
    
    public static User getCustomerSiteUser(){
        return [select id from user where name = 'MyCatFinancial Site Guest User'];
    }
    
    
    
    public static list<User> getTestOwners(){
        return [SELECT Id FROM User WHERE profileId = :Admin_Setting__c.getInstance('Admin Profile ID').text_value__c
                                and isActive = true and id != :userinfo.getUserId() limit 3];
    }
    
    public static User createTestDealerUser(){
        Account acct = createTestAccount('Dealer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'  
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            ProfileID = CP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c,  //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8'
        );
        insert user;
        return user;
    }
    
    public static void createHeaderBanners(){
        id folderId = [Select id from folder where DeveloperName = 'CP'].Id;
        insert new Document(name='Header Banner en_us 1', body=blob.valueof('123'), keywords='en_US', isPublic = true, developerName = 'Header_Banner_en_us_test_1', folderId = folderId);
        insert new Document(name='Header Banner en_us 2', body=blob.valueof('123'), keywords='en_US', isPublic = true, developerName = 'Header_Banner_en_us_test_2', folderId = folderId);
        insert new Document(name='Header Banner en_us 3', body=blob.valueof('123'), keywords='en_US', isPublic = true, developerName = 'Header_Banner_en_us_test_3', folderId = folderId);
        insert new Document(name='Direct Pay Authorization Form', body=blob.valueof('123'), 
                            keywords='en_US', isPublic = true, folderId = folderId);
    }
    public static User createTestInternalUser(){

        User user = new User(
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            ProfileID = '00eA0000000WhE0IAK',  
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'AP',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA'
        );
        insert user;
        return user;
    }
    public static User createTestStandardUser(string username){
        // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName;
        ProfileName = system.label.OEBS_Standard_Users;
        User user = new User(
            Username = username + '@cat.com',
            Email = username + '@cat.com',
            FederationIdentifier = username,
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtest',
            CommunityNickname = username,
            ProfileID = [Select id from Profile where Name = :ProfileName LIMIT 1].id,  //= 'Unison Standard User (Sales & Service)' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8'
        );
        insert user;
        return user;
    }
    
    public static User createCanadaUser(string username, string localeKey){
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'  
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1'+ system.currentTimeMillis(),
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            ProfileID = CP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = localeKey,
            LanguageLocaleKey = localeKey,
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            portal_country__c = 'CA'
        );
        insert user;
        return user;
    }
    
    public static User createTestAdminUser(string username){
        User user = new User(
            Username = username,
            Email = username,
            FederationIdentifier = username.right(5),
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtest',
            CommunityNickname = username,
            ProfileID = [Select id from Profile where Name = 'System Administrator' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8'
        );
        insert user;
        return user;
    }
    
    
}