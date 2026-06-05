@isTest
public with sharing class DealerHoldsApi_RequestNew_Test {

    //static Account testAccount;
    //static Asset__c testAsset;
    //static Contact testContact;


    @isTest
    static void testRequestNew(){

        //testAccount = utilTestCRMService.createAccount('Test Account', 'USD');
        //testContact = utilTestCRMService.createContact(testAccount.id);
        //testAsset = utilTestCRMService.createFPDAsset('Test Asset', testAccount.id, 'Cat', '2021', '931');
        
        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Dealer Account Type').getRecordTypeId(); 
        

        Account testAccount = new Account();
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        testAccount.RecordTypeId= recordTypeId;
        testAccount.Dealer_Code_del__c = '12345';
        insert testAccount;
        
        Asset__c testAsset = new Asset__c();
        testAsset.Name = 'Test Asset';
        testAsset.CurrencyIsoCode = 'USD';
        testAsset.Account__c = testAccount.id;
        

        Asset__c testAsset2 = testAsset.clone(false, true);
        insert new List<Asset__c>{testAsset, testAsset2};
                
        Dealer_Hold__c testHold = new Dealer_Hold__c();
        testHold.Submitted_By_First_Name__c = 'TestFirst';
        testHold.Submitted_By_Last_Name__c= 'TestLast';
        testHold.Submitted_By_Username__c= 'Test Name';
        testHold.Submitted_By_Email__c = 'Test@test.com';
        testHold.Asset__c= testAsset.id;
        testHold.Start_Hold_Date__c= Date.today();
        testHold.Hold_Starts__c= Datetime.now();
        testHold.Hold_Ends__c= Datetime.now().addMinutes(20);
        insert testHold;

        Dealer_Hold__c testHold2 = testHold.clone(false, true);        
        //testHold2.Start_Hold_Date__c = testHold.Hold_Ends__c.Date().addDays(2);
        testHold2.Hold_Starts__c= testHold.Hold_Starts__c.addminutes(1);
        testHold2.Hold_Ends__c= testHold2.Hold_Starts__c.addminutes(25);
        testhold2.Asset__c = testAsset2.id;
        System.debug('testhold: ' + testHold + 'testhold2: ' + testHold2);
        insert testHold2;

        testAccount = [SELECT ID, Dealer_Code_Short__c FROM Account WHERE ID = :testAccount.id];

        DealerHoldsApi_HoldObj reqst = new DealerHoldsApi_HoldObj(testHold);
        reqst.assetStockNumber = testAsset.Name;
        reqst.dealerCode = testAccount.Dealer_Code_Short__c;
        reqst.startDate = testHold.Hold_Ends__c.addminutes(8);
        reqst.endDate = reqst.startDate +1;

        String JsonMsg = JSON.serialize(reqst);
        System.debug('JsonMsg: ' + JsonMsg);

        DealerHoldsApi_NextValidHoldObj testValid = new DealerHoldsApi_NextValidHoldObj(Datetime.now(), Datetime.now()+1);

        DealerHoldsApi_RequestNew.RequestNew_LocalNextValidHold testObj = new DealerHoldsApi_RequestNew.RequestNew_LocalNextValidHold(testValid);
        
        Test.startTest();        
        //Positive test
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/DealerHolds/RequestNew';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(JsonMsg);
        RestContext.request = req;
        RestContext.response = res;
        DealerHoldsApi_RequestNew.run();
        //RequestNew_LocalNextValidHold(testObj);

        System.assertEquals(200, RestContext.response.statusCode);

        Test.stopTest();

        


    }

    @isTest
    static void negTest(){

        Id recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Dealer Account Type').getRecordTypeId(); 
        

        Account testAccount = new Account();
        testAccount.Name = 'Test Account';
        testAccount.CurrencyIsoCode = 'USD';
        testAccount.RecordTypeId= recordTypeId;
        testAccount.Dealer_Code_del__c = '12345';
        insert testAccount;
        
        Asset__c testAsset = new Asset__c();
        testAsset.Name = 'Test Asset';
        testAsset.CurrencyIsoCode = 'USD';
        testAsset.Account__c = testAccount.id;
        

        Asset__c testAsset2 = testAsset.clone(false, true);
        insert new List<Asset__c>{testAsset, testAsset2};
                
        Dealer_Hold__c testHold = new Dealer_Hold__c();
        testHold.Submitted_By_First_Name__c = 'TestFirst';
        testHold.Submitted_By_Last_Name__c= 'TestLast';
        testHold.Submitted_By_Username__c= 'Test Name';
        testHold.Submitted_By_Email__c = 'Test@test.com';
        testHold.Asset__c= testAsset.id;
        testHold.Start_Hold_Date__c= Date.today();
        testHold.Hold_Starts__c= Datetime.now();
        testHold.Hold_Ends__c= Datetime.now().addMinutes(20);
        insert testHold;

        DealerHoldsApi_HoldObj negtest = new DealerHoldsApi_HoldObj(testHold);
        String JsonMsg2 = JSON.serialize(negtest);

        Test.startTest();

        RestRequest req2 = new RestRequest();
        RestResponse res2 = new RestResponse();

        req2.requestURI = '/services/apexrest/DealerHolds/RequestNew';
        req2.httpMethod = 'POST';
        req2.addHeader('Content-Type', 'application/json');
        req2.requestBody = Blob.valueOf(JsonMsg2);
        RestContext.request = req2;
        RestContext.response = res2;
        DealerHoldsApi_RequestNew.run();

        System.assertEquals(400, RestContext.response.statusCode);
        Test.stopTest();

    }

      
}