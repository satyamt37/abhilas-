@IsTest
public class GC_Message_Center_Modal_ControllerTest {


    static testMethod void positiveTest(){
        Account testAccount = new Account(Name = 'test account');
        insert testAccount;
        
        case testCase = new case(accountId = testAccount.Id);
        insert testCase;

        Contact testContact1 = new Contact(LastName = 'Test1', AccountId = testAccount.Id);
        Contact testContact2 = new Contact(LastName = 'Test2', AccountId = testAccount.Id);
        insert new List<Contact>{testContact1, testContact2};
        Profile commUserProfile= [Select Id from profile where Name='FPD-Global Portal Manager Overage'];
        User communityUser = new User(firstname='TestUser',
                                      Lastname='Community',
                                      ContactId = testContact1.Id,
                                      email = 'tes12t@gmail.com', 
                                      Username = '234fsdf33@test.com.dev', 
                                      FederationIdentifier = 'fpdportaltest1',
                                      EmailEncodingKey = 'ISO-8859-1', 
                                      Alias = 'te123', 
                                      TimeZoneSidKey = 'America/Los_Angeles', 
                                      LocaleSidKey = 'en_US', 
                                      LanguageLocaleKey = 'en_US', 
                                      ProfileId = commUserProfile.Id);
        insert communityUser;
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        //content.LinkedEntityId=sub.id;
        content.origin = 'H';
        insert content;
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=testAccount.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
 
        insert contentlink;
        
        String tesStr = '{ "subject": "test", "messageBody": "test", "files": [ { "name": "test", "documentId": null, "contentVersionId": null, "contentBodyId": null, "mimeType": null } ], "notificationType": "Cat Credits","notificationsubtype":"Cat Credit Sent", "recipientIds": ["'+testContact1.Id+'"], "documentIds":["'+contentlink.contentdocumentid+'"],"receiveemail":{"'+testContact1.Id+'":"Yes"},"sourceDB":"TSYS_US", "accountId": "'+testAccount.Id+'","recepientEmail":{"'+testContact1.Id+'":"test@example.com"},"recepientName":{"'+testContact1.Id+'":"test name"} }';
        Test.startTest();
        GC_Message_Center_Modal_Controller.retrieveContacts(testAccount.Id);
        GC_Message_Center_Modal_Controller.retrieveCaseContacts(testCase.Id);
        System.runAs(communityUser) {
        GC_Message_Center_Modal_Controller.sendSecureMessage(tesStr);
        }
        Test.stopTest();
    }

    static testMethod void TestReply(){
        Account testAccount = new Account(Name = 'test account');
        insert testAccount;
        
        case testCase = new case(accountId = testAccount.Id);
        insert testCase;

        Contact testContact1 = new Contact(LastName = 'Test1', AccountId = testAccount.Id);
        Contact testContact2 = new Contact(LastName = 'Test2', AccountId = testAccount.Id);
        insert new List<Contact>{testContact1, testContact2};

        Profile commUserProfile= [Select Id from profile where Name='FPD-Global Portal Manager Overage'];
        User communityUser = new User(firstname='TestUser',
                                      Lastname='Community',
                                      ContactId = testContact1.Id,
                                      email = 'tes12t@gmail.com', 
                                      Username = '234fsdf33@test.com.dev', 
                                      FederationIdentifier = 'fpdportaltest1',
                                      EmailEncodingKey = 'ISO-8859-1', 
                                      Alias = 'te123', 
                                      TimeZoneSidKey = 'America/Los_Angeles', 
                                      LocaleSidKey = 'en_US', 
                                      LanguageLocaleKey = 'en_US', 
                                      ProfileId = commUserProfile.Id);
        insert communityUser;
        
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        //content.LinkedEntityId=sub.id;
        content.origin = 'H';
        insert content;
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=testAccount.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
 
        insert contentlink;
        
        String tesStr = '{ "subject": "test", "messageBody": "test", "files": [ ], "notificationType": "Cat Credits","notificationsubtype":"Cat Credit Sent", "recipientIds": ["'+testContact1.Id+'"], "documentIds":[],"receiveemail":{"'+testContact1.Id+'":"Yes"},"sourceDB":"TSYS_US", "accountId": "'+testAccount.Id+'","recepientEmail":{"'+testContact1.Id+'":"test@example.com"},"recepientName":{"'+testContact1.Id+'":"test name"} }';
        Test.startTest();
        GC_Message_Center_Modal_Controller.retrieveContacts(testAccount.Id);
        GC_Message_Center_Modal_Controller.retrieveCaseContacts(testCase.Id);
        System.runAs(communityUser) {
        GC_Message_Center_Modal_Controller.sendSecureMessage(tesStr);
        }
        list<MCF_Secure_Message_Center__c> smcList = [select id from MCF_Secure_Message_Center__c limit 1];
        if (smcList.size() > 0){
            list<MCF_Secure_Message_Center__c> smcResult = GC_Message_Center_Modal_Controller.retrieveSMC(smcList[0].Id);
            system.assertNotEquals(0, smcResult.size());
            String tesStr2 = '{ "subject": "test", "messageBody": "test", "parentId": "'+ smcResult[0].Id +'", "files": [  ], "notificationType": "Cat Credits","notificationsubtype":"Cat Credit Sent", "recipientIds": ["'+testContact1.Id+'"], "documentIds":[],"receiveemail":{"'+testContact1.Id+'":"Yes"},"sourceDB":"TSYS_US", "accountId": "'+testAccount.Id+'","recepientEmail":{"'+testContact1.Id+'":"test@example.com"},"recepientName":{"'+testContact1.Id+'":"test name"} }';
            GC_Message_Center_Modal_Controller.sendSecureMessage(tesStr2);
            List<string> allowedFormatList = GC_Message_Center_Modal_Controller.retrieveAllowedFormat();
            system.assertNotEquals(0, allowedFormatList.size());
        } 
        Test.stopTest();
    }
}