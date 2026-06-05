@isTest
private class OR_PayHistoryController_UT {
    //Variables declaration
    static Account newAccount;
    static Account newDealer;
    static list<Contract_c__c> lstContract = new list<Contract_c__c>();

    static testMethod void PayHistoryPerChargeCode_UT() {
        insertTestData();
        Test.startTest();

        // Set test page passing initial parameters.
        PageReference pageRef = Page.OR_Pay_History;
        Test.setCurrentPage(pageRef);
        apexPages.currentPage().getParameters().put('Id', newAccount.Id);
        apexPages.currentPage().getParameters().put('sDB', 'USA');
        apexPages.currentPage().getParameters().put('ccan', '12345');
        
        //  Call to main webservice method without mock data. This will fail to make EIS call.
        OR_PayHistoryController ph1 = new OR_PayHistoryController();

        //  Set mock webservice callout return.

        Test.setMock(WebServiceMock.class, new OR_PayHistoryMock());
        //utilTestMockCallout.OR_PayHistoryMock();


        //  Call to main webservice callout method.
        OR_PayHistoryController ph2 = new OR_PayHistoryController();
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
        apexPages.currentPage().getParameters().put('srtColumn', 'ContractNumber');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'OperatingUnit');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'LineAmount');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'InvoiceNumber');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'LineTaxAmount');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'LineAmountApplied');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'TotalDue');
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'LineType'); 
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'Aging'); 
        ph2.sortByField();
        apexPages.currentPage().getParameters().put('srtColumn', 'RemainingAmount'); 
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
        GP_Properties__c newDealerProperties = new GP_Properties__c();
        newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
        newDealerProperties.Long_Value__c= 'DWH/getebsopenbillables';
        insert newDealerProperties; 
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