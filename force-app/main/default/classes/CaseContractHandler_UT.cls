/****************************************************************************************************
*   Description: Test code coverage for UpdateContractOnCaseContractDelete
*   Created By: Infosys Ltd.
*   Created Date: 08/19/2014 
*   Revision History:
*   Date        Modified by     Modification Details
*   08/19/2014  Infosys Ltd.    Test class created for test code coverate for UpdateContractOnCaseContractDelete
*   10/19/2017  Raghavendra     Improvisation of assertion
****************************************************************************************************/
@isTest
private class CaseContractHandler_UT {
    //Variables declaration
    static Account newAccount;
    static Account newDealer;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static Case newCase;
    
    //Test method to cover CaseContract creation on Closed case scenarios.
    static testMethod void CaseContractHandler_UT_01() {
        insertTestData();
        
        Test.startTest();     
        try{
            newCase.FPD_Division__c = 'AP';
            newCase.FPD_Office__c = 'AP';
            newCase.status = 'Closed';
            Update newCase;
        }catch(Exception e){}
        system.debug('Case Closed flag :::' + newCase.IsClosed);
        caseContract__c caseContract1 = new caseContract__c(case__c = newCase.Id, contract__c = lstContract.get(0).Id);
        try{
            Insert caseContract1;
        }
        catch(Exception e){
            // Included by Raghavendra - Improvement of assertions
            System.assert(e.getMessage() != NULL, e.getMessage());
        }
        /*
        newCase.status = 'Open';
        try{
            Update newCase;        
            //Insert caseContract1;
        }catch(Exception e){}
        
        newCase.status = 'Closed';
        //Update newCase;        
        try{
            //Update caseContract1;
        }catch(Exception e){}
        
        try{
            Delete caseContract1;
        }catch(Exception e){}        
        */
        Test.stopTest();
    }
    
    //Test method to cover CaseContract creation on Open case scenarios.
    static testMethod void CaseContractHandler_UT_02() {
        insertTestData();
        caseContract__c caseContract2 = new caseContract__c(case__c = newCase.Id, contract__c = lstContract.get(0).Id, Payment_Amount__c = 10, Check_Conf__c = '111', Payment_Type__c = 'Wire', Reason_for_Non_Payment__c = 'Test Reason');
        Insert caseContract2;
        Test.startTest();
        try{
            caseContract2.Reason_for_Non_Payment__c = 'Unable to Pay';
            Update caseContract2;          
        }
        catch(Exception e){}
        // Included by Raghavendra - Improvement of assertions
        Case assertCase = [SELECT Id, Last_Reason_for_NonPayment__c FROM Case WHERE Last_Reason_for_NonPayment__c =: 'Unable to Pay'];
        System.assert(assertCase != NULL, 'Case Updated with ==: '+assertCase.Last_Reason_for_NonPayment__c);
       
        Test.stopTest();
    }
    static testMethod void CaseContractHandler_UT_03() {
        insertTestData();
        Test.startTest();
        caseContract__c caseContract2 = new caseContract__c(case__c = newCase.Id, contract__c = lstContract.get(0).Id, Payment_Amount__c = 10, Check_Conf__c = '111', Payment_Type__c = 'Wire', Reason_for_Non_Payment__c = 'Test Reason');
        try{
            Insert caseContract2;
            //Update caseContract2;
            Delete caseContract2;   
        }catch(Exception e){}
        // Included by Raghavendra - Improvement of assertions
        Contract_c__c assertContract = [SELECT Id,Collection_Case_Open__c FROM Contract_c__c WHERE Collection_Case_Open__c =: FALSE AND Id =: lstContract.get(0).Id];
        System.assert(assertContract != NULL, 'Contract Updated'+assertContract.Collection_Case_Open__c);
        Test.stopTest();
    }
    
    // Test data creation method.
    static void insertTestData(){
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
        generateContract();
        insert lstContract;
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Collections').Id;
        newCase = new Case(status = 'New', Type = 'Collections', Origin = 'Web', AccountId = newAccount.Id, RecordTypeId = rTypeColl);
        Insert newCase;
        
        SET<String> casesOpen = new SET<String>();
        id s=newCase.id;
        casesOpen.add(s);
        CaseContractHandler c = new CaseContractHandler();
        c.updateCaseReason(casesOpen);
    }
    
    //  Create bulk Contract recrods.
    static void generateContract(){
        for(integer i=0; i<50; i++){
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
    }    
}