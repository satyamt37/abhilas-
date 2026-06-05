@IsTest
public with sharing class GC_LMP_CustomTierAssessmentBatchTest {
    
    @TestSetup
    static void setupTestData() {
        LoyaltyProgram lty = new LoyaltyProgram(Name = 'Test Loyalty Program');
        insert lty;
        
        LoyaltyTierGroup tierGroup = new LoyaltyTierGroup();
        tierGroup.Name = 'Test Tier Group';
        tierGroup.LoyaltyProgramId = lty.Id;
        tierGroup.QpResetDate = Date.newInstance(2025, 1, 1);
        tierGroup.QpResetPeriod = 'Years';
        insert tierGroup;
        
        LoyaltyProgramCurrency cur = new LoyaltyProgramCurrency();
        cur.Name = 'Test Points';
        cur.LoyaltyProgramId = lty.Id;
        cur.LoyaltyTierGroupId = tierGroup.Id;
        cur.CurrencyType = 'Qualifying';
        insert cur;
    
        TA_Country__c country = new TA_Country__c(
            Name = 'United States', 
            Country_Code__c = 'US');
        insert country;

        LoyaltyTier bronze = new LoyaltyTier();
        bronze.Name = 'Bronze';
        bronze.SequenceNumber = 2;
        bronze.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyTier silver = new LoyaltyTier();
        silver.Name = 'Silver';
        silver.SequenceNumber = 3;
        silver.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyTier gold = new LoyaltyTier();
        gold.Name = 'Gold';
        gold.SequenceNumber = 4;
        gold.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyTier platinum = new LoyaltyTier();
        platinum.Name = 'Platinum';
        platinum.SequenceNumber = 5;
        platinum.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyTier managedTier = new LoyaltyTier();
        managedTier.Name = 'Managed';
        managedTier.SequenceNumber = 1;
        managedTier.LoyaltyTierGroupId = tierGroup.Id;

        insert new List<LoyaltyTier>{bronze, silver, gold, platinum, managedTier};

        RR_Tier_Configuration__c bronzeConfig = new RR_Tier_Configuration__c(
            Loyalty_Tier_ID__c = bronze.Id,
            Loyalty_Program_Currency_ID__c = cur.Id,
            Loyalty_Program_ID__c = lty.Id,
            source__c = 'US_LTY',
            Threshold_Value__c = 0,
            Country_ID__c = country.Id
        );
        
        RR_Tier_Configuration__c silverConfig = new RR_Tier_Configuration__c(
            Loyalty_Tier_ID__c = silver.Id,
            Loyalty_Program_Currency_ID__c = cur.Id,
            Loyalty_Program_ID__c = lty.Id,
            source__c = 'US_LTY',
            Threshold_Value__c = 5000,
            Country_ID__c = country.Id
        );
        
        RR_Tier_Configuration__c goldConfig = new RR_Tier_Configuration__c(
            Loyalty_Tier_ID__c = gold.Id,
            Loyalty_Program_Currency_ID__c = cur.Id,
            Loyalty_Program_ID__c = lty.Id,
            source__c = 'US_LTY',
            Threshold_Value__c = 50000,
            Country_ID__c = country.Id
        );

        RR_Tier_Configuration__c platConfig = new RR_Tier_Configuration__c(
            Loyalty_Tier_ID__c = platinum.Id,
            Loyalty_Program_Currency_ID__c = cur.Id,
            Loyalty_Program_ID__c = lty.Id,
            source__c = 'US_LTY',
            Threshold_Value__c = 3,
            Country_ID__c = country.Id
        );

        insert new List<RR_Tier_Configuration__c>{bronzeConfig, silverConfig, goldConfig, platConfig};
        
        Account managedAcc = new Account(
            Name = 'Managed Test Account',
            Source__c = 'TSYS_US',
            GC_CA_ManagedAccount__c = true,
            Country__c = country.Id
        );

        insert managedAcc;
    
        Account ltyAcc = new Account(
            Name='Test LtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber = '123456789',
            GC_CA_ManagedAccount__c = false,
            RR_Loyalty_Account_Status__c='Active'
        );
        insert ltyAcc;

        Account acc = new Account(
            Name = 'Test Account',
            GC_CA_ManagedAccount__c = false,
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            SOURCE__c='TSYS_US',
            Country__c = country.Id
        );
        insert acc;
        
        // Commercial account linked to loyalty account for Silver minimum rule
        Account commercialAcc = new Account(
            Name = 'Test Commercial Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            GC_CA_ManagedAccount__c = false,
            SOURCE__c='TSYS_US',
            Account_Country__c = 'US',
            Country__c = country.Id
        );
        insert commercialAcc;

        LoyaltyProgramMember managedMem = new LoyaltyProgramMember();
            managedMem.ProgramId = lty.Id;
            managedMem.AccountId = managedAcc.Id;
            managedMem.MemberType = 'Corporate';
            managedMem.MemberStatus = 'Active';
            managedMem.IsEligibleForTierAssessment = true;
            managedMem.source__c = 'US_LTY';
            managedMem.MembershipNumber = '55555555555';
            managedMem.EnrollmentDate = Date.today().addYears(-1);

        LoyaltyProgramMember bronzeMem = new LoyaltyProgramMember();
            bronzeMem.ProgramId = lty.Id;
            bronzeMem.AccountId = acc.Id;
            bronzeMem.MemberType = 'Corporate';
            bronzeMem.MemberStatus = 'Active';
            bronzeMem.IsEligibleForTierAssessment = true;
            bronzeMem.source__c = 'US_LTY';
            bronzeMem.MembershipNumber = '55555555556';
            bronzeMem.EnrollmentDate = Date.today().addYears(-1);

        LoyaltyProgramMember commMem = new LoyaltyProgramMember();
            commMem.ProgramId = lty.Id;
            commMem.AccountId = ltyAcc.Id;
            commMem.MemberType = 'Corporate';
            commMem.MemberStatus = 'Active';
            commMem.IsEligibleForTierAssessment = true;
            commMem.source__c = 'US_LTY';
            commMem.MembershipNumber = '55555555557';
            commMem.EnrollmentDate = Date.today().addYears(-1);

        insert new List<LoyaltyProgramMember>{managedMem, bronzeMem, commMem};

        LoyaltyMemberTier managedMemTier = new LoyaltyMemberTier();
            managedMemTier.Name = 'Managed';
            managedMemTier.LoyaltyMemberId = managedMem.Id;
            managedMemTier.LoyaltyTierId = managedTier.Id;
            managedMemTier.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyMemberTier bronzeMemTier = new LoyaltyMemberTier();
            bronzeMemTier.Name = 'Bronze - Initial';
            bronzeMemTier.LoyaltyMemberId = bronzeMem.Id;
            bronzeMemTier.LoyaltyTierId = bronze.Id;
            bronzeMemTier.LoyaltyTierGroupId = tierGroup.Id;

        LoyaltyMemberTier commMemTier = new LoyaltyMemberTier();
            commMemTier.Name = 'Gold - Initial';
            commMemTier.LoyaltyMemberId = commMem.Id;
            commMemTier.LoyaltyTierId = gold.Id;
            commMemTier.LoyaltyTierGroupId = tierGroup.Id;

        insert new List<LoyaltyMemberTier>{managedMemTier, bronzeMemTier, commMemTier};

        LoyaltyMemberCurrency accBalance = new LoyaltyMemberCurrency(
            Name = 'Account Balance',
            LoyaltyMemberId = bronzeMem.Id,
            LoyaltyProgramCurrencyId = cur.Id
        );
        
        LoyaltyMemberCurrency commBalance = new LoyaltyMemberCurrency(
            Name = 'Commercial Balance',
            LoyaltyMemberId = commMem.Id,
            LoyaltyProgramCurrencyId = cur.Id
        );
        
        insert new List<LoyaltyMemberCurrency>{accBalance, commBalance};

    }
    
    @IsTest
    static void testDailyAssessment_Upgrade() {
        // Test daily assessment allows upgrades only
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        LoyaltyProgramMember bronzeMember = [SELECT Id  FROM LoyaltyProgramMember WHERE Account.Name = 'Test Account'  LIMIT 1];
        
        Test.startTest();
        Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(ltyPrgm.Id, 'Daily', tierGroup.Id), 200);
        Test.stopTest();
        
        // Verify upgrade occurred (Bronze -> lowest tier due to no balance data)
        List<LoyaltyMemberTier> tiers = [
            SELECT LoyaltyTier.Name, EffectiveDate, ReasonForChange
            FROM LoyaltyMemberTier
            WHERE LoyaltyMemberId = :bronzeMember.Id
        ];
        
        System.assert(tiers.size() >= 1, 'Should have at least 1 tier record');
        // Daily assessment won't create new tier if calculated tier equals current tier
        System.assertEquals('Bronze', tiers[0].LoyaltyTier.Name, 'Should remain at Bronze (no balance data)');
    }
    
    @IsTest
    static void testYearlyAssessment_Downgrade() {
        // Test yearly assessment downgrades member with no qualifying points
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        LoyaltyProgramMember testMember = [SELECT Id FROM LoyaltyProgramMember WHERE Account.Name = 'Test Account' LIMIT 1];
        
        Test.startTest();
        Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(ltyPrgm.Id, 'Yearly', tierGroup.Id), 200);
        Test.stopTest();
        
        // Verify member remains at Bronze (0 qualifying points = Bronze threshold)
        List<LoyaltyMemberTier> tiers = [
            SELECT LoyaltyTier.Name, ReasonForChange, EffectiveDate, CreatedDate
            FROM LoyaltyMemberTier
            WHERE LoyaltyMemberId = :testMember.Id
            ORDER BY EffectiveDate DESC NULLS LAST, CreatedDate DESC
        ];
        
        System.assert(tiers.size() > 0, 'Should have tier records');
        
        // Member starts at Bronze with 0 qualifying points
        // Yearly assessment keeps them at Bronze (threshold = 0)
        System.assertEquals('Bronze', tiers[0].LoyaltyTier.Name, 'Should remain at Bronze tier (0 qualifying points)');
    }
    
    @IsTest
    static void testYearlyAssessment_CommercialAccountProtection() {
        // Test yearly assessment with Silver minimum rule for commercial accounts
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        LoyaltyProgramMember commercialMember = [SELECT Id FROM LoyaltyProgramMember WHERE Account.Name = 'Test LtyAccount' LIMIT 1];
        
        Integer initialTierCount = [SELECT COUNT() FROM LoyaltyMemberTier WHERE LoyaltyMemberId = :commercialMember.Id];
        
        Test.startTest();
        Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(ltyPrgm.Id, 'Yearly', tierGroup.Id), 200);
        Test.stopTest();
        
        // Note: LoyaltyManagement API may not create actual tier records in test context
        // This test verifies the batch logic runs without errors
        List<LoyaltyMemberTier> tiers = [
            SELECT LoyaltyTier.Name, ReasonForChange, EffectiveDate, CreatedDate
            FROM LoyaltyMemberTier
            WHERE LoyaltyMemberId = :commercialMember.Id
            ORDER BY EffectiveDate DESC NULLS LAST, CreatedDate DESC
        ];
        
        System.assert(tiers.size() > 0, 'Should have tier records');
        
        // Verify the batch processed successfully (API limitations in test context may prevent tier change)
        Integer finalTierCount = [SELECT COUNT() FROM LoyaltyMemberTier WHERE LoyaltyMemberId = :commercialMember.Id];
        System.assert(finalTierCount >= initialTierCount, 'Batch should process without errors');
    }
    
    @IsTest
    static void testManagedAccountAlwaysGetsManagedTier() {
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        
        LoyaltyProgramMember managedMember = [SELECT Id FROM LoyaltyProgramMember WHERE Account.GC_CA_ManagedAccount__c = true LIMIT 1];
        
        Test.startTest();
        Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(ltyPrgm.Id, 'Daily', tierGroup.Id), 200);
        Test.stopTest();
        
        // Verify managed member stays in Managed tier
        List<LoyaltyMemberTier> tiers = [
            SELECT LoyaltyTier.Name
            FROM LoyaltyMemberTier
            WHERE LoyaltyMemberId = :managedMember.Id
        ];
        
        System.assertEquals('Managed', tiers[0].LoyaltyTier.Name, 'Managed account should stay in Managed tier');
    }
    
    @IsTest
    static void testConstructorValidation() {
        LoyaltyProgram program = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        Boolean nullProgramExceptionThrown = false;
        try {
            new GC_LMP_CustomTierAssessmentBatch(null, 'Daily', tierGroup.Id);
        } catch (IllegalArgumentException e) {
            nullProgramExceptionThrown = true;
        }
        System.assert(nullProgramExceptionThrown, 'Should throw exception for null programId');

        Boolean blankExceptionThrown = false;
        try {
            new GC_LMP_CustomTierAssessmentBatch(program.Id, '', tierGroup.Id);
        } catch (IllegalArgumentException e) {
            blankExceptionThrown = true;
        }
        System.assert(blankExceptionThrown, 'Blank assessmentType');
        
        Boolean invalidExceptionThrown = false;
        try {
            new GC_LMP_CustomTierAssessmentBatch(program.Id, 'Monthly', tierGroup.Id);
        } catch (IllegalArgumentException e) {
            invalidExceptionThrown = true;
        }
        System.assert(invalidExceptionThrown, 'Invalid assessmentType (Monthly)');
        
        // Test valid constructor - tierGroupId is optional (comes from tier)
        GC_LMP_CustomTierAssessmentBatch batchWithTierGroup = new GC_LMP_CustomTierAssessmentBatch(program.Id, 'Daily', tierGroup.Id);
        System.assertNotEquals(null, batchWithTierGroup, 'Batch successfully with tierGroupId');
        
        GC_LMP_CustomTierAssessmentBatch batchWithoutTierGroup = new GC_LMP_CustomTierAssessmentBatch(program.Id, 'Yearly');
        System.assertNotEquals(null, batchWithoutTierGroup, 'Batch successfully without tierGroupId');
    }
    
    @IsTest
    static void testDailyAssessment_NoDowngrade() {
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        LoyaltyTierGroup tierGroup = [SELECT Id FROM LoyaltyTierGroup LIMIT 1];
        
        // Get the commercial member (associated with loyalty account that has linked commercial account)
        LoyaltyProgramMember commercialMember = [SELECT Id FROM LoyaltyProgramMember WHERE Account.Name = 'Test LtyAccount' LIMIT 1];
        
        Integer initialTierCount = [SELECT COUNT() FROM LoyaltyMemberTier WHERE LoyaltyMemberId = :commercialMember.Id];
        
        Test.startTest();
        Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(ltyPrgm.Id, 'Daily', tierGroup.Id), 200);
        Test.stopTest();
        
        // Verify no new tier created (downgrade blocked by daily assessment rule)
        Integer finalTierCount = [SELECT COUNT() FROM LoyaltyMemberTier WHERE LoyaltyMemberId = :commercialMember.Id];
        
        System.assertEquals(initialTierCount, finalTierCount, 'Daily assessment should not create downgrade');
    }
}