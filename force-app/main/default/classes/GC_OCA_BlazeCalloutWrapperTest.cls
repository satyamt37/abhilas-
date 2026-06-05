@isTest
public class GC_OCA_BlazeCalloutWrapperTest {
    public static testmethod void testIDCheckCallout(){
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.BillingStreet='TestStreet';
        acc.BillingCity='Test';
        acc.BillingState='Test';
        acc.BillingPostalCode='3435465';
        acc.Billing_Country_OCA__c='Test';
        acc.ShippingStreet = 'Main Street;123A;Colony;#NA;Greenwood';
        acc.ShippingCity = 'TestCity';
        acc.ShippingState = 'MX-TEST';
        acc.ShippingPostalCode = '12345';
        acc.ShippingCountry = 'Mexico';
        acc.Cust_Business_Start_Date__c = '2011';
        acc.OCA_Industry__c = 'Test';
        update acc;
        // Create the Country record for Mexico
        TA_Country__c country = new TA_Country__c(Name = 'MEXICO', Country_Code__c = 'MX');
        insert country;
        // Create State record for Mexico
        State_or_Territory__c state = new State_or_Territory__c(
            Name = 'TestState',
            Abbreviation__c = 'MX-TEST',
            Bureau_Abbreviation__c = 'MX-TEST',
            Country__c = country.Id
        );
        insert state;
        // Get the record type for Cat Card Paper App
        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Online_Credit_Application__c'
            AND DeveloperName = 'Cat_Card_Record_Type'
            LIMIT 1
        ];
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
            MailingState='NA',
            MailingPostalCode='3435465',
            MailingCountry='test',
            firstName='Test',
            Middle_Name__c = 'Test',
            Second_Last_Name__c = 'Test'
        );
        insert contact; 
        // for Online_Credit_Application
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = acc.Id;
        oca.Business_Contact__r=contact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = user.Id;
        oca.Opportunity__c = opp.Id;
        oca.OCA_Locale__c='es_MX';
        oca.OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9);
        oca.Business_Type__c = 'Sole Proprietor';
        oca.Federal_Tax_ID_Number__c = '123456789'; 
        oca.Credit_Amount__c = 50000;
        oca.RecordTypeId = rt.Id;
        oca.Do_not_pull_business_bureaus__c = true;
        oca.Screening_Primary_Contact__c = 'Passed';
        oca.PastDueInvcP61Past12Months__c     = '12';
        oca.PastDueInvcP61Past36Months__c     = '36';
        oca.LastPastDueDate90__c              = String.valueOf(Date.today().addYears(-1));
        oca.TotalCtrctInvcPast36Months__c     = '50';
        oca.LastPastDueDate60__c              = '6';
        oca.LastPastDueDate30__c              = String.valueOf(Date.today());
        oca.PastDueInvcP61Past24Months__c     = '10';
        oca.PastDueInvcP91Past24Months__c     = '8';
        oca.PastDueInvcP91Past12Months__c     = '3';
        oca.PastDueInvcP91Past36Months__c     = '5';
        insert oca;
        // Get updated value of formula field Mexico_Business_type__c 
        oca = [
            SELECT Id, Name, OCA_Locale__c, Mexico_Business_type__c, RecordTypeId, Business_Type__c,
            Federal_Tax_ID_Number__c, Business_Phone__c, Prior_Bankruptcy__c, SoS_Status__c, PastDueInvcP61Past12Months__c, PastDueInvcP61Past36Months__c,
            PastDueInvcP61Past24Months__c, PastDueInvcP91Past24Months__c,OCA_Submitted_Date__c,Do_not_pull_business_bureaus__c,
            PastDueInvcP91Past12Months__c, PastDueInvcP91Past36Months__c,TotalCtrctInvcPast36Months__c,
            LastPastDueDate30__c, LastPastDueDate60__c, LastPastDueDate90__c,Credit_Amount__c, Screening_Primary_Contact__c,
            Account__r.Id,Account__r.Name, Account__r.ShippingStreet, Account__r.ShippingCity,
            Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.ShippingCountry,
            Account__r.BillingState, Account__r.Cust_Business_Start_Date__c, Account__r.OCA_Industry__c,
            ID_Check_Complete__c, Screening__c, Retail_Account_Number__c, Retail_Registry_ID__c
            FROM Online_Credit_Application__c
            WHERE Id = :oca.Id
        ];
        
        System.assertEquals(true, oca.Mexico_Business_type__c, 'Expected Mexico_Business_type__c = true');
        
        Test.setMock(HttpCalloutMock.class, new GC_OCA_BlazeCalloutWrapperTestMock());
        
        Online_Credit_Application_Owner__c OCAOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=true,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed',
            Date_of_Birth__c='2022-03-29',
            Social_Security_Number__c='999999999',
            ID_Check_Complete__c = 'Yes',
            Risk_Inform_Search__c = 'Passed',
            of_Ownership__c ='45',
            Nationality__c = 'Mexican',
            Do_not_pull_CBR__c = true
        );
        insert OCAOwner;
        // Secondary Owner (coapplicant) to cover coapplicantsExist logic
        Online_Credit_Application_Owner__c Coapplicant = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=false,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed',
            Date_of_Birth__c='1990-01-01',
            Social_Security_Number__c='888888888',
            ID_Check_Complete__c = 'Yes',
            Risk_Inform_Search__c = 'Low',
            of_Ownership__c ='55',
            Nationality__c = 'Mexican'
        );
        insert Coapplicant;
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,
                                                         name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                         Contact__r.MailingStreet,
                                                         Contact__r.MailingCity,
                                                         Contact__r.MailingState,
                                                         Contact__r.MailingPostalCode,
                                                         Contact__r.MailingCountry,
                                                         Contact__r.firstName,
                                                         Contact__r.lastName,
                                                         Contact__r.Middle_Name__c, Contact__r.Second_Last_Name__c,
                                                         Date_of_Birth__c,
                                                         Nationality__c,
                                                         Screening__c,
                                                         Do_not_pull_CBR__c,
                                                         Social_Security_Number__c,ID_Check_Complete__c,Risk_Inform_Search__c,of_Ownership__c
                                                         from Online_Credit_Application_Owner__c where  Online_Credit_Application__c=:oca.Id ORDER BY Is_Primary__c DESC];
        system.debug('ocao  '+ocao);       
        GP_Properties__c gp1=new GP_Properties__c();
        gp1.Name='GC_CA_Web_BLAZE_DPENV';
        gp1.Long_Value__c='/SBX';
        gp1.value__c='/SBX';
        insert gp1;
        GP_Properties__c gp=new GP_Properties__c();
        gp.Name='GC_CA_Web_BLAZE_URL';
        gp.Long_Value__c='/runuschecksf';
        gp.value__c='/runuschecksf';
        insert gp;
        //Test.startTest();
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_BLAZE_DPENV').long_value__c;
        System.debug('addEnv '+addEnv);
        
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca,ocao);
        //Update Business_Type to cover IF block (Individual with business activity)
        oca.Business_Type__c = 'Individual with business activity';
        update oca;
        // Call 2 — covers IF block (IndividualWithBusinessActivity)
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca, ocao);    
        // Added by Harshdeep
        GC_OCA_BlazeCalloutWrapper.GC_OCA_BlazeCalloutRequestWrapper res = new GC_OCA_BlazeCalloutWrapper.GC_OCA_BlazeCalloutRequestWrapper();
        res.transactionId = 'OCA-US-Credit-123';
        res.country = 'US';
        res.requestedBureau = 'requestedBureau';
        res.requestedCreditLine =50000;
        
        GC_OCA_BlazeCalloutWrapper.parse(json.serialize(res));       
        //Cover utility methods
        String address = GC_OCA_BlazeCalloutWrapper.getAddress(acc.ShippingStreet);
        System.assert(!address.contains('#NA'), 'Should remove #NA from address');
        System.assert(address.contains('Main Street'), 'Should contain street name');
        
        String neighborhood = GC_OCA_BlazeCalloutWrapper.getNeighbourhood(acc.ShippingStreet);
        System.assertEquals('Greenwood', neighborhood, 'Should extract the neighborhood');
        
        String extNumber = GC_OCA_BlazeCalloutWrapper.getExternalNumber(acc.ShippingStreet);
        System.assertEquals('123A', extNumber, 'Should extract external number');
        //Test.stopTest();
    }
    
    // Tests Blaze callout logic for US and including pay history to cover the else block in callout
    
    @isTest
    static void testUSBlazeCall_PayHistory() {
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.ShippingCountry = 'US';
        acc.ShippingStreet = '123 US St';
        acc.ShippingCity = 'Atlanta';
        acc.ShippingState = 'GA';
        acc.BillingState = 'GA';
        update acc;
        
        User user = GC_TestUtil.createUser(acc);
        
        Opportunity opp = new Opportunity(
            Name = 'US Opp',
            CurrencyIsoCode = 'USD',
            AccountId = acc.Id,
            CloseDate = System.Today(),
            StageName = 'Prospecting',
            RecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id
        );
        insert opp;
        
        Contact contact = new Contact(
            AccountId = acc.Id,
            FirstName = 'Test',
            LastName = 'Test',
            Email = 'a' + Math.random() + '@example.com'
        );
        insert contact;
        
        RecordType rt = [
            SELECT Id FROM RecordType
            WHERE SObjectType = 'Online_Credit_Application__c'
            AND DeveloperName = 'Paper_App_Cat_Card'
            LIMIT 1
        ];
        
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
            OwnerId = user.Id,
            Opportunity__c = opp.Id,
            RecordTypeId = rt.Id,
            OCA_Locale__c = 'en_US',
            Business_Type__c = 'Corporation',
            Federal_Tax_ID_Number__c = '123456789',
            OCA_Submitted_Date__c = Date.newInstance(2021, 12, 9),
            Credit_Amount__c = 50000,
            Screening_Primary_Contact__c = 'Passed',
            Do_not_pull_business_bureaus__c = false,
            Active_Retail_Contract_Status__c = 'Open',
            PastDueInvcP31Past24Months__c = '1',
            PastDueInvcP61Past24Months__c = '2',
            PastDueInvcP91Past24Months__c = '3',
            TotalCtrctInvcPast24Months__c = '5',
            LastPastDueDate30__c = String.valueOf(Date.today()),
            LastPastDueDate60__c = String.valueOf(Date.today().addDays(-30)),
            LastPastDueDate90__c = String.valueOf(Date.today().addDays(-60))
        );
        insert oca;
        
        oca = [
            SELECT Id, Name, OCA_Locale__c, Mexico_Business_type__c, RecordTypeId, Business_Type__c,
            Federal_Tax_ID_Number__c, Business_Phone__c, Prior_Bankruptcy__c, SoS_Status__c, PastDueInvcP61Past12Months__c, PastDueInvcP61Past36Months__c,
            PastDueInvcP61Past24Months__c, PastDueInvcP91Past24Months__c,OCA_Submitted_Date__c,Active_Retail_Contract_Status__c,PastDueInvcP31Past24Months__c,
            PastDueInvcP91Past12Months__c, PastDueInvcP91Past36Months__c,TotalCtrctInvcPast36Months__c,TotalCtrctInvcPast24Months__c,
            LastPastDueDate30__c, LastPastDueDate60__c, LastPastDueDate90__c,Credit_Amount__c, Screening_Primary_Contact__c,
            Account__r.Id,Account__r.Name, Account__r.ShippingStreet, Account__r.ShippingCity,Do_not_pull_business_bureaus__c,
            Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.ShippingCountry,
            Account__r.BillingState, Account__r.Cust_Business_Start_Date__c, Account__r.OCA_Industry__c,
            ID_Check_Complete__c, Screening__c, Retail_Account_Number__c, Retail_Registry_ID__c
            FROM Online_Credit_Application__c
            WHERE Id = :oca.Id
        ];
        System.assertEquals(false, oca.Mexico_Business_type__c);
        
        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c();
        ocaOwner.Online_Credit_Application__c = oca.Id;
        ocaOwner.Contact__c = contact.Id;
        ocaOwner.Is_Primary__c = true;
        ocaOwner.OwnerId = user.Id;
        ocaOwner.First_Name__c = 'Test';
        ocaOwner.Last_Name__c = 'Test';
        ocaOwner.Screening__c = 'Passed';
        ocaOwner.Date_of_Birth__c = '1990-01-01';
        ocaOwner.ID_Check_Complete__c = 'Yes';
        ocaOwner.Risk_Inform_Search__c = 'Passed';
        ocaOwner.of_Ownership__c = '52';
        ocaOwner.Do_not_pull_CBR__c = true;
        insert ocaOwner;
        
        List<Online_Credit_Application_Owner__c> owners = [
            SELECT Id, First_Name__c, Last_Name__c, Is_Primary__c, Date_of_Birth__c,
            Contact__r.firstName,
            Contact__r.lastName,
            Social_Security_Number__c,
            Do_not_pull_CBR__c,
            Screening__c, ID_Check_Complete__c, Risk_Inform_Search__c, of_Ownership__c,
            Contact__r.MailingStreet, Contact__r.MailingCity, Contact__r.MailingState,
            Contact__r.MailingPostalCode, Contact__r.MailingCountry
            FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id
        ];
        
        GP_Properties__c gp1 = new GP_Properties__c();
        gp1.Name = 'GC_CA_Web_BLAZE_DPENV';
        gp1.Long_Value__c = '/SBX';
        gp1.Value__c = '/SBX';
        insert gp1;
        
        GP_Properties__c gp2 = new GP_Properties__c();
        gp2.Name = 'GC_CA_Web_BLAZE_URL';
        gp2.Long_Value__c = '/runuschecksf';
        gp2.Value__c = '/runuschecksf';
        insert gp2;
        
        
        Test.setMock(HttpCalloutMock.class, new GC_OCA_BlazeCalloutWrapperTestMock());
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca, owners);           
        oca.Do_not_pull_business_bureaus__c = true;
        update oca;
        
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca, owners);              
        
    }
    
    // Tests Blaze callout logic for Canada and verifying routing control logic
    
    @isTest
    static void testCanadaRoutingControl() {
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.BillingStreet = '123 Billing St';
        acc.BillingCity = 'Toronto';
        acc.BillingState = 'ON';
        acc.BillingPostalCode = 'M4B1B3';
        acc.ShippingStreet = '456 Shipping St';
        acc.ShippingCity = 'Toronto';
        acc.ShippingState = 'ON';
        acc.ShippingPostalCode = 'M4B1B3';
        acc.ShippingCountry = 'Canada';
        acc.OCA_Industry__c = 'Industry';
        acc.Cust_Business_Start_Date__c = '2005';
        update acc;
        
        TA_Country__c country = new TA_Country__c(Name = 'CANADA', Country_Code__c = 'CA');
        insert country;
        
        State_or_Territory__c state = new State_or_Territory__c(
            Name = 'Ontario',
            Abbreviation__c = 'ON',
            Bureau_Abbreviation__c = 'EQ-ON',
            Country__c = country.Id
        );
        insert state;
        
        User user = GC_TestUtil.createUser(acc);
        
        Opportunity opp = new Opportunity(
            Name = 'CA Opp',
            CurrencyIsoCode = 'CAD',
            AccountId = acc.Id,
            CloseDate = System.Today(),
            StageName = 'Prospecting',
            RecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName(
                'Opportunity',
                TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME
            ).Id
        );
        insert opp;
        
        Contact contact = new Contact(
            AccountId = acc.Id,
            FirstName = 'CA',
            LastName = 'User',
            Email = 'causer@example.com',
            MailingStreet = '789 Main St',
            MailingCity = 'Toronto',
            MailingState = 'ON',
            MailingPostalCode = 'M4B1B3',
            MailingCountry = 'Canada'
        );
        insert contact;
        
        RecordType rt = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Online_Credit_Application__c'
            AND DeveloperName = 'Paper_App_Cat_Card'
            LIMIT 1
        ];
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Account__c = acc.Id,
            OwnerId = user.Id,
            Opportunity__c = opp.Id,
            RecordTypeId = rt.Id,
            OCA_Locale__c = 'en_CA',
            Business_Type__c = 'Corporation',
            Credit_Amount__c = 25000,
            Do_not_pull_business_bureaus__c = true,
            OCA_Submitted_Date__c = Date.today()
            
        );
        insert oca;
        
        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c = true,
            OwnerId = user.Id,
            First_Name__c = 'CA',
            Last_Name__c = 'Owner',
            Do_not_pull_CBR__c = true,
            Screening__c = 'Passed',
            Date_of_Birth__c = '1990-01-01',
            ID_Check_Complete__c = 'Yes',
            Risk_Inform_Search__c = 'Medium',
            of_Ownership__c = '50'
        );
        insert ocaOwner;
        
        List<Online_Credit_Application_Owner__c> owners = [
            SELECT Id, Is_Primary__c, Do_not_pull_CBR__c, Screening__c, Date_of_Birth__c,
            Contact__r.FirstName, Contact__r.LastName, Contact__r.MailingStreet,
            Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode,
            Contact__r.MailingCountry, ID_Check_Complete__c, Risk_Inform_Search__c,
            of_Ownership__c,Social_Security_Number__c
            FROM Online_Credit_Application_Owner__c
            WHERE Online_Credit_Application__c = :oca.Id
        ];
        
        GP_Properties__c gp1 = new GP_Properties__c();
        gp1.Name = 'GC_CA_Web_BLAZE_DPENV';
        gp1.Long_Value__c = '/SBX';
        gp1.Value__c = '/SBX';
        insert gp1;
        
        GP_Properties__c gp2 = new GP_Properties__c();
        gp2.Name = 'GC_CA_Web_BLAZE_URL';
        gp2.Long_Value__c = '/runuschecksf';
        gp2.Value__c = '/runuschecksf';
        insert gp2;
        
        Test.setMock(HttpCalloutMock.class, new GC_OCA_BlazeCalloutWrapperTestMock());
        
        Test.startTest();
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca, owners);
        
        oca.Do_not_pull_business_bureaus__c = false;
        update oca;
        
        GC_OCA_BlazeCalloutWrapper.makeBlazeCall(oca, owners);
        Test.stopTest();
            
    }
    
}