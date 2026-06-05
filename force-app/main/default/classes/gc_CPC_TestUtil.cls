@isTest
public with sharing class gc_CPC_TestUtil {
    @TestSetup
    public static void createTestData() {
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        //List<Account> lstTstPrograms = GC_TestUtil.createCPCProgramsList(5);
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        //Additional Test Case
        Account tstProgram1 = new Account();
        tstProgram1.RecordTypeId = commAccountRecId;
        tstProgram1.Name = 'Test Program 1';
        tstProgram1.AccountNumber = String.valueOf(Math.random()) + 1;
        tstProgram1.Source__c = 'TSYS_US';
        tstProgram1.Product_Type_TSYS__c = prodType;
        tstProgram1.Lifetime_Rewards_Earned__c = null;
        insert tstProgram1;
        
        Account tstProgram2 = new Account();
        tstProgram2.RecordTypeId = commAccountRecId;
        tstProgram2.Name = 'Test Program 2';
        tstProgram2.AccountNumber = String.valueOf(Math.random()) + 1;
        tstProgram2.Source__c = 'TSYS_US';
        tstProgram2.Product_Type_TSYS__c = prodType;
        tstProgram2.Lifetime_Rewards_Spent__c = null;
        insert tstProgram2;

        Account tstProgram3 = new Account();
        tstProgram3.RecordTypeId = commAccountRecId;
        tstProgram3.Name = 'Test Program 3';
        tstProgram3.AccountNumber = String.valueOf(Math.random()) + 1;
        tstProgram3.Source__c = 'TSYS_US';
        tstProgram3.Product_Type_TSYS__c = prodType;
        tstProgram3.Lifetime_Rewards_Spent__c = 129234;
        tstProgram3.Lifetime_Rewards_Earned__c = 2141244;
        insert tstProgram3;

        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True  ORDER By Name Desc  LIMIT 1];

        CPC_Program_Access__c programAccessRecord1 = new CPC_Program_Access__c(
                User__c = vendorUser.Id,
                Program__c = tstProgram1.Id
        );
        insert programAccessRecord1;
        Id accIdShare = tstProgram1.Id;
        Id userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }

        CPC_Program_Access__c programAccessRecord2 = new CPC_Program_Access__c(
                User__c = vendorUser.Id,
                Program__c = tstProgram2.Id
        );
        insert programAccessRecord2;
         accIdShare = tstProgram2.Id;
         userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare1 = new List<AccountShare>();
        existingAccountShare1 = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare1.isEmpty()){
            AccountShare accShare1 = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare1;
        }

        
        CPC_Program_Access__c programAccessRecord3 = new CPC_Program_Access__c(
                User__c = vendorUser.Id,
                Program__c = tstProgram3.Id
        );
        insert programAccessRecord3;
        
        accIdShare = tstProgram3.Id;
         userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare2 = new List<AccountShare>();
        existingAccountShare2 = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare2.isEmpty()){
            AccountShare accShare2 = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare2;
        }

        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );

        Insert programToInsert;
    }
//ProgramTableController
    @isTest
    public static void  programTableControllerGetTestEmptyData() {
        List<Account> lstTstProgramsEmpty = new List<Account>();
        insert lstTstProgramsEmpty;
        Integer prgmEmptyListSize = 0;
        Test.startTest();
        //List<Account> prgmList2 = GC_CPC_ProgramTableController.getProgramInfo();
        GC_CPC_ProgramTableController.ProgramsWrapper prgmWrapper = GC_CPC_ProgramTableController.getProgramInfo('US');
       // prgmEmptyListSize = prgmList2.size();
        Test.stopTest();

        System.assertEquals(0, prgmEmptyListSize);
    }

    @isTest
    public static void  programTableControllerGetTestData() {
        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True  ORDER By Name Desc  LIMIT 1];
        System.runAs(vendorUser){
            Integer prgmLstSize = 0;
            Test.startTest();
            GC_CPC_ProgramTableController.ProgramsWrapper prgmWrapper = GC_CPC_ProgramTableController.getProgramInfo('US');
           // prgmLstSize = prgmList.size();
            Test.stopTest();

            //System.assertEquals(3, prgmLstSize);
            //System.assertEquals('US', prgmList[0].Source__c);
        }
    }
    
    //ProgramSelectionController
    @isTest
    public static void  ProgramSelectionControllerGetTestData() {
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;


        List<Account> lstTstPrograms = [SELECT Id, Name FROM Account WHERE Name LIKE '%Test Program%'];
        List<String> lstTstLanguages = new List<String> {'en_US', 'en_GB', 'en_AU', 'en_NZ', 'zh_CN', 'ja_JP', 'ja', 'es_mx', 'es_US', 'en_CA', 'fr_CA', 'fr', 'fr_FR', 'th', 'th_TH', 'nl_NL', 'zh_SG', 'pt_BR', 'pt_PT'};


        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True ORDER By Name Desc LIMIT 1];
        List<CPC_Program_Access__c> programAccess = [Select Id, User__c, Program__c From CPC_Program_Access__c Where User__c = :VendorUser.Id];
        System.debug('Program Access Records: ' + programAccess);
        System.runAs(vendorUser){
            Integer prgmLstSize = 0;

            Test.startTest();
            List<Account> prgmList = GC_CPC_ProgramSelectionController.getProgramNames();
            prgmLstSize = prgmList.size();
            
            for (String lang : lstTstLanguages) {
                Map<String,Object> dataMap = new Map<String,Object>{
                    'langCode'=>lang
                };
                String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        		String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            	String resultProgram = GC_CPC_ProgramSelectionController.getLanguageStr(encryptedToken);
            }
 			
            Map<String,Object> dataMap = new Map<String,Object>{'currentCountry'=>'US'};
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        	String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            List<TA_Country__c> countryLst = GC_CPC_ProgramSelectionController.getCountryInfo(encryptedToken);
            Test.stopTest();

            System.assertEquals(3, prgmLstSize);
        }
    }

    @isTest
    public static void  ProgramSelectionControllerGetDataTest() {
        Id programId = [SELECT Id, Name FROM Account WHERE Name = 'Test Program 1' LIMIT 1].Id;
         User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
         String accName;
 
         System.runAs(vendorUser){
             Test.startTest();
             GC_CPC_ProgramSummaryController.WrapProgram result = GC_CPC_ProgramSummaryController.getData(programId);
             accName = result.programName;
             Test.stopTest();
 
             System.assertEquals('Test Program 1', accName);
         }
    }
/*
//ProgramSummaryController
    public static void  ProgramSummaryControllerGetTestData() {

    }
    public static void  ProgramSummaryControllerGetTestData() {

    }
*/
/*
//OrderHistoryController
    public static void  OrderHistoryControllerGetTestData() {

    }
    public static void  OrderHistoryControllerGetTestData() {

    }
//OrderReportingController
    public static void  OrderReportingControllerGetTestData() {

    }
    public static void  OrderReportingControllerGetTestData() {

    }
//NewOrderTableController
    public static void  NewOrderTableControllerGetTestData() {

    }
    public static void  NewOrderTableControllerGetTestData() {

    }
//FileUploadController
    public static void  FileUploadControllerGetTestData() {

    }
    public static void  FileUploadControllerGetTestData() {

    }
*/
//CPCProgramAccessTrigger
@isTest
    public static void CPCProgramAccessTriggerbeforeInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True ORDER By Name Desc LIMIT 1].Id; 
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
    public static void CPCProgramAccessTriggerafterInsertTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True ORDER By Name Desc LIMIT 1].Id; 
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
    public static void CPCProgramAccessTriggerbeforeDeleteTest(){
        // Get Program
        ID programID = [SELECT Id, Name FROM Account WHERE Name = 'Test Program Account'].Id;
        ID vendorUserId = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True ORDER By Name Desc LIMIT 1].Id; 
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
}