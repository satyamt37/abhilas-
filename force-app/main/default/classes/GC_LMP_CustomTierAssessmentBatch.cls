//Database.executeBatch(new GC_LMP_CustomTierAssessmentBatch(programId, [ 'Yearly' / 'Daily'], tierGroupId ));

public with sharing class GC_LMP_CustomTierAssessmentBatch implements Database.Batchable<sObject>, Schedulable, Database.Stateful {
    
    private Id programId;
    private String assessmentType;
    private Id tierGroupId;
    private static final String ASSESSMENT_TYPE_YEARLY = 'YEARLY';
    private static final String ASSESSMENT_TYPE_DAILY = 'DAILY';
	private LoyaltyTier managedTier;
    private static final String MANAGED_TIER_NAME = 'Managed';
    private LoyaltyTier silverTier;
    private static final String SILVER_TIER_NAME = 'Silver';
    private List<LoyaltyTier> standardTiers;

    // thresholds by source, tier ID, and currency ID
    private Map<String, Map<Id, Map<Id, Decimal>>> thresholdsBySourceAndId;
    private Map<Id, Set<Id>> loyaltyAccIdToCommAccIds;

    /**
     * NOTE: The API requires TIERGROUPID
     * @description Constructor that accepts programId and assessmentType.
     * @param programId The ID of the loyalty program.
     * @param assessmentType The type of assessment ('Yearly' or 'Daily').
     */
    public GC_LMP_CustomTierAssessmentBatch(Id programId, String assessmentType) {
        this(programId, assessmentType, null);
    }
    
    /**
     * @description Constructor that accepts programId, assessmentType, and tierGroupId.
     * @param programId The ID of the loyalty program.
     * @param assessmentType The type of assessment ('Yearly' or 'Daily').
     * @param tierGroupId The ID of the tier group to assign members to.
     */
    public GC_LMP_CustomTierAssessmentBatch(Id programId, String assessmentType, Id tierGroupId) {
        if (programId == null) {
            throw new IllegalArgumentException('Program ID cannot be null');
        }
        if (String.isBlank(assessmentType) || !new Set<String>{'YEARLY', 'DAILY'}.contains(assessmentType.toUpperCase())) {
            throw new IllegalArgumentException('Assessment type cannot be blank');
        }
        
        this.programId = programId;
        this.assessmentType = assessmentType.toUpperCase().replaceAll(' ','');
        this.tierGroupId = tierGroupId;
    }
	
    private void queryAllTiers() {
        this.standardTiers = new List<LoyaltyTier>();
        
        List<LoyaltyTier> allTiers;
        if (tierGroupId != null) {
            allTiers = [
                SELECT Id, Name, SequenceNumber, LoyaltyTierGroupId, 
                       LoyaltyTierGroup.Name, LoyaltyTierGroup.LoyaltyProgram.Name
                FROM LoyaltyTier
                WHERE LoyaltyProgramId = :programId
                AND LoyaltyTierGroupId = :tierGroupId
                WITH USER_MODE
                ORDER BY SequenceNumber DESC
            ];
        } else {
            allTiers = [
                SELECT Id, Name, SequenceNumber, LoyaltyTierGroupId,
                       LoyaltyTierGroup.Name, LoyaltyTierGroup.LoyaltyProgram.Name
                FROM LoyaltyTier
                WHERE LoyaltyProgramId = :programId
                WITH USER_MODE
                ORDER BY SequenceNumber DESC
            ];
        }

        for (LoyaltyTier tier : allTiers) {
            if (tier.Name == MANAGED_TIER_NAME) {
                this.managedTier = tier;
            } else {
                if (tier.Name == SILVER_TIER_NAME) {
                    this.silverTier = tier;
                }
                this.standardTiers.add(tier);
            }
        }
    }
    
    private List<LoyaltyTier> getStandardTiers() {
        return this.standardTiers != null ? this.standardTiers : new List<LoyaltyTier>();
    }
    
    private String tierMaps(Set<Id> tierIds, Map<Id, String> tierIdToName, 
                            Map<Id, Id> tierIdToGroupId, Map<Id, String> tierGroupIdToName) {

        List<LoyaltyTier> allTiers = new List<LoyaltyTier>();
        if (this.managedTier != null) {
            allTiers.add(this.managedTier);
        }
        if (this.standardTiers != null) {
            allTiers.addAll(this.standardTiers);
        }
        
        String programName = '';
        for (LoyaltyTier tier : allTiers) {
            if (tierIds.contains(tier.Id)) {
                tierIdToName.put(tier.Id, tier.Name);
                tierIdToGroupId.put(tier.Id, tier.LoyaltyTierGroupId);
                
                // Get tier group name and program name from tier relationship
                if (tier.LoyaltyTierGroup != null) {
                    tierGroupIdToName.put(tier.LoyaltyTierGroupId, tier.LoyaltyTierGroup.Name);
                    if (String.isBlank(programName) && tier.LoyaltyTierGroup.LoyaltyProgram != null) {
                        programName = tier.LoyaltyTierGroup.LoyaltyProgram.Name;
                    }
                }
            }
        }
        
        return programName;
    }

    private void queryTierConfigurations() {
        thresholdsBySourceAndId = new Map<String, Map<Id, Map<Id, Decimal>>>();
        
        try {
            // point thresholds for each loyalty tier, qualifying currency, and member's source
            List<RR_Tier_Configuration__c> configs = [
                SELECT Loyalty_Tier_ID__c, Threshold_Value__c, 
                       Loyalty_Program_Currency_ID__c, source__c
                FROM RR_Tier_Configuration__c
                WHERE Threshold_Value__c != NULL 
                AND source__c != NULL 
                AND Loyalty_Tier_ID__c != NULL 
                AND Loyalty_Program_Currency_ID__c != NULL
                AND Loyalty_Program_ID__c = :programId
                WITH USER_MODE
            ];
            
            // fetch all threshold data
            for (RR_Tier_Configuration__c config : configs) {
                String src = config.source__c;
                Id tierId = config.Loyalty_Tier_ID__c;
                Id currencyId = config.Loyalty_Program_Currency_ID__c;
                Decimal threshold = config.Threshold_Value__c;
                
                // nested map (thresholdsBySourceAndId) that stores the qualifying point thresholds
                if (!thresholdsBySourceAndId.containsKey(src)) {
                    thresholdsBySourceAndId.put(src, new Map<Id, Map<Id, Decimal>>());
                }
                
                Map<Id, Map<Id, Decimal>> srcMap = thresholdsBySourceAndId.get(src);
                if (!srcMap.containsKey(tierId)) {
                    srcMap.put(tierId, new Map<Id, Decimal>());
                }
                
                srcMap.get(tierId).put(currencyId, threshold);
            }
            
        } catch (Exception e) {
            // Initialize empty map to prevent null pointer exceptions
            thresholdsBySourceAndId = new Map<String, Map<Id, Map<Id, Decimal>>>();
        }
    }

private void queryLinkedCommlAccs(List<ID> ltyAccIds) {
        loyaltyAccIdToCommAccIds = new Map<Id, Set<Id>>();
        
        try {
            for (Account commAcc : [
                SELECT Id, RR_Loyalty_Account_ID__c
                FROM Account
                WHERE RR_Loyalty_Account_ID__c != NULL
                AND RR_Loyalty_Account_ID__c IN : ltyAccIds
                AND RecordType.DeveloperName = 'Commercial_Account_Type'
                WITH USER_MODE
            ]) {
                Id loyaltyAccId = commAcc.RR_Loyalty_Account_ID__c;
                if (!loyaltyAccIdToCommAccIds.containsKey(loyaltyAccId)) {
                    loyaltyAccIdToCommAccIds.put(loyaltyAccId, new Set<Id>());
                }
                loyaltyAccIdToCommAccIds.get(loyaltyAccId).add(commAcc.Id);
            }
        } catch (Exception e) {
            loyaltyAccIdToCommAccIds = new Map<Id, Set<Id>>();
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {

        queryTierConfigurations();
        queryAllTiers();
        // queryLinkedCommlAccs();

        return Database.getQueryLocator([
            SELECT Id, ProgramId, source__c, Account.GC_CA_ManagedAccount__c, AccountId
            FROM LoyaltyProgramMember
            WHERE ProgramId = :programId
            AND IsEligibleForTierAssessment = TRUE
            AND MemberStatus = 'Active'
            AND Id IN (
                SELECT LoyaltyMemberId 
                FROM LoyaltyMemberTier 
            )
            WITH USER_MODE
        ]);
    }

    
    public void execute(Database.BatchableContext bc, List<LoyaltyProgramMember> scope) {
        Set<Id> memberIds = new Map<Id, LoyaltyProgramMember>(scope).keySet();
        
        List<Id> ltyAccIds = new List<Id>();
        for (LoyaltyProgramMember member : scope) {
            ltyAccIds.add(member.AccountId);
        }
        queryLinkedCommlAccs(ltyAccIds);
        
        // Batch all data retrieval operations
        GetLoyaltyMemberData ltyMemData = new GetLoyaltyMemberData(memberIds, programId);
        Map<Id, LoyaltyMemberTier> currentMemberTiers = ltyMemData.getCurrentMemberTiers();
        Map<Id, Map<Id, Decimal>> memberBalances = ltyMemData.getMemberBalances();
        List<LoyaltyTier> standardTiers = getStandardTiers();
        List<TierChangeRequest> tierChangeRequests = new List<TierChangeRequest>();

        Set<Id> assignMemberBenefits = new Set<Id>();

        // Process each member
        for (LoyaltyProgramMember member : scope) {
            LoyaltyTier newTier = assignTier(member, currentMemberTiers.get(member.Id), 
                                                  memberBalances.get(member.Id), standardTiers, 
                                                  loyaltyAccIdToCommAccIds);
            
            LoyaltyMemberTier currentTier = currentMemberTiers.get(member.Id);
            
            
            // Only create change input if tier actually changed AND meets assessment rules
            LoyaltyTier finalTier = applyAssessmentRules(newTier, currentTier);

            
            Boolean tierChanged = (finalTier != null && changeTier(finalTier, currentTier));
            
            if (assessmentType.equals(ASSESSMENT_TYPE_DAILY)) {
                if (tierChanged) {
                    Boolean isUpgrade = (currentTier != null && finalTier.SequenceNumber > currentTier.LoyaltyTier.SequenceNumber);
                    tierChangeRequests.add(new TierChangeRequest(member.Id, finalTier.Id, assessmentType, finalTier.LoyaltyTierGroupId, isUpgrade));
                    assignMemberBenefits.add(member.Id);
                }
            }
            else if (assessmentType.equals(ASSESSMENT_TYPE_YEARLY)) {
                if (tierChanged) {
                    Boolean isUpgrade = (currentTier != null && finalTier.SequenceNumber > currentTier.LoyaltyTier.SequenceNumber);
                    tierChangeRequests.add(new TierChangeRequest(member.Id, finalTier.Id, assessmentType, finalTier.LoyaltyTierGroupId, isUpgrade));
                    
                    assignMemberBenefits.add(member.Id);
                } else if (currentTier != null) {
                    tierChangeRequests.add(new TierChangeRequest(member.Id, currentTier.LoyaltyTierId, assessmentType, currentTier.LoyaltyTierGroupId, null));
                    assignMemberBenefits.add(member.Id);
                }
            }
        }

        // Apply tier changes
        if (!tierChangeRequests.isEmpty()) {
            processLoyaltyAPITierChanges(tierChangeRequests);
        }

        Map<Id, String> memberIdToReason = new Map<Id, String>();
        for (TierChangeRequest request : tierChangeRequests) {
            memberIdToReason.put(request.getMemberId(), request.getReason());
        }
            
        // DML for Benefit Assignments and Change Reason Type
        if(!assignMemberBenefits.isEmpty()) {
            List<LoyaltyMemberTier> membersToUpdate = [
                SELECT Id, LoyaltyMemberId, AreBenefitsAssigned, ChangeReasonType
                FROM LoyaltyMemberTier
                WHERE LoyaltyMemberId IN :assignMemberBenefits
                WITH USER_MODE
                ORDER BY LoyaltyMemberId, EffectiveDate DESC
            ];

            if(!membersToUpdate.isEmpty()) {
                Set<Id> processedMembers = new Set<Id>();
                List<LoyaltyMemberTier> toUpdate = new List<LoyaltyMemberTier>();
                    
                for(LoyaltyMemberTier tier : membersToUpdate) {
                    if(!processedMembers.contains(tier.LoyaltyMemberId)) {
                        Boolean needsUpdate = false;
                        if(tier.AreBenefitsAssigned == true) {
                            tier.AreBenefitsAssigned = false;
                            needsUpdate = true;
                        }
                        String changeReason = memberIdToReason.get(tier.LoyaltyMemberId);
                        if(changeReason != null && tier.ChangeReasonType != changeReason) {
                            tier.ChangeReasonType = changeReason;
                            needsUpdate = true;
                        }
                        if(needsUpdate) { toUpdate.add(tier); }
                        processedMembers.add(tier.LoyaltyMemberId);
                    }
                }
                if(!toUpdate.isEmpty()) {
                    try{
                        update as system toUpdate;
                    } catch(Exception e) {
                        system.debug('Exception Occurred');
                    }
                }
            }
        }
    }

    public void execute(SchedulableContext sc) {
        GC_LMP_CustomTierAssessmentBatch btch = new GC_LMP_CustomTierAssessmentBatch(programId, assessmentType, tierGroupId);
        Database.executeBatch(btch, 90);
    }
    
    public void finish(Database.BatchableContext bc) {}

    /**
     * Process tier changes using Loyalty Management API
     * Uses LoyaltyManagement.LoyaltyResources.changeTier() - Direct method call
     */
    private void processLoyaltyAPITierChanges(List<TierChangeRequest> tierChangeRequests) {
        if (tierChangeRequests.isEmpty()) {
            return;
        }
        
        // Get tier names and tier group names for the API calls
        Set<Id> tierIds = new Set<Id>();
        Set<Id> tierGroupIds = new Set<Id>();
        for (TierChangeRequest request : tierChangeRequests) {
            tierIds.add(request.getNewTierId());
            if (request.getTierGroupId() != null) {
                tierGroupIds.add(request.getTierGroupId());
            }
        }
        
        Map<Id, String> tierIdToName = new Map<Id, String>();
        Map<Id, Id> tierIdToGroupId = new Map<Id, Id>();
        Map<Id, String> tierGroupIdToName = new Map<Id, String>();
        String programName = tierMaps(tierIds, tierIdToName, tierIdToGroupId, tierGroupIdToName);
        
        // Build all API inputs
        List<LoyaltyManagement.ChangeTierInput> allInputs = new List<LoyaltyManagement.ChangeTierInput>();
        
        for (TierChangeRequest request : tierChangeRequests) {
            String tierName = tierIdToName.get(request.getNewTierId());
            String memberId = request.getMemberId();
            String reasonForChange = request.getReason();
            Id tierGroupId = request.getTierGroupId();
            String tierGroupName = tierGroupIdToName.get(tierGroupId); // required
            // Boolean areBenefitsAssigned = request.getAreBenefitsAssigned();
            
            // Create input using JSON deserialization (properties not accessible in class context)
            // Using Map to ensure proper JSON encoding and prevent injection
            Map<String, Object> inputMap = new Map<String, Object>{
                'loyaltyProgramMemberId' => memberId,
                'programName' => programName,
                'targetTierName' => tierName,
                'tierGroupName' => tierGroupName,
                'effectiveDate' => String.valueOf(Date.today()),
                'changeReason' => reasonForChange
                // ,'areBenefitsAssigned' => areBenefitsAssigned
            };
            String inputJson = JSON.serialize(inputMap);
            
            LoyaltyManagement.ChangeTierInput input = 
                (LoyaltyManagement.ChangeTierInput)JSON.deserialize(
                    inputJson, 
                    LoyaltyManagement.ChangeTierInput.class
                );
            
            allInputs.add(input);
        }
        
        // Error Handling
        Integer successCount = 0;
        Integer failureCount = 0;
        
        try {
            
            List<LoyaltyManagement.ChangeTierOutput> results = 
                LoyaltyManagement.LoyaltyResources.changeTier(allInputs);
            
            if (results != null && !results.isEmpty()) {
                for (Integer i = 0; i < results.size(); i++) {
                    LoyaltyManagement.ChangeTierOutput output = results[i];

                    if (output != null) {
                        successCount++;
                    } else {
                        failureCount++;
                    }
                }
            } else {
                failureCount = tierChangeRequests.size();
            }
            
        } catch (Exception e) {
            failureCount = tierChangeRequests.size();
        }
    }

    private with sharing class GetLoyaltyMemberData {
        private Set<Id> memberIds;
        private Id programId;
        
        public GetLoyaltyMemberData(Set<Id> memberIds, Id programId) {
            this.memberIds = memberIds;
            this.programId = programId;
        }
        
        public Map<Id, LoyaltyMemberTier> getCurrentMemberTiers() {
            Map<Id, LoyaltyMemberTier> currentMemberTiers = new Map<Id, LoyaltyMemberTier>();
            for (LoyaltyMemberTier lmt : [
                SELECT Id, LoyaltyMemberId, LoyaltyTier.Name, LoyaltyTierId, 
                    LoyaltyTier.SequenceNumber, LoyaltyTier.LoyaltyTierGroupId, LoyaltyTierGroupId, 
                    EffectiveDate
                    //, AreBenefitsAssigned
                FROM LoyaltyMemberTier
                WHERE LoyaltyMemberId IN :memberIds
                WITH USER_MODE
                ORDER BY LoyaltyMemberId, EffectiveDate DESC
            ]) {
                // Only store the most recent for each member
                if (!currentMemberTiers.containsKey(lmt.LoyaltyMemberId)) {
                    currentMemberTiers.put(lmt.LoyaltyMemberId, lmt);
                }
            }
            return currentMemberTiers;
        }
        
        public Map<Id, Map<Id, Decimal>> getMemberBalances() {
            Map<Id, Map<Id, Decimal>> memberBalances = new Map<Id, Map<Id, Decimal>>();
            
            for (LoyaltyMemberCurrency lc : [
                SELECT Id, LoyaltyMemberId, LoyaltyProgramCurrency.Name, 
                       LoyaltyProgramCurrencyId, PointsBalance
                FROM LoyaltyMemberCurrency
                WHERE LoyaltyMemberId IN :memberIds
                AND LoyaltyProgramCurrency.CurrencyType = 'Qualifying'
                WITH USER_MODE
            ]) {
                if (!memberBalances.containsKey(lc.LoyaltyMemberId)) {
                    memberBalances.put(lc.LoyaltyMemberId, new Map<Id, Decimal>());
                }
                memberBalances.get(lc.LoyaltyMemberId).put(lc.LoyaltyProgramCurrencyId, lc.PointsBalance);
            }
            
            return memberBalances;
        }
    }
    
    private LoyaltyTier assignTier(LoyaltyProgramMember member, LoyaltyMemberTier currentTier,
                                        Map<Id, Decimal> balances, List<LoyaltyTier> standardTiers,
                                        Map<Id, Set<Id>> ltyAccToCommAcc) {
        
        LoyaltyTier newTier = null;

        // Priority 1: Managed account
        if (member.Account?.GC_CA_ManagedAccount__c == true && this.managedTier != null) {
            newTier = this.managedTier;
        }
        // Priority 2: Standard tier assessment
        else {
            newTier = calculateStandardTier(member, balances, standardTiers);
        }
        
        // Priority 3: Apply silver minimum for commercial (cat card) accounts
        newTier = applySilverMinRule(newTier, currentTier, member, ltyAccToCommAcc);
        
        // Priority 4: Ensure a tier is always assigned
        if (newTier == null && !standardTiers.isEmpty()) {
            newTier = standardTiers.get(standardTiers.size() - 1); // Lowest tier
        }
        
        return newTier;
    }
    
    // Calculate standard tier based on thresholds
    private LoyaltyTier calculateStandardTier(LoyaltyProgramMember member, Map<Id, Decimal> balances, 
                                            List<LoyaltyTier> standardTiers) {
        String memberSrc = member.source__c;
        
        // No source or thresholds found - return null (fallback will handle)
        if (memberSrc == null || !thresholdsBySourceAndId.containsKey(memberSrc)) {
            return null;
        }
        
        if (balances == null || balances.isEmpty()) {
            return null;
        }
        
        // Check each tier from highest to lowest
        for (LoyaltyTier tier : standardTiers) {
            if (getTierThresholds(memberSrc, tier.Id, balances)) {
                return tier;
            }
        }
        
        return null;
    }

    private Boolean getTierThresholds(String memberSrc, Id tierId, Map<Id, Decimal> balances) {
        Map<Id, Decimal> tierThresholds = thresholdsBySourceAndId.get(memberSrc)?.get(tierId);

        if (tierThresholds == null) {
            return false;
        }
        
        // Member qualifies if they meet threshold for ANY currency
        for (Id currencyId : tierThresholds.keySet()) {
            Decimal memberBalance = balances.get(currencyId);
            Decimal requiredThreshold = tierThresholds.get(currencyId);
            
            if (memberBalance == null) {
                memberBalance = 0;
            }
            
            if (memberBalance >= requiredThreshold) {
                return true;
            }
        }
        
        return false;
    }
    
    private LoyaltyTier applySilverMinRule(LoyaltyTier newTier, LoyaltyMemberTier currentTier,
                                              LoyaltyProgramMember member, 
                                              Map<Id, Set<Id>> ltyAccToCommAcc) {
        
        // Skip if no current tier to compare against
        if (currentTier == null) {
            return newTier;
        }
        
        boolean hasLinkedCommAcc = (member.AccountId != null && ltyAccToCommAcc.containsKey(member.AccountId));
        
        // For commercial accounts, enforce Silver minimum
        if (hasLinkedCommAcc && member.Account?.GC_CA_ManagedAccount__c != true) {
            if (silverTier != null) {
                // YEARLY: Prevent downgrade below Silver if currently at Silver or above
                if (assessmentType.equals(ASSESSMENT_TYPE_YEARLY)) {
                    if (currentTier.LoyaltyTier.SequenceNumber >= silverTier.SequenceNumber &&
                        (newTier == null || newTier.SequenceNumber < silverTier.SequenceNumber)) {
                        return silverTier;
                    }
                }
                
                // BOTH DAILY & YEARLY: Enforce Silver as minimum tier (upgrade if proposed tier is below Silver)
                if (newTier == null || newTier.SequenceNumber < silverTier.SequenceNumber) {
                    return silverTier;
                }
            }
        }
        return newTier;
    }
    
    private Boolean changeTier(LoyaltyTier newTier, LoyaltyMemberTier currentTier) {
        return newTier != null && (currentTier == null || newTier.Id != currentTier.LoyaltyTierId);
    }
    
    /**
     * Apply assessment rules based on daily vs yearly assessment type:
     * - Daily: Only allow upgrades (higher SequenceNumber)
     * - Yearly: Only allow downgrades, except Bronze→Silver for commercial accounts
     * - TO Managed tier: Always allowed (bypasses sequence rules) 
     * - FROM Managed tier: Always allowed (when managed flag is unchecked)
     */
    private LoyaltyTier applyAssessmentRules(LoyaltyTier proposedTier, LoyaltyMemberTier currentTier) {
        if (currentTier == null || proposedTier == null) {
            return proposedTier;
        }
        
        // Managed tier assignments always allowed (bypass sequence number checks)
        if (managedTier != null && proposedTier.Id == managedTier.Id) {
            return proposedTier;
        }
        
        // Moving FROM Managed tier: always allowed (managed flag was unchecked)
        if (managedTier != null && currentTier.LoyaltyTierId == managedTier.Id) {
            return proposedTier;
        }

        if (assessmentType.equals(ASSESSMENT_TYPE_YEARLY)) {            // Allow if it's a downgrade
            if (proposedTier.SequenceNumber < currentTier.LoyaltyTier.SequenceNumber) {
                return proposedTier;
            }
            if (silverTier != null && proposedTier.Id == silverTier.Id) {
                return proposedTier;
            }
            // Block all other upgrades during yearly
            return null;
        }
        
        // For daily assessments, only allow upgrades (higher sequence number = higher tier)
        if (assessmentType.equals(ASSESSMENT_TYPE_DAILY)) {
            return (proposedTier.SequenceNumber > currentTier.LoyaltyTier.SequenceNumber) ? proposedTier : null;
        }
        
        return null;
    }
    
    private class TierChangeRequest {
        private Id memberId;
        private Id newTierId;
        private String reason;
        private Id tierGroupId;
        // private Boolean areBenefitsAssigned;
        
        public TierChangeRequest(Id memberId, Id newTierId, String assessmentType, Id tierGroupId, Boolean isUpgrade) {
            this.memberId = memberId;
            this.newTierId = newTierId;
            this.tierGroupId = tierGroupId;
            // this.areBenefitsAssigned = false;
            
            String assessmentPrefix = assessmentType.equals(ASSESSMENT_TYPE_YEARLY) ? 'Yearly' : 'Daily';
            
            if (isUpgrade == null) {
                this.reason = assessmentPrefix + ' - Maintain';
            } else if (isUpgrade) {
                this.reason = assessmentPrefix + ' - Upgrade';
            } else {
                this.reason = assessmentPrefix + ' - Downgrade';
            }
        }
        
        public Id getMemberId() { return this.memberId; }
        public Id getNewTierId() { return this.newTierId; }
        public String getReason() { return this.reason; }
        public Id getTierGroupId() { return this.tierGroupId; }
        // public Boolean getAreBenefitsAssigned() { return this.areBenefitsAssigned; }
    }
    
}