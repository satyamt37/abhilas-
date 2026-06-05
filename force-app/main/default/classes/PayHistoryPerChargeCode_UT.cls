/****************************************************************************************************
*   Description: Test code coverage for PayHistoryPerChargeCode
*   Created By: Infosys Ltd.
*   Created Date: 05/17/2013 
*   Revision History:
*   Date        Modified by     Modification Details
*   05/17/2013  Infosys Ltd.    Test class created for test code coverate for PayHistoryPerChargeCode
 ****************************************************************************************************/
@isTest
private class PayHistoryPerChargeCode_UT{
    //Variables declaration
    static Account newAccount;
    static Account newDealer;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();

    static testMethod void PayHistoryPerChargeCode_UT() {
        insertTestData();
        Test.startTest();

        customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse phResponse = new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeResponse();
        
        // Set test page passing initial parameters.
        PageReference pageRef = Page.PayHistoryPerChargeCode;
        Test.setCurrentPage(pageRef);
        apexPages.currentPage().getParameters().put('Id', newAccount.Id);
        apexPages.currentPage().getParameters().put('sDB', 'USA');
        apexPages.currentPage().getParameters().put('ccan', '12345');
        
        //  Call to main webservice method without mock data. This will fail to make EIS call.
        PayHistoryPerChargeCode ph1 = new PayHistoryPerChargeCode();

        //  Set mock webservice callout return.
        Test.setMock(WebServiceMock.class, new utilTestMockCallout.PayHistoryPerChargeCodeMock());

        //  Call to main webservice callout method.
        PayHistoryPerChargeCode ph2 = new PayHistoryPerChargeCode();
        ph2.getDisplay();
        ph2.PayHistorySelected();
        ph2.setPageNext();
        ph2.setPageLast();
        ph2.setPageFirst();
        ph2.setPagePrev();
        ph2.setRenderAsPDF();
        ph2.setRenderAsXls();
        ph2.getDisableNext();
        ph2.getDisablePrev();
        ph2.getPageNo();
		
        apexPages.currentPage().getParameters().put('srtColumn', 'DueDate');       
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'PostingDate');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'SystemDate');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'InvoiceAmount');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'InvoiceNumber');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'OutstandingBalance');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'ContractNumber');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'PaymentMemo');
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'ChargeDescription'); 
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'AgingBucket'); 
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'BatchNumber'); 
		ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'PaymentMethod'); 
		ph2.sortByField();      
        //  Set up error data for Infolease response object.
/*        customerservicePayhistoryperchargecoder.ErrorReturn errorRet;
        errorRet.ErrorMessage = 'No matching records found in Infolease :::' ;
        phResponse.ErrorReturn = errorRet;
*/
        Test.stopTest();
    }

    // Test data creation method.
    static void insertTestData(){
        newAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        newDealer = utilTestCRMService.createAccount('Test Dealer', 'USD');
        generateContract();
        insert lstContract;
        utilTestCRMService.createCRMEndPoint();      
        insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');  
    } 
    
    //  Create bulk Contract recrods.
    static void generateContract(){
        for(integer i=0; i<50; i++){
            Contract_c__c c=new Contract_c__c(Name = 'CON-0001', Account__c=newAccount.Id, Active_Assets__c=2);
            lstContract.add(c);
        }
    }   
}