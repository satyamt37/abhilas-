@IsTest
public class GC_CVA_ManageContractsTest {
    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.generateServiceIntervalTestData();
    }

    @IsTest
    static void testGetContracts() {
      Test.startTest();
        List<Asset__c> assets = [
            SELECT Id, Account__c, SerialNumber__c, Contract_Number__c, Preventative_Maintenance__c, CVA_Years__c FROM Asset__c
        ];
        Asset__c testAsset = assets[0];
        String pmName = 'Parts Kits';
        String term = '3';
        testAsset.Preventative_Maintenance__c = pmName;
        testAsset.CVA_Years__c = term;
        update testAsset;
        List<Contract_c__c> contracts = [
            SELECT Id, Account__c, Dealer_Name__c FROM Contract_c__c WHERE Id = :testAsset.Contract_Number__c
        ];
        Contract_c__c testContract = contracts[0];
        testContract.CVA_Booking_Date__c = Date.today();
        update testContract;
        List<User> users = [
            SELECT Id, AccountId, ContactId FROM User WHERE AccountId = :testContract.Dealer_Name__c
        ];
        User testUser = users[0];
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        List<SObject> shares = new List<SObject>();
        shares.add(
            new Asset__Share(
                ParentId=testAsset.Id,
                AccessLevel='Read',
                RowCause='Manual',
                UserOrGroupId=testUser.Id
            )
        );
        shares.add(
            new Contract_c__Share(
                ParentId=testContract.Id,
                AccessLevel='Read',
                RowCause='Manual',
                UserOrGroupId=testUser.Id
            )
        );
        insert shares;
        List<GC_CVA_ManageContractsController.ContractDetail> nullContracts;
        List<GC_CVA_ManageContractsController.ContractDetail> validContracts;
        List<GC_CVA_ManageContractsController.ContractDetail> invalidContracts;
        GC_CVA_ManageContractsController.SearchParams params = new GC_CVA_ManageContractsController.SearchParams();
      
        System.runAs(testUser){
            nullContracts = GC_CVA_ManageContractsController.getContracts(params);
            params.customerName = testContract.Account__c;
            params.serialNumber = testAsset.SerialNumber__c;
            params.preventMaint = pmName;
            params.startDate = String.valueOf(Date.today().addDays(-1));
            params.endDate = String.valueOf(Date.today().addDays(1));
            params.term = term;
            validContracts = GC_CVA_ManageContractsController.getContracts(params);
            params.startDate = '2022-08-03';
            params.endDate = '2022-08-03';
            invalidContracts = GC_CVA_ManageContractsController.getContracts(params);
        }
        Test.stopTest();
        Assert.areEqual(1, nullContracts.size());
        Assert.areEqual(1, validContracts.size());
        Assert.areEqual(0, invalidContracts.size());
    }

    @IsTest
    static void testGetContractsInternal() {
      Test.startTest();
        List<Asset__c> assets = [
            SELECT Id, Account__c, SerialNumber__c, Contract_Number__c, Preventative_Maintenance__c, CVA_Years__c FROM Asset__c
        ];
        Asset__c testAsset = assets[0];
        String pmName = 'Parts Kits';
        String term = '3';
        testAsset.Preventative_Maintenance__c = pmName;
        testAsset.CVA_Years__c = term;
        update testAsset;
        List<Contract_c__c> contracts = [
            SELECT Id, Account__c, Dealer_Name__c FROM Contract_c__c WHERE Id = :testAsset.Contract_Number__c
        ];
        Contract_c__c testContract = contracts[0];
        testContract.CVA_Booking_Date__c = Date.today();
        update testContract;
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        List<GC_CVA_ManageContractsController.ContractDetail> nullContracts;
        List<GC_CVA_ManageContractsController.ContractDetail> validContracts;
        List<GC_CVA_ManageContractsController.ContractDetail> invalidContracts;
        GC_CVA_ManageContractsController.SearchParams params = new GC_CVA_ManageContractsController.SearchParams();
      
        System.runAs(testUser){
            nullContracts = GC_CVA_ManageContractsController.getContracts(params);
            params.customerName = testContract.Account__c;
            params.dealerName = testContract.Dealer_Name__c;
            params.serialNumber = testAsset.SerialNumber__c;
            params.preventMaint = pmName;
            params.term = term;
            params.startDate = String.valueOf(Date.today().addDays(-1));
            params.endDate = String.valueOf(Date.today().addDays(1));
            validContracts = GC_CVA_ManageContractsController.getContracts(params);
            params.dealerName = testAsset.Account__c;
            params.startDate = '2022-08-03';
            params.endDate = '2022-08-03';
            invalidContracts = GC_CVA_ManageContractsController.getContracts(params);
        }
        Test.stopTest();
        Assert.areEqual(1, nullContracts.size());
        Assert.areEqual(1, validContracts.size());
        Assert.areEqual(0, invalidContracts.size());
    }

    @IsTest
    static void testSearchByCustomerName() {
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            Test.startTest();
            List<Account> customers = GC_CVA_ManageContractsController.searchByCustomer('Test Customer');
            Test.stopTest();
            Assert.areEqual(1, customers.size());
        }
    }

    @IsTest
    static void testSearchByDealerName() {
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            Test.startTest();
            List<Account> dealers = GC_CVA_ManageContractsController.searchByDealer('Test Dealer');
            Test.stopTest();
            Assert.areEqual(1, dealers.size());
        }
    }
    
    @IsTest
    static void testSearchByDealerCode() {
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        System.runAs(testUser){
            Test.startTest();
            List<Account> dealers = GC_CVA_ManageContractsController.searchByDealer('TD0');
            Test.stopTest();
            Assert.areEqual(1, dealers.size());
        }
    }

    @IsTest
    static void testSearchBySerialNumber() {
        List<Asset__c> assets = [
            SELECT Id, Account__c, SerialNumber__c, Contract_Number__c FROM Asset__c
        ];
        Asset__c testAsset = assets[0];
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(UserInfo.getUserId());
        Test.startTest();
        List<Asset__c> result = GC_CVA_ManageContractsController.searchBySerialNumber(testAsset.SerialNumber__c);
        Test.stopTest();
        Assert.areEqual(3, result.size());
    }
}