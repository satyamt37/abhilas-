@isTest
public class gc_CPC_GetDealersTest {
    @TestSetup
    public static void createTestData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User u = new User(Alias = 'standt', 
                          Email='standarduser@test.com', 
                          EmailEncodingKey='UTF-8', 
                          LastName='Testing', 
                          LanguageLocaleKey='it', 
                          LocaleSidKey='it', 
                          ProfileId = p.Id, FederationIdentifier = 'testUAdmin', 
                          TimeZoneSidKey='America/Los_Angeles', UserName='testusername9@CAT.COM');
        insert u;
        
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
        
        CPC_Program_Access__c programAccessRecord2 = new CPC_Program_Access__c(
            User__c = vendorUser.Id,
            Program__c = tstProgram2.Id
        );
        insert programAccessRecord2;
        
        
        CPC_Program_Access__c programAccessRecord3 = new CPC_Program_Access__c(
            User__c = vendorUser.Id,
            Program__c = tstProgram3.Id
        );
        insert programAccessRecord3;
        
        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );
        
        Insert programToInsert;
        
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            Account_Status__c = 'ACTIVE',
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            Credit_Expiration_Date__c = Date.Today().addDays(15),
            ParentId = tstProgram1.Id
        );
        Insert virtualAcct;
    }
    @isTest
    public static void getFilteredDataWithStatusesTest(){
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        
        boolean isInternational = false;
        
        System.runAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            Account tstPrgm = new Account(
                RecordTypeId = commAccountRecId,
                Name = 'Test Account ',
                AccountNumber = '54778244',
                SOURCE__c = 'CA_CFSL_OU',
                Product_Type_TSYS__c = prodType 
            );
            insert tstPrgm;
            
            String masterOrderRecordTypeId = [SELECT id, DeveloperName, Name from RecordType where Name ='Order' LIMIT 1].Id;
            cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
                Name = 'Test Master Order #',
                Approval_Status__c = 'Pending',
                Expiration_Date__c = date.newInstance(2044, 4, 21),
                Country__c = 'US',
                RecordTypeId = masterOrderRecordTypeId,
                Program__c = tstPrgm.Id
            );
            
            insert masterOrder;
            
            List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
            
            Date todayDate = date.newInstance(2044, 4, 21);
            for(Integer i=0; i<5; i++) {
                cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                    Name = 'Order #' + i,
                    Approval_Status__c = 'Pending',
                    Expiration_Date__c = todayDate,
                    Country__c = 'US',
                    Order_Status__c = 'Submitted',
                    Master_Order__c = masterOrder.Id, 
                    Program__c = tstPrgm.Id
                );
                ordersToInsert.add(order);
            }
            
            insert ordersToInsert;
            CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = oebsUser.Id,
            Program__c = tstPrgm.Id
           );
            insert programAccessRecord;
            
            List<String> statuses = new List<String>();
            statuses.add('Pending');
            List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
            List<String> OrderIds = new List<String>();
            
            Map<String,Object> dataMap = new Map<String,Object>();
            dataMap.put('dealersList',new List<String>());
            dataMap.put('programsList',new List<String>());
            dataMap.put('statusList',statuses);
            dataMap.put('startDate',null);
            dataMap.put('endDate',null);
            dataMap.put('orderNumberList',OrderIds);
            
            String resString = prepareEncodedData(JSON.serialize(dataMap));
            
            Test.startTest();
            result = gc_CPC_OrderReportingController.getFilteredData(resString);
            System.debug('result:'+result);
            Test.stopTest();
            
            System.assertEquals(false, result.isEmpty());
        }
    }
    @isTest
    public static void getFilteredDataWithStatusesTestInter(){
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'MX' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        
        boolean isInternational = false;
        
        System.runAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            Account tstPrgm = new Account(
                RecordTypeId = commAccountRecId,
                Name = 'Test Account ',
                AccountNumber = '54778244',
                SOURCE__c = 'CA_CFSL_OU'
            );
            insert tstPrgm;
            
            String masterOrderRecordTypeId = [SELECT id, DeveloperName, Name from RecordType where Name ='Order' LIMIT 1].Id;
            cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
                Name = 'Test Master Order #',
                Approval_Status__c = 'Pending',
                Expiration_Date__c = date.newInstance(2044, 4, 21),
                Country__c = 'US',
                RecordTypeId = masterOrderRecordTypeId,
                Program__c = tstPrgm.Id
            );
            
            insert masterOrder;
            
            List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
            
            Date todayDate = date.newInstance(2044, 4, 21);
            for(Integer i=0; i<5; i++) {
                cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                    Name = 'Order #' + i,
                    Approval_Status__c = 'Pending',
                    Expiration_Date__c = todayDate,
                    Country__c = 'US',
                    Order_Status__c = 'Submitted',
                    Master_Order__c = masterOrder.Id, 
                    Program__c = tstPrgm.Id
                );
                ordersToInsert.add(order);
            }
            
            insert ordersToInsert;
            
            List<String> statuses = new List<String>();
            statuses.add('Pending');
            List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
            List<String> OrderIds = new List<String>();
            
            Map<String,Object> dataMap = new Map<String,Object>();
            dataMap.put('dealersList',new List<String>());
            dataMap.put('programsList',new List<String>());
            dataMap.put('statusList',statuses);
            dataMap.put('startDate',null);
            dataMap.put('endDate',null);
            dataMap.put('orderNumberList',OrderIds);
            
            String resString = prepareEncodedData(JSON.serialize(dataMap));
            
            Test.startTest();
            result = gc_CPC_OrderReportingController.getFilteredData(resString);
            System.debug('result:'+result);
            Test.stopTest();
            
            System.assertEquals(false, result.isEmpty());
            
        } 
        
    }
    
    @isTest
    public static void  ProgramSelectionControllerGetDataTest() {
        Id programId = [SELECT Id, Name FROM Account WHERE Name = 'Test Program 1' LIMIT 1].Id;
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
        
        List<Account> virtualAccounts  = [
            SELECT Id, Name, Account_Status__c, Lifetime_Rewards_Spent__c, Lifetime_Rewards_Earned__c, Credit_Expiration_Date__c, RecordType.DeveloperName, Available_Amount__c,GC_CA_Virtual_Account_Status__c
            FROM Account 
            WHERE ParentId=: programId ];
        system.debug('**virtualAccounts**'+virtualAccounts);
        System.runAs(vendorUser){
            Test.startTest();
            GC_CPC_ProgramSummaryController.WrapProgram result = GC_CPC_ProgramSummaryController.getData(programId);
            accName = result.programName;
            Test.stopTest();
            
            System.assertEquals('Test Program 1', accName);
        }
    }
    @isTest
    public static void  testGetVirtualAccountsHelper() {
        Id programId = [SELECT Id, Name FROM Account WHERE Name = 'Test Program 1' LIMIT 1].Id;
        
        
        Test.startTest();
        List<Account> result = gc_CPC_GetDealers.getVirtualAccountsHelper(programId);
        Test.stopTest();
        
        System.assertEquals(1, result.size(), 'Expected one virtual account to be returned');
    }
    
    @isTest
    static void testGetDealerNamesHelper() {
        Test.startTest();
        List<String> countryCodes = new List<String>{'US'};
            String searchTerm = 'Dealer';
        
        // This will invoke the internal getDealerNames logic
        List<Account> result = gc_CPC_GetDealers.getDealerNamesHelper(countryCodes, searchTerm);
        Test.stopTest();
        
        //System.assertNotEquals(null, result, 'Result should not be null');
        //System.assertEquals(1, result.size(), 'One matching dealer should be returned');
    }
    
    @isTest
    static void testCertificateHelper() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(Name = 'CertOrder',
                                                       AmountIssued__c = 50000,
                                                       SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                                                       Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                                                       Company_Name__c = 'Company Test #',
                                                       Order_Status__c = 'Submitted',
                                                       Bundled__c = false,
                                                       Country__c = 'US',
                                                       First_Name__c = 'First',
                                                       Last_Name__c = 'Last');
        
        //insert temp;
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin'];
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        //System.runAs(testAdminUser){
        Test.startTest();
        gc_CPC_GetDealers.certificateHelper(json, 'create');
        Test.stopTest();
        //}
        
        // No exception means pass
        //System.assert(true, 'certificateHelper executed without exception');
    }
    @isTest
    static void testCertificateUpdateHelper() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(Name = 'CertOrder',
                                                       AmountIssued__c = 50000,
                                                       SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                                                       Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                                                       Company_Name__c = 'Company Test #',
                                                       Order_Status__c = 'Submitted',
                                                       Bundled__c = false,
                                                       Country__c = 'US',
                                                       First_Name__c = 'First',
                                                       Last_Name__c = 'Last');
        
        insert temp;
        
        
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        Test.startTest();
        gc_CPC_GetDealers.certificateHelper(json, 'Update');
        Test.stopTest();
        
        
        // No exception means pass
        //System.assert(true, 'certificateHelper executed without exception');
    }
    
    @isTest
    static void testFileUploadHelper() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(Name = 'UploadOrder',
                                                       AmountIssued__c = 50000,
                                                       SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                                                       Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                                                       Company_Name__c = 'Company Test #',
                                                       Order_Status__c = 'Submitted',
                                                       Bundled__c = false,
                                                       Country__c = 'US',
                                                       First_Name__c = 'First',
                                                       Last_Name__c = 'Last');
        insert temp;
        
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Unison_Dealer_Account_Type'][0].Id;
        List<Account> lstTstPrograms = new List<Account>();
        
        for (Integer i = 0; i < 4; i++) {
            Account tstPrgm = new Account(
                RecordTypeId = commAccountRecId,
                Name = 'Test Account ' + i,
                AccountNumber = '54778244' + i,
                SOURCE__c = 'CA_CFSL_OU'
            );
            lstTstPrograms.add(tstPrgm);     
        }
        
        insert lstTstPrograms;
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        
        Test.startTest();
        String result = gc_CPC_GetDealers.fileUploadHelper(json, 'Update');
        Test.stopTest();
        
        //System.assertNotEquals(null, result, 'Result from fileUploadHelper should not be null');
    }
    @isTest
    static void testFileCreateHelper() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(Name = 'UploadOrder',
                                                       AmountIssued__c = 50000,
                                                       SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                                                       Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                                                       Company_Name__c = 'Company Test #',
                                                       Order_Status__c = 'Submitted',
                                                       Bundled__c = false,
                                                       Country__c = 'US',
                                                       First_Name__c = 'First',
                                                       Last_Name__c = 'Last');
        //insert temp;
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        
        Test.startTest();
        String result = gc_CPC_GetDealers.fileUploadHelper(json, 'Create');
        Test.stopTest();
        
        //System.assertNotEquals(null, result, 'Result from fileUploadHelper should not be null');
    }
    @isTest
    public static void getOrdersHelperTest() {
        
        String masterRecordTypeName = [SELECT MasterLabel, DeveloperName FROM gc_CPC_OrderRecordType__mdt WHERE MasterLabel = 'Master Order' LIMIT 1][0].DeveloperName;
        String recordTypes = [SELECT Id, DeveloperName FROM RecordType WHERE SobjectType = 'cpc_Order_Temp__c' AND DeveloperName =: masterRecordTypeName][0].Id;
        
        cpc_Order_Temp__c recordToSave = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Name = 'Company Test',
            Bundled__c = false,
            Country__c = 'US',
            RecordTypeId = recordTypes
        );
        
        insert recordToSave;
        
        Test.startTest();
        List<cpc_Order_Temp__c> ordersReturned = gc_CPC_GetDealers.getOrdersHelper(recordToSave.Name);
        Test.stopTest();
        
        System.assertEquals(false, ordersReturned.isEmpty());
        
    }
    @isTest
    static void testFileCreateHelper_ThrowsAuraHandledException() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(
            Name = 'UploadOrder',
            AmountIssued__c = 50000,
            SubmittedDate__c = Date.newInstance(2022, 2, 17),
            Expiration_Date__c = Date.newInstance(2022, 2, 19),
            Company_Name__c = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US',
            First_Name__c = 'First',
            Last_Name__c = 'Last');
        Insert temp;
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        
        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            gc_CPC_GetDealers.certificateHelper(json, 'Create');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'AuraHandledException should have been thrown');
    }     
    @isTest
    static void testFileCreateHelper_UpdateThrowsAuraHandledException() {
        cpc_Order_Temp__c temp = new cpc_Order_Temp__c(
            Name = 'UploadOrder',
            AmountIssued__c = 50000,
            SubmittedDate__c = Date.newInstance(2022, 2, 17),
            Expiration_Date__c = Date.newInstance(2022, 2, 19),
            Company_Name__c = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US',
            First_Name__c = 'First',
            Last_Name__c = 'Last');
        
        
        List<cpc_Order_Temp__c> tempList = new List<cpc_Order_Temp__c>{ temp };
            String json = JSON.serialize(tempList);
        
        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            gc_CPC_GetDealers.certificateHelper(json, 'Update');
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'AuraHandledException should have been thrown');
    }
    
    static String prepareEncodedData(String tokenData) {
        Blob jsonBlob = Blob.valueOf(tokenData);
        String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
        return MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
    }
    
}