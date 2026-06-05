@isTest
public class GC_RR_Web_Enroll_CCID_APIMockIsTest {
    
    @isTest
    static void testGetEnrollOrgnizationDetails() {
        GP_Properties__c properties = new GP_Properties__c();
        properties.Name ='RR_HeliosCustomerClientSecret_nonProd';
        properties.Long_Value__c ='I736O8mNRGakNUo7qkIWJSdLcpBM8j7nBAbkJHxIL5rntp3BCUZ1TBs2r4PsMK4x';
        insert properties;
        
     String ccid = 'test_ccid';  // Create mock web response
     GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = new GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails();
     cod.customerOrganizationBusinessName = 'Test Business Name';
     Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest1());
    Test.startTest();
     
         //List<String> result = GC_RR_LinkVantageController.getEnrollOrgnizationDetails(ccid);
     Test.stopTest();
    }

}