@isTest
global class GC_CA_OCA_EIDFirstCalloutMockWrapper implements HttpCalloutMock {

    global HttpResponse respond(HttpRequest req){
    
        Account acc = GC_TestUtil.createTestAccount('Customer_Account_Type');
        //acc.Name='test1';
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
     //   String ocaRec = JSON.stringify(oca);
       // String ocaRec = String.valueOf(oca);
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
                                                         Screening__c,Date_of_Birth__c,
                                                         Social_Security_Number__c
                                                         from Online_Credit_Application_Owner__c Limit 1];
         //String owner = String.valueOf(ocao);
         //String ocaRec = String.valueOf(oca);
         //String ocaRecord = json.serialize(ocaRec);
         //String ocaOwner = json.serialize(owner);
        
         GC_OCA_Callout_Mapping__mdt mdt= [Select id,CallOut__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='eID First Call' Limit 1];
        String jsonStr1 = '{     "transactionId": "OCA-00012345",     "status": {         "statusCode": "200",         "subStatusCode": "200",         "message": "SUCCESS"     },     "transactionKey": "0000000006628000000020009",     "interactiveQueryId": "1",     "questions": [         {             "questionId": "1",             "questionText": "Your credit file indicates you may have a mortgage loan. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "BANK OF TOKYO"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "LAURENTIAN BANK"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "PC FINANCIAL "                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "ROYAL BANK OF CANADA"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "2",             "questionText": "Your credit file indicates you may have an auto loan/lease which was opened approximately November 2017. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "GMAC "                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "HONDA FINANCE"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "KIA CREDIT "                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "TOYOTA CREDIT"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "3",             "questionText": "Your credit file indicates you may have a gas card or account which was opened approximately December 2016. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "GOLDEN EAGLE"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "IRVING OIL "                 },                 {                     "answerId": "3",                     "correctAnswer": "true",                     "answerText": "SUNCOR ENERGY INC."                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "TEXACO"                 },                 {                     "answerId": "5",                     "correctAnswer": "false",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "4",             "questionText": "Identify your business line extension in the following list?",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "1754"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "2775"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "6930"                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "8146"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         }     ]  }';

       // String str=  GC_OCA_CA_EIDFirstCallout.GC_OCA_EIDIDCalloutbody(ocaRec,owner);
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type','application/json');
        res.setBody(jsonStr1);
        res.setStatusCode(200);
        return res;
    }
    
}