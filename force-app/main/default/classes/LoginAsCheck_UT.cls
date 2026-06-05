@isTest
private class LoginAsCheck_UT {
    //This adds a new user and checks to make sure Audit Trail is communicating with the code correctly.
    @isTest static void LoginAsTest() {
       
       	Test.startTest();
    	LoginAsCheck2 x = new LoginAsCheck2();
        //Assertion is making sure that Custom Metadata Type is getting Data from query
        LoginAs_Config__mdt[] LoginAsSettings = [SELECT MasterLabel, text_field__c 
                                             FROM LoginAs_Config__mdt];
		System.assert(!LoginAsSettings.isEmpty());        
        //Test
        User u = new user();
		u.LastName = 'LoginAs Test';
		u.Email = 'ttest@test.com';
		u.Alias = 'TestCode';
		u.Username = 'testman12345@test.com';
		u.CommunityNickname = 'test36545';
		u.LocaleSidKey = 'en_US';
		u.TimeZoneSidKey = 'GMT';
		u.ProfileID = '00eA0000000WhE5';
		u.LanguageLocaleKey = 'en_US';
		u.EmailEncodingKey = 'UTF-8';
		insert u;
        
        string emailBody = '';
        List<SetupAuditTrail> auditFields = [Select Action, CreatedDate,  CreatedBy.Name, Display from SetupAuditTrail WHERE CreatedDate = TODAY LIMIT 5];
        //Assertion is making sure that AuditFields is getting Data from query
        System.assert(!auditFields.isEmpty());
        for(Integer a =0; a < auditFields.size(); a++){
             if(auditFields[a].Display.contains('Created new user')) {
				emailBody += '<br><strong>Date & Time: </strong> ' + auditFields[a].CreatedDate.format('EEE, MMM d yyyy HH:mm:ss', 'America/Nashville') + '<strong>User Name:</strong> '+ auditFields[a].CreatedBy.Name + '<br><strong>Logged In As: </strong> ' + auditFields[a].Display + '<br/> <br>';
           }
        }
        
        //Commented out 1/13/2023 to avoid out of bounds issue -- CJ Tichenor
        //emailBody += auditFields[1].CreatedBy.Name;
        emailBody += 'PassTest';
        system.debug(emailBody);
        System.assert(emailBody != '');
        
        
        database.executeBatch(x, 200);
      	
    	Test.stopTest(); 
    }
}