//CPC Project Sprint 1
@isTest
public with sharing class GC_CPC_ProgramSummaryControllerTest {
    
    @TestSetup
    static void createPrograms(){
        // Creating a program
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com',
            Lifetime_Rewards_Earned__c = null
        );
        
        insert programToInsert;
        
        // Creating a program access record with the program created before
        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
        
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUser.Id,
            Program__c = programToInsert.Id
        );
        
        insert programAccessRecord;
    }
    
    
    //Update
    @isTest
    public static void getDataTest(){
        Id programId = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account' LIMIT 1].Id;
        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
        String accName;
        Id accIdShare = programId;
        Id userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
        
        System.runAs(vendorUser){
            Test.startTest();
            GC_CPC_ProgramSummaryController.WrapProgram result = GC_CPC_ProgramSummaryController.getData(programId);
            accName = result.programName;
            Test.stopTest();
            
            System.assertEquals('Test Program Account', accName);
        }
    }
    //Update
    @isTest
    public static void getDataTestInt(){
        Id programId = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account' LIMIT 1].Id;
        String profileName = 'FPD-Global Portal Manager Overage';
        String permissionSetDeveloperName = 'Cat_PrePaid_Credit_Master';
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        
        
        
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name =: profileName LIMIT 1].Id;
        
        
        
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'MX' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];            
        
        Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        
        String accName;
        
        System.runAs(oebsUser){
            Test.startTest();
            CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
                Name = 'Test Program',
                Source__c = 'AU_CPC',
                Country__c = 'AU',
                Program_Owner__c = 'Cat Financial',
                Facility_Code__c = 'SB',
                FPD_Legal_Entity__c = 'XYZ',
                Distribution_Expense_Code__c = 'Test'   
                
            );
            insert TEST_PROGRAM;
            
            GC_CPC_ProgramSummaryController.WrapProgram result = GC_CPC_ProgramSummaryController.getData(TEST_PROGRAM.Id);
            accName = result.programName;
            Test.stopTest();
            
            System.assertEquals('Test Program', accName);
        }
    }
    @isTest
    public static void testInsufficientPermissions(){
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Account programToInsert = new Account(
            Name = 'Test Program NO acces Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmailNoacces@gmail.com'
        );
        
        insert programToInsert;
        //User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'MX' LIMIT 1];
         User oebsUser = new User();
        oebsUser.Username = ' testInsufficientPermissions@cat.com';
        oebsUser.Email = 'testInsufficientPermissions@cat.com';
                oebsUser.FederationIdentifier = 'testInsufficientPermissions@cat.com';
                oebsUser.FirstName = 'Standard';
                oebsUser.LastName = 'User';
                oebsUser.Alias = 'stdtestt';
                oebsUser.CommunityNickname = 'testInsufficientPermissions@cat.com';
                oebsUser.ProfileID = [Select id from Profile WHERE Name = 'OEBS Standard Users' limit 1].id;
                oebsUser.FPD_Division__c = 'FPD';
                oebsUser.LocaleSidKey = 'es_MX';
                oebsUser.LanguageLocaleKey = 'es_MX';
                oebsUser.TimeZoneSidKey = 'America/Los_Angeles';
                oebsUser.EmailEncodingKey='UTF-8';
                oebsUser.Country__c = 'United States';
                oebsUser.Portal_Country__c ='MX';
                oebsUser.Portal_Locale__c ='es_MX';
        insert oebsUser;
        try {
            System.runAs(oebsUser){
                
                Test.startTest();
                GC_CPC_ProgramSummaryController.getData(programToInsert.Id);
                Test.stopTest();
                System.assert(false, 'An exception should have been thrown due to insufficient permissions.');
            }
        } catch (AuraHandledException e) {
            System.assert(true, 'Insufficient Permission.');
        }
    }
    
    
}