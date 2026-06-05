@isTest
public class GP_hovIntegrationTest {
    
    // Fake Callout Mock for getPDF
    private class FakeHovCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            
            // Fake SOAP Response with PDFData
            String fakeResponse = 
                '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">' +
                '<soapenv:Body>' +
                '<PDFData>' + EncodingUtil.base64Encode(Blob.valueOf('Fake PDF Content')) + '</PDFData>' +
                '</soapenv:Body>' +
                '</soapenv:Envelope>';
            
            res.setBody(fakeResponse);
            return res;
        }
    }
    
    @testSetup
    static void setupTestData() {
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createTetsGPCountrySettings();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addLVLSettingsForTests();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.name = '001-15345-000';
        cont.Next_Due_Date__c = date.today().addDays(-1);
        cont.source__c = 'FCC';
        cont.Account__c = acct.Id;
        update cont;
        
        
        
        GP_CountrySettings__c gpSettings = new GP_CountrySettings__c(
            Name = 'US',
            GP_Country_Code__c ='US',
            security_key__c = '9XPVMwFv31wfkQp/GaBw/Q3xIlBeHzlk+vIScj0Ezzw=',
            GP_Dealer_Locator_Link__c = 'http://www.cat.com/zh_CN/support/dealer-locator.html#',
            GP_Dealer_Locator_Link2__c = 'http://www.cat.com/zh_CN/support/dealer-locator.html#',
            GP_Available_languages__c = 'en',
            GC_Community_Languages__c = 'en',
            GP_Region__c = 'Region',
            GP_Tax_Letter_Type__c = 'Tax Letter',
            HOV_Use_Prefix__c= False
        );  
        insert gpSettings;
    }
    
    
    @isTest
    static void testGetPDF_NewDocument() {
        GP_hovIntegration obj = new GP_hovIntegration();
        
        // Mock callout
        Test.setMock(HttpCalloutMock.class, new FakeHovCalloutMock());
        
        Test.startTest();
        PageReference pdfUrl = obj.getPDF(
            'GIN123', 
            'US', 
            'true', 
            '006 US - Direct', 
            'SomeDB'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, pdfUrl, 'PDF URL should be returned');
        System.assert(pdfUrl.getUrl().contains('FileDownload'), 'Should generate file download link');
    }
    
    @isTest
    static void testGetPDF_ExistingDocument() {
        GP_hovIntegration obj = new GP_hovIntegration();
        
        // Insert a fake Document as if it already existed
        Document d = new Document(
            Name = 'LLportalPDF-GIN123-US.pdf',
            Body = Blob.valueOf('TestContent'),
            FolderId = UserInfo.getUserId()
        );
        insert d;
        
        Test.startTest();
        PageReference pdfUrl = obj.getPDF(
            'GIN123', 
            'US', 
            'false', 
            '006 US - Direct', 
            'SomeDB'
        );
        Test.stopTest();
        
        System.assertNotEquals(null, pdfUrl, 'Should return a PageReference for existing doc');
    }
    
    @isTest
    static void testHovDocument() {
        GP_hovIntegration.hovDocument doc = new GP_hovIntegration.hovDocument();
        doc.CA_GCNN = 'CA_GCNN';
        doc.CA_GCNUM = 'CA_GCNUM' ;
        doc.CA_GMC = 'CA_GMC';
        doc.CA_HOVPLID = 'CA_HOVPLID';
        doc.CA_GPRDT = 'CA_GPRDT';
        doc.CA_GPST = 'CA_GPST';
        doc.CA_GPDT = 'CA_GPDT';
        doc.CA_GEID = 'CA_GEID';
        doc.CA_GEVI = 'CA_GEVI';
        doc.CA_GELST = 'CA_GELST';
        doc.CA_GVDT = 'CA_GVDT';
        doc.CA_BADEID = 'CA_BADEID';
        doc.CA_GDDF = 'CA_GDDF';
        doc.CA_GINVF ='CA_GINVF';
        doc.CA_IBLOC ='CA_IBLOC';
        doc.CA_IBTIME ='CA_IBTIME';
        doc.CA_OBLOC ='CA_OBLOC';
        doc.CA_BADIDY ='CA_BADIDY';
        doc.CA_RPTS ='CA_RPTS';
        doc.PAGES = 'PAGES';
        
        doc.CA_GIN = 'CA_GIN';
        doc.CA_GNM = 'CA_GNM';
        doc.CA_GDT = Date.today();
        doc.CA_GAMT = 12.34;
        
        System.assert(doc.getValString('invoiceNum') ==  'CA_GIN');
        System.assert(doc.getValString('test') == 'CA_GNM');
        System.assert(doc.getValDecimal('invoiceNum')== 12.34);
        System.assert(doc.getValDate('invoiceNum') == Date.today());
    }
    
    
}