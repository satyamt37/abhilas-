/*<!--
- @author  CAT FI Perficient
- @date    14 SEP 2021
- @group 
-
- @description
- This Test Class is used for GC_UserProfileViewIndicatorController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 14 SEP 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@isTest
public class GC_UserProfileViewIndicatorTest {
    @TestSetup
    static void setupTestData() {
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'US (+1)',
            MobilePhone = '9545772544'
        );
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'
            
        );
        insert user;
        
        TA_Country__c country = GC_TestUtil.createTestDataCountry();
    }

    static testMethod void getUserInfoCase() {
        Test.startTest();
        GC_UserProfileViewIndicatorController.UserDetailWrapper userDetails;
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        System.runAs(userList[0]){
           userDetails = GC_UserProfileViewIndicatorController.getUserInfo();
        }
        System.assert(userDetails.user != null);
        Test.stopTest();
    }

    static testMethod void testGetMFASettingsLink() {
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        String mfaSettingsLink;
        Test.startTest();
            System.runAs(userList[0]){
                mfaSettingsLink = GC_UserProfileViewIndicatorController.getMFASettingsLink();
            }
        Test.stopTest();
        Assert.isNotNull(mfaSettingsLink, 'MFA settings link does not exist');
    }
}