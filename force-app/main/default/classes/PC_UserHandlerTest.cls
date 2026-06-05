/**
 *@author   fusteeb, cat finacial
 *@date     8th Oct. 2019
 *@description      
 *@changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 10/8/19      fusteeb             Initial
 */

@isTest
private class PC_UserHandlerTest {
    
    @testSetup
    private static void setup(){
        List<Account> acctList = new List<Account>{};
        List<Contact> ctList = new List<Contact>{};
        Map<String, Contact> ctMap = new Map<String, Contact>{};
        List<User> usrList = new List<User>{};
        Account acct;
        Contact ct;
        User usr;       
        
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
        
        acct = new Account(
            Name = 'pcTestAccount0',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'FCC',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Dealer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount2',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US_CFSC_OU',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        acct = new Account(
            Name = 'pcTestAccount3',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US'
        );
        acctList.add(acct);
        insert acctList;
        
        ct = new Contact(
            AccountId = acctList[0].id,
            FirstName = 'Customer',
            LastName = acctList[0].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
            CRMi_Contact_Id__c = 'fake000' + 1,
            PC_Text_Alert_1__c = TRUE,  // test an already subscribed customer
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = FALSE
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[1].id,
            FirstName = 'Dealer',
            LastName = acctList[1].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Dealer',     // test a dealer
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
            CRMi_Contact_Id__c = 'fake000' + 1,
            //PC_Text_Alert_1__c = FALSE,
            PC_Email_Alert_10__c = FALSE,   // test a dealer
            dealer_unsubscribe__c = TRUE    // test an unsubscribed dealer
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[2].id,
            FirstName = 'Customer',
            LastName = acctList[2].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = null,
            CRMi_Contact_Id__c = 'fake000' + 1,
            PC_Text_Alert_1__c = FALSE, 
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = TRUE       // test an unsubscribed customer
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[3].id,
            FirstName = 'Customer',
            LastName = acctList[3].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551234',
            CRMi_Contact_Id__c = null,  // test a null crmi id / subscriber id
            PC_Text_Alert_1__c = FALSE,
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = TRUE       // test an unsubscribed customer
        );
        ctList.add(ct);
        ct = new Contact(
            AccountId = acctList[3].id,
            FirstName = 'Customer',
            LastName = acctList[3].Name,
            Email = 'a' + Math.random() + '@example.com',
            Contact_Type__c = 'CVA Contact',
            Country_of_Residence__c = 'Singapore',
            Contact_Source__c = 'Online',
            MobilePhone = '8005551236',
            CRMi_Contact_Id__c = null,  // test a null crmi id / subscriber id
            PC_Text_Alert_1__c = FALSE,
            PC_Email_Alert_2__c = FALSE,
            unsubscribe__c = TRUE       // test an unsubscribed customer
        );
        ctList.add(ct);
        insert ctList;
        
        for(Contact cti : [SELECT Id, FirstName, LastName, MobilePhone, Email FROM Contact WHERE LastName like 'pcTestAccount%']){
            ctMap.put(cti.LastName, cti);
        }        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        usr = new User(
            ContactId = ctMap.get('pcTestAccount0').Id,
            MobilePhone = ctMap.get('pcTestAccount0').MobilePhone,
            Username = ctMap.get('pcTestAccount0').Email,
            Email = ctMap.get('pcTestAccount0').Email,
            FederationIdentifier = ctMap.get('pcTestAccount0').Email,
            FirstName = ctMap.get('pcTestAccount0').FirstName,
            LastName = ctMap.get('pcTestAccount0').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount0').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount1').Id,
            MobilePhone = ctMap.get('pcTestAccount1').MobilePhone,
            Username = ctMap.get('pcTestAccount1').Email,
            Email = ctMap.get('pcTestAccount1').Email,
            FederationIdentifier = ctMap.get('pcTestAccount1').Email,
            FirstName = ctMap.get('pcTestAccount1').FirstName,
            LastName = ctMap.get('pcTestAccount1').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount1').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount2').Id,
            MobilePhone = ctMap.get('pcTestAccount2').MobilePhone,
            Username = ctMap.get('pcTestAccount2').Email,
            Email = ctMap.get('pcTestAccount2').Email,
            FederationIdentifier = ctMap.get('pcTestAccount2').Email,
            FirstName = ctMap.get('pcTestAccount2').FirstName,
            LastName = ctMap.get('pcTestAccount2').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount2').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        usr = new User(
            ContactId = ctMap.get('pcTestAccount3').Id,
            MobilePhone = ctMap.get('pcTestAccount3').MobilePhone,
            Username = ctMap.get('pcTestAccount3').Email,
            Email = ctMap.get('pcTestAccount3').Email,
            FederationIdentifier = ctMap.get('pcTestAccount3').Email,
            FirstName = ctMap.get('pcTestAccount3').FirstName,
            LastName = ctMap.get('pcTestAccount3').LastName,
            Alias = 'Bob',
            CommunityNickname = ctMap.get('pcTestAccount3').Email,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US'
        );
        usrList.add(usr);
        insert usrList;
    }

    
    /*
     * 1. Push the fields we update on User to Contact (and only the fields we update).
     * 2. a null contact ID shouldn't break the trigger
     * 3. the unsubscribe checkboxes should be unchecked if we assign(/select true) for an alert.
     */
    @isTest
    private static void pushUserValuesToContact_shouldUpdateCt(){
        List<Id> ctIds = new List<Id>();
        Map<Id, User> userOldMap = new Map<Id, User>{};
        Map<Id, User> userNewMap = new Map<Id, User>{};
        Map<Id, Contact> ctsBeforeUpdate = new Map<Id, Contact>{};
        Map<Id, Contact> ctsAfterUpdate = new Map<Id, Contact>{};
        
        // query the users we created
        for(User usr : [SELECT Id, IsActive, Username, Email, MobilePhone, Mobile_Country_Code__c, contactId, FirstName, LastName, AlertsEmail1__c, AlertsText1__c,
                        AlertsEmail2__c, AlertsText2__c, AlertsEmail3__c, AlertsText3__c, AlertsEmail4__c, AlertsText4__c,
                        AlertsEmail5__c, AlertsText5__c, AlertsEmail6__c, AlertsText6__c, AlertsEmail7__c, AlertsText7__c,
                        AlertsEmail8__c, AlertsText8__c, AlertsEmail9__c, AlertsText9__c, AlertsEmail10__c, AlertsText10__c, AlertsEmail11__c, AlertsText11__c, AlertsEmail12__c, AlertsText12__c,AlertsEmail13__c
                        FROM User WHERE lastName like 'pcTestAccount%']){
            ctIds.add(usr.contactId);
            userOldMap.put(usr.Id, usr);
            if(usr.FirstName == 'Customer'){
                // try a customer one, observe customer unsubscribe
                usr.AlertsEmail2__c = TRUE;
                userNewMap.put(usr.Id, usr);                
            } else if(usr.FirstName == 'Dealer'){
                // try a dealer one, observe dealer unsubscribe
                usr.AlertsEmail10__c = TRUE;
                userNewMap.put(usr.Id, usr);
            } 
        }

        // set the mock callout. We avoid really calling out
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        PC_UserHandlerMock mock = new PC_UserHandlerMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
      
        // get the before state
        for(Contact ct1 : [SELECT id, PC_Email_Alert_2__c, PC_Email_Alert_3__c, PC_Email_Alert_10__c, unsubscribe__c, Dealer_Unsubscribe__c, Contact_Type__c 
                           FROM Contact WHERE Id IN :ctIds]){
            ctsBeforeUpdate.put(ct1.Id, ct1);
        }
        
        // do the actual test
        Test.startTest();
        PC_UserHandler.pushUserValuesToContact(userNewMap, userOldMap);
        
        // get the after state
        for(Contact ct2 : [SELECT id, PC_Email_Alert_2__c, PC_Email_Alert_3__c, PC_Email_Alert_10__c, unsubscribe__c, Dealer_Unsubscribe__c, Contact_Type__c 
                           FROM Contact WHERE Id IN :ctIds]){
            ctsAfterUpdate.put(ct2.Id, ct2);
        }
        
        Test.stopTest();
                
        // assert the results
        for(Id id3 : ctsAfterUpdate.keySet()){
            if(ctsBeforeUpdate.get(id3).Contact_Type__c == 'Customer'){
                System.assertNotEquals(ctsBeforeUpdate.get(id3).PC_Email_Alert_2__c, ctsAfterUpdate.get(id3).PC_Email_Alert_2__c, 
                                       'The customer contact field should have been updated during the operation (shouldnt be equal now).'); 
                System.assertEquals(ctsBeforeUpdate.get(id3).PC_Email_Alert_3__c, ctsAfterUpdate.get(id3).PC_Email_Alert_3__c, 
                                       'The other fields should not have been updated (should still be equal).'); 
                if(ctsBeforeUpdate.get(id3).unsubscribe__c){
                    System.assertNotEquals(ctsBeforeUpdate.get(id3).unsubscribe__c, ctsAfterUpdate.get(id3).unsubscribe__c,
                                       'The customer unsubscribe box should have been unchecked (shouldnt be equal now).');
                }
            } else if(ctsBeforeUpdate.get(id3).Contact_Type__c == 'Dealer'){
                System.assertNotEquals(ctsBeforeUpdate.get(id3).PC_Email_Alert_10__c, ctsAfterUpdate.get(id3).PC_Email_Alert_10__c, 
                                       'The dealer contact field should have been updated during the operation (shouldnt be equal now).');
                if(ctsBeforeUpdate.get(id3).dealer_unsubscribe__c){
                    System.assertNotEquals(ctsBeforeUpdate.get(id3).Dealer_Unsubscribe__c, ctsAfterUpdate.get(id3).Dealer_Unsubscribe__c,
                                       'The dealer unsubscribe box should have been unchecked (shouldnt be equal now).');
                }
            }
        }
    }
    
    
    @isTest
    private static void callOptInAPI_shouldFakeCallout(){
        // set the mock callout. We avoid really calling out
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('optInQMO', TRUE);
        PC_UserHandlerMock mock = new PC_UserHandlerMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);    
        
        Test.startTest();
        for(Contact cti : [SELECT id, CRMi_Contact_Id__c, MobilePhone FROM Contact WHERE lastName like 'pcTestAccount%']){
            PC_UserHandler.callOptInAPI(cti.Id, cti.MobilePhone);            
            /*
            // future method doesn't run until test.stopTest()
            // Cannot compare Limits.getCallouts() because this is Future method https://salesforce.stackexchange.com/a/279145/61994
            if(cti.CRMi_Contact_Id__c != null && cti.MobilePhone != null){
                System.assertEquals(2, mock.callCount, 
                                       'Should have 2. A call for auth and another for SMS. CT: ' + cti.Id);
            }*/
        }
        Test.stopTest();
    }    

    @isTest
    private static void testUnsubscribe(){
        Contact testCont = [SELECT Id, Unsubscribe__c, Dealer_Unsubscribe__c FROM Contact WHERE Unsubscribe__c = TRUE LIMIT 1];
        Contact dealerCont = [SELECT Id, Unsubscribe__c, Dealer_Unsubscribe__c FROM Contact WHERE Dealer_Unsubscribe__c = TRUE LIMIT 1];
        Test.startTest();
        PC_UserHandler.unsubscribeAll(testCont);
        PC_UserHandler.unsubscribeAll(dealerCont);
        Test.stopTest();
        Contact fetchedCont = [SELECT Id, Unsubscribe__c, PC_Text_Alert_1__c FROM Contact WHERE Id = :testCont.Id];
        Contact fetchedDealer = [SELECT Id, Unsubscribe__c, PC_Text_Alert_8__c FROM Contact WHERE Id = :dealerCont.Id];
        System.assertEquals(false, fetchedCont.PC_Text_Alert_1__c);
        System.assertEquals(false, fetchedDealer.PC_Text_Alert_8__c);
    }
}