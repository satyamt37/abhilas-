@IsTest
public class THelper_CNTR_AccountESigStatusUpdater_UT {
    private static Logger logger = new Logger(THelper_CNTR_AccountESigStatusUpdater.class);

    // Insert Test Data
    @TestSetup
    public static void setup() {
        Profile adminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User user1 = new User(LastName = 'Test',
                            FirstName='User',
                            Alias = 'TEST',
                            Email = 'test.user@asdf.com',
                            Username = 'test.user@asdf.com',
                            ProfileId = adminProfileId.id,
                            TimeZoneSidKey = 'GMT',
                            LanguageLocaleKey = 'en_US',
                            EmailEncodingKey = 'UTF-8',
                            LocaleSidKey = 'en_US',
                            Country__c='US',
                            FPD_Office__c='NABC',
                            Business_Division__c='Legal'
                            );
        insert user1;
        DateTime start = System.now();
        logger.debug('Starting test data creation ...');

        // - X accounts with Y contracts each
        // - X / 4 accounts: E-Signature = true,  1 E-Signature contract
        // - X / 4 accounts: E-Signature = false, 0 E-Signature contracts
        // - X / 4 accounts: E-Signature = true,  0 E-Signature contracts
        // - X / 4 accounts: E-Signature = false, 1 E-Signature contract
        Integer numberOfAccounts = 100;
        Integer contractsPerAccount = 3;

        List<Account> accounts = new List<Account>();
        accounts.addAll(
            setESignatureStatus(buildAccounts(numberOfAccounts / 2), false)
        );
        accounts.addAll(
            setESignatureStatus(buildAccounts(numberOfAccounts / 2), true)
        );
        insert accounts;

        System.assertEquals(numberOfAccounts, accounts.size());

        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for (Integer i = 0; i < numberOfAccounts; i++) {
            for (Integer j = 0; j < contractsPerAccount; j++) {
                Contract_c__c contract = new Contract_c__c(
                    Account__c = accounts[i].ID,

                    // Only enable E-Signature for one contract per account,
                    // and only do it on every other account
                    E_Signature__c = (
                        Math.mod(i, 2) == 0 &&
                        j == 0
                    )
                );
                contracts.add(contract);
            }
        }
        insert contracts;

        System.assertEquals(
            numberOfAccounts * contractsPerAccount,
            contracts.size()
        );

        verifyTestData(accounts, contracts);

        DateTime finish = System.now();
        Long elapsedSeconds = (finish.getTime() - start.getTime()) / 1000;
        logger.debug(
            'Test data created. Elapsed time: ' +
            String.valueOf(elapsedSeconds) + 'seconds'
        );
    }
   
    @IsTest
    public static void eSigUnchanged_accountUnaffected() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, E_Signature__c
                FROM Contract_c__c
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    E_Signature__c = contract.E_Signature__c,
                    Non_Accrual_Flag__c = true
                ));
            }

            List<Account> accountsBeforeUpdate = getAccountsForContracts(updatedContracts);

            Test.startTest();

            THelper_CNTR_AccountESigStatusUpdater.updateStatuses(
                updatedContracts,
                originalContractsById
            );

            Test.stopTest();

            Map<ID, Account> accountsAfterUpdateById = new Map<ID, Account>(
                getAccountsForContracts(updatedContracts)
            );

            for (Account original : accountsBeforeUpdate) {
                Account updated = accountsAfterUpdateById.get(original.ID);
                if (original.E_Signature__c != updated.E_Signature__c) {
                    System.assert(
                        false,
                        'Account E-Signature status was not supposed to change, ' +
                        'but changed from ' + String.valueOf(original.E_Signature__c) + ' ' +
                        'to ' + String.valueOf(updated.E_Signature__c)
                    );
                }
            }
        }
    }

    @IsTest
    public static void eSigChanged_accountESigTrueAndHasESigContracts_accountUnaffected() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, E_Signature__c
                FROM Contract_c__c
                WHERE E_Signature__c = FALSE
                AND Account__r.E_Signature__c = TRUE
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    E_Signature__c = true
                ));
            }
            update updatedContracts;

            Test.startTest();
            THelper_CNTR_AccountESigStatusUpdater.updateStatuses(
                updatedContracts,
                originalContractsById
            );
            Test.stopTest();

            List<Account> updatedAccounts = getAccountsForContracts(updatedContracts);
            for (Account a : updatedAccounts) {
                System.assertEquals(true, a.E_Signature__c);
            }
        }
    }

    @IsTest
    public static void eSigChanged_accountESigTrueAndHasNoESigContracts_accountSetToFalse() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, E_Signature__c
                FROM Contract_c__c
                WHERE E_Signature__c = TRUE
                AND Account__r.E_Signature__c = TRUE
            ]);
            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    E_Signature__c = false
                ));
            }
            update updatedContracts;

            Test.startTest();
            THelper_CNTR_AccountESigStatusUpdater.updateStatuses(
                updatedContracts,
                originalContractsById
            );
            Test.stopTest();

            List<Account> updatedAccounts = getAccountsForContracts(updatedContracts);
            for (Account a : updatedAccounts) {
                System.assertEquals(false, a.E_Signature__c);
            }
        }
    }

    @IsTest
    public static void eSigChanged_accountESigFalseAndHasNoESigContracts_accountUnaffected() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, E_Signature__c
                FROM Contract_c__c
                WHERE E_Signature__c = TRUE
                AND Account__r.E_Signature__c = FALSE
            ]);
            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    E_Signature__c = false
                ));
            }
            update updatedContracts;

            Test.startTest();
            THelper_CNTR_AccountESigStatusUpdater.updateStatuses(
                updatedContracts,
                originalContractsById
            );
            Test.stopTest();

            List<Account> updatedAccounts = getAccountsForContracts(updatedContracts);
            for (Account a : updatedAccounts) {
                System.assertEquals(false, a.E_Signature__c);
            }
        }
    }

    @IsTest
    public static void eSigChanged_accountESigFalseAndHasESigContracts_accountSetToTrue() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, E_Signature__c
                FROM Contract_c__c
                WHERE E_Signature__c = FALSE
                AND Account__r.E_Signature__c = FALSE
            ]);
            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    E_Signature__c = true
                ));
            }
            update updatedContracts;

            Test.startTest();
            THelper_CNTR_AccountESigStatusUpdater.updateStatuses(
                updatedContracts,
                originalContractsById
            );
            Test.stopTest();

            List<Account> updatedAccounts = getAccountsForContracts(updatedContracts);
            for (Account a : updatedAccounts) {
                System.assertEquals(true, a.E_Signature__c);
            }
        }
    }

    private static List<Contract_c__c> getContracts(
        Boolean accountESigStatus,
        Boolean contractESigStatus
    ) {
        return [
            SELECT ID, Account__c, E_Signature__c
            FROM Contract_c__c
            WHERE E_Signature__c = :contractESigStatus
            AND Account__r.E_Signature__c = :accountESigStatus
        ];
    }
    
    private static List<Account> getAccountsForContracts(List<Contract_c__c> contracts) {
        Set<ID> accountIds = new Set<ID>();
        for (Contract_c__c contract : contracts) {
            accountIds.add(contract.Account__c);
        }

        return [
            SELECT ID, E_Signature__c
            FROM Account
            WHERE ID IN :accountIds
        ];
    }

    

    private static void verifyTestData(
        List<Account> accounts,
        List<Contract_c__c> contracts
    ) {
        // - X accounts with Y contracts each
        // - X / 4 accounts: E-Signature = true,  1 E-Signature contract
        // - X / 4 accounts: E-Signature = false, 0 E-Signature contracts
        // - X / 4 accounts: E-Signature = true,  0 E-Signature contracts
        // - X / 4 accounts: E-Signature = false, 1 E-Signature contract

        Map<ID, List<Contract_c__c>> contractsByAccountId =
            new Map<ID, List<Contract_c__c>>();
        for (Contract_c__c contract : contracts) {
            if (!contractsByAccountId.containsKey(contract.Account__c)) {
                contractsByAccountId.put(
                    contract.Account__c,
                    new List<Contract_c__c>()
                );
            }

            contractsByAccountId.get(contract.Account__c).add(contract);
        }

        Integer eSigWithOneESigContract = 0;
        Integer nonESigWithNoESigContracts = 0;
        Integer eSigWithNoESigContracts = 0;
        Integer nonESigWithOneESigContract = 0;
        for (Account a : accounts) {
            List<Contract_c__c> accountContracts = contractsByAccountId.get(a.ID);

            Integer eSigContracts = 0;
            for (Contract_c__c contract : accountContracts) {
                if (contract.E_Signature__c == true) {
                    eSigContracts++;
                }
            }

            eSigWithOneESigContract += (
                eSigContracts == 1 && a.E_Signature__c == true
                    ? 1
                    : 0
            );
            nonESigWithNoESigContracts += (
                eSigContracts == 0 && a.E_Signature__c == false
                    ? 1
                    : 0
            );
            eSigWithNoESigContracts += (
                eSigContracts == 0 && a.E_Signature__c == true
                    ? 1
                    : 0
            );
            nonESigWithOneESigContract += (
                eSigContracts == 1 && a.E_Signature__c == false
                    ? 1
                    : 0
            );
        }

        System.assertEquals(25, eSigWithOneESigContract);
        System.assertEquals(25, nonESigWithNoESigContracts);
        System.assertEquals(25, eSigWithNoESigContracts);
        System.assertEquals(25, nonESigWithOneESigContract);
    }

    private static List<Account> buildAccounts(Integer count) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < count; i++) {
            Account a = new Account(
                Name = THelper_CNTR_AccountESigStatusUpdater.class.toString()
            );
            accounts.add(a);
        }

        return accounts;
    }

    private static List<Account> setESignatureStatus(List<Account> accounts, Boolean status) {
        for (Account a : accounts) {
            a.E_Signature__c = status;
        }

        return accounts;
    }

    private static List<Contract_c__c> buildContracts(Integer count) {
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for (Integer i = 0; i < count; i++) {
            Contract_c__c contract = new Contract_c__c();
            contracts.add(contract);
        }

        return contracts;
    }
}