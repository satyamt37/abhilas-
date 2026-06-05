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
public class GC_CA_TransactionsControllerTest {
    @TestSetup
    static void setupTestData() {
        List<Account> accList = new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '86753091175309',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        Account acct2 = new Account(
            AccountNumber = '12345',
            CCAN__c = '12345',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'test',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'AU',
            Account_AR_Country__c = 'AU',
            Name = 'Robb Stark',
            Legal__c = false,
            SIC_Code__c = 'IBU'
        );
        accList.add(acct1);
        accList.add(acct2);
        insert accList; 
        
        List<Contact> contacts = new List<Contact>();
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = accList[0].Id,
            Email = 'card_test@cat.com.invalid'      	
        );
        Contact testContact2 = new Contact(
            LastName = 'Test Contact 2',
            AccountId = accList[1].Id,
            Email = 'card_test@cat.com.invalid2'      	
        );
        contacts.add(testContact);
        contacts.add(testContact2);
        insert contacts;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        String customerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        List<User> users = new List<User>();
        User userOne = new User(
            ContactId = testContact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support'
        );
        username = 'b' + Math.random() + '@example.com';
        User userTwo = new User(
            ContactId = testContact2.Id,
            Username = username,
            Email = 'rob@example.com',
            FederationIdentifier = username,
            FirstName = 'Rob',
            LastName = 'Example',
            Alias = 'Rob',
            CommunityNickname = username,
            ProfileID = customerProfileId,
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
        users.add(userOne);
        users.add(userTwo);
        insert users;
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        propLst.add(prop1);
        insert propLst;
        
        List<Transaction_History__c> transactions = new List<Transaction_History__c>();
        Transaction_History__c transactionOne = new Transaction_History__c();
        transactionOne.Account__c = accList[1].Id;
        transactionOne.Transaction_Description_TSYS__c = 'test description 1';
        
        //Ensures the date was last week
        transactionOne.Transaction_Date__c = System.today().toStartOfWeek().addDays(-2);
        transactionOne.Transaction_Type_TSYS__c = '5046';
        transactionOne.Original_Amount_TSYS__c = 10;
        transactionOne.Dealer_Inv_Number_TSYS__c = '12345';
        transactions.add(transactionOne);
        insert transactions;
    }
    
    static testMethod void getTransactionsDataTestCaseOne() {
        String filterDate='{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        String transResponse='{"isSuccess":true,"resp":{"TransactionsByRangeList":{"results":[{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"86753091175309","amount":-555.55,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-19","transactionRefNumber":"10530000017719101210007"},{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"86753091175309","amount":-1.01,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-20","transactionRefNumber":"10530000027719101210005"}]}}}';
        
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE AccountNumber = '86753091175309' LIMIT 1];
        
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'USD', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'USD', Country_Code__c = 'US', TSYS_Transaction_SourceDB__c = 'US');
        insert testCountry;
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetTransByRangeURL';
        prop2.Long_Value__c = '/gettsystransactionsbyrange';
        insert prop2;
        
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess":true,"resp":{"TransactionsByRangeList":{"results":[{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"86753091175309","amount":-555.55,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-19","transactionRefNumber":"10530000017719101210007"},{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"86753091175309","amount":-1.01,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-20","transactionRefNumber":"10530000027719101210005"}]}}}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, mock);
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id,filterDate, null);
                //System.debug('trans data '+transData);
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug('exception 68' + e.getStackTraceString());
                
            }
        }
        
        
        GC_CA_Web_GetTransactions.GetTransactionsResp objeTranResp= new GC_CA_Web_GetTransactions.GetTransactionsResp();
        GC_CA_Web_GetTransactions.TrxList objeTrxLst= new GC_CA_Web_GetTransactions.TrxList();
        GC_CA_Web_GetTransactions.TrxItem objTrxItem= new GC_CA_Web_GetTransactions.TrxItem();
        GC_CA_Web_GetTransactions.GetTransactionsErr objTranErr= new GC_CA_Web_GetTransactions.GetTransactionsErr();
        GC_CA_Web_GetTransactions.DWHErrItem objErrItm= new GC_CA_Web_GetTransactions.DWHErrItem();
        Test.stopTest();
    }
    //to cover catch block
    static testMethod void getTransactionsDataTestCaseTwo() {
        String filterDate='{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        String transResponse='{"isSuccess":true,"resp":{"TransactionsByRangeList":{"results":[{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"5614550028969260","amount":-555.55,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-19","transactionRefNumber":"10530000017719101210007"},{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"5614550028969260","amount":-1.01,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-20","transactionRefNumber":"10530000027719101210005"}]}}}';
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetTransByRangeURL';
        prop2.Long_Value__c = '/gettsystransactionsbyrange';
        Test.startTest();
        insert prop2;
        
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess":true,"resp":{"TransactionsByRangeList":{"results":[{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"5614550028969260","amount":-555.55,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-19","transactionRefNumber":"10530000017719101210007"},{"accountName":"CALLAHAN AUTO PARTS DIGITAL","accountNumber":"5614550028969260","amount":-1.01,"catCode":"0000","corporateNumber":"5614550028969260","creditTransTypeDesc":"NONE","currencyv":"USD","debitCreditIndicator":"C","dueDate":"","invoiceNumber":"","invoiceStatus":"","payments":"PAYMENT RECEIVED -- THANK","postDate":"2021-02-22","remainingDueAmount":"","transactionDate":"2021-02-20","transactionRefNumber":"10530000027719101210005"}]}}}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        //Test.startTest();
        test.setMock(HttpCalloutMock.class, mock);
        System.runAs(usr){
            try{  
                GC_CA_TransactionsController.WebApiRespWrapper transData=GC_CA_TransactionsController.getTransactionsData('',filterDate, null);
                System.assertEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    
    static testMethod void getTransactionsDataTestCaseThree() {
        String filterDate='{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        String transResponse='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetTransByRangeURL';
        prop2.Long_Value__c = '/gettsystransactionsbyrange';
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        Test.startTest();
        insert prop2;
        test.setMock(HttpCalloutMock.class, mock);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            try{  
                GC_CA_TransactionsController.WebApiRespWrapper transData=GC_CA_TransactionsController.getTransactionsData(accList[0].Id,filterDate, null);
                System.assertEquals(null, transData);
            }catch(Exception e){
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void getTransactionsDataTestCaseFour() {
        String filterDate='{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        String transResponse='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        List<GP_Properties__c> gp_propertiesList=[Select Id,Name FROM GP_Properties__c];
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        
        Test.startTest();
        GP_Properties__c cs = GP_Properties__c.getValues('GC_CA_Web_GetTransByRangeURL');
        if(cs != null) {
            delete cs;
        }
        test.setMock(HttpCalloutMock.class, mock);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            try{  
                GC_CA_TransactionsController.WebApiRespWrapper transData=GC_CA_TransactionsController.getTransactionsData(accList[0].Id,filterDate, null);
                System.assertEquals(null, transData);
            }catch(Exception e){
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void getLevel3TransactionsDataTestCaseOne() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"86753091175309"}';      
        //  String transResponse='{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        String transResponse = '{"isSuccess":true, "resp":{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            
            Test.startTest();
            try{
                QueueHttpMock mock = new QueueHttpMock();
                
                HttpResponse res1 = new HttpResponse();
                String authorizationResp= '{"isSuccess":true, "resp":{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
                res1.setBody(authorizationResp);
                res1.setStatusCode(200);
                mock.addResponse(res1);
                
                test.setMock(HttpCalloutMock.class, mock); 
                // test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                GC_CA_Web_GetFastIronL3.GetL3Resp objGetL3Resp= new GC_CA_Web_GetFastIronL3.GetL3Resp();
                GC_CA_Web_GetFastIronL3.Segment objSegment= new GC_CA_Web_GetFastIronL3.Segment();
                GC_CA_Web_GetFastIronL3.PartDetail objPartDetail= new GC_CA_Web_GetFastIronL3.PartDetail();
                GC_CA_Web_GetFastIronL3.SalesDetails objSalesDetail= new GC_CA_Web_GetFastIronL3.SalesDetails();
                GC_CA_Web_GetFastIronL3.GetL3Err objGetL3Err= new GC_CA_Web_GetFastIronL3.GetL3Err();
                GC_CA_Web_GetFastIronL3.ErrItem objErrItem= new GC_CA_Web_GetFastIronL3.ErrItem();
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }
        Test.stopTest();
    }
    static testMethod void getLevel3TransactionsDataTestCaseTwo() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        String transResponse='';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        QueueHttpMock mock = new QueueHttpMock();
        
        HttpResponse res1 = new HttpResponse();
        String authorizationResp= '';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            Test.startTest();
            test.setMock(HttpCalloutMock.class, mock);
            //test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
            GC_CA_Web_GetFastIronL3.WebResponse transData = GC_CA_TransactionsController.getLevel3TransactionsData(params);
            System.assertEquals(null, transData);
            Test.stopTest();
        }
    }
    
    static testMethod void getLevel3TransactionsDataTestCaseThree() {
        //String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        String params = '{" "}';
        String transResponse='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Invalid Date format"}],"status":"422"}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, mock);
        System.runAs(usr){
            try{
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }       
        Test.stopTest();
    }
    
    static testMethod void getLevel3TransactionsDataTestCaseFour() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"86753091175309"}';      
        String transResponse = '{"isSuccess":true, "resp":{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            
            Test.startTest();
            try{
                QueueHttpMock mock = new QueueHttpMock();
                
                HttpResponse res1 = new HttpResponse();
                String authorizationResp= '{"isSuccess":true, "resp":{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
                res1.setBody(authorizationResp);
                res1.setStatusCode(400);
                mock.addResponse(res1);
                
                test.setMock(HttpCalloutMock.class, mock); 
                // test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }
        Test.stopTest();
    }
    
    static testMethod void getLevel3TransactionsDataTestCaseFive() {
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"86753091175309"}';      
        String transResponse = '{"isSuccess":true, "resp":{"dealerCode":"7699","invoiceNumber":"ER89365","invoiceDate":"2021-12-16","invoiceType":"Service","invoiceAmount":390.08,"dealerCustomerNumber":"3800100","dealerCustomerName":"","referenceDocumentNumber":"","assignedInvoiceNumber":null,"poNumber":"","promotionText":null,"partsAmount":0,"taxAmount":0,"laborAmount":450,"miscellaneousAmount":66,"warrantyFlag":false,"matchDate":"2021-11-18T10:07:46.4066667","segments":[{"segmentNumber":"01","segmentDescription":"REPAIR FUEL SYSTEM","laborTotal":450,"partsTotal":0,"miscellaneousTotal":66,"segmentTotal":516,"partsDetails":[{"ordinal":1,"quantity":1,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":3,"partNumber":"","description":"FIELD LABOR REV","unitSale":149},{"ordinal":1,"quantity":20,"partNumber":"","description":"MILEAGE","unitSale":3.3}],"partsDetailsCount":3}],"segmentsCount":1,"salesDetails":null,"salesDetailsCount":0,"errorCode":0,"errorMessage":null,"transactionId":"56145500383320381637262214617"}}';
        List<Account> accList=[Select Id,Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        System.runAs(usr){
            
            Test.startTest();
            try{
                QueueHttpMock mock = new QueueHttpMock();
                GC_CA_Web_GetFastIronL3.GetL3Err error = new GC_CA_Web_GetFastIronL3.GetL3Err();
                error.title = 'Test title';
                error.status = 404;
                error.typev = 'GC_WEB_Test';
                List<GC_CA_Web_GetFastIronL3.ErrItem> errorList = new List<GC_CA_Web_GetFastIronL3.ErrItem>();
                GC_CA_Web_GetFastIronL3.ErrItem item = new GC_CA_Web_GetFastIronL3.ErrItem();
                item.field= 'AccountNumber';
                item.message = 'Invalid AccountNumber';
                item.rejected = 'rejected';
                errorList.add(item);
                error.errors = errorList;
                
                HttpResponse res1 = new HttpResponse();
                String authorizationResp= JSON.serialize(error);
                res1.setBody(authorizationResp);
                res1.setStatusCode(200);
                mock.addResponse(res1);
                
                test.setMock(HttpCalloutMock.class, mock); 
                // test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(transResponse,200));
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }
        Test.stopTest();
    }
    //Covers error block
    static testMethod void testGetL3ItemInfo() {
        String transResponse='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess": false,"resp": null,"status": "200","errors": [{"field": "","rejected": "","msg": ""}]}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, mock);
        System.runAs(usr){
            try{
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                System.assertEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }       
        Test.stopTest();
    }
    
    //Covers error block
    static testMethod void testGetL3ItemInfoCaseTwo() {
        String transResponse='{"isSuccess": false,"resp": null,"status": "200","errors": null}';
        String params='{"invoicenumber":"ER89365","dealercode":"7699","invoicedate":"2021-12-16","invoicetype":"Service","invoiceamount":390.08,"accountnumber":"5614550028969260"}';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DPENV';
        prop2.Long_Value__c = '/PRE/';
        insert prop2;
        
        GP_Properties__c prop3 = new GP_Properties__c();
        prop3.Name = 'GC_CA_Web_GetFastIronL3URL';
        prop3.Long_Value__c = 'getfilevel3iteminfo';
        insert prop3;
        
        QueueHttpMock mock = new QueueHttpMock();
        HttpResponse res1 = new HttpResponse();
        String authorizationResp='{"isSuccess": false,"resp": null,"status": "200","errors": null}';
        res1.setBody(authorizationResp);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
        
        Test.startTest();
        test.setMock(HttpCalloutMock.class, mock);
        System.runAs(usr){
            try{
                GC_CA_Web_GetFastIronL3.WebResponse transData=GC_CA_TransactionsController.getLevel3TransactionsData(params);
                System.assertEquals(null, transData);
            }
            catch(Exception e){
                System.debug(e);
            } 
        }       
        Test.stopTest();
    }
    
    static testMethod void getLocalTransactionDataTest() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'LAST_WEEK');
                GC_CA_Web_GetTransactions.TrxItem trxItem = transData.transactionRespData.resp.TransactionsByRangeList.results[0];
                Assert.areEqual(accList[0].Name, trxItem.accountName, 'Transaction Account Name is incorrect');
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    
    static testMethod void getLocalTransactionDataCustomFilterTest() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        String startDateString = String.valueOf(System.today().toStartOfWeek().addDays(-3));
        String endDatestring = String.valueOf(System.today().toStartOfWeek().addDays(-1));
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"' + startDateString + '","endDate":"' + endDatestring + '"}';
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'custom');
                GC_CA_Web_GetTransactions.TrxItem trxItem = transData.transactionRespData.resp.TransactionsByRangeList.results[0];
                Assert.areEqual(accList[0].Name, trxItem.accountName, 'Transaction Account Name is incorrect');
                Assert.areEqual(accList[0].AccountNumber, trxItem.accountNumber, 'Transaction Account Number is incorrect');
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    
    static testMethod void getLocalTransactionDataNoDataTest() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'LAST_YEAR');
                Assert.areEqual('no matching records', transData.transactionRespData.error.DWHResponse.errorMessage, 'Error message is incorrect');
                Assert.isFalse(transData.transactionRespData.isSuccess, 'Is success is incorrect');
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    
    static testMethod void getLocalTransactionDataQueryErrorTest() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'bad value');
                System.assertNotEquals(null, transData);
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void getLocalTransactionDataTestNew() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'AUD', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'AUD', Country_Code__c = 'AU', TSYS_Transaction_SourceDB__c = 'AU');
        insert testCountry;
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'LAST_WEEK');
                GC_CA_Web_GetTransactions.TrxItem trxItem = transData.transactionRespData.resp.TransactionsByRangeList.results[0];
                //Assert.areEqual(accList[0].Name, trxItem.accountName, 'Transaction Account Name is incorrect');
                //Assert.areEqual(accList[0].AccountNumber, trxItem.accountNumber, 'Transaction Account Number is incorrect');
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void getLocalTransactionDataTestNewNotCustom() {
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Rob' AND Email = 'rob@example.com') LIMIT 1];
        List<Account> accList=[Select Id, Name, AccountNumber FROM Account WHERE AccountNumber = '12345' LIMIT 1];
        //This value does not matter since we're passing in a date literal
        String filterDate = '{"startDate":"2021-01-10","endDate":"2021-03-11"}';
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'AUD', CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'AUD', Country_Code__c = 'AU', TSYS_Transaction_SourceDB__c = 'AU');
        insert testCountry;
        
        Test.startTest();
        System.runAs(usr){
            try{
                GC_CA_TransactionsController.WebApiRespWrapper transData = GC_CA_TransactionsController.getTransactionsData(accList[0].Id, filterDate, 'custom');
                GC_CA_Web_GetTransactions.TrxItem trxItem = transData.transactionRespData.resp.TransactionsByRangeList.results[0];
                Assert.areEqual(accList[0].Name, trxItem.accountName, 'Transaction Account Name is incorrect');
                Assert.areEqual(accList[0].AccountNumber, trxItem.accountNumber, 'Transaction Account Number is incorrect');
            }
            catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
        Test.stopTest();
    }
    static testMethod void getUserCountry(){
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
		Test.startTest();
		
        System.runAs(usr){
            
            try{
                String result= GC_CA_TransactionsController.getUserCountry();
            }
             catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
		Test.stopTest();
    } 
    static testMethod void getAccountNumber(){
        User usr = [SELECT Id, Name FROM User WHERE (Alias = 'Bob' AND Email = 'bob@example.com') LIMIT 1];
		Account acc= [Select Id, AccountNumber from Account Where AccountNumber='12345' LIMIT 1];
		Test.startTest();
		
        System.runAs(usr){
            
            try{
                String result= GC_CA_TransactionsController.getAccountNumber(acc.Id);
            }
             catch(Exception e){
                System.debug('exception stack trace' + e.getStackTraceString());
                System.debug(e);
            }
        }
		Test.stopTest();
    } 
}