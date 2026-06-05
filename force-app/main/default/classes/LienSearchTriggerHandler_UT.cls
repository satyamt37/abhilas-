/****************************************************************************************************
*   Description: Test code coverage for LienSearchTriggerHandler
*   Created By: Infosys Ltd.
*   Revision History:
*   Date        Modified by     Modification Details
*   08/20/2014  Infosys Ltd.    Test class created for test code coverate for LienSearchTriggerHandler
****************************************************************************************************/
@isTest
private class LienSearchTriggerHandler_UT {
    //Variables declaration
    static Account newCustomer;
    static Account newDealer;
    static Credit_App__c newCA;
    static Lien_Search__c newLS;
    static Case newCase;
    static Contract_c__c newContract;
    
    //Main test method.
    static testMethod void LienSearchTriggerHandler_UT() {
        insertTestData();
        Test.startTest();
        newLS = new Lien_Search__c(Case__c = newCase.Id, Lien_Search_Status__c = 'Blanket', Contract__c = newContract.Id);
        insert newLS;
        //newLS = new Lien_Search__c(Case__c = newCase.Id, Lien_Search_Status__c = 'Blanket');
        //insert newLS;
        Lien_Search__c insertedLS = [SELECT Id, Account__c, Prospect__c FROM Lien_Search__c];  

        System.assertEquals(insertedLS.Account__c, newCustomer.Id);
        Test.stopTest();
    }
    
    // Test data creation method.
    static void insertTestData(){
        newCustomer = utilTestCRMService.createAccount('Test Customer', 'USD');
        newDealer = utilTestCRMService.createDealer();
        newCA = utilTestCRMService.createCreditApp('Test CA', newDealer.Id, 'USD', newCustomer.Id);
        newContract = utilTestCRMService.createContract('Test Con', 'USD');
        newCase = new Case(status = 'New', Type = 'Credit to Cash', AccountId = newCustomer.Id);
        insert newCase;
        newContract.Account__c = newCustomer.Id;
        update newContract;
    }  
}