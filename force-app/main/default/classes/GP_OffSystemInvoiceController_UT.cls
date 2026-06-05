@isTest
//DP03/2018
public with sharing class GP_OffSystemInvoiceController_UT {
    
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
        
        Test.startTest();
        Test.setMock(WebServiceMock.class, new GP_OffSystemInvoiceMock());
        System.runAs(user){
            PageReference pageRef = Page.GP_OffSystmInvoicePage;
            pageRef.getParameters().put('contractId', contract.Id);
            Test.setCurrentPage(pageRef);
            GP_OffSystemInvoicecontroller con = new GP_OffSystemInvoicecontroller();        
            con.loadContactInfo();
            con.printPDF();
            con.redirectPage();
            //Commented due to failing test class as con11 is not used anywhere - Suprotim
            //GP_LoginController vGPLogin = new GP_LoginController();
           // GP_Global_Gateway_Controller vGateWay = new GP_Global_Gateway_Controller();
            
            //GP_OffSystemInvoicecontroller con11 = new GP_OffSystemInvoicecontroller(vGPLogin); 
            
            GP_OffSystemInvoicecontroller con12 = new GP_OffSystemInvoicecontroller(); 

            con.linkToDoc = 'http://test.com';
            con.contractId = contract.Id;
            con.lang ='Test';
            con.tmpCountry ='USA';
            con.isSandbox = true;
            con.dealerHeader = false;
            con.getLiveChatDeployment();
            con.storeLocaleCookie();
            con.storeGlobalGatewayLocaleCookie();
            string phone = con.supportPhone;//'12345678';
            string email =  con.supportEmail;//'test@test.com';
            con.storeGlobalGatewayLocaleCookie();
            con.storeLocaleCookie();
             
        }

        Test.stopTest();
    }
}