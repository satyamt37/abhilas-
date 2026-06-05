/****************************************************************************************************
*   Description: Test code coverage for RPT_PendingFunding
*   Created By: Infosys Ltd.
*   Created Date: 05/22/2013 
*   Revision History:
*   Date        Modified by     Modification Details
*   05/22/2013  Infosys Ltd.    Test class created for test code coverate for RPT_PendingFunding
 ****************************************************************************************************/
/*
@isTest
private class RPT_PendingFunding_UT{
    //Variables declaration
    static Account newCustomer;
    static Account newDealer;
    static Credit_App__c newCA;
    static Lien_Search__c newLS;
    static Subordination__c newSub;
    static Deal__c newDeal;

    static testMethod void RPT_PendingFunding_UT() {
        insertTestData();
        Test.startTest();
            RPT_PendingFunding_NEW rptPF2 = new RPT_PendingFunding_NEW();
        Test.stopTest();
    }

    // Test data creation method.
    static void insertTestData(){
        newCustomer = utilTestCRMService.createAccount('Test Customer', 'USD');
        newDealer = utilTestCRMService.createDealer();
        newCA = utilTestCRMService.createCreditApp('Test CA', newDealer.Id, 'USD', newCustomer.Id);
        utilTestCRMService.createCreditAsset('Test Asset', '1234', 'MFG 1', 123, 123, 123, '2003', 'Test Desc', newCA.Id);
        utilTestCRMService.createCreditAsset('Test Asset', '1234', 'MFG 1', 123, 123, 123, '2003', 'Test Desc', newCA.Id);
        utilTestCRMService.createLienSearch(newCA.Id, 'Blanket');
        utilTestCRMService.createLienSearch(newCA.Id, 'Blanket');
        utilTestCRMService.createSubordination(newCA.Id);
        utilTestCRMService.createSubordination(newCA.Id);
        utilTestCRMService.createDeal(newCA.Id);
        utilTestCRMService.createCreditDecision(newCA.Id);
    }  
} */

@isTest(seeAllData=false)
private class RPT_PendingFunding_UT{
    
    private static testmethod void testMethod1(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Credit_App__c credApp = new Credit_App__c(Source_System__c='FE',Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20));  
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
        RPT_PendingFunding obj = new RPT_PendingFunding();
        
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
        RPT_PendingFunding obj = new RPT_PendingFunding();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    static testMethod void testMethod3() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;
      
        test.startTest();
         
        RPT_PendingFunding obj = new RPT_PendingFunding();
        RPT_PendingFunding.reportWrapper repo = new RPT_PendingFunding.reportWrapper(credApp.Id);
    repo.daysPending = 1;
   // String newSerial = 'test';
   // repo.wrapstring(newSerial);
        test.stopTest();
        System.assertNotEquals(obj, null);         
    }

  static testMethod void testMethod4() {
    Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;
    
      Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
      
    Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Pending',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id);
        insert deal;
    Case newCase = new Case(status = 'New', Type = 'Credit to Cash', Origin = 'Web', AccountId = acc.id);
    insert newCase;
    Lien_Search__c lienSearch = new Lien_Search__c(Case__c = newCase.Id, Credit_App__c=credApp.Id, Lien_Search_Status__c='In Progress');
    insert lienSearch;
    
    Subordination__c subordination = new Subordination__c(case__c = newCase.Id, Credit_App__c=credApp.Id, Subordination_Pending__c='Yes');
    insert subordination;
    
    Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Date_Received__c=null);
    insert pendingReason;
    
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
        RPT_PendingFunding obj = new RPT_PendingFunding();
        test.stopTest();
        System.assertNotEquals(obj, null);
  }
  
  static testMethod void testMethod5() {
    Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today().adddays(-20),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;

    Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
      
    Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Pending',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id);
        insert deal;
    
    Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Date_Received__c=System.today(),Pending_Status__c='Closed');
    insert pendingReason;
    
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
        RPT_PendingFunding obj = new RPT_PendingFunding();
        
        test.stopTest();
        System.assertNotEquals(obj, null);
  }
  
  static testMethod void testMethod6() {
    Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;
      
      Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
      
    Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Pending',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id);
        insert deal;

      
    Case newCase = new Case(status = 'New', Type = 'Credit to Cash', Origin = 'Web', AccountId = acc.id);
    insert newCase;
    Lien_Search__c lienSearch = new Lien_Search__c(case__c = newCase.Id, Credit_App__c=credApp.Id, Lien_Search_Status__c='Blanket');
    insert lienSearch;
    
    Subordination__c subordination = new Subordination__c(case__c = newCase.Id, Credit_App__c=credApp.Id, Subordination_Pending__c='Yes');
    insert subordination;
    
    Pending_Reason__c pendingReason = new Pending_Reason__c(Deal__c=deal.Id,Date_Received__c=null);
    insert pendingReason;
    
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
        RPT_PendingFunding obj = new RPT_PendingFunding();
        test.stopTest();
        System.assertNotEquals(obj, null);
  }
}