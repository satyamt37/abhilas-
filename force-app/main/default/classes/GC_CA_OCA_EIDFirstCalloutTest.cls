@isTest
public class GC_CA_OCA_EIDFirstCalloutTest {

   public static testmethod void testIDCheckCallout(){
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.Name='test';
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
        oca.Business_Contact__c = contact.Id;
        insert oca;
         
       Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=true,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Screening__c='Passed',
            Date_of_Birth__c='2022-03-29',
            Social_Security_Number__c='999999999'
        );
        insert existingOCAOwner;
      
      
       
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,
                                                         name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                         Contact__r.MailingStreet,
                                                         Contact__r.MailingCity,
                                                         Contact__r.MailingState,
                                                         Contact__r.MailingPostalCode,
                                                         Contact__r.MailingCountry,
                                                         Contact__r.firstName,
                                                         Contact__r.lastName,
                                                         Date_of_Birth__c,
                                                         Screening__c,
                                                         Social_Security_Number__c
                                                         from Online_Credit_Application_Owner__c where  Online_Credit_Application__c=:oca.Id  Limit 1];
        
       GP_Properties__c gp=new GP_Properties__c();
       gp.Name='GC_CA_Web_CredEIDCallOut';
       gp.Long_Value__c='/SBX';
       gp.value__c='/SBX';
       insert gp;
        
       GP_Properties__c gp1=new GP_Properties__c();
       gp1.Name='GC_CA_Web_EIDCallOut';
       gp1.value__c='/geteidquestions';
       insert gp1;
       
        GC_OCA_CA_EIDFirstCallout.JSON2Apex  res = new GC_OCA_CA_EIDFirstCallout.JSON2Apex ();
        res.transactionId = 'OCA-00012345';
        res.sin = 'Test';
         
       GC_OCA_CA_EIDFirstCallout.Name c1 =new GC_OCA_CA_EIDFirstCallout.Name();
       c1.firstName = 'TestfirstName';
       c1.lastName = 'TestlastName';
       c1.middleInitial = 'TestmiddleInitial';
       res.name = c1;
       
       list<GC_OCA_CA_EIDFirstCallout.Address> lstaddress = new list<GC_OCA_CA_EIDFirstCallout.Address>();
       GC_OCA_CA_EIDFirstCallout.Address c2 = new GC_OCA_CA_EIDFirstCallout.Address();
       c2.addressLine = 'TestaddressLine';
       c2.addressType = 'TestaddressType';
       c2.city = 'Testcity';
       c2.postalCode = '78277';
       c2.province = 'Testprovince';
       lstaddress.add(c2);
       res.address = lstaddress;
        
       GC_OCA_CA_EIDFirstCallout.dateOfBirth c3 = new GC_OCA_CA_EIDFirstCallout.dateOfBirth();
       c3.day = 'Testday';
       C3.month = 'Testmonth';
       c3.year = 'Testyear';
       res.dateOfBirth = c3;
       
       list <GC_OCA_CA_EIDFirstCallout.PhoneNumber> lstphonenumber = new list <GC_OCA_CA_EIDFirstCallout.PhoneNumber>();
       GC_OCA_CA_EIDFirstCallout.PhoneNumber c4 = new GC_OCA_CA_EIDFirstCallout.PhoneNumber();
       c4.phoneType = 'TestphoneType';
       c4.phoneNumber = '4097487484';
       lstphonenumber.add(c4);
       res.PhoneNumber = lstphonenumber;
       
       GC_OCA_CA_EIDFirstCallout.ProcessingOptions c5 = new GC_OCA_CA_EIDFirstCallout.ProcessingOptions();
       c5.language = 'Testlanguage';
       res.ProcessingOptions = c5;
       
         Test.startTest();
         //String owner = String.valueOf(ocao);
         //String ocaRec = String.valueOf(oca);
         //String ocaRecord = json.serialize(ocaRec);
         String ocaRecord = json.serialize(oca);
         //String ocaOwner = json.serialize(owner);
         String ocaOwner = json.serialize(ocao);
		 system.debug('ocaRec ~~~: '+json.serialize(oca));
       
         String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
         String addUri = GP_Properties__c.getInstance('GC_CA_Web_EIDCallOut').long_value__c;
		 System.debug('addEnv '+addEnv);
         GC_OCA_Callout_Mapping__mdt mdt= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='eID First Call' Limit 1];		
         //system.debug('owner==' + owner);
         //system.debug('ocaRec=='+ ocaRec);
         system.debug('ocaREc==='+ocaRecord);
         system.debug('ocaowner=='+ocaOwner);
    
         
         Test.setMock(HttpCalloutMock.class, new GC_CA_OCA_EIDFirstCalloutMockWrapper());
         GC_OCA_CA_EIDFirstCallout_RespWrap reswrap = 
         GC_OCA_CA_EIDFirstCallout.EIDCallout(ocaRecord,ocaOwner);
       
         GC_OCA_CA_EIDFirstCallout.JSON2Apex j2a = new GC_OCA_CA_EIDFirstCallout.JSON2Apex();
         j2a.transactionId = 'asdf123';
         //j2a.name = 'name';
         j2a.sin = '123';
         GC_OCA_CA_EIDFirstCallout.parse(json.serialize(j2a));
        GC_OCA_CA_EIDFirstCallout.stripString('This is a test', 2);
        // String jsonStr = JSON.serialize(res);
         system.debug('jsonstr=='+ reswrap );    
        // GC_OCA_CA_EIDFirstCallout.parse(jsonStr);
         // system.debug('GC_OCA_CA_EIDFirstCallout.parse' +  GC_OCA_CA_EIDFirstCallout.parse(jsonStr));
         Test.stopTest();

        //System.assertEquals(200,res.getStatusCode());
        //System.assertEquals(res.getBody(), expected);
        
    }

}