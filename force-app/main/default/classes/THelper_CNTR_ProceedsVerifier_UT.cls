@IsTest
public class THelper_CNTR_ProceedsVerifier_UT {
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
    public static void reviewUpdatedOrNot() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount123');
            insert a;
            Contract_c__c newContract = buildContract(a.ID);
            insert newContract;
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, Loss_Expectation__c, Net_Proceeds_Method__c,
                Net_Proceeds_Value__c, Collateral_Value__c, Additional_Collateral__c,
                Total_Net_Proceeds__c, Dealer_Risk_Sharing_Percent__c, Include_Risk_Sharing__c,
                Comments__c
                FROM Contract_c__c
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c
                ));
            }
            THelper_CNTR_ProceedsVerifier.verifyProceeds(updatedContracts, originalContractsById);
            List<User> systemUsrList = [
                SELECT Id
                FROM User
                WHERE firstName='Caterpillar'
                OR lastName='EIS Account'
            ];
            Set<Id> systemUsrSet = (new Map<Id, User>(systemUsrList)).keySet(); 
            for (Contract_c__c contract : updatedContracts) {
                if (systemUsrSet.contains(UserInfo.getUserId())) {
                    System.assertEquals(originalContractsById.get(contract.id).Proceeds_Last_Reviewed_By__c, contract.Proceeds_Last_Reviewed_By__c);
                } else {
                    System.assertEquals(UserInfo.getUserId(), contract.Proceeds_Last_Reviewed_By__c);
                }
            }
        }
    }

    @IsTest
    public static void collateralValueUpdated() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount123');
            insert a;
            Contract_c__c newContract = buildContract(a.ID);
            newContract.Collateral_Value__c = 1;
            newContract.Net_Proceeds_Value__c = 1;
            insert newContract;
            Map<ID, Contract_c__c> originalContractsById = new Map<ID, Contract_c__c>([
                SELECT ID, Account__c, Loss_Expectation__c, Net_Proceeds_Method__c,
                Net_Proceeds_Value__c, Collateral_Value__c, Additional_Collateral__c,
                Total_Net_Proceeds__c, Dealer_Risk_Sharing_Percent__c, Include_Risk_Sharing__c,
                Comments__c
                FROM Contract_c__c
            ]);

            List<Contract_c__c> updatedContracts = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    Net_Proceeds_Value__c = contract.Net_Proceeds_Value__c,
                    Net_Proceeds_Method__c = 'NPV or FCF'
                ));
            }

            THelper_CNTR_ProceedsVerifier.verifyProceeds(updatedContracts, originalContractsById);

            for (Contract_c__c contract : updatedContracts) {
                System.assertEquals(0, contract.Collateral_Value__c);
            }

            List<Contract_c__c> updatedContracts2 = new List<Contract_c__c>();
            for (Contract_c__c contract : originalContractsById.values()) {
                updatedContracts2.add(new Contract_c__c(
                    ID = contract.ID,
                    Account__c = contract.Account__c,
                    Collateral_Value__c = contract.Collateral_Value__c,
                    Net_Proceeds_Method__c = 'Collateral Value'
                ));
            }
            
            THelper_CNTR_ProceedsVerifier.verifyProceeds(updatedContracts2, originalContractsById);

            for (Contract_c__c contract : updatedContracts2) {
                System.assertEquals(0, contract.Net_Proceeds_Value__c);
            }
        }
    }

    private static Contract_c__c buildContract(ID accountId) {
        return new Contract_c__c(
            Account__c = accountId
        );
    }
}