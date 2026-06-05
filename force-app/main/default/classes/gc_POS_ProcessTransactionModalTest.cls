@isTest
public with sharing class gc_POS_ProcessTransactionModalTest {
    @isTest
    static  void testProcessModal() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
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
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        List<POS_Transaction_Details__c> testPosTransactionDetails = new List<POS_Transaction_Details__c>();
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Captured',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC123' ));
        insert testPosTransactionDetails;
        POS_Transaction_Details__c posTRXRecord =[Select id from POS_Transaction_Details__c];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:testPosTransactionDetails)
        {
            lstposId.add(pos.Id);
        }
        
        Test.startTest();
        gc_POS_ProcessTransactionModalController.getTransactionStatus(lstposId);
        System.assert(posTRXRecord!= Null);
        Test.stopTest();
    }
    
    @isTest
    public static void sendEmailTest(){
        Document doc = new Document();
        doc.Name = 'POSTransactionReceipt.pdf';
        doc.DeveloperName = 'CACEAHBHA4b6a0b6182a94e8eaea435a97dd91010';
        doc.FolderId = '0054v00000EiejZAAR';
        doc.Type = 'pdf';
        doc.ContentType = 'application/pdf';
        insert doc;
        
        List<String> toAddreses = new List<String>();
        toAddreses.add('niraj.baghele@cat.com');
        list<POS_Transaction_Details__c> posTRXRecord = [SELECT Id FROM POS_Transaction_Details__c WHERE Source_Database__c = 'TSYS_MX'  WITH USER_MODE LIMIT 1];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:posTRXRecord)
        {
            lstposId.add(pos.Id);
        }
        
        Document docRec = [SELECT Id, Name FROM Document WHERE Id =: doc.Id WITH USER_MODE];
        List<ID> docid = new list<ID>();
        if(docRec != null){
            docid.add(doc.Id);
        }
        String documentId = string.join(docid,',');
        
        Test.startTest();
        String status = gc_POS_ProcessTransactionModalController.toSendEmail(documentId,toAddreses);
        if(status == 'success'){
            System.assertEquals(1, Limits.getEmailInvocations(), 'success');
        }
        if(status == 'failed'){
            System.assertEquals(0, Limits.getEmailInvocations(), 'failed');
        }
        Test.stopTest();
    }
    
    @isTest
    public static void testGetSandboxDetails(){      
        Organization orginfo = [SELECT ID, Name, OrganizationType, isSandbox, InstanceName FROM Organization];
        Test.startTest();
        Boolean isSandbox = gc_POS_ProcessTransactionModalController.getSandboxDetails();      
        Test.stopTest();	
    }
    
    @isTest
    static  void testgetTransactionLetter() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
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
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        List<POS_Transaction_Details__c> testPosTransactionDetails = new List<POS_Transaction_Details__c>();
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Captured',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC123' ));
        insert testPosTransactionDetails;
        POS_Transaction_Details__c posTRXRecord =[Select id from POS_Transaction_Details__c];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:testPosTransactionDetails)
        {
            lstposId.add(pos.Id);
        }
        
        Test.startTest();
        gc_POS_ProcessTransactionModalController.getTransactionLetter(lstposId);
        System.assert(posTRXRecord!= Null);
        Test.stopTest();
    }
    @isTest
    static  void testProcessModalDeclineStatus() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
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
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        List<POS_Transaction_Details__c> testPosTransactionDetails = new List<POS_Transaction_Details__c>();
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Initializing',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC123' ,
                                                                     Transaction_Status__c ='Declined'));
        insert testPosTransactionDetails;
        POS_Transaction_Details__c posTRXRecord =[Select id from POS_Transaction_Details__c];
        List<string> lstposId =  new list<string>();
        for(POS_Transaction_Details__c pos:testPosTransactionDetails)
        {
            lstposId.add(pos.Id);
        }
        
        Test.startTest();
        gc_POS_ProcessTransactionModalController.getTransactionStatus(lstposId);
        System.assert(posTRXRecord!= Null);
        Test.stopTest();
    }
     @isTest
    static  void testgetTransactionLetterException() {
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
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
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        
        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;
        
        List<POS_Transaction_Details__c> testPosTransactionDetails = new List<POS_Transaction_Details__c>();
        testPosTransactionDetails.add(New POS_Transaction_Details__c(POS_Transaction_Number__c = posTransactions.Id,
                                                                     Transaction_Type__c = 'Sale',
                                                                     Batch_Status__c = 'Captured',
                                                                     Tender_Amount__c = 8130.60,
                                                                     Dealer_Code__c = 'DC123' ));
        insert testPosTransactionDetails;
        POS_Transaction_Details__c posTRXRecord =[Select id from POS_Transaction_Details__c];
        List<string> lstposId =  new list<string>{null};
       /** for(POS_Transaction_Details__c pos:testPosTransactionDetails)
        {
            lstposId.add(pos.Id);
        }*/
        
        Test.startTest();
        gc_POS_ProcessTransactionModalController.getTransactionLetter(lstposId);
        System.assert(posTRXRecord!= Null);
        Test.stopTest();
    }
    
    
}