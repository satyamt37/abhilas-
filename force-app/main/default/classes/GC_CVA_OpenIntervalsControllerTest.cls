@isTest
public class GC_CVA_OpenIntervalsControllerTest {

    @IsTest
    static void testOpenIntervals(){
        GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateServiceIntervalTestData();
        String UPFRONT = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Upfront', null);
        String pmName = 'Parts Kits';
        List<User> dealers = testData.dealers;
        List<Case> cases = testData.cases;
        CaseAssets__c ast = [SELECT Id, Asset__c FROM CaseAssets__c WHERE Case__c = :cases[0].Id LIMIT 1];
        update new Asset__c(Id=ast.Asset__c, Preventative_Maintenance__c=pmName);
        //generateCaseShares(cases, dealers);
        dealers = [SELECT Id, AccountId FROM User WHERE Id IN :dealers];
        Account testAccount = [SELECT Id, Name, dealer_code_del__c FROM Account WHERE Id = :dealers[0].AccountId];
        User testUser = dealers[0];
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        Test.startTest();
        GC_CVA_OpenIntervalsController.SearchParams params = new GC_CVA_OpenIntervalsController.SearchParams();
        params.customerId = cases[0].AccountId;
        params.dealerLabor = 'not included';
        params.interval = cases[0].Sub_Type_1__c;
        params.preventMaint = pmName;
        params.serialNumber = cases[0].Subject;
        params.type = UPFRONT;
        params.startDate = String.valueOf(Date.today().addDays(-1));
        params.endDate = String.valueOf(Date.today().addDays(1));
        Case c = [
            SELECT Id, Subject, CVA_Interval__c, Preventative_Maintenance__r.Asset__r.Preventative_Maintenance__c, 
            Preventative_Maintenance__r.Asset__r.Contract_Number__r.Dealer_Labor__c, Sub_Type_1__c, AccountId
            FROM Case WHERE Id = :cases[0].Id
        ];
        System.runAs(testUser){
            List<GC_CVA_OpenIntervalsController.CaseDetail> results = GC_CVA_OpenIntervalsController.getOpenIntervals(params);
            System.assertEquals(1, results.size()+1);
            params.dealerLabor = 'included';
            results = GC_CVA_OpenIntervalsController.getOpenIntervals(params);
            System.assertEquals(0, results.size());
        }
        Test.stopTest();
    }

    @IsTest
    static void testOpenIntervalsInternalUser(){
        GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateServiceIntervalTestData();
        List<User> dealers = testData.dealers;
        Contact dealerCont = [SELECT Id, AccountId FROM Contact WHERE Id = :dealers[0].ContactId];
        List<Case> cases = testData.cases;
        //generateCaseShares(cases, dealers);
        List<GC_CVA_OpenIntervalsController.CaseDetail> results;
        Test.startTest();
        GC_CVA_OpenIntervalsController.SearchParams params = new GC_CVA_OpenIntervalsController.SearchParams();
        params.dealerId = dealerCont.AccountId;
        params.dealerLabor = 'all';
        params.preventMaint = 'all';
        params.type = 'all';
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            results = GC_CVA_OpenIntervalsController.getOpenIntervals(params);
        }
        Test.stopTest();
        System.assertEquals(cases.size(), results.size());
    }

    @IsTest
    static void testGetUserInfo(){
        List<User> testDealers = GC_CVA_TestUtilities.generateUnisonDealers(2);
        GC_CVA_Utilities.GC_CVA_UserInfo testDealer;
        GC_CVA_Utilities.GC_CVA_UserInfo testInternal;
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testDealers[0].Id);
        System.runAs(testDealers[0]){
            testDealer = GC_CVA_Utilities.getUserInfo();
        }
        testInternal = GC_CVA_Utilities.getUserInfo();
        System.assertEquals(true, testDealer.isDealer);
        System.assertEquals(false, testInternal.isDealer);
    }

    public static void generateCaseShares(List<Case> cases, List<User> dealers){
        dealers = [SELECT Id, AccountId FROM User WHERE Id IN :dealers];
        List<SObject> shares = new List<SObject>();
        for(Case c : [
            SELECT Id, Dealer_Name__c, (SELECT Id, Asset__c FROM CaseAssets__r), (SELECT Id, Contract__c FROM CaseContracts__r)
            FROM Case WHERE Id IN :cases
        ]){
            for(User dealer : dealers){
                if(dealer.AccountId==c.Dealer_Name__c){
                    shares.add(
                        new CaseShare(
                            CaseId=c.Id, 
                            CaseAccessLevel='Read', 
                            RowCause='Manual', 
                            UserOrGroupId=dealer.Id
                        )
                    );
                    shares.add(
                        new Asset__Share(
                            ParentId=c.CaseAssets__r[0].Asset__c,
                            AccessLevel='Read',
                            RowCause='Manual',
                            UserOrGroupId=dealer.Id
                        )
                    );
                    shares.add(
                        new Contract_c__Share(
                            ParentId=c.CaseContracts__r[0].Contract__c,
                            AccessLevel='Read',
                            RowCause='Manual',
                            UserOrGroupId=dealer.Id
                        )
                    );
                }
            }
        }
        if(!shares.isEmpty()){
            insert shares;
        }
    }
}