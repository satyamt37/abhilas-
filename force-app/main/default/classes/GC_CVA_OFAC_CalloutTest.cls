@IsTest
public with sharing class GC_CVA_OFAC_CalloutTest {
    public static Final String UNISON_CUSTOMER_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Unison Customer', 'GC_CVA_CreateQuoteController');
    public static Final String AFTERMARKET_PROSPECT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
    static public String testSource = 'US_CFAS_OU';
    static public String testCountry = 'US';  
    
    @TestSetup
    public static void setupTestData(){
        List<Account> accs = new List<Account>();
        Account uniAcc = new Account();
        Account ampAcc = new Account();
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        Id prospectCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(AFTERMARKET_PROSPECT_RECORD_TYPE).getRecordTypeId();

        
        uniAcc.Name = 'Test Unison Customer';
        uniAcc.CurrencyIsoCode = 'USD';
        uniAcc.RecordTypeId = unisonCustomerAccountTypeId;
        uniAcc.Account_Country__c = testCountry;
        uniAcc.SOURCE__c = testSource;
        uniAcc.BillingState = 'MN';
        uniAcc.BillingCountry = 'US';
        uniAcc.Account_Ship_To_State_Province__c = 'MN';
        uniAcc.Account_Ship_To_Country__c = 'US';
        accs.add(uniAcc);

        ampAcc.Name = 'Test Prospect Customer';
        ampAcc.CurrencyIsoCode = 'USD';
        ampAcc.RecordTypeId = prospectCustomerAccountTypeId;
        ampAcc.Account_Country__c = testCountry;
        ampAcc.SOURCE__c = testSource;
        ampAcc.BillingState = 'MN';
        ampAcc.BillingCountry = 'US';
        ampAcc.Account_Ship_To_State_Province__c = 'MN';
        ampAcc.Account_Ship_To_Country__c = 'US';
        accs.add(ampAcc);
        insert accs;
        System.debug('Test Unison Account: ' + uniAcc);
        System.debug('Test Prospect Account: ' + ampAcc);

        // For Opportunity
        List<Opportunity> opps = new List<Opportunity>();
        Opportunity uniOpp = new Opportunity();
        Opportunity ampOpp = new Opportunity();
        Id standardOpportunityRecordTYpeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Opportunity', TA_Cls_OppTriggerHelper.STANDARD_OPPORTUNITY_RECORDTYPE_DEVELOPER_NAME).Id;

        uniOpp.Name='unison test opp';        
        uniOpp.CurrencyIsoCode='USD';
        uniOpp.AccountId = uniAcc.Id;
        uniOpp.CloseDate=System.Today();
        uniOpp.NextStep='Next';
        uniOpp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        uniOpp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        uniOpp.Description='testing';
        uniOpp.Expiration_Date__c = System.Today();
        uniOpp.RecordTypeId = standardOpportunityRecordTYpeId;
        uniOpp.CVA_Contact_First_Name__c = 'Tester';
        uniOpp.CVA_Contact_Last_Name__c = 'Testerson';
        opps.add(uniOpp);

        ampOpp.Name='prospect test opp';        
        ampOpp.CurrencyIsoCode='USD';
        ampOpp.AccountId = uniAcc.Id;
        ampOpp.CloseDate=System.Today();
        ampOpp.NextStep='Next';
        ampOpp.StageName=TA_Cls_OppTriggerHelper.OPPORTUNITY_STAGE_OPPORTUNITY;
        ampOpp.Detailed_Reason_for_Loss__c='DelayInInvoice';
        ampOpp.Description='testing';
        ampOpp.Expiration_Date__c = System.Today();
        ampOpp.RecordTypeId = standardOpportunityRecordTYpeId;
        ampOpp.CVA_Contact_First_Name__c = 'Tester';
        ampOpp.CVA_Contact_Last_Name__c = 'Testerson';
        opps.add(ampOpp);

        insert opps;

        GP_Properties__c gp=new GP_Properties__c();
        gp.Name='GC_CA_Web_CLEARID_DPENV';
        gp.Long_Value__c='/PRE';
        gp.value__c='/PRE';
        insert gp;
            
        GP_Properties__c gp1=new GP_Properties__c();
        gp1.Name='GC_CA_Web_IDCheck';
        gp1.value__c='/searchPerson';
        insert gp1;

        Group gp2;

        try{
            gp2 = [
                SELECT Id FROM Group
                WHERE DeveloperName = 'CFAS_CatCVA_Origination'
                AND Type = 'Queue'
            ];
        } catch(Exception e){

        }
        if(gp2==null){
            gp2 = new Group(
                Name = 'CFAS_CatCVA_Origination',
                DeveloperName = 'CFAS_CatCVA_Origination',
                Type = 'Queue'
            );
            insert gp2;
        }
        List<GC_CVA_Feature_Active__c> testSettings = new List<GC_CVA_Feature_Active__c>();
        testSettings.add(
            new GC_CVA_Feature_Active__c(
                Name = 'Send_Bridger_Callout',
                Active__c = true
            )
        );
        insert testSettings;
    }

    @IsTest
    static void testUnisonAccount() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'unison test opp'];
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(opp.Id, opp.AccountId)));
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals(false, ofacs[0].OFAC_Fail__c);
    }

    @IsTest
    static void testProspectAccount() {
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'prospect test opp'];
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(opp.Id, opp.AccountId)));
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals(false, ofacs[0].OFAC_Fail__c);
    }

    @IsTest
    static void testSanctionedResult(){
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'prospect test opp'];
        String CUSTOMER_SCREENING_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Screening', null);
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsightFail(opp.Id, opp.AccountId)));
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals(true, ofacs[0].OFAC_Fail__c);
        System.assertEquals(1, [SELECT Id FROM Case WHERE Type = :CUSTOMER_SCREENING_CASETYPE LIMIT 1].size());
    }

    @IsTest
    static void testErrorResponse(){
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'prospect test opp'];
        String CUSTOMER_SCREENING_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Screening', null);
        Test.startTest();
        Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsightCalloutError(opp.Id, opp.AccountId)));
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        opp = [SELECT Id, AccountId, OFAC_Callout_Failed__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(0, ofacs.size());
        System.assertEquals(true, opp.OFAC_Callout_Failed__c);
        System.assertEquals(1, [SELECT Id FROM Case WHERE Type = :CUSTOMER_SCREENING_CASETYPE LIMIT 1].size());
    }

    @IsTest
    static void testCalloutFailure(){
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'prospect test opp'];
        String CUSTOMER_SCREENING_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Screening', null);
        Test.startTest();
        // Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(opp.Id, opp.AccountId)));
        // don't set a mock so the callout will fail
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        opp = [SELECT Id, AccountId, OFAC_Callout_Failed__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(0, ofacs.size());
        System.assertEquals(true, opp.OFAC_Callout_Failed__c);
        System.assertEquals(1, [SELECT Id FROM Case WHERE Type = :CUSTOMER_SCREENING_CASETYPE LIMIT 1].size());
    }

    @IsTest
    static void testCalloutDisabled(){
        try {
            GC_CVA_Feature_Active__c setting = [SELECT Id, Name, Active__c FROM GC_CVA_Feature_Active__c WHERE Name = 'Send_Bridger_Callout'];
            setting.Active__c = false;
            update setting;
        } catch(Exception e){
            // setting doesn't exist
        }
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'prospect test opp'];
        String CUSTOMER_SCREENING_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Screening', null);
        Test.startTest();Test.setMock(WebServiceMock.class, new WebServiceMockImpl1(initialiseBridgerInsight(opp.Id, opp.AccountId)));
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        opp = [SELECT Id, AccountId, OFAC_Callout_Failed__c FROM Opportunity WHERE Id = :opp.Id];
        System.assertEquals(0, ofacs.size());
        System.assertEquals(true, opp.OFAC_Callout_Failed__c);
        System.assertEquals(1, [SELECT Id FROM Case WHERE Type = :CUSTOMER_SCREENING_CASETYPE LIMIT 1].size());
    }

    @IsTest
    static void testResolvedRecord(){
        Opportunity opp = [SELECT Id, AccountId FROM Opportunity WHERE Name = 'unison test opp'];
        Database.insert(new OFAC_Result__c(
            Name__c = 'Test',
            OFAC_Fail__c = true,
            Status__c = 'Test Unison Customer :: failed :: Tester Testerson :: failed',
            Resolved__c = true,
            Resolved_By__c = 'Me',
            Resolution_Comments__c = 'Blah blah blah',
            Aftermarkt_Opprtunity__c = opp.Id,
            Date_Resolved__c = Date.today()
        ));
        Test.startTest();
        GC_CVA_OFAC_Callout.invokeBridger(opp.Id);
        Test.stopTest();
        List<OFAC_Result__c> ofacs = [SELECT Id, Aftermarkt_Opprtunity__c, OFAC_Fail__c, Resolved__c FROM OFAC_Result__c WHERE Aftermarkt_Opprtunity__c = :opp.Id];
        System.assertEquals(1, ofacs.size());
        System.assertEquals(true, ofacs[0].OFAC_Fail__c);
        System.assertEquals(true, ofacs[0].Resolved__c);
    }

    public static  bridgerinsightLexisnexisComWebservice.SearchResponse_element initialiseBridgerInsight(Id oppID, Id accId){
        bridgerinsightLexisnexisComWebservice.SearchResponse_element respEle=new bridgerinsightLexisnexisComWebservice.SearchResponse_element();
        String NO_RESULTS = GC_CVA_Utilities.getSetting('Setting', 'OFAC_No_Results', null);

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
        biID.Number_x = String.valueOf(oppID);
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

    public static bridgerinsightLexisnexisComWebservice.SearchResponse_element initialiseBridgerInsightFail(Id oppId, Id accId) {
        bridgerinsightLexisnexisComWebservice.SearchResponse_element respEle = initialiseBridgerInsight(oppID, accId);
        for(bridgerinsightLexisnexisComWebservice.BIRecord rec : respEle.SearchResult.RecordList.Record){
            rec.Status = 'Failed response';
            rec.WatchList.Status = 'Failed response';
        }
        return respEle;
    }
}