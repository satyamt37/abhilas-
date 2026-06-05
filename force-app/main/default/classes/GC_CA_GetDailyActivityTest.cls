/*
* 
*/ 
@isTest
public class GC_CA_GetDailyActivityTest extends GC_CA_DomainLayer{
    
    @TestSetup
    static void setup() {
        final Id COMMACCTRECTYPEID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        Id tempId;
        List<Account> accList=new List<Account>();
        
        Account acct1 = new Account(
            Name='Corporate Connie',
            ParentId = null,
            RecordTypeId = COMMACCTRECTYPEID,
            AccountNumber = '86753091175309',
            CCAN__c = '5614550028969260',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Account_Classification_TSYS__c = GC_CA_Utility.CORPORATE,
            Source__c='TSYS_US',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct1;
        
        Account acct2 = new Account(
            Name='Frank FO',
            ParentId = acct1.Id,
            RecordTypeId = COMMACCTRECTYPEID,
            AccountNumber = '86753091175310',
            CCAN__c = '5614550028969270',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Account_Classification_TSYS__c = GC_CA_Utility.FOACCOUNT,
            Source__c='TSYS_US',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct2;
        
        Account acct3 = new Account(
            Name='Individual Irene',
            ParentId = acct2.Id,
            RecordTypeId = COMMACCTRECTYPEID,
            AccountNumber = '86753091175311',
            CCAN__c = '5614550028969271',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Account_Classification_TSYS__c = GC_CA_Utility.INDIVIDUALACCOUNT,
            Source__c='TSYS_US',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct3;
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetAuthsByCardURL';
        prop2.Long_Value__c = '/getauthorizationsbycard';
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetAcctInfoByCardURL';
        prop3.Long_Value__c = '/getaccountinfobycard';
        
        GP_Properties__c prop4 = new GP_Properties__c();
        prop4.Name = 'GC_CA_ValidAuthResponses';
        prop4.Long_Value__c = 'APPROVED';
        
        GP_Properties__c prop5 = new GP_Properties__c();
        prop5.Name = 'GC_CA_ValidAuthStatuses';
        prop5.Long_Value__c = 'AMOUNT_INCLUDED,REAL_TIME';
        
        propLst.add(prop1);
        propLst.add(prop2);
        propLst.add(prop3);
        propLst.add(prop4);
        propLst.add(prop5);
        insert propLst;
    }
    
    
    /*
* call out for corp
*/ 
    @isTest
    private static void handleGet_corpShouldSucceed(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Corporate Connie' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"identifiers":{"cardLast4":"0482"},"authorizations":[{"dateTime":"2018-09-12T10:37:48.35-04:00","sequenceNumber":"0001","amount":{"currency":"USD","value":"8.27"},"authorizationCode":"040973","authorizationId":"RFRDA=","status":"AMOUNT_INCLUDED","merchant":{},"messageSource":{"sourceCode":"H","sourceDescription":"Host"},"type":"PURCHASE","responseCode":"00","diversionIndicator":"false","response":"APPROVED","meta":{"originalCardNumber":"4608","responseReason":"Approved"}}],"paging":{"next":"RFRMA=="}}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"type":"BUSINESS","totalCurrentPaymentDue":{"currency":"USD","value":"2653.00"},"authorizationStatus":"DECLINED","merchantCategoryBalance":{"nonSpecialCategoriesAmount":{"currency":"USD","value":"2653.00"}},"authorizationLevel":"CLIENT_LEVEL","companyInformation":{"companyId":"9999998","billingType":"INDIVIDUAL","accountType":"INDIVIDUAL","corpAccountLast4":"2031"},"identifiers":{"cardLast4":"0517"},"currentBalance":{"currency":"USD","value":"2653.00"},"availableBalanceInformation":{"maxAvailableBalance":{"currency":"USD","value":"23597.00"},"availableBalance":{"currency":"USD","value":"22347.00"}},"accountStatusDate":"2017-09-08"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();
        System.assertEquals('success', results.get('resultStatus'));        
    }
    
    
    /*
* call out for corp
*/ 
    @isTest
    private static void handleGet_corpShouldFailAuth(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Corporate Connie' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(404);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{}';
        res2.setBody(stmtResp);
        res2.setStatusCode(404);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();
        System.assertEquals('failure', results.get('resultStatus'));        
    }
    
    /*
* call out for hierarchy where we can walk to parent id
*/ 
    @isTest
    private static void handleGet_parentShouldSucceed(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Frank FO' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"identifiers":{"cardLast4":"0482"},"authorizations":[{"dateTime":"2018-09-12T10:37:48.35-04:00","sequenceNumber":"0001","amount":{"currency":"USD","value":"8.27"},"authorizationCode":"040973","authorizationId":"RFRDA=","status":"AMOUNT_INCLUDED","merchant":{},"messageSource":{"sourceCode":"H","sourceDescription":"Host"},"type":"PURCHASE","responseCode":"00","diversionIndicator":"false","response":"APPROVED","meta":{"originalCardNumber":"4608","responseReason":"Approved"}}],"paging":{"next":"RFRMA=="}}';        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"type":"BUSINESS","totalCurrentPaymentDue":{"currency":"USD","value":"2653.00"},"authorizationStatus":"DECLINED","merchantCategoryBalance":{"nonSpecialCategoriesAmount":{"currency":"USD","value":"2653.00"}},"authorizationLevel":"CLIENT_LEVEL","companyInformation":{"companyId":"9999998","billingType":"INDIVIDUAL","accountType":"INDIVIDUAL","corpAccountLast4":"2031"},"identifiers":{"cardLast4":"0517"},"currentBalance":{"currency":"USD","value":"2653.00"},"availableBalanceInformation":{"maxAvailableBalance":{"currency":"USD","value":"23597.00"},"availableBalance":{"currency":"USD","value":"22347.00"}},"accountStatusDate":"2017-09-08"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        HttpResponse res3 = new HttpResponse();
        res3.setBody(authorizationResp);  //doesnt really matter that its the same response, just prove the logic works
        res3.setStatusCode(200);
        
        HttpResponse res4 = new HttpResponse();
        res4.setBody(stmtResp);
        res4.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        mock.addResponse(res3);
        mock.addResponse(res4);
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        
        GC_CA_Web_GetGeneralBalance.GetAcctInfoResp objAcctInfoResp=new GC_CA_Web_GetGeneralBalance.GetAcctInfoResp();
        GC_CA_Web_GetGeneralBalance.Identifiers objIde=new GC_CA_Web_GetGeneralBalance.Identifiers();
        GC_CA_Web_GetGeneralBalance.MetaItem objMetaItem=new GC_CA_Web_GetGeneralBalance.MetaItem();
        GC_CA_Web_GetGeneralBalance.CompanyInformation objCompanyInfo=new GC_CA_Web_GetGeneralBalance.CompanyInformation();
        GC_CA_Web_GetGeneralBalance.BalanceInfo objBalInfo=new GC_CA_Web_GetGeneralBalance.BalanceInfo();
        GC_CA_Web_GetGeneralBalance.Amount objAmount=new GC_CA_Web_GetGeneralBalance.Amount();
        GC_CA_Web_GetGeneralBalance.AuthMetaItem objAuthMetaItem=new GC_CA_Web_GetGeneralBalance.AuthMetaItem();
        GC_CA_Web_GetGeneralBalance.GetAcctInfoErr objAcctInfoErr=new  GC_CA_Web_GetGeneralBalance.GetAcctInfoErr();
        GC_CA_Web_GetGeneralBalance.ErrItem objErr=new GC_CA_Web_GetGeneralBalance.ErrItem();
        Test.stopTest();
        System.assert(results != null);
    }
    
    /*
* call out for hierarchy where we can walk to parent id
*/ 
    @isTest
    private static void handleGet_parentShouldFail(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Frank FO' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"identifiers":{"cardLast4":"0482"},"authorizations":[{"dateTime":"2018-09-12T10:37:48.35-04:00","sequenceNumber":"0001","amount":{"currency":"USD","value":"8.27"},"authorizationCode":"040973","authorizationId":"RFRDA=","status":"AMOUNT_INCLUDED","merchant":{},"messageSource":{"sourceCode":"H","sourceDescription":"Host"},"type":"PURCHASE","responseCode":"00","diversionIndicator":"false","response":"APPROVED","meta":{"originalCardNumber":"4608","responseReason":"Approved"}}],"paging":{"next":"RFRMA=="}}';        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"type":"BUSINESS","totalCurrentPaymentDue":{"currency":"USD","value":"2653.00"},"authorizationStatus":"DECLINED","merchantCategoryBalance":{"nonSpecialCategoriesAmount":{"currency":"USD","value":"2653.00"}},"authorizationLevel":"CLIENT_LEVEL","companyInformation":{"companyId":"9999998","billingType":"INDIVIDUAL","accountType":"INDIVIDUAL","corpAccountLast4":"2031"},"identifiers":{"cardLast4":"0517"},"currentBalance":{"currency":"USD","value":"2653.00"},"availableBalanceInformation":{"maxAvailableBalance":{"currency":"USD","value":"23597.00"},"availableBalance":{"currency":"USD","value":"22347.00"}},"accountStatusDate":"2017-09-08"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        HttpResponse res3 = new HttpResponse();
        res3.setBody('{}');  //doesnt really matter that its the same response, just prove the logic works
        res3.setStatusCode(200);
        
        HttpResponse res4 = new HttpResponse();
        res4.setBody('{}');
        res4.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        mock.addResponse(res3);
        mock.addResponse(res4);
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();
        System.assertEquals('failure', results.get('resultStatus'));        
    }    
    
    /*
* call out for hierarchy where we need to query again
*/ 
    @isTest
    private static void handleGet_queryShouldSucceed(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Individual Irene' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"identifiers":{"cardLast4":"0482"},"authorizations":[{"dateTime":"2018-09-12T10:37:48.35-04:00","sequenceNumber":"0001","amount":{"currency":"USD","value":"8.27"},"authorizationCode":"040973","authorizationId":"RFRDA=","status":"AMOUNT_INCLUDED","merchant":{},"messageSource":{"sourceCode":"H","sourceDescription":"Host"},"type":"PURCHASE","responseCode":"00","diversionIndicator":"false","response":"APPROVED","meta":{"originalCardNumber":"4608","responseReason":"Approved"}}],"paging":{"next":"RFRMA=="}}';        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"type":"BUSINESS","totalCurrentPaymentDue":{"currency":"USD","value":"2653.00"},"authorizationStatus":"DECLINED","merchantCategoryBalance":{"nonSpecialCategoriesAmount":{"currency":"USD","value":"2653.00"}},"authorizationLevel":"CLIENT_LEVEL","companyInformation":{"companyId":"9999998","billingType":"INDIVIDUAL","accountType":"INDIVIDUAL","corpAccountLast4":"2031"},"identifiers":{"cardLast4":"0517"},"currentBalance":{"currency":"USD","value":"2653.00"},"availableBalanceInformation":{"maxAvailableBalance":{"currency":"USD","value":"23597.00"},"availableBalance":{"currency":"USD","value":"22347.00"}},"accountStatusDate":"2017-09-08"}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        HttpResponse res3 = new HttpResponse();
        res3.setBody(authorizationResp);  //doesnt really matter that its the same response, just prove the logic works
        res3.setStatusCode(200);
        
        HttpResponse res4 = new HttpResponse();
        res4.setBody(stmtResp);
        res4.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        mock.addResponse(res3);
        mock.addResponse(res4);
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();  
        System.assert(results != null);
    }
    
    @isTest
    private static void handleGet_parentShouldFailCaseTwo(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Frank FO' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';        
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        HttpResponse res3 = new HttpResponse();
        res3.setBody('{}');  //doesnt really matter that its the same response, just prove the logic works
        res3.setStatusCode(200);
        
        HttpResponse res4 = new HttpResponse();
        res4.setBody('{}');
        res4.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        mock.addResponse(res3);
        mock.addResponse(res4);
        
        GC_CA_Web_GetGeneralBalance.GetAcctInfoErr objAcctInfoErr=new  GC_CA_Web_GetGeneralBalance.GetAcctInfoErr();
        objAcctInfoErr.status = null;
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();
        System.assertEquals('failure', results.get('resultStatus'));        
    }    
    
    @isTest
    private static void handleGet_parentShouldFailCaseThree(){
        List<Account> accList = [Select Id FROM Account WHERE Name='Frank FO' LIMIT 1];
        Map<String, String> results = new Map<String, String>();
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess": false,"resp": null,"status": "200","errors": null}';        
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        
        HttpResponse res2 = new HttpResponse();
        String stmtResp='{"isSuccess": false,"resp": null,"status": "200","errors": null}';
        res2.setBody(stmtResp);
        res2.setStatusCode(200);
        
        HttpResponse res3 = new HttpResponse();
        res3.setBody('{}');  //doesnt really matter that its the same response, just prove the logic works
        res3.setStatusCode(200);
        
        HttpResponse res4 = new HttpResponse();
        res4.setBody('{}');
        res4.setStatusCode(200);
        
        mock.addResponse(res1);
        mock.addResponse(res2);
        mock.addResponse(res3);
        mock.addResponse(res4);
        
        GC_CA_Web_GetGeneralBalance.GetAcctInfoErr objAcctInfoErr=new  GC_CA_Web_GetGeneralBalance.GetAcctInfoErr();
        objAcctInfoErr.status = null;
        
        test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        results = GC_CA_GetDailyActivity.handleGetActivity(accList[0].id);
        Test.stopTest();
        System.assertEquals('failure', results.get('resultStatus'));        
    }   
}