public without sharing class GC_LMP_CatCreditsEnrollmentBatch implements Database.Batchable<SObject>, Schedulable, Database.Stateful {
    private Integer btchSize = 200;
    private final String cycle;
    private Set<String> src;
    private static final String RECORDTYPE = 'Loyalty_Account_Type';
    private static final String ORIGINATION = 'Cat Credit';
    @TestVisible private List<Account> ltyAccToUpdate = new List<Account>(); 
    

    public GC_LMP_CatCreditsEnrollmentBatch(String cycle, Integer batchSize) {
        this.cycle = cycle;
        this.btchSize = batchSize;

        src = new Set<String>();
        for(GC_RR_Countries_Config__mdt config : [
            SELECT Country__c, LMP_Enrollment_Enabled__c, Cat_Credits_Enrollment_Cycle__c
                FROM GC_RR_Countries_Config__mdt 
                WHERE LMP_Enrollment_Enabled__c = true
                AND Cat_Credits_Enrollment_Cycle__c = :cycle
                WITH USER_MODE
            ]) {
                src.add(config.Country__c + '_LTY');
            }
    }
                                                                
    public Database.QueryLocator start(Database.BatchableContext BC) {
        if(src == null || src.isEmpty()) return null; 
        return Database.getQueryLocator([
            SELECT Id, Rewards_Enrollment__c, RR_Cat_Rewards_Consent_Date__c, RR_Opt_In_Cat_Rewards__c, Effective_Start_Date__c
                FROM Account
                WHERE Source__c IN :src
                AND Rewards_Enrollment__c = false
                AND RR_Cat_Rewards_Consent_Date__c != null
                AND RR_Opt_In_Cat_Rewards__c = true
                AND RecordType.DeveloperName = :RECORDTYPE
                WITH USER_MODE
        ]);

    
    }

    public void execute(Database.BatchableContext BC, List<Account> catCreditsEnrollAccs) {
        List<Account> updateAcc = new List<Account>();
        for(Account lty : catCreditsEnrollAccs) {
            Account acc = updateLTYAccount(lty);
            if (acc != null) {
                updateAcc.add(acc);
            }

        }
        if (!updateAcc.isEmpty()) {
            Database.update(updateAcc, AccessLevel.USER_MODE);
        }
    }

    @TestVisible 
    private Account updateLTYAccount(Account lty){
        if (lty == null) return null;
        return new Account(
            Id = lty.Id,
            Rewards_Enrollment__c = true, // Update Rewards Checkbox
            RR_Loyalty_Origination__c = ORIGINATION, // Set Origination: Cat Credit
            Effective_Start_Date__c = lty.RR_Cat_Rewards_Consent_Date__c // Effective Start Date = Consent Date
        ); 
    }

    public void execute(SchedulableContext SC) {
        GC_LMP_CatCreditsEnrollmentBatch btch = new GC_LMP_CatCreditsEnrollmentBatch(cycle, btchSize);
        database.executeBatch(btch, btchSize);
    }


    public void finish(Database.BatchableContext BC) {}
}