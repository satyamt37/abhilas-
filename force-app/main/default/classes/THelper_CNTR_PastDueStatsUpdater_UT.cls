@IsTest
public class THelper_CNTR_PastDueStatsUpdater_UT {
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
    }
    @IsTest
    public static void contractsUnchanged_noChanges() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount123');
            insert a;
            Contract_c__c newContract = buildContract(a.ID);
            insert newContract;
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Source__c, Account__c, Pot_0_30_Rental__c, Pot_31_60_Rental__c, Pot_61_90_Rental__c, 
                       Pot_91_120_Rental__c, Pot_121_Rental__c, Max_Past_Due__c
                FROM Contract_c__c
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Source__c = contract.Source__c,
                    Account__c = contract.Account__c,
                    Pot_31_60_Rental__c = contract.Pot_31_60_Rental__c,
                    Pot_61_90_Rental__c = contract.Pot_61_90_Rental__c,
                    Pot_91_120_Rental__c = contract.Pot_91_120_Rental__c,
                    Pot_121_Rental__c = contract.Pot_121_Rental__c,
                    Max_Past_Due__c = contract.Max_Past_Due__c
                ));
            }

            THelper_CNTR_PastDueStatsUpdater.updateStats(
                THelper_CNTR_PastDueStatsUpdater.getContractsWithChangingPotentials(
                    updatedContracts, 
                    originalContractsById
                )
            );

            Integer i = 0;
            for (Contract_c__c original : originalContractsById.values()) {
                Contract_c__c updated = updatedContracts.get(i);
                if (original.Max_Past_Due__c != updated.Max_Past_Due__c ) {
                    System.assert(
                        false,
                        'Contract Max_Past_Due__c status was not supposed to change, ' +
                        'but changed from ' + String.valueOf(original.Max_Past_Due__c) + ' ' +
                        'to ' + String.valueOf(updated.Max_Past_Due__c)
                    );
                }
            }
        }
    }

    @IsTest
    public static void contractsChanged_updatedStats() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount321');
            insert a;
            Contract_c__c newContract = buildContract(a.ID);
            VL_CountrySettings__c countrySettings = new VL_CountrySettings__c(name = 'cn', ConversionRate__c = 1, Past_Due_Threshold__c = 1);
            insert countrySettings;
            insert newContract;
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Source__c, Account__c, Pot_0_30_Rental__c, Pot_31_60_Rental__c, 
                       Pot_61_90_Rental__c, Pot_91_120_Rental__c, Pot_121_Rental__c, Max_Past_Due__c
                FROM Contract_c__c
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Source__c = 'CN',
                    Account__c = contract.Account__c,
                    Pot_0_30_Rental__c = null,
                    Pot_31_60_Rental__c = 50,
                    Pot_61_90_Rental__c = 60,
                    Pot_91_120_Rental__c = null,
                    Pot_121_Rental__c = null,
                    Max_Past_Due__c = contract.Max_Past_Due__c
                ));
            }

            THelper_CNTR_PastDueStatsUpdater.updateStats(
                updatedContracts
            );

            for (Contract_c__c updated : updatedContracts) {
                System.assertEquals('3', updated.Max_Past_Due__c);
            }
        }
    }

    private static Contract_c__c buildContract(ID accountId) {
        return new Contract_c__c(
            Account__c = accountId
        );
    }
}