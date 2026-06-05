@isTest
//kjhb 03/2018
public with sharing class GP_OpenItemsController_OffSystems_TEST {
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForBrazil();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        
        Contract_c__c contract = GP_TestData.createTestPortalContract_Brazil();//kjhb build brazil contract
        User user = GP_TestData.createTestBrazilUser(contract);//kjhb creating brazil user and associating with brazil contract.
        
        
        System.debug('kjhb contract:'+contract);
        GP_Properties__c newDealerProperties = new GP_Properties__c();
        newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
        newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
        insert newDealerProperties;
        
        
        Test.setMock(WebServiceMock.class, new GP_OpenBIllables_BrazilMock());
        
        Test.startTest();
        
        System.runAs(user){
            PageReference pageRef = Page.GP_OpenItemDetails_Offsystm;
            pageRef.getParameters().put('contractId', contract.Id);
            Test.setCurrentPage(pageRef);
            GP_OpenItemsController_OffSystems con = new GP_OpenItemsController_OffSystems();
            con.runquery();
            GP_OpenItemsController_OffSystems.sortlist(con.openItemsPages,'paymentAmount','Asc');
            GP_OpenItemsController_OffSystems.sortlist(con.openItemsPages,'dueDate','Asc');
            GP_OpenItemsController_OffSystems.sortlist(con.openItemsPages,'invNbr','Asc');
            GP_OpenItemsController_OffSystems.sortlist(con.openItemsPages,'invNbr','desc');
            GP_OpenItemsController_OffSystems.sortlist(con.openItemsPages,'test','Asc');
            con.runquery();
            Case c = con.getProxyObject();
            c.Start_Date__c = Date.Today()-1;
            c.End_Date__c = Date.Today()+1;
            con.dateFilter();
            con.clearDateFilter();

            PageReference pdfPrint = con.printPDF();
            boolean prPdfPrint = false;
            if (pdfPrint != null)
            {
                prPdfPrint = true;
            }
            system.assertEquals(true, prPdfPrint);
            system.assertEquals('Yes', con.isBrazil);
            
            con.renderPdf();     
        }

        Test.stopTest();
        
    }
}