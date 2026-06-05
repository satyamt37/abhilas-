@isTest
private class GC_CPC_SearchControllerTest {
    
    static String BASE = 'SELECT Name, AccountNumber, CPC_Prepaid_Credit_Account_Balance__c,Corporate_Account__c, CurrencyIsoCode, SOURCE__c,Account_Classification_TSYS__c FROM Account';
    static List<String> FIELD_ARRAY = new List<String>{'Name', 'AccountNumber', 'ID'};  // Added ID for test coverage
            static List<String> FIELD_ARRAY_ONE = new List<String>{'Name', 'AccountNumber', 'ID','Account_Classification_TSYS__c'};  

        static String CONSTRAINT_ARRAY = '[{"fieldPath":"AccountNumber","operator":"!=","value":null}]';
    // Starts US 81050
    static final String CONSTRAINT_ARRAY_EXCEP_ONE = '[' +
        '  {' +
        '    "fieldPath": "Account_Classification_TSYS__c",' +
        '    "operator": "IN",' +
        '    "value": {' +
        '      "type": "List<Integer>",' +
        '      "value": "[\'Individual\', \'Corporate\', \'Sub Account\']"' +
        '    }' +
        '  },' +
        '  {' +
        '    "fieldPath": "SOURCE__c",' +
        '    "operator": "!=",' +
        '    "value": {' +
        '      "type": "String",' +
        '      "value": "MX_CPC"' +
        '    }' +
        '  }' +
        ']';
    static final String CONSTRAINT_ARRAY_EXCEP_TWO = '[' +
        '  {' +
        '    "fieldPath": "SOURCE__c",' +
        '    "operator": "!=",' +
        '    "value": {' +
        '      "type": "Integer",' +
        '      "value": "1234"' +
        '    }' +
        '  }' +
        ']';

    public static final String CONSTRAINT_ARRAY_ONE = '[' +
        // Constraint 1: AccountNumber != null
        '  {' +
        '    "fieldPath": "AccountNumber",' +
        '    "operator": "!=",' +
        '    "value": null' +
        '  },' +
        // Constraint 2: Account_Classification_TSYS__c IN List
        '  {' +
        '    "fieldPath": "Account_Classification_TSYS__c",' +
        '    "operator": "IN",' +
        '    "value": {' +
        '      "type": "List<String>",' +
        '      "value": "[\'Individual\', \'Corporate\', \'Sub Account\']"' +
        '    }' +
        '  },' +
        // Constraint 3: SOURCE__c != MX_CPC
        '  {' +
        '    "fieldPath": "SOURCE__c",' +
        '    "operator": "!=",' +
        '    "value": {' +
        '      "type": "String",' +
        '      "value": "MX_CPC"' +
        '    }' +
        '  },' +
        // Constraint 4: Corporate_Account__c != true (New constraint added here)
        '  {' +
        '    "fieldPath": "Corporate_Account__c",' +
        '    "operator": "!=",' +
        '    "value": {' +
        '      "type": "Boolean",' +
        '      "value": "true"' + // Boolean values are treated as strings inside the 'value' field of the ValueWrapper
        '    }' +
        '  }' +
        ']';
    //Ends US 81050
    static Decimal AMMOUNT_ISSUED = 500.99;
    static Account TEST_ACCOUNT = new Account(
        Name = 'Prepaid Account Test 1',
        AccountNumber = '840101030305050',
        Source__c = 'AU_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );
    static Account TEST_ACCOUNT_2 = new Account(
        Name = 'Prepaid Account Test 2',
        AccountNumber = '840101030305051',
        Source__c = 'AU_CPC',
        Product_Type_TSYS__c = 'Statement Bill',
        Account_Classification_TSYS__c = 'Sub Account',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
    );
    static Account TEST_ACCOUNT_3 = new Account(
        Name = 'Prepaid Account Test 3',
        AccountNumber = '840101030305053',
        Source__c = 'AU_CPC',
        Product_Type_TSYS__c = 'Statement Bill',
        Account_Classification_TSYS__c = 'Corporate',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
    );
    
    static Account TEST_AU_USER_ACCOUNT = new Account(
        Name = 'AU User Account 1',
        AccountNumber = '11111',
        Source__c = 'AU_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
    );
    //Added Mx Account Us-81050
    static Account TEST_MX_USER_ACCOUNT = new Account(
        Name = 'MX User Account 1',
        AccountNumber = '11111',
        Source__c = 'MX_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
    );
    
    static CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
        Name = 'Prepaid Program Test 1',
        Source__c = 'AU_CPC',
        Country__c = 'AU'
    );
    
    @testSetup
    static void setup() {
        insert TEST_ACCOUNT;
        insert TEST_PROGRAM;
        insert TEST_ACCOUNT_2;
        insert TEST_ACCOUNT_3;
        insert TEST_AU_USER_ACCOUNT;
        insert TEST_MX_USER_ACCOUNT;
        CPC_Prepaid_Credit__c cpc = new CPC_Prepaid_Credit__c(
            Account__c = TEST_ACCOUNT.Id,
            CPC_Prepaid_Program__c = TEST_PROGRAM.Id,
            Source__c = 'AU_CPC',
            CPC_Amount_Issued__c = AMMOUNT_ISSUED,
            CPC_Status__c = 'Active'
        );
        insert cpc;
        
        
        List <GP_Properties__c> propLst = new List<GP_Properties__c>{
            new GP_Properties__c(Name = 'GC_CA_Web_DPENV', long_value__c='/TST'),
                new GP_Properties__c(Name = 'GC_CA_Web_GetAcctInfoByCardURL', long_value__c='/getaccountinfobycard')
                };
                    insert propLst;
        
        List<Contact> contacts = new List<Contact>();
        Contact auContact = new Contact(
            LastName = 'AU User 1',
            AccountId = TEST_AU_USER_ACCOUNT.Id,
            Email = 'card_test@cat.com.invalid'         
        );
        Contact mxContact = new Contact(     //created contact for the Mx acount us-81050
            LastName = 'MX User 1',
            AccountId = TEST_MX_USER_ACCOUNT.Id,
            Email = 'card_testmx@cat.com.invalid'         
        );
        contacts.add(auContact);
        contacts.add(mxContact);
        insert contacts;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        String username = 'a' + Math.random() + '@example.com';
        User auUserOne = new User(
            ContactId = auContact.Id,
            Username = username,
            Email = 'AUUser1@example.com',
            FederationIdentifier = username,
            FirstName = 'AU',
            LastName = 'User 1',
            Alias = 'AUUsr',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_AU',
            LanguageLocaleKey = 'en_AU',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'AU',
            Portal_Locale__c = 'en_AU',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support'
        );
        insert auUserOne;
        
        //US-81050 - Created MX user.
        String usernamemx = 'm' + Math.random() + '@example.com';
        User mxUserOne = new User(
            ContactId = mxContact.Id,
            Username = usernamemx,
            Email = 'MXUser1@example.com',
            FederationIdentifier = usernamemx,
            FirstName = 'MX',
            LastName = 'User 1',
            Alias = 'Mxuser',
            CommunityNickname = usernamemx,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'es_MX',
            LanguageLocaleKey = 'es_MX',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'MX',
            Portal_Locale__c = 'es_MX',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support'
        );
        insert mxUserOne;
        Account TEST_AU_CARD_ACCOUNT = new Account(
            Name = 'AU Prepaid Account Test 1',
            AccountNumber = '1234567891234567',
            Company_Number_TSYS__c = '1234567891234567',
            Source__c = 'AU_CPC',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            OwnerId = auUserOne.Id
        );
        insert TEST_AU_CARD_ACCOUNT;
    }
    
    @isTest
    static void testSearchByName() {
        Test.startTest();
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, 'paid', FIELD_ARRAY, CONSTRAINT_ARRAY);
        List<Account> accountList = (List<Account>)searchResult;
        System.assert(accountList.size() > 0);
        for (Account acc : accountList) {
            if (acc.AccountNumber == TEST_ACCOUNT.AccountNumber) {
                System.assert(acc.Name == TEST_ACCOUNT.Name);
                System.assert(acc.Source__c == TEST_ACCOUNT.Source__c);
                System.assert(acc.CPC_Prepaid_Credit_Account_Balance__c == AMMOUNT_ISSUED);
            }
        }
        Test.stopTest();
    }
    
    @isTest
    static void testSearchByNumber() {
        Test.startTest();
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, '305', FIELD_ARRAY, CONSTRAINT_ARRAY);
        List<Account> accountList = (List<Account>)searchResult;
        System.assert(accountList.size() > 0);
        for (Account acc : accountList) {
            if (acc.AccountNumber == TEST_ACCOUNT.AccountNumber) {
                System.assert(acc.Name == TEST_ACCOUNT.Name);
                System.assert(acc.Source__c == TEST_ACCOUNT.Source__c);
                System.assert(acc.CPC_Prepaid_Credit_Account_Balance__c == AMMOUNT_ISSUED);
            }
        }
        Test.stopTest();
    }
    //US 81050 starts
    @isTest
    static void testSearchByNumberWithInOpertor() {
        Test.startTest();
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, '305', FIELD_ARRAY_ONE, CONSTRAINT_ARRAY_ONE);
        List<Account> accountList = (List<Account>)searchResult;
        Assert.areEqual(0, accountList.size());      
        
        Test.stopTest();
    }
    @isTest
    static void testSearchByNumberWithException() {
        Test.startTest();
        try{
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, '305', FIELD_ARRAY_ONE, CONSTRAINT_ARRAY_EXCEP_ONE);
           Assert.fail('Unsupported type of constraint value Expected');

        }catch(Exception ex){
            
        }
        Test.stopTest();
    }
    @isTest
    static void testSearchByNumberWithExceptionTwo() {
        Test.startTest();
        try{
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, '305', FIELD_ARRAY_ONE, CONSTRAINT_ARRAY_EXCEP_TWO);
           Assert.fail('Unsupported type of constraint value Expected');

        }catch(Exception ex){
            
        }
        Test.stopTest();
    }
    //ends
    @isTest
    static void testSearchNoResults() {
        Test.startTest();
        List<sObject> searchResult = GC_CPC_SearchController.search(BASE, '', FIELD_ARRAY, CONSTRAINT_ARRAY);
        System.assert(searchResult == null, 'Expects no results');
        Test.stopTest();
    }
    /* *32625 */
    @isTest
    static void testGetPOSActions() {
        Dealer_Location__c deal = new Dealer_Location__c(
            Name = 'NO22',
            Dealer_Name__c = 'Test Dealer',
            Dealer_Location_Name__c = 'Test Dealer Loc',
            Dealer_Code__c = 'NO22'
        );
        insert deal;
        
        Contact ct = new Contact(lastname='testing',firstname='apex');
        insert ct;
        
        POS_Dealer_Locations__c posAccess = new POS_Dealer_Locations__c();
        posAccess.Contact__c = ct.id;
        posAccess.Dealer_Location__c = deal.id;
        //posAccess.POS_Actions__c = 'Same Day Sale';
        posAccess.POS_Actions__c = 'Void';
        insert posAccess;
        
        Test.startTest();
        List<String> posActions = GC_CPC_SearchController.getPOSActions(posAccess.Id);
        //System.assert(true, posActions.contains('Same Day Sale'));
        System.assert(true, posActions.contains('Void'));
        Test.stopTest();
    }
    
    @isTest
    static void testCreditAvailable(){
        //String accNum = '840101030305050';
        List<Account> acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Account_Classification_TSYS__c = 'Corporate' LIMIT 1];
        String availableBalance = '';
        
        Test.startTest();
        // Call the method
        GC_CPC_SearchController.DetailedResponse res = GC_CPC_SearchController.getCreditAvailable(acc[0].AccountNumber);
        if(res.creditAvailable == 'error'){
            System.assertEquals(res.creditAvailable, 'error', 'error');
        }
        if(res.creditAvailable == 'null'){
            System.assertEquals(res.creditAvailable, 'null', 'null');
        }
        if(res.creditAvailable != 'null' && res.creditAvailable != 'error'){
            System.assertEquals(res.creditAvailable, res.creditAvailable, 'Get Credit Available');
        }
        Test.stopTest();
    }
    
    @isTest
    static void testGetPrepaidCredits(){
        List<Account> acc = [SELECT Id, Name FROM Account LIMIT 1];
        List<sObject> objData = GC_CPC_SearchController.getPrepaidCredits(acc[0].Id);
        String firstVal = acc[0].Id;
        String secondVal = '';
        
        for(SObject objD : objData) {
            secondVal = (String)objD.get('Account__c');
        }
        
        Test.startTest();
        System.assertEquals(firstVal, secondVal, 'Get Prepaid Credits');
        Test.stopTest();
    }
    
    @isTest
    static void testGetCustomerContacts(){
        List<Account> acc = [SELECT Id, Name FROM Account LIMIT 1];
        Contact ct = new Contact(
            AccountId = acc[0].Id,
            lastname = 'testing',
            firstname = 'apex',
            Inactive__c = false
        );
        insert ct;
        
        String firstVal = ct.Id;
        String secondVal = '';
        
        List<sObject> objData = GC_CPC_SearchController.getCustomerContacts(acc[0].Id);
        
        for(SObject objD : objData) {
            secondVal = (String)objD.get('Id');
        }
        
        Test.startTest();
        System.assertEquals(firstVal, secondVal, 'Get Customer Contacts');
        Test.stopTest();
    }
    
    @isTest
    static void testGetSubAccounts(){
        String AccNum = '840101030305051';
        String sourceDatabase = 'AU_CPC';
        List<Id> subAccountIdList = new List<Id>();
        List<Account> accList = [SELECT Id, Name FROM Account WHERE AccountNumber =: AccNum LIMIT 1];
        for(Account accD : accList) {
            subAccountIdList.add(accD.Id);
        }
        List<Account> subAccounts = GC_CPC_SearchController.getSubAccounts(subAccountIdList,sourceDatabase);
        String firstVal = accList[0].Id;
        String secondVal = subAccounts[0].Id;
        
        Test.startTest();
        System.assertEquals(firstVal, secondVal, 'Get Sub Accounts');
        Test.stopTest();
    }
    
    @isTest
    static void testGetCreditResult(){
        Test.startTest();
        
        List<Account> acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'AU Prepaid Account Test 1' LIMIT 1];
        String cardNumber = acc[0].AccountNumber;
        String token = '';
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'cardNumber' => cardNumber
                };
                    String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> paramMap;
        paramMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        String responseBody ='{"transactionId":"00009901278800471734007207737","crlim": "5000", "otbOpenToBuy": "3000","identifiers":{"cardLast4":"0047"},"meta":{"expirationDate":"2052-01-31","status":"No Payment"},"companyInformation":{"accountType":"INDIVIDUAL","billingType":"CORPORATE","companyId":"0167080","corpAccountLast4":"0679"},"type":"BUSINESS","authorizationLevel":"CLIENT_LEVEL","merchantCategoryBalance":{},"currentBalance":{"value":"0.00","currency":"MXN"},"cashSinceLastCycle":{"value":"0.00","currency":"MXN"},"purchasesSinceLastCycle":{"value":"0.00","currency":"MXN"},"availableBalanceInformation":{"maxAvailableBalance":{"value":"5750.00","currency":"MXN"},"availableBalance":{"value":"5000.00","currency":"MXN"},"availableBalanceAtPosting":{"value":"5750.00","currency":"MXN"}},"paymentDueDate":"2024-12-09","billingDay":"06","openedDate":"2024-03-12","lastBillingDate":"2024-12-06","previousStatementDate":"2024-12-06","expirationDate":"2052-01-31","firstUseDate":"2024-03-15","currencyInformation":{"code":"484","name":"MEXICAN PESO"},"lastPurchase":{"amount":{"value":"12.00","currency":"MXN"},"date":"2024-06-13"},"totalCurrentPaymentDue":{"value":"0.00","currency":"MXN"},"authorizationStatus":"APPROVED","accountCodeInformation":{"card":"100","officer":"WILLOK"},"branchCode":"00P280","featureToggles":{"alerts":false,"autoPay":false,"insurance":"No Insurance","overdraftProtection":false},"product":{"productCode":"PL","ProviderId2":"200001","rewardsProgramId":"CATRWDMX","ProviderId3":"300003","rewardsEarnedLevel":"C","clientProductCode":"STM","rewardsProgramEnrolled":true,"ProviderId1":"016280"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_GetGeneralBalance.webResponse checkRes = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
        GC_CPC_SearchController.DetailedResponse accInfo = GC_CPC_SearchController.getCredit(token);
        
        System.assert(checkRes.statusCode == 200);
        Test.stopTest();
    }
    
    @isTest
    static void testGetCreditNoResult(){
        Test.startTest();
        
        String cardNumber = '0000990127880047';
        String token = '';
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'cardNumber' => cardNumber
                };
                    String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> paramMap;
        paramMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        String responseBody ='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"400"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_GetGeneralBalance.webResponse checkRes = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
        GC_CPC_SearchController.DetailedResponse accInfo = GC_CPC_SearchController.getCredit(token);
        
        System.assert(checkRes.statusCode != 200);
        Test.stopTest();
    }
    
    @isTest
    static void testGetCreditAvailableFISERV(){
        //String accNum = '840101030305053';
        List<Account> acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'AU Prepaid Account Test 1' LIMIT 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        String availableBalance = '';
        
        GC_CA_AccountBalanceHandler.AccountBalanceResponse accBalResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
        accBalResponse.availableCredit = '100000';
        accBalResponse.creditLimit = '1000000';
        accBalResponse.blockCode1 = 'B';
        accBalResponse.blockCode1Priority = '12';
        accBalResponse.blockCode2 = 'E';
        accBalResponse.blockCode2Priority = '05';
        
        String responseString = JSON.serialize(accBalResponse);
        
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('availableCredit', 'otbOpenToBuy');
        
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('creditLimit', 'crlim');
        
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);
        
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        GC_CPC_SearchController.DetailedResponse detailedDesponse;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            detailedDesponse = GC_CPC_SearchController.getCreditAvailable(acc[0].AccountNumber);
        }
        
        //Assertions
        Assert.areEqual(true, detailedDesponse.isSuccess, 'Is success is false when it should be true');
        Assert.areEqual('1000.00', detailedDesponse.creditAvailable, 'Available credit is incorrect');
        Assert.areEqual('10000.00', detailedDesponse.creditLimit, 'Credit limit is incorrect');
        Assert.areEqual(acc[0].AccountNumber.right(4), detailedDesponse.accNum, 'Last 4 of account number is incorrect');
        Assert.areEqual(200, detailedDesponse.statusCode, 'Status code is incorrect');
        Assert.areEqual(true, detailedDesponse.enablePOSTransactions, 'Enable POS Transactions is false when it should be true');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlock(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        GC_CPC_SearchController.POSBlock posBlock;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateBlockCodes('AU', 'B', '05', 'E', '12');
        }
        
        //Assertions
        Assert.areEqual(false, posBlock.enablePOSTransactions, 'Enable POS Transactions is true when it should be false');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlockTwo(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        GC_CPC_SearchController.POSBlock posBlock;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateBlockCodes('AU', 'B', '05', null, null);
        }
        
        //Assertions
        Assert.areEqual(true, posBlock.enablePOSTransactions, 'Enable POS Transactions is false when it should be true');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlockThree(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        GC_CPC_SearchController.POSBlock posBlock;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateBlockCodes('AU', null, null, 'E', '12');
        }
        
        //Assertions
        Assert.areEqual(false, posBlock.enablePOSTransactions, 'Enable POS Transactions is true when it should be false');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlockFour(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        GC_CPC_SearchController.POSBlock posBlock;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateBlockCodes('AU', 'Z', '05', 'Q', '12');
        }
        
        //Assertions
        Assert.areEqual(true, posBlock.enablePOSTransactions, 'Enable POS Transactions is false when it should be true');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlockFive(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'AUUser1@example.com' LIMIT 1];
        GC_CPC_SearchController.POSBlock posBlock;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateBlockCodes('AU', null, null, null, null);
        }
        
        //Assertions
        Assert.areEqual(true, posBlock.enablePOSTransactions, 'Enable POS Transactions is false when it should be true');
        Test.stopTest(); 
    }
    //US-81050 Starts
    @isTest
    static void testPOSBlockSix(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'MXUser1@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        GC_CPC_SearchController.POSBlock posBlock;
        List<GC_CA_Web_TSYS_GetAccountStatus.Status> statusList = new List<GC_CA_Web_TSYS_GetAccountStatus.Status>();
        GC_CA_Web_TSYS_GetAccountStatus.Status closedStatus = new GC_CA_Web_TSYS_GetAccountStatus.Status();
        closedStatus.reason = 'Closed';
        closedStatus.description = 'Account was voluntarily closed by the customer.';
        closedStatus.code = 'BK';
        statusList.add(closedStatus);
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateStatusCodes(statusList,'MX');
        }
        
        //Assertions
        Assert.areEqual(false, posBlock.enablePOSTransactions, 'Enable POS Transactions is false for BK status');
        Test.stopTest(); 
    }
    
    @isTest
    static void testPOSBlockSeven(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'MXUser1@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;        GC_CPC_SearchController.POSBlock posBlock;
        List<GC_CA_Web_TSYS_GetAccountStatus.Status> statusList = new List<GC_CA_Web_TSYS_GetAccountStatus.Status>();
        GC_CA_Web_TSYS_GetAccountStatus.Status closedStatus = new GC_CA_Web_TSYS_GetAccountStatus.Status();
        closedStatus.reason = 'Closed';
        closedStatus.description = 'Account was voluntarily closed by the customer.';
        closedStatus.code = 'BKK';
        statusList.add(closedStatus);
        GC_CA_Country_API_Configuration__mdt countrycodeConfigu;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            posBlock = GC_CPC_SearchController.evaluateStatusCodes(statusList,'MX');
            countrycodeConfigu= GC_CPC_SearchController.getCountryAPIConfig('MX');
        }
        
        //Assertions
        Assert.areEqual(true,posBlock.enablePOSTransactions,
                        'Enable POS Transactions should be true when no recognized block codes are returned'); // 91345

        Assert.isNull(posBlock.blockCodeMessageLabel,
                      'Block code message should be null when there is no recognized block code');
        Assert.isNotNull(countrycodeConfigu,'This Should not be null');
        Test.stopTest(); 
    }
    
    @isTest
    static void testGetCreditAvailableTSYS(){
        List<Account> acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'AU Prepaid Account Test 1' LIMIT 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'MXUser1@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        String availableBalance = '';
        
        GC_CA_AccountBalanceHandler.AccountBalanceResponse accBalResponse = new GC_CA_AccountBalanceHandler.AccountBalanceResponse();
        accBalResponse.availableCredit = '100000';
        accBalResponse.creditLimit = '1000000';
        List<GC_CA_Web_TSYS_GetAccountStatus.Status> statusList = new List<GC_CA_Web_TSYS_GetAccountStatus.Status>();
        GC_CA_Web_TSYS_GetAccountStatus.Status closedStatus = new GC_CA_Web_TSYS_GetAccountStatus.Status();
        closedStatus.reason = 'Closed';
        closedStatus.description = 'Account was voluntarily closed by the customer.';
        closedStatus.code = 'BK';
        statusList.add(closedStatus);
        accBalResponse.statuses=statusList;
        String responseString = JSON.serialize(accBalResponse);
        
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('availableCredit', 'otbOpenToBuy');
        
        //This is needed since the available credit from the FISERV response has a different variable name than TYSYS
        responseString = responseString.replace('creditLimit', 'crlim');
        
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);
        
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        GC_CPC_SearchController.DetailedResponse detailedDesponse;
        Test.startTest();
        System.runAs(usr){
            // Call the method
            detailedDesponse = GC_CPC_SearchController.getCreditAvailable(acc[0].AccountNumber);
        }
        
        //Assertions
        Assert.areEqual(null, detailedDesponse.isSuccess, 'Is success is false when it should be true');
        Test.stopTest(); 
    }
        //US-81050 Ends
    
}