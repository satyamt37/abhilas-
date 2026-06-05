@isTest
public class GC_CA_Web_GetPayHistoryIBTest {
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
        accList.add(acct1);
        accList.add(acct2);
        insert accList;
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetIBPayDetailURL';
        prop2.Long_Value__c = '/getpayhistoryibbycardnumber';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }
    
    static testMethod void getPayHistoryIBTestCaseOne() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
       String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'cardNumber' => accId,
                'dateFrom' => Date.valueOf('2021-04-17'),
                'dateTo' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        Test.startTest();
        String payHistoryResp = '' +
            '{"detail":"Account not found.","title":"Account not found","status":"404"}';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,404));
        try{
            GC_CA_Web_GetPayHistoryIB.GetPayHistoryIBResp payHistoryIBResp= new GC_CA_Web_GetPayHistoryIB.GetPayHistoryIBResp();
            GC_CA_Web_GetPayHistoryIB.InvPmtItem invPmtItem= new GC_CA_Web_GetPayHistoryIB.InvPmtItem();
            GC_CA_Web_GetPayHistoryIB.IBAmount iBAmount= new GC_CA_Web_GetPayHistoryIB.IBAmount();
        	GC_CA_Web_GetPayHistoryIB.GetPayHistoryIBErr objPayHistoryIBErr= new GC_CA_Web_GetPayHistoryIB.GetPayHistoryIBErr();
        	GC_CA_Web_GetPayHistoryIB.ErrItem objErr= new GC_CA_Web_GetPayHistoryIB.ErrItem();
            GC_CA_Web_GetPayHistoryIB.WebResponse expectedRes = GC_CA_Web_GetPayHistoryIB.getIBPayHistory(paramMap);//to cover Invoice account
             //GC_CA_Web_GetPaymentHistory.WebResponse webResp = GC_CA_Web_GetPaymentHistory.getPayHistoryByCard(filterDate);
            System.assert(expectedRes!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void getPayHistoryIBTestCaseTwo() {
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
       String accId=String.valueOf(accList[0].id);
        Map<String, Object> paramMap = new Map<String, Object>{
            'cardNumber' => accId,
                'dateFrom' => Date.valueOf('2021-04-17'),
                'dateTo' => Date.valueOf('2021-06-16')
                };
        String filterDate = JSON.serialize(paramMap);
        Test.startTest();
        String payHistoryResp = '' +
            '{"detail":"Account not found.","title":"Account not found","status":"200"}';   
        
        payHistoryResp = payHistoryResp.replace('"date":', '"datev":'); // date is a reserved word in Apex
        payHistoryResp = payHistoryResp.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(payHistoryResp,200));
        try{
            GC_CA_Web_GetPayHistoryIB.WebResponse expectedRes = GC_CA_Web_GetPayHistoryIB.getIBPayHistory(paramMap);//to cover Invoice account
             //GC_CA_Web_GetPaymentHistory.WebResponse webResp = GC_CA_Web_GetPaymentHistory.getPayHistoryByCard(filterDate);
            System.assert(expectedRes!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
}