@isTest(seeAllData=false)
private class GP_RPT_DailyFundingDetail_NEW_UT{
    static Account acc;
    static Opportunity opp;
    static{
        insertData();
    }
    
    private static testmethod void testMethod1(){
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        ApexPages.currentPage().getParameters().put('last7days','true');
        
        GP_RPT_DailyFundingDetail_NEW obj = new GP_RPT_DailyFundingDetail_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }   
     
    static testMethod void testMethod4() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Deal__c deal=new Deal__c(Deal_Status__c='Funded',CS_Source_Database__c='CS',Opportunity__c=opp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_date__c=Date.today());
        insert deal;
		Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        ApexPages.currentPage().getParameters().put('last7days','true');
        GP_RPT_DailyFundingDetail_NEW obj = new GP_RPT_DailyFundingDetail_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
     
    static testMethod void testMethod5() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Deal__c deal=new Deal__c(Deal_Status__c='Funded',CS_Source_Database__c='CS',Opportunity__c=opp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_date__c=Date.today());
        insert deal;
		Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        ApexPages.currentPage().getParameters().put('last7days','false');
        GP_RPT_DailyFundingDetail_NEW obj = new GP_RPT_DailyFundingDetail_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
		
    static testMethod void testMethod6() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Deal__c deal=new Deal__c(Deal_Status__c='Funded',CS_Source_Database__c='CS',Opportunity__c=opp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_date__c=Date.today());
        insert deal;
		Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        ApexPages.currentPage().getParameters().put('last7days','true');
        GP_RPT_DailyFundingDetail_NEW obj = new GP_RPT_DailyFundingDetail_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
     
    static testMethod void testMethod7() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        Deal__c deal=new Deal__c(Deal_Status__c='Funded',CS_Source_Database__c='CS',Opportunity__c=opp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_date__c=Date.today());
        insert deal;
		Deal_Detail__c d = new Deal_Detail__c(deal__c =deal.Id);
        insert d;
        Case newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = acc.Id);
        insert newCase;
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','false');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        ApexPages.currentPage().getParameters().put('last7days','false');
        GP_RPT_DailyFundingDetail_NEW obj = new GP_RPT_DailyFundingDetail_NEW();
        test.stopTest();
        System.assertNotEquals(obj, null);
    }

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
        //opp.CurrencyIsoCode='USD';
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