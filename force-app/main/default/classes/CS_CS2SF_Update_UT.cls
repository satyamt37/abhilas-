@isTest
private class CS_CS2SF_Update_UT {
    
    static CS_CS2SF_Update.CSStatus testRequest = new CS_CS2SF_Update.CSStatus();   
    
    
    static testMethod void updateOpenCase() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();

        Test.starttest();        
        CreateTestData();
        
        
        Account acc1= new Account();   
        
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
        
        insert acc1;
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
        //rmeda begins
        /*case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c, Status = 'open', Type = 'Credit Application', Dealer_Name__c = acc.id);
        insert c;
        system.debug('we got here');
        system.debug('case inserted for test:'+c);
        //rmeda ends
        //rmeda
        KCP_Activities__c kcp = new KCP_Activities__c (KCP_Activity_Name__c = 'Analyst Activity', Case__c = c.id, Actual_Completion__c = system.now(), Actual_Start__c = system.now().addDays(-2));
        insert kcp;
        system.debug('kcp inserted for test:'+kcp);*/
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        Test.stopTest();
        system.debug('testExistingCUstomerResponse:'+testExistingCUstomerResponse); 
    //    system.assertEquals('SFDC20000', testExistingCUstomerResponse.Response_Code);
        //rmeda
        
        
        //Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
        //system.assertEquals('test existing customer', newOpp1.Account.Name);
        //system.assertEquals('test dealer w/o supplier no', newOpp1.Dealer__r.Name);
        
        
    }
    /*
     static testMethod void updateCloseCase() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
        Test.starttest();
        CreateTestData();
        
        testRequest.transactionStatus = 'Decision Delivered';
        testRequest.mileStoneStatusCode = 'EFCRDDECDEL';
        
        Account acc1= new Account();   
        
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
        
        insert acc1;
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
        //rmeda begins
        case c = new case(
            CS_Transaction_Id__c = opp.CS_Transaction_ID__c,
            Status = 'open',
            Type = 'Credit to Cash',
            Dealer_Name__c = acc.id,
            Enforce_Validation_Rules__c = false
        );
        insert c;
        system.debug('we got here');
        system.debug('case inserted for test:'+c);
        //rmeda ends
        //rmeda
        KCP_Activities__c kcp = new KCP_Activities__c (KCP_Activity_Name__c = 'Analyst Activity', Case__c = c.id, Actual_Completion__c = system.now(), Actual_Start__c = system.now().addDays(-2));
        insert kcp;
        system.debug('kcp inserted for test:'+kcp);
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        Test.stopTest();
        system.debug('testExistingCUstomerResponse:'+testExistingCUstomerResponse); 
      //  system.assertEquals('SFDC20000', testExistingCUstomerResponse.Response_Code);
        //rmeda
        
        
        //Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
        //system.assertEquals('test existing customer', newOpp1.Account.Name);
        //system.assertEquals('test dealer w/o supplier no', newOpp1.Dealer__r.Name);
        
        
    }
    */
    static testMethod void updateUpdateCase() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
        Test.starttest();
        CreateTestData();
        
        testRequest.transactionStatus = 'TM Activity';
        testRequest.milestoneStatus = 'Corporate Credit Manager Review';
        testRequest.transactionStatusStartDate = string.valueof(system.now());
        testRequest.creditDecisionAutoFlag = '1';
        testRequest.mileStoneStatusCode = '';
        
        Account acc1= new Account();   
        
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
        
        insert acc1;
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
        //rmeda begins
        case c = new case(
            CS_Transaction_Id__c = opp.CS_Transaction_ID__c,
            Status = 'open',
            Type = 'Credit to Cash',
            Dealer_Name__c = acc.id,
            Enforce_Validation_Rules__c = false
        );
        insert c;
        system.debug('we got here');
        system.debug('case inserted for test:'+c);
        //rmeda ends
        //rmeda
        KCP_Activities__c kcp = new KCP_Activities__c (KCP_Activity_Name__c = 'TM Activity', Case__c = c.id, Actual_Completion__c = system.now(), Actual_Start__c = system.now().addDays(-2));
        insert kcp;
        KCP_Activities__c kcp2 = new KCP_Activities__c (KCP_Activity_Name__c = 'Corporate Credit Analyst Review', Case__c = c.id, Actual_Start__c = system.now().addDays(-2));
        insert kcp2;
        system.debug('kcp inserted for test:'+kcp);
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        Test.stopTest();
        system.debug('testExistingCUstomerResponse:'+testExistingCUstomerResponse); 
        //system.assertEquals('SFDC20000', testExistingCUstomerResponse.Response_Code);
        //rmeda
        
        
        //Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
        //system.assertEquals('test existing customer', newOpp1.Account.Name);
        //system.assertEquals('test dealer w/o supplier no', newOpp1.Dealer__r.Name);
        
        
    }
    
   static testMethod void updateKCPCase() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
        Test.starttest();
        CreateTestData();
        
        testRequest.transactionStatus = 'TM Activity';
        testRequest.mileStoneStatus = 'TM Activity';
        testRequest.transactionStatusStartDate = string.valueOf(system.now().addDays(-2));
        testRequest.transactionStatusEndDate = string.valueOf(system.now());
        
        Account acc1= new Account();   
        
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
        
        insert acc1;
    
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.AccountId= acc1.Id;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        //opp.Pricebook2Id = customPriceBook.Id;
        insert opp;
        
      

        //rmeda begins
        case c = new case(
            CS_Transaction_Id__c = opp.CS_Transaction_ID__c,
            Status = 'open',
            AccountId = acc1.Id,
            Type = 'Funding',
            Dealer_Name__c = acc.id,
            Enforce_Validation_Rules__c = false
        );
        case c1 = new case(
            CS_Transaction_Id__c = opp.CS_Transaction_ID__c,
            Status = 'open',
            AccountId = acc1.Id,
            Type = 'Credit Application',
            Dealer_Name__c = acc.id,
            Enforce_Validation_Rules__c = false
        );
       insert new List<Case>{c,c1};
        system.debug('we got here');
        system.debug('case inserted for test:'+c);
        //rmeda ends
        //rmeda
        KCP_Activities__c kcp = new KCP_Activities__c (KCP_Activity_Name__c = 'TM Activity', Case__c = c.id);
        insert kcp;
        system.debug('kcp inserted for test:'+kcp); 
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        Test.stopTest();
        system.debug('testExistingCUstomerResponse:'+testExistingCUstomerResponse); 
        //system.assertEquals('SFDC20000', testExistingCUstomerResponse.Response_Code);
        //rmeda
        
        
        //Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
        //system.assertEquals('test existing customer', newOpp1.Account.Name);
        //system.assertEquals('test dealer w/o supplier no', newOpp1.Dealer__r.Name);
        
        
    }     
    
    static testMethod void updatetestException() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
        Test.starttest();
        CreateTestData();
        Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
        
        //rmeda begins
       
        
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c, Status = 'open', Dealer_Name__c = acc.id);
        insert c;
        
        testRequest.mileStoneStatusCode = 'EFSUBMITTOCREDITEND';//rmeda
        testRequest.transactionStatusStartDate = string.valueOf(system.now());//rmeda
        testRequest.transactionStatusEndDate = string.valueOf(system.now());//rmeda
        testRequest.transactionStatus = 'Activated';//rmeda
        
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        
        Test.stopTest();
    }    
    
  public  static testMethod void updatetestforcancelcases() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
         CreateTestData();
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'open',Sub_Type__c = '',Type = 'Doc prep', Enforce_Validation_Rules__c = false);
         insert c;
            
        testRequest.mileStoneStatusCode = 'EFCANCELLED';//rmeda
        testRequest.transactionStatusStartDate = string.valueOf(system.now());//rmeda
        testRequest.transactionStatusEndDate = string.valueOf(system.now());//rmeda
       // testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
      CS_CS2SF_Update.CSStatus objStatus = new CS_CS2SF_Update.CSStatus();
      objStatus.mileStoneStatusCode='EFCANCELLED';
      objStatus.transactionNo =opp.CS_Transaction_ID__c;
      CS_CS2SF_Update.cancelDocPrepCase(objStatus);
     
        
         Test.stopTest();
    }
   /*
   public  static testMethod void updatetestforFundingcases(){
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
        CreateTestData();
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
       opp.Transaction_Decision_End_Date__c = null;
        insert opp;
        
        //Opportunity opps = [select id from Opportunity where id=:opp.Id];
        
        //RecordType rt = [select Id from RecordType where Name = 'Origination'];
       User u = [select id,name from user where name='EIS Account'];
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'Open',Sub_Type__c = '',Type = 'Funding',OwnerId= u.id,E_Signature_Documents_Received__c ='Yes');
         insert c;
        
 
        testRequest.mileStoneStatusCode = 'EFNEGSTART';
        testRequest.transactionNo = opp.CS_Transaction_ID__c;
       testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);

       
         Test.stopTest();
    }
    */
    public  static testMethod void updatetestforRehashcases(){
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
        CreateTestData();
         User u = [select id,name from user where name='EIS Account'];
         testRequest.mileStoneStatusCode = 'EFNEGSTART';
        testRequest.isLOC = 'No';
        testRequest.milestoneStatus = 'Negotiation Start';
         testRequest.transactionStatusStartDate = string.valueof(system.now());
        testRequest.transactionDecisionType = 'Success';
        testRequest.transactionDecisionAmount = '22893';
        testRequest.transactionStatusEndDate = null ;
        testRequest.ownerId = u.Id;
        
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
       
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
       opp.Transaction_Decision_End_Date__c = null;
        opp.Transaction_Decision_Start_Date__c = system.now();
        
        insert opp;
        
        Opportunity opps = [select id from Opportunity where id=:opp.Id];
        
        RecordType rt = [select Id from RecordType where Name = 'Origination'];
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'Open',Sub_Type__c = '',Type = 'Rehash',OwnerId= u.id);
         insert c;
        
        case c2 = [select id from case where id=:c.id];
        Update c2;
        
      
        
        
        Online_Credit_Application__c OCA = new Online_Credit_Application__c(Opportunity__c=opp.Id,Account__c = acc1.id,Status__C = '' ); 
       
        if(OCA!=null){
         List<OCA_Status_Mapping__mdt> OSM= [select id,OCA_Status__c from  OCA_Status_Mapping__mdt where CS_Decision_Status__c = 'Approved with Conditions'];
       
        if(OSM.size() > 0)
        {
        Online_Credit_Application__c[] OCA2 = [select Status__C from Online_Credit_Application__c where id= :OCA.id];
        Update OCA2;
            }
            }
 
       testRequest.transactionNo = opp.CS_Transaction_ID__c; //Chief Risk Officer review
        
       testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);

       
         Test.stopTest();
    }
    
/*     public  static testMethod void updatetestforRouted(){
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
     
        Test.starttest();
        CreateTestData();
  
        testRequest.milestoneStatus = 'Chief Risk Officer review';
         testRequest.milestoneStatuscode = 'EFCUSTACCPTNC';
         testRequest.eSignFlag ='1';
   
        
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
       
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
       opp.Transaction_Decision_End_Date__c = null;
        opp.Transaction_Decision_Start_Date__c = system.now();
        
        insert opp;
                 
        Opportunity opps = [select id from Opportunity where id=:opp.Id];
        
        RecordType rt = [select Id from RecordType where Name = 'Origination'];
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'Open',Sub_Type__c = '',Type = 'Rehash');
         insert c;
   
          User U = [select Id, CWS_ID__c from User where CWS_ID__c ='EISADMFPD'];
         
        KCP_Activities__c kcp = new KCP_Activities__c (KCP_Activity_Name__c = 'Analyst Activity', Case__c = c.id, Actual_Completion__c = system.now(), Actual_Start__c = system.now().addDays(-2));
        insert kcp;         
         
         
       testRequest.transactionNo = opp.CS_Transaction_ID__c; //Chief Risk Officer review
            testRequest.transactionStatusEndDate = null ;
        
       testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);

       
         Test.stopTest();
    }
*/
 public  static testMethod void updatetestforcloseCredit(){
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
     
        Test.starttest();
        CreateTestData();

         testRequest.milestoneStatuscode = 'EFSUBMITTOCREDITEND';
      testRequest.transactionStatus = 'Submitted to Credit';
     testRequest.transactionDecisionAmount = '2223';
     testRequest.transactionDecisionType = 'Yes';
     testRequest.transactionStatusStartDate = string.valueOf(system.Now());
   
        
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
       
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
       opp.Transaction_Decision_End_Date__c = null;
        opp.Transaction_Decision_Start_Date__c = system.now();
        
        insert opp;
        
        Opportunity opps = [select id from Opportunity where id=:opp.Id];
        
        RecordType rt = [select Id from RecordType where Name = 'Origination'];
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'Open',Sub_Type__c = '',Type = 'Rehash',Last_Decision_Date__c = null);
         insert c;
   
       testRequest.transactionNo = opp.CS_Transaction_ID__c; //Chief Risk Officer review
            testRequest.transactionStatusEndDate = null ;
        
       testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);

       
         Test.stopTest();
    }
    
    public  static testMethod void updatetestforLoc() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
       CreateTestData();
         testRequest.mileStoneStatusCode = 'EFLOCRENEWSTARTED';
        testRequest.transactionStatusEndDate = string.valueof(system.now());
         testRequest.transactionStatusStartDate = string.valueof(system.now());
        testRequest.transactionDecisionStatus = 'Yes';
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Sub_Type__c = '',Type = 'LOC Credit App');
         insert c;
            
       
        testRequest.transactionNo = opp.CS_Transaction_ID__c;
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
   
        Test.stopTest();
    }
    
        public  static testMethod void updatetestforDocPrep() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
       CreateTestData();
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        

        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'open',Sub_Type__c = '',Type = 'Credit Application');
         insert c;
            
        testRequest.mileStoneStatusCode = 'EFCFASDOCPREPSTARTED';
        testRequest.transactionNo = opp.CS_Transaction_ID__c;
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
   
        Test.stopTest();
    }
    
     public  static testMethod void updatetestforCreditRehash() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
       CreateTestData();
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
       RecordType rt = [SELECT Id FROM RecordType WHERE Name = 'Origination'];
         User u = [select id,name from user where Name='EIS Account'];
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'open',Sub_Type__c = '',Subject = 'Credit Rehash',Type = 'Rehash',RecordTypeId = rt.Id,ownerid=u.Id);
         insert c;
            
        testRequest.mileStoneStatusCode = 'EFNEGSTART';
        testRequest.transactionNo = opp.CS_Transaction_ID__c;
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
   
        Test.stopTest();
    }

     public  static testMethod void updatetestforOliInsert() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
       
        Test.starttest();
       CreateTestData();
        
       Account acc1= new Account(); 
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        
        insert acc1;  
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        insert opp;
        
            Profile p = [SELECT Id FROM Profile WHERE Name='Standard User']; 
            User u = new User(Alias = 'standt', Email='standarduser@testorg.com', 
            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
            LocaleSidKey='en_US', ProfileId = p.Id, 
            TimeZoneSidKey='America/Los_Angeles', UserName='standarduser@testorg.com');
            
            Group g1 = new Group(Name='CFAS-CatCVA-Origination', type='Queue');
            insert g1;
            
            GroupMember member = new GroupMember();
            member.UserOrGroupId = u.id;
            member.GroupId = g1.Id;
       
        case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,Status = 'open',Sub_Type__c = '',Type = 'Credit Application');
         insert c;
            
      
Id pricebookId = Test.getStandardPricebookId();

//Create your product
Product2 prod = new Product2(
     Name = 'Product X',
     ProductCode = 'Pro-X',
     isActive = true
);
insert prod;

//Create your pricebook entry
PricebookEntry pbEntry = new PricebookEntry(
     Pricebook2Id = pricebookId,
     Product2Id = prod.Id,
     UnitPrice = 100.00,
     IsActive = true
);
insert pbEntry;

//create your opportunity line item.  This assumes you already have an opportunity created, called opp
OpportunityLineItem oli = new OpportunityLineItem(
     OpportunityId = opp.Id,
     Quantity = 5,
    AssetId__c = '123',
     PricebookEntryId = pbEntry.Id,
     TotalPrice = 2 * pbEntry.UnitPrice,
    VIN_Number__c = 'A234',
    Description__c = 'Testing Opp Line Item',
    Year__c = '2021',
    Manufacturer__c = 'CAT',
    Model__c = 'test model'
);
insert oli;  
       
        testRequest.mileStoneStatusCode = 'EFCFASDOCPREPSTARTED';
        testRequest.transactionNo = opp.CS_Transaction_ID__c;
          CS_CS2SF_Update.CSOppProduct newOP = new CS_CS2SF_Update.CSOppProduct();
        newOP.invoiceNumber = 'test';
        newOp.assetId = '123';
         newOp.assetQuantity=4;
         newOp.totalCashDown = 222;
         newOp.totalNetTrade = 221;
         newOp.totalRental = 221;
         newOp.unitPrice = 1;
         newOp.totalDownPayment = 2223;
         newOp.serialNumber = 'Testing Opp Line Item';
         newOp.vinNumber='A234';
         newOp.modelYear='2021';
         newOp.modelManufacturer = 'CAT';
         newOp.modelName = 'Test Model';
        
        testRequest.vCSOppProducts.vCSOppProduct.add(newOP);
         testRequest.opportunityId = opp.Id;
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
   
        Test.stopTest();
    }
    
    
    
    static testMethod void test_openNewCase_UseCase1(){
        CS_CS2SF_Update obj01 = new CS_CS2SF_Update();
        CS_CS2SF_Update.CSStatus obj11 = new CS_CS2SF_Update.CSStatus();
    }  
    
    
    static void CreateTestData(){
        
        testRequest.vRelatedParties =  new CS_CS2SF_Update.relatedParties();        
        testRequest.vRelatedParties.vRelatedParty = new list<CS_CS2SF_Update.relatedParty>();
        testRequest.vCSOppProducts = new CS_CS2SF_Update.CSOppProducts();
        testRequest.vCSOppProducts.vCSOppProduct = new list<CS_CS2SF_Update.CSOppProduct>();
        testRequest.followUp = new CS_CS2SF_Update.followUp();
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        insert new Account (Name = 'test existing customer',
                            source__c = 'UK_CFUL_OU',
                            Registry_ID__c = '1234',
                            Account_Country__c = 'US',
                             CS_CustomerNo__C = 'csnum');
        insert new Account (Name = 'test dealer w/supplier no',
                            Source__c = 'UK_CFUL_OU',
                            Supplier_Number__c = '1234',
                            RecordtypeId = dealerType.Id);
        insert new Account (Name = 'test dealer w/o supplier no',
                            ACCOUNT_EXT_ID__c = 'UNUK_CFUL_OU_DL1234',
                            RecordtypeId = dealerType.Id);
        Product2 newProduct = new Product2 (name = 'test',
                                            VMT_Asset_Id__c = '12345',
                                            isActive = true);
       
        
        user u = [select CWS_id__c from user where id=: userinfo.getUserId() limit 1];
        
       
        testRequest.decisionRoutedToUserName = u.CWS_ID__c;//rmeda
        testRequest.assignedUserId = u.CWS_ID__c;//rmeda
        testRequest.mileStoneStatusCode = 'EFSUBMITTOCREDITSTART';//rmeda
        testRequest.mileStoneStatus = 'test';//rmeda
        testRequest.sourceSystem = 'Capital Stream';
        testRequest.transactionNo = '12345';
        testRequest.transactionCountryCode = 'GB';
        testRequest.transactionStatus = 'Submitted to Credit';//rmeda 'Pending';
        testRequest.isLOC = 'yes';
        testRequest.isTakeDown = 'No';
        testRequest.locTransactionId = '';
        testRequest.locOpportunityId = '';
        testRequest.termInMonths = '36';
        testRequest.registryId = '1234'; testRequest.isExternalDeal = '';
        testRequest.operatingUnit = 'UK-CFUL';
        testRequest.totalPotentialExposure = '12345';
        testRequest.exposureCurrencyCode = 'GBP';
        testRequest.profitCenter = '560';
        testRequest.dealerSupplierNumber = '1234';
        testRequest.ownerId = '';
        testRequest.eSignFlag = '';
         testRequest.isDirectLending = '1';
      
        
        testRequest.fundedDate = string.valueOf(system.now());
        testRequest.contractSignedDate = string.valueOf(system.Today());
        testRequest.documentGenerationTime = string.valueOf(system.now());
        
        
        testRequest.followUp.requestDate = string.valueOf(system.today());
        testRequest.followUp.receiveDate = string.valueOf(system.today());
        
        CS_CS2SF_Update.relatedParty newRP = new CS_CS2SF_Update.relatedparty();
        newRP.relatedPartyCSNum= 'csnum';
        newRP.relatedPartyOEBSID = 'OEBSID';
        newRP.relationshipTypeCode = 'typeCode';
        newRP.ownershipPerc = 'ownership';
        newRP.isThisSignerrelatedParty = 'Yes';
        newRP.ebsOrgName = 'CFUL';
        newRP.ebsAccountNumber = '12345';
        testRequest.vRelatedParties.vRelatedParty.add(newRP); 

        CS_CS2SF_Update.CSOppProduct newOP = new CS_CS2SF_Update.CSOppProduct();
       newOP.invoiceNumber = 'test';
        newOp.assetId = '123';
         newOp.assetQuantity=4;
         newOp.totalCashDown = 222;
         newOp.totalNetTrade = 221;
         newOp.totalRental = 221;
         newOp.unitPrice = 1;
         newOp.totalDownPayment = 2223;
        testRequest.vCSOppProducts.vCSOppProduct.add(newOP);
        
    }
    static testMethod void CreateCFCACase() {
        
        CS_CS2SF_Update.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Update.Response_Status();
        
        Test.starttest();
        CreateTestData();
        testRequest.creditScroreInfo = new CS_CS2SF_Update.creditScroreInfo();
        testRequest.creditScroreInfo.creditScore = '184';
        testRequest.profitCenter = '005';
        testRequest.creditDecisionAutoFlag = '1';
        testRequest.creditDecisionBy = 'Capitalstream Auto Decision';
        testRequest.mileStoneStatusCode = 'EFFUNDINGCASESTARTED';
        testRequest.transactionCountryCode = 'US';
        testRequest.catCardAmount = '5000';
        testRequest.transactionStatusStartDate = string.valueOf(system.now().addDays(-1));
        //testRequest.transactionStatusEndDate = string.valueOf(system.now());
        testRequest.decisionExpiryDate = string.valueOf(system.now());
        testRequest.transactionDecisionType = 'Approved as Submitted';
        Account acc1= new Account();   
        
        Id RecordTypeId = [select Id from RecordType where Name = 'Prospect Account Type'].Id;
        acc1=new Account();
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD'; 
        acc1.source__c = 'UK_CFUL_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'AU';
        
        insert acc1;
    
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
        account acc= new account(name='dealer account', currencyISOcode='USD',source__C='UK_CFUL_OU',registry_id__c='1234',account_country__c='AU', RecordtypeId = dealerType.Id);
        
        Opportunity  opp= new Opportunity();
        opp.CS_Transaction_ID__c = '12345';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10; 
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid'; 
        opp.Dealer__c = acc.id;
        //opp.Pricebook2Id = customPriceBook.Id;
        insert opp;
        KCP_Activity_Plan__c KAP = new KCP_Activity_Plan__c();
        KAP.Name = 'CFCA Retail Approval';
        KAP.Case_Type__c = 'CFCA Retail Approval';
        insert KAP;

        list<Plan_Activities__c> lstPA = new list<Plan_Activities__c>();
        Plan_Activities__c PA = new Plan_Activities__c();
        PA.Activity_Name__c = 'Transaction Coordinator';
        PA.Activity_Sequence__c = 1;
        PA.KCP_Activity_Plan__c = KAP.Id;
        lstPA.add(PA);
        Plan_Activities__c PA2 = new Plan_Activities__c();
        PA2.Activity_Name__c = 'Manager Review';
        PA2.Activity_Sequence__c = 2;
        PA2.KCP_Activity_Plan__c = KAP.Id;
        lstPA.add(PA2);
        insert lstPA;
        testExistingCUstomerResponse = CS_CS2SF_Update.UpdateOpportunity(testRequest);
        Test.stopTest();
        system.debug('testExistingCUstomerResponse:'+testExistingCUstomerResponse); 
        
       // Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
        list<case> lstCase = [select Id from case where Opportunity__c =:testRequest.opportunityId ]; 
        system.debug('**lstCase***'+lstCase.size());
        if(lstCase.isEmpty()){
            case c = new case(CS_Transaction_Id__c = opp.CS_Transaction_ID__c,
                              Opportunity__c = testRequest.opportunityId ,Status = 'open',Sub_Type__c = '',Type = 'CFCA Retail Approval');
            insert c;
            lstCase = [select Id from case where Opportunity__c =:testRequest.opportunityId ];
        }
        List<KCP_Activities__c> lstKCP = [select Id from KCP_Activities__c where Case__c =: lstCase[0].Id];
        system.debug('**lstKCP***'+lstKCP.size());
      
        //system.assertEquals(2 , lstKCP.size());
    }
}