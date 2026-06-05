@isTest(seeAllData=false)
private class RPT_DailyFundingSummary_NEW_UT{
    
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
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();
        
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
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();
        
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
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();
        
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
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    } 
    
    private static testmethod void testMethod5(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer;      
        
        Account acc=new Account(Name='TestAcc',Dealer_Region__c = 'TEST');
        insert acc;               
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FinancExpress',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
		Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        Deal__c deal2=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=Datetime.now().addDays(-1));
        insert deal2;
        
        deal2.e_Signature__c = true;
        update deal2;

        Deal__c dealReselection = [SELECT Id, Dealer_Region__c, Funding_Date__c FROM Deal__c WHERE Id = :deal2.Id];
        System.debug('Method 5 - Reselecting the deal: ' + dealReselection);
      
        Deal_Detail__c dealDetail = new Deal_Detail__c(Deal__c=deal2.Id,Interest__c=1,Payments_Ded__c=1,Over_Rate__c=1,Additional_Fees__c=1,Dealer_Business__c=1,LKE_Funds__c=1,Financial_Merchandising_Program__c=1,Equipment_Funding__c=1,Insurance__c=1,PST__c=1,HST__c=1,GST__c=1,Dealer_Discount__c=1);        
        insert dealDetail;
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();        
    RPT_DailyFundingSummary_NEW.SupportWrapper3 w =new RPT_DailyFundingSummary_NEW.SupportWrapper3(deal2,dealdetail);
        w.title = 'test';
        test.stopTest();
        System.assertNotEquals(obj, null);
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
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=Datetime.now());
        insert deal;
         
        deal.e_Signature__c = true;
        update deal;

        Deal__c dealReselection = [SELECT Id, Dealer_Region__c, Funding_Date__c FROM Deal__c WHERE Id = :deal.Id];
        System.debug('Method 6 - Reselecting the deal: ' + dealReselection);
        
        Deal_Detail__c dealDetail = new Deal_Detail__c(Deal__c=deal.Id,Interest__c=1,Payments_Ded__c=1,Over_Rate__c=1,Additional_Fees__c=1,Dealer_Business__c=1,LKE_Funds__c=1,Financial_Merchandising_Program__c=1,Equipment_Funding__c=1,Insurance__c=1,PST__c=1,HST__c=1,GST__c=1,Dealer_Discount__c=1);   
        insert dealDetail;       

        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('last7Days','false');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_DailyFundingSummary_NEW obj = new RPT_DailyFundingSummary_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    } 
      
}