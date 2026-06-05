/*<!--
- @author  CAT FI Perficient
- @date    17 DEC 2020
- @group 
-
- @description
- This is test class used for Pending Transaction Details
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 17 DEC 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@isTest
public class GC_CA_AuthorizationTest {
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct1);
        insert accList; 
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetAuthsByCardURL';
        prop2.Long_Value__c = '/getauthorizationsbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
    }
    
    
    static testMethod void getAccountDataTestCaseOne() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"paymentAuthorizationResp":{"isSuccess":true,"resp":{"authorizations":[{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0Mjo1My4wODAsVElNRUFVVEh8MjE0MjUzMDgw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:53.08-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"},{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0MjoxNi4yNzAsVElNRUFVVEh8MjE0MjE2Mjcw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:16.27-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"}],"identifiers":{"cardLast4":"9260"}},"statusCode":200}}';
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,200));
        try{
            GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData('');
            System.assert(respList==null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountDataTestCaseTwo() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"paymentAuthorizationResp":{"isSuccess":true,"resp":{"authorizations":[{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0Mjo1My4wODAsVElNRUFVVEh8MjE0MjUzMDgw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:53.08-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"},{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0MjoxNi4yNzAsVElNRUFVVEh8MjE0MjE2Mjcw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:16.27-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"}],"identifiers":{"cardLast4":"9260"}},"statusCode":200}}';
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,200));
        GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData(accList[0].id);
        
        Test.stopTest();
        System.assert(respList!=null);
    }
    // for erro code 400
    static testMethod void getAccountDataTestCaseThree() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"paymentAuthorizationResp":{"isSuccess":false,"resp":{"authorizations":[{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0Mjo1My4wODAsVElNRUFVVEh8MjE0MjUzMDgw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:53.08-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"},{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0MjoxNi4yNzAsVElNRUFVVEh8MjE0MjE2Mjcw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:16.27-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"}],"identifiers":{"cardLast4":"9260"}},"statusCode":400}}';
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,400));
        try{
            GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData(accList[0].id);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void getAccountDataTestCaseForError() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,200));
        try{
            GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData(accList[0].id);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountDataTestCaseForErrorNotNull() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"detail":"The content you have sent contains 1 validation errors.","title":"Validation Failed","errors":[{"field":"accountNumber","rejected":"123456789123456789123456789","message":"Value exceeded the maximum length allowed."}],"status":"422"}}';
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,200));
        try{
            GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData(accList[0].id);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountDataTestCaseConstructor() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String authorizationResp='{"paymentAuthorizationResp":{"isSuccess":false,"resp":{"authorizations":[{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0Mjo1My4wODAsVElNRUFVVEh8MjE0MjUzMDgw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:53.08-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"},{"accountCurrencyCode":"USD","amount":{"currencyv":"USD","value":"94.56"},"authorizationId":"REFURUFVVEh8MjAyMS0wMi0yNFQyMTo0MjoxNi4yNzAsVElNRUFVVEh8MjE0MjE2Mjcw","authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST","dateTimev":"2021-02-24T21:42:16.27-05:00","diversionIndicator":"false","merchant":{"categoryCode":"5046"},"meta":{"originalCardNumber":"0846","responseReason":"APPROVED"},"processingInformation":"NORMAL_PROCESSING","response":"APPROVED","status":"AMOUNT_INCLUDED","typev":"PURCHASE"}],"identifiers":{"cardLast4":"9260"}},"statusCode":400}}';
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(authorizationResp,200));
        try{
            GC_CA_Web_GetAuthorizations.GetAuthorizationsResp objRes =new GC_CA_Web_GetAuthorizations.GetAuthorizationsResp();
            GC_CA_Web_GetAuthorizations.AuthMetaItem  objAuthMetaItem =new GC_CA_Web_GetAuthorizations.AuthMetaItem();
            GC_CA_Web_GetAuthorizations.AuthItem objAuthItem  =new GC_CA_Web_GetAuthorizations.AuthItem();
            GC_CA_Web_GetAuthorizations.pageItem objPageItem =new GC_CA_Web_GetAuthorizations.pageItem();
            GC_CA_Web_GetAuthorizations.Identifiers  objIdentifiers =new GC_CA_Web_GetAuthorizations.Identifiers();
            GC_CA_Web_GetAuthorizations.Amount objAmount  =new GC_CA_Web_GetAuthorizations.Amount();
            GC_CA_Web_GetAuthorizations.MerchantItem objMerchantItem  =new GC_CA_Web_GetAuthorizations.MerchantItem();
            GC_CA_Web_GetAuthorizations.MsgSrcItem objMsgSrcItem  =new GC_CA_Web_GetAuthorizations.MsgSrcItem();
            GC_CA_Web_GetAuthorizations.GetAuthorizationsErr objGetAuthorizationsErr  =new GC_CA_Web_GetAuthorizations.GetAuthorizationsErr();
            GC_CA_Web_GetAuthorizations.ErrItem objErrItem  =new GC_CA_Web_GetAuthorizations.ErrItem();
            
            GC_CA_AuthorizationController.WebApiRespWrapper respList =  GC_CA_AuthorizationController.getAuthorizationData(accList[0].id);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
}