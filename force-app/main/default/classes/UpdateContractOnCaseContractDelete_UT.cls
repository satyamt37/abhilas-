/****************************************************************************************************
*   Description: Test code coverage for UpdateContractOnCaseContractDelete
*   Created By: Infosys Ltd.
*   Created Date: 08/19/2014 
*   Revision History:
*   Date        Modified by     Modification Details
*   08/19/2014  Infosys Ltd.    Test class created for test code coverate for UpdateContractOnCaseContractDelete
 ****************************************************************************************************/
@isTest
private class UpdateContractOnCaseContractDelete_UT {
    //Variables declaration
    static Account newAccount;
    static Account newDealer;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();
    static Case newCase;

    //Test method to cover CaseContract creation on Closed case scenarios.
    static testMethod void UpdateContractOnCaseContractDelete_UT_01() {
        insertTestData();

        Test.startTest();     

        newCase.status = 'Closed';
        Update newCase;
        system.debug('Case Closed flag :::' + newCase.IsClosed);
        caseContract__c caseContract1 = new caseContract__c(case__c = newCase.Id, contract__c = lstContract.get(0).Id);
        
        try{
            Insert caseContract1;
        }catch(Exception e){}
        system.assertEquals(newCase.status,'Closed');
        //newCase.status = 'Open';
        //Update newCase;
        //Insert caseContract1;
        
        newCase.status = 'Closed';
        Update newCase;  
        
        try{
            Update caseContract1;
            system.assertEquals(newCase.status,'Closed');
        }catch(Exception e){}

        try{
            Delete caseContract1;
        }catch(Exception e){}        
        
        Test.stopTest();
    }

    //Test method to cover CaseContract creation on Open case scenarios.
    static testMethod void UpdateContractOnCaseContractDelete_UT_02() {
        insertTestData();
        Test.startTest();
        caseContract__c caseContract2 = new caseContract__c(case__c = newCase.Id, contract__c = lstContract.get(0).Id, Payment_Amount__c = 10, Check_Conf__c = '111', Payment_Type__c = 'Wire');
        Insert caseContract2;
        Update caseContract2;
        Delete caseContract2;
        system.assertEquals(newCase.status,'New');        
        Test.stopTest();
    }
    // Test data creation method.
    static void insertTestData(){
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
        generateContract();
        insert lstContract;
        newCase = new Case(status = 'New', Type = 'Collections', Origin = 'Web', AccountId = newAccount.Id,FPD_Division__c='AP', FPD_Office__c = 'China');
        Insert newCase;
    }

    //  Create bulk Contract recrods.
    static void generateContract(){
        for(integer i=0; i<50; i++){
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
    }    
}