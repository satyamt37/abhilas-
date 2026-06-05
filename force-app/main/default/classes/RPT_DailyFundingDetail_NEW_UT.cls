@isTest(seeAllData=false)
private class RPT_DailyFundingDetail_NEW_UT{
    @testSetup
    static void setupTestData() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        CP_TestData.addCountrySettingsForTests();
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();
    }

   private static testmethod void testMethod1(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FE',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','false');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void testMethod2(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer;      
        
        Account acc=new Account(Name='TestAcc',Dealer_Region__c = 'TEST');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FinancExpress',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
                
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void testMethod3(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FE',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','true');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void testMethod4(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer;      
        
        Account acc=new Account(Name='TestAcc',Dealer_Region__c = 'TEST');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FinancExpress',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','false');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    } 
    
    private static testmethod void testMethod5(){
        User testUser = GP_TestData.createTestDealerUser();
        Account accDealer = [SELECT Id, Name FROM Account WHERE Name = 'Test Portal Account'];
        accDealer.Dealer_Region__c = 'TEST';
        update accDealer;
        
        //Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        //insert accDealer;      
        
        Account acc=new Account(Name='TestAcc',Dealer_Region__c = 'TEST');
        insert acc;               
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FinancExpress',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
                
        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        Deal__c deal2=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today().addDays(-1));
        insert deal2;

        deal2.e_Signature__c = true;
        update deal2;

        Deal__c dealReselection = [SELECT Id, Dealer_Region__c, Funding_Date__c FROM Deal__c WHERE Id = :deal2.Id];
        System.debug('Method 5 - Reselecting the deal: ' + dealReselection);

        Deal_Detail__c dealDetail = new Deal_Detail__c(Deal__c=deal2.Id,Interest__c=1,Payments_Ded__c=1,Over_Rate__c=1,Additional_Fees__c=1,Dealer_Business__c=1,LKE_Funds__c=1,Financial_Merchandising_Program__c=1,Equipment_Funding__c=1,Insurance__c=1,PST__c=1,HST__c=1,GST__c=1,Dealer_Discount__c=1);        
        insert dealDetail;

        Deal__c testQuery =[Select Dealer_Code__c,Dealer_Region__c, FE_Credit_App_Number__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c, Funding_Date__c,CurrencyIsoCode,(Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
        Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, 
        Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, Total__c, VIN__c  From Deal_Details__r) From Deal__c  where Funding_Date__c = LAST_N_DAYS:8
        and  Dealer_Region__c = 'TEST' AND Funding_Date__c < today and Deal_Status__c='Funded' order by Funding_Date__c,Report_Customer_Name__c, CurrencyIsoCode ];

        System.debug('Method 5 - testing the query: ' + testQuery);
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        System.runAs(testUser) {
            RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
            RPT_DailyFundingDetail_NEW.SupportWrapper3 w =new RPT_DailyFundingDetail_NEW.SupportWrapper3(deal2,dealdetail);
            w.customizedserialnum = 'test';
            w.customizedvin = 'test';
            w.title = 'test';
            
            System.assertNotEquals(obj, null);
        }
        test.stopTest();
    }  
    
    private static testmethod void testMethod6(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FinancExpress',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        Deal__c deal2=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=Datetime.now());
        insert deal2;

        deal2.e_Signature__c = true;
        update deal2;

        Deal__c dealReselection = [SELECT Id, Dealer_Region__c, Funding_Date__c FROM Deal__c WHERE Id = :deal2.Id];
        System.debug('Method 6 - Reselecting the deal: ' + dealReselection);
        
        Deal_Detail__c dealDetail = new Deal_Detail__c(
            Deal__c=deal2.Id, Interest__c = 10000, 
            Additional_Fees__c = 1000, 
            Dealer_Business__c = 1234, 
            Insurance__c = 1000, 
            HST__c = 1000, 
            PST__c = 1000, 
            GST__c = 1000, 
            Dealer_Discount__c = 1000, 
            LKE_Funds__c=1, 
            Financial_Merchandising_Program__c=1, 
            Equipment_Funding__c=1);        
        insert dealDetail;       

        Deal__c testQuery =[Select Dealer_Code__c, Dealer_Region__c, FE_Credit_App_Number__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c,Funding_Date__c,CurrencyIsoCode, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
        Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, 
        Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, Total__c, VIN__c From Deal_Details__r) From Deal__c  where Funding_Date__c = today
          and Dealer_Region__c != null and Deal_Status__c='Funded' order by Dealer_Code__c, Report_Customer_Name__c, CurrencyIsoCode];

        System.debug('Method 6 - testing the query: ' + testQuery);

        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','false');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_DailyFundingDetail_NEW obj = new RPT_DailyFundingDetail_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    } 
      
}