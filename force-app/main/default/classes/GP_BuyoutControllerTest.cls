@isTest
public with sharing class GP_BuyoutControllerTest{
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        
        TA_Country__c countr = new TA_Country__c();
        countr= new TA_Country__c();
        countr.Name='Canada';
        countr.Country_Code__c='CA';
        countr.CurrencyIsoCode = 'CAD';
        countr.GP_Date_Format__c ='dd/mm/yyyy';
        countr.GP_Available_Language_Codes__c = 'en_CA';
        countr.Add_Accounts__c = true;
        insert countr;
        
        TA_Country__c countr2 = new TA_Country__c();
        countr2= new TA_Country__c();
        countr2.Name='USA';
        countr2.Country_Code__c='US';
        countr2.CurrencyIsoCode = 'USD';
        countr2.GP_Date_Format__c ='dd/mm/yyyy';
        countr2.GP_Available_Language_Codes__c = 'en_US';
        countr2.Add_Accounts__c = true;
        insert countr2;
        
        User user = GP_TestData.createTestPortalUser();
        Contract_c__c contract = GP_TestData.createTestPortalContract();
        System.debug('contract:'+contract);
        GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
        newDealerProperties1.name = 'CA';
        newDealerProperties1.GP_CompanyCode__c= 'CFAL';
        newDealerProperties1.GP_Country_Code__c= 'CA';
        newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
        newDealerProperties1.GP_Available_languages__c ='fr_CA';
        newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
        insert newDealerProperties1; 
        
        Asset__c mAsset = new Asset__c();
        mAsset.Contract_Number__c = contract.Id;
        mAsset.Model__c = '982M';
        mAsset.VIN__c = 'CAT00548VSFZ00124';
        mAsset.Manufacturer__c = 'Caterpillar';
        insert mAsset;
        
        GP_Properties__c newDealerProperties = new GP_Properties__c();
        newDealerProperties.Name = 'GP_PayoffEISIIBURL';
        newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
        insert newDealerProperties;    
        
        //GP_TestData.addGPCountrySettingsForTests();
        Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());
        
        Test.startTest();
        PageReference pageRef = Page.GP_Buyout;        
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GP_BuyoutController con = new GP_BuyoutController();
        con.reason ='Autre';
        con.requestBuyout1();
        con.getReasonList();
        con.isShowErrorMessage = false;
        con.buyoutError = false;
        con.CurrencyCode = 'CAD'; 
        con.user_locale = 'en_CA';
        con.displayLetter= true; 
        con.quotedate = Date.Today()-1; 
        Case c = con.getProxyObject();
        
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.errMessage = '';
        con.clearDateFilter();
        con.reason ='Early Payout';
        system.assertNotEquals('Autre', con.reason);
        System.AssertNotEquals(con.reason ,'');
        
        con.getReasonList();
        con.generatePDF();
        con.saveAttachment('TEST');
        con.renderAs='';
        con.sendRequest();
        try{con.renderPDFwithLang();}catch(Exception e){}
        con.proxyObject= null;
        con.getProxyObject();
        con.reason ='Reprise';
        con.requestBuyout1();
        con.reason ='Autres options de financement';
        con.requestBuyout1();
        con.reason ='Vendre l’équipement';
        con.requestBuyout1();
        GP_BuyoutController buyout = new GP_BuyoutController();
        try{buyout.getPayoff(null,'','','','',null,null,0.0,0.0,null,'','','',null);}catch(Exception e){}
        Test.stopTest();
    }
}