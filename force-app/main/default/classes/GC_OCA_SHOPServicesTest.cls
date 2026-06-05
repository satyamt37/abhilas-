/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesTest
Created Date       : August 22, 2025
@description       : Use Workbench to test - /services/apexrest/MCF/OCA/SHOPServices/createOca
@author            : Niraj
Modification Log:
Ver   Date         Author                   Modification
1.0   08-22-2025   Niraj                    Initial Version
1.1   09-10-2025   Karl                     Re-wrote tests to reflect strongly typed parameters
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
@isTest
public class GC_OCA_SHOPServicesTest {
    
    @isTest
    public static void createOCATest(){
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        string requestJSON = GC_OCA_SHOPServicesTestData.serializeRequest(request);
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications'; 
        req.httpMethod = 'POST';
        req.requestBody = blob.valueOf(requestJSON);
        RestContext.request = req;
        RestContext.response = res;

        system.runas(integrationUser){
            GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            
            test.startTest();

            GC_OCA_SHOPServices.CreateOcaResponse response = GC_OCA_SHOPServices.createOca();

            test.stopTest();

            //assertions
            system.assertNotEquals(response.ocaId, null);
            system.assertNotEquals(response.status, null);
            system.assertEquals(response.code, null);
            system.assertEquals(response.description, null);

        }
    }
        
    @isTest
    public static void createOCAExceptionTest(){
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        string requestJSON = GC_OCA_SHOPServicesTestData.serializeRequest(request);
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications'; 
        req.httpMethod = 'POST';
        req.requestBody = blob.valueOf(requestJSON);
        RestContext.request = req;
        RestContext.response = res;

        system.runas(integrationUser){
            GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);

            test.startTest();
            
            
            dealer.Dealer_Code_del__c = 'XXXX'; //update this to something invalid and the OCA creation will fail
            update dealer;
            GC_OCA_SHOPServices.CreateOcaResponse response = GC_OCA_SHOPServices.createOca();
            
            //assertions
            system.assertEquals(response.ocaId, null);
            system.assertEquals(response.status, null);
            system.assertNotEquals(response.code, null);
            system.assertNotEquals(response.description, null);

            test.stopTest();
        }
        
    }
}