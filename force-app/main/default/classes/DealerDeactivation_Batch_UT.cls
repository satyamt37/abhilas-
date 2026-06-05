@istest
private class  DealerDeactivation_Batch_UT {
    //ss 11/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
    static testmethod void test1(){
        
        CP_testData.addPortalManagerOverageIDForTests();
        
        Account accDealer= new Account();
        accDealer.Name='CompTest';
        accDealer.CurrencyIsoCode='USD'; 
        accDealer.Contact_Email__c='test@abc.com';
        accDealer.phone='9999966666';
        insert accDealer; 
        
        Profile p = [SELECT Id FROM Profile WHERE Name='FPD-Dealer Partner']; 
        Contact cont= new Contact(AccountId = accDealer.id, lastname = 'lastname',Reason_for_No_Email__c ='Does not have email address',
                                  Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
                                  Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
                                  Contact_Source__c ='Online');
        insert cont;
        
        User u = new User(Alias = 'standt', contactId =cont.Id , Email='standarduser@testorg.com', 
                          EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
                          LocaleSidKey='en_US', ProfileId = p.Id, 
                          TimeZoneSidKey='America/Los_Angeles', UserName='TestTestUser555@TestClass.com', FederationIdentifier='abcd');
        insert u;
        // LastLoginDate = DateTime.newInstance(system.now().year(),system.now().month() -3,system.now().day())
        
        String query = 'Select id, isactive From User ' + 'Where LastLoginDate < datetime.now() - 90 and isactive = true and profile.name =FPD-Portal Partner , FPD-Dealer Partner and FederationIdentifier !=null';
        system.debug('Query :::' + query);
        System.runAs(u)
        {
            Test.startTest();
            DealerDeactivation_Batch c = new DealerDeactivation_Batch();
            ID batchprocessid = Database.executeBatch(c);
            Database.executeBatch(c);
            Test.stopTest();
        }
    }
}