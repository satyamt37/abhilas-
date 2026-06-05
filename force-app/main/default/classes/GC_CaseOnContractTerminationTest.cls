@IsTest
public with sharing class GC_CaseOnContractTerminationTest {

    @IsTest
    static void testBatchable() {
        // Create Account
        Account account = GP_TestData.createTestAccount('Customer_Account_Type');
        
        // Create User
        User u = GP_TestData.createTestAdminUser('testUser');
        u.FPD_Office__c = 'Support';
        u.Business_Division__c = 'Support';
        u.Country = 'US';
        u.Country__c = 'US';
        update u;
        
        // Create Contracts
        List<contract_c__c> contracts = new List<contract_c__c>();
        contract_c__c contract1 = new contract_c__c(
            Account__c = account.Id,
            Termination_Date__c = Date.today().addDays(180),
            Product_Description__c = 'OperatingLease-FixRate-100',
            SOURCE__c = 'MX_CFMS_OU',
            Contract_Status__c = 'BOOKED',
            Purchase_Option_Amount__c = 1000,
            Book_Classification__c = 'Direct Finance Lease'
        );
        
        contract_c__c contract2 = new contract_c__c(
            Account__c = account.Id,
            Termination_Date__c = Date.today().addDays(180),
            Product_Description__c = 'Retail-Direct Finance Lease-FixRate-300',
            SOURCE__c = 'IE_CFIP_OU',
            Contract_Status__c = 'BOOKED',
            Purchase_Option_Amount__c = 1050,
            Book_Classification__c = 'Operating Lease'
        );
        
        contracts.add(contract1);
        contracts.add(contract2);
        insert contracts;
        
        // Create related Asset records for Contract1
        List<Asset__c> assets = new List<Asset__c>();
        Asset__c asset1 = new Asset__c(
            Contract_Number__c = contract1.Id,
            Purchase_Option_Amount__c = 1000
        );
        assets.add(asset1);
        insert assets;
        
        // Run Batchable Class
        Test.startTest();
        System.runAs(u) {
            Database.executeBatch(new GC_CaseOnContractTermination());
        }
        Test.stopTest();
    }

    @IsTest
    static void testSchedule() {
        // Schedule Test
        Test.startTest();
        GC_CaseOnContractTermination sh1 = new GC_CaseOnContractTermination();
        String sch = '0 0 23 * * ?';
        System.schedule('Test status Check', sch, sh1);
        Test.stopTest();
    }
}