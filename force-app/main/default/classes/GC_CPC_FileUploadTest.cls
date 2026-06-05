@isTest
public with sharing class GC_CPC_FileUploadTest {
    @TestSetup
    static void makeData(){
        String profileName = 'FPD-Vendor Partner';
        String permissionSetDeveloperName = 'Cat_PrePaid_Credit_Master';
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name =: profileName LIMIT 1].Id;
        Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name =: permissionSetDeveloperName LIMIT 1].Id;
        
        Account primaryProgramToInsert = new Account(
            Name = 'Portal User Account fileupload',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );
        
        insert primaryProgramToInsert;
        
        Contact portalUserContact = new Contact(
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Email = 'emailtestfileupload@test.com',
            AccountId = primaryProgramToInsert.Id
        );
        insert portalUserContact;
        
        user vendorUser = new user(
            Username = 'fileupload@test.com.catfinancial',
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Alias = 'Afile',
            Email = 'fileupload@test.com',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = vendorUserProfileId,
            LanguageLocaleKey = 'en_US',
            contactId = portalUserContact.Id,
            FederationIdentifier = 'fpdportaltest1'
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
    public static void getProgramsTest() {
        
        Account programToInsert = [SELECT Id, Name FROM Account where Name LIKE '%Test Program Account%' LIMIT 1];
        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%'  AND isActive = True LIMIT 1];
        
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUser.Id,
            Program__c = programToInsert.Id
        );
        
        insert programAccessRecord;
        
        Id accIdShare = programToInsert.Id;
        Id userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
        
        System.runAs(vendorUser) {
            Integer prgmLstSize = 0;
            Integer scndprgmLstSize = 0;
            Test.startTest();
            String tokenData = '{"recordID":"' + programToInsert.Id+ '"}'; 
            String resString = prepareEncodedData(tokenData);
            List<Account> prgmList = GC_CPC_FileUpload.getProgramInfo(resString);
            prgmLstSize = prgmList.size();
            tokenData = '{"recordID":"123456789"}'; 
            resString = prepareEncodedData(tokenData);
            List<Account> scndprgmList = GC_CPC_FileUpload.getProgramInfo(resString);
            scndprgmLstSize = scndprgmList.size();
            Test.stopTest();
            System.assertEquals(1, prgmLstSize);
            System.assertEquals(0, scndprgmLstSize);
        }
    }
    
    @isTest
    public static void getMetadataTest() {
        List<cpc_Order_Temp_c__mdt> tstColumnValid = [Select Sort__c, Id, Label, Maximum__c, Minimum__c, Pattern__c, Required__c, Field_Type__c from cpc_Order_Temp_c__mdt ORDER BY Sort__c Asc];
        Integer mdtLstSize = 0;
        Test.startTest();
        String billingTypes = 'Standard,CAT/Dealer Split';
        String tokenData = '{"splitBillingType":"' + billingTypes + '"}'; 
        String resString = prepareEncodedData(tokenData);
        List<cpc_Order_Temp_c__mdt> mdtList = GC_CPC_FileUpload.getColumns(resString);
        mdtLstSize = mdtList.size();
        Test.stopTest();
        //System.assertEquals(tstColumnValid.size() - 1, mdtLstSize);
    }
    
    @isTest
    public static void updateDataTest() {
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        
        System.RunAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            Account tstPrgm = new Account(
                RecordTypeId = commAccountRecId,
                Name = 'Test Account ',
                AccountNumber = '54778244',
                SOURCE__c = 'CA_CFSL_OU'
            );
            insert tstPrgm;
            
            List<cpc_Order_Temp__c> listOfOrdersToUpload = new List<cpc_Order_Temp__c>();
            for(Integer i=0; i<15; i++) {
                cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                    AmountIssued__c = 50000,
                    SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                    Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                    Company_Name__c = 'Company Test' + i,
                    Order_Status__c = 'Submitted',
                    Bundled__c = false,
                    Country__c = 'US',
                    Program__c = tstPrgm.Id
                );
                listOfOrdersToUpload.add(newOrder);
            }
            //String tokenData = '{"lwcData":"' + JSON.serialize(listOfOrdersToUpload) + '",' +'"action":"Create"}'; 
            System.debug('listOfOrdersToUpload '+ listOfOrdersToUpload); 
            Map<String,Object> dataMap = new Map<String,Object>();
            dataMap.put('lwcData',listOfOrdersToUpload);
            dataMap.put('action','Create');
            //String resString = prepareEncodedData(JSON.serialize(dataMap));
            String resString = JSON.serialize(dataMap);
            //String resString = prepareEncodedData(tokenData);
            Test.startTest();
            GC_CPC_FileUpload.uploadData(resString);
            Test.stopTest();
            
            List<cpc_Order_Temp__c> updatedOrders = [SELECT Id, Order_Status__c FROM cpc_Order_Temp__c WHERE Order_Status__c = 'Submitted' and Company_Name__c LIKE '%Company Test%'];
            System.assertEquals(15, updatedOrders.size());
        }
    }
    
    @isTest
    public static void updateDataWithWrongRecordsTest() {
        List<cpc_Order_Temp__c> listOfOrdersToUpload = new List<cpc_Order_Temp__c>();
        for(Integer i=0; i<10; i++) {
            cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Company_Name__c = 'Company Test #' + i,
                Order_Status__c = 'Submitted',
                Bundled__c = false
            );
            listOfOrdersToUpload.add(newOrder);
        }
        //String tokenData = '{"lwcData":"' + JSON.serialize(listOfOrdersToUpload) + '",' +'"action":"Create"}'; 
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('lwcData',listOfOrdersToUpload);
        dataMap.put('action','Create');
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        Test.startTest();
        try {
            GC_CPC_FileUpload.uploadData(resString);   
        } catch (Exception e) {
            System.assertNotEquals('', e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    public static void isUserFromIntCountryTest() {        
        List<GC_CPC_Countries_Config__mdt> userCountryRecords = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                                 FROM GC_CPC_Countries_Config__mdt
                                                                 WITH USER_MODE];
        Test.startTest();
        GC_CPC_FileUpload.isUserFromIntCountry();   
        Test.stopTest();
    }
    
    static String prepareEncodedData(String tokenData) {
        Blob jsonBlob = Blob.valueOf(tokenData);
        String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
        return  MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
    }
}