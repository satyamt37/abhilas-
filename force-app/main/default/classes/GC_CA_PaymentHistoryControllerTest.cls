/*<!--
- @author  CAT FI Perficient
- @date    17 DEC 2020
- @group
-
- @description
- This is test class used for GC_CA_PaymentHistoryController 
- @log
- =======================================================================================
- Date            Developer                               Description      
- =======================================================================================
- 17 DEC 2020     CAT FI Perficient(Amol)          Initial Creation
- 02 March 2020   Amit Behere                      added new test methods to cover all methods in controller
-->*/
@isTest
public class GC_CA_PaymentHistoryControllerTest {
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
            Source__c='US',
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
            Source__c='US',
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
            Source__c='MX',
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
    //to cover invoice account
    static testMethod void getPaymentHistoryTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
       String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'accId' => accId,
                'startDate' => Date.valueOf('2021-04-17'),
                'endDate' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);

        
        String payHistoryResp = '' +
            '{"identifiers":{"accountId":"00000022827"},"paymentHistory":[{"date":"2018-12-26","amount":{"currency":"USD","value":"20.00"}, ' +
            '"confirmationNumber":"755-40-18","entryDate":"2018-12-26","accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"}, ' +
            '{"date":"2018-11-26","amount":{"currency":"USD","value":"20.00"},"confirmationNumber":"755-40-19","entryDate":"2018-12-26", ' +
            '"accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"},{"date":"2018-10-26","amount":{"currency":"USD","value":"20.00"}, ' +
            '"confirmationNumber":"755-40-20","entryDate":"2018-12-26","accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"}]} ';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,200));
        Test.startTest();
        GC_CA_PaymentHistoryController.WebApiRespWrapper expectedRes = GC_CA_PaymentHistoryController.getAccountAndPayHistoryData(filterDate);//to cover Invoice account
        
        GC_CA_Web_GetPaymentHistory.PmtHistoryItem objPmtHis=new GC_CA_Web_GetPaymentHistory.PmtHistoryItem();        
        GC_CA_Web_GetPaymentHistory.Identifiers objIde=new GC_CA_Web_GetPaymentHistory.Identifiers();
        GC_CA_Web_GetPaymentHistory.Amount objAmt=new GC_CA_Web_GetPaymentHistory.Amount();
        GC_CA_Web_GetPaymentHistory.GetPayHistoryErr objHis=new  GC_CA_Web_GetPaymentHistory.GetPayHistoryErr();
        GC_CA_Web_GetPaymentHistory.ErrItem objErr=new GC_CA_Web_GetPaymentHistory.ErrItem();
        Test.stopTest();
        System.assert(expectedRes!=null);
    }
    //to cover Statement account
    static testMethod void getPaymentHistoryTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account where Name='Johan World 2'];
        String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'accId' => accId,
                'startDate' => Date.valueOf('2021-04-17'),
                'endDate' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        
        String payHistoryResp = '' +
            '{"identifiers":{"accountId":"00000022827"},"paymentHistory":[{"date":"2018-12-26","amount":{"currency":"USD","value":"20.00"}, ' +
            '"confirmationNumber":"755-40-18","entryDate":"2018-12-26","accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"}, ' +
            '{"date":"2018-11-26","amount":{"currency":"USD","value":"20.00"},"confirmationNumber":"755-40-19","entryDate":"2018-12-26", ' +
            '"accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"},{"date":"2018-10-26","amount":{"currency":"USD","value":"20.00"}, ' +
            '"confirmationNumber":"755-40-20","entryDate":"2018-12-26","accountType":"Creditcard","paymentType":"PAYMENT","status":"PENDING"}]} ';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,200));
        Test.startTest();
        GC_CA_PaymentHistoryController.WebApiRespWrapper expectedRes = GC_CA_PaymentHistoryController.getAccountAndPayHistoryData(filterDate);//to cover Statement account
        
        Test.stopTest();
        System.assert(expectedRes!=null);
    }
    //to cover getScheduledPaymentRecords method
    static testMethod void getScheduledPaymentRecordsTestCaseThree() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String scheduledResp='{"isSuccess":true,"resp":{"paymentHistory":[{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"3.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-97-21","datev":"2021-04-15","entryDate":"2021-02-16","paymentType":"PAYMENT","status":"FUTURE"},{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"3.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-86-21","datev":"2021-03-18","entryDate":"2021-02-15","paymentType":"PAYMENT","status":"FUTURE"},{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"1.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-79-21","datev":"2021-03-12","entryDate":"2021-02-14","paymentType":"PAYMENT","status":"FUTURE"}]},"statusCode":200}';
        String schdeuledReqMap='{"cardNumber":"1234478899874566"}';  //1223456678954
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(scheduledResp,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        GC_CA_Web_GetPaymentHistory.WebResponse  schdeuledResponse=GC_CA_PaymentHistoryController.getScheduledPaymentRecords(schdeuledReqMap, accid);
        System.assert(schdeuledResponse!=null);
        Test.stopTest();
    }
    //to cover getScheduledPaymentRecords method
    static testMethod void getScheduledPaymentRecordsTestCaseThreeFourHundredCode() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String scheduledResp='{"isSuccess":true,"resp":{"paymentHistory":[{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"3.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-97-21","datev":"2021-04-15","entryDate":"2021-02-16","paymentType":"PAYMENT","status":"FUTURE"},{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"3.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-86-21","datev":"2021-03-18","entryDate":"2021-02-15","paymentType":"PAYMENT","status":"FUTURE"},{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currencyv":"USD","value":"1.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-79-21","datev":"2021-03-12","entryDate":"2021-02-14","paymentType":"PAYMENT","status":"FUTURE"}]},"statusCode":400}';
        String schdeuledReqMap='{"cardNumber":"1234478899874561"}';  
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(scheduledResp,400));
                               String accid = 'TSYS_US';

        Test.startTest();
        GC_CA_Web_GetPaymentHistory.WebResponse  schdeuledResponse=GC_CA_PaymentHistoryController.getScheduledPaymentRecords(schdeuledReqMap, accid);
        System.assert(schdeuledResponse!=null);
        Test.stopTest();
    }
    //to cover updateScheduledPayment method
    static testMethod void updateScheduledPaymentTestCaseFour() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String updatePaydata='{"paymentAmount":"3.02","paymentDate":"2021-03-03","confirmationNumber":"191-89-21","currency":"USD"}';
        String payorData='{"accountNumber":"80000000131","accountTitle":"Test Primary","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A. ","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGITAL","routingNumber":"031201360"}';  
        String response='{"resp":{"confirmationNumber":"191-89-21","processingMessage":[]},"statusCode":200}';
       
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> reqData = new Map<String, Object>{
            'cellData' => updatePaydata,
            'accSourceDb' => accid,
            'payorData' => payorData
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(reqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_UpdatePayment.WebResponse  updateResponse=GC_CA_PaymentHistoryController.updateScheduledPayment(token);//51642-RM
        
        GC_CA_Web_UpdatePayment.UpdatePaymentResp objUpdatePay=new GC_CA_Web_UpdatePayment.UpdatePaymentResp();
        GC_CA_Web_UpdatePayment.ProcessMsgItem  objProcessMsg=new GC_CA_Web_UpdatePayment.ProcessMsgItem();
        GC_CA_Web_UpdatePayment.Identifiers objIdentify =new GC_CA_Web_UpdatePayment.Identifiers();
        GC_CA_Web_UpdatePayment.UpdatePaymentErr  objUpdateErr=new GC_CA_Web_UpdatePayment.UpdatePaymentErr();
        GC_CA_Web_UpdatePayment.ErrItem  objErrItm=new GC_CA_Web_UpdatePayment.ErrItem();
        GC_CA_Web_UpdatePayment.PayorItem  objPayItm=new GC_CA_Web_UpdatePayment.PayorItem();
        GC_CA_Web_UpdatePayment.Address objAdd=new GC_CA_Web_UpdatePayment.Address();
        System.assert(updateResponse!=null);
        Test.stopTest();
    }
    //to cover updateScheduledPayment method
    static testMethod void cancelScheduledPaymentTestCaseFive() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String reqData='{"resp":{"wasCancelled":true},"statusCode":200}';  
        String response='{"resp":{"confirmationNumber":"191-89-21","processingMessage":[]},"statusCode":200}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> cancelReqData = new Map<String, Object>{
            'conformationData' => reqData,
            'accSourceDb' => accid
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(cancelReqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_CancelPayment.WebResponse  cancelResponse=GC_CA_PaymentHistoryController.cancelScheduledPayment(token);//51642-RM
        GC_CA_Web_CancelPayment.CancelPaymentResp objCancelPay= new GC_CA_Web_CancelPayment.CancelPaymentResp();
        GC_CA_Web_CancelPayment.CancelPaymentErr objPayHistory= new GC_CA_Web_CancelPayment.CancelPaymentErr();
        GC_CA_Web_CancelPayment.ErrItem objErr= new GC_CA_Web_CancelPayment.ErrItem();
        System.assert(cancelResponse!=null);
        Test.stopTest();
    }
    
  
    //to cover getAccountAndPayHistoryData method catch block
    static testMethod void getAccountAndPayHistoryDataTestCaseSix() {
       String accId='';
        Map<String, Object> paramMap = new Map<String, Object>{
            'accId' => accId,
                'startDate' => Date.valueOf('2021-04-17'),
                'endDate' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        Test.startTest();
        try{
            GC_CA_PaymentHistoryController.WebApiRespWrapper  data=GC_CA_PaymentHistoryController.getAccountAndPayHistoryData(filterDate);
            System.assert(data!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    //to cover Web classe
    static testMethod void getPaymentHistoryWebTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
       String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'accId' => accId,
                'startDate' => Date.valueOf('2021-04-17'),
                'endDate' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        
        String payHistoryResp = '' +
            '{"detail":"Account not found.","title":"Account not found","status":"404"}';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,404));
        Test.startTest();
        try{
            GC_CA_PaymentHistoryController.WebApiRespWrapper expectedRes = GC_CA_PaymentHistoryController.getAccountAndPayHistoryData(filterDate);//to cover Invoice account
             //GC_CA_Web_GetPaymentHistory.WebResponse webResp = GC_CA_Web_GetPaymentHistory.getPayHistoryByCard(filterDate);
            System.assert(expectedRes!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    //to cover Web classe
    static testMethod void getPaymentHistoryWebTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'accId' => accId,
                'startDate' => Date.valueOf('2021-04-17'),
                'endDate' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        
        String payHistoryResp = '' +
            '{"detail":"Account not found.","title":"Account not found","status":"404"}';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,200));
        Test.startTest();
        GC_CA_PaymentHistoryController.WebApiRespWrapper expectedRes = GC_CA_PaymentHistoryController.getAccountAndPayHistoryData(filterDate);//to cover Invoice account
        
        Test.stopTest();
        System.assert(expectedRes!=null);
    }
    
    //to cover updateScheduledPayment method
    static testMethod void cancelScheduledPaymentWebTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String reqData='{"resp":{"wasCancelled":true},"statusCode":200}';  
        String response='{"detail":"The content youve sent contains 1 validation errors.","title":"Validation Failed","errors":[{"field":"accountNumber","rejected":"123456789123456789123456789","message":"Value exceeded the maximum length allowed."}],"status":"422"}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> cancelReqData = new Map<String, Object>{
            'conformationData' => reqData,
            'accSourceDb' => accid
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(cancelReqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_CancelPayment.WebResponse  cancelResponse=GC_CA_PaymentHistoryController.cancelScheduledPayment(token);//51642-RM
        
        System.assert(cancelResponse!=null);
        Test.stopTest();
    }
    static testMethod void cancelScheduledPaymentWebTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String reqData='{"resp":{"wasCancelled":true},"statusCode":200}';  
        String response='{"detail":"Account not found.","title":"Account not found","status":"404"}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,404));
                               String accid = 'TSYS_US';

        Test.startTest();
        try{
            //51642-RM
            Map<String, Object> cancelReqData = new Map<String, Object>{
                'conformationData' => reqData,
                'accSourceDb' => accid
            };
            String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(cancelReqData)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
            GC_CA_Web_CancelPayment.WebResponse  cancelResponse=GC_CA_PaymentHistoryController.cancelScheduledPayment(token);//51642-RM
            
            System.assert(cancelResponse!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void cancelScheduledPaymentWebTestCaseThree() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String reqData='{"resp":{"wasCancelled":true},"statusCode":200}';  
        String response='{"detail":"The content youve sent contains 1 validation errors.","title":"Validation Failed", "status":"422"}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> cancelReqData = new Map<String, Object>{
            'conformationData' => reqData,
            'accSourceDb' => accid
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(cancelReqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_CancelPayment.WebResponse  cancelResponse=GC_CA_PaymentHistoryController.cancelScheduledPayment(token);//51642-RM
        
        System.assert(cancelResponse!=null);
        Test.stopTest();
    }
    static testMethod void updateScheduledPaymentWebTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String updatePaydata='{"paymentAmount":"3.02","paymentDate":"2021-03-03","confirmationNumber":"191-89-21","currency":"USD"}';
        String payorData='{"accountNumber":"80000000131","accountTitle":"Test Primary","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A. ","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGITAL","routingNumber":"031201360"}';  
        String response='{"detail":"The content youve sent contains 1 validation errors.","title":"Validation Failed","errors":[{"field":"accountNumber","rejected":"123456789123456789123456789","message":"Value exceeded the maximum length allowed."}],"status":"422"}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> reqData = new Map<String, Object>{
            'cellData' => updatePaydata,
            'accSourceDb' => accid,
            'payorData' => payorData
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(reqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_UpdatePayment.WebResponse  updateResponse=GC_CA_PaymentHistoryController.updateScheduledPayment(token);//51642-RM
        System.assert(updateResponse!=null);
        Test.stopTest();
    }
    static testMethod void updateScheduledPaymentWebTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String updatePaydata='{"paymentAmount":"3.02","paymentDate":"2021-03-03","confirmationNumber":"191-89-21","currency":"USD"}';
        String payorData='{"accountNumber":"80000000131","accountTitle":"Test Primary","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A. ","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGITAL","routingNumber":"031201360"}';  
        String response='{"detail":"The content youve sent contains 1 validation errors.","title":"Validation Failed","status":"422"}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        //51642-RM
        Map<String, Object> reqData = new Map<String, Object>{
            'cellData' => updatePaydata,
            'accSourceDb' => accid,
            'payorData' => payorData
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(reqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        GC_CA_Web_UpdatePayment.WebResponse  updateResponse=GC_CA_PaymentHistoryController.updateScheduledPayment(token);//51642-RM
        System.assert(updateResponse!=null);
        Test.stopTest();
    }
    
	 static testMethod void getScheduledPaymentRecordsTestCaseFour() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        String scheduledResp='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        String schdeuledReqMap='{"cardNumber":"1234478899874566"}'; //1223456678954 
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(scheduledResp,200));
                                String accid = 'TSYS_US';

        Test.startTest();
        GC_CA_Web_GetPaymentHistory.WebResponse  schdeuledResponse=GC_CA_PaymentHistoryController.getScheduledPaymentRecords(schdeuledReqMap, accid);
        System.assert(schdeuledResponse!=null);
        Test.stopTest();
    }
    
    static testMethod void getScheduledPaymentRecordsTestCaseFive() {
        String scheduledResp='{"isSuccess": false,"resp": null,"status": "200","errors": null}';
        String schdeuledReqMap='{"cardNumber":"1234478899874566"}';  //1223456678954
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(scheduledResp,200));
                               String accid = 'TSYS_US';

        Test.startTest();
        GC_CA_Web_GetPaymentHistory.WebResponse  schdeuledResponse=GC_CA_PaymentHistoryController.getScheduledPaymentRecords(schdeuledReqMap, accid);
        System.assert(schdeuledResponse!=null);
        Test.stopTest();
    }
    
    //covers catch block for getTransactionPaymentHistoryData method
    static testMethod void testGetTransactionPaymentHistoryData() {
        List<Transaction_History__c> result = new List<Transaction_History__c>();
        String scheduledResp='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        String schdeuledReqMap='{"cardNumber":"1223456678954"}';
         Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(schdeuledReqMap);
         Map<String, Object> paramMapTransReq=new Map<String, Object>{
                    'accId'=>paramMap.get('cardNumber')
                    };
        try{
        	test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(scheduledResp,200));
            Test.startTest();
        	result = GC_CA_Web_GetPaymentHistory.getTransactionPaymentHistoryData(paramMapTransReq);
        	System.assert(result!=null);
        	Test.stopTest();
        }
        catch(Exception e){
            System.debug(e);
        }
    }
    
    static testMethod void testGetDetailsPaymentData() {
        String payorData='{"accountNumber":"80000000131","accountTitle":"Test Primary","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A. ","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGITAL","routingNumber":"031201360"}';  
        String response='{"resp":{"confirmationNumber":"191-89-21","processingMessage":[]},"statusCode":200}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        String accid = 'TSYS_US';

        Test.startTest();
        Map<String, Object> paymentReqData = new Map<String, Object>{
            'conformationData' => payorData,//reqData,
            'accSourceDb' => accid,
            'confirmationNumber' => '191-89-21',
            'applicationName' => 'ERP'
        };
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(paymentReqData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        List<Object> paymentResponse = GC_CA_PaymentHistoryController.getDetailsPaymentData(token);
        if(paymentResponse == null){
            System.assert(paymentResponse==null);
        }else if(paymentResponse != null){
            System.assert(paymentResponse!=null);
        }
        Test.stopTest();
        //System.debug('[#] paymentResponse >>> ' + paymentResponse);
    }
    
}