/****************************************************************************************************
*   Description: Test code coverage for RPT_CreditPending
*   Created By: Infosys Ltd.
*   Created Date: 05/22/2013 
*   Revision History:
*   Date        Modified by     Modification Details
*   05/22/2013  Infosys Ltd.    Test class created for test code coverate for RPT_CreditPending
 ****************************************************************************************************/
@isTest(seeAllData=false)
private class RPT_CreditPending_UT{
    //Variables declaration
    static Account newCustomer;
    static Account newDealer;
    static Credit_App__c newCA;
    static Credit_App__c newCA2;
    static Lien_Search__c newLS;
    static Subordination__c newSub;
    static Deal__c newDeal;
    static Case cases;
    static map<id, Credit_App__c> mapCredApp;

    static testMethod void RPT_CreditPending_UT() {
        insertTestData();
               
        Test.startTest();
        RPT_CreditPending rptCP1 = new RPT_CreditPending();
        rptCP1.getReportData();
        

        /*RPT_CreditPending.childRecords rptCR = new RPT_CreditPending.childRecords();
        set<id> caIdSet = new set<id>();
        caIdSet.add(newCA.Id);
        rptCR.childList(caIdSet);*/
        
        RPT_CreditPending.reportWrapper rptComp = new RPT_CreditPending.reportWrapper(newCA.Id,cases);
                
        system.debug('Total Cases :::' + rptCP1.listRW.size());
        Test.stopTest();
        System.assertNotEquals(rptCP1, null);
    }

        

    // Test data creation method.
    static void insertTestData(){
        newCustomer = utilTestCRMService.createAccount('Test Customer', 'USD');
        newDealer = utilTestCRMService.createDealer();
        newCA = utilTestCRMService.createCreditApp('Test CA',newDealer.Id,'USD', newCustomer.Id);
        newCA2 = utilTestCRMService.createCreditApp('Test',newDealer.Id,'USD',newCustomer.Id);      
        utilTestCRMService.createCreditAsset('Test Asset', '1234', 'MFG 1', 123, 123, 123, '2003', 'Test Desc', newCA.Id);
        utilTestCRMService.createCreditAsset('Test Asset', '1234', 'MFG 1', 123, 123, 123, '2003', 'Test Desc', newCA.Id);
        utilTestCRMService.createDeal(newCA2.Id);
        utilTestCRMService.createCACase(newCustomer.Id, newCA.Id);
        utilTestCRMService.createCACase(newCustomer.Id, newCA.Id);
    }  
    
    static testMethod void RPT_CreditPending_UT1() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId 
                From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),
                                                  Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;
        
        
         Opportunity opp= new Opportunity(account=acc,documentGenerationTime__c=System.today(),name='test',StageName = 'Prospecting',CloseDate = Date.Today()+60,Amount=10000,eSignature__c='YES');
        insert opp;
        Deal__c deal=new Deal__c(Opportunity__c=opp.Id,Deal_Status__c='Funded',E_SignatureDeal__c='NO',App__c=credApp.Id,Customer_Name__c =acc.Id, Dealer_Name__c=accDealer.Id,Funding_Date__c=System.today());
        insert deal;
        
        Case newCase = new Case(status = 'Pending', Type = 'Credit Application', Origin = 'Web', AccountId = acc.Id,Credit_App__c = credApp.Id);
        insert newCase;
        
        KCP_Activities__c k1 = new KCP_Activities__c();
        k1.Case__c=newCase.Id;
        k1.Actual_Start__c=system.now();
        k1.Actual_Completion__c = null;
        k1.KCP_Activity_Name__c = 'TM Activity';
        insert k1;
        
        Credit_Asset__c c1 = new Credit_Asset__c(Credit_App__c = credApp.Id);
        Credit_Asset__c c2 = new Credit_Asset__c(Credit_App__c = credApp.Id);
        List<Credit_Asset__c>CAList = new List<Credit_Asset__c>();
        CAList.add(c1); 
        CAList.add(c2); 
        insert CAList;

        test.startTest();
        
        RPT_CreditPending obj = new RPT_CreditPending();
        obj.distictCreditApp = 1;
        obj.totalAmountRequested = 1;
        obj.avgPendingDays = 1;
        
        test.stopTest();
        System.assertNotEquals(obj, null);         
    }
    
    static testMethod void RPT_CreditPending_UT2() {
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        List<RecordType> rtype = [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId 
                From RecordType r where sobjecttype='Credit_App__c' and developername ='Credit_App'];
        
        Credit_App__c credApp = new Credit_App__c(Customer_Name__c=acc.Id,Division__c ='BI',Dealer_Name__c=accDealer.Id,Doc_Generated_Date__c=System.today(),
                                                  Exclude_from_Pending_Reports__c = false,FE_Credit_App_Created_Date__c = system.today().adddays(-20),recordTypeId=rtype[0].Id,Source_System__c='FinancExpress');  
        insert credApp;
 
        Case newCase = new Case(status = 'Pending', Type = 'Credit Application', Origin = 'Web', AccountId = acc.Id,Credit_App__c = credApp.Id);
        insert newCase;
        
        KCP_Activities__c k1 = new KCP_Activities__c();
        k1.Case__c=newCase.Id;
        k1.Actual_Start__c=system.now();
        k1.Actual_Completion__c = null;
        k1.KCP_Activity_Name__c = 'TM Activity';
        insert k1;
        
        Credit_Asset__c c1 = new Credit_Asset__c(Credit_App__c = credApp.Id);
        Credit_Asset__c c2 = new Credit_Asset__c(Credit_App__c = credApp.Id);
        List<Credit_Asset__c>CAList = new List<Credit_Asset__c>();
        CAList.add(c1); 
        CAList.add(c2); 
        insert CAList;

        test.startTest();
        
        RPT_CreditPending obj = new RPT_CreditPending();
        obj.distictCreditApp = 1;
        obj.totalAmountRequested = 1;
        obj.avgPendingDays = 1;
        obj.getReportData();
        RPT_CreditPending.reportWrapper repo = new RPT_CreditPending.reportWrapper(credApp.Id,newCase);
        repo.compareTo(repo);
        test.stopTest();
        System.assertNotEquals(obj, null);         
    }
    
        
}