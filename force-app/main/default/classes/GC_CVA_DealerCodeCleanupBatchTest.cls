@IsTest 
public with sharing class GC_CVA_DealerCodeCleanupBatchTest {
    public static GC_CVA_DealerCodeCleanupBatch nextBatch;
    public static Boolean holdForTesting = false;
    
    @IsTest
    static void serviceIntervalContextTest(){
        String context = 'Service_Intervals';
        GC_CVA_DealerCodeCleanup__mdt record = GC_CVA_DealerCodeCleanup__mdt.getInstance(context);
        if(record!=null){
            holdForTesting = true;
            GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateServiceIntervalTestData();
            Map<Id, String> dealerCodeMap = new Map<Id, String>();
            for(User u : [SELECT Id, AccountId, Account.Dealer_Code_del__c FROM User WHERE Id IN :testData.dealers]){
                dealerCodeMap.put(u.AccountId, u.Account.Dealer_Code_del__c);
            }
            for(Case c : testData.cases){
                c.CVA_Dealer_Code__c = null;
                c.CVA_Interval_Expiration_Date__c = null;
            }
            Test.startTest();
            update testData.cases;
            GC_CVA_DealerCodeCleanupBatch testBatch = new GC_CVA_DealerCodeCleanupBatch(context);

            // handled this way instead of executing the batch to prevent System.NoAccessException during deployments
                String queryString = GC_CVA_DealerCodeCleanupBatch.generateQuery(testBatch);
                GC_CVA_DealerCodeCleanupBatch.updateDealerCodes(Database.query(queryString), testBatch);
            
            Test.stopTest();
            for(Case c : [SELECT Id, Dealer_Name__c, CVA_Dealer_Code__c, CVA_Interval_Expiration_Date__c FROM Case WHERE Id IN :testData.cases]){
                Assert.isNotNull(c.CVA_Dealer_Code__c, 'verify that CVA_Dealer_Code__c was set on the case');
                Assert.isNotNull(c.CVA_Interval_Expiration_Date__c, 'verify that CVA_Expiration_Date__c was set on the case');
                Assert.areEqual(dealerCodeMap.get(c.Dealer_Name__c), c.CVA_Dealer_Code__c, 'verify that the case has the right CVA_Dealer_Code__c value');
            }
        }
    }

    @IsTest
    static void cvaQuoteContextTest(){
        String context = 'CVA_Quotes';
        GC_CVA_DealerCodeCleanup__mdt record = GC_CVA_DealerCodeCleanup__mdt.getInstance(context);
        if(record!=null){
            holdForTesting = true;
            GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateCvaQuoteTestData();
            Map<Id, String> dealerCodeMap = new Map<Id, String>();
            for(User u : [SELECT Id, AccountId, Account.Dealer_Code_del__c FROM User WHERE Id IN :testData.dealers]){
                dealerCodeMap.put(u.AccountId, u.Account.Dealer_Code_del__c);
            }
            for(Opportunity opp : testData.opportunities){
                opp.CVA_Dealer_Code__c = null;
            }
            Test.startTest();
            update testData.opportunities;
            GC_CVA_DealerCodeCleanupBatch testBatch = new GC_CVA_DealerCodeCleanupBatch(context);
            
            // handled this way instead of executing the batch to prevent System.NoAccessException during deployments
                String queryString = GC_CVA_DealerCodeCleanupBatch.generateQuery(testBatch);
                GC_CVA_DealerCodeCleanupBatch.updateDealerCodes(Database.query(queryString), testBatch);
            
            Test.stopTest();
            for(Opportunity opp : [SELECT Id, Dealer__c, CVA_Dealer_Code__c FROM Opportunity WHERE Id IN :testData.opportunities]){
                Assert.isNotNull(opp.CVA_Dealer_Code__c, 'verify that CVA_Dealer_Code__c was set on the opportunity');
                Assert.areEqual(dealerCodeMap.get(opp.Dealer__c), opp.CVA_Dealer_Code__c, 'verify that the opportunity has the right CVA_Dealer_Code__c value');
            }
        }
    }

    @IsTest
    static void cvaContractsTest(){
        String context = 'CVA_Contracts';
        GC_CVA_DealerCodeCleanup__mdt record = GC_CVA_DealerCodeCleanup__mdt.getInstance(context);
        if(record!=null){
            holdForTesting = true;
            GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateServiceIntervalTestData();
            Map<Id, String> dealerCodeMap = new Map<Id, String>();
            for(User u : [SELECT Id, AccountId, Account.Dealer_Code_del__c FROM User WHERE Id IN :testData.dealers]){
                dealerCodeMap.put(u.AccountId, u.Account.Dealer_Code_del__c);
            }
            List<Contract_c__c> testContracts = new List<Contract_c__c>();
            for(CaseContract__c ctract : [
                SELECT Case__c, Contract__c
                FROM CaseContract__c
                WHERE Case__c IN :testData.cases
            ]){
                testContracts.add(
                    new Contract_c__c(
                        Id = ctract.Contract__c,
                        CVA_Dealer_Code__c = null
                    )
                );
            }
            Test.startTest();
            //update testContracts;
            GC_CVA_DealerCodeCleanupBatch testBatch = new GC_CVA_DealerCodeCleanupBatch(context);
            
            // handled this way instead of executing the batch to prevent System.NoAccessException during deployments
                String queryString = GC_CVA_DealerCodeCleanupBatch.generateQuery(testBatch);
                GC_CVA_DealerCodeCleanupBatch.updateDealerCodes(Database.query(queryString), testBatch);
            
            Test.stopTest();
            for(Contract_c__c ctract : [SELECT Id, Dealer_Name__c, CVA_Dealer_Code__c FROM Contract_c__c WHERE Id IN :testContracts]){
                Assert.isNotNull(ctract.CVA_Dealer_Code__c, 'verify that CVA_Dealer_Code__c was set on the contract');
                Assert.areEqual(dealerCodeMap.get(ctract.Dealer_Name__c), ctract.CVA_Dealer_Code__c, 'verify that the contract has the right CVA_Dealer_Code__c value');
            }
        }
    }

    @IsTest
    static void bogusContextTest(){
        String context = 'BOGUS_VALUE';
        Test.startTest();
        try{
            GC_CVA_DealerCodeCleanupBatch testBatch = new GC_CVA_DealerCodeCleanupBatch(context);
            Assert.fail('This should throw an exception');
        } catch(Exception e){
            Assert.isInstanceOfType(e, GC_CVA_DealerCodeCleanupBatch.GC_CVA_DealerCodeCleanupBatchException.class);
        }
        Test.stopTest();
    }

    @IsTest
    static void gcCvaDealerCodeCleanupTest(){
        nextBatch = null;
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
        List<Opportunity> opportunities = GC_CVA_TestUtilities.generateCvaQuotes(dealers, customers);
        List<Id> acctIds = new List<Id>();
        for(Case c : cases){
            c.CVA_Dealer_Code__c = null;
        }
        for(Opportunity o : opportunities) {
            o.CVA_Dealer_Code__c = null;
        }
        for(User u : [SELECT Id, AccountId FROM User WHERE Id IN :dealers]){
            acctIds.add(u.AccountId);
        }
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for(CaseContract__c ctract : [
            SELECT Case__c, Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :cases
        ]){
            contracts.add(
                new Contract_c__c(
                    Id = ctract.Contract__c,
                    CVA_Dealer_Code__c = null
                )
            );
        }
        Test.startTest();
        update cases;
        update opportunities;
        //update contracts;
        GC_CVA_DealerCodeCleanupBatch.gcCvaDealerCodeCleanup(acctIds);
        Test.stopTest();
        Assert.isNotNull(nextBatch);
    }

    @IsTest
    static void handleRerunTest(){
        nextBatch = null;
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
        List<Opportunity> opportunities = GC_CVA_TestUtilities.generateCvaQuotes(dealers, customers);
        List<Id> acctIds = new List<Id>();
        for(Case c : cases){
            c.CVA_Dealer_Code__c = null;
        }
        for(Opportunity o : opportunities) {
            o.CVA_Dealer_Code__c = null;
        }
        for(User u : [SELECT Id, AccountId FROM User WHERE Id IN :dealers]){
            acctIds.add(u.AccountId);
        }
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for(CaseContract__c ctract : [
            SELECT Case__c, Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :cases
        ]){
            contracts.add(
                new Contract_c__c(
                    Id = ctract.Contract__c,
                    CVA_Dealer_Code__c = null
                )
            );
        }
        Test.startTest();
        update cases;
        update opportunities;
        //update contracts;
        String context = [SELECT Id, DeveloperName FROM GC_CVA_DealerCodeCleanup__mdt LIMIT 1].DeveloperName;
        GC_CVA_DealerCodeCleanupBatch testBatch = new GC_CVA_DealerCodeCleanupBatch(context);
        testBatch.forceRerun = true;
        GC_CVA_DealerCodeCleanupBatch.handleRerun(testBatch.context, testBatch.forceRerun);
        Test.stopTest();
        Assert.isNotNull(nextBatch);
    }
    
    @IsTest
    static void executeBatchJobTest() {
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
        List<Opportunity> opportunities = GC_CVA_TestUtilities.generateCvaQuotes(dealers, customers);
        List<CaseContract__c> caseContracts = [SELECT Case__c, Contract__c FROM CaseContract__c WHERE Case__c IN :cases];
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        String context = [SELECT DeveloperName FROM GC_CVA_DealerCodeCleanup__mdt LIMIT 1].DeveloperName;
        Test.startTest();
        update cases;
        update opportunities;
        update contracts;

        GC_CVA_DealerCodeCleanupBatch batch = new GC_CVA_DealerCodeCleanupBatch(context);
        Database.executeBatch(batch, 200);
        Test.stopTest();

        List<Case> updatedCases = [SELECT Id, Dealer_Code__c FROM Case WHERE Id IN :cases];
        for (Case c : updatedCases) {
            System.assertNotEquals(null, c.Dealer_Code__c, 'Dealer_Code__c should be populated by batch');
        }
    }




}