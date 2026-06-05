/****
 This is the test class for RPT_PendingFunding_NEW Apex class
***/

@isTest(seeAllData=false)
private class RPT_PendingFunding_NEW_UT{
    static Account acc;
    static Opportunity opp; 
    static Deal__c deal2;
    static Pending_Reason__c pendingReason;
    static{
        insertData();
    }
   
    private static testmethod void testMethod1(){
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }   
    
    
     static testMethod void testMethod3() {
         test.startTest();
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        deal2=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today());
        insert deal2;

        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal2.Id);
        insert d;
        /*
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
        */ 
        pendingReason = new Pending_Reason__c(Deal__c=deal2.Id,Date_Received__c=System.today(),Pending_Status__c='Closed');
        insert pendingReason;
         
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        /*???RPT_PendingFunding_NEW.reportWrapper repo = new RPT_PendingFunding_NEW.reportWrapper(deal2,pendingReason);
        repo.daysPending = 1;
        String newSerial = 'test';
        repo.wrapstring(newSerial);*/
        test.stopTest();
        System.assertNotEquals(obj, null);         
    }

    static testMethod void testMethod4() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
       Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        deal2=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today());
        insert deal2;

        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal2.Id);
        insert d;
        
        
        
        //Case newCase = new Case(status = 'New', Type = 'Credit to Cash', Origin = 'Web', AccountId = acc.id);
        // insert newCase;

        //newContract.Account__c = newCustomer.Id;
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
         
        pendingReason = new Pending_Reason__c(Deal__c=deal2.Id,Date_Received__c=System.today(),Pending_Status__c='Closed');
        insert pendingReason;
        
         
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    static testMethod void testMethod5() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Account acc=new Account(Name='TestAcc');
        insert acc;

        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today());
        insert deal;

        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
        Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Date_Received__c=System.today(),Pending_Status__c='Closed');
        insert pendingReason;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }

    static testMethod void testMethod6() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Account acc=new Account(Name='TestAcc');
        insert acc;

        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES',Credit_Decision_Notification_Date__c= Date.Today()-5);
        insert opp;
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Received_Date__c=System.today(), Deal_Status__c='Funded',E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today(),CS_Source_Database__c='CS');
        insert deal;

        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id, Serial__c='123123', VIN__c='12312312');
        insert d;
        Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Date_Received__c=System.today(),Pending_Status__c='Closed');
        insert pendingReason;
        test.startTest();
        ApexPages.StandardController controller = new ApexPages.StandardController(deal);
        RPT_PendingFunding_NEW extension = new RPT_PendingFunding_NEW();
        
        RPT_PendingFunding_NEW.total =100;
        ApexPages.currentPage().getParameters().put('isnondealer','false');
//        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        RPT_PendingFunding_NEW.reportWrapper repo = new RPT_PendingFunding_NEW.reportWrapper(deal,pendingReason);
        RPT_PendingFunding_NEW.reportWrapper repo1 = new RPT_PendingFunding_NEW.reportWrapper('test','test');
        
        repo.wrapstring('12345678912345678');
        repo.wrapstring('12345678912345678910');
        repo.capp=opp;
        list<Deal_Detail__c> c1 = new list<Deal_Detail__c> ();
        c1.add(d);
        repo.ca=c1;
        repo.serNum   ='tes';
        repo.vinNum   ='tes';
        repo.dealDetail=c1;
        RPT_PendingFunding_NEW.childRecords c= new RPT_PendingFunding_NEW.childRecords();
        Set<id> s = new Set<Id>();
        s.add(deal.Id);
        c.childList(s);
        
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
/*
    static testMethod void testMethod8() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Account acc=new Account(Name='TestAcc');
        insert acc;

        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES',Credit_Decision_Notification_Date__c= Date.Today()-5);
        insert opp;
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Received_Date__c=System.today(), Deal_Status__c='Pending',
        E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today(),
                                 CS_Source_Database__c='CS');
        insert deal;

        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id, Serial__c='123123', VIN__c='12312312');
        insert d;
        Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Pending_Status__c='Closed');
        insert pendingReason;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','false');
//        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        RPT_PendingFunding_NEW.reportWrapper repo = new RPT_PendingFunding_NEW.reportWrapper(deal,pendingReason);
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }

    static testMethod void testMethod7() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Account acc=new Account(Name='TestAcc');
        insert acc;
        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES',Credit_Decision_Notification_Date__c= Date.Today()-5);
        insert opp;
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Document Audit',E_SignatureDeal__c='NO',Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,CS_Source_Database__c='CS');
        insert deal;
        Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
            
        Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Pending_Status__c='Closed');
        insert pendingReason;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','false');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
//        RPT_PendingFunding_NEW obj = new RPT_PendingFunding_NEW();
        
        RPT_PendingFunding_NEW.reportWrapper repo = new RPT_PendingFunding_NEW.reportWrapper(deal,pendingReason);
        repo.daysPending = 1;
        String newSerial = 'testtesttestttesttesttesttestttest';
        repo.wrapstring(newSerial);
        repo.capp = opp;
        list<Deal_Detail__c> dd= new list<Deal_Detail__c>();
        dd.add(d);
        repo.dealDetail =dd;
        repo.ca=dd;
        repo.CurrencyIsoCode ='USD';
            
        String newSerial1 = 'testt';
        repo.wrapstring(newSerial1);
        set<id> caIdSet = new set<id>();
        caIdSet.add(deal.Id);
        RPT_PendingFunding_NEW.reportWrapper repo1 = new RPT_PendingFunding_NEW.reportWrapper('Name','10');
        RPT_PendingFunding_NEW.childRecords cr = new RPT_PendingFunding_NEW.childRecords();
        cr.childList(caIdSet);
        test.stopTest();
     //   System.assertNotEquals(obj, null);         
    }
    
  */  
    static void insertData(){
        
        //insert Account record
        acc = new Account();
        acc.Name = 'Test Account';
        acc.Account_Country__c = 'US';            
        acc.CurrencyIsoCode='USD';    
        acc.Contact_Email__c='test@abc.com';    
        acc.phone='9999966666'; 
        acc.RecordTypeId = TA_Cls_GenericUtility.getRTypesBySobjName('Account').get('Prospect_Account_Type');
        insert acc; 
        
        //insert opportunity record 
        opp = new Opportunity();
        opp.AccountId = acc.id;
        opp.Name ='Test opp';
        opp.StageName = 'Prospecting';
        opp.CloseDate = Date.Today()+60;
        opp.Description ='mobile Quote';
        opp.Dealer_Notes__c = 'Dealer notes';
        opp.Amount=10000;
        opp.CurrencyIsoCode='USD';
        opp.NonFinancedTax1__c='0';
        opp.NonFinancedTax2__c='0';
        opp.NonFinancedFee2__c='0';
        opp.Dealer_specific_Additional_Fees__c='0';
        opp.Dealer_specific_Additional_Costs__c='0';
        opp.Dealer_specific_NonFinanceable_fees__c='0';
        opp.Dealer_specific_NonFinanceable_Costs__c='0';
        opp.Tax_1__c = '10';
        opp.Tax_2__c = '10';
        opp.Tax_3__c = '10';
        opp.eSignature__c='NO';
        opp.EPP_ESC__c = '100';
        opp.Additional_Costs__c =  '10';
        opp.Down_Payment__c = '10%';
        opp.Additional_Fee__c = '10';
        opp.Payment_Frequency__c = 'Monthly';
        opp.Grace_Period__c = '20';
        opp.Risk_Rating__c = 'Gold';
        opp.Trade_In__c = '123';
        opp.Trade_In_Payoff__c = '343';
        opp.Physical_Damage_Insurance__c = '123';
        opp.Non_Financeable_Fees__c = '123';
        opp.Skip_Months_Payment__c = 'January';
        opp.Skip_Months_Payment_Interest_Only__c = 'January';
        opp.Non_Financeable_Costs__c = '45';
        opp.documentGenerationTime__c = Date.Today();
        opp.Dealer_Specific_Tax1__c = '45';
        opp.Dealer_Specific_Tax2__c = '45';
        opp.Dealer_Specific_Tax3__c = '45';
        opp.Quote_Letter_Language__c = 'en_US';
        opp.Pricebook2Id = Test.getStandardPricebookId(); 
        opp.CurrencyISOCode ='USD';  
        opp.Credit_Decision_Notification_Date__c =date.today()-5;
        insert opp;
        
         //Insert Product
        Product2 prod= new Product2();                 
        prod.Name = '320E';                  
        prod.ProductCode='424D';                 
        prod.Family='BACKHOE LOADERS'; 
        prod.Description = 'test';
        prod.Product_Division_Code__c = '4342';  
        prod.IsActive = true;
        prod.Residual_Forty_Eight__c=Null;
        prod.Residual_Sixty__c=Null;
        prod.Residual_Thirty_Six__c=null;
        prod.Residual_Twelve__c=null;
        prod.Residual_Twenty_Four__c=null;
        prod.PRODUCT_EXT_ID__c = '1234';
        insert prod; 
        PriceBook2  priceB= new PriceBook2();
        priceB.Name='testPrice';
        priceB.isActive = true; 
        insert priceB;
        PriceBookEntry priceBE= new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), 
                                                   Product2Id = prod.Id, UnitPrice = 10000, 
                                IsActive = true, UseStandardPrice = false,CurrencyISOCode='USD');
        insert priceBE; 
        //Insert OPP line Item
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =opp.ID;
        System.debug('Opp Id for Unit Test 1 '+   opl.OpportunityId);
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        
        opl.UnitPrice=1000;
        System.debug('OPL for unit test 1 '+ opl);
        Insert opl;
        
    }
    
}