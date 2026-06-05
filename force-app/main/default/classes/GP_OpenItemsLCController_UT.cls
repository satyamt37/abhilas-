@isTest
public with sharing class GP_OpenItemsLCController_UT {
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TestData.createTestPortalUser();
        Contract_c__c contract = GP_TestData.createTestPortalContract();
        System.debug('contract:'+contract);
         GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
            newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties;
        Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
        
        Test.startTest();
        PageReference pageRef = Page.GP_OpenItemDetails;
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        GP_OpenItemsLCController con = new GP_OpenItemsLCController();
        con.runquery();
        GP_OpenItemsLCController.sortlist(con.openItemsPages,'paymentAmount','Asc');
        GP_OpenItemsLCController.sortlist(con.openItemsPages,'dueDate','Asc');
        GP_OpenItemsLCController.sortlist(con.openItemsPages,'invNbr','Asc');
        GP_OpenItemsLCController.sortlist(con.openItemsPages,'invNbr','desc');
        GP_OpenItemsLCController.sortlist(con.openItemsPages,'test','Asc');
        con.runquery();
        Case c = con.getProxyObject();
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.clearDateFilter();
        con.printPdf();
        Test.stopTest();

    }
    
}