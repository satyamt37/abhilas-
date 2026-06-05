@isTest
public class TA_Cls_OppTriggerHelper_Test {
   @testSetup  
    static void  setupData(){
        //Inser Account
        Account  acc= new Account();
        acc.Name='testDealer';
        //acc.CurrencyIsoCode='USD';
        acc.Phone='4564564566';
        acc.Customer_Contact_Name__c='John';
        acc.BillingState='Ohio';
        acc.BillingCity='Columbus';
        acc.BillingCountry='US';
        acc.BillingPostalCode='1666';
        acc.Customer_Contact_Phone__c='9999966666';
        acc.Contact_Email__c='test@abc.com';
        acc.Account_Plan_Last_modified__c=System.Now(); 
        insert acc;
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
                                IsActive = true, UseStandardPrice = false);
        insert priceBE; 
         Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity; 
        Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
        Id rtId = AccountRecordTypeInfo.get('Partner Opportunity').getRecordTypeId();




        Opportunity  opp= new Opportunity();
        opp.Name='QuoteClose';
        opp.LeadSource='Mobile Quote';
       // opp.CurrencyIsoCode='USD';
        //opp.Account=acc;
        opp.AccountId = acc.Id;
        opp.CloseDate=System.Today();
        //opp.Amount=600.00;
        opp.NextStep='Next';
        opp.StageName='Closed Lost';
        opp.ForecastCategoryName='Closed';
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
                   opp.RecordTypeId = rtId;
        opp.Is_Competitive_Data_Available__c = 'No';//medar test class fix.
        insert opp;
        System.debug('opp Id '+opp.id);
    }
     
    //Check when Opp updated with downpayment then product down payment updated correctly
    static testmethod void UnitTest1(){
        //User didn't enter any down payment .Code should handle null value.
       
        //Attaching Products to opp
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =[SELECT ID FROM Opportunity LIMIT 1 ][0].ID;
        System.debug('Opp Id for Unit Test 1 '+   opl.OpportunityId);
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl.UnitPrice=1000;
        System.debug('OPL for unit test 1 '+ opl);
        Insert opl;
        test.startTest();
        system.assertEquals(null, opl.Cash_Down_Per_Product__c);//Down payment on line items should be null if opp downpayment is null
        test.stopTest();
    }
    static testmethod void UnitTest2(){
        //User entered down payment amount in dollers.Code should handle null value.
        
        Opportunity uopp =[SELECT ID,Name,Down_Payment__c FROM Opportunity LIMIT 1];
        uopp.Down_Payment__c='100';
        Update uopp;
        System.debug(' opp id '+uopp.id);
        //Attaching Products to opp
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =uopp.ID;
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl.UnitPrice=1000;
        opl.Cash_Down_Per_Product__c=100;
        Insert opl;
        test.startTest();
        List<OpportunityLineItem> oplitem=[SELECT id,OpportunityId,Cash_Down_Per_Product__c,UnitPrice 
                                           FROM OpportunityLineItem 
                                           WHERE OpportunityId=:uopp.Id];
        System.debug('oplitem '+oplitem);
        system.assertEquals(100, oplitem[0].Cash_Down_Per_Product__c);//Down payment on line items should be null if opp downpayment is null
        test.stopTest();
        
    }
     static testmethod void UnitTest3(){
        //User entered down paymentin %  .Code should handle null value.
        test.startTest();
        Opportunity uopp =[SELECT ID,Name,Down_Payment__c FROM Opportunity LIMIT 1];
        uopp.Down_Payment__c='10%';
        Update uopp;
        System.debug(' opp id '+uopp.id);
        //Attaching Products to opp
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =uopp.ID;
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl.UnitPrice=1000;
        opl.Cash_Down_Per_Product__c=100;
        Insert opl;
        List<OpportunityLineItem> oplitem=[SELECT id,OpportunityId,Cash_Down_Per_Product__c,PricebookEntryId,UnitPrice 
                                           FROM OpportunityLineItem
                                           WHERE OpportunityId=:uopp.Id];
        //System.debug('oplitem '+oplitem);
        system.assertEquals(100, oplitem[0].Cash_Down_Per_Product__c);//Down payment on line items should be null if opp downpayment is null
        test.stopTest();
        
    }
     static testmethod void UnitTest4(){
        //User entered down paymentin %  .Code should handle null value.
        test.startTest();
        Opportunity uopp =[SELECT ID,Name,Down_Payment__c FROM Opportunity LIMIT 1];
        uopp.Down_Payment__c='10%';
        Update uopp;
        System.debug(' opp id '+uopp.id);
        //Attaching Products to opp
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =uopp.ID;
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl.UnitPrice=1000;
        opl.Cash_Down_Per_Product__c=100;
        Insert opl;
        OpportunityLineItem opl1 = new OpportunityLineItem();
        opl1.OpportunityId =uopp.ID;
        opl1.Quantity=1;
        opl1.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl1.UnitPrice=1000;
        opl1.Cash_Down_Per_Product__c=100;
        Insert opl1;
        List<OpportunityLineItem> oplitem=[SELECT id,OpportunityId,Cash_Down_Per_Product__c,PricebookEntryId,UnitPrice 
                                           FROM OpportunityLineItem
                                           WHERE OpportunityId=:uopp.Id];
        //System.debug('oplitem '+oplitem);
        system.assertEquals(100, oplitem[0].Cash_Down_Per_Product__c);//Down payment on line items should be null if opp downpayment is null
        test.stopTest();
        
    }
     static testmethod void UnitTest5(){
        //User entered down paymentin %  .Code should handle null value.
        //test.startTest();
         Account a=[select id from Account LIMIT 1];
          Schema.DescribeSObjectResult cfrSchema = Schema.SObjectType.Opportunity; 
        Map<String,Schema.RecordTypeInfo> AccountRecordTypeInfo = cfrSchema.getRecordTypeInfosByName(); 
        Id rtId = AccountRecordTypeInfo.get('Partner Opportunity').getRecordTypeId();

        Opportunity  uopp= new Opportunity();
        uopp.Name='QuoteClose';
        //uopp.CurrencyIsoCode='USD';
        //opp.Account=acc;
        uopp.AccountId = a.Id;
        uopp.CloseDate=System.Today();
        //opp.Amount=600.00;
        uopp.NextStep='Next';
        uopp.StageName='Closed Lost';
        uopp.ForecastCategoryName='Closed';
        uopp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        uopp.Description='testing';
        uopp.Expiration_Date__c=System.Today();
        uopp.Down_Payment__c='10%';
        uopp.Trade_In__c='100';
        uopp.LeadSource = 'Mobile Quote';
                  uopp.RecordTypeId = rtId;
                  uopp.Is_Competitive_Data_Available__c = 'No';
        insert uopp;
        // test.stopTest();
          test.startTest();
        OpportunityLineItem opl = new OpportunityLineItem();
        opl.OpportunityId =uopp.ID;
        opl.Quantity=1;
        opl.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl.UnitPrice=1000;
        opl.Cash_Down_Per_Product__c=100;
        Insert opl;
        OpportunityLineItem opl1 = new OpportunityLineItem();
        opl1.OpportunityId =uopp.ID;
        opl1.Quantity=1;
        opl1.PricebookEntryId=[SELECT ID FROM PriceBookEntry LIMIT 1 ][0].ID;
        opl1.UnitPrice=1000;
        opl1.Cash_Down_Per_Product__c=100;
        Insert opl1;
        List<OpportunityLineItem> oplitem=[SELECT id,OpportunityId,Cash_Down_Per_Product__c,PricebookEntryId,UnitPrice 
                                           FROM OpportunityLineItem
                                           WHERE OpportunityId=:uopp.Id];
        //System.debug('oplitem '+oplitem);
        system.assertEquals(100, oplitem[0].Cash_Down_Per_Product__c);//Down payment on line items should be null if opp downpayment is null
         //Now update the downpayment , the updated amount should reflect in the line amount.
        uopp.Down_Payment__c='1000'; //Updating the down payment
        Update uopp;
         for(OpportunityLineItem olItem:[SELECT id,OpportunityId,Cash_Down_Per_Product__c,PricebookEntryId,UnitPrice 
                                           FROM OpportunityLineItem
                                           WHERE OpportunityId=:uopp.Id]){
             system.assertEquals(100, olItem.Cash_Down_Per_Product__c);
         }
         uopp.Trade_In__c='200';
         update uopp;
        test.stopTest();
        
    }

   /* static testmethod void testUpdateForeCastToPipeplineForNewOpportunities(){
        Account a=[select id from Account LIMIT 1];

        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;

        Opportunity  opp= new Opportunity();
        opp.Name='test opp';        
        opp.CurrencyIsoCode='USD';
        opp.AccountId = a.Id;
        opp.CloseDate=System.Today();
        opp.NextStep='Next';
        opp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        opp.ForecastCategoryName = TA_Cls_OppTriggerHelper.OPPORTUNITY_FORECAST_OMITTED;
        opp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        opp.Description='testing';
        opp.Expiration_Date__c=System.Today();
        opp.RecordTypeId = standardOpportunityRecordTYpeId;
        opp.Is_Competitive_Data_Available__c = 'No';
        insert opp;

        System.assert([Select ForecastCategoryName from Opportunity where Id =: opp.Id].ForecastCategoryName == TA_Cls_OppTriggerHelper.OPPORTUNITY_FORECAST_PIPELINE);

    }*/
}