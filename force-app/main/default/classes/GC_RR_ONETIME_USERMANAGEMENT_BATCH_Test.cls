@isTest 
public with sharing class GC_RR_ONETIME_USERMANAGEMENT_BATCH_Test {
    // Test data setup method
    static testMethod void testExecute() {
        GP_Properties__c dt = new GP_Properties__c(name = 'RR_UserManagementClientSecret_nonProd', Long_Value__c = 'testValue');
        insert dt;
         GP_Properties__c dtProd = new GP_Properties__c(name = 'RR_Helios_Customer_Master_ClientSecret', Long_Value__c = 'testValue');
        insert dtProd;
        
        List<User> userList = new List<User>();
        //for(Integer i = 0; i < 1; i++) {
            User user = new User(
            Username = 't'+ Math.random()+'@e.com',
            Email = 't'+ Math.random()+'@e.com',
            FederationIdentifier = 'test1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fp'+Math.random(),
            ProfileID = GP_TestData.chatterProfId,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Cat_Affiliation_Org_Code__c = 'testOrgCode1',
            RR_Owning_Dealer_Code__c = 't1',
            RR_UserManagement_Batch_Status__c = 'false',
            RR_UserManagement_Batch__c = true
            );
            userList.add(user);
        //}
       insert userList;

         // execute the batch
        Test.startTest();
        GC_RR_ONETIME_USERMANAGEMENT_BATCH batch = new GC_RR_ONETIME_USERMANAGEMENT_BATCH('TestBatch');
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify the results
        List<User> updatedUserList = [SELECT Id, RR_UserManagement_Batch_Status__c, RR_UserManagement_Batch__c FROM User WHERE Id IN :userList];
        /*for (User updateUser : updatedUserList) {
            System.assertEquals(false, updateUser.RR_UserManagement_Batch__c);
            System.assertNotEquals(null, updateUser.RR_UserManagement_Batch_Status__c);
            System.assertEquals('true', updateUser.RR_UserManagement_Batch_Status__c);

        }*/
    }
    
   
     @isTest 
    static void testMethodWithFailedAPIRequest() {
        // Create test data
         User u = new User();
        u.FirstName = 'Test';
        u.LastName = 'User';
        u.Email = 'testweuser@example.com';
        u.Username = 'testu213wxdser@example.com';
        u.Alias = 'tuser';
        u.CommunityNickname = 'testuser';
        u.TimeZoneSidKey = 'America/Los_Angeles';
        u.LocaleSidKey = 'en_US';
        u.LanguageLocaleKey = 'en_US';
        u.EmailEncodingKey = 'UTF-8';
        u.RR_UserManagement_Batch_Status__c = 'false';
        u.ProfileId = UserInfo.getProfileId();
        u.FederationIdentifier = 'fpdportaltest1';
        insert u;

        // Call batch with mock API response indicating failure
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
        //Database.executeBatch(new GC_RR_ONETIME_USERMANAGEMENT_BATCH('TestBatch'), 1);
         Database.executeBatch(new GC_RR_ONETIME_USERMANAGEMENT_BATCH('TestBatch'));
        Test.stopTest();

        // Verify results
        User updatedUser = [SELECT Id, RR_UserManagement_Batch_Status__c, RR_UserManagement_Batch__c FROM User WHERE Id = :u.Id];
        System.assertEquals(false, updatedUser.RR_UserManagement_Batch__c);
        System.assertEquals('false', updatedUser.RR_UserManagement_Batch_Status__c);
    }
    
     static testMethod void testExecutefail() {
        List<User> userList = new List<User>();
        for(Integer i = 0; i < 1; i++) {
            User user = new User(
            Username = 't'+ Math.random()+'@e.com',
            Email = 't'+ Math.random()+'@e.com',
            FederationIdentifier = 'test2'+i,
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fp'+Math.random(),
            ProfileID = GP_TestData.chatterProfId,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Cat_Affiliation_Org_Code__c = 'testOrgCode'+i,
            RR_Owning_Dealer_Code__c = 't'+i,
            RR_UserManagement_Batch_Status__c = 'false',
            RR_UserManagement_Batch__c = true
            );
            userList.add(user);
        }
       insert userList;

         
      Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockfailureTest());

         // execute the batch
        Test.startTest();
        GC_RR_ONETIME_USERMANAGEMENT_BATCH batch = new GC_RR_ONETIME_USERMANAGEMENT_BATCH('TestBatch');
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify the results
        List<User> updatedUsers = [SELECT Id, RR_UserManagement_Batch_Status__c FROM User WHERE Id IN :userList];
                 System.assertEquals(userList.size(), updatedUsers.size());

        
    }
        public static testMethod void testscheduleAccruals() {
		Test.StartTest();
		GC_RR_GlobalDirectory_Update_Scheduler testsche = new GC_RR_GlobalDirectory_Update_Scheduler();
		String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, testsche );
		Test.stopTest();
	}
     @isTest
    static void testExecuteWithSuccessAPI() {
        GP_Properties__c dt = new GP_Properties__c(name = 'RR_UserManagementClientSecret_nonProd', Long_Value__c = 'test');
        insert dt;
        GP_Properties__c dtProd = new GP_Properties__c(name = 'RR_Helios_Customer_Master_ClientSecret', Long_Value__c = 'testValue');
        insert dtProd;
        User u = new User(
            Username = 'success' + DateTime.now().getTime() + '@test.com',
            Email = 'success@test.com',
            Alias = 'tuser',
            LastName = 'Success',
            FederationIdentifier = 'QPS-0000FD64',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            EmailEncodingKey = 'UTF-8',
            ProfileId = UserInfo.getProfileId(),
            Cat_Affiliation_Org_Code__c = '2974356071',
            RR_Owning_Dealer_Code__c = 'TD00',
            RR_UserManagement_Batch__c = true
        );
        insert u;

        
        Test.setMock(HttpCalloutMock.class, new GC_RR_UserManagement_SuccessMock());
        Test.setMock(HttpCalloutMock.class, new GC_RR_HeliosTokenMock());

        Test.startTest();
        Database.executeBatch(new GC_RR_ONETIME_USERMANAGEMENT_BATCH('Test'));
        Test.stopTest();

        User updatedUser = [SELECT RR_UserManagement_Batch_Status__c FROM User WHERE Id = :u.Id];
    }
}