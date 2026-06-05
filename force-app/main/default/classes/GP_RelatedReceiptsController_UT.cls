@isTest
public with sharing class GP_RelatedReceiptsController_UT {
    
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
              GP_Properties__c newDealerProperties1 = new GP_Properties__c();
            newDealerProperties1.Name = 'GP_PaymentHistoryEISIIBURL';
            newDealerProperties1.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties1;
            
        Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
        
        Test.startTest();
        PageReference pageRef = Page.GP_RelatedReceipts;
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        GP_RelatedReceiptsController con = new GP_RelatedReceiptsController();
        con.runquery();
        GP_RelatedReceiptsController.sortlist(con.relatedReceiptsPages,'paymentAmount','Asc');
        GP_RelatedReceiptsController.sortlist(con.relatedReceiptsPages,'postDate','Asc');
        GP_RelatedReceiptsController.sortlist(con.relatedReceiptsPages,'checkNbr','Asc');
        GP_RelatedReceiptsController.sortlist(con.relatedReceiptsPages,'checkNbr','desc');
        GP_RelatedReceiptsController.sortlist(con.relatedReceiptsPages,'test','Asc');
        con.runquery();
        Case c = con.getProxyObject();
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.clearDateFilter();
        con.printPdf();
        System.assertEquals(con.relatedReceiptsPages.size(),1);
        Test.stopTest();

    }
    
}