/*<!--
- @author  CAT FI Perficient
- @date    2 March 2021
- @group 
-
- @description
- It is test class for  GC_CA_StatementBillTest
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 2 March 2021     CAT FI Perficient(Amol)          Initial Creation 
- 14 JUNE 2021     CAT FI Perficient(Amit Behere)   Updated for filter dates
-->*/
@isTest
public class GC_CA_StatementBillTest {
    @TestSetup
    static void setupTestData() {
        List<Account> accountData = new List<Account>();
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335
        );
        
        accountData.add(testAccountCommercial);
        insert accountData;
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtByCardURL';
        prop2.Long_Value__c = '/getstatementbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }
    // method with 200 status code
    static testMethod void getAccountAndStatementsBillDataCaseOne(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"statementsResp":{"isSuccess":true,"resp":{"nextEndDate":"2020-12-31","statements":{"monthlyStatements":[{"cardLast4":"2523","statementDate":"2021-02-15","statementId":"LTMyMDg5NzE3MXxZVnd4YjFzVUxSTGZfbXQ3YjVSV3hlcFlvbWdWRHdjMVlpSmpDTHR4UURSSWlLdnd1QnF5QjZmeFQyeDhDWEVmMEI0dm5vS1pDNGNUbzVsS2kxa2kwTnBYNl83MEI2dHNOMm53OVFIaldiWUh2cGpRWHR3cndaN0NPUGZ2XzRpcENoX0I2X2pTQm5EUHBacmo1WHAwMEEuLg==","statementType":"MONTHLY"}]}},"statusCode":200}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();
        try{
            String filterDate='';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(' ',filterDate);
            System.assert(respList == null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountAndStatementsBillDataCaseTwo(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"statementsResp":{"isSuccess":true,"resp":{"nextEndDate":"2020-12-31","statements":{"monthlyStatements":[{"cardLast4":"2523","statementDate":"2021-02-15","statementId":"LTMyMDg5NzE3MXxZVnd4YjFzVUxSTGZfbXQ3YjVSV3hlcFlvbWdWRHdjMVlpSmpDTHR4UURSSWlLdnd1QnF5QjZmeFQyeDhDWEVmMEI0dm5vS1pDNGNUbzVsS2kxa2kwTnBYNl83MEI2dHNOMm53OVFIaldiWUh2cGpRWHR3cndaN0NPUGZ2XzRpcENoX0I2X2pTQm5EUHBacmo1WHAwMEEuLg==","statementType":"MONTHLY"}]}},"statusCode":200}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();
        try{
            String filterDate='{"startDate":"2021-04-15","endDate":"2021-06-14"}';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(accList[0].Id,filterDate);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
   static testMethod void getAccountAndStatementsBillDataCaseFor400(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"statementsResp":{"isSuccess":true,"resp":{"nextEndDate":"2020-12-31","statements":{"monthlyStatements":[{"cardLast4":"2523","statementDate":"2021-02-15","statementId":"LTMyMDg5NzE3MXxZVnd4YjFzVUxSTGZfbXQ3YjVSV3hlcFlvbWdWRHdjMVlpSmpDTHR4UURSSWlLdnd1QnF5QjZmeFQyeDhDWEVmMEI0dm5vS1pDNGNUbzVsS2kxa2kwTnBYNl83MEI2dHNOMm53OVFIaldiWUh2cGpRWHR3cndaN0NPUGZ2XzRpcENoX0I2X2pTQm5EUHBacmo1WHAwMEEuLg==","statementType":"MONTHLY"}]}},"statusCode":200}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,400));
        Test.startTest();
        try{
            String filterDate='{"startDate":"2021-04-15","endDate":"2021-06-14"}';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(accList[0].Id,filterDate);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountAndStatementsBillDataCaseForError(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();
        try{
            String filterDate='{"startDate":"2021-04-15","endDate":"2021-06-14"}';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(accList[0].Id,filterDate);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountAndStatementsBillDataCaseForErrorNotNull(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"detail":"The content you have sent contains 1 validation errors.","title":"Validation Failed","errors":[{"field":"accountNumber","rejected":"123456789123456789123456789","message":"Value exceeded the maximum length allowed."}],"status":"422"}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();
        try{
            String filterDate='{"startDate":"2021-04-15","endDate":"2021-06-14"}';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(accList[0].Id,filterDate);
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void getAccountAndStatementsBillDataCaseForConstructor(){
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String stmtResp='{"statementsResp":{"isSuccess":true,"resp":{"nextEndDate":"2020-12-31","statements":{"monthlyStatements":[{"cardLast4":"2523","statementDate":"2021-02-15","statementId":"LTMyMDg5NzE3MXxZVnd4YjFzVUxSTGZfbXQ3YjVSV3hlcFlvbWdWRHdjMVlpSmpDTHR4UURSSWlLdnd1QnF5QjZmeFQyeDhDWEVmMEI0dm5vS1pDNGNUbzVsS2kxa2kwTnBYNl83MEI2dHNOMm53OVFIaldiWUh2cGpRWHR3cndaN0NPUGZ2XzRpcENoX0I2X2pTQm5EUHBacmo1WHAwMEEuLg==","statementType":"MONTHLY"}]}},"statusCode":200}}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();
        try{
            String filterDate='{"startDate":"2021-04-15","endDate":"2021-06-14"}';
            GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(accList[0].Id,filterDate);
            GC_CA_Web_GetStmtDocIds.GetStmtDocIdsResp objRes =new GC_CA_Web_GetStmtDocIds.GetStmtDocIdsResp();
            GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr  objErr =new GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr();
            GC_CA_Web_GetStmtDocIds.ErrItem	objAddErrItm  =new GC_CA_Web_GetStmtDocIds.ErrItem();
            GC_CA_Web_GetStmtDocIds.StmtItem objStmtItem  =new GC_CA_Web_GetStmtDocIds.StmtItem();
            GC_CA_Web_GetStmtDocIds.StmtWrapper	objStmtWrapper  =new GC_CA_Web_GetStmtDocIds.StmtWrapper();
             
            System.assert(respList!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
 /*   static testMethod void testgetDocumentId(){
        Test.startTest();
        try{
            List<ContentVersion> doc = GC_CA_StatementBillController.getDocumentId();
         //   GC_CA_StatementBillController.StatementWebApiRespWrapper respList= GC_CA_StatementBillController.getAccountAndStatementsBillData(null,null);
          
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }*/
}