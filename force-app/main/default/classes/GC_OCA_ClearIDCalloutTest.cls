@isTest
public class GC_OCA_ClearIDCalloutTest {
    
     public static testmethod void testClearIDCallout(){
          Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.Name='testname';
        acc.ShippingStreet='Test';
        acc.ShippingCity='Test';
        acc.ShippingState='Test';
       // acc.BillingPostalCode='3435465';
        //acc.Billing_Country_OCA__c='Test';
         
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
        oca.Account__r =acc;
         oca.Account__c=acc.Id;
        oca.Business_Contact__r=contact;
        oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
        oca.ownerId = user.Id;
        oca.Opportunity__c = opp.Id;
        insert oca;
          Online_Credit_Application_Owner__c existingOCAOwners = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = contact.Id,
            Is_Primary__c=true,
            OwnerId = user.Id,
            First_Name__c='Test',
            Last_Name__c='Test',
            Middle_Name__c = 'testing',
            Screening__c='Passed',
            Date_of_Birth__c='2022-03-29',
            Social_Security_Number__c='999999999',
            Drivers_Licence_Number__c = '111111'
        );
        insert existingOCAOwners;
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
                                                         from Online_Credit_Application_Owner__c Limit 1];
        
       
          
         
         GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_CLEARID_DPENV',long_value__c='/PRE');

        // GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_IDCheck',long_value__c='/searchPerson');
          GP_Properties__c pro3 = new GP_Properties__c(Name='GC_CA_Web_CLEARID_URL',long_value__c='/searchbusiness');

          insert new GP_Properties__c[]{pro,pro3};
       
        Test.setMock(HttpCalloutMock.class, new GC_CA_OCA_ClearIDReqWrapperMock());
         
         GC_OCA_ClearIDCallout.responseWrapper res=new  GC_OCA_ClearIDCallout.responseWrapper();
         res.entityCount=1;
         res.transactionId='OCA-CLEARID-1234';
  
        GC_OCA_ClearIDCallout.cls_status c1=new GC_OCA_ClearIDCallout.cls_status();
         c1.statusCode='200';
         c1.subStatusCode='200';
         res.status=c1;
         List<GC_OCA_ClearIDCallout.cls_entitiesWithMaxScore>lstEntity=new List<GC_OCA_ClearIDCallout.cls_entitiesWithMaxScore>();
         GC_OCA_ClearIDCallout.cls_entitiesWithMaxScore c2=new GC_OCA_ClearIDCallout.cls_entitiesWithMaxScore();
         c2.entityIdentifier='C1__MTA2NDY5NzU5';
         c2.recordNumber='1';
         c2.totalScore='99.16';
         lstEntity.add(c2);
         res.entitiesWithMaxScore=lstEntity;
         System.debug('res '+res);
         
         Test.startTest();
       String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c;
		System.debug('addEnv '+addEnv);
         GC_OCA_Callout_Mapping__mdt	 mdt= [Select id,CallOut__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ClearID' Limit 1];		 
       GC_OCA_ClearIDCallout.ClearIDCallout(oca,mdt.Id);
        Test.stopTest();

       // System.assertEquals(200,res.getStatusCode());
       // System.assertEquals(res.getBody(), expected);
        
    }


}