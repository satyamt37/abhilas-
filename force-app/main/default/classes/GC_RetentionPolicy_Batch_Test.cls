@isTest
public class GC_RetentionPolicy_Batch_Test {
	@TestSetup
    static void setupTestData(){
        TA_Country__c unitedStatesSettings = new TA_Country__c(
            Name = 'US',
        	Country_Code__c ='US',
        	GP_Currency_Code__c ='USD',
            GC_Internal_User_Message_Retention_Years__c = 2
        );
        insert unitedStatesSettings;
        
        Account usAcc = new Account(
            Name = 'Test Portal Account',
            //recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'TSYS_US',
            Account_Country__c = 'US'
        );
        insert usAcc;
        
        Contact contact = new Contact(
            AccountId = usAcc.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
            Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',
            Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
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
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US'
        );
        insert user; 
        
        MCF_Secure_Message_Center__c smc = new MCF_Secure_Message_Center__c();
        smc.Account__c = usAcc.id;
        smc.Message_Body__c = 'Message body';
        smc.Message_Subject__c = 'Message subject';
        smc.Contact__c = contact.id;
        smc.Date_and_Time_Sent_to_Inbox__c = DateTime.newInstance(2020, 11, 18, 3, 3, 3);
        smc.Receive_Email_Preferences__c = 'Yes';
        smc.Source_Database__c = 'TSYS_US';
        smc.Secure_Message_Alert__c = 'None';
        insert smc;
        
        ContentVersion content=new ContentVersion(); 
        content.Title = 'Header_Picture1'; 
        content.PathOnClient = '/' + content.Title + '.jpg'; 
        Blob bodyBlob = Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData = bodyBlob; 
        //content.LinkedEntityId=sub.id;
        content.origin = 'H';
        insert content;
        
        ContentDocumentLink contentlink = new ContentDocumentLink();
        contentlink.LinkedEntityId = smc.Id;
        contentlink.contentdocumentid = [select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
    }
    
    static testmethod void testBatch(){
        Test.startTest();
        GC_RetentionPolicy_Batch_Schedule b = new GC_RetentionPolicy_Batch_Schedule();
        String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, b );
        Test.stopTest();
    }
}