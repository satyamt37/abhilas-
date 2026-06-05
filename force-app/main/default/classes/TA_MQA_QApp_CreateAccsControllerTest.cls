@IsTest
private class TA_MQA_QApp_CreateAccsControllerTest {
    
    @TestSetup
    static void setupTestData() {
        CP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();

        TA_CountryCode__c countryCode = new TA_CountryCode__c(
                Name = 'United States',
                Country_Code__c = 'US'
        );
        insert countryCode;
        
        Account dealerAccount = GC_TestUtil.createDealerAccount('XX Dealer Account');
        User u = GC_TestUtil.createDealerUser(dealerAccount);
        String permissionSetDeveloperName = 'Dealer_Financial_Quote_Standard_Portal_User_Permission';
        Id dealerPSId = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        assignPS(u.Id, dealerPSId);
        
    }
    
    @future
    private static void assignPS(Id dealerUserId, Id dealerPSId){
        PermissionSetAssignment dealerUserPermission = new PermissionSetAssignment(
        AssigneeId = dealerUserId,
        PermissionSetId = dealerPSId
        );
        insert dealerUserPermission;
    }

    @IsTest
    static void testController() {
        Account dealerAccount = [SELECT Id FROM Account WHERE dealer_code_del__c = 'XX Dealer Account' LIMIT 1];
        User u = [SELECT Id FROM User WHERE Email = 'testemail@cat.com' LIMIT 1];
        GC_TestUtil.shareAccountWithUser(dealerAccount.Id, u.Id);
        Test.startTest();
        System.runAs(u){
            TA_MQA_QApp_CreateAccsController.UserInfoWrapper wrap = TA_MQA_QApp_CreateAccsController.getUserInfo(dealerAccount.Id, dealerAccount.Id);
            System.assertEquals(true, wrap.isDealer);

            Id newAccId = TA_MQA_QApp_CreateAccsController.insertAccount(new Account(
                    Name = 'Unit Test Account',
                    Customer_Contact_Name__c = 'Test Tester',
                    Business_Type__c = 'Business',
                    Doing_Business_As_if_any__c = 'Unit Test Account',
                    BillingStreet = '123 Street',
                    BillingCity = 'City',
                    BillingState = 'CA',
                    BillingPostalCode = '55555',
                    BillingCountry = 'US',
                    Phone = '555-555-5555',
                    Customer_Contact_Phone__c = '555-555-5555',
                    Contact_Email__c = 'test@test.test'
            ));
            System.assertNotEquals(null, newAccId);
            System.assertEquals(1, TA_MQA_QApp_CreateAccsController.performAccountSearch('Test').size());
            System.assertEquals(1, TA_MQA_QApp_CreateAccsController.getAccounts('TestTA').size()+1);
        }
        Test.stopTest();
    }
}