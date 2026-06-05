@isTest
public class GP_AmortizationMobileControllerTest {

    @isTest
    static void testGeneratePDFLightningMobile_Success() {
        // Arrange
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();

        User testUser = GP_TestData.createTestPortalUser();
         GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c ();
            newDealerProperties1.name = 'US';
            newDealerProperties1.GP_CompanyCode__c= 'CAT';
            newDealerProperties1.GP_Country_Code__c= 'US';
            newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
            insert newDealerProperties1;  
        GP_CountrySettings__c newDealerProperties2 = new GP_CountrySettings__c ();
            newDealerProperties2.name = 'CN';
            newDealerProperties2.GP_CompanyCode__c= 'CAT';
            newDealerProperties2.GP_Country_Code__c= 'CN';
            newDealerProperties2.GP_LetterCode__c ='en_US~TEST;TEST~TEST';
            insert newDealerProperties2;
            
            
             GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.name = 'GP_AmortEISIIBURL';
            newDealerProperties.long_value__c= 'https://google.com';
            insert newDealerProperties; 

       

        // Register mock
        Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getAmortScheduleMock());

        // Act
        System.runAs(testUser) {
            Contract_c__c contract = GP_TestData.createTestPortalContract_US();
            Test.startTest();
            GP_AmortizationMobileController controller = new GP_AmortizationMobileController(contract.Id);
            PageReference result = controller.generatePDFLightningMobile();
            String base64Doc = EncodingUtil.base64Encode(Blob.valueOf('Test PDF Content'));
            controller.saveAttachment(base64Doc); 
            Test.stopTest();

            // Assert
            System.assertNotEquals(null, result, 'The PageReference should not be null');
            System.assert(controller.pdfurl != null, 'The pdfurl should have been set');
            System.assertEquals(true, controller.isError, 'Should not flag error on success');
        }
    }

    @isTest
    static void testGeneratePDFLightningMobile_ErrorFlow() {
        // Arrange
        GP_TestData.addPortalManagerOverageIDForTests();
        User testUser = GP_TestData.createTestPortalUser();
       

        GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c ();
        newDealerProperties1.name = 'US';
        newDealerProperties1.GP_CompanyCode__c= 'CAT';
        newDealerProperties1.GP_Country_Code__c= 'US';
        newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
        insert newDealerProperties1;  
        GP_CountrySettings__c newDealerProperties2 = new GP_CountrySettings__c ();
        newDealerProperties2.name = 'CN';
        newDealerProperties2.GP_CompanyCode__c= 'CAT';
        newDealerProperties2.GP_Country_Code__c= 'CN';
        newDealerProperties2.GP_LetterCode__c ='en_US~TEST;TEST~TEST';
        insert newDealerProperties2;


        GP_Properties__c newDealerProperties = new GP_Properties__c();
        newDealerProperties.name = 'GP_AmortEISIIBURL';
        newDealerProperties.long_value__c= 'https://google.com';
        insert newDealerProperties; 

        // Don't insert Letter Metadata to simulate missing config
        Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getAmortScheduleMock());

        // Act
        System.runAs(testUser) {
            Test.startTest();
            Contract_c__c contract = GP_TestData.createTestPortalContract_US();
            GP_AmortizationMobileController controller = new GP_AmortizationMobileController(contract.Id);
            PageReference result = controller.generatePDFLightningMobile();
            Test.stopTest();

            // Assert
            System.assertNotEquals(null, result, 'PageReference should still be returned');
            System.assert(controller.isError, 'isError should be true due to missing metadata');
            System.assert(controller.pdfurl.contains('/exception'), 'Should redirect to /exception on error');
        }
    }

    @isTest
    static void testConstructor_NullContractId() {
        // Act
        GP_AmortizationMobileController controller = new GP_AmortizationMobileController(null);

        // Assert
        System.assertEquals(null, controller.contDetails, 'contDetails should be null when no ID is passed');
    }
}