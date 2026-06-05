@IsTest
public class GC_CA_MessageCenterHomeControllertTest {
        
        static testMethod void positiveTest(){
    
      /*  UserRole obj=new UserRole(Name= 'ABC'); 
        insert obj; 
        
        Profile adminProfile= [Select Id from profile where Name='System Administrator']; 
        
        Profile commUserProfile= [Select Id from profile where Name='FPD-Global Portal Manager Overage'];
        
        User uu=new User(firstname = 'ABC', 
                         lastName = 'XYZ', 
                         email = 'test@gmail.com', 
                         Username = 'tes24533555t@test.com.dev', 
                         EmailEncodingKey = 'ISO-8859-1', 
                         Alias = 'test', 
                         TimeZoneSidKey = 'America/Los_Angeles', 
                         LocaleSidKey = 'en_US', 
                         LanguageLocaleKey = 'en_US', 
                         ProfileId = adminProfile.Id, 
                         UserRoleId = obj.Id); 
        
        insert uu;
        Contact testCon;
        list<MCF_Secure_Message_Center__c> msmclst = new list<MCF_Secure_Message_Center__c>();
        System.runAs(uu){
            Account testAccount = new Account(Name = 'test account', SOURCE__c = 'TSYS_US');
            insert testAccount;
            
            testCon = new Contact(accountId = testAccount.Id, LastName = 'tony stark');
            insert testCon;
            
            for(Integer i = 0; i<5 ; i++){
                MCF_Secure_Message_Center__c msmc = new MCF_Secure_Message_Center__c( Account__c = testAccount.id,
                                                                                     Contact__c= testCon.id ,
                                                                                     Read__c = false,
                                                                                     Source_Database__c = testAccount.SOURCE__c,
                                                                                     Email_Address__c = 'test@gmail.com',
                                                                                     Date_and_Time_Sent_to_Inbox__c = DateTime.now(),
                                                                                //     Message_Body__c='This is a sample message body',
                                                                                     Message_Subject__c = 'test subject',
                                                                                     Mobile_Number__c='999-888-0000'
                                                                                    );
                msmclst.add(msmc);
            }     
            insert msmclst;
        }  
        User communityUser = new User(firstname='TestUser',
                                      Lastname='Community',
                                      ContactId = testCon.Id,
                                      email = 'tes12t@gmail.com', 
                                      Username = '234fsdf33@test.com.dev', 
                                      EmailEncodingKey = 'ISO-8859-1', 
                                      Alias = 'te123', 
                                      TimeZoneSidKey = 'America/Los_Angeles', 
                                      LocaleSidKey = 'en_US', 
                                      LanguageLocaleKey = 'en_US', 
                                      ProfileId = commUserProfile.Id);
        insert communityUser;
        System.runAs(communityUser){
            GC_TestUtil.createTestDataCountry();   
            GC_CA_MessageCenterHomeController.setReadState(msmclst[0].Id);
            GC_CA_MessageCenterHomeController.retriveCurrentUserSecureMessages();
        } */
    }
     
    
    static testMethod void TestContentDocumentLink(){
        
        /*Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact testContact = GC_TestUtil.createContact(testAccount); 
        //For exsisting/New MCF_Secure_Message_Center__c record without file.
        MCF_Secure_Message_Center__c testMessage = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        //For newly created MCF_Secure_Message_Center__c record with file(with no contentDistribution record).
        MCF_Secure_Message_Center__c testMessage1 = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        //For exsisting MCF_Secure_Message_Center__c record with file.
        MCF_Secure_Message_Center__c testMessage2 = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        
        Id LatestPublishedVersionId = GC_TestUtil.testcreateContentDocumentLink(testMessage1.Id,'Test Content Version');
        Id LatestPublishedVersionId1 = GC_TestUtil.testcreateContentDocumentLink(testMessage2.Id,'Test Content Version1');
        
        system.debug('testMessage'+testMessage.Id);
        system.debug('LatestPublishedVersionId1'+LatestPublishedVersionId1);
        system.debug('LatestPublishedVersionId'+LatestPublishedVersionId);
        
         ContentDistribution testContentDistribution = new ContentDistribution(
            Name='Test Distribution',
            ContentVersionId=LatestPublishedVersionId1,
            PreferencesAllowViewInBrowser=true,
            PreferencesLinkLatestVersion=true,
            PreferencesNotifyOnVisit=true,
            PreferencesAllowOriginalDownload=true
        );
        insert testContentDistribution;
       

        
        test.startTest();
             string result  =  GC_CA_MessageCenterHomeController.getContentDocumentLink(testMessage.Id);
             string result1 =  GC_CA_MessageCenterHomeController.getContentDocumentLink(testMessage1.Id);
             string result2 =  GC_CA_MessageCenterHomeController.getContentDocumentLink(testMessage2.Id);
           
        test.stopTest();*/
    }

    
}