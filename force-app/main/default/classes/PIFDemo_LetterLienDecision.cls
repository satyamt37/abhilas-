public with sharing class PIFDemo_LetterLienDecision {

    public class DecisionInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this PIF request' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number being processed')
        public String contractNumber;

        @InvocableVariable(label='Has Titled Assets' description='Whether any assets on the contract are titled, from eligibility check')
        public Boolean hasTitledAssets;
    }

    public class DecisionOutput {
        @InvocableVariable(label='PIF Letter Approved' description='Whether the PIF letter is approved for release')
        public Boolean pifLetterApproved;

        @InvocableVariable(label='Lien Release Approved' description='Whether lien release is approved')
        public Boolean lienReleaseApproved;

        @InvocableVariable(label='Title Release Required' description='Whether a title release document is required')
        public Boolean titleReleaseRequired;

        @InvocableVariable(label='Decision Summary' description='Formatted decision summary for display to the user')
        public String decisionSummary;

        @InvocableVariable(label='Status Message' description='Complete status message including decision and next steps')
        public String statusMessage;
    }

    @InvocableMethod(label='PIF Letter and Lien Decision' description='Determines which documents to generate for the PIF request based on contract details and asset titling. Returns approval status for PIF letter, lien release, and title release. Call this after eligibility check passes.')
    public static List<DecisionOutput> makeDecision(List<DecisionInput> inputs) {
        List<DecisionOutput> outputs = new List<DecisionOutput>();
        for (DecisionInput input : inputs) {
            DecisionOutput output = new DecisionOutput();

            output.pifLetterApproved = true;
            output.lienReleaseApproved = true;
            output.titleReleaseRequired = (input.hasTitledAssets != null && input.hasTitledAssets);

            output.decisionSummary = '📄 Letter & Lien Decision\n\n' +
                '• PIF Letter: ' + (output.pifLetterApproved ? 'Approved for release' : 'Pending review') + '\n' +
                '• Lien Release: ' + (output.lienReleaseApproved ? 'Approved' : 'Pending') + '\n' +
                '• Title Release: ' + (output.titleReleaseRequired ? 'Required (titled asset on contract)' : 'Not Required (no title on asset)') + '\n\n' +
                'Generating documents…';

            output.statusMessage = output.decisionSummary;

            // Update Case fields
            try {
                Case c = new Case(Id = input.caseId);
                c.PIF_Letter_Status__c = output.pifLetterApproved ? 'Approved' : 'Pending';
                c.PIF_Lien_Status__c = output.lienReleaseApproved ? 'Approved' : 'Pending';
                update c;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'PIFDemo_LetterLienDecision: Case update failed — ' + e.getMessage());
            }

            outputs.add(output);
        }
        return outputs;
    }
}