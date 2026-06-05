@IsTest
public with sharing class GC_CA_CCA_CancelPaymentHandlerTest {
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        //Invoice Account
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        //Statment Account
        Account acct2 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_136649',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Johan World 2',
            Legal__c=false,
            SIC_Code__c = ''
        );
        Account acct3 = new Account(
            AccountNumber = '86753091175301',
            CCAN__c = '1234478899874561',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_136641',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_MX',
            Name='Johan World 3',
            Legal__c=false,
            SIC_Code__c = ''
        );
        accList.add(acct1);
        accList.add(acct2);
        accList.add(acct3);
        insert accList;
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetPayHistoryByCardURL';
        prop2.Long_Value__c = '/getpaymenthistorybyaccountid';
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_UpdatePmtInfoByConfNumURL';
        prop3.Long_Value__c = '/updatepaymentinfobyconfnum	';
        
        GP_Properties__c prop4 = new GP_Properties__c();
        prop4.Name = 'GC_CA_Web_CancelPaymentURL';
        prop4.Long_Value__c = '/cancelpaymentbyconfnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        propLst.add(prop3);
        propLst.add(prop4);
        insert propLst;
    }
    private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId, Id currentuserId) {
        User runningUser = [
            SELECT Id, ProfileId
            FROM User
            WHERE Id = :currentuserId
            LIMIT 1
        ];
        String currentUserId1=runningUser.Id;
        return new GC_MCF_API_Utility.UserContext(runningUser, null, (String)accountId,null );
    }
    
    @isTest
    static void testHandle_cancelPaymentHandlerSuccess() {
        Account acc = [SELECT Id, SOURCE__c, OwnerId FROM Account LIMIT 1];
        RestRequest req = new RestRequest();
        req.params.put('confirmationNumber', '234-22-55'); 
        
        String mockResponseBody = '{}'; 
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, acc.OwnerId);
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_CancelPaymentHandler.handle(req, context);
        System.assertEquals(GC_MCF_API_Constants.HTTP_204, response.statusCode, 'Should return 204 on success');
        Test.stopTest();
        
    }
    
    
    
    @isTest
    static void testHandle_MissingConfirmationNumber() {
        Account acc = [SELECT Id, OwnerId FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, acc.OwnerId);
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_CancelPaymentHandler.handle(req, context);
        Test.stopTest();
        
        System.assertNotEquals(GC_MCF_API_Constants.HTTP_204, response.statusCode, 'Should not succeed without confirmation number');
    }
    @isTest
    static void testHandle_blankConfirmationNumber() {
        Account acc = [SELECT Id, OwnerId FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.params.put('confirmationNumber', ''); 
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, acc.OwnerId);
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_CancelPaymentHandler.handle(req, context);
        Test.stopTest();
        
        System.assertNotEquals(GC_MCF_API_Constants.HTTP_204, response.statusCode, 'Should not succeed without confirmation number');
    }
    @isTest
    static void testHandle_cancelPaymentHandlerException() {
        Account acc = [SELECT Id, SOURCE__c, OwnerId FROM Account LIMIT 1];
        RestRequest req = new RestRequest();
        req.params.put('confirmationNumber', '234-22-55'); 
        
        String mockResponseBody = '{}'; 
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 204));
        
        GC_MCF_API_Utility.UserContext context = buildUserContext(acc.Id, acc.OwnerId);
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_CancelPaymentHandler.handle(req, context);
        System.assertNotEquals(GC_MCF_API_Constants.HTTP_204, response.statusCode, 'Should not return 204 on failure');
        Test.stopTest();
        
    }
    
}