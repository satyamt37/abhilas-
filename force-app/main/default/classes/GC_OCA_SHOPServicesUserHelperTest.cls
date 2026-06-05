/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesUserHelper
Created Date       : August 18, 2025
@description       : Creates Account, Contact, and User for the SHOP-OCA integration
@author            : Vishal
Modification Log:
Ver   Date         Author                   Modification
1.0   08-20-2025   Vishal Chaware           Initial Version
2.0   08-20-2025   Niraj                    Modified Version
3.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
@isTest
public class GC_OCA_SHOPServicesUserHelperTest {
    @testSetup
    static void setupTestData() { 
    	user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = 'exisitingTestUser_27021996@cat.com';
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        test.startTest();
        system.runas(integrationUser){
        	GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
        }
        test.stopTest();
    }
    @isTest
    static void createSHOPUserTest_Existing() {
       
		user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = 'exisitingTestUser_27021996@cat.com';
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        test.startTest();
        system.runas(integrationUser){
            GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
        	GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            system.assert(userResponse != null);
            Contact c = [select id from Contact where id =: userResponse.contact.id];
            User u = [select id from User where id =: userResponse.user.id];
            Account a = [select id from Account where id =: userResponse.account.id];
            System.assert(c != null);
            System.assert(u != null);
            System.assert(a != null);
        }
        test.stopTest();
        
    }
	@isTest
    static void createSHOPUserTest_New() {
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        test.startTest();
        system.runas(integrationUser){
			GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            system.assert(userResponse != null);
            Contact c = [select id from Contact where id =: userResponse.contact.id];
            User u = [select id from User where id =: userResponse.user.id];
            Account a = [select id from Account where id =: userResponse.account.id];
            System.assert(c != null);
            System.assert(u != null);
            System.assert(a != null);
        }
        test.stopTest();
    }
    
}