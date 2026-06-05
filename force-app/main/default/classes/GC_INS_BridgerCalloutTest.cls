@isTest
private with sharing class GC_INS_BridgerCalloutTest {
    @TestSetup
    static void setupTestData(){
        Id insProspectRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Insurance_Prospect').getRecordTypeId();		
        Account dealerExisitingAccount = new Account();
        dealerExisitingAccount.Name = 'Test Account 1';
        dealerExisitingAccount.RecordTypeId = insProspectRecTypeId;
        dealerExisitingAccount.Account_Ship_To_Address1__c = '123 Fake Street';
        dealerExisitingAccount.Account_Ship_To_City__c = 'Fake City';
        dealerExisitingAccount.Account_Ship_To_State_Province__c = 'ND';
        dealerExisitingAccount.Account_Ship_To_Zip_Postal_Code__c = '58123';
        dealerExisitingAccount.Account_Ship_To_Country__c = 'US';
        dealerExisitingAccount.Account_AR_Address__c = '123 Fake Street';
        dealerExisitingAccount.Account_AR_City__c = 'Fake City';
        dealerExisitingAccount.Account_AR_State__c = 'ND';
        dealerExisitingAccount.Account_AR_Zip__c = '58123';
        dealerExisitingAccount.Account_AR_Country__c = 'US';
        insert dealerExisitingAccount;

        Contact dealerExistingContact = new Contact();
        dealerExistingContact.FirstName = 'Test';
        dealerExistingContact.LastName = 'Contact 1';
        dealerExistingContact.Phone = '17012004321';
        dealerExistingContact.Email = 'test1@invalid.com';
        dealerExistingContact.AccountId = dealerExisitingAccount.Id;
        insert dealerExistingContact;

        TA_Country__c country = new TA_Country__c();
        country.GP_Currency_Code__c = 'USD';
        country.Country_Code__c = 'US';
        insert country;

        // Create Request
        Request__c testReq = new Request__c();
        testReq.Account__c = dealerExisitingAccount.Id;
        testReq.Request_Status__c = 'Pending Underwriting';
        insert testReq;
    }

    @IsTest
    static void testCallout() {
        Request__c req = [SELECT Id, Name, Account__r.Id FROM Request__c LIMIT 1];
        Contact reqCont = [SELECT Id FROM Contact WHERE FirstName = 'Test' LIMIT 1];
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(reqCont.Id, req.Account__r.Id)));
        GC_INS_BridgerCallout.invokeBridger(req.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Request__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Request__c = :req.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals(true, ofacs[0].OFAC_Fail__c);
    }

    @IsTest
    static void testErrorResponse(){
        Request__c req = [SELECT Id, Name, Account__r.Id FROM Request__c LIMIT 1];
        Contact reqCont = [SELECT Id FROM Contact WHERE FirstName = 'Test' LIMIT 1];
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsightCalloutError(reqCont.Id, req.Account__r.Id)));
        GC_INS_BridgerCallout.invokeBridger(req.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Request__c, OFAC_Fail__c, Status__c FROM OFAC_Result__c WHERE Request__c = :req.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals('Bridger callout failed. 400: callout failed', ofacs[0].Status__c);
    }

    @IsTest
    static void testCalloutFailure(){
        Request__c req = [SELECT Id, Name, Account__r.Id FROM Request__c LIMIT 1];
        Test.startTest();
        // Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(opp.Id, opp.AccountId)));
        // don't set a mock so the callout will fail
        GC_INS_BridgerCallout.invokeBridger(req.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Request__c, OFAC_Fail__c, Status__c FROM OFAC_Result__c WHERE Request__c = :req.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals('Bridger callout failed: Methods defined as TestMethod do not support Web service callouts', ofacs[0].Status__c);
    }

    public static  bridgerinsightLexisnexisComWebservice.SearchResponse_element initialiseBridgerInsight(Id contId, Id accId){
        bridgerinsightLexisnexisComWebservice.SearchResponse_element respEle=new bridgerinsightLexisnexisComWebservice.SearchResponse_element();
        String NO_RESULTS = GC_INS_Utility.getSetting('Setting', 'OFAC_No_Results', null);

        bridgerinsightLexisnexisComWebservice.BIError bIError=new bridgerinsightLexisnexisComWebservice.BIError();
        bIError.Message='test';
        bIError.Code=200;
        
        bridgerinsightLexisnexisComWebservice.BIClientReference biRes=new bridgerinsightLexisnexisComWebservice.BIClientReference();
        biRes.Reference='test';
        
        bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires bIPass=new bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires();
        bIPass.Days=120;
        
        bridgerinsightLexisnexisComWebservice.BIName name = new bridgerinsightLexisnexisComWebservice.BIName();
        name.Business = 'testBusiness';
        name.First = 'testFirst';
        name.Full = 'testFull';
        name.Generation = 'testGeneration';
        name.Last = 'testLast';
        name.Middle = 'testMiddle';
        name.Text = '123Test';
        name.Title = 'testTitle';
        
        List<bridgerinsightLexisnexisComWebservice.BIRecord> biList=new   List< bridgerinsightLexisnexisComWebservice.BIRecord>();
        bridgerinsightLexisnexisComWebservice.BIRecord bIRecord=new  bridgerinsightLexisnexisComWebservice.BIRecord ();
        bIRecord.Status='200';
        bIRecord.Record=132432434;
        bIRecord.RequestIndex=3;
        bIRecord.ResultID=12324343;
        bridgerinsightLexisnexisComWebservice.BIWatchList biWatch=new bridgerinsightLexisnexisComWebservice.BIWatchList();
        biWatch.Status = NO_RESULTS;
        bIRecord.WatchList = biWatch;
        bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo biInfo=new bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo();
        biInfo.EntityType='test';
        biInfo.WireType='test';
        biInfo.Gender='male';
        biInfo.AccountAmount='6435656';
        biInfo.AccountDate='12/12/2022';
        biInfo.AccountGroupId='864564765';
        biInfo.AccountOtherData='test';
        biInfo.AccountProviderId='4356456';
        biInfo.AccountType='test';
        biInfo.WireContext='test';
        biInfo.SearchDate= date.newInstance(2022, 02, 01);
        biInfo.Name=name;
        
        bridgerinsightLexisnexisComWebservice.ArrayOfBIID biIDList = new bridgerinsightLexisnexisComWebservice.ArrayOfBIID();
        bridgerinsightLexisnexisComWebservice.BIID biID = new bridgerinsightLexisnexisComWebservice.BIID();
        bridgerinsightLexisnexisComWebservice.BIID biID2 = new bridgerinsightLexisnexisComWebservice.BIID();
        List<bridgerinsightLexisnexisComWebservice.BIID> biIDs = new List<bridgerinsightLexisnexisComWebservice.BIID>();
        biID.Type_x = 'Test';
        biID.Label = 'SF_ID';
        biID.Number_x = String.valueOf(contId);
        biID2.Type_x = 'Test';
        biID2.Label = 'SF_ID';
        biID2.Number_x = String.valueOf(accId);

        
        biIDs.add(biID);
        biIDs.add(biID2);
        biIDList.ID = biIDs;
        biInfo.IDList = biIDList;
        bIRecord.RecordDetailInfo = biInfo;
        biList.add(bIRecord);
        bridgerinsightLexisnexisComWebservice.BIInstantID biInstance=new bridgerinsightLexisnexisComWebservice.BIInstantID();
        bridgerinsightLexisnexisComWebservice.BIBusinessInstantID  biBussines=new bridgerinsightLexisnexisComWebservice.BIBusinessInstantID ();
        bridgerinsightLexisnexisComWebservice.BIFraudPoint biPoint=new bridgerinsightLexisnexisComWebservice.BIFraudPoint();
        bridgerinsightLexisnexisComWebservice.BIInstantIDIntl biDIntl=new bridgerinsightLexisnexisComWebservice.BIInstantIDIntl();
        
        
        bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord biArray=new bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord();
        biArray.Record=biList;
        
        
        bridgerinsightLexisnexisComWebservice.BISearchResponse x_respo = new bridgerinsightLexisnexisComWebservice.BISearchResponse();
        
        x_respo.Error=bIError;
        x_respo.ClientReference=biRes;
        x_respo.DaysUntilPasswordExpires=bIPass;
        x_respo.RecordList=biArray;
        
        bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo detailInfo = new bridgerinsightLexisnexisComWebservice.BIRecordDetailInfo();
        detailInfo.EntityType = 'testEntity';
        detailInfo.WireType = 'testWire';
        detailInfo.Gender = 'testGender';
        detailInfo.AccountAmount = '124578';
        detailInfo.AccountDate = '2/1/2022';
        detailInfo.AccountGroupId = '1234';
        detailInfo.AccountOtherData = '456789';
        detailInfo.AccountProviderId = '654321';
        detailInfo.AccountType = 'testType';
        detailInfo.WireContext = 'testContext';
        detailInfo.SearchDate = Datetime.now();
        detailInfo.IDList = biIDList;

        bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord testRecord = new bridgerinsightLexisnexisComWebservice.ArrayOfBIRecord();
        List<bridgerinsightLexisnexisComWebservice.BIRecord> recordArray = new List<bridgerinsightLexisnexisComWebservice.BIRecord>();
        testRecord.Record = recordArray;
        
        bridgerinsightLexisnexisComWebservice.BIRecord newRecord = new bridgerinsightLexisnexisComWebservice.BIRecord();
        newRecord.Status = NO_RESULTS;
        newRecord.record = 123456789;
        newRecord.RequestIndex = 1;
        newRecord.ResultID = 1232132123;
        newRecord.RecordDetailInfo=detailInfo;
        
        bridgerinsightLexisnexisComWebservice.BIClientReference testReference = new bridgerinsightLexisnexisComWebservice.BIClientReference();
        testReference.Reference = 'testReference';
        
        bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires testDay = new bridgerinsightLexisnexisComWebservice.BIDaysUntilPasswordExpires();
        testDay.Days = 10;
        
        respEle.SearchResult = x_respo;
        System.debug('respEle ' + respEle);
        return respEle;
    }

    public static bridgerinsightLexisnexisComWebservice.SearchResponse_element initialiseBridgerInsightCalloutError(Id oppId, Id accId) {
        bridgerinsightLexisnexisComWebservice.SearchResponse_element respEle = initialiseBridgerInsight(oppID, accId);
        respEle.SearchResult.Error.Code = 400;
        respEle.SearchResult.Error.Message = 'callout failed';
        return respEle;
    }
}