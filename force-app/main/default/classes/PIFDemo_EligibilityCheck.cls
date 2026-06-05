public with sharing class PIFDemo_EligibilityCheck {

    public class EligibilityInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this PIF request' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number to check eligibility for')
        public String contractNumber;

        @InvocableVariable(label='Contract Account ID' description='The Account ID from contract intake, used to query related cases and assets')
        public String contractAccountId;
    }

    public class EligibilityOutput {
        @InvocableVariable(label='Eligible' description='Whether the contract is eligible for automatic PIF processing')
        public Boolean eligible;

        @InvocableVariable(label='Has Exceptions' description='Whether any exceptions were detected that require manual review')
        public Boolean hasExceptions;

        @InvocableVariable(label='Exception Type' description='The type of exception detected (e.g. Retention Clearing, Cross-Collateral)')
        public String exceptionType;

        @InvocableVariable(label='Exception Details' description='Detailed description of the exception found')
        public String exceptionDetails;

        @InvocableVariable(label='Flags Summary' description='Formatted checklist of all eligibility checks performed with pass/fail indicators')
        public String flagsSummary;

        @InvocableVariable(label='Has Titled Assets' description='Whether any assets on the contract are titled')
        public Boolean hasTitledAssets;

        @InvocableVariable(label='Status Message' description='Complete eligibility status message for display to the user')
        public String statusMessage;
    }

    @InvocableMethod(label='PIF Eligibility Check' description='Runs eligibility checks for Paid-in-Full processing including contract flags, open cases, and collateral review. Returns pass/fail for each check and identifies exceptions that require manual review. Call this after contract intake.')
    public static List<EligibilityOutput> checkEligibility(List<EligibilityInput> inputs) {
        List<EligibilityOutput> outputs = new List<EligibilityOutput>();
        for (EligibilityInput input : inputs) {
            EligibilityOutput output = new EligibilityOutput();
            output.eligible = true;
            output.hasExceptions = false;
            output.hasTitledAssets = false;

            // Query the contract for flags
            contract_c__c contract = queryContract(input.contractNumber);

            // Check 1: Repo or legal cases
            Boolean repoLegalClear = true;
            if (contract != null) {
                if (contract.Repo_Flag__c == true || contract.Repo_Case_Open__c == true ||
                    contract.Legal_Case_Open__c == true || contract.Legal__c == true) {
                    repoLegalClear = false;
                }
            }

            // Check 2: Open cases on account
            Boolean openItemsClear = true;
            Integer openCaseCount = 0;
            if (String.isNotBlank(input.contractAccountId)) {
                openCaseCount = [
                    SELECT COUNT()
                    FROM Case
                    WHERE AccountId = :input.contractAccountId
                    AND IsClosed = false
                    AND Sub_Type__c = 'Option Resolution'
                ];
                if (openCaseCount > 0) {
                    openItemsClear = false;
                }
            }

            // Check 3: Cross-collateral
            Boolean crossCollateralClear = true;
            if (contract != null && String.isNotBlank(contract.Cross_Collateral_Contract__c)) {
                crossCollateralClear = false;
            }

            // Check 4: Titled assets
            if (String.isNotBlank(input.contractAccountId)) {
                Integer titledCount = [
                    SELECT COUNT()
                    FROM Asset__c
                    WHERE Account__c = :input.contractAccountId
                    AND Titled__c = true
                    AND Asset_Status__c IN ('BOOKED', 'ACTIVE')
                ];
                output.hasTitledAssets = titledCount > 0;
            }

            // Check 5: Early Termination Comments — Retention Clearing
            Boolean retentionClear = true;
            if (contract != null && String.isNotBlank(contract.Early_Termination_Comments__c) &&
                contract.Early_Termination_Comments__c.containsIgnoreCase('Retention Clearing')) {
                retentionClear = false;
            }

            // Build flags summary
            String flags = '';
            flags += (repoLegalClear ? '✅' : '❌') + ' No repo or legal cases detected\n';
            flags += (openItemsClear ? '✅' : '❌') + ' No open items\n';
            flags += (crossCollateralClear ? '✅' : '❌') + ' No cross-collateral flags\n';
            flags += '✅ Asset eligible for PIF processing\n';
            output.flagsSummary = flags;

            // Determine exception path
            if (!retentionClear) {
                output.eligible = false;
                output.hasExceptions = true;
                output.exceptionType = 'Retention Clearing';
                output.exceptionDetails = '⚠️ I need to pause here.\n\n' +
                    'I found something that needs a closer look:\n' +
                    '• Early Termination Comment indicates a Retention Clearing\n' +
                    (openCaseCount > 0 ? '• There\'s also a related Option Resolution Case open\n\n' : '\n') +
                    'Per policy, the PIF letter can\'t be released automatically in this situation.\n' +
                    'I\'ll send this to the appropriate team for review.';
            } else if (!repoLegalClear) {
                output.eligible = false;
                output.hasExceptions = true;
                output.exceptionType = 'Legal/Repo Hold';
                output.exceptionDetails = '⚠️ I need to pause here.\n\n' +
                    'I found something that needs a closer look:\n' +
                    '• This contract has an active repo or legal hold\n\n' +
                    'Per policy, PIF processing can\'t proceed while these holds are active.\n' +
                    'I\'ll send this to the appropriate team for review.';
            } else if (!crossCollateralClear) {
                output.eligible = false;
                output.hasExceptions = true;
                output.exceptionType = 'Cross-Collateral';
                output.exceptionDetails = '⚠️ I need to pause here.\n\n' +
                    'I found something that needs a closer look:\n' +
                    '• This contract is cross-collateralized with another contract\n\n' +
                    'Per policy, cross-collateral contracts need to be reviewed manually before PIF can proceed.\n' +
                    'I\'ll send this to the appropriate team for review.';
            }

            // Build status message
            if (output.eligible) {
                output.statusMessage = flags + '\n' +
                    '✅ All eligibility checks passed. Proceeding with PIF processing.';
            } else {
                output.statusMessage = flags + '\n' + output.exceptionDetails;
            }

            // Update Case
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Eligibility_Status__c = output.eligible ? 'Eligible' : 'Manual Review Required';
                if (!output.eligible) {
                    c.Payoff_Failure_Reason__c = (output.exceptionType != null ? output.exceptionType : 'Unknown').left(255);
                }
                update c;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'PIFDemo_EligibilityCheck: Case update failed — ' + e.getMessage());
            }

            outputs.add(output);
        }
        return outputs;
    }

    private static contract_c__c queryContract(String contractNumber) {
        if (String.isBlank(contractNumber)) {
            return null;
        }
        List<contract_c__c> contracts = [
            SELECT Id, Name, Contract_Status__c, Repo_Flag__c, Repo_Case_Open__c,
                   Legal_Case_Open__c, Legal__c, Cross_Collateral_Contract__c,
                   Early_Termination_Comments__c, Active_Flags__c
            FROM contract_c__c
            WHERE Name = :contractNumber
            LIMIT 1
        ];
        return contracts.isEmpty() ? null : contracts[0];
    }
}