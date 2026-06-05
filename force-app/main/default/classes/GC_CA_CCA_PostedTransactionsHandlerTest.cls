/**
*  Created By      :   Dimpy Rangari
*  Created Date    :   Feb 2026
*  @description    :   This is the test class for GC_CA_CCA_PostedTransactionsHandler
******************************************************************************
* Date             Developer                               Description       
******************************************************************************
* FEB 2026      CAT FI Perficient (Dimpy Rangari)       Initial Creation
**/
@isTest
public class GC_CA_CCA_PostedTransactionsHandlerTest {
    
    @TestSetup
    static void setupTestData() {
        
        Account mexicoUserAccount = GC_TestUtil.createUserAccount('mxnUserAccount', '54545');
        Contact mxCustomerContact = GC_TestUtil.createUserContact('Customer', 'Mexico', mexicoUserAccount.Id, 'mexico_customer_test@cat.com.invalid');
        User mexicoCustomerUser = GC_TestUtil.createCustomerUser(mxCustomerContact, 'es_MX', 'MX');
        Account mxCardAccount = GC_TestUtil.createCardAccount('customerAccountMX', '12345', 'Commercial_Account_Type', 'MX', '12345', mexicoCustomerUser.Id);
        TA_Country__c countryMX = GC_TestUtil.createTestCountry('Mexico', 'MX', 'MXN');
        countryMX.TSYS_Transaction_SourceDB__c = '123';
        update countryMX;
        
        
        //Test Countries
        List<TA_Country__c> countryList = new List<TA_Country__c>();
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'AUD', CPC_POS_Currency_Code__c = 'AUD', GP_Currency_Code__c = 'AUD', Country_Code__c = 'AU', TSYS_Transaction_SourceDB__c = '');
        
        TA_Country__c testCountry1 = new TA_Country__c(CurrencyIsoCode = 'USD', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'USD', Country_Code__c = 'US', TSYS_Transaction_SourceDB__c = '1053');
        countryList.add(testCountry);
        countryList.add(testCountry1);
        insert countryList;
        
    }
    
    @IsTest
    static void testSuccess() {
        
        String filterDate='{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        TA_Country__c testCountry = [SELECT ID, Country_Code__c,TSYS_Transaction_SourceDB__c,GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'MX']; 
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        String mockres =  '{"TransactionsByRangeList": { "results": [ { "accountName": "BAKER AND SON TREE SERVI", "accountNumber": "5614550027840330", "amount": 3.01, "debitCreditIndicator": "D" } ] } }';
        
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockres, 200));
        
        Test.startTest();
        System.runAs(usr){
            try{
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
                GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PostedTransactionsHandler.handle(new RestRequest(), buildUserContext(accountOne.Id, testCountry));   
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accountOne.Id,filterDate, null);
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug('exception 68' + e.getStackTraceString());
                
            }
        }
        
        Test.stopTest();
    }
    
    private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId, TA_Country__c testCountry) {
        User runningUser = [
            SELECT Id, ProfileId, Portal_Country__c
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        
        return new GC_MCF_API_Utility.UserContext(runningUser, testCountry, (String)accountId, null);
    }
    
    
    @isTest
    static void testHandle_InsufficientAccess_Returns403() {
        RestRequest req = new RestRequest();
        TA_Country__c testCountry = [SELECT ID, Country_Code__c,TSYS_Transaction_SourceDB__c,GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'MX'];
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        GC_MCF_API_Utility.UserContext context = buildUserContext(null,testCountry); // blank accountId => hasRecordAccess false
        System.runAs(usr){
            
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PostedTransactionsHandler.handle(new RestRequest(), context);
            System.assertEquals(GC_MCF_API_Constants.HTTP_403, response.statusCode);
            
            GC_MCF_API_Utility.ErrorResponse err = (GC_MCF_API_Utility.ErrorResponse) JSON.deserialize(response.body, GC_MCF_API_Utility.ErrorResponse.class);
            System.assertEquals(GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS, err.description);
        }
    }
    
    @isTest
    static void testHandle_EmptyTrx_Returns500() {
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
        TA_Country__c testCountry = [SELECT ID, Country_Code__c,TSYS_Transaction_SourceDB__c,GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'MX'];
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        // Empty list will cause an exception at paymentHistory[0] and should be caught as 500.
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator('{"results":[]}', 200));
        
        Test.startTest();
        System.runAs(usr){
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PostedTransactionsHandler.handle(new RestRequest(), buildUserContext(accountOne.Id,testCountry));
            System.assertEquals(GC_MCF_API_Constants.HTTP_500, response.statusCode);
        }
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testexception() {
        TA_Country__c testCountry = [SELECT ID, Country_Code__c,TSYS_Transaction_SourceDB__c,GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'AU'];
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
        
        String mockRes =  '{"TransactionsByRangeList": { "results": [ { "accountName": "BAKER AND SON TREE SERVI", "accountNumber": "5614550027840330", "amount": 3.01, "debitCreditIndicator": "D" } ] } }';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockRes, 200));
        
        Test.startTest();
        System.runAs(usr){
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PostedTransactionsHandler.handle(new RestRequest(),buildUserContext(accountOne.Id, testCountry));
            System.assertNotEquals(null, response);
        }
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testAdditionalerror() {
        TA_Country__c testCountry = [SELECT ID, Country_Code__c,TSYS_Transaction_SourceDB__c,GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = 'US'];
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
        String errorRes = '{"DWHResponse": { "errorCode": "ERR001", "errorMessage": "Invalid account number", "errorSeverity": "HIGH" } }';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(errorRes, 200));
        
        Test.startTest();
        System.runAs(usr){
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PostedTransactionsHandler.handle(new RestRequest(),buildUserContext(accountOne.Id, testCountry));
            Assert.isTrue(response!=null);
        }
        Test.stopTest();
    }
    
}