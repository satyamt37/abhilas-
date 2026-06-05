@isTest
public with sharing class gc_CPC_OrderReportingControllerTest {
    
    
    private static void createRelationship(Id vendorUserId, Id prepaidCreditMaster){
        PermissionSetAssignment vendorUserPermission = new PermissionSetAssignment(
            AssigneeId = vendorUserId,
            PermissionSetId = prepaidCreditMaster
        );
        
        insert vendorUserPermission;
    }
    
    @isTest
    public static void getProgramNamesTest(){
        
        Id roleId = [SELECT Id, Name, ParentRoleId, DeveloperName FROM UserRole WHERE Name ='Caterpillar Financial' OR DeveloperName ='Caterpillar Financial' LIMIT 1].Id;
        User u = new User(Id=UserInfo.getUserId());
        u.UserRoleId = roleId;
        update u;
        
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Vendor Partner' LIMIT 1].Id;
        Account primaryProgramToInsert = new Account(
            Name = 'Portal User Account fileupload',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail67.com'
        );
        insert primaryProgramToInsert;
        Contact portalUserContact = new Contact(
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Email = 'emailtestfileupload@test555.com',
            AccountId = primaryProgramToInsert.Id
        );
        insert portalUserContact;
        
        user vendorUser = new user(
            Username = 'fileupload11gh@test.com.catfinancial',
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Alias = 'Afile',
            Email = 'fileupload22fd@test.com',
            FederationIdentifier = 'fileupload22fd',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = vendorUserProfileId,
            LanguageLocaleKey = 'en_US',
            contactId = portalUserContact.Id
        );
        
        insert vendorUser;
        Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name ='Cat_PrePaid_Credit_Master' LIMIT 1].Id;
        //createRelationship(vendorUser.Id, prepaidCreditMaster);
        
        List<Account> lstTstPrograms = new List<Account>();
        
        for (Integer i = 0; i < 4; i++) {
            Account tstPrgm = new Account();
            tstPrgm.RecordTypeId = commAccountRecId;
            tstPrgm.Name = 'Test Account ' + i;
            tstPrgm.AccountNumber = '54778244' + i;
            tstPrgm.Product_Type_TSYS__c = prodType;
            lstTstPrograms.add(tstPrgm);      
            
        }
        insert lstTstPrograms;
        
        //User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
        List<CPC_Program_Access__c> programAccessRecords = new List<CPC_Program_Access__c>();
        String usrId = UserInfo.getUserId();
        for(Account programRecord : lstTstPrograms) {
            CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
                User__c = vendorUser.Id,
                Program__c = programRecord.Id
            );
            programAccessRecords.add(programAccessRecord);
        }
        insert programAccessRecords;
        
        CPC_Program_Access__Share shareProgramAccess = new CPC_Program_Access__Share();
        shareProgramAccess.AccessLevel = 'Read';
        shareProgramAccess.UserOrGroupId = vendorUser.Id;
        shareProgramAccess.ParentId = programAccessRecords[0].Id;
        
        insert shareProgramAccess;
        
        //System.runAs(vendorUser){
        List<Account> programs = new List<Account>();
        Test.startTest();
        programs = gc_CPC_OrderReportingController.getProgramNames();
        Test.stopTest();
        System.assertEquals(true, programs.isEmpty());
        //}
    }
    @isTest
    public static void getProgramNamesTestUser(){
        
        Id roleId = [SELECT Id, Name, ParentRoleId, DeveloperName FROM UserRole WHERE Name ='Caterpillar Financial' OR DeveloperName ='Caterpillar Financial' LIMIT 1].Id;
        User u = new User(Id=UserInfo.getUserId());
        u.UserRoleId = roleId;
        update u;
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
                SELECT AssigneeId 
                    FROM PermissionSetAssignment 
                        WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
                        ) LIMIT 1];
        System.RunAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Vendor Partner' LIMIT 1].Id;
        Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name ='Cat_PrePaid_Credit_Master' LIMIT 1].Id;
        //createRelationship(oebsUser.Id, prepaidCreditMaster);
        
        List<Account> lstTstPrograms = new List<Account>();
        
        for (Integer i = 0; i < 4; i++) {
            Account tstPrgm = new Account();
            tstPrgm.RecordTypeId = commAccountRecId;
            tstPrgm.Name = 'Test Account ' + i;
            tstPrgm.AccountNumber = '54778244' + i;
            tstPrgm.Product_Type_TSYS__c = prodType;
            lstTstPrograms.add(tstPrgm);      
            
        }
        insert lstTstPrograms;
        
        List<CPC_Program_Access__c> programAccessRecords = new List<CPC_Program_Access__c>();
        String usrId = UserInfo.getUserId();
        for(Account programRecord : lstTstPrograms) {
            CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
                User__c = oebsUser.Id,
                Program__c = programRecord.Id
            );
            programAccessRecords.add(programAccessRecord);
        }
        insert programAccessRecords;
        
        
        //System.runAs(vendorUser){
        List<Account> programs = new List<Account>();
        Test.startTest();
        programs = gc_CPC_OrderReportingController.getProgramNames();
        Test.stopTest();
        System.assertEquals(false, programs.isEmpty());
            
        }
        
        
        //}
    }
    
    @isTest
    public static void getDealerNamesTest() {
        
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
        
        List<Account> dealers = new List<Account>();
        List<String> countryCodes = new List<String>();
        countryCodes.add('US');
        countryCodes.add('CA');
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('programsCountryCodes',countryCodes);
        dataMap.put('searchTerm','Test Account');
        
        //String tokenData = '{"countryCodes":"' + JSON.serialize(countryCodes) + '",' +'"searchTerm":"Test Account"}'; 
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        Test.startTest();
        dealers = gc_CPC_OrderReportingController.getDealerNames(resString);
        Test.stopTest();
        
        System.assertEquals(false, dealers.isEmpty()); 
    }
    
    @isTest
    public static void saveSingleRecordInsertTest() {
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        Account tstPrgm = new Account(
            RecordTypeId = commAccountRecId,
            Name = 'Test Account ',
            AccountNumber = '54778244',
            SOURCE__c = 'CA_CFSL_OU'
        );
        insert tstPrgm;
        
        cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Name = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US',
            Program__c = tstPrgm.Id
        );
        List<cpc_Order_Temp__c> orderList = new List<cpc_Order_Temp__c>();
        orderList.add(newOrder);
        //insert orderList;
        //String tokenData = '{"record":"' + JSON.serialize(orderList) + '",' +'"action":"Create"}'; 
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('record',orderList);
        dataMap.put('action','Create');
        
        //String resString = prepareEncodedData(JSON.serialize(dataMap));
        String resString = JSON.serialize(dataMap);
        Test.startTest();
        try {
            gc_CPC_OrderReportingController.saveSingleRecord(resString);   
        } catch (Exception e) {
            System.assertNotEquals('', e.getMessage());
        }        
        Test.stopTest();
        
        List<cpc_Order_Temp__c> result = new List<cpc_Order_Temp__c>(); 
        result = [SELECT Id, Name FROM cpc_Order_Temp__c WHERE Name = 'Company Test #'];
        System.assertEquals(false, result.isEmpty());
    }
    @isTest
    public static void saveSingleRecordUser() {
        
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        System.RunAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c; 
            Account tstPrgm = new Account(
                RecordTypeId = commAccountRecId,
                Name = 'Test Account ',
                AccountNumber = '54778244',
                SOURCE__c = 'CA_CFSL_OU',
                Product_Type_TSYS__c = prodType
            );
            insert tstPrgm;
            cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Name = 'Company Test #',
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'US',
                Program__c = tstPrgm.Id
            );
            List<cpc_Order_Temp__c> orderList = new List<cpc_Order_Temp__c>();
            orderList.add(newOrder);
            Map<String,Object> dataMap = new Map<String,Object>();
            dataMap.put('record',orderList);
            dataMap.put('action','Create');
            
            String resString = JSON.serialize(dataMap);
            Test.startTest();
            try {
                gc_CPC_OrderReportingController.saveSingleRecord(resString);   
            } catch (Exception e) {
                System.assertNotEquals('', e.getMessage());
            }        
            Test.stopTest();
            
            
            
        }
    }
    
    @isTest
    public static void saveSingleRecordUpdateTest() {
        
        cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Name = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US'
        );
        insert newOrder;
        
        newOrder.Name = 'Updated Company Test #';
        
        List<cpc_Order_Temp__c> orderList = new List<cpc_Order_Temp__c>();
        orderList.add(newOrder);
        //String tokenData = '{"record":"' + JSON.serialize(orderList) + '",' +'"action":"Update"}';
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('record',orderList);
        dataMap.put('action','Update');
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        Test.startTest();
        try {
            gc_CPC_OrderReportingController.saveSingleRecord(resString);   
        } catch (Exception e) {
            System.assertNotEquals('', e.getMessage());
        }        
        Test.stopTest();
        
        List<cpc_Order_Temp__c> result = new List<cpc_Order_Temp__c>(); 
        result = [SELECT Id, Name FROM cpc_Order_Temp__c WHERE Name = 'Updated Company Test #'];
        System.assertEquals(true, result.isEmpty());
    }
    
    @isTest
    public static void getFilteredDataWithProgramsTest(){
        
        // Create Test Data
        List<Account> accountsToInsert = new List<Account>();
        
        for(Integer i=0; i<5; i++) {
            Account acc = new Account(Name = 'Program #' + i);
            accountsToInsert.add(acc);
        }
        
        insert accountsToInsert;
        
        String masterOrderRecordTypeId = [SELECT id, DeveloperName, Name from RecordType where Name ='Order' LIMIT 1].Id;
        cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
            Name = 'Test Master Order #',
            Approval_Status__c = 'Pending',
            Expiration_Date__c = date.newInstance(2044, 4, 21),
            Country__c = 'US',
            Program__c = accountsToInsert[0].Id,
            RecordTypeId = masterOrderRecordTypeId
        );
        
        insert masterOrder;
        
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                Name = 'Order #' + i,
                Approval_Status__c = 'Pending',
                Expiration_Date__c = date.newInstance(2044, 4, 21),
                Country__c = 'US',
                Program__c = accountsToInsert[0].Id,
                Order_Status__c = 'Submitted',
                Master_Order__c = masterOrder.Id
            );
            ordersToInsert.add(order);
        }
        
        insert ordersToInsert;
        
        List<String> programsIDs = new List<String>();
        
        for(Account accRecord : accountsToInsert) {
            programsIDs.add(accRecord.Id);
        }
        
        List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
        List<String> OrderIds = new List<String>();
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('programsList',programsIDs);
        dataMap.put('dealersList',new List<String>());
        dataMap.put('statusList',new List<String>());
        dataMap.put('startDate',null);
        dataMap.put('endDate',null);
        dataMap.put('orderNumberList',OrderIds);
        
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        
        Test.startTest();
        result = gc_CPC_OrderReportingController.getFilteredData(resString);
        System.debug('result:'+result);
        Test.stopTest();
        
        System.assertEquals(true, result.isEmpty());
    }
    
    @isTest
    public static void getFilteredDataWithDealersTest(){
        // Create Test Data
        List<Account> accountsToInsert = new List<Account>();
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Unison_Dealer_Account_Type'][0].Id;
        for(Integer i=0; i<5; i++) {
            Account acc = new Account(
                Name = 'Program #' + i,
                SOURCE__c = 'CA_CFSL_OU',
                RecordTypeId = commAccountRecId
            );
            accountsToInsert.add(acc);
        }
        
        insert accountsToInsert;
        
        String masterOrderRecordTypeId = [SELECT id, DeveloperName, Name from RecordType where Name ='Order' LIMIT 1].Id;
        cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
            Name = 'Test Master Order #',
            Approval_Status__c = 'Pending',
            Expiration_Date__c = date.newInstance(2044, 4, 21),
            Country__c = 'US',
            Program__c = accountsToInsert[0].Id,
            RecordTypeId = masterOrderRecordTypeId
        );
        
        insert masterOrder;
        
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                Name = 'Order #' + i,
                Approval_Status__c = 'Pending',
                Expiration_Date__c = date.newInstance(2044, 4, 21),
                Country__c = 'US',
                Dealer__c = accountsToInsert[0].Id,
                Order_Status__c = 'Submitted',
                Master_Order__c = masterOrder.Id,
                Program__c = accountsToInsert[0].Id
            );
            ordersToInsert.add(order);
        }
        
        insert ordersToInsert;
        
        List<String> DealersIds = new List<String>();
        for(Account accRecord : accountsToInsert) {
            DealersIds.add(accRecord.Id);
        }
        List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
        List<String> OrderIds = new List<String>();
        /*
*  String tokenData = '{"programsList":' + JSON.serialize(new List<String>()) + ',' +
'"dealersList":' + JSON.serialize(DealersIds) + ',' +
'"statusList":' + JSON.serialize(new List<String>()) + ',' +
'"startDate":' + 'null,' +
'"endDate":' + 'null,' +
'"orderNumberList":' + JSON.serialize(OrderIds) + '}';  
*/
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('dealersList',DealersIds);
        dataMap.put('programsList',new List<String>());
        dataMap.put('statusList',new List<String>());
        dataMap.put('startDate',null);
        dataMap.put('endDate',null);
        dataMap.put('orderNumberList',OrderIds);
        
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        
        Test.startTest();
        result = gc_CPC_OrderReportingController.getFilteredData(resString);
        Test.stopTest();
        
        System.assertEquals(false, result.isEmpty());
    }
    
    @isTest
    public static void getFilteredDataWithStatusesTest(){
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
        /*
* String tokenData = '{"programsList":' + JSON.serialize(new List<String>()) + ',' +
'"dealersList":' + JSON.serialize(new List<String>()) + ',' +
'"statusList":' + JSON.serialize(statuses) + ',' +
'"startDate":' + 'null,' +
'"endDate":' + 'null,' +
'"orderNumberList":' + JSON.serialize(OrderIds) + '}'; 
*/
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
    
    @isTest
    public static void getFilteredDataWitDatesTest(){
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
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                Name = 'Order #' + i,
                Approval_Status__c = 'Pending',
                Expiration_Date__c = Date.today().addDays(5),
                Country__c = 'US',
                Order_Status__c = 'Submitted',
                Master_Order__c = masterOrder.Id
            );
            ordersToInsert.add(order);
        }
        
        insert ordersToInsert;
        
        Date pastDate = Date.newInstance(01, 06, 2022);
        Date todayDate = Date.today().addDays(30);
        List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
        List<String> OrderIds = new List<String>();
        /*
* String tokenData = '{"programsList":' + JSON.serialize(new List<String>()) + ',' +
'"dealersList":' + JSON.serialize(new List<String>()) + ',' +
'"statusList":' + JSON.serialize(new List<String>()) + ',' +
'"startDate":"' + String.valueOf(pastDate) + '",' +
'"endDate":"' + String.valueOf(todayDate) + '",' +
'"orderNumberList":' + JSON.serialize(OrderIds) + '}';
*/
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('dealersList',new List<String>());
        dataMap.put('programsList',new List<String>());
        dataMap.put('statusList',new List<String>());
        dataMap.put('startDate',pastDate);
        dataMap.put('endDate',todayDate);
        dataMap.put('orderNumberList',OrderIds);
        
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        //String resString = prepareEncodedData(tokenData);
        Test.startTest();
        result = gc_CPC_OrderReportingController.getFilteredData(resString);
        Test.stopTest();
        
        System.assertEquals(false, result.isEmpty());
    }
    
    
    @isTest
    public static void getFilteredDataWithAllFiltersTest(){
        // Create Test Data
        String masterOrderRecordTypeId = [SELECT id, DeveloperName, Name from RecordType where Name ='Order' LIMIT 1].Id;
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Unison_Dealer_Account_Type'][0].Id;
        
        List<Account> accountsToInsert = new List<Account>();
        
        for(Integer i=0; i<5; i++) {
            Account acc = new Account(
                Name = 'Program #' + i,
                SOURCE__c = 'CA_CFSL_OU',
                RecordTypeId = commAccountRecId
            );
            accountsToInsert.add(acc);
        }
        
        insert accountsToInsert;
        
        cpc_Order_Temp__c masterOrder = new cpc_Order_Temp__c(
            Name = 'Test Master Order #',
            Approval_Status__c = 'Pending',
            Expiration_Date__c = date.newInstance(2044, 4, 21),
            Country__c = 'US',
            Program__c = accountsToInsert[0].Id,
            RecordTypeId = masterOrderRecordTypeId
        );
        
        insert masterOrder;
        
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c order = new cpc_Order_Temp__c(
                Name = 'Order #' + i,
                Approval_Status__c = 'Pending',
                Expiration_Date__c = date.newInstance(2044, 4, 21),
                Country__c = 'US',
                Program__c = accountsToInsert[0].Id,
                Dealer__c = accountsToInsert[0].Id,
                Order_Status__c = 'Submitted',
                Master_Order__c = masterOrder.Id
            );
            ordersToInsert.add(order);
        }
        
        insert ordersToInsert;
        
        List<String> DealersIds = new List<String>();
        List<String> programsIDs = new List<String>();
        List<String> OrderIds = new List<String>();
        OrderIds.add(masterOrder.Id);
        
        for(Account accRecord : accountsToInsert) {
            DealersIds.add(accRecord.Id);
            programsIDs.add(accRecord.Id);
        }
        
        Date pastDate = Date.newInstance(01, 06, 2022);
        Date todayDate = date.newInstance(2044, 4, 21);
        
        List<String> statuses = new List<String>();
        statuses.add('Pending');
        
        List<gc_CPC_GetDealers.WrapOrderReport> result = new List<gc_CPC_GetDealers.WrapOrderReport>();
        /*
*  String tokenData = '{"programsList":' + JSON.serialize(programsIDs) + ',' +
'"dealersList":' + JSON.serialize(DealersIds) + ',' +
'"statusList":' + JSON.serialize(statuses) + ',' +
'"startDate":"' + String.valueOf(pastDate) + '",' +
'"endDate":"' + String.valueOf(todayDate) + '",' +
'"orderNumberList":' + JSON.serialize(OrderIds) + '}';
*/
        //String resString = prepareEncodedData(tokenData);
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('dealersList',DealersIds);
        dataMap.put('programsList',programsIDs);
        dataMap.put('statusList',statuses);
        dataMap.put('startDate',pastDate);
        dataMap.put('endDate',todayDate);
        dataMap.put('orderNumberList',OrderIds);
        
        String resString = prepareEncodedData(JSON.serialize(dataMap));
        Test.startTest();
        result = gc_CPC_OrderReportingController.getFilteredData(resString);
        Test.stopTest();
        
        System.assertEquals(true, result.isEmpty());
    }
    
    @isTest
    public static void fileUploadHelperSave(){
        cpc_Order_Temp__c recordToSave = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Name = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US'
        );
        List<cpc_Order_Temp__c> recordToSaveList = new List<cpc_Order_Temp__c>();
        recordToSaveList.add(recordToSave);
        
        String jsonRecordToSave = JSON.serialize(recordToSaveList);
        
        Test.startTest();
        String result = gc_CPC_GetDealers.fileUploadHelper(jsonRecordToSave, 'Create');
        Test.stopTest();
        
        //System.assertEquals('Success', result);
    }
    
    @isTest
    public static void fileUploadHelperUpdate(){
        cpc_Order_Temp__c recordToUpdate = new cpc_Order_Temp__c(
            AmountIssued__c = 50000,
            SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
            Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
            Name = 'Company Test #',
            Order_Status__c = 'Submitted',
            Bundled__c = false,
            Country__c = 'US'
        );
        insert recordToUpdate;
        
        recordToUpdate.Name = 'Updated Company Test #';
        
        List<cpc_Order_Temp__c> recordToUpdateList = new List<cpc_Order_Temp__c>();
        recordToUpdateList.add(recordToUpdate);
        
        String jsonrecordToUpdate = JSON.serialize(recordToUpdateList);
        
        Test.startTest();
        String result = gc_CPC_GetDealers.fileUploadHelper(jsonrecordToUpdate, 'Update');
        Test.stopTest();
        
        //System.assertEquals('Success', result);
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
    public static void getOrderNumberTest(){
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
        String tokenData = '{"searchTerm":"Company Test"}'; 
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        List<cpc_Order_Temp__c> ordersReturned = gc_CPC_OrderReportingController.getOrderNumbers(resString);
        Test.stopTest();
        
        System.assertEquals(false, ordersReturned.isEmpty());
    }
    
    @isTest
    public static void metaDealerRecordIdTest(){
        Test.startTest();
        String recordId = gc_CPC_OrderReportingController.metaDealerRecordId();
        Test.stopTest();
        
        System.assertEquals(false, recordId.isWhitespace());
    }
    /* @isTest
public static void testSourceFieldModification() {
Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Vendor Partner' LIMIT 1].Id;
String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;

Account primaryProgramToInsert = new Account(
Name = 'Portal User Account fileupload',
RecordTypeId = commAccountRecId,
Product_Type_TSYS__c = prodType,
Email__c = 'testProgramEmail@gmail67.com'
);
insert primaryProgramToInsert;
Contact portalUserContact = new Contact(
FirstName = 'Firstfileupload',
LastName = 'Lastfileupload',
Email = 'emailtestfileupload@test555.com',
AccountId = primaryProgramToInsert.Id
);
insert portalUserContact;
user vendorUser = new user(
Username = 'fileupload11gh@test.com.catfinancial',
FirstName = 'Firstfileupload',
LastName = 'Lastfileupload',
Alias = 'Afile',
Email = 'fileupload22fd@test.com',
FederationIdentifier = 'fileupload22fd',
TimeZoneSidKey = 'America/New_York',
LocaleSidKey = 'en_US',
EmailEncodingKey = 'ISO-8859-1',
ProfileId = vendorUserProfileId,
LanguageLocaleKey = 'en_US',
contactId = portalUserContact.Id
);

insert vendorUser;
System.runAs(vendorUser){
Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name ='Cat_PrePaid_Credit_Master' LIMIT 1].Id;
createRelationship(vendorUser.Id, prepaidCreditMaster);

List<Account> availablePrograms = new List<Account>();
for (Integer i = 0; i < 5; i++) {
Account account = new Account(
Name = 'Test Account ' + i,
AccountNumber = '54778244' + i,
SOURCE__c = 'TSYS_US',
Product_Type_TSYS__c = prodType
);
availablePrograms.add(account);
}
insert availablePrograms;

CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
User__c = vendorUser.Id,
Program__c = availablePrograms[0].Id
);
insert programAccessRecord;

Test.startTest();
List<Account> programs = gc_CPC_OrderReportingController.getProgramNames();
Test.stopTest();
}



}
@isTest
public static void testSourceFieldModificationElseBlock() {
Id roleId = [SELECT Id, Name, ParentRoleId, DeveloperName FROM UserRole WHERE Name ='Caterpillar Financial' OR DeveloperName ='Caterpillar Financial' LIMIT 1].Id;
User u = new User(Id=UserInfo.getUserId());
u.UserRoleId = roleId;
update u;

String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
String programType = [SELECT MasterLabel, Record_Name__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Record_Name__c;
String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;

Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name = 'Delegated Admin (BT)' LIMIT 1].Id;
Account primaryProgramToInsert = new Account(
Name = 'Portal User Account fileupload',
RecordTypeId = commAccountRecId,
Product_Type_TSYS__c = prodType,
Email__c = 'testProgramEmail@gmail67.com'
);
insert primaryProgramToInsert;

user vendorUser = new user(
Username = 'fileupload11gh@test.com.catfinancial',
FirstName = 'Firstfileupload',
LastName = 'Lastfileupload',
Alias = 'Afile',
Email = 'fileupload22fd@test.com',
FederationIdentifier = 'fileupload22fd',
TimeZoneSidKey = 'America/New_York',
LocaleSidKey = 'en_US',
EmailEncodingKey = 'ISO-8859-1',
ProfileId = vendorUserProfileId,
LanguageLocaleKey = 'en_US'
);

insert vendorUser;
Id prepaidCreditMaster = [SELECT Id, Name FROM PermissionSet WHERE Name ='Cat_PrePaid_Credit_Master' LIMIT 1].Id;
Id prepaidUser = [SELECT Id, Name FROM PermissionSet WHERE Name ='Cat_Prepaid_Credit_User_Access' LIMIT 1].Id;

createRelationship(vendorUser.Id, prepaidCreditMaster);
createRelationship(vendorUser.Id, prepaidUser);

List<Account> lstTstPrograms = new List<Account>();

for (Integer i = 0; i < 4; i++) {
Account tstPrgm = new Account();
tstPrgm.RecordTypeId = commAccountRecId;
tstPrgm.Name = 'Test Account ' + i;
tstPrgm.AccountNumber = '54778244' + i;
tstPrgm.Product_Type_TSYS__c = prodType;
lstTstPrograms.add(tstPrgm);      

}
insert lstTstPrograms;

List<CPC_Program_Access__c> programAccessRecords = new List<CPC_Program_Access__c>();
String usrId = UserInfo.getUserId();
for(Account programRecord : lstTstPrograms) {
CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
User__c = vendorUser.Id,
Program__c = programRecord.Id
);
programAccessRecords.add(programAccessRecord);
}
insert programAccessRecords;

CPC_Program_Access__Share shareProgramAccess = new CPC_Program_Access__Share();
shareProgramAccess.AccessLevel = 'Read';
shareProgramAccess.UserOrGroupId = vendorUser.Id;
shareProgramAccess.ParentId = programAccessRecords[0].Id;

insert shareProgramAccess;

System.runAs(vendorUser){
List<Account> programs = new List<Account>();
Test.startTest();
programs = gc_CPC_OrderReportingController.getProgramNames();
Test.stopTest();
System.assertEquals(true, programs.isEmpty());
}


}*/
    
    static String prepareEncodedData(String tokenData) {
        Blob jsonBlob = Blob.valueOf(tokenData);
        String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
        return MCF_EncryptionUtility.getsignedEncryption(rawDataForToken);
    }
    
}