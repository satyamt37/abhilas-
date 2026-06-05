@isTest
//DP03/2018
public with sharing class GP_RelatedReceipts_Offsystems_UT {
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForBrazil();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        
        Contract_c__c contract = GP_TestData.createTestPortalContract_Brazil();//DP build brazil contract
        User user = GP_TestData.createTestBrazilUser(contract);//DP creating brazil user and associating with brazil contract.
        
        
        System.debug('DPcontract:'+contract);
        GP_Properties__c newDealerProperties = new GP_Properties__c();
        newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
        newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
        insert newDealerProperties;
        
        
        Test.setMock(WebServiceMock.class, new GP_RelatedReceipts_BrazilMock());
        
        Test.startTest();
        
        System.runAs(user){
            PageReference pageRef = Page.GP_RelatedReceipts_Offsystm;
            pageRef.getParameters().put('contractId', contract.Id);
            Test.setCurrentPage(pageRef);
            GP_RelatedReceiptscontroller_Offsystems con = new GP_RelatedReceiptscontroller_Offsystems();
            con.runquery();
            GP_RelatedReceiptscontroller_Offsystems.sortlist(con.relatedReceiptsPages,'paymentAmount','Asc');
            GP_RelatedReceiptscontroller_Offsystems.sortlist(con.relatedReceiptsPages,'dueDate','Asc');
            GP_RelatedReceiptscontroller_Offsystems.sortlist(con.relatedReceiptsPages,'invNbr','Asc');
            GP_RelatedReceiptscontroller_Offsystems.sortlist(con.relatedReceiptsPages,'invNbr','desc');
            GP_RelatedReceiptscontroller_Offsystems.sortlist(con.relatedReceiptsPages,'test','Asc');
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
            //system.assertEquals('Yes', con.isBrazil);
            
            con.renderPdf();
            con.invoiceNum = '12345';
            con.isError = true;
            con.errMessage = 'testmessage';
            con.country = 'Brazil';
            
            GP_RelatedReceiptscontroller_Offsystems.vsDecimalOpenItem vOpen = new GP_RelatedReceiptscontroller_Offsystems.vsDecimalOpenItem(string.valueof(system.today()),'1234',string.valueof(system.today()),'253.25');
            vOpen.getValStringBR('invoiceNumber');
            vOpen.getValDateBR('dueDate');
            vOpen.getValDecimalBR('AmountRecieved');  
        }

        Test.stopTest();
        
    }
}