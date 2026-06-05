@IsTest
public class THelper_CNTR_CollectionStatusUpdater_UT {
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
        // Disable these trigger, because we're testing in isolation
        // ... also, if we leave them enabled it'll bust our governor limits
        List<Enable_Triggers__c> disableTriggers = new List<Enable_Triggers__c> {
            disableTrigger('Trigger_CNTR'),
            disableTrigger('UpdateContractOnCaseContractDelete'),
            disableTrigger('accountpopulate')
        };
        insert disableTriggers;
        
        Account a = new Account(
            Name = THelper_CNTR_CollectionStatusUpdater.class.toString()
        );
        insert a;
    }


    private static Logger logger = new Logger(
        THelper_CNTR_CollectionStatusUpdater.class
    );
    
    private static ID collectionRecordType = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
        'Case',
        'Collections'
    );

    @IsTest
    public static void noChangeToCollectionStatus_ignored() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount');
            insert a;

            Contract_c__c newContract = buildContract(a.ID);
            newContract.Reportable_Collection_Status__c = 'Current';
            insert newContract;

            Contract_c__c oldContract = new Contract_c__c(
                ID = newContract.ID,
                Account__c = newContract.Account__c,
                Reportable_Collection_Status__c =
                    newContract.Reportable_Collection_Status__c
            );

            Case testCase = buildCase(a.ID);
            insert testCase;

            CaseContract__c oldCaseContract = buildCaseContract(
                oldContract,
                testCase
            );

            // Deliberately set the initial collection status to be
            // wrong/inconsistent, so we can ensure it doesn't get
            // changed unless the contract's collection status changes
            oldCaseContract.Current_Contract__c = false;
            insert oldCaseContract;

            THelper_CNTR_CollectionStatusUpdater.updateStatuses(
                new List<Contract_c__c> { newContract },
                new Map<ID, Contract_c__c> { oldContract.ID => oldContract }
            );

            CaseContract__c newCaseContract = [
                SELECT Current_Contract__c
                FROM CaseContract__c
                WHERE ID = :oldCaseContract.ID
                LIMIT 1
            ];
            System.assertEquals(
                oldCaseContract.Current_Contract__c,
                newCaseContract.Current_Contract__c
            );
        }
    }

    @IsTest
    public static void nonCollectionCase_ignored() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount');
            insert a;

            Contract_c__c newContract = buildContract(a.ID);
            newContract.Reportable_Collection_Status__c = 'Current';
            insert newContract;

            Contract_c__c oldContract = new Contract_c__c(
                ID = newContract.ID,
                Account__c = newContract.Account__c,

                // We'll change the value of this field
                // to make sure it's ignored
                Reportable_Collection_Status__c = 'Past Due'
            );

            Case testCase = buildCase(a.ID);

            // Make this case something other than Collections
            testCase.RecordTypeID = UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
                'Case',
                'Global_Origination'
            );

            insert testCase;

            CaseContract__c oldCaseContract = buildCaseContract(
                oldContract,
                testCase
            );

            // Deliberately set the initial collection status to be
            // wrong/inconsistent, so we can ensure it doesn't get
            // changed, since it's not a collection case
            oldCaseContract.Current_Contract__c = false;
            insert oldCaseContract;

            THelper_CNTR_CollectionStatusUpdater.updateStatuses(
                new List<Contract_c__c> { newContract },
                new Map<ID, Contract_c__c> { oldContract.ID => oldContract }
            );

            CaseContract__c newCaseContract = [
                SELECT Current_Contract__c
                FROM CaseContract__c
                WHERE ID = :oldCaseContract.ID
                LIMIT 1
            ];
            System.assertEquals(
                oldCaseContract.Current_Contract__c,
                newCaseContract.Current_Contract__c
            );
        }
    }

    @IsTest
    public static void caseIsClosed_ignored() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount');
            insert a;

            Contract_c__c newContract = buildContract(a.ID);
            newContract.Reportable_Collection_Status__c = 'Current';
            insert newContract;

            Contract_c__c oldContract = new Contract_c__c(
                ID = newContract.ID,
                Account__c = newContract.Account__c,

                // We'll change the value of this field
                // to make sure it's ignored
                Reportable_Collection_Status__c = 'Past Due'
            );

            Case testCase = buildCase(a.ID);
            testCase.Status = 'Closed';
            insert testCase;

            CaseContract__c oldCaseContract = buildCaseContract(
                oldContract,
                testCase
            );

            // Deliberately set the initial collection status to be
            // wrong/inconsistent, so we can ensure it doesn't get
            // changed, since its parent case is already closed
            oldCaseContract.Current_Contract__c = false;
            insert oldCaseContract;

            THelper_CNTR_CollectionStatusUpdater.updateStatuses(
                new List<Contract_c__c> { newContract },
                new Map<ID, Contract_c__c> { oldContract.ID => oldContract }
            );

            CaseContract__c newCaseContract = [
                SELECT Current_Contract__c
                FROM CaseContract__c
                WHERE ID = :oldCaseContract.ID
                LIMIT 1
            ];
            System.assertEquals(
                oldCaseContract.Current_Contract__c,
                newCaseContract.Current_Contract__c
            );
        }
    }

    @IsTest
    public static void contractIsCurrentButCaseContractIsNot_caseContractUpdated() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
            Account a = new Account(name = 'testAccount');
            insert a;

            Contract_c__c newContract = buildContract(a.ID);
            newContract.Reportable_Collection_Status__c = 'Current';
            insert newContract;

            Contract_c__c oldContract = new Contract_c__c(
                ID = newContract.ID,
                Account__c = newContract.Account__c,
                Reportable_Collection_Status__c = 'Past Due'
            );

            Case testCase = buildCase(a.ID);
            testCase.Status = 'Open';
            insert testCase;

            CaseContract__c oldCaseContract = buildCaseContract(
                oldContract,
                testCase
            );

            oldCaseContract.Current_Contract__c = false;
            insert oldCaseContract;

            THelper_CNTR_CollectionStatusUpdater.updateStatuses(
                new List<Contract_c__c> { newContract },
                new Map<ID, Contract_c__c> { oldContract.ID => oldContract }
            );

            CaseContract__c newCaseContract = [
                SELECT Current_Contract__c
                FROM CaseContract__c
                WHERE ID = :oldCaseContract.ID
                LIMIT 1
            ];

            // Since we updated the contract to be current,
            // the case contract should also indicate that
            // it's current
            System.assertEquals(
                true,
                newCaseContract.Current_Contract__c
            );
        }
    }

    @IsTest
    public static void contractIsNotCurrentButCaseContractIs_caseContractUpdated() {
        User user1 = [SELECT Id FROM User WHERE Email = 'test.user@asdf.com'];
        System.runAs(user1){
        Account a = new Account(name = 'testAccount');
        insert a;

        Contract_c__c newContract = buildContract(a.ID);
        newContract.Reportable_Collection_Status__c = 'Past Due';
        insert newContract;

        Contract_c__c oldContract = new Contract_c__c(
            ID = newContract.ID,
            Account__c = newContract.Account__c,
            Reportable_Collection_Status__c = 'Current'
        );

        Case testCase = buildCase(a.ID);
        insert testCase;

        CaseContract__c oldCaseContract = buildCaseContract(
            oldContract,
            testCase
        );

        oldCaseContract.Current_Contract__c = true;
        insert oldCaseContract;

        THelper_CNTR_CollectionStatusUpdater.updateStatuses(
            new List<Contract_c__c> { newContract },
            new Map<ID, Contract_c__c> { oldContract.ID => oldContract }
        );

        CaseContract__c newCaseContract = [
            SELECT Current_Contract__c
            FROM CaseContract__c
            WHERE ID = :oldCaseContract.ID
            LIMIT 1
        ];

        // Since we updated the contract to be non-current,
        // the case contract should also indicate that
        // it's not current
        System.assertEquals(
            false,
            newCaseContract.Current_Contract__c
        );
        }
    }

    

    private static Enable_Triggers__c disableTrigger(String name) {
        return new Enable_Triggers__c(
            Name = name,
            Disable__c = true
        );
    }

    private static Contract_c__c buildContract(ID accountId) {
        return new Contract_c__c(
            Account__c = accountId
        );
    }

    private static Case buildCase(ID accountId) {
        return new Case(
            Enforce_Validation_Rules__c = false,
            Auto_Close_Case__c = false,
            AccountId = accountId,
            RecordTypeID = collectionRecordType,
            Status = 'Open'
        );
    }

    private static CaseContract__c buildCaseContract(
        Contract_c__c contract,
        Case relatedCase
    ) {
        return new CaseContract__c(
            Enforce_Validation_Rules__c = false,
            Contract__c = contract.ID,
            Case__c = relatedCase.ID
        );
    }
}