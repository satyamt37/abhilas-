@isTest
global class GC_CA_OCA_ClearIDReqWrapperMock implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req){
    
        Account acc = GC_TestUtil.createTestAccount('Customer_Account_Type');
        acc.Name='test1';
        acc.BillingStreet='Test1';
        acc.BillingCity='Test1';
        acc.BillingState='Test1';
        acc.BillingPostalCode='34135465';
        acc.Billing_Country_OCA__c='Test1';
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
        
        
        Online_Credit_Application_Owner__c existingOCAOwner = new Online_Credit_Application_Owner__c(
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
        insert existingOCAOwner;
        
         List<Online_Credit_Application_Owner__c> ocao=  [Select id,
                                                         name,Is_Primary__c,First_Name__c,Last_Name__c,
                                                         Contact__r.MailingStreet,Middle_Name__c,
                                                         Contact__r.MailingCity,Drivers_Licence_Number__c,
                                                         Contact__r.MailingState,
                                                         Contact__r.MailingPostalCode,
                                                         Contact__r.MailingCountry,
                                                         Contact__r.firstName,
                                                         Contact__r.lastName,
                                                         Screening__c,Date_of_Birth__c,
                                                         Social_Security_Number__c
                                                         from Online_Credit_Application_Owner__c Limit 1];
         GC_OCA_Callout_Mapping__mdt	 mdt= [Select id,CallOut__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='ID check Complete' Limit 1];
        String str=  GC_CA_OCA_ClearIDReqWrapper.GC_OCA_IDCheckCalloutbody(oca,ocao,mdt.Id);
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type','application/json');
        res.setBody(str);
        res.setStatusCode(200);
        return res;
    }
    
}