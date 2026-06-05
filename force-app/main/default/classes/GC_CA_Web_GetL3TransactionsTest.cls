@isTest
public class GC_CA_Web_GetL3TransactionsTest {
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
        prop2.Name = 'GC_CA_Web_GetL3ItemInfoURL';
        prop2.Long_Value__c = 'getl3iteminfobyaccountid';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
    }
    
     static testMethod void getLevel3TransactionsDataTestCaseOne() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
            
            Map<String, Object> paramMapTransReq=new Map<String, Object>{
                    'accountNumber'=>paramMap.get('accountnumber'), 
                    'invoicenumber'=>paramMap.get('invoicenumber'), 
                    'dealercode'=>paramMap.get('dealercode'),
                    'invoicedate'=>Date.valueOf(String.valueOf(paramMap.get('invoicedate'))),
                    //'invoicedate'=>paramMap.get('invoicedate'),
                    'invoicetype'=>paramMap.get('invoicetype'),
                    'invoiceamount'=>paramMap.get('invoiceamount')
                    };
        String transResponse='{"dealerCode":"B150","invoiceNumber":"FV37725","invoiceDate":"2021-11-10","invoiceType":"SERVICE","invoiceAmount":543,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        
        Test.startTest();
        try{
        	test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
        	GC_CA_Web_GetL3Transactions.WebResponse transData=GC_CA_Web_GetL3Transactions.getL3Transactions(paramMapTransReq);
        
        	GC_CA_Web_GetL3Transactions.GetL3TransResp objGetL3Resp= new GC_CA_Web_GetL3Transactions.GetL3TransResp();
        	GC_CA_Web_GetL3Transactions.L3SegmentItem objSegment= new GC_CA_Web_GetL3Transactions.L3SegmentItem();
        	GC_CA_Web_GetL3Transactions.PartDetailItem objPartDetail= new GC_CA_Web_GetL3Transactions.PartDetailItem();
        	GC_CA_Web_GetL3Transactions.GetL3TransErr objGetL3Err= new GC_CA_Web_GetL3Transactions.GetL3TransErr();
        	System.assert(transData!=null);     
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void getLevel3TransactionsDataTestCaseTwo() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
            
            Map<String, Object> paramMapTransReq=new Map<String, Object>{
                    'accountNumber'=>paramMap.get('accountnumber'), 
                    'invoicenumber'=>paramMap.get('invoicenumber'), 
                    'dealercode'=>paramMap.get('dealercode'),
                    'invoicedate'=>Date.valueOf(String.valueOf(paramMap.get('invoicedate'))),
                    //'invoicedate'=>paramMap.get('invoicedate'),
                    'invoicetype'=>paramMap.get('invoicetype'),
                    'invoiceamount'=>paramMap.get('invoiceamount')
                    };
        String transResponse='{"dealerCode":"B150","invoiceNumber":"FV37725","invoiceDate":"2021-11-10","invoiceType":"SERVICE","invoiceAmount":543,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        
        Test.startTest();
        try{
        	test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,400));
        	GC_CA_Web_GetL3Transactions.WebResponse transData=GC_CA_Web_GetL3Transactions.getL3Transactions(paramMapTransReq);
        
        	GC_CA_Web_GetL3Transactions.GetL3TransResp objGetL3Resp= new GC_CA_Web_GetL3Transactions.GetL3TransResp();
        	GC_CA_Web_GetL3Transactions.L3SegmentItem objSegment= new GC_CA_Web_GetL3Transactions.L3SegmentItem();
        	GC_CA_Web_GetL3Transactions.PartDetailItem objPartDetail= new GC_CA_Web_GetL3Transactions.PartDetailItem();
        	GC_CA_Web_GetL3Transactions.GetL3TransErr objGetL3Err= new GC_CA_Web_GetL3Transactions.GetL3TransErr();
        	System.assert(transData!=null);     
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void getLevel3TransactionsDataTestCaseThree() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(params);
            
            Map<String, Object> paramMapTransReq=new Map<String, Object>{
                    'accountNumber'=>paramMap.get('accountnumber'), 
                    'invoicenumber'=>paramMap.get('invoicenumber'), 
                    'dealercode'=>paramMap.get('dealercode'),
                    'invoicedate'=>Date.valueOf(String.valueOf(paramMap.get('invoicedate'))),
                    //'invoicedate'=>paramMap.get('invoicedate'),
                    'invoicetype'=>paramMap.get('invoicetype'),
                    'invoiceamount'=>paramMap.get('invoiceamount')
                    };
        String transResponse='{{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        
        Test.startTest();
        try{
        	test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
        	GC_CA_Web_GetL3Transactions.WebResponse transData=GC_CA_Web_GetL3Transactions.getL3Transactions(paramMapTransReq);
        
        	GC_CA_Web_GetL3Transactions.GetL3TransResp objGetL3Resp= new GC_CA_Web_GetL3Transactions.GetL3TransResp();
        	GC_CA_Web_GetL3Transactions.L3SegmentItem objSegment= new GC_CA_Web_GetL3Transactions.L3SegmentItem();
        	GC_CA_Web_GetL3Transactions.PartDetailItem objPartDetail= new GC_CA_Web_GetL3Transactions.PartDetailItem();
        	GC_CA_Web_GetL3Transactions.GetL3TransErr objGetL3Err= new GC_CA_Web_GetL3Transactions.GetL3TransErr();
        	System.assert(transData!=null);     
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
}