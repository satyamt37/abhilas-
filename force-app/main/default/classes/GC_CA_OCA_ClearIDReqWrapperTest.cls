@isTest
public class GC_CA_OCA_ClearIDReqWrapperTest {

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
        insert oca;
        
      
      
        Test.setMock(HttpCalloutMock.class, new GC_CA_OCA_ClearIDReqWrapperMock());
        List<Online_Credit_Application_Owner__c> ocao=  [Select id,
                                                         name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                         Contact__r.MailingStreet,Middle_Name__c,Drivers_Licence_Number__c,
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
       gp.Name='GC_CA_Web_CLEARID_DPENV';
       gp.Long_Value__c='/PRE';
       gp.value__c='/PRE';
       insert gp;
        
       GP_Properties__c gp1=new GP_Properties__c();
       gp1.Name='GC_CA_Web_IDCheck';
       gp1.value__c='/searchPerson';
       insert gp1;
         Test.startTest();
       
       String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c;
		System.debug('addEnv '+addEnv);
       GC_OCA_Callout_Mapping__mdt	 mdt= [Select id,CallOut__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ID check Complete' Limit 1];		
       GC_CA_OCA_ClearIDReqWrapper.IDCheckCallout(oca,ocao,mdt.id);
       Test.stopTest();

       // System.assertEquals(200,res.getStatusCode());
       // System.assertEquals(res.getBody(), expected);
        
    }

}