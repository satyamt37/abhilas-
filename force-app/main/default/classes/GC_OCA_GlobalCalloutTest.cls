@isTest
global class GC_OCA_GlobalCalloutTest {
    @TestSetup
    public static void setupTestData(){
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.Name='testname';
        acc.BillingStreet='Test';
        acc.BillingCity='Test';
        acc.BillingState='Test';
        acc.BillingPostalCode='3435465';
        acc.Billing_Country_OCA__c='Test';
        update acc;
        Contract_c__c contract = GC_TestUtil.createContract(acc);
        User user = GC_TestUtil.createUser(acc);
        System.debug('acc'+acc);
        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
        // For Opportunity
        Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = acc.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        Test.startTest();
        insert opp;
        
        // for contact
        
        Contact contact = new Contact(
            AccountId = acc.id,
            LastName = acc.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            MobilePhone='12112 121212',
            MailingStreet='Test',
            MailingCity='Test',
            MailingState='Test',
            MailingPostalCode='3435465',
            MailingCountry='test',
            firstName='Test'
            
        );
        insert contact; 
        
        
        // for Online_Credit_Application
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = acc.Id;
        oca.Business_Contact__r=contact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = user.Id;
        oca.Opportunity__c = opp.Id;
        oca.Callouts_Completed__c = 'Bridger';
        insert oca;
        
        
        Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=true,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed',
            Co_Applicant_Type__c = 'Business'
        );
        insert existingOCAOwner;
        
        Online_Credit_Application_Owner__c existingOCAOwner1 = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=false,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed'
            
        );
        insert existingOCAOwner1;
         Online_Credit_Application_Owner__c existingOCAOwner2 = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=false,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Related_Party_Type__c = 'Owner1'
        );
        insert existingOCAOwner2;
       GP_Properties__c gp=new GP_Properties__c();
       gp.Name='GC_CA_Web_CLEARID_DPENV';
       gp.Long_Value__c='/PRE';
       gp.value__c='/PRE';
       insert gp;
        
       GP_Properties__c gp1=new GP_Properties__c();
       gp1.Name='GC_CA_Web_IDCheck';
       gp1.value__c='/searchPerson';
       insert gp1;
       
    }
    


    //Added by Ashwini K new methods to cover bridger code - last updated 15-05-2025 - Passing correct mdt details
    //Some of else part not covered GC_OCA_GlobalCallout looks like need to update mock data initialiseBridgerInsight 
    @isTest
    static void invokeBridgerTestNew1(){
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca.Account__c = acc.Id;
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = con.Id;
        update oca;
        GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'Bridger' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];    

        Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight()));
        GC_OCA_GlobalCallout.invokeBridger(oca,mdt,'test error',owners);
        Test.stopTest();
    }

    @isTest
    static void invokeBridgerTestNew2(){

        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca.Account__c = acc.Id;
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = con.Id;
        update oca;
        GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'Bridger' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];    

        Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight()));
        GC_OCA_GlobalCallout.invokeBridger(oca,mdt,'GC_OCA_Primary_Applicant',owners);
        Test.stopTest();
    }
    
    @isTest
    static void invokeBridgerTestNew3(){
        //Added by Ashwini K -This method will cover MX code portion for bridger
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca.Account__c = acc.Id;
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = con.Id;
        oca.OCA_Locale__c = 'es_MX';
        update oca;
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
        GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'Bridger' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];    
        Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight()));
        GC_OCA_GlobalCallout.invokeBridger(oca,mdt,'GC_OCA_Primary_Applicant',owners);
        Test.stopTest();
    }

    public static testMethod void invokeBridgeErrorrTest(){
        //Added by Ashwini K -This method will cover MX code portion for bridger
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca.Account__c = acc.Id;
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = con.Id;
        oca.OCA_Locale__c = 'es_MX';
        update oca;
        GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'Bridger' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];    

        Test.startTest();
            GC_OCA_GlobalCallout.invokeBridger(oca,mdt,'GC_OCA_Primary_Applicant',owners);
        Test.stopTest();
    }
    
    public static testMethod void getBusinessRequestTest(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Test.startTest();
        GC_OCA_GlobalCallout.getBusinessRequest(oca);
        Test.stopTest();
    }
    // Cover AU block for AU-79436 story
    public static testMethod void getBusinessRequest_Au_Test(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.OCA_Locale__c = 'en_AU';
        update oca;
        Test.startTest();
        GC_OCA_GlobalCallout.getBusinessRequest(oca);
        Test.stopTest();
    }

    public static testMethod void getBusinessRequest_Mx_Test(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.OCA_Locale__c = 'es_MX';
        update oca;
        Test.startTest();
        GC_OCA_GlobalCallout.getBusinessRequest(oca);
        Test.stopTest();
    }
    
    // Cover AU block for AU-79436 story
    public static testMethod void getIndividualRequest_Au_Test(){
        
        Online_Credit_Application_Owner__c ocao = [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                   Contact__r.MailingStreet,
                                                   Contact__r.MailingCity,
                                                   Contact__r.MailingState,
                                                   Contact__r.MailingPostalCode,
                                                   Contact__r.MailingCountry,
                                                   Contact__r.firstName,Co_Applicant_Type__c,
                                                   Contact__r.lastName,Screening__c,Second_Last_Name__c
                                                   from Online_Credit_Application_Owner__c  where Is_Primary__c=true Limit 1];
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.OCA_Locale__c = 'en_AU';
        update oca;
        Test.startTest();
        GC_OCA_GlobalCallout.getIndividualRequest(ocao, oca);
        Test.stopTest();

        
    }
    
    public static testMethod void getIndividualRequestTest(){
        Online_Credit_Application_Owner__c ocao=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                   Contact__r.MailingStreet,
                                                   Contact__r.MailingCity,
                                                   Contact__r.MailingState,
                                                   Contact__r.MailingPostalCode,
                                                   Contact__r.MailingCountry,
                                                   Contact__r.firstName,Co_Applicant_Type__c,
                                                   Contact__r.lastName,Screening__c,Second_Last_Name__c
                                                   from Online_Credit_Application_Owner__c  where Is_Primary__c=true Limit 1];
        
        Online_Credit_Application__c oca1=	[Select Id,name,Account__r.Name,
                                             OCA_Locale__c,
                                             Account__r.BillingStreet,
                                             Account__r.BillingCity,
                                             Account__r.BillingState,
                                             Account__r.BillingPostalCode,
                                             Account__r.Billing_Country_OCA__c,
                                             Business_Contact__r.Name,Mexico_Business_type__c
                                             from Online_Credit_Application__c Limit 1]; 
        
        GC_OCA_GlobalCallout.getIndividualRequest(ocao,oca1);
        
        Online_Credit_Application_Owner__c ocao1=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                    Contact__r.MailingStreet,
                                                    Contact__r.MailingCity,
                                                    Contact__r.MailingState,
                                                    Contact__r.MailingPostalCode,
                                                    Contact__r.MailingCountry,
                                                    Contact__r.firstName,
                                                    Contact__r.lastName,Screening__c,Co_Applicant_Type__c
                                                    from Online_Credit_Application_Owner__c  where Is_Primary__c=false Limit 1];
        
        GC_OCA_GlobalCallout.getIndividualRequest(ocao1,oca1);
       GC_OCA_GlobalCallout.getResourceProviderRequest(ocao,oca1);
       GC_OCA_GlobalCallout.getRealProprietorRequest(ocao,oca1);
       GC_OCA_GlobalCallout.getOwner1Request(ocao,oca1);


     //   GC_OCA_GlobalCallout.getResourceProviderRequest(ocao,oca1);


        
    }
    
    /*     public static void testEchoString() {              
// This causes a fake response to be generated
Test.setMock(WebServiceMock.class, new WebServiceMockImpl());

// Call the method that invokes a callout
Stub.createEmbeddedWidget(...);


}*/
    // Added by Rohit // updated by AK - passing correct mdt detail and test data records.
    //Some of else part not covered for payHistory looks like need to update mock data initialiseDWPayHistoryCA 
    @isTest
    static  void invokegetPayHistoryCATest(){
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);

        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca.Account__c = acc.Id;
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = con.Id;
        oca.OCA_Locale__c = 'en_CA';
        update oca;
        GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'DataWarehouse' AND Country_Name__c =:'CA' AND Type__c =:'CatCard'];    
        list < EBS_Instance__mdt > ebsList = [Select  MasterLabel,DWH_Instance__c From EBS_Instance__mdt Where MasterLabel =: GC_OCA_GlobalCallout.PAY_HISTORY ];
        
        Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseDWPayHistoryCA()));
        GC_OCA_GlobalCallout.invokegetPayHistoryCA(oca,mdt,'GC_OCA_Primary_Applicant',owners);
        Test.stopTest();
    }
    
    
    // Added by Rohit
    @isTest
    static void invokegetPayHistoryUSTest(){
        
        Account acc=[Select id,name,phone,rating,industry, Cust_Type_of_Business__c,
                     BillingStreet,
                     BillingCity,
                     BillingState,
                     BillingPostalCode,
                     Billing_Country_OCA__c
                     from Account Limit 1];
        
        Online_Credit_Application__c oca1=	[Select Id,name,Account__r.Name,
                                             Account__r.BillingStreet,Callouts_Completed__c,
                                             Account__r.BillingCity,
                                             Account__r.BillingState,
                                             Account__r.BillingPostalCode,
                                             Account__r.Billing_Country_OCA__c,
                                             Account__r.Registry_ID__c,
                                             Account__r.ShippingStreet,
                                             Account__r.ShippingCountry,
                                             Account__r.ShippingPostalCode,
                                             Business_Contact__c,
                                             Federal_Tax_ID_Number__c,
                                             Pay_History_Passed_Due__c,
                                             Retail_Pay_History__c
                                             from Online_Credit_Application__c Limit 1]; 
        
        GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        
        List<Online_Credit_Application_Owner__c> ocao1=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                          Contact__r.MailingStreet,
                                                          Contact__r.MailingCity,
                                                          Contact__r.MailingState,
                                                          Contact__r.MailingPostalCode,
                                                          Contact__r.MailingCountry,
                                                          Contact__r.firstName,
                                                          Contact__r.lastName,Screening__c
                                                          from Online_Credit_Application_Owner__c  where Is_Primary__c=false];
         Test.startTest();
        System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseDWPayHistoryUS()));
         GC_OCA_GlobalCallout.invokegetPayHistory(oca1,mdt,'GC_OCA_Primary_Applicant',ocao1);
         //    integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType res ='test';
              String resp = 'Test';
         Test.stopTest();
    }

        //Some of else part not covered for payHistory looks like need to update mock data initialiseDWPayHistoryUS 
        @isTest
        static void invokegetPayHistoryTest(){
            
            Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
            Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
            Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);
    
            Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
            List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
            owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
            owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
            oca.Account__c = acc.Id;
            oca.Opportunity__c = opp.Id;
            oca.Business_Contact__c = con.Id;
            update oca;
            GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'DataWarehouse' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];    
    
            Test.startTest();
            System.Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseDWPayHistoryUS()));
            GC_OCA_GlobalCallout.invokegetPayHistory(oca,mdt,'GC_OCA_Primary_Applicant',owners);
            Test.stopTest();
        }

    // Added by Rohit
    public static testMethod void getStaticValuesParentSettingsTest(){
        GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        GC_OCA_GlobalCallout.getStaticValuesParentSettings(mdt.Id);
        
    }
    
    // added by Rohit
    public static testMethod void initializePayHistoriesFromBridgerTest(){
        integrationsFpdCatComGetpayhistory.PartyType iP=new integrationsFpdCatComGetpayhistory.PartyType();
        string result= GC_OCA_GlobalCallout.initializePayHistoriesFromBridger(iP);
    }
    
    // added by Rohit
      public static testMethod void invokePrimaryApplicantIdVerificationTest(){
        
        GC_OCA_Callout_Mapping__mdt mdt = [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
       // GC_OCA_Callout_Static_Value__mdt mdt1;

          // Contact con=[Select Id,Name from Contact Limit 1];
     //   System.debug('con'+con);
       // Opportunity opp=[Select Id,name from opportunity Limit 1];
       // System.debug('opp'+opp);
        /*  Account acc1 = GC_TestUtil.createTestAccount('Commercial_Account_Type');
          acc1.Name='test1';
          acc1.BillingStreet='Test1';
           acc1.BillingCity='Test1';
           acc1.BillingState='Test1';
           acc1.BillingPostalCode='34354651';
           acc1.Billing_Country_OCA__c='Test1';
          insert acc1;
		*/
         Account theAccount=GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type'); 
           System.debug('acc'+theAccount);
          Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = theAccount.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
       // Test.startTest();
        insert opp;
        
        // for contact
        
        Contact contact = new Contact(
            AccountId = theAccount.id,
            LastName = theAccount.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            MobilePhone='12112 121212',
            MailingStreet='Test',
            MailingCity='Test',
            MailingState='Test',
            MailingPostalCode='3435465',
            MailingCountry='test',
            firstName='Test'
            
        );
        insert contact; 
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
          User user = GC_TestUtil.createUser(theAccount);
         oca.Account__c = theAccount.Id;
         oca.Business_Contact__r=contact;
         oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
         oca.ownerId = user.Id;
         oca.Opportunity__c = opp.Id;
         insert oca;
              List<Online_Credit_Application_Owner__c> existingOCAOwner1 = new  List<Online_Credit_Application_Owner__c>();
            Online_Credit_Application_Owner__c OCAOwner= new Online_Credit_Application_Owner__c(
        Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=true,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed'
        );
         existingOCAOwner1.add(OCAOwner);
        insert existingOCAOwner1;
           List<Online_Credit_Application_Owner__c> ocao1=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                          Contact__r.MailingStreet,
                                                          Contact__r.MailingCity,
                                                          Contact__r.MailingState,
                                                          Contact__r.MailingPostalCode,
                                                          Contact__r.MailingCountry,
                                                          Contact__r.firstName,
                                                          Contact__r.lastName,Screening__c
                                                          from Online_Credit_Application_Owner__c  where Is_Primary__c=false];
                List<Online_Credit_Application_Owner__c> ocao2=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                          Contact__r.MailingStreet,
                                                          Contact__r.MailingCity,
                                                          Contact__r.MailingState,
                                                          Contact__r.MailingPostalCode,
                                                          Contact__r.MailingCountry,
                                                          Contact__r.firstName,
                                                          Contact__r.lastName,Screening__c
                                                          from Online_Credit_Application_Owner__c  where Online_Credit_Application__c=:oca.Id AND Is_Primary__c=true];
            System.debug('oca1 '+ocao1);
            // GC_OCA_ClearIDCallout.responseWrapper res = new GC_OCA_ClearIDCallout.responseWrapper();
            // GC_OCA_ClearIDCallout.cls_status status = new GC_OCA_ClearIDCallout.cls_status();
            // status.statusCode = 
            // res.status
            String res = '{ "transactionId": "OCA-CLEARID-123", "status": { "statusCode": "200", "subStatusCode": "200" }, "personEntitiesCount": 1, "entitiesWithMaxScore": [ { "entityIdentifier": "P1__MTYwNzg0NTcyNzc", "recordNumber": "1", "totalScore": "52.50" } ] }';
        //  String res ='{corporateFilingsRiskScore=null, entitiesWithMaxScore=null, entityCount=0, personRiskScore=null, status=cls_status:[statusCode=200, subStatusCode=500], transactionId=OCA-CLEARID-123}';
          Test.startTest();
          Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(res));
          // Test.setMock(HttpCalloutMock.class, new GC_OCA_IdVerfication_MockHttpResponse(GC_OCA_IdVerfication_MockHttpResponse.GETSTATUS_RESPONSE,200));
           GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(oca,mdt,'GC_OCA_Primary_Applicant',ocao1);
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('{"example":""}'));
          // Test.setMock(HttpCalloutMock.class, new GC_OCA_IdVerfication_MockHttpResponse(GC_OCA_IdVerfication_MockHttpResponse.GETSTATUS_RESPONSE,200));
            GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(oca,mdt,'GC_OCA_Primary_Applicant',ocao1);
         //   Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator('{"example":""}'));
          // Test.setMock(HttpCalloutMock.class, new GC_OCA_IdVerfication_MockHttpResponse(GC_OCA_IdVerfication_MockHttpResponse.GETSTATUS_RESPONSE,200));
         //   GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(oca,mdt,'GC_OCA_Primary_Applicant',existingOCAOwner1);
        Test.stopTest();     
          // GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(oca,mdt,'GC_OCA_Primary_Applicant',);
     
    }
        global class MockHttpResponseGenerator implements HttpCalloutMock {
            String sampleResponseBody = '' ; // generate the body here
            MockHttpResponseGenerator(String res){
                sampleResponseBody=res;
            }
            MockHttpResponseGenerator(){}
        // Implement this interface method
      global HTTPResponse respond(HTTPRequest req) {
          HttpResponse res = new HttpResponse();
          res.setHeader('Content-Type', 'application/json');
          res.setBody(sampleResponseBody);
          res.setStatusCode(200);
          //res.entityCount(0);
          return res;
      }
  }
    
    
    // added by Rohit
     public static testMethod void resetPayHistoryToNone(){
         GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
        Online_Credit_Application__c oca1=	[Select Id,name,Account__r.Name,
                                             Account__r.BillingStreet,
                                             Account__r.BillingCity,
                                             Account__r.BillingState,
                                             Account__r.BillingPostalCode,
                                             Account__r.Billing_Country_OCA__c,
                                             Account__r.BillingCountry,
                                             Business_Contact__c,
                                             Federal_Tax_ID_Number__c,
                                             Pay_History_Passed_Due__c,
                                             Retail_Pay_History__c
                                             from Online_Credit_Application__c Limit 1]; 
        Test.startTest();
        GC_OCA_GlobalCallout.resetPayHistoryToNone(oca1,mdt);
        Test.stopTest(); 
    }
    
    // added by Rohit
     public static testMethod void processPayHistoryTest(){
          GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
          Online_Credit_Application__c oca1=	[Select Id,name,Account__r.Name,
                                             Account__r.BillingStreet,
                                             Account__r.BillingCity,
                                             Account__r.BillingState,
                                             Account__r.BillingPostalCode,
                                             Account__r.Billing_Country_OCA__c,
                                             Account__r.BillingCountry,
                                             Business_Contact__c,
                                             Federal_Tax_ID_Number__c,
                                             Pay_History_Passed_Due__c,
                                             Retail_Pay_History__c
                                             from Online_Credit_Application__c Limit 1]; 
        
         integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType  respEle = new integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType();    
        integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType payType = new integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType();
        respEle.PayHistoryResponse = payType;
        integrationsFpdCatComGetpayhistory.PartyType parType = new integrationsFpdCatComGetpayhistory.PartyType();
        parType.TotalContracts = '2';
        parType.ActiveContracts = '1';
        parType.TimesInvoiced = '1';
        parType.LegalStatus = 'testStatus';
        parType.CurrentDelinquentContracts = 'testDelContracts';
        parType.ActiveContractsPast36Months = 'testContract36';
        parType.ActivePayHistoryInYears = '3';
        parType.ActivePayMonthsPast36Months = 'testMonth36';
        parType.PastDueInvcP31Past24Months = 'Past31';
        parType.PastDueInvcP61Past24Months = 'Past61';
        parType.PastDueInvcP91Past24Months = 'Past91';
        parType.TotalCtrctInvcPast24Months = 'ctinv24';
        parType.PastDueRatePast24Months = 'testRate';
        parType.Currency_x = 'testCurrency';
        parType.AmountPastDue1 = '123';
        parType.TimesPastDue1 = '1';
        parType.LastPastDueDate1 = '02/25/2022';
        parType.AmountPastDue30 = '321';
        parType.TimesPastDue30 = '2';
        parType.LastPastDueDate30 = '02/26/2022';
        parType.AmountPastDue60 = '987';
        parType.TimesPastDue60 = '1';
        parType.LastPastDueDate60 = '02/05/2022';
        parType.AmountPastDue90 = '654';
        parType.TimesPastDue90 = '0';
        parType.LastPastDueDate90 = '01/20/2022';
        parType.RegistryId = '65478912';
        parType.AccountNumber = '32159786';
        parType.AccountName = 'TestAccount';
        parType.Address = '123 Main St';
        parType.City = 'Test City';
        parType.State = 'NY';
        parType.Country = 'US';
        parType.ZipCode = '65231';
        parType.TaxIdNum = '1237895';
        parType.TaxRefNum = '1236541';
        parType.DataSource = 'testSource';
        parType.PartyNumber = '123645';
        parType.OrgUnitCode = '481526';
        parType.CustomerNetInvestmentAmount = '45789';
        parType.MatchCount = '2';
        
        payType.Party = parType;
	   //GC_OCA_GlobalCallout.resetPayHistoryToNone(payType,oca1);
	   //added by ankita 
        Test.startTest();
        integrationsFpdCatComGetpayhistory.PartyType iP=new integrationsFpdCatComGetpayhistory.PartyType();
        GC_OCA_GlobalCallout.processPayHistory(iP,oca1,mdt);
        Test.stopTest(); 
     }

    // added by AK to cover AU condition
         public static testMethod void processPayHistoryTestAU(){
            GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt where Country_Name__c = 'AU' and CallOut__c ='DataWarehouse'];
            Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
            // oca.Mexico_Business_type__c = false;
            oca.OCA_Locale__c ='en_AU';
            update oca;
            oca = GC_OnlineCreditAppController.getOCAById(oca.Id);
          
           integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType  respEle = new integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType();    
          integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType payType = new integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType();
          respEle.PayHistoryResponse = payType;
          integrationsFpdCatComGetpayhistory.PartyType parType = new integrationsFpdCatComGetpayhistory.PartyType();
          parType.TotalContracts = '2';
          parType.ActiveContracts = '1';
          parType.TimesInvoiced = '1';
          parType.LegalStatus = 'testStatus';
          parType.CurrentDelinquentContracts = 'testDelContracts';
          parType.ActiveContractsPast36Months = 'testContract36';
          parType.ActivePayHistoryInYears = '3';
          parType.ActivePayMonthsPast36Months = 'testMonth36';
          parType.PastDueInvcP31Past24Months = 'Past31';
          parType.PastDueInvcP61Past24Months = 'Past61';
          parType.PastDueInvcP91Past24Months = 'Past91';
          parType.TotalCtrctInvcPast24Months = 'ctinv24';
          parType.PastDueRatePast24Months = 'testRate';
          parType.Currency_x = 'testCurrency';
          parType.AmountPastDue1 = '123';
          parType.TimesPastDue1 = '1';
          parType.LastPastDueDate1 = '02/25/2022';
          parType.AmountPastDue30 = '321';
          parType.TimesPastDue30 = '2';
          parType.LastPastDueDate30 = '02/26/2022';
          parType.AmountPastDue60 = '987';
          parType.TimesPastDue60 = '1';
          parType.LastPastDueDate60 = '02/05/2022';
          parType.AmountPastDue90 = '654';
          parType.TimesPastDue90 = '0';
          parType.LastPastDueDate90 = '01/20/2022';
          parType.RegistryId = '65478912';
          parType.AccountNumber = '32159786';
          parType.AccountName = 'TestAccount';
          parType.Address = '123 Main St';
          parType.City = 'Test City';
          parType.State = 'NY';
          parType.Country = 'US';
          parType.ZipCode = '65231';
          parType.TaxIdNum = '1237895';
          parType.TaxRefNum = '1236541';
          parType.DataSource = 'testSource';
          parType.PartyNumber = '123645';
          parType.OrgUnitCode = '481526';
          parType.CustomerNetInvestmentAmount = '45789';
          parType.MatchCount = '2';
          
          payType.Party = parType;
         //GC_OCA_GlobalCallout.resetPayHistoryToNone(payType,oca1);
        integrationsFpdCatComGetpayhistory.PartyType iP=new integrationsFpdCatComGetpayhistory.PartyType();
        Test.startTest(); 
        GC_OCA_GlobalCallout.processPayHistory(iP,oca,mdt); 
        Test.stopTest(); 
        }
    // for Bridger added by Rohit
    public static  bridgerinsightLexisnexisComWebservice.SearchResponse_element initialiseBridgerInsight(){
               bridgerinsightLexisnexisComWebservice.SearchResponse_element respEle=new bridgerinsightLexisnexisComWebservice.SearchResponse_element();
            
            bridgerinsightLexisnexisComWebservice.BIError bIError=new bridgerinsightLexisnexisComWebservice.BIError();
            bIError.Message='test';
            bIError.Code=400;
            
            bridgerinsightLexisnexisComWebservice.BIClientReference biRes=new bridgerinsightLexisnexisComWebservice.BIClientReference();
            biRes.Reference='test';
            
            bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires bIPass=new bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires();
            bIPass.Days=120;
            
            bridgerinsightLexisnexisComWebservice.BIName name = new bridgerinsightLexisnexisComWebservice.BIName();
            name.Business = 'testBusiness';
            name.First = 'testFirst';
            name.Full = 'testFull';
            name.Generation = 'testGeneration';
            name.Last = 'testLast';
            name.Middle = 'testMiddle';
            name.Text = '123Test';
            name.Title = 'testTitle';
            
            List< bridgerinsightLexisnexisComWebservice.BIRecord>biList=new   List< bridgerinsightLexisnexisComWebservice.BIRecord>();
            bridgerinsightLexisnexisComWebservice.BIRecord bIRecord=new  bridgerinsightLexisnexisComWebservice.BIRecord ();
            bIRecord.Status='200';
            bIRecord.Record=132432434;
            bIRecord.RequestIndex=3;
            bIRecord.ResultID=12324343;
            biList.add(bIRecord);
            bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo biInfo=new bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo();
            biInfo.EntityType='test';
            biInfo.WireType='test';
            biInfo.Gender='male';
            biInfo.AccountAmount='6435656';
            biInfo.AccountDate='12/12/2022';
            biInfo.AccountGroupId='864564765';
            biInfo.AccountOtherData='test';
            biInfo.AccountProviderId='4356456';
            biInfo.AccountType='test';
            biInfo.WireContext='test';
            biInfo.SearchDate= date.newInstance(2022, 02, 01);
            biInfo.Name=name;
            
            bridgerinsightLexisnexisComWebservice.BIWatchList biWatch=new bridgerinsightLexisnexisComWebservice.BIWatchList();
            bridgerinsightLexisnexisComWebservice.BIInstantID biInstance=new bridgerinsightLexisnexisComWebservice.BIInstantID();
            bridgerinsightLexisnexisComWebservice.BIBusinessInstantID  biBussines=new bridgerinsightLexisnexisComWebservice.BIBusinessInstantID ();
            bridgerinsightLexisnexisComWebservice.BIFraudPoint biPoint=new bridgerinsightLexisnexisComWebservice.BIFraudPoint();
            bridgerinsightLexisnexisComWebservice.BIInstantIDIntl biDIntl=new bridgerinsightLexisnexisComWebservice.BIInstantIDIntl();
            
            
            bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord biArray=new bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord();
            biArray.Record=biList;
            
            
            bridgerinsightLexisnexisComWebservice.BISearchResponse x_respo = new bridgerinsightLexisnexisComWebservice.BISearchResponse();
            
            x_respo.Error=bIError;
            x_respo.ClientReference=biRes;
            x_respo.DaysUntilPasswordExpires=bIPass;
            x_respo.RecordList=biArray;
            
            
            
            bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord testRecord = new bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord();
            List<bridgerinsightLexisnexisComWebservice.BIRecord> recordArray = new List<bridgerinsightLexisnexisComWebservice.BIRecord>();
            testRecord.Record = recordArray;
            
            
            
            bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo detailInfo = new bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo();
            detailInfo.EntityType = 'testEntity';
            detailInfo.WireType = 'testWire';
            detailInfo.Gender = 'testGender';
            detailInfo.AccountAmount = '124578';
            detailInfo.AccountDate = '2/1/2022';
            detailInfo.AccountGroupId = '1234';
            detailInfo.AccountOtherData = '456789';
            detailInfo.AccountProviderId = '654321';
            detailInfo.AccountType = 'testType';
            detailInfo.WireContext = 'testContext';
            detailInfo.SearchDate = Datetime.now();
            
            bridgerinsightLexisnexisComWebservice.BIRecord newRecord = new bridgerinsightLexisnexisComWebservice.BIRecord();
            newRecord.Status = 'testStatus';
            newRecord.record = 123456789;
            newRecord.RequestIndex = 1;
            newRecord.ResultID = 1232132123;
            newRecord.RecordDetailInfo=detailInfo;
            
            bridgerinsightLexisnexisComWebservice.BIClientReference testReference = new bridgerinsightLexisnexisComWebservice.BIClientReference();
            testReference.Reference = 'testReference';
            
            bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires testDay = new bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires();
            testDay.Days = 10;
        
        	 System.debug('respEle '+respEle);
       		 return respEle;
            
        
    }
    
    
    public static  integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType initialiseDWPayHistoryCA(){
        integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType  respEle = new integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoResponseType();
        respEle.transactionId = '984525';
        integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType payType = new integrationsFpdCatGetpayhistoryCA.PayHistoryResponseType();
        respEle.PayHistoryResponse = payType;
        integrationsFpdCatComGetpayhistory.PartyType parType = new integrationsFpdCatComGetpayhistory.PartyType();
        parType.TotalContracts = '2';
        parType.ActiveContracts = '2';
        parType.TimesInvoiced = '1';
        parType.LegalStatus = 'testStatus';
        parType.CurrentDelinquentContracts = 'testDelContracts';
        parType.ActiveContractsPast36Months = 'testContract36';
        parType.ActivePayHistoryInYears = '3';
        parType.ActivePayMonthsPast36Months = 'testMonth36';
        parType.PastDueInvcP31Past24Months = 'Past31';
        parType.PastDueInvcP61Past24Months = 'Past61';
        parType.PastDueInvcP91Past24Months = 'Past91';
        parType.TotalCtrctInvcPast24Months = 'ctinv24';
        parType.PastDueRatePast24Months = 'testRate';
        parType.Currency_x = 'testCurrency';
        parType.AmountPastDue1 = '123';
        parType.TimesPastDue1 = '1';
        parType.LastPastDueDate1 = '02/25/2022';
        parType.AmountPastDue30 = '321';
        parType.TimesPastDue30 = '2';
        parType.LastPastDueDate30 = '02/26/2022';
        parType.AmountPastDue60 = '987';
        parType.TimesPastDue60 = '1';
        parType.LastPastDueDate60 = '02/05/2022';
        parType.AmountPastDue90 = '654';
        parType.TimesPastDue90 = '0';
        parType.LastPastDueDate90 = '01/20/2022';
        parType.RegistryId = '65478912';
        parType.AccountNumber = '32159786';
        parType.AccountName = 'TestAccount';
        parType.Address = '123 Main St';
        parType.City = 'Test City';
        parType.State = 'NY';
        parType.Country = 'US';
        parType.ZipCode = '65231';
        parType.TaxIdNum = '1237895';
        parType.TaxRefNum = '1236541';
        parType.DataSource = 'testSource';
        parType.PartyNumber = '123645';
        parType.OrgUnitCode = '481526';
        parType.CustomerNetInvestmentAmount = '45789';
        parType.MatchCount = '2';
        
        payType.Party = parType;
        
        
        integrationsFpdCatGetpayhistoryCA.ResponseStatusType resType = new integrationsFpdCatGetpayhistoryCA.ResponseStatusType();
        resType.RESPONSE_CODE = '200';
        resType.RESPONSE_MESSAGE = 'Success';
        resType.RESPONSE_SEVERITY = 'low';
        payType.RESPONSE_STATUS = resType;
        
       integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoType payHistory = new integrationsFpdCatGetpayhistoryCA.getPayHistoryByCustomerInfoType();
        payHistory.country = 'TestCountry';
        payHistory.name = 'TestName';
        payHistory.postalCode = 'TestCode';
        payHistory.streetAddress = 'TestAddress';
        payHistory.transactionId = '1234569';
	        
        // respEle.SearchResult=x_respo;
        System.debug('respEle '+respEle);
        return respEle;
     
    }
    
        
        // for US
    // public static  integrationsFpdCatComGetpayhistory.getPayHistoryByTaxIdSFResponseType initialiseDWPayHistoryUS(){
         public static  integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType initialiseDWPayHistoryUS(){
     	integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType respEle=new integrationsFpdCatComGetpayhistory.getPayHistoryByCustomerInfoResponseType();
		respEle.transactionId='984525';     
        integrationsFpdCatComGetpayhistory.PayHistoryResponseType payHistoryType=new  integrationsFpdCatComGetpayhistory.PayHistoryResponseType ();
        respEle.PayHistoryResponse=payHistoryType;
        integrationsFpdCatComGetpayhistory.PartyType parType=new integrationsFpdCatComGetpayhistory.PartyType();   
        parType.TotalContracts = '2';
        parType.ActiveContracts = '2';
        parType.TimesInvoiced = '1';
        parType.LegalStatus = 'testStatus';
        parType.CurrentDelinquentContracts = 'testDelContracts';
        parType.ActiveContractsPast36Months = 'testContract36';
        parType.ActivePayHistoryInYears = '3';
        parType.ActivePayMonthsPast36Months = 'testMonth36';
        parType.PastDueInvcP31Past24Months = 'Past31';
        parType.PastDueInvcP61Past24Months = 'Past61';
        parType.PastDueInvcP91Past24Months = 'Past91';
        parType.TotalCtrctInvcPast24Months = 'ctinv24';
        parType.PastDueRatePast24Months = 'testRate';
        parType.Currency_x = 'testCurrency';
        parType.AmountPastDue1 = '123';
        parType.TimesPastDue1 = '1';
        parType.LastPastDueDate1 = '02/25/2022';
        parType.AmountPastDue30 = '321';
        parType.TimesPastDue30 = '2';
        parType.LastPastDueDate30 = '02/26/2022';
        parType.AmountPastDue60 = '987';
        parType.TimesPastDue60 = '1';
        parType.LastPastDueDate60 = '02/05/2022';
        parType.AmountPastDue90 = '654';
        parType.TimesPastDue90 = '0';
        parType.LastPastDueDate90 = '01/20/2022';
        parType.RegistryId = '65478912';
        parType.AccountNumber = '32159786';
        parType.AccountName = 'TestAccount';
        parType.Address = '123 Main St';
        parType.City = 'Test City';
        parType.State = 'NY';
        parType.Country = 'US';
        parType.ZipCode = '65231';
        parType.TaxIdNum = '1237895';
        parType.TaxRefNum = '1236541';
        parType.DataSource = 'testSource';
        parType.PartyNumber = '123645';
        parType.OrgUnitCode = '481526';
        parType.CustomerNetInvestmentAmount = '45789';
        parType.MatchCount = '2';
        payHistoryType.Party = parType;
         
        integrationsFpdCatComGetpayhistory.ResponseStatusType resStatusType=new integrationsFpdCatComGetpayhistory.ResponseStatusType();
        resStatusType.RESPONSE_CODE = '200';
        resStatusType.RESPONSE_MESSAGE = 'Success';
        resStatusType.RESPONSE_SEVERITY = 'low';
        payHistoryType.RESPONSE_STATUS = resStatusType;
          System.debug('respEleUS '+respEle);
        return respEle;
         
     }
    
    // added by Rohit 
   
     public static testMethod void invokeClearIdBusinessVerificationTest(){
        GC_OCA_Callout_Mapping__mdt mdt=   [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Limit 1];
         Online_Credit_Application__c oca1=	[Select Id,name,Account__r.Name,
                                             Account__r.BillingStreet,
                                             Account__r.BillingCity,
                                             Account__r.BillingState,
                                             Account__r.BillingPostalCode,
                                             Account__r.Billing_Country_OCA__c,
                                             Business_Contact__c,
                                             Federal_Tax_ID_Number__c,
                                             Pay_History_Passed_Due__c,
                                             Retail_Pay_History__c
                                             from Online_Credit_Application__c Limit 1]; 
           List<Online_Credit_Application_Owner__c> ocao1=  [Select id,name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                          Contact__r.MailingStreet,
                                                          Contact__r.MailingCity,
                                                          Contact__r.MailingState,
                                                          Contact__r.MailingPostalCode,
                                                          Contact__r.MailingCountry,
                                                          Contact__r.firstName,
                                                          Contact__r.lastName,Screening__c
                                                          from Online_Credit_Application_Owner__c  where Is_Primary__c=false];
           GC_OCA_GlobalCallout.invokeClearIdBusinessVerification(oca1,mdt,'GC_OCA_Primary_Applicant',ocao1);
    } 

        // Added by Ashwini - Inline mock class ESC callut method - last updated 13-05-2025
        private class MockGC_OCA_CA_ESC_Callout implements HttpCalloutMock {
            public HTTPResponse respond(HTTPRequest req) {
                HttpResponse res = new HttpResponse();
                res.setHeader('Content-Type', 'application/json');
                res.setStatusCode(200);
    
                // Mock JSON response
                res.setBody('{' +
                    '"transactionId": "12345",' +
                    '"Results": [{' +
                        '"IsActive": true,' +
                        '"CorpName": "Test Corp",' +
                        '"CorpNumber": "123ABC",' +
                        '"NameScore": 1.0,' +
                        '"JurisdictionScore": 1.0,' +
                        '"CorpStatus": "Active"' +
                    '}]' +
                '}');
                return res;
            }
        }
        
    // Added by Ashwini -to cover ESC callut test methods - last updated 13-05-2025
    public static testMethod void invokeCAESCBusinessSearchTestFailCase(){
        
     Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();
     List<Online_Credit_Application_Owner__c> ocao=  [Select id,ID_Check_Complete__c from Online_Credit_Application_Owner__c Limit 1];
     
     GC_OCA_Callout_Mapping__mdt mdt = [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt Where CallOut__c =: 'ESC' Limit 1];
     List<GC_OCA_Callout_Static_Value__mdt> mdt1 = new List<GC_OCA_Callout_Static_Value__mdt> ([Select id,Attribute_Value__c,Attribute_Name__c from GC_OCA_Callout_Static_Value__mdt Where GC_OCA_Callout_Mapping__c =: mdt.Id]);

       Test.startTest(); 
       GC_OCA_GlobalCallout.invokeCAESCBusinessSearch(ocaData,mdt,'GC_OCA_Review',ocao);
       Test.stopTest();
        
        //assertions
        Online_Credit_Application__c updatedOcaData = [SELECT ID_Check_Complete__c, SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :ocaData.Id];
        System.debug('updatedOcaData ==' + updatedOcaData);
       // System.assertEquals('Callout Failed', updatedOcaData.ID_Check_Complete__c);
        System.assertEquals('Callout Failed', updatedOcaData.SoS_Status__c);
        
}

@isTest
static void invokeCAESCBusinessSearchTestSuccessCase() {
    Test.setMock(HttpCalloutMock.class, new MockGC_OCA_CA_ESC_Callout());

    Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord();

    List<Online_Credit_Application_Owner__c> ocao = [SELECT Id, ID_Check_Complete__c FROM Online_Credit_Application_Owner__c LIMIT 1];

    GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'ESC' Limit 1];
    List<GC_OCA_Callout_Static_Value__mdt> mdt1 = [SELECT Id, Attribute_Value__c, Attribute_Name__c FROM GC_OCA_Callout_Static_Value__mdt WHERE GC_OCA_Callout_Mapping__c = : mdt.Id];

    insert new GP_Properties__c(Name = 'GC_CA_Web_ESC_DPENV', Long_Value__c = '/PRE', Value__c = '/PRE');
    insert new GP_Properties__c(Name = 'GC_CA_Web_ESC_URL', Value__c = '/searchPerson');

    Test.startTest(); 
    GC_OCA_GlobalCallout.invokeCAESCBusinessSearch(ocaData, mdt, 'GC_OCA_Review', ocao);
    Test.stopTest();

    // Assert
    Online_Credit_Application__c updatedOcaData = [SELECT ID_Check_Complete__c, SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :ocaData.Id];
    System.assertEquals('Yes', updatedOcaData.ID_Check_Complete__c);
    System.assertEquals('Active', updatedOcaData.SoS_Status__c);
}
    
     public static testMethod void getBusinessContactRequestTest(){
        
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();

        Test.startTest();   
        GC_OCA_GlobalCallout.getBusinessContactRequest(oca);
        Test.stopTest();   
        
    }


    static testMethod void testConstants(){
        
        system.assertEquals(GC_OCA_GlobalCallout.PAY_HISTORY , 'Pay History');
        system.assertEquals(GC_OCA_GlobalCallout.PASSED , 'Passed');
        system.assertEquals(GC_OCA_GlobalCallout.NOT_PASSED , 'Not Passed');
        system.assertEquals(GC_OCA_GlobalCallout.CALLOUT_FAILED , 'Callout Failed');
        system.assertEquals(GC_OCA_GlobalCallout.NULL_RESPONSE , 'Response is null');
    }

 public static testMethod void initializePayHistoriesFromBridgerMXTest(){
        integrationsFpdCatComGetpayhistory.PartyType iP=new integrationsFpdCatComGetpayhistory.PartyType();
        string result= GC_OCA_GlobalCallout.initializePayHistoriesFromBridgerMX(iP);
    }

   //Added by Ashwini to cover static values method- last updated 14-05-2025
    @isTest
static void getStaticValuesRequestTest() {

    GC_OCA_Callout_Mapping__mdt mdt = [SELECT Id, CallOut__c, Error_Queue_Name__c, Functionality_Name__c, CaseSubject__c,Country_Name__c FROM GC_OCA_Callout_Mapping__mdt WHERE CallOut__c = : 'Bridger' AND Country_Name__c =:'US' AND Type__c =:'CatCard'];
    Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= GC_OCA_GlobalCallout.getStaticValuesChildSettingsMap(mdt.Id); 
    Test.startTest(); 
    bridgerinsightLexisnexisComWebservice.AssignResultsTo clAssignResultsTo = GC_OCA_GlobalCallout.getStaticValuesRequest(mdt.Id,childSettingMap);
    Test.stopTest();

    // Assert
    // Online_Credit_Application__c updatedOcaData = [SELECT ID_Check_Complete__c, SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :ocaData.Id];
    // System.assertEquals('Yes', updatedOcaData.ID_Check_Complete__c);
    // System.assertEquals('Active', updatedOcaData.SoS_Status__c);
}
    
      // Mock response class for HTTP callout
  /*  public class BusinessVerificationMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            // Simulate expected JSON response from the Business Verification API
            res.setBody('{ "transactionId": "OCA-000287141","correlationId": "7bfc2c6d-92d2-487b-8c84-b6bb22d03930","inquiryMemberNumber": "999FZ18770","commercialBusinessVerificationReport": {  "verificationStatus": "Needs Review","errorCode": "814","errorDescription": "Unable to Find a Match - No Company SSN or Tax ID was Supplied on Input - Addition of Company SSN or Tax ID May Provide Enough Information to Match", "ofacResponse": { "responseCode": "N", "responseCodeDescription": "OFAC No Match", "matchStatus": [] },"indexes": [ { "name": "Business Verification Index","value": "20", "range": "1-100","asOfDate": "2025-08-04","reasons": { "reason1": {"code": "A", "description": "Overall Business Information Match"}},"type": "COMMERCIAL" }]},"inputRequest": {  "businessSubject": {"name": { "businessName": "TestSIT"}, "address": {  "addressLine1": "6 Brickyard Rd", "city": "Leicster","state": "CA","postalCode": "01524"},"phoneNumber": "8087654321"},"preferences": { "includeTINValidation": "N", "includeBusinessVerification": "Y" }}}');
            return res;
        }
    }
    
    @isTest
    static void testInvokeBusinessVerification_HttpCallout() {
        // Register mock callout
        Test.setMock(HttpCalloutMock.class, new BusinessVerificationMock());

        // Setup test data
        Account acc = GC_OCA_TestDataGenerator.createAccount('Test Account', 'Customer_Account_Type');
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);

        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
            Business_Phone__c = '9876543210',
            Business_Phone_Country_Code__c = '91'
        );
        insert oca;

        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            IDV_Mobile_Number__c = '7709815496',
            IDV_Mobile_Number_Country_Code__c = 'US (+1)'
        );
        insert owner;

        List<Online_Credit_Application_Owner__c> ownerList = [
            SELECT Id, Online_Credit_Application__c FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id
        ];

        List<GC_OCA_Callout_Mapping__mdt> settingsList = [
            SELECT Id, CallOut__c FROM GC_OCA_Callout_Mapping__mdt 
            WHERE Functionality_Name__c = 'EQF Business Verification' LIMIT 1
        ];

        Test.startTest();
        GC_OCA_GlobalCallout.invokeBusinessVerification(
            oca,
            ownerList,
            settingsList[0],
            'GC_OCA_EQF_Business_Verification'
        );
        Test.stopTest();

        // Verify expected update
       // oca = [SELECT ID_Check_Complete__c, SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        //System.assertEquals('Yes', oca.ID_Check_Complete__c);
       // System.assertEquals('Success', oca.SoS_Status__c);
    }*/
    
    //test method for initiate liveness status
    @isTest
    static void testInvokeDocVerificationStatus() {
        // Set HTTP mock
        Test.setMock(HttpCalloutMock.class, new MockDocVerifyStatusResponse());

        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create OCA
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
           // Name = 'OCA-0001',
            Business_Phone_Country_Code__c = '1',
            Business_Phone__c = '1234567890'
        );
        insert oca;

        // Create Owner
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            ID_Check_Complete__c = 'Yes'
        );
        insert owner;
        String refId = '152f3f04-e061-4a8a-8ce5-d58c21aa4f1f';
        List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>{ owner };
        // Fetch metadata record
        GC_OCA_Callout_Mapping__mdt setting = [
            SELECT Id, callout__c FROM GC_OCA_Callout_Mapping__mdt 
            WHERE DeveloperName = 'US_EQF_Liveness_Status_Callout' LIMIT 1
        ];
		
        Test.startTest();
        GC_OCA_GlobalCallout.invokeDocVerificationStatus(oca, setting, owner,refId,true);
        Test.stopTest();

        // Re-query to verify updates
        oca = [SELECT SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        owner = [SELECT ID_Check_Complete__c, Document_Verification_Trust_Status__c FROM Online_Credit_Application_Owner__c WHERE Id = :owner.Id];

       // System.assertEquals('Active', oca.SoS_Status__c);
        //System.assertEquals('Y', owner.Document_Verification_Trust_Status__c);
        //System.assertEquals('Yes', owner.ID_Check_Complete__c);
    }

    // Mock callout
    class MockDocVerifyStatusResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{\n' +
                '  "transactionId": "OCA-0001",\n' +
                '  "referenceTransactionId": "ref-001",\n' +
                '  "consumerId": "CID-001",\n' +
                '  "status": {\n' +
                '    "statusCode": "200",\n' +
                '    "message": "SUCCESS",\n' +
                '    "severity": "INFO"\n' +
                '  },\n' +
                '  "details": [\n' +
                '    { "key": "documentVerificationTrust", "value": "Y" }\n' +
                '  ],\n' +
                '  "documentDetails": {\n' +
                '    "firstname": "John",\n' +
                '    "lastname": "Doe"\n' +
                '  }\n' +
                '}');
            return res;
        }
    }
    
    //test method for initiate liveness check sms
        @isTest
    static void testInvokeDocVerification() {
        // Set HTTP mock
        Test.setMock(HttpCalloutMock.class, new MockDocVerifyResponse());

        // Create Account
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create OCA
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
           // Name = 'OCA-0001',
            Business_Phone_Country_Code__c = '1',
            Business_Phone__c = '1234567890'
        );
        insert oca;

        // Create Owner
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            ID_Check_Complete__c = 'Yes'
        );
        insert owner;

        List<Online_Credit_Application_Owner__c> ownerList = new List<Online_Credit_Application_Owner__c>{ owner };
        String refId = '152f3f04-e061-4a8a-8ce5-d58c21aa4f1';
        // Fetch metadata record
        GC_OCA_Callout_Mapping__mdt setting = [
            SELECT Id, callout__c FROM GC_OCA_Callout_Mapping__mdt 
            WHERE DeveloperName = 'US_EQF_Liveness_Initiate_Callout' LIMIT 1
        ];

        Test.startTest();
        GC_OCA_GlobalCallout.invokeDocVerification(oca, setting, owner,refId,true);
        Test.stopTest();

        // Re-query to verify updates
        oca = [SELECT SoS_Status__c FROM Online_Credit_Application__c WHERE Id = :oca.Id];
        owner = [SELECT ID_Check_Complete__c, Document_Verification_Trust_Status__c FROM Online_Credit_Application_Owner__c WHERE Id = :owner.Id];

       // System.assertEquals('Active', oca.SoS_Status__c);
        //System.assertEquals('Y', owner.Document_Verification_Trust_Status__c);
        //System.assertEquals('Yes', owner.ID_Check_Complete__c);
    }

    // Mock callout
    class MockDocVerifyResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{\n' +
                '  "transactionId": "OCA-0001",\n' +
                '  "referenceTransactionId": "ref-001",\n' +
                '  "consumerId": "CID-001",\n' +
                '  "status": {\n' +
                '    "statusCode": "200",\n' +
                '    "message": "SUCCESS",\n' +
                '    "severity": "INFO"\n' +
                '  },\n' +
                '  "details": [\n' +
                '    { "key": "documentVerificationTrust", "value": "Y" }\n' +
                '  ],\n' +
                '  "documentDetails": {\n' +
                '    "firstname": "John",\n' +
                '    "lastname": "Doe"\n' +
                '  }\n' +
                '}');
            return res;
        }
    }
    
}