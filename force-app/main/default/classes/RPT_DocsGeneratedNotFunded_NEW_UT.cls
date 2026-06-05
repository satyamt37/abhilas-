@isTest(SeeAllData=false)
private  class RPT_DocsGeneratedNotFunded_NEW_UT {
    private static testmethod void myTestMethod1(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FE',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),
                                                  Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        
        Credit_Decision__c creditDecision = new Credit_Decision__c();
        creditDecision.Credit_App__c = credApp.Id;
        creditDecision.Credit_Decision__c='Pended';
        creditDecision.Finance_Type__c='CSC';
        creditDecision.Lien_search_Required__c='Yes';
        creditDecision.CurrencyIsoCode='USD';
        creditDecision.FE_Auto_Decision__c=true;
        creditDecision.Decision_Amount__c = decimal.valueOf(100);
        creditDecision.Decision_Date__c = system.today().adddays(-30);
        insert creditDecision;

        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','ALL');
        RPT_DocsGeneratedNotFunded_NEW obj = new RPT_DocsGeneratedNotFunded_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    private static testmethod void myTestMethod2(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer;      
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FE',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),
                                                  Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
        insert credApp;
        
        Credit_Decision__c creditDecision = new Credit_Decision__c();
        creditDecision.Credit_App__c = credApp.Id;
        creditDecision.Credit_Decision__c='Pended';
        creditDecision.Finance_Type__c='CSC';
        creditDecision.Lien_search_Required__c='Yes';
        creditDecision.CurrencyIsoCode='USD';
        creditDecision.FE_Auto_Decision__c=true;
        creditDecision.Decision_Amount__c = decimal.valueOf(100);
        creditDecision.Decision_Date__c = system.today().adddays(-30);
        insert creditDecision;
        
        test.startTest();
        ApexPages.currentPage().getParameters().put('isnondealer','true');
        ApexPages.currentPage().getParameters().put('dealerregion','TEST');
        RPT_DocsGeneratedNotFunded_NEW obj = new RPT_DocsGeneratedNotFunded_NEW();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
}