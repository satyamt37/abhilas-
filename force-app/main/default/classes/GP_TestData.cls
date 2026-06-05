@isTest
public with sharing class GP_TestData {
    public static final string chatterProfId = '00eF0000000FVvZ';   //Chatter external profile ID Used to throw exceptions 
    
    
    
    public static Id getTestContractId(){
        return GP_Properties__c.getInstance('Test Contract Id').value__c; 
    }

    public static String getTestContractNumber(){
        Id id = getTestContractId();
        Contract_c__c contract = [select name from Contract_c__c where id = :id];
        return contract.name;
    }
        
    public static Group insertnewGroup(){
            Group gp = new Group();
            gp.type='Queue';
            gp.name = 'NABC-CUSTREL';
            gp.DeveloperName = 'TEST_TEST';
            gp.DoesIncludeBosses = true;
            gp.DoesSendEmailToMembers = false;
            gp.Email ='nabc.customerservice@cat.com.train';
            insert gp;
            return  gp;
        }
        
    public static void updateSeuportedObjectForQueue(Group gp ){
            QueueSobject qs = new QueueSobject ();
            qs.QueueId = gp.id;
            qs.SobjectType='Case';
            insert qs;
        }
        
    public static void addGPCountrySettingsForTests(){
        insert new GP_CountrySettings__c(GP_Country_Code__c='CN', name = 'CHINA', GP_Contact_Info__c = '400-810-3322', GP_Available_languages__c ='fr_CA', GP_EmailID__c='ccflcal@cat.com', GP_BannersLink2__c='https://www.catfinancial.com/zh_CN.html', GP_Banners2__c='http://s7d2.scene7.com/is/image/Caterpillar/C10888217',GP_BannersLink1__c='https://www.catfinancial.com/zh_CN.html', GP_Banners1__c='http://s7d2.scene7.com/is/image/Caterpillar/C10888217;http://s7d2.scene7.com/is/image/Caterpillar/C10888217', 
        GP_ChangeAddressFormLink__c = 'https://train-catfinancialna.cs25.force.com/global/servlet/servlet.FileDownload?file=00PF000000d8BaiMAE',GP_PayoffLetterCode__c='TEST~CA;TEST~CA',GP_PrivacyLinkURL__c = 'https://www.catfinancial.com/zh_CN/legal-notices.html#dataprivacy' , GP_PrivacyLinkURL2__c = 'https://www.catfinancial.com/zh_CN/legal-notices.html#dataprivacy' , GP_Dealer_Locator_Link__c = 'http://www.cat.com/zh_CN/support/dealer-locator.html#', GP_Dealer_Locator_Link2__c = '', GP_InvoiceDeliveryFormLink__c = 'https://train-catfinancialna.cs25.force.com/global/servlet/servlet.FileDownload?file=00PF000000d8BdDMAU', Native_Country_Name__c = '| 中国' ,GP_OpenItemDetailsVerbage__c = '',GP_OpenItemDetailsVerbage2__c = '请注意，此明细中未包含欠款租金所应产生的违约金，该违约金将根据实际还款日计算');
    }
    
    
    public static void addPortalManagerOverageIDForTests(){
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); // deys2 changed according to Train profile id 
        insert new GP_Properties__c(name = 'Admin Profile ID', value__c = '00eA0000000WhE0');
        insert new GP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FYdTIAW');
        insert new GP_Properties__c(name = 'Global_CWS_Login_URL', Long_Value__c = 'CWS URL');
        insert new GP_Properties__c(name = 'Global_DW_Calls', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_Cat.comURL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_logouturl', Long_Value__c = 'REG URL');
        
        if (AdminUtility.getEnvironmentByUser() == 'Prod' ||
            AdminUtility.getEnvironmentByUser() == 'TRAIN' ||
            AdminUtility.getEnvironmentByUser() == 'PREPROD'){
            insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
            insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
            insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');// Added profile id - deys2
        }
    }
    
    public static void InsertCustomerSiteProfileId(){
        insert new GP_Properties__c(name = 'Customer Site Profile', value__c = '00eF0000000GiN4IAK');
    }
    
    public static void addWSSecurity_crenditials(){//kjhb ALM 653 GIS datapower integration Nov 2015
        WS_Security__c ws = new WS_Security__c();
        ws.User_Name__c = 'username';
        ws.Name = 'DataPower_GIS_HRD';
        ws.EndPoint__c = 'http_endpoint';
        insert ws;
    }

    public static void addPageGroupsForTests(){
        insert new GP_Properties__c(name = 'Contract Pages', long_value__c = 'gp_amortization,gp_buyout,gp_buyoutredirect,gp_buyoutresults,gp_contractsummary,gp_interestletter,gp_invoicedetails,gp_makeapayment,gp_payhistory,gp_openitemdetails,gp_relatedreceipts,gp_openitemdetailslc,gp_relatedreceiptsnorr');
        insert new GP_Properties__c(name = 'Contract Pages2', long_value__c = 'gp_openitemdetails_offsystm,gp_brazilinvoicepage,gp_relatedreceipts_offsystm,gp_invoices');
    }
    
    public static void addAllowedBranchCodesForTests(){
        insert new GP_Properties__c(name = 'Allowed Branch Codes', long_value__c = '11,15,21,31,41,45,51,55,57,72,73,76,80,81,82,83,84,85,89,90,91,92,370');
        insert new GP_Properties__c(name = 'Allowed Legal Status', long_value__c = '1,2,3,4,5,6,7,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,39,43,44,47,48,49');
    }
    
    public static void addWPSUrlForTests(){
        insert new Admin_Setting__c(name = 'WPS URL', text_value__c = 'http://foo.bar/');
        insert new GP_Properties__c(name = 'WPS Environment-InfoLease', value__c = 'http://foo.bar/');
        insert new GP_Properties__c(name = 'WPS Environment-QuickRemit', value__c = 'http://foo.bar/');
        insert new GP_Properties__c(name = 'WPS Environment-TSYS', value__c = 'http://foo.bar/');
        insert new GP_Properties__c(name = 'WPS Environment-Siebel', value__c = 'http://foo.bar/');
    }
    
    public static void createCountrySettingsForChina(){
        Ta_Country__c countrysettings = new TA_Country__c();
        countrysettings.Country_Code__c ='CN';
        countrysettings.GP_Available_Language_Codes__c  ='en_US;zh_CN';
        countrysettings.GP_Case_List__c  = true;
        countrysettings.GP_Chat_Button_ID__c    ='573290000000043.zh_CN';
        countrysettings.GP_Chat_Buttons__c ='573290000000043.zh_CN';
        countrysettings.GP_Contact_US_Purpose__c     = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        countrysettings.GP_CorpAddress1__c = '北京市朝阳区望京街8号 卡特彼勒大厦1701室 100102';
        countrysettings.GP_Currency_Code__c ='CNY';
        countrysettings.GP_Currency_Format__c    = 'CNY : ###,##0.00';
        countrysettings.GP_Customer_Relations_Queue__c   = 'China_Customer_Inquires';
        countrysettings.GP_Date_Format__c   = 'yyyy/MM/dd';
        countrysettings.GP_Date_Format_2__c = 'yyyy/MM/dd';
        countrysettings.GP_Exclude_Terminated_Assets__c = true;
        countrysettings.GP_financialCorporationName__c  ='卡特彼勒（中国）融资租赁有限公司';
        countrysettings.GP_HOVReportID__c   = 'CAT3';
        countrysettings.GP_InterestLetter__c    = false;
        countrysettings.GP_InvoiceDelivery__c   = true;
        countrysettings.GP_isAddress_Change_Physical_Form_Req__c    = true;
        countrysettings.GP_is_late_change_group_required__c = false;
        countrysettings.GP_is_Portal_Allowed_to_View__c  = true;
        countrysettings.GP_Is_Receipt_date_required__c  = false;
        countrysettings.GP_Legal_Case_Enabled__c    =false;
         countrysettings.GP_DisableAddressChangeSelectContarct__c = false;
        
        countrysettings.TA_Locale__c = 'zh_CN';
        countrysettings.Enable_Dealer_Access__c = TRUE;
        countrysettings.GP_OpenItemDetails__c = true;
        countrysettings.GP_Operating_Unit__c    = 'CN_CCFL_OU';
        countrysettings.GP_Primary_OU_Code__c   = 'CN';
        countrysettings.GP_Related_Receipts__c  = true;
        countrysettings.GP_Restricted_Branch_Code__c    = 'SEM-000;SEM-CONV';
        countrysettings.GP_Restricted_Legal_Status_Codes__c = '31 - Tax and Legal Issues';
        countrysettings.GP_SupportPhone__c  ='400-810-3322';
        countrysettings.GP_WU_Payment__c    = false;
        countrysettings.Source_DB__c = 'CN_CCFL_OU';
            
        insert  countrysettings;
        
        Attachment a1 = new Attachment();
        a1.name='test-zh_CN';
        a1.Description = 'test';
        Blob b = Blob.valueOf('test');
        a1.body =  b;
        a1.parentId = countrysettings.id;
        insert a1;
         
    }
    
    public static void createCountrySettingsForBrazil(){ //kjhb 03/08/2018 Setting up test data for Brazil Country Object
        Ta_Country__c countrysettings = new TA_Country__c();
        countrysettings.Country_Code__c ='BR';
        countrysettings.GP_Available_Language_Codes__c  ='  en_GB;pt_BR';
        countrysettings.GP_Case_List__c  = false;
        countrysettings.GP_Chat_Button_ID__c    ='';
        countrysettings.GP_Chat_Buttons__c ='5730t0000004CDJ.pt_BR;5730t0000004CDE.en_GB';
        countrysettings.GP_Contact_US_Purpose__c     = 'Account Information;Forms or Documents;Other';
        countrysettings.GP_CorpAddress1__c = 'Av: Dr. Chucri Zaidan, 1240 – Golden Tower – 17º andar - São Paulo';
        countrysettings.GP_Currency_Code__c ='BRL';
        countrysettings.GP_Currency_Format__c    = 'BRL: #####0.00';
        countrysettings.GP_Customer_Relations_Queue__c   = 'Brazil_Atendimento';
        countrysettings.GP_Date_Format__c   = 'dd/MM/yyyy';
        countrysettings.GP_Exclude_Terminated_Assets__c = false;
        countrysettings.GP_financialCorporationName__c  ='Banco Caterpillar S.A.';
        countrysettings.GP_HOVReportID__c   = '';
        countrysettings.GP_InterestLetter__c    = false;
        countrysettings.GP_InvoiceDelivery__c   = false;
        countrysettings.GP_isAddress_Change_Physical_Form_Req__c    = false;
        countrysettings.GP_is_late_change_group_required__c = false;
        countrysettings.GP_is_Portal_Allowed_to_View__c  = true;
        countrysettings.GP_Is_Receipt_date_required__c  = false;
        countrysettings.GP_Legal_Case_Enabled__c    =false;
        countrysettings.GP_DisableAddressChangeSelectContarct__c = false;
        
        countrysettings.TA_Locale__c = 'pt_BR';
        
        countrysettings.GP_OpenItemDetails__c = true;
        countrysettings.GP_Operating_Unit__c    = 'BR';
        countrysettings.GP_Primary_OU_Code__c   = 'BR';
        countrysettings.GP_Related_Receipts__c  = true;
        countrysettings.GP_Restricted_Branch_Code__c    = '';
        countrysettings.GP_Restricted_Legal_Status_Codes__c = '53';
        countrysettings.GP_SupportPhone__c  ='55 11 2109 2213';
        countrysettings.GP_WU_Payment__c    = false;
        countrysettings.Source_DB__c = 'BR';
        countrysettings.Off_Systems_Invoice_Page__c = true;
        countrysettings.Off_Systems_Next_Invoice_Date__c = true;
        countrysettings.OpenItemDetailsVerbageBrazil__c = true;
        countrysettings.GP_ContractView5__c = true;
        countrysettings.GP_Invoice__c = false;
        countrysettings.GP_is_InvoiceDeliveryPhysicalFormRequire__c= false;
        
        
        insert  countrysettings;
        
        Attachment a1 = new Attachment();
        a1.name='test-pt_BR';
        a1.Description = 'test';
        Blob b = Blob.valueOf('test');
        a1.body =  b;
        a1.parentId = countrysettings.id;
        insert a1;
        
    }    
    
    public static Account createTestAccount(string recordType){
        if (recordType != 'Commercial_Account_Type'){
            Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
        else{
            Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
            //Account_Country__c = 'CN'
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
    }
    
    public static Asset__c createTestPortalAsset(){
        Asset__c asset = new Asset__c();
        asset.name = 'test asset';
        asset.SerialNumber__c = '1234';
        insert asset;
        return asset;
    }
    
    public static Contract_c__c createTestPortalContract(){     
        GP_TestData.addLVLSettingsForTests();
        Contract_c__c cont = new Contract_c__c(
            Name = '001-test-000',
            Source__c = 'CN_CCFL_OU',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            Country_Code__c = 'CN'
        );
        insert cont;
        return cont;
    }
    
    public static Contract_c__c createTestPortalContract_Brazil(){  //kjhb added for brazil test class data 03/2018   
        Contract_c__c cont = new Contract_c__c(
            Name = 'FPS36247',
            Source__c = 'BR',
            Branch__c = 'BRAZIL',
            HOV_Invoices__c = '',
            Branch_Code__c = 'BR'
        );
        insert cont;
        return cont;
    }    
    
    public static User createTestBrazilUser(Contract_c__c cont){ //kjhb 03/2018 Brazil user with contract creation
        User user = createTestPortalUser_Brazil();
        
        //Put contract under user's account
        Account acct = [select id from Account where id in (select accountId from contact where id = :user.ContactId)];
        cont.account__c = acct.Id;
        update cont;
        
        insert new Contract_c__Share (ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        return user;
    }
    
    public static User createTestPortalUser_Brazil(){   //kjhb 03/2018 Brazil portal customer creation
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
            Reason_for_No_Email__c ='Does not have email address',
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
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'pt_BR',
            LanguageLocaleKey = 'pt_BR',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'Brazil', 
            Country__c = 'BRAZIL',
            Portal_Country__c ='BR',
            Portal_Locale__c ='pt_BR'
        );
        insert user;
        return user;
    }
    
    public static User createTestPortalUser(){  
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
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
            FPD_Office__c = 'China', 
            Country__c = 'CN',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
    public static User createTestRegistrationUser(){  
        
        
        User user = new User(
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest1',
            ProfileID = GP_Properties__c.getInstance('Customer Site Profile').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
    public static User createTestPortalUser(String locale){  
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest2@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest2',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'portest2',
            CommunityNickname = 'fpdporttest2',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = locale,
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
    public static Contract_c__c createTestPortalContract_US(){     
        Contract_c__c cont = new Contract_c__c(
            Name = '001-test-000',
            Source__c = 'CN_CCFL_OU',
            Branch__c = '11 Nashville',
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
    
    public static void setLLCustomer(){
        GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
        userData.isLeaseLoanUser__c = true;
        upsert userData;
    }
    
    public static void setDualCustomer(){
        GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
        userData.isLeaseLoanUser__c = true;
        upsert userData;
    }
    
    public static void setLLCACustomer(){
        GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
        
        userData.isLeaseLoanUser__c = true;
        upsert userData;
        
        system.debug('User data isLLUser ' + userData.isLeaseLoanUser__c);
        system.debug('User data Name ' + userData.Name);
        system.debug('User data id ' + userData.id);
        system.debug('User data last contract ' + userData.Last_Contract__c);
        
    }
    
    public static User getCustomerSiteUser(){
        return [select id from user where name = 'MyCatFinancial Site Guest User'];
    }
    
    
    
    public static list<User> getTestOwners(){
        return [SELECT Id FROM User WHERE profileId = :Admin_Setting__c.getInstance('Admin Profile ID').text_value__c
                                and isActive = true and id != :userinfo.getUserId() limit 3];
    }
    
    
    
    public static User createTestStandardUser(string username){
         // *** 08/20/19 Chetts1 ALM 2613 - Unison Standard User (Sales & Service) Profile name change
        String ProfileName;
        ProfileName = system.label.OEBS_Standard_Users;
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        User user = new User(
            email = uniqueName + '@test' + orgId + '.org',
                            Username = uniqueName + '@test' + orgId + '.org',
            FederationIdentifier = username,
            FirstName = 'Standard',
            LastName = 'User',
            Alias = 'stdtestt',
            CommunityNickname = username,
            ProfileID = [Select id from Profile where Name = :ProfileName LIMIT 1].id, //= 'Unison Standard User (Sales & Service)' limit 1].id,
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Chicago',
            EmailEncodingKey='UTF-8',
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
    public static User createTestAdminUser(string username){
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        User user = new User(
            email = uniqueName + '@test' + orgId + '.org',
                            Username = uniqueName + '@test' + orgId + '.org',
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
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
    
 public static void addLVLSettingsForTests(){
        VL_CountrySettings__c chinaSettings = new VL_CountrySettings__c();
        chinaSettings.Name = 'us';
        chinaSettings.Past_Due_Threshold__c = 1;
        chinaSettings.API_URL__c = 'https://www.myvisionlink.cn/APIService/SecurityService';
        chinaSettings.API_Password__c = 'FpdVL_1$';
        chinaSettings.API_Username__c = 'CCFLAPIProd';
        chinaSettings.Program_Type__c = 'CCFL.WH';
        chinaSettings.ConversionRate__c = 123.45;
        insert chinaSettings;
        
        insert new VisionLink_Properties__c( name = 'Environment', text_value__c = 'TRAIN');
    }
    
    public static User createTestDealerUser(){
        Account acct = createTestAccount('Dealer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltestDealer@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltestDealer',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            //ProfileID = GP_Properties__c.getInstance('Portal Partner ID').value__c,
            ProfileID = GP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert user;
        return user;
    }
}