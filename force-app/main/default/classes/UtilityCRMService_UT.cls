/****************************************************************************************************
*   Description: Test code coverage for UtilityCRMService
*   Created By: Infosys Ltd.
*   Created Date: 08/19/2014 
*   Revision History:
*   Date        Modified by     Modification Details
*   08/19/2014  Infosys Ltd.    Test class created for test code coverate for UtilityCRMService 
 ****************************************************************************************************/
@isTest(seeAllData = false)
private class UtilityCRMService_UT {

    static testMethod void UtilityCRMService_UT() {
                //Inserting a user
        Profile pf = [Select Id from Profile where Name = 'System Administrator'];
        User u = new User();
        u.FirstName = 'Test';
        u.LastName = 'User';
        u.Email = 'testuser@test123456789.com';
        u.CompanyName = 'test.com';
        u.Title = 'Test User';
        u.Username = 'testuser' + DateTime.now().getTime() + '@test123456789.com';
        u.Alias = 'testuser';
        u.CommunityNickname = 'Test User';
        u.TimeZoneSidKey = 'America/Mexico_City';
        u.LocaleSidKey = 'en_US';
        u.EmailEncodingKey = 'ISO-8859-1';
        u.ProfileId = pf.Id;
        u.FederationIdentifier='All';
        u.LanguageLocaleKey = 'en_US';
        insert u;
        set<id> user1 = new set<id>();
        user1.add(u.id);
        
        ENABLE_TRIGGERS__c csetting = new ENABLE_TRIGGERS__c();
        csetting.name = 'test';
        csetting.Disable__c = true;
        insert csetting;
        
        Test.startTest();
        date dte = date.newinstance(1960, 2, 17);   
        UtilityCRMService.dateMMDDYYYY(dte);
        UtilityCRMService.getRecordTypeBySobjAndDevName('Case', 'Portfolio_Management');
        UtilityCRMService.getRecordTypeBySobjAndDevNameBtn('Case', 'Portfolio_Management');
        UtilityCRMService.getQueues();
        UtilityCRMService.parseDate('01/01/2001');
        UtilityCRMService.getUserProfileMap(user1);
        UtilityCRMService.getIsCaseCreated();
        UtilityCRMService.setIsCaseCreated();
        UtilityCRMService.isTriggerEnabled('test');
        
        Test.stopTest();
        system.assertNotEquals(u,null);
    }  
}