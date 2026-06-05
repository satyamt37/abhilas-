public class PayoffDemo_EligibilityCheck {

    private static final List<String> FAILURE_REASONS = new List<String>{
        'Operating Lease with titled assets — auto-payoff is not supported for this lease type.',
        'Cross-collateralized contract — multiple assets are pledged across contracts, requiring manual review.',
        'Legal or tax jurisdiction restriction — this contract falls under a jurisdiction that requires manual payoff processing.',
        'Product type restriction — the equipment category on this contract is excluded from auto-payoff eligibility.'
    };

    public class EligibilityInput {
        @InvocableVariable(label='Case ID' description='The Case ID to check eligibility for' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number to check eligibility for')
        public String contractNumber;

        @InvocableVariable(label='Payoff Type' description='Full or Partial payoff')
        public String payoffType;
    }

    public class EligibilityOutput {
        @InvocableVariable(label='Auto-Payoff Eligible' description='Whether auto-payoff is available for this contract')
        public Boolean eligible;

        @InvocableVariable(label='Failure Reason' description='The reason auto-payoff is not available')
        public String failureReason;

        @InvocableVariable(label='Status Message' description='Formatted eligibility status message for display to the user')
        public String statusMessage;
    }

    @InvocableMethod(label='Check Payoff Eligibility' description='Checks whether auto-payoff is available for the given contract. Returns eligibility status and the specific reason if auto-payoff is not available. Always call this after saving intake data.')
    public static List<EligibilityOutput> checkEligibility(List<EligibilityInput> inputs) {
        List<EligibilityOutput> outputs = new List<EligibilityOutput>();
        for (EligibilityInput input : inputs) {
            EligibilityOutput output = new EligibilityOutput();
            output.eligible = false;

            // Select a consistent failure reason based on payoff type
            Integer index;
            if (input.payoffType != null && input.payoffType.equalsIgnoreCase('Partial')) {
                index = 1; // Cross-collateral for partial payoffs
            } else {
                index = 0; // Operating Lease for full payoffs
            }

            output.failureReason = FAILURE_REASONS[index];
            output.statusMessage =

                '**Auto-Payoff Eligible:** ❌ No\n' +
                'Processing Mode: Manual Required\n\n' +
                'Reason: ' + output.failureReason + '\n\n' +
                'Next Step: Generate termination quote in Oracle';

            // Update Case with eligibility result
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Eligibility_Status__c = 'Manual Required';
                c.Payoff_Failure_Reason__c = output.failureReason.left(255);
                update c;
            } catch (Exception e) {
                // Demo — do not fail the action on field update issues
            }

            outputs.add(output);
        }
        return outputs;
    }
}