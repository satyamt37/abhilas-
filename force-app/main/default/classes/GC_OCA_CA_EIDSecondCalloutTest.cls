@isTest
public class GC_OCA_CA_EIDSecondCalloutTest {
    public static testmethod void testEIDSecondCallout(){
        Account acc = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        acc.Name = 'testname';
        acc.ShippingStreet = 'Test';
        acc.ShippingCity = 'Test';
        acc.ShippingState = 'Test';
        
        update acc;
        Contract_c__c Contract = GC_TestUtil.createContract(acc);
        User user = GC_TestUtil.createUser(acc);
          string questionAnswerList = '{"interactiveQueryId":"1","questions":[{"answerChoice":[{"answerId":"1","answerText":"FORD MOTOR CREDIT","correctAnswer":"false"},{"answerId":"2","answerText":"LAND ROVER FIN SERV","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"ROYAL BANK","correctAnswer":"false"},{"answerId":"4","answerText":"VOLVO FINANCE","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"1","questionText":"Your credit file indicates you may have an auto loan/lease which was opened approximately April 2022. Please choose the credit provider for this account from the following options.","answerSelected":"2"},{"answerChoice":[{"answerId":"1","answerText":"IMPERIAL OIL ","correctAnswer":"false"},{"answerId":"2","answerText":"MOHAWK OIL","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"SUNCOR ENERGY INC.","correctAnswer":"true"},{"answerId":"4","answerText":"WILSON FUEL COMPANY","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"false"}],"questionId":"2","questionText":"Your credit file indicates you may have a gas card or account which was opened approximately January 2017. Please choose the credit provider for this account from the following options.","answerSelected":"2"},{"answerChoice":[{"answerId":"1","answerText":"AMICUS BANK","correctAnswer":"false","selectedOption":true},{"answerId":"2","answerText":"MBNA BANK","correctAnswer":"false"},{"answerId":"3","answerText":"PC FINANCIAL ","correctAnswer":"false"},{"answerId":"4","answerText":"THE TORONTO-DOMINION BANK","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"3","questionText":"Your credit file indicates you may have a line of credit which was opened approximately July 2019. Please choose the credit provider for this account from the following options.","answerSelected":"1"},{"answerChoice":[{"answerId":"1","answerText":"AMEX BANK","correctAnswer":"false"},{"answerId":"2","answerText":"BANK OF TOKYO","correctAnswer":"false","selectedOption":true},{"answerId":"3","answerText":"CHASE SEARS","correctAnswer":"false"},{"answerId":"4","answerText":"LAURENTIAN BANK","correctAnswer":"false"},{"answerId":"5","answerText":"NONE OF THE ABOVE","correctAnswer":"true"}],"questionId":"4","questionText":"Your credit file indicates you may have a credit / store card which was opened approximately July 2020. Please choose the credit provider for this account from the following options.","answerSelected":"2"}],"status":{"message":"SUCCESS","statusCode":"200","subStatusCode":"200"},"transactionId":"OCA-000033600","transactionKey":"0000000006628000000100199"}';
          String Y = 'Y';  
          String YES = 'Yes';
          String NO = 'No';
          String NONEFOUND = 'None found';
          String CALLOUT_FAILED = 'Callout failed';
          
        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;
        Opportunity opp = new Opportunity();
        opp.Name = 'test opp';
        opp.CurrencyIsoCode = 'USD';
        opp.AccountId = acc.Id;
        opp.CloseDate = system.Today();
        opp.NextStep = 'Next';
        opp.StageName = TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.Detailed_Reason_for_Loss__c = 'DelayInInvoice';
        opp.Description = 'testing';
        opp.Expiration_Date__c = System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        insert opp;
        
         Contact contact = new Contact(
         AccountId = acc.Id,
         LastName = acc.Name,
         Email = 'a' + Math.random() + '@example.com',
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
         oca.Account__r =acc;
         oca.Account__c=acc.Id;
         oca.Business_Contact__r=contact;
         oca.Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION;
         oca.ownerId = user.Id;
         oca.Opportunity__c = opp.Id;
         oca.Clear_ID_eID_Number__c ='9879';
         oca.Ca_Id_Initiated__c = CALLOUT_FAILED;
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
            Social_Security_Number__c='999999999',
            ID_Check_Complete__c = YES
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
                                                         Social_Security_Number__c,
                                                         Clear_ID_eID_Number__c,
                                                         ID_Check_Complete__c 
                                                         from Online_Credit_Application_Owner__c where  Online_Credit_Application__c=:oca.Id  Limit 1];
        system.debug('ocao' + ocao);
         
         
         //  Online_Credit_Application_Owner__c ocaowner =new Online_Credit_Application_Owner__c(Id=ocao[0].Id);
         //    ocao.add(ocaowner);
         GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_WebEidSecondCall',long_value__c='/SBX');
         GP_Properties__c pro1 = new GP_Properties__c(Name='GC_CA_Web_EIDSecondCallOut',long_value__c='/verifyeidresponse');
         insert new GP_Properties__c[]{pro,pro1};
          
        
        
         GC_OCA_CA_EIDSecondCallout.responseWrapper res = new GC_OCA_CA_EIDSecondCallout.responseWrapper();
         res.transactionId='OCA-00012345';
         res.transactionKey = '0000000006628000000020009';
         GC_OCA_CA_EIDSecondCallout.Status c1 = new GC_OCA_CA_EIDSecondCallout.Status();
         c1.statusCode = '200';
         c1.subStatusCode = '200';
         c1.message = 'Success';   
         res.status = c1;
         //List<GC_OCA_CA_EIDSecondCallout.AssesmentComplete> lstAC = new List<GC_OCA_CA_EIDSecondCallout.AssesmentComplete>();
         GC_OCA_CA_EIDSecondCallout.AssesmentComplete c2 = new  GC_OCA_CA_EIDSecondCallout.AssesmentComplete();
         c2.riskStrategyDecision = Y;
         c2.score = '00';
         //lstAC.add(c2);
         res.assesmentComplete = c2;
         system.debug('res.assesmentComplete.riskStrategyDecision'+ res.assesmentComplete.riskStrategyDecision);
         system.debug('resassesmentComplete' + res.assesmentComplete);
          system.assertEquals(Y,res.assesmentComplete.riskStrategyDecision);
         
         
        //List<GC_OCA_CA_EIDSecondCallout.OutputAddress> lstOA = new List<GC_OCA_CA_EIDSecondCallout.OutputAddress>();
        GC_OCA_CA_EIDSecondCallout.OutputAddress c3 = new GC_OCA_CA_EIDSecondCallout.OutputAddress();
        c3.addressLine = 'TEST';
        c3.addressType = 'TEST';
        c3.city = 'TEST';
        c3.isStandardized = 'yes';
        c3.postalCode = '6778';
        c3.province = 'TEST';
       // lstOA.add(c3);
        res.assesmentComplete.outputAddress = c3;
        
        List<GC_OCA_CA_EIDSecondCallout.ReasonCodes> lstRC = new List<GC_OCA_CA_EIDSecondCallout.ReasonCodes>();
        GC_OCA_CA_EIDSecondCallout.ReasonCodes c4 = new GC_OCA_CA_EIDSecondCallout.ReasonCodes();
        c4.description = 'TEST';
        c4.reasonCode = 'TEST';
        lstRC.add(c4);
        res.assesmentComplete.reasonCodes = lstRC;
        
         GC_OCA_CA_EIDSecondCallout.AtomicScores c5 = new GC_OCA_CA_EIDSecondCallout.AtomicScores();
         c5.simpleInteractiveQueryScore = 'TEST';
         res.assesmentComplete.atomicScores = c5;
         system.debug('Mainres' + res);
         GP_Properties__c pro3 = new GP_Properties__c(Name='GC_CA_WebEidSecondCall',long_value__c='123');
         GP_Properties__c pro4 = new GP_Properties__c(Name='GC_CA_Web_EIDSecondCallOut',long_value__c='123');
         insert new GP_Properties__c[]{pro3,pro4}; 
         
             
         Test.startTest();
         String ocaId = String.valueOf(oca.Id);     
         String addEnv = GP_Properties__c.getInstance('GC_CA_WebEidSecondCall').long_value__c;
         String addUri = GP_Properties__c.getInstance('GC_CA_Web_EIDSecondCallOut').long_value__c;
         Test.setMock(HttpCalloutMock.class, new GC_CA_OCA_EIDSecondCalloutReqWrapperMock()); 
          GC_OCA_CA_EIDSecondCallout.ID_Check_Results reswrap = GC_OCA_CA_EIDSecondCallout.EIDSecondCallout(ocaId,questionAnswerList);
          GC_OCA_Callout_Mapping__mdt mdt= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt where CallOut__c='eID Second Call' Limit 1];
          //GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID','','hi','',mdt.callout__c,oca,mdt);
         
          String jsonStr = JSON.serialize(res);
          system.debug('jsonStr' + jsonStr);
          GC_OCA_CA_EIDSecondCallout.parse(jsonStr);
          oca.Ca_Id_Initiated__c = 'Yes';
          update oca;
          GC_OCA_CA_EIDSecondCallout.ID_Check_Results reswrap1 = GC_OCA_CA_EIDSecondCallout.EIDSecondCallout(ocaId,questionAnswerList);
          Test.stopTest();   
    }
    
}