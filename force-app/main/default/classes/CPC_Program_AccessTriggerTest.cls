@isTest
public with sharing class CPC_Program_AccessTriggerTest {
    //User Creation version
    /*
    @TestSetup
    static void userCreation(){
        String profileName = 'FPD-Vendor Partner';
        String permissionSetDeveloperName = 'Cat_PrePaid_Credit_Master';
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name =: profileName LIMIT 1].Id;
        Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;

        Account primaryProgramToInsert = new Account(
            Name = 'Portal User Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );

        insert primaryProgramToInsert;

        Contact portalUserContact = new Contact(
            FirstName = 'First',
            LastName = 'Last',
            Email = 'emailtest@test.com',
            AccountId = primaryProgramToInsert.Id
        );
        insert portalUserContact;

        user vendorUser = new user(
            Username = 'emailtest@test.com.catfinancial',
            FirstName = 'First',
            LastName = 'Last',
            Alias = 'Alias',
            Email = 'emailtest@test.com',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = vendorUserProfileId,
            LanguageLocaleKey = 'en_US',
            contactId = portalUserContact.Id
        );

        insert vendorUser;
        User testUserQuery = [Select Id from User where Id = :vendorUser.Id Limit 1][0];
        System.debug(testUserQuery.Id + 'Test User query ID');
        createRelationship(vendorUser.Id, prepaidCreditMaster);

        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );

        insert programToInsert;
    }

    @future
    private static void createRelationship(Id vendorUserId, Id prepaidCreditMaster){
        PermissionSetAssignment vendorUserPermission = new PermissionSetAssignment(
        AssigneeId = vendorUserId,
        PermissionSetId = prepaidCreditMaster
        );

        insert vendorUserPermission;
    }

    @isTest
    public static void beforeInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND Username = 'emailtest@test.com.catfinancial'].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        String errorMessage;
        try{
            CPC_Program_Access__c duplicateRecord = new CPC_Program_Access__c(
                User__c = vendorUserId,
                Program__c = programID
            );

            insert duplicateRecord;
        }catch(Exception error){
            errorMessage = error.getMessage();
        }
        Test.stopTest();
        Boolean passValidation = errorMessage.contains('A record with this program and user already exists!');

        System.assertEquals(true, passValidation);
    }

    @isTest
    public static void afterInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND Username = 'emailtest@test.com.catfinancial'].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        AccountContactRelation accountContactRecord = [SELECT Id, AccountId, ContactId FROM AccountContactRelation WHERE AccountId =: programAccessRecord.Program__c LIMIT 1];
        Test.stopTest();

        System.assertEquals(false, accountContactRecord == null);
    }

    @isTest
    public static void beforeDeleteTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND Username = 'emailtest@test.com.catfinancial'].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        delete programAccessRecord;
        Test.stopTest();
        List<AccountContactRelation> results = [SELECT Id, AccountId, ContactId FROM AccountContactRelation WHERE AccountId =: programAccessRecord.Program__c LIMIT 1];
        System.assertEquals(true, results.isEmpty());
        
    }

    @isTest
    public static void beforeUpdateTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND Username = 'emailtest@test.com.catfinancial'].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Account programToInsert = new Account(
            Name = 'Test Program Account #2',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );
        insert programToInsert;
        programAccessRecord.Program__c = programToInsert.Id;
        update programAccessRecord;
        Test.stopTest();
        
        System.assertEquals(programToInsert.Id, programAccessRecord.Program__c);
    }
    */
//User query version
/*
    @TestSetup
    static void createPrograms(){
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );

        Insert programToInsert;
    }

    @isTest
    public static void beforeInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        String errorMessage;
        try{
            CPC_Program_Access__c duplicateRecord = new CPC_Program_Access__c(
                User__c = vendorUserId,
                Program__c = programID
            );

            insert duplicateRecord;
        }catch(Exception error){
            errorMessage = error.getMessage();
        }
        Test.stopTest();
        Boolean passValidation = errorMessage.contains('A record with this program and user already exists!');

        System.assertEquals(true, passValidation);
    }

    @isTest
    public static void afterInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        AccountContactRelation accountContactRecord = [SELECT Id, AccountId, ContactId FROM AccountContactRelation WHERE AccountId =: programAccessRecord.Program__c LIMIT 1];
        Test.stopTest();

        System.assertEquals(false, accountContactRecord == null);
    }

    @isTest
    public static void beforeDeleteTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        delete programAccessRecord;
        Test.stopTest();
        List<AccountContactRelation> results = [SELECT Id, AccountId, ContactId FROM AccountContactRelation WHERE AccountId =: programAccessRecord.Program__c LIMIT 1];
        System.assertEquals(true, results.isEmpty());
        
    }

    @isTest
    public static void beforeUpdateTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True].Id; 
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUserId,
            Program__c = programID
        );

        insert programAccessRecord;

        Test.startTest();
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Account programToInsert = new Account(
            Name = 'Test Program Account #2',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );
        insert programToInsert;
        programAccessRecord.Program__c = programToInsert.Id;
        update programAccessRecord;
        Test.stopTest();
        
        System.assertEquals(programToInsert.Id, programAccessRecord.Program__c);
    }
    */
}