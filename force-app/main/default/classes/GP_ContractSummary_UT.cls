@isTest
private class GP_ContractSummary_UT {
/*
    static testmethod void testContractSummary() {
        GP_TestData.addAllowedBranchCodesForTests();
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'FCC';
        cont.Account__c = acct.Id;
        update cont;
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        insert new GP_Session_Data__c(Last_Contract_ID__c=cont.Id);
        Asset__c asst = new Asset__c();
        asst.Name = 'testassetportal';
        asst.Contract_Number__c = cont.Id;
        asst.Account__c = acct.Id;
        insert asst;
        System.runas(user){
        PageReference pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
        //Test.setMock(WebServiceMock.class, new GP_HOVMock());
        Test.startTest();
        GP_ContractSummary controller = new GP_ContractSummary();
        //controller.getInvoices();
        //controller.saveLastContract();
        controller.runQuery();
        controller.placeHolder();
        system.assertNotEquals(null, controller.assets);
        
        List<CP_hovIntegration.hovDocument> myDocs = new List<CP_hovIntegration.hovDocument>();
        CP_hovIntegration.hovDocument myDoc = new CP_hovIntegration.hovDocument();
        myDocs.add(myDoc);
        GP_ContractSummary.sortList(myDocs, null, 'asc');
        GP_ContractSummary.sortList(myDocs, 'amount', 'asc');
        GP_ContractSummary.sortList(myDocs, 'amount', 'desc');
        GP_ContractSummary.sortList(myDocs, 'invDate', 'asc');
        
        pageRef.getParameters().put('srtColumn', 'amount');
        pageRef.getParameters().put('srtDir', 'asc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        pageRef.getParameters().put('srtColumn', 'invDate');
        pageRef.getParameters().put('srtDir', 'desc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        pageRef.getParameters().put('srtColumn', 'fake');
        pageRef.getParameters().put('srtDir', 'asc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        pageRef.getParameters().put('srtColumn', 'invoiceNum');
        pageRef.getParameters().put('srtDir', 'asc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        pageRef.getParameters().put('srtColumn', 'customerName');
        pageRef.getParameters().put('srtDir', 'asc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        pageRef.getParameters().put('srtColumn', 'customerName');
        pageRef.getParameters().put('srtDir', 'asc');
        Test.setCurrentPage(pageRef);
        controller.runQuery();
        
        GP_ContractSummary.translateText('conditional sale');
        GP_ContractSummary.translateText('lease purchase');
        GP_ContractSummary.translateText('operating lease');
        GP_ContractSummary.translateText('revolving lease');
        GP_ContractSummary.translateText('true lease');
        GP_ContractSummary.translateText('test');
        
        }
        
        
        Test.stopTest();
    }
    
    static testmethod void testContractSummaryPastDue() {
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Past_Due_Total__c = 9001;
        cont.source__c = 'US';
        cont.Account__c = acct.Id;
        update cont;
        insert new GP_Session_Data__c(Last_Contract_ID__c=cont.Id);
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        System.runas(user){
        PageReference pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
        Test.setMock(WebServiceMock.class, new CP_HOVMock());
        Test.startTest();
        GP_ContractSummary controller = new GP_ContractSummary();
        
         GP_Pagination controller11 = new GP_Pagination();
         controller11.Contract = cont;
        }
        Test.stopTest();
    }
    
    static testmethod void testPDFDownload() {
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        GP_TestData.addLVLSettingsForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'FCC';
        cont.Account__c = acct.Id;
        update cont;        
        insert new GP_Session_Data__c(Last_Contract_ID__c=cont.Id);
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        System.runas(user){
        PageReference pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
        Test.setMock(HttpCalloutMock.class, new CP_HOVInvoiceMock());
        Test.startTest();
        GP_ContractSummary controller = new GP_ContractSummary();
        controller.invoiceNum = '12345';
        controller.getPDF();
        }
        Test.stopTest();
    }
   
    static testmethod void testPDFDownloadError() {
        //Cause exception by leaving off mock declaration
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'FCC';
        cont.Account__c = acct.Id;
        update cont;        
        insert new GP_Session_Data__c(Last_Contract_ID__c=cont.Id);
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        System.runas(user){
        PageReference pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);        
        Test.startTest();
        GP_ContractSummary controller = new GP_ContractSummary();
        controller.invoiceNum = '12345';
        controller.getPDF();
        }
        Test.stopTest();
    }
    
    static testmethod void testPDFDownloadBadBinary() {
        //Cause exception by using wrong mock response
        User user = GP_TestData.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'FCC';
        cont.Account__c = acct.Id;
        update cont;        
        insert new GP_Session_Data__c(Last_Contract_ID__c=cont.Id);
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        System.runas(user){
        PageReference pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
       // Test.setMock(HttpCalloutMock.class, new CP_CA_StatementMock());
        Test.startTest();
        GP_ContractSummary controller = new GP_ContractSummary();
        controller.invoiceNum = '12345';
        controller.isPastDue = true;
        controller.isAmtDue = true;
        controller.invoicesLoaded = true;
        controller.invoiceNums='test';
        controller.badStatus  = false;
        controller.iDisposedCurrentBalance = 10.1;
        controller.isDealerUser = true;
        controller.currencyCode = 'BRL';
        controller.daysTilDue =5;
        controller.termLease =true;
        controller.acct = acct;
        controller.ContractView = 'Yes';
        controller.getPDF();
        controller.showBuyout = true;
        controller.isDisposedContract = true;
        controller.conBalance = 1.2;
        controller.contractType = 'Lease/Loan';
        controller.country = 'Brazil';
        controller.possible_amount_due = 1752.22;
        controller.iscontractview1 = true;
        controller.iscontractview2 = true;
        controller.iscontractview3 = true;
        controller.iscontractview5 = true;
        controller.number_format = '125-25';
        }
        Test.stopTest();
    }*/
}